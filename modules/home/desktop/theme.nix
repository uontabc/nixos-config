{
  config,
  lib,
  osConfig,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  isDark = theme.style == "dark";
  pick = dark: light: if isDark then dark else light;
  adwTheme = pick "adw-gtk3-dark" "adw-gtk3";
  accentFg = pick c.base "#ffffff";
  sansFont = "${theme.fonts.sans} ${toString theme.fonts.size}";

  mkQtPalette =
    {
      text,
      highlight,
      highlightedText,
    }:
    lib.concatStringsSep ", " [
      text # 0: WindowText
      c.surface0 # 1: Button
      (pick c.surface2 c.base) # 2: Light
      (pick c.surface1 c.surface0) # 3: Midlight
      (pick c.crust c.overlay0) # 4: Dark
      c.overlay0 # 5: Mid
      text # 6: Text
      c.text # 7: BrightText
      text # 8: ButtonText
      (pick c.mantle c.base) # 9: Base
      (pick c.base c.mantle) # 10: Window
      (pick c.crust c.overlay1) # 11: Shadow
      highlight # 12: Highlight
      highlightedText # 13: HighlightedText
      c.sky # 14: Link
      c.mauve # 15: LinkVisited
      c.surface0 # 16: AlternateBase
      c.base # 17: NoRole
      (pick c.surface1 c.surface0) # 18: ToolTipBase
      c.text # 19: ToolTipText
      c.subtext0 # 20: PlaceholderText
    ];

  qtColorScheme = ''
    [ColorScheme]
    active_colors=${
      mkQtPalette {
        inherit (c) text;
        highlight = theme.accent;
        highlightedText = accentFg;
      }
    }
    disabled_colors=${
      mkQtPalette {
        text = c.subtext0;
        highlight = c.surface1;
        highlightedText = c.subtext0;
      }
    }
    inactive_colors=${
      mkQtPalette {
        inherit (c) text;
        highlight = c.selection;
        highlightedText = c.text;
      }
    }
  '';

  mkQtCtConf = tool: ''
    [Appearance]
    color_scheme_path=${config.xdg.configHome}/${tool}/colors/${theme.name}.conf
    custom_palette=true
    icon_theme=${theme.icons}
    standard_dialogs=xdgdesktopportal
    style=Fusion

    [Fonts]
    fixed="${theme.fonts.mono},${toString theme.fonts.size},-1,5,50,0,0,0,0,0"
    general="${theme.fonts.sans},${toString theme.fonts.size},-1,5,50,0,0,0,0,0"
  '';

  cursorSettings = ''
    [Icon Theme]
    Inherits=${theme.cursorName}
  '';

  gtkBaseSettings = {
    gtk-theme-name = adwTheme;
    gtk-icon-theme-name = theme.icons;
    gtk-font-name = sansFont;
    gtk-cursor-theme-name = theme.cursorName;
    gtk-cursor-theme-size = theme.cursorSize;
    gtk-application-prefer-dark-theme = isDark;
    gtk-xft-antialias = 1;
    gtk-xft-hinting = 1;
    gtk-xft-hintstyle = "hintslight";
    gtk-xft-rgba = "rgb";
  };

  gtk3Settings = lib.generators.toINI { } { Settings = gtkBaseSettings; };
  gtk4Settings = lib.generators.toINI { } {
    Settings = gtkBaseSettings // {
      # Opt GTK4 out of unhinted fractional-metric layout so 1x LoDPI monitors stay sharp.
      gtk-font-rendering = "manual";
      gtk-hint-font-metrics = true;
    };
  };
in
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = pick "prefer-dark" "prefer-light";
    accent-color = "blue";
    gtk-theme = adwTheme;
    icon-theme = theme.icons;
    cursor-theme = theme.cursorName;
    cursor-size = theme.cursorSize;
    font-name = sansFont;
    document-font-name = sansFont;
    monospace-font-name = "${theme.fonts.mono} ${toString theme.fonts.size}";
    font-antialiasing = "rgba";
    font-hinting = "slight";
    font-rgba-order = "rgb";
    font-rendering = "manual";
  };

  home.file = {
    ".icons/default/index.theme".text = cursorSettings;
    ".gtkrc-2.0".text = ''
      gtk-theme-name="${theme.gtkName}"
      gtk-icon-theme-name="${theme.icons}"
      gtk-font-name="${sansFont}"
      gtk-cursor-theme-name="${theme.cursorName}"
      gtk-cursor-theme-size=${toString theme.cursorSize}
    '';
  };

  xdg.dataFile."icons/default/index.theme".text = cursorSettings;

  # Keep GTK settings.ini and qt5ct/qt6ct configs writable (persisted under ~/.config/{gtk-*,qt*ct})
  # and avoid pinning static dark-only gtk.css overrides so Mandara's live dark/light toggle
  # (Mod+Shift+W) and optional app-theme integrations switch cleanly without read-only conflicts.
  my.writableConfig = {
    "gtk-3.0/settings.ini" = gtk3Settings;
    "gtk-4.0/settings.ini" = gtk4Settings;
    "qt5ct/qt5ct.conf" = mkQtCtConf "qt5ct";
    "qt6ct/qt6ct.conf" = mkQtCtConf "qt6ct";
  };

  xdg.configFile = {
    "qt5ct/colors/${theme.name}.conf".text = qtColorScheme;
    "qt6ct/colors/${theme.name}.conf".text = qtColorScheme;
  };
}
