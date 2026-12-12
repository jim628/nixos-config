{ lib, stdenv, fetchFromGitHub }:
stdenv.mkDerivation {
  pname = "pianolizer";
  version = "0-unstable-735a7f2";

  src = fetchFromGitHub {
    owner = "creaktive";
    repo = "pianolizer";
    rev = "735a7f2036a7e72d16b193acf1281f354bbdda24";
    hash = "sha256-uQt2D+cqVdSbDlwL3YkcCOm99LTaSAPLL70kOgiS6/Q=";
  };

  # Native CLI only; the WASM target needs Emscripten.
  buildPhase = ''
    runHook preBuild
    make pianolizer
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 pianolizer $out/bin/pianolizer
    install -Dm644 cpp/pianolizer.hpp $out/include/pianolizer.hpp
    runHook postInstall
  '';

  meta = {
    description = "Musical tone pitch detection (piano key spectrum from PCM on stdin)";
    homepage = "https://github.com/creaktive/pianolizer";
    license = lib.licenses.mit;
    mainProgram = "pianolizer";
    platforms = lib.platforms.linux;
  };
}
