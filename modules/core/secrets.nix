{
  config,
  lib,
  options,
  pkgs,
  ...
}:
{
  # Shared defaults whenever a host imports inputs.vaultix.nixosModules.default.
  config = lib.optionalAttrs (options ? vaultix) {
    services.userborn.enable = lib.mkDefault true;
    vaultix = {
      extraPackages = [ pkgs.age-plugin-yubikey ];
      settings.hostKeys = lib.mkDefault [
        (
          if config.my.hardware.btrfsPersist.enable then
            "/persist/secrets/age-key.txt"
          else
            "/var/lib/vaultix/age-key.txt"
        )
      ];
    };
  };
}
