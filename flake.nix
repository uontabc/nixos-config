{
  description = "uontabc's NixOS configuration (cocoa desktop)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Keep Determinate Nix's own inputs intact so prebuilt binaries hit install.determinate.systems.
    determinate.url = "github:DeterminateSystems/determinate";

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

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep llm-agents' own nixpkgs pin so prebuilt binaries hit cache.numtide.com.
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Keep bay-browser's own nixpkgs pin so prebuilt binaries hit uontabc.cachix.org.
    bay-browser.url = "github:uontabc/bay-browser.nix";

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
      imports = [ inputs.vaultix.flakeModules.default ];

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      flake = {
        overlays.default = import ./overlays;

        nixosConfigurations = {
          cocoa = mkHost { hostPath = ./hosts/cocoa; };
        };

        vaultix = {
          # Automatically include every NixOS host that imports inputs.vaultix.nixosModules.default.
          nodes = inputs.nixpkgs.lib.filterAttrs (_: cfg: cfg.config ? vaultix) self.nixosConfigurations;
          cache = "./secrets/cache";
          defaultSecretDirectory = "./secrets";
          # Set to your YubiKey / age identity file once created (e.g. ./secrets/yubikey-identity.txt).
          identity = null;
          extraRecipients = [ ];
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

          vaultix.extraPackages = [ pkgs.age-plugin-yubikey ];

          packages = {
            inherit (pkgs) fcitx5-rime-wanxiang fcitx5-themes-candlelight;
          };

          checks = {
            formatting = pkgs.runCommand "check-nixfmt" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
              find ${self} -name '*.nix' -exec nixfmt --check {} +
              touch "$out"
            '';
          }
          // inputs.nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
            dynamic-theme =
              let
                cocoaCfg = self.nixosConfigurations.cocoa.config;
                hmUser = cocoaCfg.home-manager.users.${cocoaCfg.my.user.name};
                dt = hmUser.my.dynamicTheme;
              in
              pkgs.runCommand "check-dynamic-theme"
                {
                  nativeBuildInputs = [
                    pkgs.matugen
                    pkgs.jq
                    pkgs.lua
                    pkgs.python3
                    cocoaCfg.programs.niri.package
                    dt.package
                  ];
                }
                ''
                  set -euo pipefail

                  theme-switch --help >/dev/null

                  validate_bundle() {
                    local gen="$1"
                    local vicinae_toml="$2"
                    local btop_theme="$3"

                    if grep -rnE '\{\{|<[*]' "$gen" "$vicinae_toml" "$btop_theme"; then
                      echo "Unrendered Matugen placeholder detected in $gen" >&2
                      exit 1
                    fi

                    niri validate -c "$gen/niri-colors.kdl"
                    jq empty "$gen/nushell-colors.json" "$gen/fastfetch.jsonc" "$gen/vscode-colors.json"
                    luac -p "$gen/nvim-theme.lua"
                    bash -n "$gen/meta.env"

                    python3 - \
                      "$gen/ashell.toml" \
                      "$gen/yazi-theme.toml" \
                      "$gen/starship.toml" \
                      "$vicinae_toml" <<'PY'
                  import sys, tomllib
                  for path in sys.argv[1:]:
                      with open(path, "rb") as f:
                          tomllib.load(f)
                  PY
                  }

                  # Validate static Gruvbox presets.
                  for preset in gruvbox-dark gruvbox-light; do
                    validate_bundle \
                      "${dt.presetsDir}/$preset" \
                      "${dt.presetsDir}/$preset/vicinae.toml" \
                      "${dt.presetsDir}/$preset/btop.theme"
                  done

                  # Validate live Matugen rendering in both dark and light modes.
                  for pair in "dark:#fe8019:scheme-tonal-spot" "light:#458588:scheme-vibrant"; do
                    IFS=':' read -r mode hex scheme <<<"$pair"
                    prefix="$TMPDIR/matugen-$mode"
                    mkdir -p "$prefix"
                    matugen color hex \
                      --config "${dt.matugenConfig}" \
                      --prefix "$prefix" \
                      --mode "$mode" \
                      --type "$scheme" \
                      "$hex"

                    rel_gen="${inputs.nixpkgs.lib.removePrefix "/" dt.genDir}"
                    rel_vicinae="${inputs.nixpkgs.lib.removePrefix "/" "${hmUser.xdg.dataHome}/vicinae/themes/matugen.toml"}"
                    rel_btop="${inputs.nixpkgs.lib.removePrefix "/" "${hmUser.xdg.configHome}/btop/themes/matugen.theme"}"

                    validate_bundle \
                      "$prefix/$rel_gen" \
                      "$prefix/$rel_vicinae" \
                      "$prefix/$rel_btop"
                  done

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
              ];
            };
            rust = import ./templates/rust/shell.nix { inherit pkgs; };
            cpp = import ./templates/cpp/shell.nix { inherit pkgs; };
          };

          formatter = pkgs.nixfmt-tree;
        };
    };
}
