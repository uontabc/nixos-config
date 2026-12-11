{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop;
  theme = config.my.theme;
  c = theme.colors;
  # GTK 2 has no CSS support; expose the Bluney Light palette via gtkrc for legacy apps.
  gtk2Theme = pkgs.writeTextDir "share/themes/${theme.gtkName}/gtk-2.0/gtkrc" ''
    gtk-color-scheme = "fg_color:${c.text}\nbg_color:${c.base}\ntext_color:${c.text}\nbase_color:${c.base}\nselected_fg_color:${c.base}\nselected_bg_color:${c.blue}\ninsensitive_fg_color:${c.subtext0}\ninsensitive_bg_color:${c.surface0}"
    style "bluney" {
      fg[NORMAL] = "${c.text}"
      fg[ACTIVE] = "${c.text}"
      fg[PRELIGHT] = "${c.text}"
      fg[SELECTED] = "${c.base}"
      fg[INSENSITIVE] = "${c.subtext0}"
      bg[NORMAL] = "${c.base}"
      bg[ACTIVE] = "${c.surface0}"
      bg[PRELIGHT] = "${c.surface0}"
      bg[SELECTED] = "${c.blue}"
      bg[INSENSITIVE] = "${c.surface0}"
      text[NORMAL] = "${c.text}"
      text[ACTIVE] = "${c.text}"
      text[PRELIGHT] = "${c.text}"
      text[SELECTED] = "${c.base}"
      text[INSENSITIVE] = "${c.subtext0}"
      base[NORMAL] = "${c.base}"
      base[ACTIVE] = "${c.surface0}"
      base[PRELIGHT] = "${c.surface0}"
      base[SELECTED] = "${c.blue}"
      base[INSENSITIVE] = "${c.surface0}"
    }
    class "*" style "bluney"
  '';
in
{
  options.my.desktop.enable = lib.mkEnableOption "desktop foundation (PipeWire, fonts, Fcitx5, Polkit, portals, and theming)";

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

    fonts = {
      packages = with pkgs; [
        nur.repos.shadowrz.hanekokoro-sans
        nur.repos.shadowrz.hanekokoro-mono
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
      ];
      fontconfig = {
        enable = true;
        # Steam and older Wine / Proton titles also read the 32-bit font cache.
        cache32Bit = true;
        defaultFonts = {
          monospace = [
            theme.fonts.mono
            theme.fonts.cjkMono
            theme.fonts.symbols
          ];
          sansSerif = [
            theme.fonts.sans
            theme.fonts.cjk
            theme.fonts.symbols
          ];
          serif = [
            "Noto Serif"
            "Noto Serif CJK SC"
          ];
          emoji = [ "Noto Color Emoji" ];
        };
        # Keep Latin families ahead of CJK fallbacks in Chinese locales.
        localConf = ''
          <fontconfig>
            ${lib.concatStringsSep "\n" (
              lib.mapAttrsToList
                (family: fonts: ''
                  <alias binding="strong">
                    <family>${family}</family>
                    <prefer>
                      ${lib.concatMapStringsSep "\n" (font: "<family>${font}</family>") fonts}
                    </prefer>
                  </alias>
                '')
                {
                  sans-serif = config.fonts.fontconfig.defaultFonts.sansSerif;
                  inherit (config.fonts.fontconfig.defaultFonts) monospace serif;
                }
            )}
          </fontconfig>
        '';
      };
    };

    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        waylandFrontend = true;
        addons = [
          pkgs.fcitx5-deepinlike-theme
          (pkgs.fcitx5-rime.override {
            rimeDataPkgs = with pkgs; [
              rime-data
              rime-wanxiang
            ];
          })
        ];
      };
    };
    # Expose share/fcitx5 via XDG_DATA_DIRS so candidate popups discover the custom theme.
    environment.pathsToLink = [ "/share/fcitx5" ];

    xdg.portal = {
      enable = true;
      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
        xdg-desktop-portal-gnome
      ];
      config.niri = lib.mkDefault {
        default = [
          "gnome"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Access" = [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
        "org.freedesktop.impl.portal.Notification" = [ "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };

    programs.dconf.enable = true;
    services.gnome.gnome-keyring.enable = true;
    services.gvfs.enable = true;
    services.udisks2.enable = true;
    qt.enable = true;

    environment.systemPackages = with pkgs; [
      gtk2Theme
      adw-gtk3
      tela-icon-theme
      bibata-cursors
      fcitx5-deepinlike-theme
      lxqt.lxqt-policykit
      xdg-terminal-exec
      xdg-utils
      brightnessctl
      playerctl
    ];

    environment.sessionVariables = {
      TERMINAL = "ghostty";
      XCURSOR_THEME = theme.cursorName;
      XCURSOR_SIZE = toString theme.cursorSize;
      SDL_IM_MODULE = "fcitx";
      GLFW_IM_MODULE = "ibus";
    };
  };
}
