{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.dev.enable = lib.mkEnableOption "shared Zsh registration, direnv, nix-ld, and CLI development tools";

  config = lib.mkIf config.my.dev.enable {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        zlib
        zstd
        openssl
        curl
        libffi
        libGL
        libGLU
        glib
        libgcc
      ];
    };

    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    environment.systemPackages = with pkgs; [
      # Baseline LSPs and formatters for editing this repo; project toolchains live in devShells.
      nil
      nixfmt
      nix-output-monitor
      lua-language-server
      stylua
      prettier
      # Age + YubiKey tooling for vaultix secrets.
      age
      age-plugin-yubikey
      # Core CLI utilities shared across hosts.
      git-lfs
      lazygit
      curl
      wget
      jq
      unzip
      zip
      ripgrep
      fd
      bat
      eza
      btop
      fastfetch
      tree
      file
      which
      trash-cli
    ];
  };
}
