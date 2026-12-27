final: prev: {
  fcitx5-theme-rime-ice = final.stdenvNoCC.mkDerivation {
    pname = "fcitx5-theme-rime-ice";
    version = "0-unstable-2026-10-18";
    src = final.fetchFromGitHub {
      owner = "SimonQvQ";
      repo = "fcitx5-rime-ice";
      rev = "5f9da939c8f429dfd504fb54b4eb402b4e4ebdab";
      hash = "sha256-Ybxveqduj2/PCIP5HJI2ynyV/LsY+fYy/4GpmqJ3V1A=";
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/fcitx5/themes"
      cp -r rimeice "$out/share/fcitx5/themes/"
      runHook postInstall
    '';
    meta = {
      description = "Material 3 dark ice-blue Fcitx5 ClassicUI theme (rimeice)";
      homepage = "https://github.com/SimonQvQ/fcitx5-rime-ice";
      license = final.lib.licenses.mit;
      platforms = final.lib.platforms.linux;
    };
  };

  # Pre-override fcitx5-rime with rime-ice (雾凇拼音) so CI can push it to uontabc.cachix.org.
  fcitx5-rime-ice = prev.fcitx5-rime.override {
    rimeDataPkgs = [
      final.rime-data
      final.rime-ice
    ];
  };
}
