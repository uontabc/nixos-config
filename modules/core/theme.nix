# GitHub Light Default shared palette for desktop, terminal, and CLI tools.
{ lib, ... }:
let
  defaultAnsi = [
    "#24292f" # black
    "#cf222e" # red
    "#116329" # green
    "#9a6700" # yellow
    "#0969da" # blue
    "#8250df" # magenta
    "#1b7c83" # cyan
    "#6e7781" # white
    "#57606a" # bright black
    "#a40e26" # bright red
    "#1a7f37" # bright green
    "#bf8700" # bright yellow
    "#218bff" # bright blue
    "#a475f9" # bright magenta
    "#3192aa" # bright cyan
    "#8c959f" # bright white
  ];
  defaultColors = {
    rosewater = "#1f2328";
    flamingo = "#a40e26";
    pink = "#bf3989";
    mauve = "#8250df";
    red = "#cf222e";
    maroon = "#a40e26";
    peach = "#bc4c00";
    yellow = "#9a6700";
    green = "#1a7f37";
    teal = "#1b7c83";
    sky = "#218bff";
    sapphire = "#0550ae";
    blue = "#0969da";
    lavender = "#6639ba";
    text = "#1f2328";
    subtext1 = "#57606a";
    subtext0 = "#656d76";
    overlay2 = "#6e7781";
    overlay1 = "#8c959f";
    overlay0 = "#d0d7de";
    surface2 = "#d0d7de";
    surface1 = "#eaeef2";
    surface0 = "#f6f8fa";
    selection = "#ddf4ff";
    base = "#ffffff";
    mantle = "#f6f8fa";
    crust = "#eaeef2";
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
    name = mkStr "github-light" "Theme identifier.";
    style = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = "light";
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
    gtkName = mkStr "GitHub-Light" "Generated GTK 2 theme name.";
    fcitxName = mkStr "macOS-light" "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr "Bibata-Modern-Classic" "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr "Tela-light" "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultColors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
