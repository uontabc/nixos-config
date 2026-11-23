{ pkgs }:
let
  appearance = import ./_appearance.nix;
  manifest = pkgs.writeText "bluney-vscode-package.json" (builtins.toJSON appearance.manifest);
  colors = pkgs.writeText "bluney-vscode-colors.json" (builtins.toJSON appearance.colorTheme);
  bluneyTheme =
    pkgs.runCommand "vscode-extension-bluney-light-1.0.0"
      {
        version = "1.0.0";
        passthru = {
          vscodeExtPublisher = "uontabc";
          vscodeExtName = "bluney-light";
          vscodeExtUniqueId = "uontabc.bluney-light";
        };
      }
      ''
        extension="$out/share/vscode/extensions/uontabc.bluney-light"
        mkdir -p "$extension/themes"
        cp ${manifest} "$extension/package.json"
        cp ${colors} "$extension/themes/bluney-light.json"
        cp ${../../../lib/themes/bluney/LICENSE} "$extension/LICENSE"
      '';
  extensions = with pkgs.vscode-extensions; [
    jnoortheen.nix-ide
    mkhl.direnv
    ms-python.python
    ms-python.vscode-pylance
    ms-python.debugpy
    ms-python.vscode-python-envs
    charliermarsh.ruff
    rust-lang.rust-analyzer
    llvm-vs-code-extensions.vscode-clangd
    tamasfe.even-better-toml
    redhat.vscode-yaml
    esbenp.prettier-vscode
    pkief.material-icon-theme
    ms-ceintl.vscode-language-pack-zh-hans
    bluneyTheme
  ];
in
{
  inherit bluneyTheme extensions;
  # Match lib/maid-config-file.nix so immediate deployment and maid use one seed.
  settingsFile = pkgs.writeText "maid-Code-User-settings.json" (builtins.toJSON appearance.settings);
  editor = pkgs.vscode-with-extensions.override {
    vscode = pkgs.vscode;
    vscodeExtensions = extensions;
  };
}
