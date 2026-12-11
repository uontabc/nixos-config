# Bluney Light palette (MIT License, Copyright (c) 2026 Bluney contributors).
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
  ansi = [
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
in
{
  name = "bluney-light";
  style = "light";
  bg = editor.bg;
  fg = editor.fg;
  surface = editor.surface;
  border = editor.border;
  accent = accents.primary;
  accentRole = "blue";
  inherit ansi;
  fonts = {
    sans = "Hanekokoro Sans";
    mono = "Hanekokoro Mono";
    symbols = "Symbols Nerd Font Mono";
    # Standard Noto CJK families for Chinese UI and terminal glyphs.
    cjk = "Noto Sans CJK SC";
    cjkMono = "Noto Sans Mono CJK SC";
    size = 11;
  };
  gtkName = "Bluney-Light";
  fcitxName = "deepinExp-light";
  cursorName = "Bibata-Modern-Ice";
  cursorSize = 24;
  icons = "Tela";
  # Stable shared role names for terminal, prompt, Yazi, Pi, GTK, Neovim, and VS Code.
  colors = {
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
}
