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

  # GTK 2 has no CSS support; expose the shared theme palette via gtkrc for legacy apps.
  gtk2Theme = pkgs.writeTextDir "share/themes/${theme.gtkName}/gtk-2.0/gtkrc" ''
    gtk-color-scheme = "fg_color:${c.text}\nbg_color:${c.base}\ntext_color:${c.text}\nbase_color:${c.base}\nselected_fg_color:${c.base}\nselected_bg_color:${theme.accent}\ninsensitive_fg_color:${c.subtext0}\ninsensitive_bg_color:${c.surface0}"
    style "${theme.name}" {
      fg[NORMAL] = "${c.text}"
      fg[ACTIVE] = "${c.text}"
      fg[PRELIGHT] = "${c.text}"
      fg[SELECTED] = "${c.base}"
      fg[INSENSITIVE] = "${c.subtext0}"
      bg[NORMAL] = "${c.base}"
      bg[ACTIVE] = "${c.surface0}"
      bg[PRELIGHT] = "${c.surface0}"
      bg[SELECTED] = "${theme.accent}"
      bg[INSENSITIVE] = "${c.surface0}"
      text[NORMAL] = "${c.text}"
      text[ACTIVE] = "${c.text}"
      text[PRELIGHT] = "${c.text}"
      text[SELECTED] = "${c.base}"
      text[INSENSITIVE] = "${c.subtext0}"
      base[NORMAL] = "${c.base}"
      base[ACTIVE] = "${c.surface0}"
      base[PRELIGHT] = "${c.surface0}"
      base[SELECTED] = "${theme.accent}"
      base[INSENSITIVE] = "${c.surface0}"
    }
    class "*" style "${theme.name}"
  '';
in
{
  imports = [
    ./fonts.nix
    ./input-method.nix
    ./greetd.nix
    ./niri.nix
    ./apps.nix
    ./gaming.nix
  ];

  options.my.desktop.enable = lib.mkEnableOption "desktop foundation (PipeWire, fonts, Fcitx5, Polkit, portals, and theming)";

  # Shared desktop foundation: audio, portals, Polkit, keyring, storage helpers, and Wayland session defaults.
  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };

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
    qt = {
      enable = true;
      platformTheme = "qt5ct";
    };

    environment.systemPackages = with pkgs; [
      gtk2Theme
      adw-gtk3
      tela-icon-theme
      bibata-cursors
      lxqt.lxqt-policykit
      pavucontrol
      xdg-terminal-exec
      xdg-utils
      brightnessctl
      playerctl
    ];

    environment.sessionVariables = {
      XCURSOR_THEME = theme.cursorName;
      XCURSOR_SIZE = toString theme.cursorSize;
      NIXOS_OZONE_WL = "1";
      ELECTRON_OZONE_PLATFORM_HINT = "auto";
      QT_QPA_PLATFORM = "wayland;xcb";
      SDL_IM_MODULE = "fcitx";
      GLFW_IM_MODULE = "ibus";
    };
  };
}
