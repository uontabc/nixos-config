final: prev: {
  fcitx5-themes-candlelight = final.stdenvNoCC.mkDerivation {
    pname = "fcitx5-themes-candlelight";
    version = "0-unstable-2025-07-02";
    src = final.fetchFromGitHub {
      owner = "thep0y";
      repo = "fcitx5-themes-candlelight";
      rev = "f297d1d43ddd5227406eae9f211cdc218af12a94";
      hash = "sha256-Aca8JZxhdNjr/g2oRDWHsnj8mm+jvlEaxYRqCR4sU60=";
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/fcitx5/themes"
      for dir in */; do
        if [ -f "$dir/theme.conf" ]; then
          cp -r "$dir" "$out/share/fcitx5/themes/"
        fi
      done
      runHook postInstall
    '';
    meta = {
      description = "Candlelight minimalist Fcitx5 themes including macOS Light/Dark variants";
      homepage = "https://github.com/thep0y/fcitx5-themes-candlelight";
      license = final.lib.licenses.mit;
      platforms = final.lib.platforms.linux;
    };
  };

  # Pre-override fcitx5-rime with rime-wanxiang so CI can push it to uontabc.cachix.org.
  fcitx5-rime-wanxiang = prev.fcitx5-rime.override {
    rimeDataPkgs = [
      final.rime-data
      final.rime-wanxiang
    ];
  };
}
