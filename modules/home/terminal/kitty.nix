{ ... }:

{
  programs.kitty = {
    enable = true;
    font.name = "JetBrainsMono Nerd Font";
    # Retain Kitty's upstream shell integration defaults.
    shellIntegration.mode = null;

    settings = {
      background = "#1f1f1f";
      foreground = "#888888";
      cursor = "#FAFAFA";
      cursor_text_color = "#1A1A1A";
      selection_background = "#383838";
      selection_foreground = "#F5F5F5";
      url_color = "#79b8ff";
      background_opacity = "0.9";

      color0 = "#1A1A1A";
      color1 = "#cd3131";
      color2 = "#3a632a";
      color3 = "#FF9800";
      color4 = "#79b8ff";
      color5 = "#b392f0";
      color6 = "#9db1c5";
      color7 = "#C1C1C1";
      color8 = "#5c5c5c";
      color9 = "#FF7A84";
      color10 = "#3a632a";
      color11 = "#ffab70";
      color12 = "#79b8ff";
      color13 = "#b392f0";
      color14 = "#9db1c5";
      color15 = "#FAFAFA";
    };
  };
}
