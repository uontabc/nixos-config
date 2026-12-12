{ lib, osConfig, ... }:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  isDark = theme.style == "dark";
  adwTheme = if isDark then "adw-gtk3-dark" else "adw-gtk3";
  accentFg = if isDark then c.base else "#ffffff";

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
    @define-color accent_color ${c.blue};
    @define-color accent_bg_color ${c.blue};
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
  mimeDefaults = {
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "text/html" = "zen-beta.desktop";
    "application/xhtml+xml" = "zen-beta.desktop";
    "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
    "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
    "x-scheme-handler/ton" = "org.telegram.desktop.desktop";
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
    ".gtkrc-2.0".text = ''
      gtk-theme-name="${theme.gtkName}"
      gtk-icon-theme-name="${theme.icons}"
      gtk-font-name="${theme.fonts.sans} ${toString theme.fonts.size}"
      gtk-cursor-theme-name="${theme.cursorName}"
      gtk-cursor-theme-size=${toString theme.cursorSize}
    '';
  };

  xdg.dataFile = {
    "icons/default/index.theme".text = cursorSettings;
    "fcitx5/rime/default.custom.yaml".text = ''
      patch:
        __include: wanxiang_suggested_default:/
    '';
  };

  xdg.configFile = {
    "gtk-3.0/settings.ini".text = gtkSettings;
    "gtk-4.0/settings.ini".text = gtkSettings;
    "gtk-3.0/gtk.css".text = gtkCss;
    "gtk-4.0/gtk.css".text = gtkCss;
    "xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
    "mimeapps.list".text = lib.generators.toINI { } {
      "Default Applications" = mimeDefaults;
      "Added Associations" = lib.mapAttrs (_: desktop: "${desktop};") mimeDefaults;
    };
    # Avoid intercepting Ctrl+Alt+H/J used by Ghostty split navigation.
    "fcitx5/conf/keyboard.conf".text = lib.generators.toINI { } {
      "Hint Trigger"."0" = "Control+Alt+Shift+H";
      "One Time Hint Trigger"."0" = "Control+Alt+Shift+J";
    };
    "fcitx5/conf/classicui.conf".text = lib.generators.toINIWithGlobalSection { } {
      globalSection = {
        Theme = theme.fcitxName;
        DarkTheme = "deepinExp-dark";
        UseDarkTheme = if isDark then "True" else "False";
        UseAccentColor = "False";
        Font = "${theme.fonts.sans} ${toString theme.fonts.size}";
      };
      sections = { };
    };
  };

  # Fcitx5 rewrites its active input method list; keep the seeded profile writable.
  my.writableConfig."fcitx5/profile" = lib.generators.toINI { } {
    "Groups/0" = {
      Name = "Default";
      "Default Layout" = "us";
      DefaultIM = "rime";
    };
    "Groups/0/Items/0".Name = "keyboard-us";
    "Groups/0/Items/1".Name = "rime";
    GroupOrder."0" = "Default";
  };
}
