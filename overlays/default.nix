final: prev: {
  fcitx5-deepinlike-theme = final.callPackage ./fcitx5-deepinlike-theme { };
  pi-lsp = final.callPackage ./pi-lsp { };
  pi-open-tui = final.callPackage ./pi-open-tui { };
  pi-web-search = final.callPackage ./pi-web-search { };
  rkdeveloptool-gui = final.callPackage ./rkdeveloptool-gui { };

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
