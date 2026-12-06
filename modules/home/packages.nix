{ pkgs, delta, ... }:

{
  home.packages = with pkgs; [
    brave
    hyprpolkitagent
    wl-clipboard
    thunar
    codex
    (import ../krusader-dark.nix { inherit pkgs; })

    # File comparison, batch renaming, editing and KDE integration.
    kdiff3
    krename
    kdePackages.kompare
    kdePackages.ark
    kdePackages.kate
    kdePackages.konsole
    kdePackages.kio-extras
    kdePackages.kio-fuse
    kdePackages.kde-cli-tools
    # Expose the KDE helper under the name Krusader searches for.
    (writeShellScriptBin "kdesu" ''
      exec ${kdePackages.kde-cli-tools}/libexec/kf6/kdesu "$@"
    '')
    kdePackages.kget
    kdePackages.kmail

    # Archive creation and extraction (RAR also provides unrar).
    p7zip
    arj
    bzip2
    cpio
    dpkg
    gzip
    lha
    rar
    gnutar
    unzip
    zip
    xz
    zstd
    rpm
    libarchive

    # Checksum creation and verification.
    hashdeep
    cfv
    rhash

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
