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
    lib.mkEnableOption "desktop GUI applications (Zen Browser, Bay Browser, Ghostty, Nautilus, Loupe, mpv, Zathura, KeePassXC, LocalSend, Telegram, QQ, OBS)";

  # Desktop GUI applications (VS Code is bundled alongside its user settings in modules/home/desktop/vscode.nix).
  config = lib.mkIf config.my.desktop.apps.enable {
    programs.obs-studio.enable = true;
    programs.localsend = {
      enable = true;
      openFirewall = true;
    };

    environment.sessionVariables.TERMINAL = "ghostty";

    environment.systemPackages = [
      inputs.zen-browser.packages.${system}.default
      inputs.bay-browser.packages.${system}.bay-browser
      pkgs.ghostty
      pkgs.telegram-desktop
      pkgs.qq
      pkgs.nautilus
      pkgs.file-roller
      pkgs.loupe
      pkgs.keepassxc
    ];
  };
}
