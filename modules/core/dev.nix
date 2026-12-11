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
  options.my.dev.enable = lib.mkEnableOption "shared Zsh, Neovim, direnv, nix-ld, and CLI development tools";

  config = lib.mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestions.enable = true;
      syntaxHighlighting.enable = true;
      promptInit = "";
    };

    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };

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
      # Baseline LSPs/formatters for editing this repo; project toolchains live in devShells.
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
      fzf
      bat
      eza
      zoxide
      starship
      btop
      fastfetch
      yazi
      tree
      file
      which
      trash-cli
    ];
  };
}
