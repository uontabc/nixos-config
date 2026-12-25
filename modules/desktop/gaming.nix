{
  config,
  lib,
  pkgs,
  ...
}:
let
  user = config.my.user.name;

  # gamemoded runs with a minimal pkexec-only PATH, so hooks must use absolute store paths.
  gamemodeStart = pkgs.writeShellScript "gamemode-start" ''
    runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
    ${pkgs.coreutils}/bin/touch "$runtime_dir/gamemode-active"
  '';
  gamemodeEnd = pkgs.writeShellScript "gamemode-end" ''
    runtime_dir="''${XDG_RUNTIME_DIR:-/run/user/$(${pkgs.coreutils}/bin/id -u)}"
    ${pkgs.coreutils}/bin/rm -f "$runtime_dir/gamemode-active"
  '';
in
{
  options.my.desktop.gaming.enable =
    lib.mkEnableOption "Steam, GameMode, Gamescope, MangoHud, and compatibility tools";

  # Steam, Wayland microcompositor, performance overlays, and compatibility tools.
  config = lib.mkIf config.my.desktop.gaming.enable {
    hardware.steam-hardware.enable = true;

    programs = {
      steam = {
        enable = true;
        extest.enable = true;
        package = pkgs.steam.override {
          extraProfile = ''
            # pressure-vessel hides /run/current-system while keeping /nix/store visible.
            export XCURSOR_PATH="${pkgs.bibata-cursors}/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
          '';
        };
        extraPackages = [ pkgs.bibata-cursors ];
        extraCompatPackages = [ pkgs.dwproton-bin ];
      };

      gamemode = {
        enable = true;
        settings = {
          general = {
            renice = 10;
            inhibit_screensaver = 1;
            softrealtime = "auto";
          };
          custom = {
            start = toString gamemodeStart;
            end = toString gamemodeEnd;
          };
        };
      };

      gamescope = {
        enable = true;
        capSysNice = true;
      };
    };
    users.users.${user}.extraGroups = [ "gamemode" ];

    environment.systemPackages = with pkgs; [
      mangohud
      protontricks
    ];
  };
}
