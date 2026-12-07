{ pkgs, delta, ... }:

{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    package = delta.packages.${pkgs.stdenv.hostPlatform.system}.delta;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      true-color = "always";
      syntax-theme = "OneHalfDark";
      plus-style = "syntax #003800";
      minus-style = "syntax #3f0001";
    };
  };
}
