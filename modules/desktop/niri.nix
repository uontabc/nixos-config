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

  options.my.desktop.niri.enable = lib.mkEnableOption "Niri Wayland compositor via niri-flake";

  config = lib.mkIf cfg.enable {
    # Use nixpkgs' niri (26.04) and xwayland-satellite (0.8.2) for cache.nixos.org hits;
    # niri-flake's niri-stable overlay (25.08) still requires removed libdisplay-info_0_2.
    programs.niri = {
      enable = true;
      package = pkgs.niri;
    };

    # Required so swaylock-effects can authenticate the user when unlocking.
    security.pam.services.swaylock = { };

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
    };
  };
}
