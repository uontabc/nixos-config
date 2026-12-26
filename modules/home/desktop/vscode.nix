{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  monoFont = "'${theme.fonts.mono}', '${theme.fonts.cjkMono}', monospace";
  flake = "(builtins.getFlake \"${osConfig.my.user.flakePath}\")";
  nixosOptions = "${flake}.nixosConfigurations.${osConfig.networking.hostName}.options";

  editor = pkgs.vscode-with-extensions.override {
    vscode = pkgs.vscode.override {
      commandLineArgs = "--enable-wayland-ime --wayland-text-input-version=3";
    };
    vscodeExtensions = with pkgs.vscode-extensions; [
      arcticicestudio.nord-visual-studio-code
      huytd.nord-light
      jnoortheen.nix-ide
      mkhl.direnv
      rust-lang.rust-analyzer
      llvm-vs-code-extensions.vscode-clangd
      tamasfe.even-better-toml
      redhat.vscode-yaml
      esbenp.prettier-vscode
      pkief.material-icon-theme
      ms-ceintl.vscode-language-pack-zh-hans
    ];
  };

  settings = {
    "window.autoDetectColorScheme" = true;
    "workbench.preferredDarkColorTheme" = "Nord";
    "workbench.preferredLightColorTheme" = "Nord Light";
    "workbench.iconTheme" = "material-icon-theme";
    "window.titleBarStyle" = "custom";
    "editor.fontFamily" = monoFont;
    "editor.fontSize" = theme.fonts.size + 2;
    "terminal.integrated.fontFamily" = monoFont;
    "terminal.integrated.fontSize" = theme.fonts.size + 2;
    "editor.minimap.enabled" = false;
    "editor.bracketPairColorization.enabled" = true;
    "editor.renderWhitespace" = "selection";
    "editor.formatOnSave" = false;
    "files.trimTrailingWhitespace" = false;
    "nix.enableLanguageServer" = true;
    "nix.serverPath" = "nixd";
    "nix.serverSettings".nixd = {
      nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
      formatting.command = [ "nixfmt" ];
      options = {
        nixos.expr = nixosOptions;
        home_manager.expr = "${nixosOptions}.home-manager.users.type.getSubOptions []";
      };
    };
    "[nix]"."editor.defaultFormatter" = "jnoortheen.nix-ide";
    "[rust]"."editor.defaultFormatter" = "rust-lang.rust-analyzer";
    # Use the project devShell's clangd and Rust toolchain instead of runtime downloads.
    "clangd.path" = "clangd";
    "clangd.checkUpdates" = false;
    "rust-analyzer.server.path" = "rust-analyzer";
    "rust-analyzer.check.command" = "clippy";
    "[c]"."editor.defaultFormatter" = "llvm-vs-code-extensions.vscode-clangd";
    "[cpp]"."editor.defaultFormatter" = "llvm-vs-code-extensions.vscode-clangd";
    "[toml]"."editor.defaultFormatter" = "tamasfe.even-better-toml";
    "[yaml]"."editor.defaultFormatter" = "redhat.vscode-yaml";
    "[javascript][typescript][javascriptreact][typescriptreact][json][jsonc][markdown]"."editor.defaultFormatter" =
      "esbenp.prettier-vscode";
    # Nix/flake.lock owns extension versions; never try writing into the store.
    "extensions.autoUpdate" = false;
    "extensions.autoCheckUpdates" = false;
    "update.mode" = "none";
  };

  settingsFile = (pkgs.formats.json { }).generate "vscode-settings.json" settings;
in
lib.mkIf osConfig.my.desktop.apps.enable {
  home.packages = [ editor ];
  my.writableConfig."Code/User/settings.json" = {
    source = settingsFile;
    strategy = "json-merge";
  };
}
