{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.pi;
  theme = config.my.theme;
  examples = "${config.programs.pi.coding-agent.package}/lib/node_modules/@earendil-works/pi-coding-agent/examples/extensions";
  server = command: args: languageId: extensions: rootMarkers: {
    inherit command args rootMarkers;
    requireRootMarker = true;
    languages = [ { inherit languageId extensions; } ];
  };
  upstream = builtins.fromJSON (builtins.readFile "${inputs.pi}/VERSION.json");
  source = pkgs.fetchFromGitHub {
    owner = "earendil-works";
    repo = "pi";
    inherit (upstream) rev hash;
  };
  roles = {
    accent = theme.accentRole;
    border = "surface1";
    borderAccent = theme.accentRole;
    borderMuted = "surface0";
    text = "text";
    muted = "subtext0";
    dim = "overlay0";
    success = "green";
    error = "red";
    warning = "yellow";
    selectedBg = "surface0";
    userMessageBg = "surface0";
    userMessageText = "text";
    customMessageBg = "mantle";
    customMessageText = "text";
    customMessageLabel = theme.accentRole;
    thinkingText = "subtext0";
    toolPendingBg = "mantle";
    toolSuccessBg = "base";
    toolErrorBg = "surface0";
    toolTitle = theme.accentRole;
    toolOutput = "text";
    toolDiffAdded = "green";
    toolDiffRemoved = "red";
    toolDiffContext = "overlay1";
    mdHeading = theme.accentRole;
    mdLink = "blue";
    mdLinkUrl = "overlay1";
    mdCode = "green";
    mdCodeBlock = "teal";
    mdCodeBlockBorder = "surface1";
    mdQuote = "subtext0";
    mdQuoteBorder = theme.accentRole;
    mdHr = "surface1";
    mdListBullet = theme.accentRole;
    mdBold = "peach";
    mdItalic = "lavender";
    syntaxComment = "overlay1";
    syntaxKeyword = "mauve";
    syntaxFunction = "blue";
    syntaxVariable = "text";
    syntaxString = "green";
    syntaxNumber = "peach";
    syntaxType = "yellow";
    syntaxOperator = "sky";
    syntaxPunctuation = "overlay2";
    thinkingMinimal = "overlay0";
    thinkingLow = "teal";
    thinkingMedium = "blue";
    thinkingHigh = "mauve";
    thinkingXhigh = "lavender";
    thinkingMax = "pink";
    bashMode = "peach";
  };
  piTheme = pkgs.runCommand "${theme.name}.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
    jq --arg name ${lib.escapeShellArg theme.name} \
       --arg appearance ${lib.escapeShellArg theme.style} \
       --argjson palette ${lib.escapeShellArg (builtins.toJSON theme.colors)} \
       --argjson roles ${lib.escapeShellArg (builtins.toJSON roles)} '
      .name = $name | .appearance = $appearance | .vars = $palette |
      .colors |= with_entries(.value = ($roles[.key] //
        (if (.key | test("Bg$")) then "base"
         elif (.key | test("[Bb]order")) then "surface1" else "text" end))) |
      .export = {pageBg: "base", cardBg: "mantle", infoBg: "surface0"}
    ' ${source}/packages/coding-agent/src/modes/interactive/theme/${theme.style}.json > "$out"
  '';
in
{
  imports = [ inputs.pi.nixosModules.default ];

  options.my.services.pi.enable = lib.mkEnableOption "Pi coding agent with extensions, LSP bridge, MCP, and Bluney theme";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.mcp-nixos ];

    programs.pi.coding-agent = {
      enable = true;
      themes = [ piTheme ];
      extensions = [
        "${examples}/plan-mode"
        "${examples}/questionnaire.ts"
        "${examples}/interactive-shell.ts"
        "${pkgs.pi-lsp}/node_modules/@ian-pascoe/pi-lsp/src/index.ts"
        "${pkgs.pi-open-tui}/extensions/open-tui/index.ts"
        "${pkgs.pi-web-search}/src/index.ts"
      ];
      settings = {
        theme = theme.name;
        lsp = {
          timeouts = {
            initializeMs = 60000;
            requestMs = 5000;
            workspaceRequestMs = 20000;
            diagnosticsMs = 5000;
            shutdownMs = 5000;
          };
          # Resolved from the launching project's PATH rather than installed globally.
          servers = {
            nix = server "nil" [ ] "nix" [ ".nix" ] [
              "flake.nix"
              "shell.nix"
              ".git"
            ];
            python = server "pyright-langserver" [ "--stdio" ] "python" [
              ".py"
              ".pyi"
            ] [
              "pyproject.toml"
              "requirements.txt"
              ".git"
            ];
            rust = server "rust-analyzer" [ ] "rust" [ ".rs" ] [
              "Cargo.toml"
              ".git"
            ];
            clangd = {
              command = "clangd";
              args = [
                "--background-index"
                "--clang-tidy"
                "--query-driver=/nix/store/*-gcc-wrapper-*/bin/*,/nix/store/*-clang-wrapper-*/bin/*,/run/current-system/sw/bin/*"
              ];
              requireRootMarker = true;
              rootMarkers = [
                "compile_commands.json"
                "CMakeLists.txt"
                ".clangd"
                ".git"
              ];
              languages = [
                {
                  languageId = "c";
                  extensions = [
                    ".c"
                    ".h"
                  ];
                }
                {
                  languageId = "cpp";
                  extensions = [
                    ".cc"
                    ".cpp"
                    ".cxx"
                    ".hh"
                    ".hpp"
                    ".hxx"
                  ];
                }
              ];
            };
          };
        };
      };
      mcp.mcpServers.nixos = {
        command = lib.getExe pkgs.mcp-nixos;
        cwd = config.my.user.flakePath;
        exposure = "direct";
        description = "Look up current NixOS packages, options, flakes and documentation before changing Nix configuration.";
      };
    };

    nix.settings = {
      extra-substituters = [
        "https://pi.cachix.org"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };
}
