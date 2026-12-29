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
    kernelPackages = lib.mkOption {
      type = lib.types.raw;
      default = pkgs.linuxPackages_latest;
      defaultText = lib.literalExpression "pkgs.linuxPackages_latest";
      description = "Linux kernel package set for bare-metal hosts (defaults to latest mainline).";
    };
    plymouth.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable Plymouth graphical boot splash and seamless LUKS passphrase prompt.";
    };
    extraEntries = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Extra limine.conf boot entries (e.g. Windows Boot Manager chainload).";
    };
  };

  config = lib.mkIf cfg.enable {
    boot = {
      inherit (cfg) kernelPackages;
      plymouth.enable = cfg.plymouth.enable;
      consoleLogLevel = lib.mkIf cfg.plymouth.enable (lib.mkDefault 3);
      initrd.systemd.tpm2.enable = true;
      kernelParams = lib.optionals cfg.plymouth.enable [
        "quiet"
        "udev.log_level=3"
        "rd.systemd.show_status=auto"
      ];
      kernel.sysctl = {
        "kernel.sysrq" = lib.mkDefault 176;
        "vm.swappiness" = 180;
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
        "vm.page-cluster" = 0;
      };
      loader = {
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
    };
    security.tpm2 = {
      enable = true;
      tctiEnvironment.enable = true;
    };
    time.hardwareClockInLocalTime = false;

    networking.networkmanager.enable = true;
    users.users.${config.my.user.name}.extraGroups = [ "networkmanager" ];

    hardware = {
      enableRedistributableFirmware = true;
      bluetooth = {
        enable = true;
        powerOnBoot = false;
        settings.General.Experimental = true;
      };
    };

    powerManagement.enable = true;
    # Prefer earlyoom over systemd-oomd so 16 GiB RAM compile/VM spikes never kill the whole niri cgroup.
    systemd.oomd.enable = false;

    services = {
      upower.enable = true;
      fwupd.enable = true;
      pcscd.enable = true;
      udev.packages = [ pkgs.yubikey-personalization ];
      libinput.enable = true;
      fstrim.enable = true;
      # Keep docked external-display workflows alive when the laptop lid closes.
      logind.settings.Login = {
        HandleLidSwitch = "suspend";
        HandleLidSwitchExternalPower = "ignore";
        HandleLidSwitchDocked = "ignore";
      };
      earlyoom = {
        enable = true;
        freeMemThreshold = 5;
        freeSwapThreshold = 10;
        enableNotifications = lib.mkDefault config.my.desktop.enable;
        extraArgs = [
          "-g"
          "--avoid"
          "(^|/)(niri|mandara|sshd|ghostty|systemd|dbus-daemon|dbus-broker)$"
          "--prefer"
          "(^|/)(cc1plus|cc1|rustc|ld|lld|Web Content|Isolated Web Co|WebExtensions|chrome|electron|qemu-system-.*)$"
        ];
      };
    };

    environment.systemPackages = [ pkgs.sbctl ];

    zramSwap = {
      enable = true;
      algorithm = "zstd";
      memoryPercent = 100;
      priority = 100;
    };
    swapDevices = [ ];
  };
}
