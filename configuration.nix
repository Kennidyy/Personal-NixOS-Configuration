
{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/boot.nix
    ./modules/desktop.nix
  ];

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "America/Sao_Paulo";

  i18n.defaultLocale = "en_US.UTF-8";

  services.xserver.xkb = {
    layout = "us";
    variant = "intl";
  };

  console.keyMap = "us-acentos";

  programs.fish.enable = true;

  users.users.tux = {
    isNormalUser = true;
    description = "TUX";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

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

