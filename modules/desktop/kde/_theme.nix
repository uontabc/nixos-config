{
  lib,
  pkgs,
  theme,
}:
let
  c = theme.colors;
  schemeName = "BluneyLight";
  lookAndFeelId = "org.uontabc.bluney.desktop";
  font = family: "${family},${toString theme.fonts.size},-1,5,50,0,0,0,0,0";
  rgb =
    hex:
    lib.concatMapStringsSep "," (offset: toString (lib.fromHexString (builtins.substring offset 2 hex)))
      [
        1
        3
        5
      ];
  colorSet = background: alternate: foreground: {
    BackgroundNormal = rgb background;
    BackgroundAlternate = rgb alternate;
    ForegroundNormal = rgb foreground;
    ForegroundInactive = rgb c.subtext0;
    ForegroundActive = rgb c.blue;
    ForegroundLink = rgb c.blue;
    ForegroundVisited = rgb c.mauve;
    ForegroundNegative = rgb c.red;
    ForegroundNeutral = rgb c.yellow;
    ForegroundPositive = rgb c.green;
    DecorationFocus = rgb c.blue;
    DecorationHover = rgb c.sapphire;
  };
  colorScheme = {
    General = {
      Name = "Bluney Mist";
      ColorScheme = schemeName;
      shadeSortColumn = true;
    };
    "Colors:View" = colorSet c.base c.surface0 c.text;
    "Colors:Window" = colorSet c.base c.surface0 c.text;
    "Colors:Button" = colorSet c.surface0 c.base c.text;
    "Colors:Tooltip" = colorSet c.base c.surface0 c.text;
    "Colors:Complementary" = colorSet c.surface0 c.base c.text;
    "Colors:Header" = colorSet c.surface0 c.base c.text;
    "Colors:Selection" = (colorSet c.blue c.sapphire c.base) // {
      ForegroundInactive = rgb c.base;
      ForegroundActive = rgb c.base;
      ForegroundLink = rgb c.base;
      ForegroundVisited = rgb c.base;
    };
    "ColorEffects:Disabled" = {
      ColorEffect = 0;
      ContrastEffect = 1;
      ContrastAmount = 0.65;
      IntensityEffect = 2;
      IntensityAmount = 0.1;
    };
    "ColorEffects:Inactive" = {
      Enable = false;
      ChangeSelectionColor = false;
    };
    WM = {
      activeBackground = rgb c.surface0;
      activeForeground = rgb c.text;
      inactiveBackground = rgb c.base;
      inactiveForeground = rgb c.subtext0;
    };
  };
  # Only appearance belongs here. Input methods, virtual desktops, login,
  # locking policy and application shortcuts remain in the NixOS module.
  settings = {
    kdeglobals = lib.recursiveUpdate colorScheme {
      General = {
        ColorScheme = schemeName;
        AccentColor = rgb c.blue;
        font = font theme.fonts.sans;
        fixed = font theme.fonts.mono;
        menuFont = font theme.fonts.sans;
        smallestReadableFont = font theme.fonts.sans;
        toolBarFont = font theme.fonts.sans;
      };
      KDE = {
        LookAndFeelPackage = lookAndFeelId;
        widgetStyle = "Breeze";
        AnimationDurationFactor = 0.65;
      };
      Icons.Theme = theme.icons;
      WM.activeFont = font theme.fonts.sans;
    };
    plasmarc.Theme.name = "default";
    kcminputrc.Mouse = {
      cursorTheme = theme.cursorName;
      cursorSize = theme.cursorSize;
    };
    kwinrc = {
      Plugins = {
        blurEnabled = true;
        contrastEnabled = false;
        wobblywindowsEnabled = false;
        magiclampEnabled = false;
      };
      "Effect-blur" = {
        BlurStrength = 4;
        NoiseStrength = 0;
      };
      "org.kde.kdecoration2" = {
        library = "org.kde.breeze";
        BorderSize = "None";
      };
    };
    breezerc = {
      Common = {
        ShadowSize = "ShadowLarge";
        ShadowStrength = 110;
        ShadowColor = rgb c.text;
      };
      Windeco = {
        TitleAlignment = "AlignLeft";
        ButtonSize = "ButtonSmall";
      };
    };
  };
  colors = pkgs.writeText "${schemeName}.colors" (lib.generators.toINI { } colorScheme);
  metadata = pkgs.writeText "bluney-plasma-metadata.json" (
    builtins.toJSON {
      KPackageStructure = "Plasma/LookAndFeel";
      KPlugin = {
        Id = lookAndFeelId;
        Name = "Bluney Mist";
        Description = "A mist-blue landscape, a floating dock and soft Breeze shadows";
        Version = "2.0";
        License = "MIT";
      };
    }
  );
  wallpaper = pkgs.replaceVars ./wallpaper.svg {
    base = c.base;
    surface = c.surface0;
    blue = c.blue;
    secondary = c.sapphire;
    violet = c.mauve;
    cyan = c.teal;
  };
  wallpaperMetadata = pkgs.writeText "bluney-wallpaper-metadata.json" (
    builtins.toJSON {
      KPlugin = {
        Id = "BluneyMist";
        Name = "Bluney Mist";
        Authors = [ { Name = "uontabc"; } ];
        License = "CC0-1.0";
      };
    }
  );
  defaults = pkgs.writeText "bluney-plasma-defaults" ''
    [kdeglobals][General]
    ColorScheme=${schemeName}
    [kdeglobals][KDE]
    widgetStyle=Breeze
    [kdeglobals][Icons]
    Theme=${theme.icons}
    [plasmarc][Theme]
    name=default
    [kcminputrc][Mouse]
    cursorTheme=${theme.cursorName}
    cursorSize=${toString theme.cursorSize}
    [kwinrc][org.kde.kdecoration2]
    library=org.kde.breeze
    [Wallpaper]
    Image=BluneyMist
    [Desktop][org.kde.plasma.desktop]
    Containment=org.kde.desktopcontainment
  '';
  assets =
    pkgs.runCommand "bluney-plasma-assets"
      {
        nativeBuildInputs = [
          pkgs.python3
          pkgs.nodejs
          pkgs.librsvg
        ];
      }
      ''
          themeDir="$out/share/plasma/look-and-feel/${lookAndFeelId}"
          wallpaperDir="$out/share/wallpapers/BluneyMist"
          image="$wallpaperDir/contents/images/3840x2160.png"
          install -Dm644 ${colors} "$out/share/color-schemes/${schemeName}.colors"
          install -Dm644 ${metadata} "$themeDir/metadata.json"
          install -Dm644 ${defaults} "$themeDir/contents/defaults"
          install -Dm644 ${wallpaperMetadata} "$wallpaperDir/metadata.json"
          install -Dm644 ${wallpaper} "$wallpaperDir/contents/images/bluney-mist.svg"
          rsvg-convert --output "$image" ${wallpaper}
          rsvg-convert --width 480 --height 270 --output "$wallpaperDir/contents/screenshot.png" ${wallpaper}
          mkdir -p "$themeDir/contents/layouts"
        substitute ${./layout.js} "$themeDir/contents/layouts/org.kde.plasma.desktop-layout.js" \
            --subst-var-by wallpaper "$image"

          python ${./test_theme.py} "$out" ${../../../lib/themes/bluney/palette.json}
          node ${./test_layout.js} "$themeDir/contents/layouts/org.kde.plasma.desktop-layout.js" "$image"
      '';
  # Generate the live KConfig writes from exactly the same defaults as nix-maid.
  applySettings = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      file: groups:
      lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          group: values:
          lib.concatStringsSep "\n" (
            lib.mapAttrsToList (
              key: value:
              "kwriteconfig6 "
              + lib.escapeShellArgs [
                "--file"
                file
                "--group"
                group
                "--key"
                key
                (if builtins.isBool value then lib.boolToString value else toString value)
              ]
            ) values
          )
        ) groups
      )
    ) settings
  );
  apply = pkgs.writeShellApplication {
    name = "bluney-apply";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.kdePackages.kconfig
      pkgs.kdePackages.plasma-workspace
      pkgs.qt6.qttools
    ];
    text =
      builtins.replaceStrings
        [ "@themeRoot@" "@configFiles@" "@applySettings@" "@accent@" "@scheme@" "@lookAndFeel@" ]
        [
          "${assets}"
          (lib.escapeShellArgs (builtins.attrNames settings))
          applySettings
          c.blue
          schemeName
          lookAndFeelId
        ]
        (builtins.readFile ./apply-style.sh);
  };
in
{
  inherit
    colorScheme
    lookAndFeelId
    schemeName
    settings
    ;
  package = pkgs.symlinkJoin {
    name = "bluney-plasma-theme";
    paths = [
      assets
      apply
    ];
  };
}
