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
  config = lib.mkMerge [
    {
      # Using nixpkgs' own niri; avoid querying niri.cachix.org or evaluating niri-flake's stale default package.
      niri-flake.cache.enable = false;
      programs.niri.package = pkgs.niri;
    }
    (lib.mkIf cfg.enable {
      programs.niri.enable = true;

      # Avoid racing with Mandara's built-in polkit agent and pulling in KDE Frameworks.
      systemd.user.services.niri-flake-polkit.enable = lib.mkIf config.my.desktop.mandara.enable false;

      environment.systemPackages = with pkgs; [
        xwayland-satellite
        wl-clipboard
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
    })
  ];
}
