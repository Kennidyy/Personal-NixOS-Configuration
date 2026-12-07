{ lib, pkgs, ... }:

{
  # Allow only the non-free archivers required by Krusader.
  nixpkgs.config.allowUnfreePredicate = package:
    builtins.elem (lib.getName package) [ "rar" "lha" ];

  services.locate = {
    enable = true;
    package = pkgs.plocate;
  };

  environment.systemPackages = [ pkgs.coreutils ];
}
