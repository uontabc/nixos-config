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
    gtk-font-name=${sansFont}
    gtk-cursor-theme-name=${theme.cursorName}
    gtk-cursor-theme-size=${toString theme.cursorSize}
    gtk-application-prefer-dark-theme=${lib.boolToString isDark}
  '';

  colorGroup = keys: value: lib.genAttrs keys (_: value);
  mkGtkCss =
    attrs: lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "@define-color ${k} ${v};") attrs);

  gtkCss = ''
    ${mkGtkCss (
      lib.mergeAttrsList [
        (colorGroup [ "accent_color" "accent_bg_color" ] theme.accent)
        (colorGroup [ "accent_fg_color" "destructive_fg_color" "error_fg_color" ] accentFg)
        (colorGroup [ "destructive_bg_color" "error_bg_color" ] c.red)
        (colorGroup [ "window_bg_color" "view_bg_color" "dialog_bg_color" ] c.base)
        (colorGroup [ "headerbar_bg_color" "sidebar_bg_color" ] c.mantle)
        (colorGroup [ "popover_bg_color" "card_bg_color" ] c.surface1)
        (colorGroup [ "window_fg_color" "view_fg_color" "headerbar_fg_color" ] c.text)
        (colorGroup [ "popover_fg_color" "card_fg_color" "dialog_fg_color" ] c.text)
        (colorGroup [ "sidebar_fg_color" "secondary_sidebar_fg_color" ] c.text)
        {
          secondary_sidebar_bg_color = c.base;
          sidebar_border_color = c.overlay0;
        }
      ]
    )}
    ${mkGtkCss (
      lib.mergeAttrsList [
        (colorGroup [ "headerbar_backdrop_color" "sidebar_backdrop_color" ] "@window_bg_color")
        (colorGroup [ "theme_unfocused_bg_color" "theme_unfocused_base_color" ] "@window_bg_color")
        {
          theme_selected_bg_color = "@accent_bg_color";
          theme_selected_fg_color = "@accent_fg_color";
          theme_unfocused_fg_color = "@window_fg_color";
          theme_unfocused_text_color = "@view_fg_color";
          theme_unfocused_selected_bg_color = "@accent_bg_color";
          theme_unfocused_selected_fg_color = "@accent_fg_color";
        }
      ]
    )}
  '';
in
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = pick "prefer-dark" "prefer-light";
    gtk-theme = adwTheme;
    icon-theme = theme.icons;
    cursor-theme = theme.cursorName;
    cursor-size = theme.cursorSize;
    font-name = sansFont;
    document-font-name = sansFont;
    monospace-font-name = "${theme.fonts.mono} ${toString theme.fonts.size}";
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

  # Keep GTK settings.ini writable so Mandara's live dark/light mode sync can toggle GTK apps.
  my.writableConfig = {
    "gtk-3.0/settings.ini" = gtkSettings;
    "gtk-4.0/settings.ini" = gtkSettings;
  };

  xdg.configFile = {
    "gtk-3.0/gtk.css".text = gtkCss;
    "gtk-4.0/gtk.css".text = gtkCss;
    "qt5ct/colors/${theme.name}.conf".text = qtColorScheme;
    "qt6ct/colors/${theme.name}.conf".text = qtColorScheme;
    "qt5ct/qt5ct.conf".text = mkQtCtConf "qt5ct";
    "qt6ct/qt6ct.conf".text = mkQtCtConf "qt6ct";
  };
}
