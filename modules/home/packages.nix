{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (callPackage ../deskdive.nix { })
    brave
    hyprpolkitagent
    codex
    eza
    btop
    (import ../krusader-dark.nix { inherit pkgs; })

    # Desktop shortcuts and user applications.
    brightnessctl
    playerctl
    flameshot
    obs-studio
    kooha
    rclone
    wl-clipboard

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

  ];
}
