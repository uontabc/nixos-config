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

  gtk2ColorScheme = lib.concatStringsSep "\\n" (
    lib.mapAttrsToList (k: v: "${k}:${v}") {
      fg_color = c.text;
      bg_color = c.base;
      text_color = c.text;
      base_color = c.base;
      selected_fg_color = c.base;
      selected_bg_color = theme.accent;
      insensitive_fg_color = c.subtext0;
      insensitive_bg_color = c.surface0;
    }
  );

  gtk2States =
    props: states:
    lib.concatMapStringsSep "\n" (
      prop: lib.concatStringsSep "\n" (lib.mapAttrsToList (s: v: "  ${prop}[${s}] = \"${v}\"") states)
    ) props;

  fgProps = [
    "fg"
    "text"
  ];
  bgProps = [
    "bg"
    "base"
  ];
  gtk2Fg = gtk2States fgProps {
    NORMAL = c.text;
    ACTIVE = c.text;
    PRELIGHT = c.text;
    SELECTED = c.base;
    INSENSITIVE = c.subtext0;
  };
  gtk2Bg = gtk2States bgProps {
    NORMAL = c.base;
    ACTIVE = c.surface0;
    PRELIGHT = c.surface0;
    SELECTED = theme.accent;
    INSENSITIVE = c.surface0;
  };

  # GTK 2 has no CSS support; expose the shared theme palette via gtkrc for legacy apps.
  gtk2Theme = pkgs.writeTextDir "share/themes/${theme.gtkName}/gtk-2.0/gtkrc" ''
    gtk-color-scheme = "${gtk2ColorScheme}"
    style "${theme.name}" {
    ${gtk2Fg}
    ${gtk2Bg}
    }
    class "*" style "${theme.name}"
  '';
in
{
  imports = [
    ./fonts.nix
    ./input-method.nix
    ./mandara.nix
    ./mango.nix
    ./niri.nix
    ./apps.nix
    ./gaming.nix
  ];

  options.my.desktop.enable = lib.mkEnableOption "desktop foundation (PipeWire, fonts, Fcitx5, Polkit, portals, and theming)";

  # Shared desktop foundation: audio, portals, Polkit, keyring, storage helpers, and Wayland session defaults.
  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services = {
      pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
        wireplumber = {
          enable = true;
          extraConfig."10-bluez" = {
            "monitor.bluez.properties" = {
              "bluez5.enable-sbc-xq" = true;
              "bluez5.enable-msbc" = true;
              "bluez5.enable-hw-volume" = true;
            };
          };
        };
      };
      gnome.gnome-keyring.enable = true;
      gvfs.enable = true;
      udisks2.enable = true;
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
        "org.freedesktop.impl.portal.FileChooser" = [
          (if cfg.apps.enable then "gnome" else "gtk")
        ];
        "org.freedesktop.impl.portal.Notification" = [ "gtk" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
      };
    };

    programs.dconf.enable = true;
    qt = {
      enable = true;
      platformTheme = "qt5ct";
    };

    environment.systemPackages = with pkgs; [
      gtk2Theme
      adw-gtk3
      tela-icon-theme
      bibata-cursors
      pwvucontrol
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
