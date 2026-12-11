{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  mkWritableConfig = import ../_writable-config.nix { inherit lib pkgs; };
in
{
  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      __include: wanxiang_suggested_default:/
  '';

  xdg.configFile = {
    # Avoid intercepting Ctrl+Alt+H/J used by Ghostty split navigation.
    "fcitx5/conf/keyboard.conf".text = lib.generators.toINI { } {
      "Hint Trigger"."0" = "Control+Alt+Shift+H";
      "One Time Hint Trigger"."0" = "Control+Alt+Shift+J";
    };
    "fcitx5/conf/classicui.conf".text = lib.generators.toINIWithGlobalSection { } {
      globalSection = {
        Theme = theme.fcitxName;
        DarkTheme = "deepinExp-dark";
        UseDarkTheme = "False";
        UseAccentColor = "False";
        Font = "${theme.fonts.sans} ${toString theme.fonts.size}";
      };
      sections = { };
    };
  };

  # Fcitx5 rewrites its active input method list; keep the seeded profile writable.
  home.activation.seedFcitx5Profile = mkWritableConfig {
    path = "fcitx5/profile";
    text = lib.generators.toINI { } {
      "Groups/0" = {
        Name = "Default";
        "Default Layout" = "us";
        DefaultIM = "rime";
      };
      "Groups/0/Items/0".Name = "keyboard-us";
      "Groups/0/Items/1".Name = "rime";
      GroupOrder."0" = "Default";
    };
  };
}
