let
  theme = import ../../lib/theme.nix;
  c = theme.colors;
  configText = ''
    theme = ${theme.name}
    font-family = ${theme.fonts.mono}
    font-family = ${theme.fonts.cjkMono}
    font-family = ${theme.fonts.symbols}
    font-size = ${toString (theme.fonts.size + 2)}
    # Preserve Chinese glyphs and Nerd Font icons without changing Latin text.
    font-codepoint-map = U+2E80-U+303F,U+31C0-U+31EF,U+3400-U+4DBF,U+4E00-U+9FFF,U+F900-U+FAFF,U+FE10-U+FE1F,U+FE30-U+FE4F,U+FF00-U+FFEF,U+20000-U+2FA1F,U+30000-U+323AF=${theme.fonts.cjkMono}
    font-codepoint-map = U+E000-U+F8FF,U+F0000-U+FFFFD=${theme.fonts.symbols}
    window-padding-x = 12
    window-padding-y = 12
    # Let KWin draw the native KDE titlebar and window controls.
    window-decoration = server
    window-show-tab-bar = never
    background-opacity = 1
    unfocused-split-opacity = 1
    confirm-close-surface = false

    # Keep the existing split, focus, zoom and tab shortcuts.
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
  themeText = ''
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
  flake.modules.nixos.ghostty =
    { identity, ... }:
    {
      users.users.${identity.username}.maid.file.xdg_config = {
        "ghostty/config.ghostty".text = configText;
        "ghostty/themes/${theme.name}".text = themeText;
      };
    };

  perSystem =
    { pkgs, ... }:
    let
      fixture = pkgs.linkFarm "ghostty-test-config" [
        {
          name = "ghostty/config.ghostty";
          path = pkgs.writeText "ghostty-config.ghostty" configText;
        }
        {
          name = "ghostty/themes/${theme.name}";
          path = pkgs.writeText "ghostty-theme" themeText;
        }
      ];
    in
    {
      checks.ghostty-config = pkgs.runCommand "ghostty-config-check" { } ''
        export HOME="$TMPDIR"
        export XDG_CONFIG_HOME=${fixture}
        ${pkgs.ghostty}/bin/ghostty +validate-config
        touch "$out"
      '';
    };
}
