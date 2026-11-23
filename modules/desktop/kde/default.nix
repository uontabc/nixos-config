{
  flake.modules.nixos.kde =
    {
      config,
      identity,
      lib,
      pkgs,
      ...
    }:
    let
      theme = import ../../../lib/theme.nix;
      plasmaTheme = import ./_theme.nix { inherit lib pkgs theme; };
      configFile = import ../../../lib/maid-config-file.nix { inherit pkgs; };
      # KConfig files are writable defaults, not read-only store links: Plasma
      # must be able to save settings without replacing a Nix-owned symlink.
      settings = lib.recursiveUpdate plasmaTheme.settings {
        kdeglobals = {
          General = {
            TerminalApplication = "ghostty";
            TerminalService = "com.mitchellh.ghostty.desktop";
            BrowserApplication = "zen-beta.desktop";
          };
          KDE.SingleClick = false;
        };
        kwinrc = {
          # Native Wayland input needs KWin to launch Fcitx5 with
          # the private input-method socket; ordinary autostart cannot do this.
          Wayland =
            lib.optionalAttrs (config.i18n.inputMethod.enable && config.i18n.inputMethod.type == "fcitx5")
              {
                InputMethod = "/run/current-system/sw/share/applications/org.fcitx.Fcitx5.desktop";
              };
          Desktops = {
            Number = 1;
            Rows = 1;
          };
        };
        # Do not disable locking; use Breeze's complete lock-screen components.
        kscreenlockerrc.Greeter.Theme = "org.kde.breeze.desktop";
        ksplashrc.KSplash.Engine = "none";
        ksmserverrc.General.loginMode = "emptySession";
        baloofilerc."Basic Settings"."Indexing-Enabled" = false;
        # nix-maid owns the static GTK settings/CSS; do not overwrite them.
        kded6rc."Module-gtkconfig".autoload = false;
      };
    in
    {
      services.desktopManager.plasma6.enable = true;
      services.displayManager.defaultSession = "plasma";
      services.greetd = {
        enable = true;
        useTextGreeter = true;
        settings.default_session = {
          # Fixed command: do not restore a previously remembered session.
          command =
            "${lib.getExe pkgs.tuigreet} --time --user ${lib.escapeShellArg identity.username} --remember"
            + " --cmd ${pkgs.kdePackages.plasma-workspace}/bin/startplasma-wayland";
          user = "greeter";
        };
      };

      programs.kde-pim.enable = false;
      services.orca.enable = false;
      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        aurorae
        plasma-browser-integration
        plasma-workspace-wallpapers
        konsole
        elisa
        kate
        ktexteditor
        khelpcenter
        baloo-widgets
        dolphin-plugins
        ffmpegthumbs
        krdp
        plasma-keyboard
        qtvirtualkeyboard
        qrca
        union
      ];
      # Retain Dolphin, Ark, Gwenview, Okular, Spectacle and System Settings;
      # use Ghostty rather than adding another terminal or editor suite.
      environment.systemPackages = [ plasmaTheme.package ];

      # Use Plasma's file picker, screencast implementation and wallet portal.
      xdg.portal.config.kde = {
        default = [ "kde" ];
        "org.freedesktop.impl.portal.Secret" = [ "kwallet" ];
      };

      users.users.${identity.username}.maid = lib.mkMerge (
        [
          {
            # KWin launches Fcitx5 with its private Wayland input-method socket.
            file.xdg_config."autostart/org.fcitx.Fcitx5.desktop" =
              lib.mkIf (config.i18n.inputMethod.enable && config.i18n.inputMethod.type == "fcitx5")
                {
                  text = lib.generators.toINI { } {
                    "Desktop Entry" = {
                      Type = "Application";
                      Name = "Fcitx 5";
                      Exec = "fcitx5";
                      Icon = "fcitx";
                      Hidden = true;
                    };
                  };
                };
            # Explicitly select Dolphin for KDE's directory handling.
            file.xdg_config."kde-mimeapps.list".text = lib.generators.toINI { } {
              "Default Applications"."inode/directory" = "org.kde.dolphin.desktop";
            };
          }
        ]
        ++ lib.mapAttrsToList (
          path: values:
          configFile {
            inherit path;
            writable = true;
            text = lib.generators.toINI { } values;
          }
        ) settings
      );
    };

  perSystem = { pkgs, ... }: {
    checks.kde-theme =
      (import ./_theme.nix {
        inherit pkgs;
        lib = pkgs.lib;
        theme = import ../../../lib/theme.nix;
      }).package;
  };
}
