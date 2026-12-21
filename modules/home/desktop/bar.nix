{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  dynamicTheme = config.my.dynamicTheme;
  swaylock = lib.getExe pkgs.swaylock-effects;
  pgrep = "${pkgs.procps}/bin/pgrep";
  lockIfUnlocked = "${pkgs.bash}/bin/sh -c '${pgrep} -x swaylock >/dev/null || exec ${swaylock} -f'";
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
in
lib.mkIf osConfig.my.desktop.niri.enable {
  home.packages = [ pkgs.ashell ];

  xdg.configFile."ashell/config.toml".source =
    if dynamicTheme.enable then
      config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/ashell.toml"
    else
      (pkgs.formats.toml { }).generate "ashell-config.toml" {
        logging.level = "warn";
        position = "Top";
        outputs = "All";
        modules = {
          left = [ "Workspaces" ];
          center = [ "WindowTitle" ];
          right = [
            "SystemInfo"
            "Notifications"
            [
              "Tempo"
              "Privacy"
              "Settings"
            ]
          ];
        };
        workspaces.visibility_mode = "MonitorSpecific";
        notifications = {
          toast = true;
          toast_timeout = 5000;
          show_bodies = true;
        };
        settings = {
          lock_cmd = lockIfUnlocked;
          logout_cmd = "${niriBin} msg action quit --skip-confirmation";
          audio_sinks_more_cmd = "pavucontrol";
          audio_sources_more_cmd = "pavucontrol";
        };
        osd = {
          enabled = true;
          show_volume_percentage = true;
          show_brightness_percentage = true;
        };
        appearance = {
          font_name = theme.fonts.sans;
          bar.surface = "transparent";
          background_color = theme.bg;
          primary_color = theme.accent;
          success_color = c.green;
          warning_color = c.yellow;
          danger_color = c.red;
          text_color = theme.fg;
        };
      };
}
