{
  berkeley-mono,
  fetchpatch,
  fontforge,
  lib,
  nerd-font-patcher,
  python3Packages,
  stdenvNoCC,
}:
let
  # fontforge 20251009 truncates hmtx widths on monospaced ttf fonts
  fixedFontforge = python3Packages.toPythonModule (
    (fontforge.override {
      withPython = true;
      python3 = python3Packages.python;
    }).overrideAttrs
      (old: {
        patches = (old.patches or [ ]) ++ [
          (fetchpatch {
            name = "fontforge-pr5698-cff-flags.patch";
            url = "https://github.com/fontforge/fontforge/commit/9d119ca0bf415e3d69086f4931fcbb39d3d85c51.patch";
            hash = "sha256-2f2ovVzxKp3PdpX69iP6UgOska+6bbCSlmTajQYS/B8=";
          })
          (fetchpatch {
            name = "fontforge-pr5702-tottf-hmtx.patch";
            url = "https://github.com/fontforge/fontforge/commit/aedb8f2e95ddba99e8cb6446f082a356e2c2625b.patch";
            hash = "sha256-GuIsHixsbXoNxfXOQDe244ZigfXnSl1rbeI/5QTYqi0=";
          })
        ];
      })
  );

  patcher = nerd-font-patcher.override {
    python3Packages = python3Packages // {
      fontforge = fixedFontforge;
    };
  };
in
stdenvNoCC.mkDerivation {
  pname = "berkeley-mono-nerd";
  inherit (berkeley-mono) version;

  dontUnpack = true;
  strictDeps = true;

  nativeBuildInputs = [ patcher ];

  buildPhase = ''
    runHook preBuild
    mkdir -p src patched

    # copy to writable files so nerd-font-patcher can preserve head and os/2 flags,
    # keeping normal weights (without book, which collides with regular) plus retina semicondensed
    find "${berkeley-mono}/share/fonts/truetype" -maxdepth 1 -type f -name '*.ttf' \
      ! -name '*Condensed*' ! -name '*Book*' -exec cp {} src/ \;
    for style in \
      "Berkeley Mono Retina SemiCondensed.ttf" \
      "Berkeley Mono Retina SemiCondensed Oblique.ttf" \
      "Berkeley Mono Bold SemiCondensed.ttf" \
      "Berkeley Mono Bold SemiCondensed Oblique.ttf"
    do
      cp "${berkeley-mono}/share/fonts/truetype/$style" src/
    done
    chmod 644 src/*.ttf

    jobs="''${NIX_BUILD_CORES:-1}"
    if [ "$jobs" -le 0 ]; then
      jobs=1
    fi

    find src -maxdepth 1 -type f -name '*.ttf' -print0 \
      | xargs -0 -n 1 -P "$jobs" \
          nerd-font-patcher \
            --complete \
            --careful \
            --makegroups 3 \
            --no-progressbars \
            --quiet \
            --outputdir patched

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 patched/*.ttf -t "$out/share/fonts/truetype"
    runHook postInstall
  '';

  meta = {
    description = "Berkeley Mono patched with Nerd Fonts glyphs";
    platforms = lib.platforms.all;
  };
}
