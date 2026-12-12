final: prev:
let
  defaultTheme = (final.lib.evalModules { modules = [ ../modules/core/theme.nix ]; }).config.my.theme;
in
{
  fcitx5-deepinlike-theme = final.stdenvNoCC.mkDerivation {
    pname = "fcitx5-deepinlike-theme";
    version = "0-unstable-2026-11-09";
    src = final.fetchFromGitHub {
      owner = "SkyShadowHero";
      repo = "deepinlike-fcitx5-theme";
      rev = "abb873e686fc6e8ba5703791f1fa382a460f6db1";
      hash = "sha256-KPjKcS0Fw+wX6RBnhX4Sg8KIgBD7As3xyZWOCTWSPIA=";
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/fcitx5/themes"
      cp -r deepinExp-* "$out/share/fcitx5/themes/"
      runHook postInstall
    '';
    meta = {
      description = "Deepin-like light and dark themes for Fcitx5, including Neo variants";
      homepage = "https://github.com/SkyShadowHero/deepinlike-fcitx5-theme";
      license = final.lib.licenses.mpl20;
      platforms = final.lib.platforms.linux;
    };
  };

  rkdeveloptool-gui = final.callPackage ./rkdeveloptool-gui.nix { theme = defaultTheme; };

  # Wrap the cached QQ binary for Wayland + native IME without repacking upstream artifacts.
  qq = prev.symlinkJoin {
    name = "${prev.qq.name}-wayland";
    paths = [ prev.qq ];
    nativeBuildInputs = [ prev.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/qq" \
        --add-flags "--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3"
    '';
    inherit (prev.qq) meta;
  };
}
