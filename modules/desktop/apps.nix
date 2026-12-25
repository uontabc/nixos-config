{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  # Keep nm-connection-editor for advanced VPN/connection edits while dropping nm-applet's
  # XDG autostart entry so it does not compete with Mandara's Network panel and secrets agent.
  nmConnectionEditor =
    pkgs.runCommand "nm-connection-editor-${pkgs.networkmanagerapplet.version}"
      {
        meta = pkgs.networkmanagerapplet.meta // {
          outputsToInstall = [ "out" ];
        };
      }
      ''
        cp -rs "${pkgs.networkmanagerapplet}" "$out"
        chmod -R u+w "$out"
        rm -rf "$out/etc/xdg/autostart"
      '';
in
{
  options.my.desktop.apps.enable =
    lib.mkEnableOption "desktop GUI applications (Zen Browser, Bay Browser, Ghostty, Nautilus + Sushi, Loupe, mpv, Zathura, KeePassXC, LocalSend, Telegram, QQ, OBS, and desktop utilities)";

  # Desktop GUI applications (VS Code is bundled alongside its user settings in modules/home/desktop/vscode.nix).
  config = lib.mkIf config.my.desktop.apps.enable {
    programs.obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-pipewire-audio-capture
        obs-vkcapture
      ];
    };
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };

    # Press Space in Nautilus for macOS-style Quick Look file previews, and expose Nautilus to
    # xdg-desktop-portal-gnome's FileChooser interface.
    services.gnome.sushi.enable = true;
    services.dbus.packages = [ pkgs.nautilus ];

    environment.sessionVariables.TERMINAL = "ghostty";

    environment.systemPackages = with pkgs; [
      inputs.zen-browser.packages.${system}.default
      inputs.bay-browser.packages.${system}.bay-browser
      ghostty
      telegram-desktop
      qq
      nautilus
      file-roller
      loupe
      keepassxc
      # Nautilus/Yazi thumbnailers and everyday GUI utilities.
      ffmpegthumbnailer
      webp-pixbuf-loader
      poppler-utils
      nmConnectionEditor
      qalculate-gtk
      gnome-disk-utility
      baobab
    ];
  };
}
