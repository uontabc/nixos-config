{
  config,
  inputs,
  lib,
  options,
  pkgs,
  utils,
  ...
}:
let
  cfg = config.my.hardware.btrfsPersist;
  user = config.my.user.name;
  userUid = toString config.my.user.uid;
  userGroup = config.users.users.${user}.group;
  userGid =
    if config.users.groups.${userGroup}.gid != null then
      toString config.users.groups.${userGroup}.gid
    else
      userGroup;
  deviceUnit = "${utils.escapeSystemdPath cfg.device}.device";
  luksUnits = lib.mapAttrsToList (
    name: _: "systemd-cryptsetup@${utils.escapeSystemdPath name}.service"
  ) config.boot.initrd.luks.devices;
  ppdEnabled = config.services.power-profiles-daemon.enable;
  mandaraGreeterEnabled = config.programs.mandara.enable && config.programs.mandara.greeter.enable;
  privateDir = directory: {
    inherit directory;
    mode = "0700";
  };
  noSnapshotUserDirs = [
    "Downloads"
    "Videos"
    ".local/share/Steam"
    ".local/share/Trash"
    ".cache/mandara"
    ".cache/nix"
    ".cache/tealdeer"
  ]
  ++ lib.optional config.my.services.containers.enable ".local/share/containers";
