{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.apps;
  system = pkgs.stdenv.hostPlatform.system;
  rkdeveloptoolGui = pkgs.rkdeveloptool-gui.override { theme = config.my.theme; };
  vscodeBundle = import ../../home/desktop/_vscode-package.nix {
    inherit pkgs;
    theme = config.my.theme;
  };
in
{
  options.my.desktop.apps.enable = lib.mkEnableOption "desktop GUI applications (Zen Browser, Ghostty, VS Code, Telegram, QQ, OBS, RKDevelopTool)";

  config = lib.mkIf cfg.enable {
    programs.obs-studio.enable = true;

    environment.systemPackages = [
      inputs.zen-browser.packages.${system}.beta
      pkgs.ghostty
      pkgs.telegram-desktop
      pkgs.qq
      rkdeveloptoolGui
      vscodeBundle.editor
    ];

    services.udev.packages = [ rkdeveloptoolGui ];
  };
}
