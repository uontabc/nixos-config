{ osConfig, pkgs, ... }:
let
  theme = osConfig.my.theme;
in
{
  home.packages = with pkgs; [
    ashell
    fuzzel
    swaylock-effects
    swayidle
    swaybg
  ];

  xdg.configFile."ashell/config.toml".source =
    (pkgs.formats.toml { }).generate "ashell-config.toml"
      {
        log_level = "warn";
        position = "Top";
        outputs = "All";
        modules = {
          left = [ "Workspaces" ];
          center = [ "WindowTitle" ];
          right = [
            "SystemInfo"
            [
              "Clock"
              "Privacy"
              "Settings"
            ]
          ];
        };
        workspaces.visibility_mode = "MonitorSpecific";
        appearance = {
          style = "Islands";
          background_color = theme.bg;
          primary_color = theme.accent;
          text_color = theme.fg;
        };
      };
}
