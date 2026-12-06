{ pkgs, ... }:

{
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Original-Classic";
    size = 24;
  };

  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Bibata-Original-Classic";
    cursor-size = 24;
  };
}
