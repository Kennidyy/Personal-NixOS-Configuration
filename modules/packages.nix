{ pkgs, delta, ... }:

{
  environment.systemPackages = with pkgs; [
    kitty
    neovim
    brave
    hyprpolkitagent
    mako
    fuzzel
    waybar
    wl-clipboard
    hyprpaper
    thunar
    codex
    git
    zed-editor
    delta.packages.${pkgs.stdenv.hostPlatform.system}.delta
  ];
}
