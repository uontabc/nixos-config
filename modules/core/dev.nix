{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.dev.enable = lib.mkEnableOption "shared direnv, nix-ld, and CLI development tools";

  config = lib.mkIf config.my.dev.enable {
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
      silent = true;
      # NixOS's default Nushell hook clobbers $env.SHELL via case-insensitive `shell`;
      # modules/home/shell.nix provides a Nushell-safe pre_prompt hook instead.
      enableNushellIntegration = false;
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
      ];
    };

    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

    environment.systemPackages = with pkgs; [
      # Baseline LSPs, linters, formatters, and Nix tools; project toolchains live in devShells.
      nixd
      nixfmt
      deadnix
      statix
      nix-output-monitor
      nvd
      dix
      nix-diff
      nix-tree
      nix-inspect
      nix-melt
      lua-language-server
      stylua
      prettier
      # Age + YubiKey tooling for vaultix secrets and FIDO2/U2F enrollment.
      age
      age-plugin-yubikey
      pam_u2f
      # Core CLI, archive, and diff utilities shared across hosts.
      git-lfs
      lazygit
      difftastic
      curl
      wget
      jq
      yq-go
      unzip
      zip
      _7zz
      unrar
      zstd
      ripgrep
      fd
      sd
      bat
      eza
      btop
      dust
      duf
      procs
      tokei
      hyperfine
      tealdeer
      glow
      fastfetch
      tree
      file
      which
      trash-cli
      # Hardware and network diagnostics for bare-metal troubleshooting.
      lm_sensors
      usbutils
      lsof
      nvme-cli
      dnsutils
      ethtool
    ];
  };
}
