{
  config,
  lib,
  osConfig,
  ...
}:
let
  theme = osConfig.my.theme;
  isDark = theme.style == "dark";
  dynamicTheme = config.my.dynamicTheme;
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
    "fcitx5/conf/classicui.conf" =
      if dynamicTheme.enable then
        {
          source = config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/fcitx5-classicui.conf";
        }
      else
        {
          text = lib.generators.toINIWithGlobalSection { } {
            globalSection = {
              "Vertical Candidate List" = "False";
              PerScreenDPI = "True";
              Theme = theme.fcitxName;
              DarkTheme = if isDark then theme.fcitxName else "macOS-dark";
              UseDarkTheme = if isDark then "True" else "False";
              UseAccentColor = "False";
              Font = "${theme.fonts.sans} ${toString theme.fonts.size}";
            };
            sections = { };
          };
        };
  };

  # Fcitx5 rewrites its active input method list; keep the seeded profile writable.
  my.writableConfig."fcitx5/profile" = lib.generators.toINI { } {
    "Groups/0" = {
      Name = "Default";
      "Default Layout" = "us";
      DefaultIM = "rime";
    };
    "Groups/0/Items/0".Name = "keyboard-us";
    "Groups/0/Items/1".Name = "rime";
    GroupOrder."0" = "Default";
  };
}
