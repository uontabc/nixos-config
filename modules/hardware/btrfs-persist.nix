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
    ".cache/tealdeer"
  ];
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
    boot.supportedFilesystems = [ "btrfs" ];
    boot.initrd.supportedFilesystems = [ "btrfs" ];

    # Reset @root from the read-only @root-blank snapshot before mounting /sysroot.
    boot.initrd.systemd = {
      services.rollback-root = {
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
            # Drop ephemeral /tmp contents before archiving @root so build artifacts don't linger in old_roots.
            rm -rf /btrfs_tmp/@root/tmp/* /btrfs_tmp/@root/tmp/.[!.]* /btrfs_tmp/@root/tmp/..?* 2>/dev/null || true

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
          fi

          btrfs subvolume snapshot /btrfs_tmp/@root-blank /btrfs_tmp/@root
        '';
      };
    };

    # /persist must be mounted during early boot for preservation and hashedPasswordFile.
    fileSystems."/persist".neededForBoot = true;

    # Mount the Btrfs top-level volume so btrbk can snapshot @persist into @snapshots.
    fileSystems."/btrfs" = {
      device = cfg.device;
      fsType = "btrfs";
      options = [
        "subvol=/"
        "compress-force=zstd"
        "noatime"
      ];
    };

    systemd.tmpfiles = {
      rules = [
        "d /btrfs/@snapshots 0750 root btrbk -"
      ];
      # Isolate heavy/cache directories as nested Btrfs subvolumes so @persist snapshots stop at their boundaries.
      settings."10-btrfs-persist-subvols" = lib.listToAttrs (
        map (dir: {
          name = "/persist/home/${user}/${dir}";
          value.v = {
            mode = "0755";
            inherit user;
            group = config.users.users.${user}.group;
          };
        }) noSnapshotUserDirs
      );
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
    users.mutableUsers = false;
    users.users.${user}.hashedPasswordFile =
      if (options ? vaultix) && (config.vaultix.secrets ? "user-password") then
        config.vaultix.secrets."user-password".path
      else
        cfg.hashedPasswordFile;

    # Avoid failing systemd-machine-id-commit.service when /etc/machine-id is bind-mounted in initrd.
    systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

    # Note: /var/log is backed by the dedicated @log subvolume in disko.nix.
    preservation = {
      enable = true;
      preserveAt."/persist" = {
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
            ".config/bay"
            ".config/btop"
            ".config/Code"
            ".config/dconf"
            ".config/fcitx5"
            ".config/gh"
            ".config/keepassxc"
            ".config/mandara"
            ".config/obs-studio"
            ".config/QQ"
          ]
          ++ lib.optional (lib.elem "antigravity-cli" config.my.llmAgents) (privateDir ".gemini")
          ++ lib.optional (lib.elem "dsh" config.my.llmAgents) (privateDir ".dsh");

          files = [
            {
              file = ".config/gtk-3.0/bookmarks";
              how = "symlink";
              createLinkTarget = true;
            }
          ];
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
