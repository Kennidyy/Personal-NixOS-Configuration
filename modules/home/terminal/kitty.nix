{ ... }:

{
  programs.kitty = {
    enable = true;
    # Retain Kitty's upstream shell integration defaults.
    shellIntegration.mode = null;
  };
}
