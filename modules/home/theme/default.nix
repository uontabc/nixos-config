# Dynamic wallpaper-matched theming powered by Matugen v4 and awww.
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  cfg = config.my.dynamicTheme;
  theme = osConfig.my.theme;
  stateDir = "${config.xdg.stateHome}/theme";
  genDir = "${stateDir}/generated";
  vicinaeThemeFile = "${config.xdg.dataHome}/vicinae/themes/matugen.toml";
  btopThemeFile = "${config.xdg.configHome}/btop/themes/matugen.theme";

  templates = import ./templates.nix { inherit lib osConfig pkgs; };

  gruvboxDarkFiles = templates.renderAll templates.gruvboxDarkPalette;
  gruvboxLightFiles = templates.renderAll templates.gruvboxLightPalette;
  matugenFiles = templates.renderAll templates.matugenPalette;

  mkBundle =
    name: files:
    pkgs.linkFarm name (
      lib.mapAttrsToList (fileName: text: {
        name = fileName;
        path = pkgs.writeText "theme-${name}-${fileName}" text;
      }) files
    );

  presetsDir = pkgs.linkFarm "dynamic-theme-presets" [
    {
      name = "gruvbox-dark";
      path = mkBundle "gruvbox-dark" gruvboxDarkFiles;
    }
    {
      name = "gruvbox-light";
      path = mkBundle "gruvbox-light" gruvboxLightFiles;
    }
  ];

  matugenTemplatesDir = mkBundle "matugen-templates" matugenFiles;

  outputPathFor =
    fileName:
    if fileName == "vicinae.toml" then
      vicinaeThemeFile
    else if fileName == "btop.theme" then
      btopThemeFile
    else
      "${genDir}/${fileName}";

  templateSlug = fileName: builtins.replaceStrings [ "." "-" ] [ "_" "_" ] fileName;

  matugenConfig = pkgs.writeText "matugen-config.toml" (
    ''
      [config]
      version_check = false
      caching = false
      fallback_color = "${theme.accent}"
      source_color_index = 0

      # Semantic ANSI / syntax accents harmonized with the wallpaper's dominant color.
      [config.custom_colors]
      red = "#e06c75"
      orange = "#e59256"
      yellow = "#e5c07b"
      green = "#98c379"
      cyan = "#56b6c2"
      blue = "#61afef"
      magenta = "#c678dd"
    ''
    + lib.concatStringsSep "\n" (
      lib.mapAttrsToList (fileName: _: ''
        [templates.${templateSlug fileName}]
        input_path = ${builtins.toJSON "${matugenTemplatesDir}/${fileName}"}
        output_path = ${builtins.toJSON (outputPathFor fileName)}
      '') matugenFiles
    )
  );

  themeSwitch = import ./script.nix {
    inherit
      config
      lib
      osConfig
      pkgs
      matugenConfig
      presetsDir
      ;
  };
in
{
  options.my.dynamicTheme = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = osConfig.my.desktop.niri.enable;
      description = "Enable runtime wallpaper-matched dynamic theming via Matugen and awww.";
    };
    stateDir = lib.mkOption {
      type = lib.types.str;
      default = stateDir;
      readOnly = true;
      description = "Persisted directory for dynamic theme state.";
    };
    genDir = lib.mkOption {
      type = lib.types.str;
      default = genDir;
      readOnly = true;
      description = "Persisted directory for Matugen-generated theme files.";
    };
    matugenConfig = lib.mkOption {
      type = lib.types.package;
      default = matugenConfig;
      readOnly = true;
      description = "Generated Matugen configuration file.";
    };
    presetsDir = lib.mkOption {
      type = lib.types.package;
      default = presetsDir;
      readOnly = true;
      description = "Pre-rendered Gruvbox Dark and Light fallback preset bundles.";
    };
    package = lib.mkOption {
      type = lib.types.package;
      default = themeSwitch;
      readOnly = true;
      description = "The theme-switch CLI and wallpaper picker package.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.awww
      pkgs.matugen
      pkgs.libnotify
      themeSwitch
    ];

    xdg.configFile."matugen/config.toml".source = matugenConfig;

    # Seed writable Gruvbox Dark defaults on first activation so every app has valid configs immediately.
    home.activation.seedDynamicTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      gen_dir=${lib.escapeShellArg genDir}
      vicinae_theme=${lib.escapeShellArg vicinaeThemeFile}
      btop_theme=${lib.escapeShellArg btopThemeFile}
      preset_dir="${presetsDir}/gruvbox-dark"

      run mkdir -p "$gen_dir" "$(dirname "$vicinae_theme")" "$(dirname "$btop_theme")"

      for src in "$preset_dir"/*; do
        base=$(basename "$src")
        case "$base" in
          vicinae.toml) target="$vicinae_theme" ;;
          btop.theme) target="$btop_theme" ;;
          *) target="$gen_dir/$base" ;;
        esac
        if [[ ! -f "$target" || -L "$target" ]]; then
          run rm -f "$target"
          run ${pkgs.coreutils}/bin/install -Dm644 "$src" "$target"
        fi
      done
    '';

    # Re-sync generated GTK/Qt/Fcitx5/VS Code files and live dconf settings after HM activation finishes.
    home.activation.syncDynamicTheme =
      lib.hm.dag.entryAfter
        [
          "seedDynamicTheme"
          "seedWritableConfigs"
          "dconfSettings"
        ]
        ''
          if [[ -z "''${DRY_RUN:-}" ]]; then
            stamp=${lib.escapeShellArg "${stateDir}/.template-stamp"}
            expected="${matugenConfig}:${presetsDir}"
            if [[ "$(cat "$stamp" 2>/dev/null || true)" != "$expected" ]]; then
              if ${lib.getExe themeSwitch} --sync --refresh; then
                mkdir -p ${lib.escapeShellArg stateDir}
                printf '%s' "$expected" > "$stamp"
              fi
            else
              ${lib.getExe themeSwitch} --sync || true
            fi
          fi
        '';
  };
}
