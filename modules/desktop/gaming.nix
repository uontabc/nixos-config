{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.desktop.gaming.enable = lib.mkEnableOption "Steam and compatibility tools";

  # Steam and compatibility tools.
  config = lib.mkIf config.my.desktop.gaming.enable {
    programs.steam = {
      enable = true;
      package = pkgs.steam.override {
        extraProfile = ''
          # pressure-vessel hides /run/current-system while keeping /nix/store visible.
          export XCURSOR_PATH="${pkgs.bibata-cursors}/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
        '';
      };
      extraPackages = [ pkgs.bibata-cursors ];
      extraCompatPackages = [ pkgs.dwproton-bin ];
    };
  };
}
