{ openbot, pkgs, ... }:

{
  environment.systemPackages = [
    openbot.packages.${pkgs.stdenv.hostPlatform.system}.openbot
  ];
}
