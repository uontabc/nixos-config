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
  # Upstream nh 4.5.2 ships a legacy `{|spans| ...}` vendor/autoload/nh.nu that triggers
  # Nushell 0.117+ deprecation warnings and wraps fzf's `@interactive` completer after config.nu.
  # Strip that script without rebuilding nh; modules/home/shell.nix registers a `[place]` completer.
  nhPackage = pkgs.runCommand "nh-${pkgs.nh.version}" { inherit (pkgs.nh) meta; } ''
    mkdir -p "$out/share"
    for entry in "${pkgs.nh}"/*; do
      name=$(basename "$entry")
      if [ "$name" != "share" ]; then
        ln -s "$entry" "$out/$name"
      fi
    done
    for dir in "${pkgs.nh}"/share/*; do
      name=$(basename "$dir")
      if [ "$name" != "nushell" ]; then
        ln -s "$dir" "$out/share/$name"
      fi
    done
  '';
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

    programs.nh = {
      enable = true;
      package = nhPackage;
      flake = user.flakePath;
      clean = {
        enable = lib.mkDefault true;
        dates = lib.mkDefault "weekly";
        extraArgs = lib.mkDefault "--keep-since 14d --keep 5";
      };
    };

    programs.nix-index-database.comma.enable = true;
    programs.nushell.enable = true;
    environment.shells = [ pkgs.nushell ];
    # Expose package-provided Fish completions so Carapace's fish bridge covers tools like determinate-nixd.
    environment.pathsToLink = [ "/share/fish" ];

    environment.systemPackages = [
      pkgs.git
      pkgs.gh
    ]
    ++ map (name: pkgs.llm-agents.${name}) config.my.llmAgents;

    users.users.${user.name} = {
      isNormalUser = true;
      uid = user.uid;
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