in
{
  imports = [ inputs.preservation.nixosModules.preservation ];

  options.my.hardware.btrfsPersist = {
    enable = lib.mkEnableOption "Btrfs root subvolume rollback on boot with preservation";
    device = lib.mkOption {
      type = lib.types.str;
      default = "/dev/disk/by-label/NIXROOT";
      description = "Btrfs device path containing @root and @root-blank (e.g. /dev/mapper/cryptroot or /dev/disk/by-label/NIXROOT).";
    };
    hashedPasswordFile = lib.mkOption {
      type = lib.types.str;
      default = "/persist/secrets/password";
      description = "Persistent hashed password file seeded before nixos-install when root resets on boot.";
    };
  };

  config = lib.mkIf cfg.enable {
    boot = {
      supportedFilesystems = [ "btrfs" ];
      initrd = {
        supportedFilesystems = [ "btrfs" ];
        # Reset @root from the read-only @root-blank snapshot before mounting /sysroot.
        systemd.services.rollback-root = {
          description = "Rollback Btrfs root subvolume to pristine blank state";
          wantedBy = [ "initrd.target" ];
          requiredBy = [ "sysroot.mount" ];
          requires = [ deviceUnit ];
          after = [ deviceUnit ] ++ luksUnits;
          before = [ "sysroot.mount" ];
          unitConfig = {
            DefaultDependencies = false;
            # Never touch @root once /sysroot is already mounted.
            ConditionPathIsMountPoint = "!/sysroot";
          };
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          path = with pkgs; [
            btrfs-progs
            coreutils
            findutils
            util-linux
          ];
          script = ''
            set -euo pipefail
            mkdir -p /btrfs_tmp
            mount -t btrfs -o subvol=/ ${lib.escapeShellArg cfg.device} /btrfs_tmp
            trap 'umount /btrfs_tmp || true' EXIT

            if [[ ! -e /btrfs_tmp/@root-blank ]]; then
              echo "rollback-root: missing @root-blank snapshot on ${cfg.device}; leaving @root untouched" >&2
              exit 1
            fi

            if [[ -e /btrfs_tmp/@root ]]; then
              # Drop ephemeral /tmp and unpersisted caches before archiving @root so they don't bloat old_roots.
              rm -rf \
                /btrfs_tmp/@root/tmp/* /btrfs_tmp/@root/tmp/.[!.]* /btrfs_tmp/@root/tmp/..?* \
                /btrfs_tmp/@root/var/cache/* /btrfs_tmp/@root/var/cache/.[!.]* /btrfs_tmp/@root/var/cache/..?* \
                /btrfs_tmp/@root/home/*/.cache/* /btrfs_tmp/@root/home/*/.cache/.[!.]* /btrfs_tmp/@root/home/*/.cache/..?* \
                2>/dev/null || true

              mkdir -p /btrfs_tmp/old_roots
              timestamp=$(date --date="@$(stat -c %Y /btrfs_tmp/@root)" "+%Y-%m-%d_%H:%M:%S")
              dest="/btrfs_tmp/old_roots/$timestamp"
              suffix=1
              while [[ -e "$dest" ]]; do
                dest="/btrfs_tmp/old_roots/''${timestamp}_''${suffix}"
                suffix=$((suffix + 1))
              done
              mv -T /btrfs_tmp/@root "$dest"
            fi

            delete_subvolume_recursively() {
              local subvol="$1"
              local child
              [[ -e "$subvol" ]] || return 0
              while IFS= read -r child; do
                [[ -n "$child" && -e "/btrfs_tmp/$child" ]] && delete_subvolume_recursively "/btrfs_tmp/$child"
              done < <(btrfs subvolume list -o "$subvol" | cut -f 9- -d ' ')
              [[ -e "$subvol" ]] && btrfs subvolume delete "$subvol"
            }

            if [[ -d /btrfs_tmp/old_roots ]]; then
              while IFS= read -r old_root; do
                delete_subvolume_recursively "$old_root"
              done < <(find /btrfs_tmp/old_roots -mindepth 1 -maxdepth 1 -mtime +14)

              # Cap total archived roots to the 10 newest snapshots even during frequent rebuild reboots.
              while IFS= read -r old_root; do
                delete_subvolume_recursively "$old_root"
              done < <(find /btrfs_tmp/old_roots -mindepth 1 -maxdepth 1 | sort -r | tail -n +11)
            fi

            btrfs subvolume snapshot /btrfs_tmp/@root-blank /btrfs_tmp/@root
          '';
        };
      };
    };

    fileSystems = {
      # /persist must be mounted during early boot for preservation and hashedPasswordFile.
      "/persist".neededForBoot = true;

      # Mount the Btrfs top-level volume so btrbk can snapshot @persist into @snapshots.
      "/btrfs" = {
        inherit (cfg) device;
        fsType = "btrfs";
        options = [
          "subvol=/"
          "compress-force=zstd"
          "noatime"
          "x-gvfs-hide"
          "x-gdu.hide"
        ];
      };
    };

    systemd = {
      tmpfiles.rules = [
        "d /btrfs/@snapshots 0750 root btrbk -"
      ];

      # Isolate heavy/cache directories as nested Btrfs subvolumes before preservation mounts them,
      # avoiding tmpfiles.d duplicate-path warnings and migrating pre-existing directories via reflink.
      services.btrfs-persist-subvols = {
        description = "Ensure excluded user persistence paths are nested Btrfs subvolumes";
        wantedBy = [ "preservation.target" ];
        before =
          map (dir: "${utils.escapeSystemdPath "/home/${user}/${dir}"}.mount") noSnapshotUserDirs
          ++ [
            "preservation.target"
            "systemd-tmpfiles-setup.service"
          ];
        after = [ "local-fs.target" ];
        unitConfig = {
          DefaultDependencies = false;
          RequiresMountsFor = "/persist";
        };
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        path = with pkgs; [
          btrfs-progs
          coreutils
        ];
        script = ''
          set -euo pipefail
          if [[ "$(stat -f -c %T /persist)" != "btrfs" ]]; then
            exit 0
          fi

          uid=${lib.escapeShellArg userUid}
          gid=${lib.escapeShellArg userGid}
          home_root="/persist/home/${user}"
          install -d -m 0755 -o "$uid" -g "$gid" "$home_root"

          ensure_parent_dirs() {
            local rel="$1"
            local cur="$home_root"
            local part
            IFS='/' read -ra parts <<< "$rel"
            for ((i = 0; i < ''${#parts[@]} - 1; i++)); do
              part="''${parts[i]}"
              cur="$cur/$part"
              if [[ ! -d "$cur" ]]; then
                install -d -m 0755 -o "$uid" -g "$gid" "$cur"
              fi
            done
          }

          for rel in ${lib.escapeShellArgs noSnapshotUserDirs}; do
            ensure_parent_dirs "$rel"
            target="$home_root/$rel"
            if btrfs subvolume show "$target" >/dev/null 2>&1; then
              continue
            fi
            if [[ ! -e "$target" ]]; then
              btrfs subvolume create "$target"
            elif [[ -d "$target" && ! -L "$target" ]]; then
              if [[ -z "$(ls -A "$target")" ]]; then
                rmdir "$target"
                btrfs subvolume create "$target"
              else
                migrated="''${target}.subvol-migrate"
                rm -rf "$migrated"
                mv -T "$target" "$migrated"
                btrfs subvolume create "$target"
                cp -a --reflink=auto "$migrated/." "$target/"
                rm -rf "$migrated"
              fi
            fi
            chown "$uid:$gid" "$target"
            chmod 0755 "$target"
          done
        '';
      };

      # Avoid failing systemd-machine-id-commit.service when /etc/machine-id is bind-mounted in initrd.
      suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
    };

    services.btrbk.instances.persist = {
      onCalendar = "hourly";
      settings = {
        timestamp_format = "long";
        snapshot_preserve_min = "1d";
        snapshot_preserve = "24h 7d";
        volume."/btrfs" = {
          snapshot_dir = "@snapshots";
          subvolume."@persist" = { };
        };
      };
    };

    # Seed hashedPasswordFile on /persist/secrets/password before nixos-install, or use vaultix when configured.
    users = {
      mutableUsers = false;
      users.${user}.hashedPasswordFile =
        if (options ? vaultix) && (config.vaultix.secrets ? "user-password") then
          config.vaultix.secrets."user-password".path
        else
          cfg.hashedPasswordFile;
    };

    # Note: /var/log is backed by the dedicated @log subvolume in disko.nix.
    preservation = {
      enable = true;
      preserveAt."/persist" = {
        commonMountOptions = [
          "x-gvfs-hide"
          "x-gdu.hide"
        ];
        directories = [
          (privateDir "/etc/NetworkManager/system-connections")
          (privateDir "/var/lib/NetworkManager")
          (privateDir "/var/lib/bluetooth")
          {
            directory = "/var/lib/nixos";
            inInitrd = true;
          }
          "/var/lib/btrfs"
          "/var/lib/systemd"
          "/var/lib/upower"
        ]
        ++ lib.optional config.services.fwupd.enable "/var/lib/fwupd"
        ++ lib.optional ppdEnabled "/var/lib/power-profiles-daemon"
        ++ lib.optional config.services.tlp.enable "/var/lib/tlp"
        ++ lib.optional config.services.tailscale.enable (privateDir "/var/lib/tailscale")
        ++ lib.optional config.my.boot.enable (privateDir "/var/lib/sbctl")
        ++ lib.optional config.virtualisation.libvirtd.enable "/var/lib/libvirt"
        ++ lib.optional config.services.accounts-daemon.enable "/var/lib/AccountsService"
        ++ lib.optionals mandaraGreeterEnabled [
          "/etc/mandara"
          {
            directory = "/var/lib/mandara-greeter";
            user = config.services.greetd.settings.default_session.user;
            group = config.services.greetd.settings.default_session.user;
            mode = "0750";
          }
          {
            directory = "/var/lib/mandara-login/wallpapers";
            mode = "1777";
          }
        ];

        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
          }
        ]
        ++ lib.optionals config.services.openssh.enable [
          {
            file = "/etc/ssh/ssh_host_ed25519_key";
            mode = "0600";
          }
          {
            file = "/etc/ssh/ssh_host_ed25519_key.pub";
            mode = "0644";
          }
        ];

        users.${user} = {
          directories = [
            # XDG user dirs & flake checkout
            "Desktop"
            "Documents"
            "Downloads"
            "Pictures"
            "Videos"
            "nixos-config"
            # Credentials
            (privateDir ".gnupg")
            (privateDir ".ssh")
            # Shell, editor & CLI state
            ".cache/nix"
            ".cache/tealdeer"
            ".local/share/atuin"
            ".local/share/direnv"
            ".local/share/nvim"
            ".local/share/zoxide"
            ".local/state/hm-writable"
            ".local/state/lazygit"
            ".local/state/nushell"
            ".local/state/nvim"
            # Desktop & media apps
            ".cache/mandara"
            ".local/share/fcitx5"
            ".local/share/keyrings"
            ".local/share/mandara"
            ".local/share/org.localsend.localsend_app"
            ".local/share/Steam"
            ".local/share/TelegramDesktop"
            ".local/share/Trash"
            ".local/share/zathura"
            ".local/state/mandara"
            ".local/state/mpv"
            ".local/state/wireplumber"
            ".steam"
            ".zen"
            # App configs
            ".config/btop"
            ".config/Code"
            ".config/dconf"
            ".config/fcitx5"
            ".config/gh"
            ".config/gtk-3.0"
            ".config/gtk-4.0"
            ".config/keepassxc"
            ".config/mandara"
            ".config/obs-studio"
            ".config/qt5ct"
            ".config/qt6ct"
          ]
          ++ lib.optional (config.services.pcscd.enable || config.my.security.yubikeyU2f.enable) (
            privateDir ".config/Yubico"
          )
          ++ lib.optional config.my.services.containers.enable ".local/share/containers"
          ++ lib.optional (lib.elem "antigravity-cli" config.my.llmAgents) (privateDir ".gemini");
        };
      };
    };

    services.btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };
  };
}
