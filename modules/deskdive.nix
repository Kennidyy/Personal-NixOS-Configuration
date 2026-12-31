{ lib
, stdenvNoCC
, fetchurl
, autoPatchelfHook
, stdenv
, ...
}:

stdenvNoCC.mkDerivation rec {
  pname = "deskdive";
  version = "0.5.2";

  src = fetchurl {
    url = "https://github.com/lymvista/DeskDive/releases/download/v${version}/deskdive-x86_64-unknown-linux-gnu.tar.gz";
    hash = "sha256-fQ2/DOSH1cO/7J5g0WtmehgmEdoFPM6saQ4ZJhKhQ6s=";
  };
  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall
    install -Dm755 deskdive "$out/bin/deskdive"
    install -Dm644 LICENSE-MIT "$out/share/licenses/deskdive/LICENSE-MIT"
    install -Dm644 LICENSE-APACHE "$out/share/licenses/deskdive/LICENSE-APACHE"
    install -Dm644 NOTICE "$out/share/licenses/deskdive/NOTICE"
    cp -r THIRD_PARTY_LICENSES "$out/share/licenses/deskdive/"
    runHook postInstall
  '';

  meta = {
    description = "Native desktop automation and MCP runtime";
    homepage = "https://github.com/lymvista/DeskDive";
    license = with lib.licenses; [ mit asl20 ];
    mainProgram = "deskdive";
    platforms = [ "x86_64-linux" ];
  };
}
