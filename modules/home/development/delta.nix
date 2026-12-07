{ pkgs, delta, ... }:

{
  home.packages = [ delta.packages.${pkgs.stdenv.hostPlatform.system}.delta ];
}
