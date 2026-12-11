{ pkgs, theme }:
let
  appearance = import ./vscode-appearance.nix { inherit theme; };
  manifest = pkgs.writeText "bluney-vscode-package.json" (builtins.toJSON appearance.manifest);
  colors = pkgs.writeText "bluney-vscode-colors.json" (builtins.toJSON appearance.colorTheme);
  license = pkgs.writeText "bluney-license" ''
    MIT License

    Copyright (c) 2026 Bluney contributors

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
  '';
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
        cp ${license} "$extension/LICENSE"
      '';
  extensions = with pkgs.vscode-extensions; [
    jnoortheen.nix-ide
    mkhl.direnv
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
  settings = appearance.settings;
  settingsFile = pkgs.writeText "vscode-user-settings.json" (builtins.toJSON appearance.settings);
  editor = pkgs.vscode-with-extensions.override {
    vscode = pkgs.vscode;
    vscodeExtensions = extensions;
  };
}
