{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.containers;
in
{
  options.my.services.containers.enable =
    lib.mkEnableOption "rootless Podman containers with Docker CLI compatibility and weekly auto-prune";

  config = lib.mkIf cfg.enable {
    virtualisation.containers.enable = true;
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings.dns_enabled = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
      };
    };

    # Deterministic subuid/subgid ranges for rootless Podman across impermanent boots.
    users.users.${config.my.user.name} = {
      subUidRanges = [
        {
          startUid = 100000;
          count = 65536;
        }
      ];
      subGidRanges = [
        {
          startGid = 100000;
          count = 65536;
        }
      ];
    };

    environment.systemPackages = [ pkgs.podman-compose ];
  };
}
