{
  lib,
  ...
}:
{
  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      __include: rime_ice_suggestion:/
  '';

  # Leave ~/.config/fcitx5/conf/classicui.conf and ~/.local/share/fcitx5/themes/ unmanaged
  # (both directories are persisted in btrfs-persist.nix) so local themes and font sizes can be tweaked freely.
  xdg.configFile."fcitx5/conf/keyboard.conf".text = lib.generators.toINI { } {
    # Avoid intercepting Ctrl+Alt+H/J used by Ghostty split navigation.
    "Hint Trigger"."0" = "Control+Alt+Shift+H";
    "One Time Hint Trigger"."0" = "Control+Alt+Shift+J";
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
