{ pkgs, delta, ... }:

{
  home.packages = with pkgs; [
    hyprshot
    satty
    (writeShellApplication {
      name = "screenshot";
      runtimeInputs = [ coreutils hyprshot satty wl-clipboard ];
      text = ''
        directory="$HOME/Pictures/Screenshots"
        capture=$(mktemp --suffix=.png)
        trap 'rm -f -- "$capture"' EXIT

        hyprshot --raw "$@" > "$capture"
        [[ -s "$capture" ]] || exit 0

        mkdir -p -- "$directory"
        satty --filename "$capture" \
          --output-filename "$directory/Screenshot-%Y-%m-%d_%H-%M-%S.png" \
          --copy-command wl-copy
      '';
    })
    delta.packages.${pkgs.stdenv.hostPlatform.system}.delta
  ];
}
