# Bay Browser from its official Linux release tarball, patched natively for NixOS without an FHS layer.
# Based on upstream packaging/linux/nix/package.nix with Wayland + Fcitx5 IME wrapper flags.
{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  patchelf,
  wrapGAppsHook3,
  addDriverRunpath,
  glibc,
  gsettings-desktop-schemas,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  gtk4,
  harfbuzz,
  krb5,
  libcap,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libva,
  libxkbcommon,
  nspr,
  nss,
  pango,
  pciutils,
  pipewire,
  qt6,
  systemd,
  vulkan-loader,
  wayland,
  zlib,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  libsForQt5 ? null,
}:
let
  app = "${placeholder "out"}/libexec/bay";
  libraries = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    gtk4
    harfbuzz
    krb5
    libcap
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libva
    libxkbcommon
    nspr
    nss
    pango
    pciutils
    pipewire
    qt6.qtbase
    qt6.qtwayland
    stdenv.cc.cc.lib
    systemd
    vulkan-loader
    wayland
    zlib
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
  ]
  ++ lib.optional (libsForQt5 != null) libsForQt5.qtbase;
  libraryPath = "${app}:${lib.makeLibraryPath libraries}:${addDriverRunpath.driverLink}/lib";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bay-browser";
  version = "1.0.1";

  src = fetchurl {
    url = "https://github.com/krishkalaria12/bay/releases/download/linux-v${finalAttrs.version}/bay-${finalAttrs.version}-linux-x64.tar.xz";
    hash = "sha256-gfAPuX6vO63ImgdZO4k2++y7aImnNiXl5ipD3JakzhY=";
  };

  nativeBuildInputs = [
    makeWrapper
    patchelf
    wrapGAppsHook3
  ];

  # Only for wrapGAppsHook3's schema and icon paths; Chromium loads the remaining libs via rpath/wrapper.
  buildInputs = [
    glib
    gsettings-desktop-schemas
    gtk3
  ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;
  dontWrapGApps = true;
  dontWrapQtApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/libexec" "$out/share"
    cp -a opt/bay ${app}
    cp -a usr/share/applications usr/share/icons usr/share/metainfo "$out/share/"
    rm ${app}/bay-wrapper
    ${lib.optionalString (libsForQt5 == null) "rm -f ${app}/libqt5_shim.so ${app}/libqt5_shim.so.TOC"}
    interpreter=$(cat "$NIX_CC/nix-support/dynamic-linker")
    for executable in bay chrome_crashpad_handler chrome-sandbox; do
      patchelf --set-interpreter "$interpreter" --set-rpath "${libraryPath}" "${app}/$executable"
    done
    find ${app} -type f \( -name '*.so' -o -name '*.so.*' \) ! -name '*.TOC' -exec patchelf --set-rpath "${libraryPath}" {} \;
    substituteInPlace "$out/share/applications/bay.desktop" --replace-fail /usr/bin/bay "$out/bin/bay"
    runHook postInstall
  '';

  postFixup = ''
    makeWrapper ${app}/bay "$out/bin/bay" \
      "''${gappsWrapperArgs[@]}" \
      --set CHROME_WRAPPER "$out/bin/bay" \
      --add-flags "--ozone-platform-hint=auto --enable-wayland-ime --wayland-text-input-version=3" \
      --prefix LD_LIBRARY_PATH : "${libraryPath}" \
      --prefix QT_PLUGIN_PATH : "${
        lib.makeSearchPath qt6.qtbase.qtPluginPrefix [
          qt6.qtbase
          qt6.qtwayland
        ]
      }"

    # bay-cli/bay is a Bun single-file executable whose trailing payload breaks if patchelf modifies it;
    # keep it pristine and launch it via Nix's dynamic linker.
    if [ -f ${app}/bay-cli/bay ]; then
      interpreter=$(cat "$NIX_CC/nix-support/dynamic-linker")
      makeWrapper "$interpreter" "$out/bin/bay-cli" \
        --add-flags "${app}/bay-cli/bay"
    fi
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    missing=$(
      while IFS= read -r file; do
        [ "$file" = "${app}/bay-cli/bay" ] && continue
        patchelf --print-needed "$file" >/dev/null 2>&1 || continue
        (${glibc.bin}/bin/ldd "$file" || true) | sed -n "s|^\s*\(.*\) => not found|$file: \1|p"
      done < <(find ${app} -type f)
    )
    if [ -n "$missing" ]; then
      echo "unresolved libraries:"; echo "$missing"; exit 1
    fi
    "$out/bin/bay" --version
    if [ -x "$out/bin/bay-cli" ]; then
      "$out/bin/bay-cli" --version
    fi
    runHook postInstallCheck
  '';

  meta = {
    description = "Fast Chromium-based browser with a sidebar, spaces, and split view";
    homepage = "https://baybrowser.in";
    downloadPage = "https://github.com/krishkalaria12/bay/releases";
    license = lib.licenses.asl20;
    mainProgram = "bay";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
