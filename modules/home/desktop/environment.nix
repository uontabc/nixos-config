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
  appsEnabled = osConfig.my.desktop.apps.enable;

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
  # zen-browser-flake's default release channel currently ships zen-beta.desktop as its desktop entry.
  mimeDefaults = {
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "text/html" = "zen-beta.desktop";
    "application/xhtml+xml" = "zen-beta.desktop";
    "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
    "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
    "x-scheme-handler/ton" = "org.telegram.desktop.desktop";
    "inode/directory" = "org.gnome.Nautilus.desktop";
    "image/png" = "org.gnome.Loupe.desktop";
    "image/jpeg" = "org.gnome.Loupe.desktop";
    "image/webp" = "org.gnome.Loupe.desktop";
    "image/gif" = "org.gnome.Loupe.desktop";
    "image/bmp" = "org.gnome.Loupe.desktop";
    "image/svg+xml" = "org.gnome.Loupe.desktop";
    "image/avif" = "org.gnome.Loupe.desktop";
    "image/tiff" = "org.gnome.Loupe.desktop";
    "image/jxl" = "org.gnome.Loupe.desktop";
    "video/mp4" = "mpv.desktop";
    "video/x-matroska" = "mpv.desktop";
    "video/webm" = "mpv.desktop";
    "video/quicktime" = "mpv.desktop";
    "video/x-msvideo" = "mpv.desktop";
    "video/mpeg" = "mpv.desktop";
    "audio/mpeg" = "mpv.desktop";
    "audio/flac" = "mpv.desktop";
    "audio/ogg" = "mpv.desktop";
    "audio/wav" = "mpv.desktop";
    "audio/mp4" = "mpv.desktop";
    "audio/x-opus+ogg" = "mpv.desktop";
    "application/pdf" = "org.pwmt.zathura.desktop";
    "application/zip" = "org.gnome.FileRoller.desktop";
    "application/x-tar" = "org.gnome.FileRoller.desktop";
    "application/gzip" = "org.gnome.FileRoller.desktop";
    "application/x-xz" = "org.gnome.FileRoller.desktop";
    "application/zstd" = "org.gnome.FileRoller.desktop";
    "application/x-bzip2" = "org.gnome.FileRoller.desktop";
    "application/x-7z-compressed" = "org.gnome.FileRoller.desktop";
    "application/vnd.rar" = "org.gnome.FileRoller.desktop";
    "application/x-compressed-tar" = "org.gnome.FileRoller.desktop";
  };
in
{
  programs.mpv = lib.mkIf appsEnabled {
    enable = true;
    config = {
      vo = "gpu-next";
      gpu-context = "wayland";
      hwdec = "auto-safe";
      keep-open = true;
      save-position-on-quit = true;
      osc = true;
    };
  };

  programs.zathura = lib.mkIf appsEnabled {
    enable = true;
    options = {
      font = "${theme.fonts.sans} ${toString theme.fonts.size}";
      selection-clipboard = "clipboard";
      recolor = false;
      recolor-keephue = true;
      default-bg = c.base;
      default-fg = c.text;
      statusbar-bg = c.mantle;
      statusbar-fg = c.text;
      inputbar-bg = c.mantle;
      inputbar-fg = c.text;
      notification-bg = c.surface0;
      notification-fg = c.text;
      notification-error-bg = c.red;
      notification-error-fg = c.base;
      notification-warning-bg = c.yellow;
      notification-warning-fg = c.base;
      highlight-color = c.yellow;
      highlight-active-color = theme.accent;
      completion-bg = c.surface0;
      completion-fg = c.text;
      completion-highlight-bg = theme.accent;
      completion-highlight-fg = c.base;
      recolor-lightcolor = c.base;
      recolor-darkcolor = c.text;
      index-bg = c.base;
      index-fg = c.text;
      index-active-bg = theme.accent;
      index-active-fg = c.base;
    };
  };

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

  xdg.configFile = lib.mkMerge [
    {
      "gtk-3.0/settings.ini".text = gtkSettings;
      "gtk-4.0/settings.ini".text = gtkSettings;
      "gtk-3.0/gtk.css".text = gtkCss;
      "gtk-4.0/gtk.css".text = gtkCss;
      "qt5ct/colors/${theme.name}.conf".text = qtColorScheme;
      "qt6ct/colors/${theme.name}.conf".text = qtColorScheme;
      "qt5ct/qt5ct.conf".text = mkQtCtConf "qt5ct";
      "qt6ct/qt6ct.conf".text = mkQtCtConf "qt6ct";
      # Avoid intercepting Ctrl+Alt+H/J used by Ghostty split navigation.
      "fcitx5/conf/keyboard.conf".text = lib.generators.toINI { } {
        "Hint Trigger"."0" = "Control+Alt+Shift+H";
        "One Time Hint Trigger"."0" = "Control+Alt+Shift+J";
      };
      "fcitx5/conf/classicui.conf".text = lib.generators.toINIWithGlobalSection { } {
        globalSection = {
          "Vertical Candidate List" = "False";
          PerScreenDPI = "True";
          Theme = theme.fcitxName;
          DarkTheme = if isDark then theme.fcitxName else "macOS-dark";
          UseDarkTheme = if isDark then "True" else "False";
          UseAccentColor = "False";
          Font = "${theme.fonts.sans} ${toString theme.fonts.size}";
        };
        sections = { };
      };
    }

    (lib.mkIf appsEnabled {
      "xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
      "mimeapps.list".text = lib.generators.toINI { } {
        "Default Applications" = mimeDefaults;
        "Added Associations" = lib.mapAttrs (_: desktop: "${desktop};") mimeDefaults;
      };
    })
  ];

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
