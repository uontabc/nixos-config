{ lib, osConfig, ... }:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  stripHash = hex: lib.removePrefix "#" hex;

  ghosttyConfig = ''
    theme = ${theme.name}
    font-family = ${theme.fonts.mono}
    font-family = ${theme.fonts.cjkMono}
    font-family = ${theme.fonts.symbols}
    font-size = ${toString (theme.fonts.size + 2)}
    # Preserve Chinese glyphs and Nerd Font icons without altering Latin text.
    font-codepoint-map = U+2E80-U+303F,U+31C0-U+31EF,U+3400-U+4DBF,U+4E00-U+9FFF,U+F900-U+FAFF,U+FE10-U+FE1F,U+FE30-U+FE4F,U+FF00-U+FFEF,U+20000-U+2FA1F,U+30000-U+323AF=${theme.fonts.cjkMono}
    font-codepoint-map = U+E000-U+F8FF,U+F0000-U+FFFFD=${theme.fonts.symbols}
    window-padding-x = 12
    window-padding-y = 12
    # Niri enforces server-side prefer-no-csd; drop decorations inside the terminal.
    window-decoration = none
    window-show-tab-bar = never
    background-opacity = 1
    unfocused-split-opacity = 1
    confirm-close-surface = false

    # Existing split, focus, zoom and tab shortcuts.
    keybind = ctrl+shift+o=new_split:right
    keybind = ctrl+shift+e=new_split:down
    keybind = ctrl+alt+h=goto_split:left
    keybind = ctrl+alt+j=goto_split:down
    keybind = ctrl+alt+k=goto_split:up
    keybind = ctrl+alt+l=goto_split:right
    keybind = ctrl+alt+left=goto_split:left
    keybind = ctrl+alt+down=goto_split:down
    keybind = ctrl+alt+up=goto_split:up
    keybind = ctrl+alt+right=goto_split:right
    keybind = ctrl+alt+tab=goto_split:next
    keybind = ctrl+shift+enter=toggle_split_zoom
    keybind = ctrl+t=next_tab
    keybind = ctrl+shift+t=new_tab
  '';

  ghosttyTheme = ''
    background = ${c.base}
    foreground = ${c.text}
    cursor-color = ${c.text}
    cursor-text = ${c.base}
    selection-background = ${c.selection}
    selection-foreground = ${c.text}
    split-divider-color = ${c.overlay0}
  ''
  + builtins.concatStringsSep "\n" (
    builtins.genList (i: "palette = ${toString i}=${builtins.elemAt theme.ansi i}") 16
  )
  + "\n";
in
{
  xdg.configFile = {
    "ghostty/config.ghostty".text = ghosttyConfig;
    "ghostty/themes/${theme.name}".text = ghosttyTheme;

    "fuzzel/fuzzel.ini".text = ''
      [main]
      font=${theme.fonts.sans}:size=${toString theme.fonts.size}
      icon-theme=${theme.icons}
      terminal=ghostty
      prompt="> "
      width=38
      horizontal-pad=16
      vertical-pad=12
      inner-pad=8

      [colors]
      background=${stripHash theme.bg}f2
      text=${stripHash theme.fg}ff
      prompt=${stripHash theme.accent}ff
      placeholder=${stripHash c.subtext0}ff
      input=${stripHash theme.fg}ff
      match=${stripHash theme.accent}ff
      selection=${stripHash theme.surface}ff
      selection-text=${stripHash theme.fg}ff
      selection-match=${stripHash theme.accent}ff
      border=${stripHash theme.accent}ff

      [border]
      width=2
      radius=10
    '';

    "swaylock/config".text = ''
      color=${stripHash theme.bg}
      font=${theme.fonts.sans}
      indicator-radius=96
      indicator-thickness=8
      inside-color=${stripHash theme.surface}ee
      inside-clear-color=${stripHash theme.surface}ee
      inside-ver-color=${stripHash theme.surface}ee
      inside-wrong-color=${stripHash theme.surface}ee
      ring-color=${stripHash theme.border}ff
      ring-clear-color=${stripHash c.yellow}ff
      ring-ver-color=${stripHash theme.accent}ff
      ring-wrong-color=${stripHash c.red}ff
      key-hl-color=${stripHash theme.accent}ff
      bs-hl-color=${stripHash c.red}ff
      line-color=00000000
      separator-color=00000000
      text-color=${stripHash theme.fg}ff
      text-clear-color=${stripHash theme.fg}ff
      text-ver-color=${stripHash theme.fg}ff
      text-wrong-color=${stripHash c.red}ff
      show-failed-attempts
    '';
  };
}
