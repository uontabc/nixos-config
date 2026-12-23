{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.niri;
  user = config.my.user.name;
in
{
  # When Home Manager is enabled as a NixOS module, niri-flake automatically injects its HM module.
  imports = [ inputs.niri.nixosModules.niri ];

  options.my.desktop.niri = {
    enable = lib.mkEnableOption "Niri Wayland compositor via niri-flake";
    outputs = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
      description = "Host-specific Niri output settings (programs.niri.settings.outputs).";
    };
    kanshiProfiles = lib.mkOption {
      type = lib.types.listOf lib.types.anything;
      default = [ ];
      description = "Host-specific kanshi display profiles (services.kanshi.settings).";
    };
  };

  # Niri compositor via niri-flake options backed by latest nixpkgs niri and xwayland-satellite.
  config = lib.mkIf cfg.enable {
    # Using nixpkgs' own niri and xwayland-satellite; avoid querying niri.cachix.org unnecessarily.
    niri-flake.cache.enable = false;

    programs.niri = {
      enable = true;
      package = pkgs.niri;
    };

    # Avoid racing with lxqt-policykit-agent and pulling in KDE Frameworks.
    systemd.user.services.niri-flake-polkit.enable = false;

    # Enable /dev/uinput access so Vicinae's input-server can paste directly into active windows.
    hardware.uinput.enable = true;
    users.users.${user}.extraGroups = [ "uinput" ];

    environment.systemPackages = with pkgs; [
      xwayland-satellite
      wl-clipboard
      grim
      slurp
    ];

    systemd.tmpfiles.settings."desktop-directories" = {
      "${config.users.users.${user}.home}/Pictures/Screenshots".d = {
        mode = "0755";
        inherit user;
        group = config.users.users.${user}.group;
      };
      "${config.users.users.${user}.home}/Pictures/Wallpapers".d = {
        mode = "0755";
        inherit user;
        group = config.users.users.${user}.group;
      };
    };
  };
}
