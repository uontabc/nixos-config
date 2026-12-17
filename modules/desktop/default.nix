{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop;
  user = config.my.user.name;
  theme = config.my.theme;
  c = theme.colors;
  system = pkgs.stdenv.hostPlatform.system;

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

  sessionCmd =
    if cfg.niri.enable then "${config.programs.niri.package}/bin/niri-session" else "niri-session";

  rkdeveloptoolGui = inputs.rkdeveloptool-gui.packages.${system}.rkdeveloptool-gui;
in
{
  # When Home Manager is enabled as a NixOS module, niri-flake automatically injects its HM module.
  imports = [ inputs.niri.nixosModules.niri ];

  options.my.desktop = {
    enable = lib.mkEnableOption "desktop foundation (PipeWire, fonts, Fcitx5, Polkit, portals, and theming)";
    greetd.enable = lib.mkEnableOption "greetd login manager with tuigreet";
    niri = {
      enable = lib.mkEnableOption "Niri Wayland compositor via niri-flake";
      outputs = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        description = "Host-specific Niri output settings (programs.niri.settings.outputs).";
      };
      kanshiProfiles = lib.mkOption {
        type = lib.types.listOf lib.types.anything;
        default = [ ];
        description = "Host-specific kanshi display profiles (services.kanshi.settings).";
      };
    };
    apps.enable = lib.mkEnableOption "desktop GUI applications (Zen Browser, Bay Browser, Ghostty, Nautilus, Loupe, mpv, Zathura, KeePassXC, LocalSend, Telegram, QQ, OBS, RKDevelopTool)";
    gaming.enable = lib.mkEnableOption "Steam, Gamescope, and compatibility tools";
  };

  config = lib.mkMerge [
    # Shared desktop foundation: audio, fonts, Fcitx5/Rime, portals, Polkit, and session theme defaults.
    (lib.mkIf cfg.enable {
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
            pkgs.fcitx5-themes-candlelight
            (pkgs.fcitx5-rime.override {
              rimeDataPkgs = with pkgs; [
                rime-data
                rime-wanxiang
              ];
            })
          ];
        };
      };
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
    })

    # Login manager: greetd + tuigreet launching niri-session.
    (lib.mkIf cfg.greetd.enable {
      services.greetd = {
        enable = true;
        settings.default_session = {
          command = "${lib.getExe pkgs.tuigreet} --time --remember --cmd ${sessionCmd}";
          user = "greeter";
        };
      };

      security.pam.services.greetd.enableGnomeKeyring = true;

      systemd.services.greetd.serviceConfig = {
        Type = "idle";
        StandardInput = "tty";
        StandardOutput = "tty";
        StandardError = "journal";
        TTYReset = true;
        TTYVHangup = true;
        TTYVTDisallocate = true;
      };
    })

    # Niri compositor via niri-flake options backed by latest nixpkgs niri and xwayland-satellite.
    (lib.mkIf cfg.niri.enable {
      # Using nixpkgs' own niri and xwayland-satellite; avoid querying niri.cachix.org unnecessarily.
      niri-flake.cache.enable = false;

      programs.niri = {
        enable = true;
        package = pkgs.niri;
      };

      # Required so swaylock-effects can authenticate the user when unlocking.
      security.pam.services.swaylock = { };

      environment.systemPackages = with pkgs; [
        xwayland-satellite
        wl-clipboard
        grim
        slurp
      ];

      systemd.tmpfiles.settings."desktop-directories" = {
        "${config.users.users.${user}.home}/Pictures/Screenshots".d = {
          mode = "0755";
          inherit user;
          group = config.users.users.${user}.group;
        };
      };
    })

    # Desktop GUI applications (VS Code is bundled alongside its user settings in modules/home/desktop/vscode.nix).
    (lib.mkIf cfg.apps.enable {
      programs.obs-studio.enable = true;
      programs.localsend = {
        enable = true;
        openFirewall = true;
      };

      environment.sessionVariables.TERMINAL = "ghostty";

      environment.systemPackages = [
        inputs.zen-browser.packages.${system}.default
        inputs.bay-browser.packages.${system}.bay-browser
        pkgs.ghostty
        pkgs.telegram-desktop
        pkgs.qq
        pkgs.nautilus
        pkgs.file-roller
        pkgs.loupe
        pkgs.keepassxc
        rkdeveloptoolGui
      ];

      services.udev.packages = [ rkdeveloptoolGui ];
    })

    # Steam, Gamescope, and compatibility tools.
    (lib.mkIf cfg.gaming.enable {
      programs.gamescope.enable = true;

      programs.steam = {
        enable = true;
        package = pkgs.steam.override {
          extraProfile = ''
            # pressure-vessel hides /run/current-system while keeping /nix/store visible.
            export XCURSOR_PATH="${pkgs.bibata-cursors}/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
          '';
        };
        extraPackages = [
          pkgs.bibata-cursors
          pkgs.gamescope
        ];
        extraCompatPackages = [ pkgs.dwproton-bin ];
      };
    })
  ];
}
