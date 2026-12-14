{
  fetchurl,
  lib,
  stdenvNoCC,
  unzip,
}:
stdenvNoCC.mkDerivation {
  pname = "berkeley-mono";
  version = "2.0";

  src = fetchurl {
    url = "https://files.aprl.pet/Fonts/Berkeley.zip";
    hash = "sha256-3n3aHN0lHGzgjLJbJzD0eFE7RQRQAEO9iCVHbZS3njQ=";
  };

  strictDeps = true;
  nativeBuildInputs = [ unzip ];

  unpackPhase = ''
    runHook preUnpack
    unzip -q "$src" -d source
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 source/*.ttf -t "$out/share/fonts/truetype"
    runHook postInstall
  '';

  meta = {
    description = "Berkeley Mono font family";
    platforms = lib.platforms.all;
  };
}
