{
  flake.modules.nixos.btop =
    {
      identity,
      lib,
      pkgs,
      ...
    }:
    let
      configFile = import ../../lib/maid-config-file.nix { inherit pkgs; };
    in
    {
      users.users.${identity.username}.maid = lib.mkMerge [
        {
          file.xdg_config."btop/themes/bluney-light.theme".source =
            ../../lib/themes/bluney/bluney-light.theme;
        }
        (configFile {
          path = "btop/btop.conf";
          # btop saves its layout on exit; keep the generated defaults writable.
          writable = true;
          text = ''
            color_theme = "bluney-light"
            theme_background = true
            truecolor = true
          '';
        })
      ];
    };
}
