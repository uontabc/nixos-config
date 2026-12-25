{ config, lib, ... }:
let
  cfg = config.my.services.backup;
  user = config.my.user.name;
  persistHome = "/persist/home/${user}";
  resticEnabled = cfg.enable && cfg.restic.repository != null;
  btrbkRemoteEnabled = cfg.enable && cfg.btrbkRemote.target != null;
in
{
  options.my.services.backup = {
    enable = lib.mkEnableOption "declarative off-device encrypted backups (Restic and/or btrbk SSH send/receive)";

    restic = {
      repository = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "s3:https://s3.example.com/my-bucket/cocoa";
        description = "Restic remote repository URL (enables services.restic.backups.persist when set).";
      };
      passwordFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/run/vaultix/restic-password";
        description = "Path to the Restic repository encryption password file.";
      };
      environmentFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/run/vaultix/restic-env";
        description = "Optional EnvironmentFile supplying backend credentials (e.g. AWS/B2/R2 keys).";
      };
      paths = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          persistHome
          "/persist/etc"
        ];
        description = "Paths included in the off-device Restic backup.";
      };
      exclude = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "${persistHome}/Downloads"
          "${persistHome}/Videos"
          "${persistHome}/.local/share/Steam"
          "${persistHome}/.local/share/Trash"
          "${persistHome}/.local/share/containers"
          "${persistHome}/.cache"
        ];
        description = "Heavy or regenerable paths excluded from off-device Restic backups.";
      };
      pruneOpts = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
        ];
        description = "Retention policy flags passed to `restic forget --prune`.";
      };
      timerConfig = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = {
          OnCalendar = "daily";
          Persistent = true;
          RandomizedDelaySec = "30m";
        };
        description = "Systemd timer schedule for Restic backups.";
      };
    };

    btrbkRemote = {
      target = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "ssh://backup.example.com/mnt/backups/cocoa";
        description = "Optional remote btrbk SSH target for @persist snapshot replication.";
      };
      sshIdentity = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/persist/secrets/btrbk-ssh-key";
        description = "SSH private key path used by btrbk to connect to btrbkRemote.target.";
      };
      targetPreserve = lib.mkOption {
        type = lib.types.str;
        default = "14d 4w 6m";
        description = "Retention policy for remote btrbk snapshots.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = resticEnabled || btrbkRemoteEnabled;
        message = "my.services.backup.enable requires either my.services.backup.restic.repository or my.services.backup.btrbkRemote.target.";
      }
      {
        assertion = !resticEnabled || cfg.restic.passwordFile != null;
        message = "my.services.backup.restic.repository requires my.services.backup.restic.passwordFile.";
      }
      {
        assertion = !btrbkRemoteEnabled || config.my.hardware.btrfsPersist.enable;
        message = "my.services.backup.btrbkRemote.target requires my.hardware.btrfsPersist.enable.";
      }
    ];

    services.restic.backups.persist = lib.mkIf resticEnabled {
      inherit (cfg.restic)
        repository
        passwordFile
        environmentFile
        paths
        exclude
        pruneOpts
        timerConfig
        ;
      initialize = true;
    };

    services.btrbk.instances.persist.settings = lib.mkIf btrbkRemoteEnabled (
      {
        target_preserve = cfg.btrbkRemote.targetPreserve;
        volume."/btrfs".subvolume."@persist".target = cfg.btrbkRemote.target;
      }
      // lib.optionalAttrs (cfg.btrbkRemote.sshIdentity != null) {
        ssh_identity = cfg.btrbkRemote.sshIdentity;
      }
    );
  };
}
