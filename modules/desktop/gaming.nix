{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;
in
{
  options.my.desktop.gaming.enable =
    lib.mkEnableOption "Steam, GameMode, Gamescope, MangoHud, and compatibility tools";

  # Steam, Wayland microcompositor, performance overlays, and compatibility tools.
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

    programs.gamemode.enable = true;
    programs.gamescope.enable = true;
    users.users.${user}.extraGroups = [ "gamemode" ];

    environment.systemPackages = with pkgs; [
      mangohud
      protontricks
    ];
  };
}
