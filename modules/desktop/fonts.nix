{
  config,
  lib,
  pkgs,
  ...
}:
let
  theme = config.my.theme;
in
{
  config = lib.mkIf config.my.desktop.enable {
    fonts = {
      enableDefaultPackages = false;
      packages = with pkgs; [
        nerd-fonts.iosevka-term
        nerd-fonts.symbols-only
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
      ];
      fontconfig = {
        enable = true;
        cache32Bit = true;
        defaultFonts = {
          monospace = [
            theme.fonts.mono
            theme.fonts.cjkMono
          ];
          sansSerif = [
            theme.fonts.sans
            theme.fonts.cjk
            theme.fonts.symbols
          ];
          serif = [
            theme.fonts.sans
            "Noto Serif CJK SC"
          ];
          emoji = [ "Noto Color Emoji" ];
        };
        # Keep Latin families ahead of CJK fallbacks in Chinese locales.
        localConf = ''
          <fontconfig>
            ${lib.concatStringsSep "\n" (
              lib.mapAttrsToList
                (family: fonts: ''
                  <alias binding="strong">
                    <family>${family}</family>
                    <prefer>
                      ${lib.concatMapStringsSep "\n" (font: "<family>${font}</family>") fonts}
                    </prefer>
                  </alias>
                '')
                {
                  sans-serif = config.fonts.fontconfig.defaultFonts.sansSerif;
                  inherit (config.fonts.fontconfig.defaultFonts) monospace serif;
                }
            )}
          </fontconfig>
        '';
      };
    };
  };
}
