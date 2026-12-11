{ config, lib, ... }:
let
  cfg = config.my.boot;
in
{
  options.my.boot.enable = lib.mkEnableOption "bare-metal UEFI systemd-boot, networking, Bluetooth, and zram defaults";

  config = lib.mkIf cfg.enable {
    boot.loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };

    # Keep the hardware clock in UTC.
    time.hardwareClockInLocalTime = false;

    networking.networkmanager.enable = true;
    users.users.${config.my.user.name}.extraGroups = [ "networkmanager" ];

    hardware.enableRedistributableFirmware = true;
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    powerManagement.enable = true;
    services.upower.enable = true;
    services.fwupd.enable = false;
    services.libinput.enable = true;

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 100;
      priority = 100;
    };
    # Use zram swap only; do not add disk-backed swap files.
    swapDevices = [ ];
  };
}
