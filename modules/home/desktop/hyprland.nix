{ ... }:

{
  xdg.configFile."hypr/hyprland.lua".source = ../../../config/hypr/hyprland.lua;

  services.wl-clip-persist = {
    enable = true;
    clipboardType = "regular";
    systemdTargets = [ "graphical-session.target" ];
  };
}
