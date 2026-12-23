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
  stripHash = hex: lib.removePrefix "#" hex;

  swaylock = lib.getExe pkgs.swaylock-effects;
  pgrep = "${pkgs.procps}/bin/pgrep";
  lockIfUnlocked = "${pkgs.bash}/bin/sh -c '${pgrep} -x swaylock >/dev/null || exec ${swaylock} -f'";
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
  kanshiProfiles = osConfig.my.desktop.niri.kanshiProfiles;
in
lib.mkIf osConfig.my.desktop.niri.enable {
  home.packages = [ pkgs.swaylock-effects ] ++ lib.optional (!dynamicTheme.enable) pkgs.swaybg;

  # Auto-mount removable drives via udisks2 and send notifications to ashell (no tray target needed).
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };

  services.swayidle = {
    enable = true;
    events = {
      before-sleep = lockIfUnlocked;
      after-resume = "${niriBin} msg action power-on-monitors";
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

  systemd.user.services = {
    lxqt-policykit-agent = {
      Unit = {
        Description = "LXQt PolicyKit authentication agent";
        ConditionEnvironment = "WAYLAND_DISPLAY";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        Type = "simple";
        ExecStart = "${pkgs.lxqt.lxqt-policykit}/bin/lxqt-policykit-agent";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    awww-daemon = lib.mkIf dynamicTheme.enable {
      Unit = {
        Description = "Animated Wayland wallpaper daemon";
        ConditionEnvironment = "WAYLAND_DISPLAY";
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
      };
      Service = {
        Type = "simple";
        ExecStart = "${pkgs.awww}/bin/awww-daemon";
        Restart = "on-failure";
        RestartSec = 2;
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    theme-restore = lib.mkIf dynamicTheme.enable {
      Unit = {
        Description = "Restore dynamic wallpaper and desktop theme";
        ConditionEnvironment = "WAYLAND_DISPLAY";
        PartOf = [ "graphical-session.target" ];
        After = [
          "graphical-session.target"
          "awww-daemon.service"
        ];
        Wants = [ "awww-daemon.service" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${lib.getExe dynamicTheme.package} --restore";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };

  # Manage host-defined external/laptop display switching without overriding Niri's modes or scale.
  services.kanshi = lib.mkIf (kanshiProfiles != [ ]) {
    enable = true;
    settings = kanshiProfiles;
  };

  xdg.configFile."swaylock/config" =
    if dynamicTheme.enable then
      {
        source = config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/swaylock.conf";
      }
    else
      {
        text = ''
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
      };
}
