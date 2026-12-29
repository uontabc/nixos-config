{
  config,
  lib,
  pkgs,
  ...
}:
let
  theme = config.my.theme;
  inherit (config.fonts.fontconfig) defaultFonts;
  pingfangSfSc = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "pingfang-sf-sc";
    version = "1.2.2";
    src = pkgs.fetchurl {
      url = "https://github.com/Juwan-Hwang/PingFang-SF/releases/download/v${finalAttrs.version}/PingFang-SF-SC-Medium.ttf";
      hash = "sha256-XItP66yZpWK6Zdb9D/E9Oc4PHLLcTn08Bw88a9QzWXU=";
    };
    dontUnpack = true;
    installPhase = ''
      runHook preInstall
      install -Dm444 "$src" "$out/share/fonts/truetype/PingFang-SF-SC-Medium.ttf"
      runHook postInstall
    '';
    meta = {
      description = "PingFang SF SC variable TrueType font";
      homepage = "https://github.com/Juwan-Hwang/PingFang-SF";
      license = lib.licenses.unfree;
      platforms = lib.platforms.all;
    };
  });
  cjkAliases = [
    "PingFang SC"
    "Hiragino Sans GB"
    "Microsoft YaHei"
    "SimHei"
    "SimSun"
    "NSimSun"
    "Noto Sans CJK SC"
    "Noto Sans Mono CJK SC"
    "Noto Serif CJK SC"
    "Source Han Sans SC"
    "Source Han Serif SC"
    "Source Han Mono SC"
    "WenQuanYi Micro Hei"
    "WenQuanYi Zen Hei"
  ];
  mkAlias = mode: family: fonts: ''
    <alias binding="strong">
      <family>${family}</family>
      <${mode}>
        ${lib.concatMapStringsSep "\n" (font: "<family>${font}</family>") fonts}
      </${mode}>
    </alias>
  '';
  localAliases =
    lib.mapAttrsToList (mkAlias "prefer") {
      sans-serif = defaultFonts.sansSerif;
      inherit (defaultFonts) monospace serif;
    }
    ++ [
      (mkAlias "accept" theme.fonts.sans [
        theme.fonts.cjk
        theme.fonts.symbols
      ])
      (mkAlias "accept" theme.fonts.mono [
        theme.fonts.cjkMono
        theme.fonts.symbols
      ])
    ]
    ++ map (
      family:
      mkAlias "prefer" family [
        theme.fonts.sans
        theme.fonts.cjk
      ]
    ) cjkAliases;
in
{
  config = lib.mkIf config.my.desktop.enable {
    fonts = {
      enableDefaultPackages = false;
      packages = with pkgs; [
        nerd-fonts.iosevka-term
        nerd-fonts.symbols-only
        noto-fonts-color-emoji
        pingfangSfSc
      ];
      fontconfig = {
        enable = true;
        cache32Bit = true;
        hinting = {
          enable = true;
          style = "slight";
        };
        subpixel = {
          rgba = "rgb";
          lcdfilter = "default";
        };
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
            theme.fonts.cjk
          ];
          emoji = [ "Noto Color Emoji" ];
        };
        # Keep Latin families ahead of CJK fallbacks and pin SC glyphs under en_US.UTF-8.
        localConf = ''
          <fontconfig>
            ${lib.concatStringsSep "\n" localAliases}
          </fontconfig>
        '';
      };
    };
  };
}
