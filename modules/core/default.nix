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
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.nix-index-database.nixosModules.nix-index
    inputs.sops-nix.nixosModules.sops
    ./theme.nix
    ../hardware
    ../hardware/btrfs-persist.nix
    ../desktop
    ../services/virt.nix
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

    boot = {
      enable = lib.mkEnableOption "bare-metal UEFI systemd-boot, networking, Bluetooth, fwupd, and zram defaults";
      secureBoot.enable = lib.mkEnableOption "UEFI Secure Boot via Lanzaboote (enable after creating keys with sbctl)";
    };
    secrets = {
      enable = lib.mkEnableOption "sops-nix declarative secrets management";
      defaultSopsFile = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Path to the host's sops-encrypted YAML secrets file.";
      };
      ageKeyFile = lib.mkOption {
        type = lib.types.str;
        default =
          if config.my.hardware.btrfsPersist.enable then
            "/persist/secrets/age-key.txt"
          else
            "/var/lib/sops-nix/key.txt";
        description = "Age private key file used by sops-nix to decrypt secrets.";
      };
    };
    dev.enable = lib.mkEnableOption "shared Zsh registration, direnv, nix-ld, and CLI development tools";
    llmAgents = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Package names from numtide/llm-agents.nix to install via pkgs.llm-agents.";
    };
  };

  config = lib.mkMerge [
    # Always-on core: locale, Nix/Lix, nh, overlays, user account, and Home Manager integration.
    {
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
        package = pkgs.lixPackageSets.latest.lix;
        settings = {
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          auto-optimise-store = true;
          warn-dirty = false;
          extra-substituters = [
            "https://cache.numtide.com"
            "https://uontabc.cachix.org"
          ];
          extra-trusted-public-keys = [
            "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
            "uontabc.cachix.org-1:R1hxMIqkOeteeViV0Nb09aY7j/AnOHX8UAwPINmi+uY="
          ];
        };
      };

      programs.nh = {
        enable = true;
        flake = user.flakePath;
        clean = {
          enable = lib.mkDefault true;
          dates = lib.mkDefault "weekly";
          extraArgs = lib.mkDefault "--keep-since 14d --keep 5";
        };
      };

      programs.nix-index-database.comma.enable = true;
      programs.zsh.enable = true;

      sops.age.sshKeyPaths = lib.mkDefault [ ];
      sops.gnupg.sshKeyPaths = lib.mkDefault [ ];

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
            ../home/common.nix
          ]
          ++ lib.optional config.my.desktop.enable ../home/desktop;
          home.stateVersion = user.stateVersion;
        };
      };
    }

    # Declarative sops-nix secret decryption (enabled per host once age key and secrets file exist).
    (lib.mkIf config.my.secrets.enable {
      sops = {
        defaultSopsFile = lib.mkIf (
          config.my.secrets.defaultSopsFile != null
        ) config.my.secrets.defaultSopsFile;
        age.keyFile = config.my.secrets.ageKeyFile;
        secrets."user-password".neededForUsers = true;
      };
    })

    # Bare-metal UEFI boot, networking, Bluetooth, fwupd, and zram defaults.
    (lib.mkIf config.my.boot.enable {
      boot.loader = {
        systemd-boot = {
          enable = !config.my.boot.secureBoot.enable;
          configurationLimit = 10;
        };
        efi.canTouchEfiVariables = true;
        timeout = 5;
      };
      boot.lanzaboote = lib.mkIf config.my.boot.secureBoot.enable {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
      };
      time.hardwareClockInLocalTime = false;

      networking.networkmanager.enable = true;
      users.users.${user.name}.extraGroups = [ "networkmanager" ];

      hardware.enableRedistributableFirmware = true;
      hardware.bluetooth = {
        enable = true;
        powerOnBoot = false;
      };

      powerManagement.enable = true;
      services.upower.enable = true;
      services.fwupd.enable = true;
      services.libinput.enable = true;

      environment.systemPackages = [ pkgs.sbctl ];

      zramSwap = {
        enable = true;
        algorithm = "zstd";
        memoryPercent = 100;
        priority = 100;
      };
      swapDevices = [ ];
      boot.kernel.sysctl = {
        "vm.swappiness" = 180;
        "vm.watermark_boost_factor" = 0;
        "vm.watermark_scale_factor" = 125;
        "vm.page-cluster" = 0;
      };
    })

    # Shared development tools (Zsh/Starship/Yazi/Nixvim live under modules/home/).
    (lib.mkIf config.my.dev.enable {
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
        # Secrets tooling for sops-nix.
        age
        sops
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
    })
  ];
}
