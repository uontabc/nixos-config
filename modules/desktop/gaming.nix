{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      # Also expose Gamescope outside Steam for nested desktop use.
      programs.gamescope.enable = true;

      # Includes the Steam runtime, controller rules and 32-bit audio support.
      # Remote Play / LAN transfer firewall ports remain closed by default.
      programs.steam = {
        enable = true;
        package = pkgs.steam.override {
          extraProfile = ''
            # pressure-vessel hides /run/current-system, but keeps /nix/store visible.
            export XCURSOR_PATH="${pkgs.bibata-cursors}/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
          '';
        };
        # Include Gamescope in Steam's FHS environment as well.
        extraPackages = [
          pkgs.bibata-cursors
          pkgs.gamescope
        ];
        extraCompatPackages = [ pkgs.dwproton-bin ];
      };
    };
}
