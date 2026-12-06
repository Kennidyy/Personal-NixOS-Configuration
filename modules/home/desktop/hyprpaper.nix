{ pkgs, ... }:

{
  home.packages = [ pkgs.hyprpaper ];
  xdg.configFile."hypr/hyprpaper.conf".source = ../../../config/hypr/hyprpaper.conf;
  xdg.dataFile."wallpapers/nix-wallpaper-binary-black_8k.png".source =
    ../../../config/wallpapers/nix-wallpaper-binary-black_8k.png;
}
