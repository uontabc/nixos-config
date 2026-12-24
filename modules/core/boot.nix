{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.boot;
  theme = config.my.theme;
  stripHash = lib.removePrefix "#";
in
{
  options.my.boot = {
    enable = lib.mkEnableOption "bare-metal UEFI Limine bootloader, TPM2, networking, Bluetooth, fwupd, pcscd, and zram defaults";
    secureBoot.enable = lib.mkEnableOption "UEFI Secure Boot via Limine and sbctl (enable after creating keys with sbctl)";
    extraEntries = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra limine.conf boot entries (e.g. Windows Boot Manager chainload).";
    };
  };

  config = lib.mkIf cfg.enable {
    boot.loader = {
      limine = {
        enable = true;
        efiSupport = true;
        biosSupport = false;
        enableEditor = false;
        maxGenerations = 10;
        inherit (cfg) extraEntries;
        secureBoot.enable = cfg.secureBoot.enable;
        style = {
          wallpapers = [ ];
          backdrop = stripHash theme.colors.mantle;
          interface = {
            branding = "NixOS";
            brandingColor = stripHash theme.accent;
            helpColor = stripHash theme.colors.subtext0;
            helpColorBright = stripHash theme.accent;
          };
          graphicalTerminal = {
            enable = true;
            font.scale = "2x2";
            palette = lib.concatMapStringsSep ";" stripHash (lib.take 8 theme.ansi);
            brightPalette = lib.concatMapStringsSep ";" stripHash (lib.drop 8 theme.ansi);
            foreground = stripHash theme.fg;
            background = "00${stripHash theme.bg}";
            brightForeground = stripHash theme.accent;
            brightBackground = stripHash theme.colors.surface0;
            margin = 0;
            marginGradient = 0;
          };
        };
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
    boot.initrd.systemd.tpm2.enable = true;
    security.tpm2 = {
      enable = true;
      tctiEnvironment.enable = true;
    };
    time.hardwareClockInLocalTime = false;

    networking.networkmanager.enable = true;
    users.users.${config.my.user.name}.extraGroups = [ "networkmanager" ];

    hardware.enableRedistributableFirmware = true;
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings.General.Experimental = true;
    };

    powerManagement.enable = true;
    services.upower.enable = true;
    services.fwupd.enable = true;
    services.pcscd.enable = true;
    services.libinput.enable = true;
    services.fstrim.enable = true;

    # Keep docked external-display workflows alive when the laptop lid closes.
    services.logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };

    # Prevent Wayland freezes under heavy compile/RAM+zram pressure on 16 GiB hosts.
    systemd.oomd = {
      enableRootSlice = true;
      enableUserSlices = true;
    };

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
