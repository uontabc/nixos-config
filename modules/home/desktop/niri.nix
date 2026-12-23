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
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = lib.getExe pkgs.brightnessctl;
  playerctl = lib.getExe pkgs.playerctl;
  niriEnabled = osConfig.my.desktop.niri.enable;

  workspaceBinds = builtins.listToAttrs (
    lib.concatMap (
      n:
      let
        key = toString n;
      in
      [
        {
          name = "Mod+${key}";
          value.action.focus-workspace = n;
        }
        {
          name = "Mod+Shift+${key}";
          value.action.move-column-to-workspace = n;
        }
      ]
    ) (lib.range 1 9)
  );
in
{
  programs.niri.settings = lib.mkIf niriEnabled {
    outputs = osConfig.my.desktop.niri.outputs;

    input = {
      keyboard = {
        xkb.layout = "us";
        repeat-delay = 300;
        repeat-rate = 35;
        numlock = true;
      };
      touchpad = {
        tap = true;
        dwt = true;
        natural-scroll = true;
        scroll-method = "two-finger";
      };
      mouse.accel-profile = "flat";
      focus-follows-mouse = {
        enable = true;
        max-scroll-amount = "0%";
      };
    };

    cursor = {
      theme = theme.cursorName;
      size = theme.cursorSize;
    };

    # Composite the cursor in software to avoid glitches on NVIDIA external DP outputs.
    debug = {
      disable-cursor-plane = [ ];
      honor-xdg-activation-with-invalid-serial = [ ];
    };

    xwayland-satellite = {
      enable = true;
      path = lib.getExe pkgs.xwayland-satellite;
    };

    spawn-at-startup = lib.optionals (!dynamicTheme.enable) [
      {
        command = [
          "swaybg"
          "-c"
          c.mantle
          "-m"
          "solid_color"
        ];
      }
    ];

    prefer-no-csd = true;
    screenshot-path = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S.png";
    hotkey-overlay.skip-at-startup = true;

    layout = {
      gaps = 8;
      background-color = if dynamicTheme.enable then "transparent" else c.mantle;
      center-focused-column = "on-overflow";
      always-center-single-column = true;
      preset-column-widths = [
        { proportion = 0.5; }
        { proportion = 0.7; }
        { proportion = 0.85; }
      ];
      default-column-width.proportion = 0.85;
      focus-ring = {
        enable = true;
        width = 2;
        active.color = theme.accent;
        inactive.color = theme.border;
      };
    };

    window-rules = [
      {
        geometry-corner-radius = {
          top-left = 10.0;
          top-right = 10.0;
          bottom-left = 10.0;
          bottom-right = 10.0;
        };
        clip-to-geometry = true;
        draw-border-with-background = false;
      }
      {
        matches = [ { title = "^(Picture-in-Picture|画中画)$"; } ];
        open-floating = true;
      }
      {
        matches = [ { app-id = "^org\\.pulseaudio\\.pavucontrol$"; } ];
        open-floating = true;
      }
      {
        matches = [ { app-id = "^lxqt-policykit-agent$"; } ];
        open-floating = true;
      }
      {
        matches = [ { app-id = "^org\\.keepassxc\\.KeePassXC$"; } ];
        block-out-from = "screen-capture";
      }
    ];

    layer-rules = lib.optionals dynamicTheme.enable [
      {
        matches = [ { namespace = "^awww-daemon$"; } ];
        place-within-backdrop = true;
      }
    ];

    binds =
      with config.lib.niri.actions;
      {
        "Mod+T".action = spawn "ghostty";
        "Mod+Return".action = spawn "ghostty";
        "Mod+E".action = spawn "ghostty" "-e" "yazi";
        # Mod+D (Vicinae launcher) and Mod+V (Vicinae clipboard history) are bound in ./launcher.nix.
        "Mod+L" = {
          repeat = false;
          action = spawn "loginctl" "lock-session";
        };
        "Mod+Q" = {
          repeat = false;
          action = close-window;
        };
        "Mod+F" = {
          repeat = false;
          action = fullscreen-window;
        };
        "Mod+Shift+F".action = maximize-column;
        "Mod+Shift+Space" = {
          repeat = false;
          action = toggle-window-floating;
        };
        "Mod+Space".action = switch-focus-between-floating-and-tiling;
        "Mod+Tab".action = focus-window-previous;
        "Mod+O" = {
          repeat = false;
          action = toggle-overview;
        };
        "Mod+Grave" = {
          repeat = false;
          action = toggle-overview;
        };
        "Mod+Shift+Slash".action = show-hotkey-overlay;
        "Mod+Shift+E" = {
          repeat = false;
          action = quit;
        };
        "Ctrl+Alt+Delete" = {
          repeat = false;
          action = quit;
        };

        "Mod+Left".action = focus-column-or-monitor-left;
        "Mod+Right".action = focus-column-or-monitor-right;
        "Mod+Up".action = focus-window-up;
        "Mod+Down".action = focus-window-down;
        "Mod+Shift+Left".action = move-column-left;
        "Mod+Shift+Right".action = move-column-right;
        "Mod+Shift+Up".action = move-window-up;
        "Mod+Shift+Down".action = move-window-down;
        "Mod+Ctrl+Left".action = focus-monitor-left;
        "Mod+Ctrl+Right".action = focus-monitor-right;
        "Mod+Ctrl+Shift+Left".action = move-column-to-monitor-left;
        "Mod+Ctrl+Shift+Right".action = move-column-to-monitor-right;
        "Mod+Page_Up".action = focus-workspace-up;
        "Mod+Page_Down".action = focus-workspace-down;
        "Mod+Shift+Page_Up".action = move-column-to-workspace-up;
        "Mod+Shift+Page_Down".action = move-column-to-workspace-down;
        "Mod+WheelScrollUp" = {
          cooldown-ms = 150;
          action = focus-workspace-up;
        };
        "Mod+WheelScrollDown" = {
          cooldown-ms = 150;
          action = focus-workspace-down;
        };

        "Mod+R".action = switch-preset-column-width;
        "Mod+C".action = center-column;
        "Mod+BracketLeft".action = consume-or-expel-window-left;
        "Mod+BracketRight".action = consume-or-expel-window-right;
        "Mod+Minus".action = set-column-width "-10%";
        "Mod+Equal".action = set-column-width "+10%";
        "Mod+Ctrl+Minus".action = set-window-height "-10%";
        "Mod+Ctrl+Equal".action = set-window-height "+10%";

        "Print".action.screenshot = [ ];
        "Shift+Print".action.screenshot-screen = [ ];
        "Ctrl+Print".action.screenshot-window = [ ];

        "XF86AudioRaiseVolume" = {
          allow-when-locked = true;
          action = spawn wpctl "set-volume" "-l" "1.0" "@DEFAULT_AUDIO_SINK@" "5%+";
        };
        "XF86AudioLowerVolume" = {
          allow-when-locked = true;
          action = spawn wpctl "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-";
        };
        "XF86AudioMute" = {
          allow-when-locked = true;
          action = spawn wpctl "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle";
        };
        "XF86AudioMicMute" = {
          allow-when-locked = true;
          action = spawn wpctl "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle";
        };
        "XF86MonBrightnessUp" = {
          allow-when-locked = true;
          action = spawn brightnessctl "set" "+5%";
        };
        "XF86MonBrightnessDown" = {
          allow-when-locked = true;
          action = spawn brightnessctl "set" "5%-";
        };
        "XF86AudioPlay" = {
          allow-when-locked = true;
          action = spawn playerctl "play-pause";
        };
        "XF86AudioNext" = {
          allow-when-locked = true;
          action = spawn playerctl "next";
        };
        "XF86AudioPrev" = {
          allow-when-locked = true;
          action = spawn playerctl "previous";
        };
      }
      // lib.optionalAttrs dynamicTheme.enable {
        "Mod+W" = {
          repeat = false;
          action = spawn "theme-switch" "--pick";
        };
        "Mod+Shift+W" = {
          repeat = false;
          action = spawn "theme-switch" "--toggle-mode";
        };
      }
      // workspaceBinds;
  };

  # Append Niri 26.04 optional include for live-reloaded dynamic colors and validate at build time.
  xdg.configFile.niri-config.source = lib.mkIf (niriEnabled && dynamicTheme.enable) (
    lib.mkForce (
      pkgs.runCommand "config.kdl"
        {
          config = ''
            ${config.programs.niri.finalConfig}
            include optional=true ${builtins.toJSON "${dynamicTheme.genDir}/niri-colors.kdl"}
          '';
          passAsFile = [ "config" ];
          nativeBuildInputs = [ config.programs.niri.package ];
        }
        ''
          niri validate -c "$configPath"
          cp "$configPath" "$out"
        ''
    )
  );
}
