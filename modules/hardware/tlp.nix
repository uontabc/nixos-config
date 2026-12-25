{ config, lib, ... }:
let
  cfg = config.my.hardware.tlp;
in
{
  options.my.hardware.tlp = {
    enable = lib.mkEnableOption "TLP laptop power management with power-profiles-daemon D-Bus compatibility (tlp-pd)";
    settings = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.oneOf [
          lib.types.bool
          lib.types.int
          lib.types.float
          lib.types.str
          (lib.types.listOf lib.types.str)
        ]
      );
      default = { };
      description = "Host-specific TLP settings merged over laptop defaults (e.g. battery charge thresholds).";
    };
  };

  config = lib.mkIf cfg.enable {
    # tlp-pd implements the power-profiles-daemon D-Bus API for Mandara Shell and GameMode.
    services.power-profiles-daemon.enable = false;

    services.tlp = {
      enable = true;
      pd.enable = true;
      settings = lib.mkMerge [
        {
          CPU_SCALING_GOVERNOR_ON_AC = lib.mkDefault "performance";
          CPU_SCALING_GOVERNOR_ON_BAT = lib.mkDefault "powersave";
          CPU_ENERGY_PERF_POLICY_ON_AC = lib.mkDefault "balance_performance";
          CPU_ENERGY_PERF_POLICY_ON_BAT = lib.mkDefault "power";
          CPU_BOOST_ON_AC = lib.mkDefault 1;
          CPU_BOOST_ON_BAT = lib.mkDefault 0;
          PLATFORM_PROFILE_ON_AC = lib.mkDefault "balanced";
          PLATFORM_PROFILE_ON_BAT = lib.mkDefault "low-power";
          # Avoid breaking USB HID/YubiKey/audio peripherals with aggressive autosuspend.
          USB_AUTOSUSPEND = lib.mkDefault 0;
        }
        cfg.settings
      ];
    };
  };
}
