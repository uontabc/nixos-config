{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
in
{
  options.my.desktop.apps.enable =
    lib.mkEnableOption "desktop GUI applications (Zen Browser, Bay Browser, Ghostty, Nautilus + Sushi, Loupe, mpv, Zathura, KeePassXC, LocalSend, Telegram, QQ, OBS, and desktop utilities)";

  # Desktop GUI applications (VS Code is bundled alongside its user settings in modules/home/desktop/vscode.nix).
  config = lib.mkIf config.my.desktop.apps.enable {
    programs.obs-studio.enable = true;
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };

    # Press Space in Nautilus for macOS-style Quick Look file previews.
    services.gnome.sushi.enable = true;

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
      networkmanagerapplet
      qalculate-gtk
      gnome-disk-utility
      baobab
    ];
  };
}
