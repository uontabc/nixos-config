# Tokyo Night (Night variant) shared palette for desktop, terminal, and CLI tools.
{ lib, ... }:
let
  defaultAnsi = [
    "#15161e" # black
    "#f7768e" # red
    "#9ece6a" # green
    "#e0af68" # yellow
    "#7aa2f7" # blue
    "#bb9af7" # magenta
    "#7dcfff" # cyan
    "#a9b1d6" # white
    "#414868" # bright black
    "#f7768e" # bright red
    "#9ece6a" # bright green
    "#e0af68" # bright yellow
    "#7aa2f7" # bright blue
    "#bb9af7" # bright magenta
    "#7dcfff" # bright cyan
    "#c0caf5" # bright white
  ];
  defaultColors = {
    rosewater = "#c0caf5";
    flamingo = "#db4b4b";
    pink = "#bb9af7";
    mauve = "#bb9af7";
    red = "#f7768e";
    maroon = "#db4b4b";
    peach = "#ff9e64";
    yellow = "#e0af68";
    green = "#9ece6a";
    teal = "#2ac3de";
    sky = "#7dcfff";
    sapphire = "#73daca";
    blue = "#7aa2f7";
    lavender = "#9d7cd8";
    text = "#c0caf5";
    subtext1 = "#a9b1d6";
    subtext0 = "#565f89";
    overlay2 = "#565f89";
    overlay1 = "#565f89";
    overlay0 = "#3b4261";
    surface2 = "#3b4261";
    surface1 = "#292e42";
    surface0 = "#24283b";
    selection = "#283457";
    base = "#1a1b26";
    mantle = "#16161e";
    crust = "#15161e";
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
    name = mkStr "tokyo-night" "Theme identifier.";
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
    accent = mkStr defaultColors.blue "Primary accent hex color.";
    accentRole = mkStr "blue" "Key within my.theme.colors representing the accent color.";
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
    gtkName = mkStr "Tokyo-Night" "Generated GTK 2 theme name.";
    fcitxName = mkStr "macOS-dark" "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr "Bibata-Modern-Classic" "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr "Tela-dark" "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultColors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
