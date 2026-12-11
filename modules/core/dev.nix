{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.dev;
in
{
  options.my.dev.enable = lib.mkEnableOption "shared shell login registration, direnv, nix-ld, and CLI tools";

  config = lib.mkIf cfg.enable {
    # Full interactive Zsh, Starship, Zoxide, Fzf, Yazi, and Nixvim setup lives under modules/home/.
    programs.zsh.enable = true;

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
