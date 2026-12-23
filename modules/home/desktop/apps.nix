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
lib.mkIf osConfig.my.desktop.apps.enable {
  home.packages = lib.optional dynamicTheme.enable pkgs.zathura;

  programs.mpv = {
    enable = true;
    scripts = [ pkgs.mpvScripts.mpris ];
    config = {
      vo = "gpu-next";
      gpu-context = "wayland";
      hwdec = "auto-safe";
      keep-open = true;
      save-position-on-quit = true;
      osc = true;
    };
  };

  programs.zathura = lib.mkIf (!dynamicTheme.enable) {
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

  xdg.configFile = {
    "xdg-terminals.list".text = "com.mitchellh.ghostty.desktop\n";
    "mimeapps.list".text = lib.generators.toINI { } {
      "Default Applications" = mimeDefaults;
      "Added Associations" = lib.mapAttrs (_: desktop: "${desktop};") mimeDefaults;
    };
  }
  // lib.optionalAttrs dynamicTheme.enable {
    "zathura/zathurarc".source = config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/zathurarc";
  };
}
