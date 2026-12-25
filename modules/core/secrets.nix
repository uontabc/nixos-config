{
  config,
  lib,
  options,
  pkgs,
  ...
}:
let
  u2fCfg = config.my.security.yubikeyU2f;
in
{
  options.my.security.yubikeyU2f = {
    enable = lib.mkEnableOption "YubiKey FIDO2/U2F touch authentication for sudo, polkit, login, and screenlock (enable after enrolling ~/.config/Yubico/u2f_keys with pamu2fcfg)";
    authFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional global pam_u2f authfile path (defaults to per-user ~/.config/Yubico/u2f_keys).";
    };
  };

  config = lib.mkMerge [
    # Shared defaults whenever a host imports inputs.vaultix.nixosModules.default.
    (lib.optionalAttrs (options ? vaultix) {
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
    })

    (lib.mkIf u2fCfg.enable {
      services.udev.packages = [ pkgs.yubikey-personalization ];
      environment.systemPackages = [ pkgs.pam_u2f ];
      security.pam = {
        u2f = {
          control = "sufficient";
          settings = {
            cue = true;
          }
          // lib.optionalAttrs (u2fCfg.authFile != null) {
            authfile = u2fCfg.authFile;
          };
        };
        services = {
          sudo.u2f.enable = true;
          polkit-1.u2f.enable = true;
          login.u2f.enable = true;
        }
        // lib.optionalAttrs config.my.desktop.mandara.enable {
          mandara-lock.u2f.enable = true;
        };
      };
    })
  ];
}
