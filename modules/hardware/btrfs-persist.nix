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

    systemd.tmpfiles.rules = [
      "d /btrfs/@snapshots 0750 root btrbk -"
    ];

    services.btrbk.instances.persist = {
      onCalendar = "hourly";
      settings = {
        timestamp_format = "long";
        snapshot_preserve_min = "2d";
        snapshot_preserve = "24h 7d 4w";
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
          {
            directory = "/etc/NetworkManager/system-connections";
            mode = "0700";
          }
          {
            directory = "/var/lib/NetworkManager";
            mode = "0700";
          }
          {
            directory = "/var/lib/bluetooth";
            mode = "0700";
          }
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
        ++ lib.optional config.my.boot.enable {
          directory = "/var/lib/sbctl";
          mode = "0700";
        }
        ++ lib.optional config.virtualisation.libvirtd.enable "/var/lib/libvirt"
        ++ lib.optional config.my.desktop.greetd.enable {
          directory = "/var/cache/tuigreet";
          user = "greeter";
          group = "greeter";
          mode = "0755";
        };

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
            "Desktop"
            "Documents"
            "Downloads"
            "Pictures"
            "Videos"
            "nixos-config"
            {
              directory = ".ssh";
              mode = "0700";
            }
            {
              directory = ".gnupg";
              mode = "0700";
            }
            ".local/share/fcitx5"
            ".local/share/keyrings"
            ".local/share/Trash"
            ".local/state/hm-writable"
            ".local/state/lazygit"
            ".local/state/theme"
            ".local/state/wireplumber"
            ".local/state/nushell"
            ".local/share/nvim"
            ".local/state/nvim"
            ".local/share/zoxide"
            ".local/share/direnv"
            ".local/share/Steam"
            ".local/share/TelegramDesktop"
            ".local/share/org.localsend.localsend_app"
            ".local/share/vicinae"
            ".local/share/zathura"
            ".local/state/mpv"
            ".cache/awww"
            ".config/Code"
            ".config/QQ"
            ".config/bay"
            ".config/btop"
            ".config/dconf"
            ".config/fcitx5"
            ".config/gh"
            ".config/keepassxc"
            ".config/obs-studio"
            ".config/vicinae"
            ".zen"
          ]
          ++ lib.optional (lib.elem "antigravity-cli" config.my.llmAgents) {
            directory = ".gemini";
            mode = "0700";
          }
          ++ lib.optional (lib.elem "dsh" config.my.llmAgents) {
            directory = ".dsh";
            mode = "0700";
          };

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
