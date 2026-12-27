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
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = lib.getExe pkgs.brightnessctl;
  ddcutil = lib.getExe pkgs.ddcutil;
  flock = "${pkgs.util-linux}/bin/flock";
  jq = lib.getExe pkgs.jq;
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
  playerctl = lib.getExe pkgs.playerctl;
  niriEnabled = osConfig.my.desktop.niri.enable;
  mandaraEnabled = osConfig.my.desktop.mandara.enable;
  ddcEnabled = mandaraEnabled && osConfig.my.desktop.mandara.monitorBrightness.enable;

  # Adjust laptop panel via brightnessctl when an internal eDP output is focused; otherwise
  # drive external DDC/CI displays via ddcutil (debounced with flock to avoid I2C contention).
  brightnessHelper = pkgs.writeShellScript "niri-brightness" ''
    direction="''${1:-up}"
    focused="$("${niriBin}" msg -j focused-output 2>/dev/null | "${jq}" -r '.name // empty')"

    case "$focused" in
      ""|eDP-*)
        if [ "$direction" = "up" ]; then
          exec "${brightnessctl}" set +5%
        else
          exec "${brightnessctl}" set 5%-
        fi
        ;;
      *)
        if ${lib.boolToString ddcEnabled}; then
          runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
          op="+"
          [ "$direction" = "down" ] && op="-"
          exec "${flock}" -n -E 0 "$runtime_dir/ddcutil.lock" \
            "${ddcutil}" --sleep-multiplier 0.1 setvcp 10 "$op" 5
        fi
        if [ "$direction" = "up" ]; then
          exec "${brightnessctl}" set +5%
        else
          exec "${brightnessctl}" set 5%-
        fi
        ;;
    esac
  '';

  matchAppId = id: { app-id = id; };
  matchAppIds = map matchAppId;
  noRepeat = action: {
    repeat = false;
    inherit action;
  };
  locked = action: {
    allow-when-locked = true;
    inherit action;
  };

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

    prefer-no-csd = true;
    screenshot-path = "~/Pictures/Screenshots/Screenshot-%Y-%m-%d_%H-%M-%S.png";
    hotkey-overlay.skip-at-startup = true;

    layout = {
      gaps = 8;
      background-color = if mandaraEnabled then "transparent" else c.mantle;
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
      shadow = {
        enable = true;
        softness = 24;
        spread = 2;
        offset = {
          x = 0;
          y = 4;
        };
        color = "#00000055";
      };
      tab-indicator = {
        enable = true;
        hide-when-single-tab = true;
        position = "left";
        gap = 6;
        width = 4;
        corner-radius = 4;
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
        matches = [
          {
            app-id = "^steam$";
            title = "^notificationtoasts_\\d+_desktop$";
          }
        ];
        open-floating = true;
        open-focused = false;
        default-floating-position = {
          x = 12;
          y = 12;
          relative-to = "bottom-right";
        };
      }
      {
        matches = matchAppIds [
          "^com\\.saivert\\.pwvucontrol$"
          "^org\\.gnome\\.FileRoller$"
          "^org\\.gnome\\.Loupe$"
          "^org\\.gnome\\.DiskUtility$"
          "^org\\.gnome\\.baobab$"
          "^qalculate-gtk$"
          "^nm-connection-editor$"
          "^org\\.localsend\\.localsend_app$"
          "^xdg-desktop-portal-gtk$"
        ];
        open-floating = true;
      }
      {
        matches = matchAppIds [
          "^zen-beta$"
          "^code$"
        ];
        default-column-width.proportion = 1.0;
      }
      {
        matches = matchAppIds [
          "^steam_app_"
          "^gamescope$"
          "^mpv$"
        ];
        variable-refresh-rate = true;
      }
      {
        matches = [ { app-id = "^org\\.keepassxc\\.KeePassXC$"; } ];
        block-out-from = "screen-capture";
      }
    ];

    layer-rules = lib.optionals mandaraEnabled [
      {
        matches = [ { namespace = "^mandara-wallpaper-backdrop$"; } ];
        place-within-backdrop = true;
      }
      {
        # Block Mandara notifications plus lock/polkit/keyring overlays (SurfaceRole::Lock)
        # from screencasts and wlr-screencopy captures.
        matches = [ { namespace = "^mandara-(notifications|lock)$"; } ];
        block-out-from = "screen-capture";
      }
    ];

    binds =
      with config.lib.niri.actions;
      {
        "Mod+T".action = spawn "ghostty";
        "Mod+Return".action = spawn "ghostty";
        "Mod+E".action = spawn "ghostty" "-e" "yazi";
        # Mandara binds (Mod+D/V/W/Shift+W/Shift+S/Shift+R/Shift+C/Shift+N/Comma/Shift+E) live in ./mandara.nix.
        "Mod+Escape" = noRepeat (spawn "loginctl" "lock-session");
        "Mod+Q" = noRepeat close-window;
        "Mod+F" = noRepeat fullscreen-window;
        "Mod+Shift+F".action = maximize-column;
        "Mod+G" = noRepeat toggle-column-tabbed-display;
        "Mod+Shift+Space" = noRepeat toggle-window-floating;
        "Mod+Space".action = switch-focus-between-floating-and-tiling;
        "Mod+Tab".action = focus-window-previous;
        "Mod+O" = noRepeat toggle-overview;
        "Mod+Grave" = noRepeat toggle-overview;
        "Mod+Shift+Slash".action = show-hotkey-overlay;
        "Ctrl+Alt+Delete" = noRepeat quit;

        "Mod+H".action = focus-column-or-monitor-left;
        "Mod+L".action = focus-column-or-monitor-right;
        "Mod+K".action = focus-window-up;
        "Mod+J".action = focus-window-down;
        "Mod+Left".action = focus-column-or-monitor-left;
        "Mod+Right".action = focus-column-or-monitor-right;
        "Mod+Up".action = focus-window-up;
        "Mod+Down".action = focus-window-down;
        "Mod+Shift+H".action = move-column-left;
        "Mod+Shift+L".action = move-column-right;
        "Mod+Shift+K".action = move-window-up;
        "Mod+Shift+J".action = move-window-down;
        "Mod+Shift+Left".action = move-column-left;
        "Mod+Shift+Right".action = move-column-right;
        "Mod+Shift+Up".action = move-window-up;
        "Mod+Shift+Down".action = move-window-down;
        "Mod+Ctrl+H".action = focus-monitor-left;
        "Mod+Ctrl+L".action = focus-monitor-right;
        "Mod+Ctrl+Left".action = focus-monitor-left;
        "Mod+Ctrl+Right".action = focus-monitor-right;
        "Mod+Ctrl+Shift+H".action = move-column-to-monitor-left;
        "Mod+Ctrl+Shift+L".action = move-column-to-monitor-right;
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

        "XF86AudioRaiseVolume" = locked (spawn wpctl "set-volume" "-l" "1.0" "@DEFAULT_AUDIO_SINK@" "5%+");
        "XF86AudioLowerVolume" = locked (spawn wpctl "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-");
        "XF86AudioMute" = locked (spawn wpctl "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle");
        "XF86AudioMicMute" = locked (spawn wpctl "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle");
        "XF86MonBrightnessUp" = locked (spawn (toString brightnessHelper) "up");
        "XF86MonBrightnessDown" = locked (spawn (toString brightnessHelper) "down");
        "XF86AudioPlay" = locked (spawn playerctl "play-pause");
        "XF86AudioNext" = locked (spawn playerctl "next");
        "XF86AudioPrev" = locked (spawn playerctl "previous");
      }
      // lib.optionalAttrs (!mandaraEnabled) {
        "Mod+Shift+E" = noRepeat quit;
      }
      // workspaceBinds;
  };

  # Append Mandara's optional Niri drop-in (layer rules, border colors, etc.) and validate at build time.
  xdg.configFile.niri-config = {
    enable = lib.mkIf (!niriEnabled) (lib.mkForce false);
    source = lib.mkIf (niriEnabled && mandaraEnabled) (
      lib.mkForce (
        pkgs.runCommand "config.kdl"
          {
            config = ''
              ${config.programs.niri.finalConfig}
              include optional=true ${builtins.toJSON "${config.xdg.configHome}/mandara/generated/niri.kdl"}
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
  };
}
