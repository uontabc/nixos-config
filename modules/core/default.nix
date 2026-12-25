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
  # Strip upstream nh's legacy Nushell vendor script without rebuilding nh.
  nhPackage = pkgs.runCommand "nh-${pkgs.nh.version}" { inherit (pkgs.nh) meta; } ''
    cp -rs "${pkgs.nh}" "$out"
    chmod -R u+w "$out"
    rm -rf "$out/share/nushell"
  '';
  mkStr =
    default: description:
    lib.mkOption {
      type = lib.types.str;
      inherit default description;
    };
in
{
  imports = [
    inputs.determinate.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-index-database.nixosModules.nix-index
    ./boot.nix
    ./dev.nix
    ./secrets.nix
    ./theme.nix
    ../hardware
    ../desktop
    ../services
  ];

  options.my = {
    user = {
      name = mkStr "uontabc" "Primary login username.";
      fullName = mkStr "uontabc" "Display name used for user metadata and Git commits.";
      email = mkStr "uontabc@gmail.com" "Primary email address used for Git configuration.";
      sshSigningKey = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "SSH public key string or path used to sign Git commits and tags (enables commit/tag signing when set).";
      };
      uid = lib.mkOption {
        type = lib.types.int;
        default = 1000;
        description = "Fixed numeric UID for the primary user.";
      };
      flakePath = mkStr "/home/${user.name}/nixos-config" "Checkout path of this flake for nh.";
      stateVersion = mkStr "26.05" "Home Manager stateVersion for the primary user.";
    };

    llmAgents = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Package names from numtide/llm-agents.nix to install via pkgs.llm-agents.";
    };
  };

  config = {
    time.timeZone = lib.mkDefault "Asia/Shanghai";
    i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
    documentation.doc.enable = lib.mkDefault false;

    nixpkgs = {
      config.allowUnfree = true;
      overlays = [
        self.overlays.default
        inputs.nur.overlays.default
        (final: _prev: {
          llm-agents = inputs.llm-agents.packages.${final.stdenv.hostPlatform.system};
        })
      ];
    };

    networking.nftables.enable = lib.mkDefault true;

    services.resolved = {
      enable = lib.mkDefault true;
      settings.Resolve = {
        DNSOverTLS = lib.mkDefault "opportunistic";
        DNSSEC = lib.mkDefault "allow-downgrade";
      };
    };

    services.journald.settings.Journal = {
      SystemMaxUse = lib.mkDefault "500M";
      MaxRetentionSec = lib.mkDefault "14day";
    };

    # Prevent multi-GiB crash dumps from landing in persisted /var/lib/systemd/coredump.
    systemd.coredump.settings.Coredump = {
      Storage = lib.mkDefault "none";
      ProcessSizeMax = lib.mkDefault 0;
    };

    boot = {
      kernelModules = [ "tcp_bbr" ];
      kernel.sysctl = {
        "net.core.default_qdisc" = lib.mkDefault "fq";
        "net.ipv4.tcp_congestion_control" = lib.mkDefault "bbr";
      };
    };

    nix = {
      # Keep `nix shell nixpkgs#...` aligned with this flake's pinned nixpkgs instead of FlakeHub weekly.
      registry.nixpkgs.flake = inputs.nixpkgs;
      settings = {
        extra-experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
        warn-dirty = false;
        fallback = true;
        connect-timeout = 10;
        min-free = 5 * 1024 * 1024 * 1024;
        max-free = 20 * 1024 * 1024 * 1024;
        extra-substituters = [
          "https://install.determinate.systems"
          "https://cache.numtide.com"
          "https://uontabc.cachix.org"
        ];
        extra-trusted-public-keys = [
          "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
        ];
      };
    };

    programs = {
      nh = {
        enable = true;
        package = nhPackage;
        flake = user.flakePath;
        clean = {
          enable = lib.mkDefault true;
          dates = lib.mkDefault "weekly";
          extraArgs = lib.mkDefault "--keep-since 14d --keep 5";
        };
      };
      nix-index-database.comma.enable = true;
      nushell.enable = true;
    };

    environment = {
      shells = [ pkgs.nushell ];
      # Expose package-provided Fish completions so Carapace's fish bridge covers tools like determinate-nixd.
      pathsToLink = [ "/share/fish" ];
      systemPackages = [
        pkgs.git
        pkgs.gh
      ]
      ++ map (name: pkgs.llm-agents.${name}) config.my.llmAgents;
    };

    users.users.${user.name} = {
      isNormalUser = true;
      inherit (user) uid;
      home = "/home/${user.name}";
      description = user.fullName;
      shell = pkgs.nushell;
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
          ../home
        ]
        ++ lib.optional config.my.desktop.enable ../home/desktop;
        home.stateVersion = user.stateVersion;
      };
    };
  };
}
