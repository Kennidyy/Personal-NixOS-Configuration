{ ... }:

{
  services.displayManager.ly.enable = true;
  services.displayManager.defaultSession = "hyprland-uwsm";

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.dconf.enable = true;

  # Sober, the Roblox player runtime for Linux, is distributed as a Flatpak.
  services.flatpak.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.blueman.enable = true;
}
