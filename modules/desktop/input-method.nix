{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.my.desktop.enable {
    i18n.inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        waylandFrontend = true;
        addons = [
          pkgs.fcitx5-themes-candlelight
          pkgs.fcitx5-rime-wanxiang
        ];
      };
    };
    environment.pathsToLink = [ "/share/fcitx5" ];
  };
}
