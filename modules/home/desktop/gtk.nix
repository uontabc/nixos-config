{ osConfig, ... }:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  cursorSettings = ''
    [Icon Theme]
    Inherits=${theme.cursorName}
  '';
  gtkSettings = ''
    [Settings]
    gtk-theme-name=adw-gtk3
    gtk-icon-theme-name=${theme.icons}
    gtk-font-name=${theme.fonts.sans} ${toString theme.fonts.size}
    gtk-cursor-theme-name=${theme.cursorName}
    gtk-cursor-theme-size=${toString theme.cursorSize}
    gtk-application-prefer-dark-theme=false
  '';
  gtkCss = ''
    @define-color accent_color ${c.blue};
    @define-color accent_bg_color ${c.blue};
    @define-color accent_fg_color #ffffff;
    @define-color destructive_bg_color ${c.red};
    @define-color destructive_fg_color #ffffff;
    @define-color error_bg_color ${c.red};
    @define-color error_fg_color #ffffff;
    @define-color window_bg_color ${c.base};
    @define-color window_fg_color ${c.text};
    @define-color view_bg_color ${c.base};
    @define-color view_fg_color ${c.text};
    @define-color headerbar_bg_color ${c.surface0};
    @define-color headerbar_fg_color ${c.text};
    @define-color headerbar_backdrop_color @window_bg_color;
    @define-color popover_bg_color ${c.surface0};
    @define-color popover_fg_color ${c.text};
    @define-color card_bg_color ${c.surface0};
    @define-color card_fg_color ${c.text};
    @define-color dialog_bg_color ${c.base};
    @define-color dialog_fg_color ${c.text};
    @define-color sidebar_bg_color ${c.surface0};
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
in
{
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-light";
    gtk-theme = "adw-gtk3";
    icon-theme = theme.icons;
    cursor-theme = theme.cursorName;
    cursor-size = theme.cursorSize;
    font-name = "${theme.fonts.sans} ${toString theme.fonts.size}";
    document-font-name = "${theme.fonts.sans} ${toString theme.fonts.size}";
    monospace-font-name = "${theme.fonts.mono} ${toString theme.fonts.size}";
  };

  home.file = {
    # Legacy Xcursor clients requesting the "default" theme.
    ".icons/default/index.theme".text = cursorSettings;
    # GTK 2 fallback for older launchers that ignore gtk-3.0/settings.ini.
    ".gtkrc-2.0".text = ''
      gtk-theme-name="${theme.gtkName}"
      gtk-icon-theme-name="${theme.icons}"
      gtk-font-name="${theme.fonts.sans} ${toString theme.fonts.size}"
      gtk-cursor-theme-name="${theme.cursorName}"
      gtk-cursor-theme-size=${toString theme.cursorSize}
    '';
  };

  xdg.dataFile."icons/default/index.theme".text = cursorSettings;

  xdg.configFile = {
    "gtk-3.0/settings.ini".text = gtkSettings;
    "gtk-4.0/settings.ini".text = gtkSettings;
    "gtk-3.0/gtk.css".text = gtkCss;
    "gtk-4.0/gtk.css".text = gtkCss;
    "xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
  };
}
