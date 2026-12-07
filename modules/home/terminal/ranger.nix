{ pkgs, ... }:

{
  programs.ranger = {
    enable = true;
    settings = {
      colorscheme = "pinned_mounts";
      preview_files = true;
      preview_images = true;
      preview_images_method = "kitty";
      use_preview_script = true;
    };
    plugins = [
      {
        name = "pinned_mounts.py";
        src = ../../../config/ranger/plugins/pinned_mounts.py;
      }
    ];
  };

  xdg.configFile."ranger/colorschemes/pinned_mounts.py".source =
    ../../../config/ranger/colorschemes/pinned_mounts.py;

  home.packages = with pkgs; [
    ffmpeg
    imagemagick
    mpv
  ];
}
