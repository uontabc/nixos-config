{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  stripHash = lib.removePrefix "#";

  # zen-browser-flake's default release channel currently ships zen-beta.desktop as its desktop entry.
  mimeDefaults = lib.mergeAttrsList (
    lib.mapAttrsToList (desktop: types: lib.genAttrs types (_: desktop)) {
      "zen-beta.desktop" = [
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "text/html"
        "application/xhtml+xml"
      ];
      "org.telegram.desktop.desktop" = [
        "x-scheme-handler/tg"
        "x-scheme-handler/tonsite"
        "x-scheme-handler/ton"
      ];
      "org.gnome.Nautilus.desktop" = [ "inode/directory" ];
      "org.gnome.Loupe.desktop" = [
        "image/png"
        "image/jpeg"
        "image/webp"
        "image/gif"
        "image/bmp"
        "image/svg+xml"
        "image/avif"
        "image/tiff"
        "image/jxl"
      ];
      "mpv.desktop" = [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/quicktime"
        "video/x-msvideo"
        "video/mpeg"
        "audio/mpeg"
        "audio/flac"
        "audio/ogg"
        "audio/wav"
        "audio/mp4"
        "audio/x-opus+ogg"
      ];
      "org.pwmt.zathura.desktop" = [ "application/pdf" ];
      "code.desktop" = [ "text/plain" ];
      "org.gnome.FileRoller.desktop" = [
        "application/zip"
        "application/x-tar"
        "application/gzip"
        "application/x-xz"
        "application/zstd"
        "application/x-bzip2"
        "application/x-7z-compressed"
        "application/vnd.rar"
        "application/x-compressed-tar"
      ];
    }
  );
in
lib.mkMerge [
  (lib.mkIf osConfig.my.desktop.apps.enable {
    programs.mpv = {
      enable = true;
      scripts = with pkgs.mpvScripts; [
        mpris
        uosc
        thumbfast
      ];
      config = {
        vo = "gpu-next";
        gpu-api = "vulkan";
        gpu-context = "waylandvk";
        hwdec = "auto-safe";
        keep-open = true;
        save-position-on-quit = true;
        osc = false;
        osd-bar = false;
        border = false;
        slang = "zh,chs,sc,zho,en";
        sub-auto = "fuzzy";
        screenshot-directory = "~/Pictures/Screenshots";
      };
    };

    programs.zathura = {
      enable = true;
      options = {
        font = "${theme.fonts.sans} ${toString theme.fonts.size}";
        selection-clipboard = "clipboard";
        adjust-open = "best-fit";
        window-title-basename = true;
        statusbar-home-tilde = true;
        scroll-step = 80;
        zoom-step = 10;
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
    };
  })

  (lib.mkIf osConfig.my.desktop.gaming.enable {
    xdg.configFile."MangoHud/MangoHud.conf".text = ''
      # Compact Nord HUD, hidden by default (toggle with Right Shift + F12).
      no_display
      toggle_hud=Shift_R+F12
      horizontal
      hud_no_margin
      position=top-left
      font_size=18
      background_alpha=0.75
      round_corners=8
      background_color=${stripHash c.base}
      text_color=${stripHash c.text}
      gpu_color=${stripHash c.green}
      cpu_color=${stripHash c.blue}
      vram_color=${stripHash c.mauve}
      ram_color=${stripHash c.yellow}
      frametime_color=${stripHash c.peach}
      fps
      frametime=0
      frame_timing
      gpu_stats
      gpu_temp
      cpu_stats
      cpu_temp
      vram
      ram
    '';
  })
]
