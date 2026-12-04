{ pkgs, ... }:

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
  ];
}
