{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  ansiNames = [
    "Black"
    "Red"
    "Green"
    "Yellow"
    "Blue"
    "Magenta"
    "Cyan"
    "White"
    "BrightBlack"
    "BrightRed"
    "BrightGreen"
    "BrightYellow"
    "BrightBlue"
    "BrightMagenta"
    "BrightCyan"
    "BrightWhite"
  ];

  manifest = pkgs.writeText "bluney-vscode-package.json" (
    builtins.toJSON {
      name = "bluney-light";
      displayName = "Bluney Light";
      description = "Shared Bluney palette for the NixOS desktop and editors.";
      publisher = "uontabc";
      version = "1.0.0";
      engines.vscode = "^1.80.0";
      categories = [ "Themes" ];
      contributes.themes = [
        {
          label = "Bluney Light";
          uiTheme = "vs";
          path = "./themes/bluney-light.json";
        }
      ];
    }
  );

  colors = pkgs.writeText "bluney-vscode-colors.json" (
    builtins.toJSON {
      name = "Bluney Light";
      type = "light";
      semanticHighlighting = true;
      colors = {
        focusBorder = c.blue;
        foreground = c.text;
        descriptionForeground = c.subtext0;
        errorForeground = c.red;
        "widget.border" = c.overlay0;
        "selection.background" = c.selection;
        "editor.background" = c.base;
        "editor.foreground" = c.text;
        "editor.selectionBackground" = c.selection;
        "editor.inactiveSelectionBackground" = c.selection + "80";
        "editor.lineHighlightBackground" = c.surface0 + "80";
        "editor.findMatchBackground" = c.yellow + "40";
        "editor.findMatchHighlightBackground" = c.yellow + "25";
        "editor.wordHighlightBackground" = c.blue + "20";
        "editor.wordHighlightStrongBackground" = c.blue + "30";
        "editorCursor.foreground" = c.text;
        "editorLineNumber.foreground" = c.overlay0;
        "editorLineNumber.activeForeground" = c.blue;
        "editorIndentGuide.background1" = c.overlay0 + "60";
        "editorIndentGuide.activeBackground1" = c.overlay0;
        "editorWhitespace.foreground" = c.overlay0 + "90";
        "editorBracketMatch.background" = c.selection;
        "editorBracketMatch.border" = c.blue;
        "editorError.foreground" = c.red;
        "editorWarning.foreground" = c.yellow;
        "editorInfo.foreground" = c.blue;
        "editorGutter.addedBackground" = c.blue;
        "editorGutter.modifiedBackground" = c.mauve;
        "editorGutter.deletedBackground" = c.red;
        "editorWidget.background" = c.base;
        "editorWidget.border" = c.overlay0;
        "editorSuggestWidget.background" = c.base;
        "editorSuggestWidget.border" = c.overlay0;
        "editorSuggestWidget.selectedBackground" = c.selection;
        "editorHoverWidget.background" = c.base;
        "editorHoverWidget.border" = c.overlay0;
        "editorGroupHeader.tabsBackground" = c.mantle;
        "editorGroup.border" = c.overlay0;
        "tab.activeBackground" = c.base;
        "tab.activeForeground" = c.text;
        "tab.activeBorderTop" = c.blue;
        "tab.inactiveBackground" = c.mantle;
        "tab.inactiveForeground" = c.subtext0;
        "tab.border" = c.overlay0 + "60";
        "activityBar.background" = c.mantle;
        "activityBar.foreground" = c.blue;
        "activityBar.inactiveForeground" = c.subtext0;
        "activityBar.activeBorder" = c.blue;
        "activityBarBadge.background" = c.blue;
        "activityBarBadge.foreground" = c.base;
        "sideBar.background" = c.mantle;
        "sideBar.foreground" = c.text;
        "sideBar.border" = c.overlay0;
        "sideBarTitle.foreground" = c.text;
        "sideBarSectionHeader.background" = c.selection;
        "sideBarSectionHeader.foreground" = c.text;
        "list.activeSelectionBackground" = c.blue;
        "list.activeSelectionForeground" = c.base;
        "list.inactiveSelectionBackground" = c.selection;
        "list.inactiveSelectionForeground" = c.text;
        "list.hoverBackground" = c.selection;
        "list.highlightForeground" = c.blue;
        "list.focusOutline" = c.blue;
        "titleBar.activeBackground" = c.mantle;
        "titleBar.activeForeground" = c.text;
        "titleBar.inactiveBackground" = c.mantle;
        "titleBar.inactiveForeground" = c.subtext0;
        "statusBar.background" = c.blue;
        "statusBar.foreground" = c.base;
        "statusBar.noFolderBackground" = c.mantle;
        "statusBar.noFolderForeground" = c.text;
        "statusBar.debuggingBackground" = c.mauve;
        "statusBar.debuggingForeground" = c.base;
        "panel.background" = c.base;
        "panel.border" = c.overlay0;
        "panelTitle.activeForeground" = c.text;
        "panelTitle.activeBorder" = c.blue;
        "panelTitle.inactiveForeground" = c.subtext0;
        "input.background" = c.base;
        "input.foreground" = c.text;
        "input.border" = c.overlay0;
        "input.placeholderForeground" = c.subtext0;
        "dropdown.background" = c.base;
        "dropdown.foreground" = c.text;
        "dropdown.border" = c.overlay0;
        "button.background" = c.blue;
        "button.foreground" = c.base;
        "button.hoverBackground" = c.sapphire;
        "badge.background" = c.blue;
        "badge.foreground" = c.base;
        "progressBar.background" = c.blue;
        "notificationCenterHeader.background" = c.mantle;
        "notifications.background" = c.base;
        "notifications.foreground" = c.text;
        "notifications.border" = c.overlay0;
        "scrollbarSlider.background" = c.overlay0 + "60";
        "scrollbarSlider.hoverBackground" = c.overlay0 + "90";
        "scrollbarSlider.activeBackground" = c.overlay0 + "C0";
        "terminal.background" = c.base;
        "terminal.foreground" = c.text;
        "terminal.selectionBackground" = c.selection;
        "terminalCursor.foreground" = c.text;
        "terminalCursor.background" = c.base;
      }
      // builtins.listToAttrs (
        builtins.genList (i: {
          name = "terminal.ansi${builtins.elemAt ansiNames i}";
          value = builtins.elemAt theme.ansi i;
        }) 16
      );
      tokenColors = [
        {
          scope = [ "comment" ];
          settings = {
            foreground = c.subtext0;
            fontStyle = "italic";
          };
        }
        {
          scope = [
            "keyword"
            "storage"
          ];
          settings.foreground = c.mauve;
        }
        {
          scope = [
            "string"
            "markup.inline.raw"
          ];
          settings.foreground = c.blue;
        }
        {
          scope = [
            "constant.numeric"
            "constant.language"
          ];
          settings.foreground = c.yellow;
        }
        {
          scope = [
            "entity.name.function"
            "support.function"
          ];
          settings.foreground = c.sapphire;
        }
        {
          scope = [
            "entity.name.type"
            "entity.name.class"
            "support.type"
          ];
          settings.foreground = c.teal;
        }
        {
          scope = [
            "variable.parameter"
            "entity.other.attribute-name"
          ];
          settings.foreground = c.rosewater;
        }
        {
          scope = [ "invalid" ];
          settings.foreground = c.red;
        }
        {
          scope = [
            "markup.heading"
            "markup.bold"
          ];
          settings = {
            foreground = c.blue;
            fontStyle = "bold";
          };
        }
      ];
      semanticTokenColors = {
        comment = c.subtext0;
        keyword = c.mauve;
        string = c.blue;
        number = c.yellow;
        type = c.teal;
        class = c.teal;
        function = c.sapphire;
        method = c.sapphire;
        parameter = c.text;
      };
    }
  );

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

  editor = pkgs.vscode-with-extensions.override {
    vscode = pkgs.vscode;
    vscodeExtensions = with pkgs.vscode-extensions; [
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
  };

  settings = {
    "workbench.colorTheme" = "Bluney Light";
    "workbench.iconTheme" = "material-icon-theme";
    "window.titleBarStyle" = "custom";
    "editor.fontFamily" = "'${theme.fonts.mono}', '${theme.fonts.cjkMono}', monospace";
    "editor.fontSize" = theme.fonts.size + 2;
    "terminal.integrated.fontFamily" =
      "'${theme.fonts.mono}', '${theme.fonts.cjkMono}', '${theme.fonts.symbols}'";
    "terminal.integrated.fontSize" = theme.fonts.size + 2;
    "editor.minimap.enabled" = false;
    "editor.bracketPairColorization.enabled" = true;
    "editor.renderWhitespace" = "selection";
    "editor.formatOnSave" = false;
    "files.trimTrailingWhitespace" = false;
    "nix.enableLanguageServer" = true;
    "nix.serverPath" = "nil";
    "nix.serverSettings"."nil".formatting.command = [ "nixfmt" ];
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
in
lib.mkIf osConfig.my.desktop.apps.enable {
  home.packages = [ editor ];
  my.writableConfig."Code/User/settings.json" = builtins.toJSON settings;
}
