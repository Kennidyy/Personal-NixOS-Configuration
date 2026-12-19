{ lib, stdenv, libx11, libxi, libxfixes, libxext, xorgproto }:

stdenv.mkDerivation {
  pname = "roblox-rmb-cursor-fix";
  version = "1.0.0";

  src = ../scripts/roblox-rmb-cursor-fix.c;
  dontUnpack = true;

  buildInputs = [ libx11 libxi libxfixes libxext xorgproto ];

  buildPhase = ''
    $CC -O2 -Wall -Wextra -o roblox-rmb-cursor-fix "$src" -lX11 -lXi -lXfixes
  '';

  installPhase = ''
    install -Dm755 roblox-rmb-cursor-fix "$out/bin/roblox-rmb-cursor-fix"
  '';

  meta = {
    description = "Keep Roblox Studio's XWayland cursor hidden during right-button camera drags";
    platforms = lib.platforms.linux;
  };
}
