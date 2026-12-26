{
  config,
  lib,
  osConfig,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;

  mkGhosttyTheme =
    {
      background,
      foreground,
      cursor,
      cursorText,
      selectionBg,
      selectionFg,
      splitDivider,
      ansi,
    }:
    ''
      background = ${background}
      foreground = ${foreground}
      cursor-color = ${cursor}
      cursor-text = ${cursorText}
      selection-background = ${selectionBg}
      selection-foreground = ${selectionFg}
      split-divider-color = ${splitDivider}
    ''
    + builtins.concatStringsSep "\n" (
      builtins.genList (i: "palette = ${toString i}=${builtins.elemAt ansi i}") 16
    )
    + "\n";

  # Nord Snow Storm light companion for live dark/light switching.
  lightAnsi = [
    "#3b4252" # black (nord1)
    "#bf616a" # red (nord11)
    "#6f8f58" # green
    "#b58932" # yellow
    "#5e81ac" # blue (nord10)
    "#9a6c94" # magenta
    "#4c8a96" # cyan
    "#d8dee9" # white (nord4)
    "#4c566a" # bright black (nord3)
    "#a54242" # bright red
    "#5d7d47" # bright green
    "#9c7120" # bright yellow
    "#4b6b94" # bright blue
    "#83567d" # bright magenta
    "#3a7682" # bright cyan
    "#2e3440" # bright white (nord0)
  ];
in
lib.mkIf osConfig.my.desktop.apps.enable {
  xdg.configFile = {
    "ghostty/config.ghostty".text = ''
      theme = dark:${theme.name},light:nord-light
      # Follow Mandara Shell dynamic wallpaper palette when Ghostty app-theme integration is enabled.
      config-file = ?${config.xdg.configHome}/ghostty/themes/mandara
      font-family = ${theme.fonts.mono}
      font-family = ${theme.fonts.cjkMono}
      font-size = ${toString (theme.fonts.size + 2)}
      # Preserve Chinese glyphs without altering Latin text.
      font-codepoint-map = U+2E80-U+303F,U+31C0-U+31EF,U+3400-U+4DBF,U+4E00-U+9FFF,U+F900-U+FAFF,U+FE10-U+FE1F,U+FE30-U+FE4F,U+FF00-U+FFEF,U+20000-U+2FA1F,U+30000-U+323AF=${theme.fonts.cjkMono}
      window-padding-x = 12
      window-padding-y = 12
      window-padding-balance = true
      window-decoration = none
      window-show-tab-bar = auto
      background-opacity = 1
      unfocused-split-opacity = 1
      confirm-close-surface = false
      gtk-single-instance = true
      mouse-hide-while-typing = true
      scrollback-limit = 10000000
      resize-overlay = never
      shell-integration-features = no-cursor,sudo,title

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
      keybind = ctrl+alt+shift+left=resize_split:left,20
      keybind = ctrl+alt+shift+down=resize_split:down,20
      keybind = ctrl+alt+shift+up=resize_split:up,20
      keybind = ctrl+alt+shift+right=resize_split:right,20
      keybind = ctrl+alt+tab=goto_split:next
      keybind = ctrl+shift+enter=toggle_split_zoom
      keybind = ctrl+tab=next_tab
      keybind = ctrl+shift+tab=previous_tab
      keybind = ctrl+shift+t=new_tab
    '';

    "ghostty/themes/${theme.name}".text = mkGhosttyTheme {
      background = c.base;
      foreground = c.text;
      cursor = theme.accent;
      cursorText = c.base;
      selectionBg = c.selection;
      selectionFg = c.text;
      splitDivider = c.overlay0;
      inherit (theme) ansi;
    };

    "ghostty/themes/nord-light".text = mkGhosttyTheme {
      background = "#eceff4";
      foreground = "#2e3440";
      cursor = "#5e81ac";
      cursorText = "#eceff4";
      selectionBg = "#d8dee9";
      selectionFg = "#2e3440";
      splitDivider = "#d8dee9";
      ansi = lightAnsi;
    };
  };
}
