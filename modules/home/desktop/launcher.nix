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
  isDark = theme.style == "dark";
  vicinae = lib.getExe pkgs.vicinae;
  inherit (config.lib.niri.actions) spawn;
in
lib.mkIf osConfig.my.desktop.niri.enable {
  programs.vicinae = {
    enable = true;
    package = pkgs.vicinae;
    mutableSettings = true;
    systemd = {
      enable = true;
      autoStart = true;
      target = "graphical-session.target";
    };

    themes.${theme.name} = {
      meta = {
        name = theme.displayName;
        description = "${theme.displayName} palette for Vicinae";
        variant = theme.style;
        inherits = if isDark then "vicinae-dark" else "vicinae-light";
      };

      colors = {
        core = {
          background = theme.bg;
          foreground = theme.fg;
          secondary_background = theme.surface;
          border = theme.border;
          accent = theme.accent;
          accent_foreground = theme.bg;
        };
        main_window = {
          border = theme.border;
          footer.background = theme.surface;
        };
        accents = {
          blue = c.blue;
          green = c.green;
          magenta = c.pink;
          orange = c.peach;
          purple = c.mauve;
          red = c.red;
          yellow = c.yellow;
          cyan = c.teal;
        };
        text = {
          default = theme.fg;
          muted = c.subtext0;
          danger = c.red;
          success = c.green;
          placeholder = c.overlay1;
          selection = {
            background = theme.accent;
            foreground = theme.bg;
          };
          links = {
            default = c.blue;
            visited = c.mauve;
          };
        };
        input = {
          border = theme.border;
          border_focus = theme.accent;
          border_error = c.red;
        };
        list.item = {
          hover = {
            foreground = theme.fg;
            secondary_foreground = c.subtext0;
          };
          selection = {
            background = c.selection;
            foreground = theme.fg;
            secondary_background = c.surface1;
            secondary_foreground = c.subtext1;
          };
        };
      };
    };

    settings = {
      telemetry.system_info = false;
      tray.enabled = false;
      updates.show_notice = false;
      search_files_in_root = false;
      pop_to_root_on_close = true;
      font.normal = {
        family = theme.fonts.sans;
        size = theme.fonts.size;
      };
      theme =
        if config.my.dynamicTheme.enable then
          {
            light = {
              name = "matugen";
              icon_theme = "auto";
            };
            dark = {
              name = "matugen";
              icon_theme = "auto";
            };
          }
        else
          {
            light = {
              name = theme.name;
              icon_theme = theme.icons;
            };
            dark = {
              name = theme.name;
              icon_theme = theme.icons;
            };
          };
      launcher_window = {
        material = "none";
        rounding = 10;
        client_side_decorations = {
          enabled = true;
          border_width = 1;
        };
        layer_shell = {
          enabled = true;
          layer = "top";
          keyboard_interactivity = "exclusive";
        };
      };
      favorites = [ "clipboard:history" ];
    };
  };

  programs.niri.settings.binds = {
    "Mod+D".action = spawn vicinae "toggle";
    "Mod+V".action = spawn vicinae "deeplink" "vicinae://launch/clipboard/history?toggle=true";
  };
}
