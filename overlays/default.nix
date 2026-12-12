final: prev:
let
  defaultTheme = (final.lib.evalModules { modules = [ ../modules/core/theme.nix ]; }).config.my.theme;
in
{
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

  rkdeveloptool-gui = final.callPackage ./rkdeveloptool-gui.nix { theme = defaultTheme; };

  # Wrap the cached QQ binary for Wayland + native IME without repacking upstream artifacts.
  qq = prev.symlinkJoin {
    name = "${prev.qq.name}-wayland";
    paths = [ prev.qq ];
    nativeBuildInputs = [ prev.makeWrapper ];
    postBuild = ''
      wrapProgram "$out/bin/qq" \
        --add-flags "--ozone-platform=wayland --enable-wayland-ime --wayland-text-input-version=3"

      if [ -d "$out/share/applications" ]; then
        for desktop in "$out/share/applications"/*.desktop; do
          [ -e "$desktop" ] || continue
          if [ -L "$desktop" ]; then
            target=$(readlink -f "$desktop")
            rm "$desktop"
            cp "$target" "$desktop"
            chmod 644 "$desktop"
          fi
          substituteInPlace "$desktop" --replace-quiet "${prev.qq}/bin/qq" "$out/bin/qq"
        done
      fi
    '';
    inherit (prev.qq) meta;
  };
}
