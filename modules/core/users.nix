{
  config,
  inputs,
  lib,
  pkgs,
  self,
  ...
}:
let
  user = config.my.user;
in
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  options.my.user = {
    name = lib.mkOption {
      type = lib.types.str;
      default = "uontabc";
      description = "Primary login username.";
    };
    fullName = lib.mkOption {
      type = lib.types.str;
      default = "uontabc";
      description = "Display name used for user metadata and Git commits.";
    };
    email = lib.mkOption {
      type = lib.types.str;
      default = "uontabc@gmail.com";
      description = "Primary email address used for Git configuration.";
    };
    uid = lib.mkOption {
      type = lib.types.int;
      default = 1000;
      description = "Fixed numeric UID for the primary user.";
    };
    flakePath = lib.mkOption {
      type = lib.types.str;
      default = "/home/${user.name}/nixos-config";
      description = "Checkout location of this flake used by nh and tooling.";
    };
    stateVersion = lib.mkOption {
      type = lib.types.str;
      default = "26.05";
      description = "Home Manager stateVersion for the primary user.";
    };
  };

  config = {
    users.users.${user.name} = {
      isNormalUser = true;
      uid = user.uid;
      home = "/home/${user.name}";
      description = user.fullName;
      shell = pkgs.zsh;
      extraGroups = [
        "wheel"
        "video"
        "render"
      ];
    };

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "hm-bak";
      extraSpecialArgs = {
        inherit inputs self;
      };
      users.${user.name} = {
        imports = [
          ../../home/common.nix
        ]
        ++ lib.optional config.my.desktop.enable ../../home/desktop;
        home.stateVersion = user.stateVersion;
      };
    };
  };
}
