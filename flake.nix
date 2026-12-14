{
  description = "uontabc's NixOS configurations (studio desktop and core WSL)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep niri's upstream inputs intact while using nixpkgs' latest niri/xwayland-satellite packages.
    niri.url = "github:sodiboo/niri-flake";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation.url = "github:nix-community/preservation";

    vaultix = {
      url = "github:milieuim/vaultix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep llm-agents' own nixpkgs pin so prebuilt binaries hit cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Keep rkdeveloptool-gui's own nixpkgs pin so prebuilt binaries hit uontabc.cachix.org.
    rkdeveloptool-gui.url = "github:uontabc/RKDevelopTool-GUI.nix";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    let
      mkHost =
        {
          system ? "x86_64-linux",
          hostPath,
          enableVaultix ? false,
        }:
        inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs self;
          };
          modules = [
            ./modules/core
            hostPath
          ]
          ++ inputs.nixpkgs.lib.optional enableVaultix inputs.vaultix.nixosModules.default;
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.vaultix.flakeModules.default ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake = {
        overlays.default = import ./overlays;

        nixosConfigurations = {
          # Flip enableVaultix = true after setting vaultix.settings.hostPubkey and running `renc`.
          studio = mkHost { hostPath = ./hosts/studio; };
          core = mkHost { hostPath = ./hosts/core; };
        };

        vaultix = {
          # Automatically include every NixOS host that enables vaultix.
          nodes = inputs.nixpkgs.lib.filterAttrs (_: cfg: cfg.config ? vaultix) self.nixosConfigurations;
          cache = "./secrets/cache";
          defaultSecretDirectory = "./secrets";
          # Set to your YubiKey / age identity file once created (e.g. ./secrets/yubikey-identity.txt).
          identity = null;
          extraRecipients = [ ];
          extraPackages = [
            inputs.nixpkgs.legacyPackages.x86_64-linux.age-plugin-yubikey
          ];
        };

        templates = {
          rust = {
            path = ./templates/rust;
            description = "Rust project with pinned dependencies and direnv";
          };
          cpp = {
            path = ./templates/cpp;
            description = "C++ project with pinned dependencies and direnv";
          };
        };
      };

      perSystem =
        {
          inputs',
          pkgs,
          system,
          ...
        }:
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };

          packages = {
            inherit (pkgs) fcitx5-themes-candlelight;
            vaultix = inputs'.vaultix.packages.default;
          }
          // inputs.nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
            inherit (pkgs) bay-browser;
          };

          checks = {
            formatting = pkgs.runCommand "check-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
              find ${self} -name '*.nix' -exec nixfmt --check {} +
              touch "$out"
            '';
          };

          apps = {
            disko = {
              type = "app";
              program = "${inputs'.disko.packages.default}/bin/disko";
              meta.description = "Declarative disk partitioning and formatting with Disko";
            };
            nixos-anywhere = {
              type = "app";
              program = "${pkgs.nixos-anywhere}/bin/nixos-anywhere";
              meta.description = "Install NixOS on remote machines over SSH";
            };
          };

          devShells = {
            default = pkgs.mkShellNoCC {
              name = "nixos-config";
              packages = with pkgs; [
                nixfmt
                nil
                nixos-anywhere
                nh
                inputs'.vaultix.packages.default
              ];
            };
            rust = import ./templates/rust/shell.nix { inherit pkgs; };
            cpp = import ./templates/cpp/shell.nix { inherit pkgs; };
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
