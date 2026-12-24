{
  lib,
  osConfig,
  ...
}:
let
  mandaraEnabled = osConfig.my.desktop.mandara.enable;
  mandaraBin = lib.getExe osConfig.programs.mandara.package;
  niriBin = "${osConfig.programs.niri.package}/bin/niri";
  kanshiProfiles = osConfig.my.desktop.niri.kanshiProfiles;
in
lib.mkIf osConfig.my.desktop.niri.enable {
  # Auto-mount removable drives via udisks2 and send desktop notifications (no tray target needed).
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "never";
  };

  # Track the most recently active MPRIS player so media keys always target what is playing.
  services.playerctld.enable = true;

  # Mandara already handles logind Lock (`loginctl lock-session`) and PrepareForSleep locking
  # with a delay inhibitor; swayidle only drives idle timeouts and Niri monitor power recovery.
  services.swayidle = {
    enable = true;
    events.after-resume = "${niriBin} msg action power-on-monitors";
    timeouts =
      lib.optional mandaraEnabled {
        timeout = 300;
        command = "${mandaraBin} msg lock";
      }
      ++ [
        {
          timeout = 420;
          command = "${niriBin} msg action power-off-monitors";
          resumeCommand = "${niriBin} msg action power-on-monitors";
        }
      ];
  };

  # Manage host-defined external/laptop display switching without overriding Niri's modes or scale.
  services.kanshi = lib.mkIf (kanshiProfiles != [ ]) {
    enable = true;
    settings = kanshiProfiles;
  };
}
