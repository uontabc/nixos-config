{ lib, ... }:
let
  defaultTheme = import ../../assets/themes/bluney;
  mkStr = default: description: lib.mkOption {
    type = lib.types.str;
    inherit default description;
  };
in
{
  options.my.theme = {
    name = mkStr defaultTheme.name "Theme identifier.";
    style = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = defaultTheme.style;
      description = "Base theme polarity.";
    };
    bg = mkStr defaultTheme.bg "Primary background hex color.";
    fg = mkStr defaultTheme.fg "Primary foreground hex color.";
    surface = mkStr defaultTheme.surface "Elevated surface background hex color.";
    border = mkStr defaultTheme.border "Subtle border hex color.";
    accent = mkStr defaultTheme.accent "Primary accent hex color.";
    accentRole = mkStr defaultTheme.accentRole "Key within my.theme.colors representing the accent color.";
    ansi = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = defaultTheme.ansi;
      description = "16-entry ANSI terminal color palette.";
    };
    fonts = {
      sans = mkStr defaultTheme.fonts.sans "Default sans-serif font family.";
      mono = mkStr defaultTheme.fonts.mono "Default monospace font family.";
      symbols = mkStr defaultTheme.fonts.symbols "Fallback Nerd Font symbol family.";
      cjk = mkStr defaultTheme.fonts.cjk "Default CJK sans-serif font family.";
      cjkMono = mkStr defaultTheme.fonts.cjkMono "Default CJK monospace font family.";
      size = lib.mkOption {
        type = lib.types.int;
        default = defaultTheme.fonts.size;
        description = "Base UI font size in points.";
      };
    };
    gtkName = mkStr defaultTheme.gtkName "Generated GTK 2 theme name.";
    fcitxName = mkStr defaultTheme.fcitxName "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr defaultTheme.cursorName "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = defaultTheme.cursorSize;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr defaultTheme.icons "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultTheme.colors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
