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

  pi-lsp = final.callPackage ./pi-lsp { };

  # pi-open-tui 0.4.0 has no runtime dependencies beyond Pi's own APIs.
  pi-open-tui = final.fetchFromGitHub {
    name = "pi-open-tui-0.4.0";
    owner = "OldSuns";
    repo = "pi-open-tui";
    rev = "7bf1a00d19ef90a786059562fe61e4551a3f83c0";
    hash = "sha256-yaE9l4JWH/TzTjH/AuLtv3WOcxHBAWDPIEKBw4zKsO8=";
  };

  # Runtime imports are supplied by Pi; no npm install or duplicate peers needed.
  pi-web-search = final.fetchzip {
    name = "pi-web-search-1.7.0";
    url = "https://registry.npmjs.org/pi-web-search/-/pi-web-search-1.7.0.tgz";
    hash = "sha256-8HgICeK/HB07pLb+KRpB6kxIRW9Vc8s0VcJmtutuKr8=";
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
