{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.greetd;
  sessionCmd =
    if config.my.desktop.niri.enable then
      "${config.programs.niri.package}/bin/niri-session"
    else
      "niri-session";
in
{
  options.my.desktop.greetd.enable = lib.mkEnableOption "greetd login manager with tuigreet";

  config = lib.mkIf cfg.enable {
    services.greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd ${sessionCmd}";
          user = "greeter";
        };
      };
    };

    security.pam.services.greetd.enableGnomeKeyring = true;

    systemd.services.greetd.serviceConfig = {
      Type = "idle";
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal";
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = true;
    };
  };
}
