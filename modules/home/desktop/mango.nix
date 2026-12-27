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
  mangoEnabled = osConfig.my.desktop.mango.enable;
  mandaraEnabled = osConfig.my.desktop.mandara.enable;
  ddcEnabled = mandaraEnabled && osConfig.my.desktop.mandara.monitorBrightness.enable;
  mangoPkg = osConfig.programs.mango.package;
  mmsg = "${mangoPkg}/bin/mmsg";
  mandaraBin = lib.getExe osConfig.programs.mandara.package;
  wpctl = "${pkgs.wireplumber}/bin/wpctl";
  brightnessctl = lib.getExe pkgs.brightnessctl;
  ddcutil = lib.getExe pkgs.ddcutil;
  flock = "${pkgs.util-linux}/bin/flock";
  jq = lib.getExe pkgs.jq;
  playerctl = lib.getExe pkgs.playerctl;
  loginctl = "${pkgs.systemd}/bin/loginctl";
  dbusUpdate = "${pkgs.dbus}/bin/dbus-update-activation-environment";
  systemctl = "${pkgs.systemd}/bin/systemctl";

  toMangoColor = hex: alpha: "0x${lib.removePrefix "#" hex}${alpha}";

  # Import MangoWM's Wayland and IPC environment into systemd/D-Bus and start graphical-session.target
  # (which launches Mandara Shell, swayidle, kanshi, udiskie, playerctld, and fcitx5).
  systemdActivation = pkgs.writeShellScript "mango-systemd-activation" ''
    "${dbusUpdate}" --systemd \
      DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_ID \
      NIXOS_OZONE_WL XCURSOR_THEME XCURSOR_SIZE MANGO_INSTANCE_SIGNATURE
    "${systemctl}" --user reset-failed
    "${systemctl}" --user start mango-session.target
  '';

  # Adjust laptop panel via brightnessctl when an internal eDP output is active; otherwise
  # drive external DDC/CI displays via ddcutil (debounced with flock to avoid I2C contention).
  brightnessHelper = pkgs.writeShellScript "mango-brightness" ''
    direction="''${1:-up}"
    focused="$("${mmsg}" get cursorpos 2>/dev/null | "${jq}" -r '.monitor // empty')"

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

  floatingAppIds = [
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

  tagBinds = lib.concatMapStringsSep "\n" (n: ''
    bind=SUPER,${toString n},view,${toString n},0
    bind=SUPER+SHIFT,${toString n},tag,${toString n},0
  '') (lib.range 1 9);

  monitorLines = lib.concatMapStringsSep "\n" (
    rule: "monitor_rule=${rule}"
  ) osConfig.my.desktop.mango.monitorRules;

  floatingRuleLines = lib.concatMapStringsSep "\n" (
    id: "window_rule=is_floating:1,app_id:${id}"
  ) floatingAppIds;

  mandaraBinds = lib.optionalString mandaraEnabled ''
    # Mandara Shell controls
    bindn=SUPER,D,spawn,${mandaraBin} msg launcher toggle
    bindn=SUPER,V,spawn,${mandaraBin} msg panel toggle clipboard
    bindn=SUPER,W,spawn,${mandaraBin} msg wallpaper picker toggle
    bindn=SUPER+SHIFT,W,spawn,${mandaraBin} msg theme mode toggle
    bindn=SUPER+SHIFT,S,spawn,${mandaraBin} msg screenshot region
    bindn=SUPER+SHIFT,R,spawn,${mandaraBin} msg record toggle
    bindn=SUPER+SHIFT,C,spawn,${mandaraBin} msg color-picker pick
    bindn=SUPER+SHIFT,N,spawn,${mandaraBin} msg nightlight toggle
    bindn=SUPER,comma,spawn,${mandaraBin} studio
    bindn=SUPER+SHIFT,E,spawn,${mandaraBin} msg session menu toggle
    bindn=NONE,Print,spawn,${mandaraBin} msg screenshot region
  '';

  mandaraLayerRules = lib.optionalString mandaraEnabled ''
    # Mandara layer surfaces: keep backdrop clean and shield notifications/lock overlays from screen capture.
    layer_rule=no_animation:1,no_shadow:1,no_blur:1,layer_name:^mandara-wallpaper-backdrop$
    layer_rule=shield_when_capture:1,layer_name:^mandara-(notifications|lock)$
  '';

  rawConfig = ''
    # Visual effects & Nord appearance
    blur=0
    blur_layer=0
    blur_optimized=1

    shadows=1
    layer_shadows=0
    shadow_only_floating=0
    shadows_size=12
    shadows_blur=20
    shadows_position_x=0
    shadows_position_y=4
    shadows_color=0x00000055

    border_radius=10
    no_radius_when_single=0
    focused_opacity=1.0
    unfocused_opacity=1.0
    border_px=2
    no_border_when_single=0
    gap_inner_horizontal=8
    gap_inner_vertical=8
    gap_outer_horizontal=8
    gap_outer_vertical=8
    scratchpad_width_ratio=0.8
    scratchpad_height_ratio=0.85

    root_color=${toMangoColor c.mantle "ff"}
    border_color=${toMangoColor theme.border "ff"}
    focus_color=${toMangoColor theme.accent "ff"}
    maximized_screen_color=${toMangoColor c.green "ff"}
    urgent_color=${toMangoColor c.red "ff"}
    scratchpad_color=${toMangoColor c.blue "ff"}
    global_color=${toMangoColor c.mauve "ff"}
    overlay_color=${toMangoColor c.teal "ff"}
    drop_color=${toMangoColor c.teal "55"}
    split_color=${toMangoColor c.peach "ff"}

    # Animations
    animations=1
    layer_animations=1
    animation_type_open=slide
    animation_type_close=slide
    animation_fade_in=1
    animation_fade_out=1
    tag_animation_direction=1
    animation_duration_move=300
    animation_duration_open=260
    animation_duration_tag=260
    animation_duration_overview=240
    animation_duration_close=260
    animation_duration_focus=0
    animation_curve_open=0.46,1.0,0.29,1
    animation_curve_move=0.46,1.0,0.29,1
    animation_curve_tag=0.46,1.0,0.29,1
    animation_curve_overview=0.46,1.0,0.29,1
    animation_curve_close=0.08,0.92,0,1
    animation_curve_focus=0.46,1.0,0.29,1

    # Layouts: Niri-like horizontal scroller by default on all tags; Mod+N cycles layouts.
    tag_num=9
    tag_rule=id:*,layout_name:scroller
    scroller_structs=20
    scroller_default_proportion=0.85
    scroller_default_proportion_single=1.0
    scroller_proportion_preset=0.5,0.7,0.85,1.0
    scroller_focus_center=0
    scroller_prefer_center=1
    edge_scroller_pointer_focus=1
    new_is_master=1
    default_master_factor=0.55
    default_master_count=1
    monocle_tab_mode=1
    deck_tab_mode=1

    # Input, cursor, and behavior
    xkb_rules_layout=us
    repeat_delay=300
    repeat_rate=35
    numlock_on=1
    mouse_accel_profile=1
    mouse_natural_scrolling=0
    tap_to_click=1
    tap_and_drag=1
    drag_lock=1
    trackpad_disable_while_typing=1
    trackpad_natural_scrolling=1
    trackpad_scroll_method=1
    sloppy_focus=1
    warp_cursor=0
    focus_on_activate=1
    focus_cross_monitor=1
    focus_cross_tag=0
    xwayland_persistence=1
    enable_border_resize=1
    drag_tile_to_tile=1
    cursor_size=${toString theme.cursorSize}

    # Host-specific displays
    ${monitorLines}

    # Window rules
    window_rule=is_floating:1,title:^(Picture-in-Picture|画中画)$
    window_rule=is_floating:1,is_open_silent:1,offset_x:98,offset_y:98,app_id:^steam$,title:^notificationtoasts_\d+_desktop$
    ${floatingRuleLines}
    window_rule=scroller_proportion:1.0,app_id:^zen-beta$
    window_rule=scroller_proportion:1.0,app_id:^code$
    window_rule=vrr_only_fullscreen:1,app_id:^steam_app_
    window_rule=vrr_only_fullscreen:1,app_id:^gamescope$
    window_rule=vrr_only_fullscreen:1,app_id:^mpv$
    window_rule=shield_when_capture:1,app_id:^org\.keepassxc\.KeePassXC$

    ${mandaraLayerRules}

    # Apps & core window management
    bindn=SUPER,T,spawn,ghostty
    bindn=SUPER,Return,spawn,ghostty
    bindn=SUPER,E,spawn,ghostty -e yazi
    bindn=SUPER,Escape,spawn,${loginctl} lock-session
    bindn=SUPER,Q,killclient
    bindn=SUPER+SHIFT,Q,killclient,force
    bindn=SUPER,F,togglefullscreen
    bindn=SUPER+SHIFT,F,togglemaximizescreen
    bindn=SUPER,M,minimized
    bindn=SUPER+SHIFT,M,restore_minimized
    bindn=SUPER,Z,toggle_scratchpad
    bindn=SUPER,N,switch_layout
    bindn=SUPER+SHIFT,Space,togglefloating
    bind=SUPER,Tab,focuslast
    bindn=SUPER,O,toggleworkspaceoverview,occupied
    bindn=SUPER,grave,toggleoverview
    bindn=SUPER+CTRL,R,reload_config
    bindn=CTRL+ALT,Delete,quit
    ${lib.optionalString (!mandaraEnabled) "bindn=SUPER+SHIFT,E,quit"}

    ${mandaraBinds}

    # Vim & arrow navigation
    bind=SUPER,H,focusdir,left
    bind=SUPER,L,focusdir,right
    bind=SUPER,K,focusdir,up
    bind=SUPER,J,focusdir,down
    bind=SUPER,Left,focusdir,left
    bind=SUPER,Right,focusdir,right
    bind=SUPER,Up,focusdir,up
    bind=SUPER,Down,focusdir,down

    bind=SUPER+SHIFT,H,move_client,left
    bind=SUPER+SHIFT,L,move_client,right
    bind=SUPER+SHIFT,K,move_client,up
    bind=SUPER+SHIFT,J,move_client,down
    bind=SUPER+SHIFT,Left,move_client,left
    bind=SUPER+SHIFT,Right,move_client,right
    bind=SUPER+SHIFT,Up,move_client,up
    bind=SUPER+SHIFT,Down,move_client,down

    # Multi-monitor focus & move
    bind=SUPER+CTRL,H,focusmon,left
    bind=SUPER+CTRL,L,focusmon,right
    bind=SUPER+CTRL,Left,focusmon,left
    bind=SUPER+CTRL,Right,focusmon,right
    bind=SUPER+CTRL+SHIFT,H,tagmon,left
    bind=SUPER+CTRL+SHIFT,L,tagmon,right
    bind=SUPER+CTRL+SHIFT,Left,tagmon,left
    bind=SUPER+CTRL+SHIFT,Right,tagmon,right

    # Scroller & window sizing
    bindn=SUPER,R,switch_proportion_preset
    bindn=SUPER,bracketleft,scroller_stack,left
    bindn=SUPER,bracketright,scroller_stack,right
    bind=SUPER,minus,resizewin,-100,+0
    bind=SUPER,equal,resizewin,+100,+0
    bind=SUPER+CTRL,minus,resizewin,+0,-80
    bind=SUPER+CTRL,equal,resizewin,+0,+80

    # Tag switching
    bind=SUPER,Page_Up,viewtoleft,0
    bind=SUPER,Page_Down,viewtoright,0
    bind=SUPER+SHIFT,Page_Up,tagtoleft,0
    bind=SUPER+SHIFT,Page_Down,tagtoright,0
    ${tagBinds}

    # Media & brightness keys (allowed while locked)
    bindl=NONE,XF86AudioRaiseVolume,spawn,${wpctl} set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
    bindl=NONE,XF86AudioLowerVolume,spawn,${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-
    bindl=NONE,XF86AudioMute,spawn,${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle
    bindl=NONE,XF86AudioMicMute,spawn,${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle
    bindl=NONE,XF86MonBrightnessUp,spawn,${brightnessHelper} up
    bindl=NONE,XF86MonBrightnessDown,spawn,${brightnessHelper} down
    bindl=NONE,XF86AudioPlay,spawn,${playerctl} play-pause
    bindl=NONE,XF86AudioNext,spawn,${playerctl} next
    bindl=NONE,XF86AudioPrev,spawn,${playerctl} previous

    # Mouse & trackpad bindings
    mousebind=SUPER,btn_left,moveresize,curmove
    mousebind=SUPER,btn_right,moveresize,curresize
    axisbind=SUPER,UP,viewtoleft_have_client
    axisbind=SUPER,DOWN,viewtoright_have_client
    gesturebind=none,left,3,focusdir,left
    gesturebind=none,right,3,focusdir,right
    gesturebind=none,up,3,focusdir,up
    gesturebind=none,down,3,focusdir,down
    gesturebind=none,right,4,viewtoleft_have_client
    gesturebind=none,left,4,viewtoright_have_client
    gesturebind=none,up,4,enterworkspaceoverview,occupied
    gesturebind=none,down,4,leaveworkspaceoverview

    # Start systemd graphical-session.target with Wayland + MangoWM IPC environment.
    exec_once=${systemdActivation}
    ${lib.optionalString mandaraEnabled "source_optional=${config.xdg.configHome}/mandara/generated/mango.conf"}
  '';

  validatedConfig =
    pkgs.runCommand "mango-config.conf"
      {
        config = rawConfig;
        passAsFile = [ "config" ];
        nativeBuildInputs = [ mangoPkg ];
      }
      ''
        mango -c "$configPath" -p
        cp "$configPath" "$out"
      '';
in
lib.mkIf mangoEnabled {
  xdg.configFile."mango/config.conf".source = validatedConfig;

  systemd.user.targets.mango-session = {
    Unit = {
      Description = "MangoWM compositor session";
      Documentation = [ "man:systemd.special(7)" ];
      BindsTo = [ "graphical-session.target" ];
      Wants = [
        "graphical-session-pre.target"
        "xdg-desktop-autostart.target"
      ];
      After = [ "graphical-session-pre.target" ];
      Before = [ "xdg-desktop-autostart.target" ];
    };
  };
}
