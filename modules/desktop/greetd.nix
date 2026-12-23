{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop;
  sessionCmd =
    if cfg.niri.enable then "${config.programs.niri.package}/bin/niri-session" else "niri-session";
in
{
  options.my.desktop.greetd.enable = lib.mkEnableOption "greetd login manager with tuigreet";

  # Login manager: greetd + tuigreet launching niri-session.
  config = lib.mkIf cfg.greetd.enable {
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session = {
        command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd ${sessionCmd}";
        user = "greeter";
      };
    };

    security.pam.services.greetd.enableGnomeKeyring = true;
  };
}
