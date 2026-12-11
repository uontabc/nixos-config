{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.gaming;
in
{
  options.my.desktop.gaming.enable = lib.mkEnableOption "Steam, Gamescope, and compatibility tools";

  config = lib.mkIf cfg.enable {
    programs.gamescope.enable = true;

    programs.steam = {
      enable = true;
      package = pkgs.steam.override {
        extraProfile = ''
          # pressure-vessel hides /run/current-system while keeping /nix/store visible.
          export XCURSOR_PATH="${pkgs.bibata-cursors}/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
        '';
      };
      extraPackages = [
        pkgs.bibata-cursors
        pkgs.gamescope
      ];
      extraCompatPackages = [ pkgs.dwproton-bin ];
    };
  };
}
