{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.boot;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.my.boot = {
    enable = lib.mkEnableOption "bare-metal UEFI systemd-boot, networking, Bluetooth, fwupd, pcscd, and zram defaults";
    secureBoot.enable = lib.mkEnableOption "UEFI Secure Boot via Lanzaboote (enable after creating keys with sbctl)";
  };

  config = lib.mkIf cfg.enable {
    boot.loader = {
      systemd-boot = {
        enable = !cfg.secureBoot.enable;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
    boot.lanzaboote = lib.mkIf cfg.secureBoot.enable {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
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
    services.fwupd.enable = true;
    services.pcscd.enable = true;
    services.libinput.enable = true;

    environment.systemPackages = [ pkgs.sbctl ];

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 100;
      priority = 100;
    };
    swapDevices = [ ];
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
      "vm.page-cluster" = 0;
    };
  };
}
