# Gruvbox Dark Medium shared palette for desktop, terminal, and CLI tools.
{ lib, ... }:
let
  defaultAnsi = [
    "#282828" # black
    "#cc241d" # red
    "#98971a" # green
    "#d79921" # yellow
    "#458588" # blue
    "#b16286" # magenta
    "#689d6a" # cyan
    "#a89984" # white
    "#928374" # bright black
    "#fb4934" # bright red
    "#b8bb26" # bright green
    "#fabd2f" # bright yellow
    "#83a598" # bright blue
    "#d3869b" # bright magenta
    "#8ec07c" # bright cyan
    "#ebdbb2" # bright white
  ];
  defaultColors = {
    rosewater = "#fbf1c7";
    flamingo = "#fb4934";
    pink = "#b16286";
    mauve = "#d3869b";
    red = "#fb4934";
    maroon = "#cc241d";
    peach = "#fe8019";
    yellow = "#fabd2f";
    green = "#b8bb26";
    teal = "#8ec07c";
    sky = "#83a598";
    sapphire = "#458588";
    blue = "#83a598";
    lavender = "#d3869b";
    text = "#ebdbb2";
    subtext1 = "#d5c4a1";
    subtext0 = "#a89984";
    overlay2 = "#928374";
    overlay1 = "#7c6f64";
    overlay0 = "#504945";
    surface2 = "#665c54";
    surface1 = "#504945";
    surface0 = "#3c3836";
    selection = "#504945";
    base = "#282828";
    mantle = "#1d2021";
    crust = "#1d2021";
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
    name = mkStr "gruvbox-dark" "Theme identifier.";
    displayName = mkStr "Gruvbox Dark" "Human-readable theme display name.";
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
    accent = mkStr defaultColors.peach "Primary accent hex color.";
    accentRole = mkStr "peach" "Key within my.theme.colors representing the accent color.";
    ansi = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = defaultAnsi;
      description = "16-entry ANSI terminal color palette.";
    };
    fonts = {
      sans = mkStr "Hanekokoro Sans" "Default sans-serif font family.";
      mono = mkStr "Hanekokoro Mono" "Default monospace font family.";
      symbols = mkStr "Symbols Nerd Font Mono" "Fallback Nerd Font symbol family.";
      cjk = mkStr "Noto Sans CJK SC" "Default CJK sans-serif font family.";
      cjkMono = mkStr "Noto Sans Mono CJK SC" "Default CJK monospace font family.";
      size = lib.mkOption {
        type = lib.types.int;
        default = 11;
        description = "Base UI font size in points.";
      };
    };
    gtkName = mkStr "Gruvbox-Dark" "Generated GTK 2 theme name.";
    fcitxName = mkStr "macOS-dark" "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr "Bibata-Modern-Amber" "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr "Tela-orange-dark" "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultColors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
