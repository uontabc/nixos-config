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
  stripHash = hex: lib.removePrefix "#" hex;

  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = lib.getExe pkgs.brightnessctl;
  playerctl = lib.getExe pkgs.playerctl;
  swaylock = lib.getExe pkgs.swaylock-effects;
  pgrep = "${pkgs.procps}/bin/pgrep";
  lockIfUnlocked = "${pkgs.bash}/bin/sh -c '${pgrep} -x swaylock >/dev/null || exec ${swaylock} -f'";
  cliphistMenu = pkgs.writeShellScript "cliphist-fuzzel" ''
    selection=$(${lib.getExe pkgs.cliphist} list | ${lib.getExe pkgs.fuzzel} --dmenu --prompt "Clip> ")
    [ -n "$selection" ] || exit 0
    printf '%s\n' "$selection" | ${lib.getExe pkgs.cliphist} decode | ${pkgs.wl-clipboard}/bin/wl-copy
  '';
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
  niriEnabled = osConfig.my.desktop.niri.enable;
  appsEnabled = osConfig.my.desktop.apps.enable;
  kanshiProfiles = osConfig.my.desktop.niri.kanshiProfiles;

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
  home.packages = lib.mkIf niriEnabled (
    with pkgs;
    [
      ashell
      fuzzel
      swaylock-effects
      swaybg
    ]
  );

  services.cliphist = lib.mkIf niriEnabled {
    enable = true;
    allowImages = true;
  };

  # Auto-mount removable drives via udisks2 and send notifications to ashell (no tray target needed).
  services.udiskie = lib.mkIf niriEnabled {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };

  services.swayidle = lib.mkIf niriEnabled {
    enable = true;
    events = {
      before-sleep = lockIfUnlocked;
      lock = lockIfUnlocked;
    };
    timeouts = [
      {
        timeout = 300;
        command = lockIfUnlocked;
      }
      {
        timeout = 420;
        command = "${niriBin} msg action power-off-monitors";
        resumeCommand = "${niriBin} msg action power-on-monitors";
      }
    ];
  };

  # Manage host-defined external/laptop display switching without overriding Niri's modes or scale.
  services.kanshi = lib.mkIf (niriEnabled && kanshiProfiles != [ ]) {
    enable = true;
    settings = kanshiProfiles;
  };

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

    spawn-at-startup = [
      { command = [ "ashell" ]; }
      { command = [ "lxqt-policykit-agent" ]; }
      {
        command = [
          "fcitx5"
          "-d"
          "--replace"
        ];
      }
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
      background-color = c.mantle;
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
        matches = [ { title = "^Picture-in-Picture$"; } ];
        open-floating = true;
      }
      {
        matches = [ { app-id = "^org\\.pulseaudio\\.pavucontrol$"; } ];
        open-floating = true;
      }
    ];

    binds =
      with config.lib.niri.actions;
      {
        "Mod+T".action = spawn "ghostty";
        "Mod+Return".action = spawn "ghostty";
        "Mod+E".action = spawn "ghostty" "-e" "yazi";
        "Mod+D".action = spawn "fuzzel";
        "Mod+V".action = spawn "${cliphistMenu}";
        "Mod+L".action = spawn "swaylock";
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
      // workspaceBinds;
  };

  xdg.configFile = lib.mkMerge [
    (lib.mkIf niriEnabled {
      "ashell/config.toml".source = (pkgs.formats.toml { }).generate "ashell-config.toml" {
        logging.level = "warn";
        position = "Top";
        outputs = "All";
        modules = {
          left = [ "Workspaces" ];
          center = [ "WindowTitle" ];
          right = [
            "SystemInfo"
            "Notifications"
            [
              "Tempo"
              "Privacy"
              "Settings"
            ]
          ];
        };
        workspaces.visibility_mode = "MonitorSpecific";
        notifications = {
          toast = true;
          toast_timeout = 5000;
          show_bodies = true;
        };
        settings = {
          lock_cmd = lockIfUnlocked;
          logout_cmd = "${niriBin} msg action quit --skip-confirmation";
          audio_sinks_more_cmd = "pavucontrol";
          audio_sources_more_cmd = "pavucontrol";
        };
        osd = {
          enabled = true;
          show_volume_percentage = true;
          show_brightness_percentage = true;
        };
        appearance = {
          font_name = theme.fonts.sans;
          bar.surface = "transparent";
          background_color = theme.bg;
          primary_color = theme.accent;
          success_color = c.green;
          warning_color = c.yellow;
          danger_color = c.red;
          text_color = theme.fg;
        };
      };

      "fuzzel/fuzzel.ini".text = ''
        [main]
        font=${theme.fonts.sans}:size=${toString theme.fonts.size}
        icon-theme=${theme.icons}
        terminal=ghostty
        prompt="> "
        width=38
        horizontal-pad=16
        vertical-pad=12
        inner-pad=8

        [colors]
        background=${stripHash theme.bg}f2
        text=${stripHash theme.fg}ff
        prompt=${stripHash theme.accent}ff
        placeholder=${stripHash c.subtext0}ff
        input=${stripHash theme.fg}ff
        match=${stripHash theme.accent}ff
        selection=${stripHash c.selection}ff
        selection-text=${stripHash theme.fg}ff
        selection-match=${stripHash theme.accent}ff
        border=${stripHash theme.accent}ff

        [border]
        width=2
        radius=10
      '';

      "swaylock/config".text = ''
        color=${stripHash c.mantle}
        font=${theme.fonts.sans}
        indicator-radius=96
        indicator-thickness=8
        inside-color=${stripHash theme.bg}ee
        inside-clear-color=${stripHash theme.bg}ee
        inside-ver-color=${stripHash theme.bg}ee
        inside-wrong-color=${stripHash theme.bg}ee
        ring-color=${stripHash theme.border}ff
        ring-clear-color=${stripHash c.yellow}ff
        ring-ver-color=${stripHash theme.accent}ff
        ring-wrong-color=${stripHash c.red}ff
        key-hl-color=${stripHash theme.accent}ff
        bs-hl-color=${stripHash c.red}ff
        line-color=00000000
        separator-color=00000000
        text-color=${stripHash theme.fg}ff
        text-clear-color=${stripHash theme.fg}ff
        text-ver-color=${stripHash theme.fg}ff
        text-wrong-color=${stripHash c.red}ff
        show-failed-attempts
      '';
    })

    (lib.mkIf appsEnabled {
      "ghostty/config.ghostty".text = ''
        theme = ${theme.name}
        font-family = ${theme.fonts.mono}
        font-family = ${theme.fonts.cjkMono}
        font-family = ${theme.fonts.symbols}
        font-size = ${toString (theme.fonts.size + 2)}
        # Preserve Chinese glyphs and Nerd Font icons without altering Latin text.
        font-codepoint-map = U+2E80-U+303F,U+31C0-U+31EF,U+3400-U+4DBF,U+4E00-U+9FFF,U+F900-U+FAFF,U+FE10-U+FE1F,U+FE30-U+FE4F,U+FF00-U+FFEF,U+20000-U+2FA1F,U+30000-U+323AF=${theme.fonts.cjkMono}
        font-codepoint-map = U+E000-U+F8FF,U+F0000-U+FFFFD=${theme.fonts.symbols}
        window-padding-x = 12
        window-padding-y = 12
        window-decoration = none
        window-show-tab-bar = never
        background-opacity = 1
        unfocused-split-opacity = 1
        confirm-close-surface = false

        keybind = ctrl+shift+o=new_split:right
        keybind = ctrl+shift+e=new_split:down
        keybind = ctrl+alt+h=goto_split:left
        keybind = ctrl+alt+j=goto_split:down
        keybind = ctrl+alt+k=goto_split:up
        keybind = ctrl+alt+l=goto_split:right
        keybind = ctrl+alt+left=goto_split:left
        keybind = ctrl+alt+down=goto_split:down
        keybind = ctrl+alt+up=goto_split:up
        keybind = ctrl+alt+right=goto_split:right
        keybind = ctrl+alt+tab=goto_split:next
        keybind = ctrl+shift+enter=toggle_split_zoom
        keybind = ctrl+t=next_tab
        keybind = ctrl+shift+t=new_tab
      '';

      "ghostty/themes/${theme.name}".text = ''
        background = ${c.base}
        foreground = ${c.text}
        cursor-color = ${c.text}
        cursor-text = ${c.base}
        selection-background = ${c.selection}
        selection-foreground = ${c.text}
        split-divider-color = ${c.overlay0}
      ''
      + builtins.concatStringsSep "\n" (
        builtins.genList (i: "palette = ${toString i}=${builtins.elemAt theme.ansi i}") 16
      )
      + "\n";
    })
  ];
}
