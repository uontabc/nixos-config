# Nord (Polar Night / Frost / Aurora) shared palette for desktop, terminal, and CLI tools.
{ lib, ... }:
let
  defaultAnsi = [
    "#3b4252" # black (nord1)
    "#bf616a" # red (nord11)
    "#a3be8c" # green (nord14)
    "#ebcb8b" # yellow (nord13)
    "#81a1c1" # blue (nord9)
    "#b48ead" # magenta (nord15)
    "#88c0d0" # cyan (nord8)
    "#e5e9f0" # white (nord5)
    "#4c566a" # bright black (nord3)
    "#bf616a" # bright red (nord11)
    "#a3be8c" # bright green (nord14)
    "#ebcb8b" # bright yellow (nord13)
    "#81a1c1" # bright blue (nord9)
    "#b48ead" # bright magenta (nord15)
    "#8fbcbb" # bright cyan (nord7)
    "#eceff4" # bright white (nord6)
  ];
  defaultColors = {
    rosewater = "#eceff4";
    flamingo = "#bf616a";
    pink = "#b48ead";
    mauve = "#b48ead";
    red = "#bf616a";
    maroon = "#bf616a";
    peach = "#d08770";
    yellow = "#ebcb8b";
    green = "#a3be8c";
    teal = "#8fbcbb";
    sky = "#88c0d0";
    sapphire = "#5e81ac";
    blue = "#81a1c1";
    lavender = "#b48ead";
    text = "#eceff4";
    subtext1 = "#e5e9f0";
    subtext0 = "#d8dee9";
    overlay2 = "#616e88";
    overlay1 = "#4c566a";
    overlay0 = "#434c5e";
    surface2 = "#4c566a";
    surface1 = "#434c5e";
    surface0 = "#3b4252";
    selection = "#434c5e";
    base = "#2e3440";
    mantle = "#242933";
    crust = "#1f242d";
  };
  mkStr =
    default: description:
    lib.mkOption {
      type = lib.types.str;
      inherit default description;
    };
in
{
  options.my.theme = {
    name = mkStr "nord" "Theme identifier.";
    displayName = mkStr "Nord" "Human-readable theme display name.";
    style = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = "dark";
      description = "Base theme polarity.";
    };
    bg = mkStr defaultColors.base "Primary background hex color.";
    fg = mkStr defaultColors.text "Primary foreground hex color.";
    surface = mkStr defaultColors.surface0 "Elevated surface background hex color.";
    border = mkStr defaultColors.overlay0 "Subtle border hex color.";
    accent = mkStr defaultColors.sky "Primary accent hex color.";
    ansi = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = defaultAnsi;
      description = "16-entry ANSI terminal color palette.";
    };
    fonts = {
      sans = mkStr "IosevkaTerm Nerd Font" "Default sans-serif font family.";
      mono = mkStr "IosevkaTerm Nerd Font Mono" "Default monospace font family.";
      symbols = mkStr "Symbols Nerd Font Mono" "Fallback Nerd Font symbol family.";
      cjk = mkStr "Noto Sans CJK SC" "Default CJK sans-serif font family.";
      cjkMono = mkStr "Noto Sans Mono CJK SC" "Default CJK monospace font family.";
      size = lib.mkOption {
        type = lib.types.int;
        default = 11;
        description = "Base UI font size in points.";
      };
    };
    gtkName = mkStr "Nord" "Generated GTK 2 theme name.";
    fcitxName = mkStr "macOS-dark" "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr "Bibata-Modern-Ice" "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr "Tela-nord-dark" "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultColors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
