{ pkgs, lib, ... }:

let
  pname = "codex-chatgpt-web";
  version = "6.2.1";
  src = pkgs.fetchurl {
    url = "https://github.com/miuuyy/codex-chatgpt-web/releases/download/v${version}/codex-web-gpt-${version}-linux-x64.AppImage";
    hash = "sha256-DFBMjOSOR4t8RoxQrvy8MbRnuAlyJck/LCQsbIyXWn8=";
  };
  contents = pkgs.appimageTools.extract { inherit pname version src; };
in
{
  environment.systemPackages = [
    (pkgs.appimageTools.wrapAppImage {
      inherit pname version src contents;

      extraPkgs = p: [
        p.libsecret
        p.util-linux
      ];

      extraInstallCommands = ''
        desktop="$out/share/applications/codex-web-gpt-launcher.desktop"
        install -Dm644 ${contents}/codex-web-gpt-launcher.desktop "$desktop"
        substituteInPlace "$desktop" \
          --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=codex-chatgpt-web %U'
        install -Dm644 ${contents}/usr/share/icons/hicolor/1024x1024/apps/codex-web-gpt-launcher.png \
          "$out/share/pixmaps/codex-web-gpt-launcher.png"
      '';

      meta = {
        description = "Desktop launcher for Codex ChatGPT Web";
        homepage = "https://github.com/miuuyy/codex-chatgpt-web";
        license = lib.licenses.mit;
        mainProgram = pname;
        platforms = [ "x86_64-linux" ];
      };
    })
  ];
}
