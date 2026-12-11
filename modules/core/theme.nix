# Bluney Light palette (MIT License, Copyright (c) 2026 Bluney contributors).
{ lib, ... }:
let
  editor = {
    bg = "#F0F5FB";
    surface = "#E3EAF6";
    fg = "#1E2F45";
    comment = "#5A6F8A";
    border = "#B7CBE3";
  };
  accents = {
    primary = "#2F6FB8";
    secondary = "#2F5E9E";
    yellow = "#7A5F1A";
    rose = "#6B5AA8";
    cyan = "#1B6E8A";
    error = "#AE4A42";
  };
  defaultAnsi = [
    "#E3EAF6"
    "#AE4A42"
    "#2F6FB8"
    "#7A5F1A"
    "#2F5E9E"
    "#6B5AA8"
    "#1B6E8A"
    "#1E2F45"
    "#5A6F8A"
    "#D0705F"
    "#4F8FD4"
    "#A08428"
    "#5B7FC4"
    "#8B7FD4"
    "#3E9EB8"
    "#FFFFFF"
  ];
  defaultColors = {
    rosewater = editor.fg;
    flamingo = accents.error;
    pink = accents.rose;
    mauve = accents.rose;
    red = accents.error;
    maroon = accents.error;
    peach = accents.yellow;
    yellow = accents.yellow;
    green = accents.primary;
    teal = accents.cyan;
    sky = accents.cyan;
    sapphire = accents.secondary;
    blue = accents.primary;
    lavender = accents.rose;
    text = editor.fg;
    subtext1 = editor.comment;
    subtext0 = editor.comment;
    overlay2 = editor.comment;
    overlay1 = editor.comment;
    overlay0 = editor.border;
    surface2 = editor.border;
    surface1 = editor.surface;
    surface0 = editor.surface;
    selection = "#E3EAF6";
    base = editor.bg;
    mantle = editor.surface;
    crust = editor.surface;
  };
  mkStr = default: description: lib.mkOption {
    type = lib.types.str;
    inherit default description;
  };
in
{
  options.my.theme = {
    name = mkStr "bluney-light" "Theme identifier.";
    style = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = "light";
      description = "Base theme polarity.";
    };
    bg = mkStr editor.bg "Primary background hex color.";
    fg = mkStr editor.fg "Primary foreground hex color.";
    surface = mkStr editor.surface "Elevated surface background hex color.";
    border = mkStr editor.border "Subtle border hex color.";
    accent = mkStr accents.primary "Primary accent hex color.";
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
    gtkName = mkStr "Bluney-Light" "Generated GTK 2 theme name.";
    fcitxName = mkStr "deepinExp-light" "Fcitx5 ClassicUI theme name.";
    cursorName = mkStr "Bibata-Modern-Ice" "Xcursor theme name.";
    cursorSize = lib.mkOption {
      type = lib.types.int;
      default = 24;
      description = "Xcursor size in pixels.";
    };
    icons = mkStr "Tela" "Desktop icon theme name.";
    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = defaultColors;
      description = "Named theme palette tokens consumed by system and Home Manager modules.";
    };
  };
}
