{ config, lib, ... }:
let
  cfg = config.my.services.docker;
in
{
  options.my.services.docker.enable = lib.mkEnableOption "Docker container engine";

  config = lib.mkIf cfg.enable {
    virtualisation.docker = {
      enable = true;
      enableOnBoot = true;
      logDriver = "local";
      daemon.settings = {
        "registry-mirrors" = lib.mkDefault [ "https://docker.m.daocloud.io" ];
        "live-restore" = true;
        "log-opts" = {
          "max-size" = "10m";
          "max-file" = "3";
        };
      };
    };

    # The NixOS Docker module inherits networking.proxy for the daemon.
    users.users.${config.my.user.name}.extraGroups = [ "docker" ];
  };
}
