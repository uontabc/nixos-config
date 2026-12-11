let
  # Upstream palette.json is the single source of truth for the Bluney Light theme.
  palette = (builtins.fromJSON (builtins.readFile ./palette.json)).variants.light;
  e = palette.editor;
  a = palette.accents;
in
{
  name = "bluney-light";
  style = "light";
  bg = e.bg;
  fg = e.fg;
  surface = e.surface;
  border = e.border;
  accent = a.primary;
  accentRole = "blue";
  ansi = palette.ansi;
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
  # Stable shared role names for terminal, prompt, Yazi, Pi, GTK and VS Code.
  colors = {
    rosewater = e.fg;
    flamingo = a.error;
    pink = a.rose;
    mauve = a.rose;
    red = a.error;
    maroon = a.error;
    peach = a.yellow;
    yellow = a.yellow;
    green = a.primary;
    teal = a.cyan;
    sky = a.cyan;
    sapphire = a.secondary;
    blue = a.primary;
    lavender = a.rose;
    text = e.fg;
    subtext1 = e.comment;
    subtext0 = e.comment;
    overlay2 = e.comment;
    overlay1 = e.comment;
    overlay0 = e.border;
    surface2 = e.border;
    surface1 = e.surface;
    surface0 = e.surface;
    selection = palette.terminal.selection_background;
    base = e.bg;
    mantle = e.surface;
    crust = e.surface;
  };
}
