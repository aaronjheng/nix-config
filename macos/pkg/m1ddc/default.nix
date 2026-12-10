{
  lib,
  stdenv,
  fetchFromGitHub,
  writableTmpDirAsHomeHook,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "m1ddc";
  version = "1.3.4";

  src = fetchFromGitHub {
    owner = "waydabber";
    repo = "m1ddc";
    rev = "v${finalAttrs.version}";
    hash = "sha256-F36QeYD45BSybMSB4CE9azQVzIVUXne6OliEVAyH4WI=";
  };

  patches = [
    ./temp-vcp.patch
  ];

  postPatch = ''
    substituteInPlace sources/ioregistry.m \
        --replace-fail kIOMainPortDefault kIOMasterPortDefault
  '';

  env.NIX_CFLAGS_COMPILE = "-Wno-error=deprecated-declarations";

  nativeBuildInputs = [
    writableTmpDirAsHomeHook
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install -m755 m1ddc $out/bin/m1ddc

    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/waydabber/m1ddc";
    description = "Control external display settings (luminance, contrast, color preset) over DDC/CI on Apple Silicon";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "m1ddc";
    platforms = lib.platforms.darwin;
  };
})
