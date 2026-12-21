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
  adwTheme = if isDark then "adw-gtk3-dark" else "adw-gtk3";
  accentFg = if isDark then c.base else "#ffffff";

  mkQtPalette =
    {
      text,
      highlight,
      highlightedText,
    }:
    lib.concatStringsSep ", " [
      text # 0: WindowText
      c.surface0 # 1: Button
      (if isDark then c.surface2 else c.base) # 2: Light
      (if isDark then c.surface1 else c.surface0) # 3: Midlight
      (if isDark then c.crust else c.overlay0) # 4: Dark
      c.overlay0 # 5: Mid
      text # 6: Text
      c.text # 7: BrightText
      text # 8: ButtonText
      (if isDark then c.mantle else c.base) # 9: Base
      (if isDark then c.base else c.mantle) # 10: Window
      (if isDark then c.crust else c.overlay1) # 11: Shadow
      highlight # 12: Highlight
      highlightedText # 13: HighlightedText
      c.sky # 14: Link
      c.mauve # 15: LinkVisited
      c.surface0 # 16: AlternateBase
      c.base # 17: NoRole
      (if isDark then c.surface1 else c.surface0) # 18: ToolTipBase
      c.text # 19: ToolTipText
      c.subtext0 # 20: PlaceholderText
    ];

  qtColorScheme = ''
    [ColorScheme]
    active_colors=${
      mkQtPalette {
        text = c.text;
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
        text = c.text;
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

  gtkSettings = ''
    [Settings]
    gtk-theme-name=${adwTheme}
    gtk-icon-theme-name=${theme.icons}
    gtk-font-name=${theme.fonts.sans} ${toString theme.fonts.size}
    gtk-cursor-theme-name=${theme.cursorName}
    gtk-cursor-theme-size=${toString theme.cursorSize}
    gtk-application-prefer-dark-theme=${lib.boolToString isDark}
  '';

  gtkCss = ''
    @define-color accent_color ${theme.accent};
    @define-color accent_bg_color ${theme.accent};
    @define-color accent_fg_color ${accentFg};
    @define-color destructive_bg_color ${c.red};
    @define-color destructive_fg_color ${accentFg};
    @define-color error_bg_color ${c.red};
    @define-color error_fg_color ${accentFg};
    @define-color window_bg_color ${c.base};
    @define-color window_fg_color ${c.text};
    @define-color view_bg_color ${c.base};
    @define-color view_fg_color ${c.text};
    @define-color headerbar_bg_color ${c.mantle};
    @define-color headerbar_fg_color ${c.text};
    @define-color headerbar_backdrop_color @window_bg_color;
    @define-color popover_bg_color ${c.surface0};
    @define-color popover_fg_color ${c.text};
    @define-color card_bg_color ${c.surface0};
    @define-color card_fg_color ${c.text};
    @define-color dialog_bg_color ${c.base};
    @define-color dialog_fg_color ${c.text};
    @define-color sidebar_bg_color ${c.mantle};
    @define-color sidebar_fg_color ${c.text};
    @define-color sidebar_backdrop_color @window_bg_color;
    @define-color sidebar_border_color ${c.overlay0};
    @define-color secondary_sidebar_bg_color ${c.base};
    @define-color secondary_sidebar_fg_color ${c.text};
    @define-color theme_selected_bg_color @accent_bg_color;
    @define-color theme_selected_fg_color @accent_fg_color;
    @define-color theme_unfocused_fg_color @window_fg_color;
    @define-color theme_unfocused_text_color @view_fg_color;
    @define-color theme_unfocused_bg_color @window_bg_color;
    @define-color theme_unfocused_base_color @window_bg_color;
    @define-color theme_unfocused_selected_bg_color @accent_bg_color;
    @define-color theme_unfocused_selected_fg_color @accent_fg_color;
  '';
  dynamicTheme = config.my.dynamicTheme;
  mkLink = file: {
    source = config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/${file}";
  };
in
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = if isDark then "prefer-dark" else "prefer-light";
    gtk-theme = adwTheme;
    icon-theme = theme.icons;
    cursor-theme = theme.cursorName;
    cursor-size = theme.cursorSize;
    font-name = "${theme.fonts.sans} ${toString theme.fonts.size}";
    document-font-name = "${theme.fonts.sans} ${toString theme.fonts.size}";
    monospace-font-name = "${theme.fonts.mono} ${toString theme.fonts.size}";
  };

  home.file = {
    ".icons/default/index.theme".text = cursorSettings;
    ".gtkrc-2.0" =
      if dynamicTheme.enable then
        mkLink "gtkrc-2.0"
      else
        {
          text = ''
            gtk-theme-name="${theme.gtkName}"
            gtk-icon-theme-name="${theme.icons}"
            gtk-font-name="${theme.fonts.sans} ${toString theme.fonts.size}"
            gtk-cursor-theme-name="${theme.cursorName}"
            gtk-cursor-theme-size=${toString theme.cursorSize}
          '';
        };
  };

  xdg.dataFile."icons/default/index.theme".text = cursorSettings;

  xdg.configFile =
    if dynamicTheme.enable then
      {
        "gtk-3.0/settings.ini" = mkLink "gtk-settings.ini";
        "gtk-4.0/settings.ini" = mkLink "gtk-settings.ini";
        "gtk-3.0/gtk.css" = mkLink "gtk-colors.css";
        "gtk-4.0/gtk.css" = mkLink "gtk-colors.css";
        "qt5ct/colors/dynamic.conf" = mkLink "qtct-colors.conf";
        "qt6ct/colors/dynamic.conf" = mkLink "qtct-colors.conf";
        "qt5ct/qt5ct.conf" = mkLink "qt5ct.conf";
        "qt6ct/qt6ct.conf" = mkLink "qt6ct.conf";
      }
    else
      {
        "gtk-3.0/settings.ini".text = gtkSettings;
        "gtk-4.0/settings.ini".text = gtkSettings;
        "gtk-3.0/gtk.css".text = gtkCss;
        "gtk-4.0/gtk.css".text = gtkCss;
        "qt5ct/colors/${theme.name}.conf".text = qtColorScheme;
        "qt6ct/colors/${theme.name}.conf".text = qtColorScheme;
        "qt5ct/qt5ct.conf".text = mkQtCtConf "qt5ct";
        "qt6ct/qt6ct.conf".text = mkQtCtConf "qt6ct";
      };
}
