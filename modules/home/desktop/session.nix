{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  mandaraEnabled = osConfig.my.desktop.mandara.enable;
  gamingEnabled = osConfig.my.desktop.gaming.enable;
  niriEnabled = osConfig.my.desktop.niri.enable;
  mangoEnabled = osConfig.my.desktop.mango.enable;
  sessionEnabled = niriEnabled || mangoEnabled;
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
  wlopm = lib.getExe pkgs.wlopm;
  loginctl = "${pkgs.systemd}/bin/loginctl";
  systemctl = "${pkgs.systemd}/bin/systemctl";
  kanshiProfiles =
    if mangoEnabled then
      osConfig.my.desktop.mango.kanshiProfiles
    else
      osConfig.my.desktop.niri.kanshiProfiles;
  dpmsOffCmd =
    if mangoEnabled then ''"${wlopm}" --off "*"'' else ''"${niriBin}" msg action power-off-monitors'';
  dpmsOnCmd = if mangoEnabled then "${wlopm} --on '*'" else "${niriBin} msg action power-on-monitors";

  # Guard idle transitions against active GameMode (e.g. gamepad gaming without mouse/keyboard
  # activity) and apply separate policies for battery (5m lock / 7m DPMS / 15m suspend) vs AC
  # (10m lock / 15m DPMS, no forced suspend).
  idleGuard = pkgs.writeShellScript "wayland-idle-guard" ''
    mode="$1"
    action="$2"

    runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
    sentinel="$runtime_dir/gamemode-active"
    if ${lib.boolToString gamingEnabled}; then
      status="$(${pkgs.gamemode}/bin/gamemoded -s 2>/dev/null || true)"
      case "$status" in
        *"is active"*) exit 0 ;;
        *"is inactive"*) ${pkgs.coreutils}/bin/rm -f "$sentinel" ;;
      esac
    fi
    if [ -e "$sentinel" ]; then
      exit 0
    fi

    on_ac_power() {
      has_battery=0
      for ps in /sys/class/power_supply/*; do
        [ -r "$ps/type" ] || continue
        ptype="$(${pkgs.coreutils}/bin/cat "$ps/type")"
        if [ "$ptype" = "Battery" ]; then
          has_battery=1
        elif [ -r "$ps/online" ] && [ "$(${pkgs.coreutils}/bin/cat "$ps/online")" = "1" ]; then
          return 0
        fi
      done
      [ "$has_battery" -eq 0 ]
    }

    case "$mode" in
      battery-only) on_ac_power && exit 0 ;;
      ac-only) on_ac_power || exit 0 ;;
      any) ;;
      *) exit 1 ;;
    esac

    case "$action" in
      lock)
        if ${lib.boolToString mandaraEnabled}; then
          exec "${loginctl}" lock-session
        fi
        ;;
      dpms-off)
        exec ${dpmsOffCmd}
        ;;
      late-idle)
        if on_ac_power; then
          exec ${dpmsOffCmd}
        else
          exec "${systemctl}" suspend
        fi
        ;;
    esac
  '';
in
lib.mkIf sessionEnabled {
  services = {
    # Auto-mount removable drives via udisks2 and send desktop notifications (no tray target needed).
    udiskie = {
      enable = true;
      automount = true;
      notify = true;
      tray = "never";
    };

    # Track the most recently active MPRIS player so media keys always target what is playing.
    playerctld.enable = true;

    # Mandara already handles logind Lock (`loginctl lock-session`) and PrepareForSleep locking
    # with a delay inhibitor; swayidle drives AC/battery-aware idle timeouts and DPMS recovery.
    swayidle = {
      enable = true;
      events.after-resume = dpmsOnCmd;
      timeouts = [
        {
          timeout = 300;
          command = "${idleGuard} battery-only lock";
        }
        {
          timeout = 420;
          command = "${idleGuard} battery-only dpms-off";
          resumeCommand = dpmsOnCmd;
        }
        {
          timeout = 600;
          command = "${idleGuard} any lock";
        }
        {
          timeout = 900;
          command = "${idleGuard} any late-idle";
          resumeCommand = dpmsOnCmd;
        }
      ];
    };

    # Manage host-defined external/laptop display switching without overriding compositor modes or scale.
    kanshi = lib.mkIf (kanshiProfiles != [ ]) {
      enable = true;
      settings = kanshiProfiles;
    };
  };
}
