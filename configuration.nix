
{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/boot.nix
    ./modules/desktop.nix
    ./modules/networking.nix
    ./modules/localization.nix
    ./modules/users.nix
  ];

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
  ];

  system.stateVersion = "26.11";
}

