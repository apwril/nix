{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
}:
stdenvNoCC.mkDerivation {
  pname = "jtreg";
  version = "8.3+1";

  src = fetchurl {
    url = "https://builds.shipilev.net/jtreg/jtreg-8.3+1.zip";
    hash = "sha256-vgIglu+vNHJQZ+xyjEO+5Cy3Nhjt4+cbiVs9mwxOaSQ=";
  };

  strictDeps = true;
  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r jtreg/. "$out/"
    chmod +x "$out/bin/jtreg" "$out/bin/jtdiff"
    runHook postInstall
  '';

  meta = {
    description = "OpenJDK regression test harness";
    homepage = "https://openjdk.org/projects/code-tools/jtreg/";
    mainProgram = "jtreg";
    platforms = lib.platforms.all;
  };
}
