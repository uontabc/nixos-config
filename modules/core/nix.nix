{
  config,
  inputs,
  lib,
  pkgs,
  self,
  ...
}:
{
  nixpkgs = {
    config.allowUnfree = true;
    # Apply repo overlays (custom packages + QQ Wayland wrapper) and lazy NUR entry point.
    overlays = [
      self.overlays.default
      inputs.nur.overlays.default
    ];
  };

  nix = {
    # Track the stable Lix CLI and daemon.
    package = pkgs.lixPackageSets.stable.lix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      warn-dirty = false;
    };
    gc = {
      automatic = lib.mkDefault true;
      dates = lib.mkDefault "weekly";
      options = lib.mkDefault "--delete-older-than 30d";
    };
  };

  programs.nh = {
    enable = true;
    flake = config.my.user.flakePath;
  };

  environment.systemPackages = with pkgs; [
    git
    gh
  ];
}
