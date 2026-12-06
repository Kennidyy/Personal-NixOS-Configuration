{ lib, pkgs, ... }:

{
  services.displayManager.ly.enable = true;
  services.displayManager.defaultSession = "hyprland-uwsm";

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  environment.systemPackages = [ pkgs.bibata-cursors ];

  environment.etc."xdg/hypr/hyprland.lua".source = ../config/hypr/hyprland.lua;
  environment.etc."xdg/hypr/hyprpaper.conf".source = ../config/hypr/hyprpaper.conf;

  # Install the versioned configuration for users without an existing config.
  systemd.user.tmpfiles.rules = [
    "d %h/.config/hypr 0755 - - -"
    "L %h/.config/hypr/hyprland.lua - - - - /etc/xdg/hypr/hyprland.lua"
    "L %h/.config/hypr/hyprpaper.conf - - - - /etc/xdg/hypr/hyprpaper.conf"
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Original-Classic";
    XCURSOR_SIZE = "24";
  };

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "Adwaita-dark";
          cursor-theme = "Bibata-Original-Classic";
          cursor-size = lib.gvariant.mkInt32 24;
        };
        locks = [
          "/org/gnome/desktop/interface/cursor-theme"
          "/org/gnome/desktop/interface/cursor-size"
        ];
      }
    ];
  };

  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.blueman.enable = true;
}
