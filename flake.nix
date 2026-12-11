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

    # Do not override niri's nixpkgs input so its Cachix binary cache stays valid.
    niri.url = "github:sodiboo/niri-flake";

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation.url = "github:nix-community/preservation";

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    pi.url = "github:lukasl-dev/pi.nix";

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
        }:
        inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs self;
          };
          modules = [
            ./modules/core
            hostPath
          ];
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake = {
        overlays.default = import ./overlays;

        nixosConfigurations = {
          studio = mkHost { hostPath = ./hosts/studio; };
          core = mkHost { hostPath = ./hosts/core; };
        };

        templates = {
          python = {
            path = ./templates/python;
            description = "Python project with pinned dependencies and direnv";
          };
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
        let
          defaultTheme = import ./assets/themes/bluney;
          vscodeBundle = import ./home/desktop/_vscode-package.nix {
            inherit pkgs;
            theme = defaultTheme;
          };
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ self.overlays.default ];
          };

          packages = {
            inherit (pkgs) fcitx5-deepinlike-theme rkdeveloptool-gui;
            vscode-desktop = vscodeBundle.editor;
            vscode-settings = vscodeBundle.settingsFile;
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
              ];
            };
            python = import ./templates/python/shell.nix { inherit pkgs; };
            rust = import ./templates/rust/shell.nix { inherit pkgs; };
            cpp = import ./templates/cpp/shell.nix { inherit pkgs; };
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
