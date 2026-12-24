{
  config,
  inputs,
  lib,
  osConfig,
  ...
}:
let
  mandaraEnabled = osConfig.my.desktop.mandara.enable;
  mandaraBin = lib.getExe osConfig.programs.mandara.package;
  inherit (config.lib.niri.actions) spawn;
  noRepeat = action: {
    repeat = false;
    inherit action;
  };
in
{
  imports = [ inputs.mandara.homeManagerModules.default ];

  config = lib.mkIf mandaraEnabled {
    # Leave `programs.mandara.settings` empty so Mandara Studio edits ~/.config/mandara/config.toml live.
    programs.mandara = {
      enable = true;
      package = osConfig.programs.mandara.package;
      systemd.enable = true;
    };

    programs.niri.settings.binds = lib.mkIf osConfig.my.desktop.niri.enable {
      "Mod+D" = noRepeat (spawn mandaraBin "msg" "launcher" "toggle");
      "Mod+V" = noRepeat (spawn mandaraBin "msg" "panel" "toggle" "clipboard");
      "Mod+W" = noRepeat (spawn mandaraBin "msg" "wallpaper" "picker" "toggle");
      "Mod+Shift+W" = noRepeat (spawn mandaraBin "msg" "theme" "mode" "toggle");
      "Mod+Shift+S" = noRepeat (spawn mandaraBin "msg" "screenshot" "region");
      "Mod+Shift+R" = noRepeat (spawn mandaraBin "msg" "record" "toggle");
      "Mod+Shift+C" = noRepeat (spawn mandaraBin "msg" "color-picker" "pick");
      "Mod+Shift+N" = noRepeat (spawn mandaraBin "msg" "nightlight" "toggle");
      "Mod+Comma" = noRepeat (spawn mandaraBin "studio");
      "Mod+Shift+E" = noRepeat (spawn mandaraBin "msg" "session" "menu" "toggle");
    };
  };
}
