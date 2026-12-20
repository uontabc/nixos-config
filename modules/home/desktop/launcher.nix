{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  stripHash = hex: lib.removePrefix "#" hex;

  cliphistMenu = pkgs.writeShellScript "cliphist-fuzzel" ''
    selection=$(${lib.getExe pkgs.cliphist} list | ${lib.getExe pkgs.fuzzel} --dmenu --prompt "Clip> ")
    [ -n "$selection" ] || exit 0
    printf '%s\n' "$selection" | ${lib.getExe pkgs.cliphist} decode | ${pkgs.wl-clipboard}/bin/wl-copy
  '';
in
lib.mkIf osConfig.my.desktop.niri.enable {
  home.packages = [ pkgs.fuzzel ];

  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  programs.niri.settings.binds."Mod+V".action = config.lib.niri.actions.spawn "${cliphistMenu}";

  xdg.configFile."fuzzel/fuzzel.ini".text = ''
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
    selection=${stripHash c.selection}ff
    selection-text=${stripHash theme.fg}ff
    selection-match=${stripHash theme.accent}ff
    border=${stripHash theme.accent}ff

    [border]
    width=2
    radius=10
  '';
}
