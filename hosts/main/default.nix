{ ... }:
{
  imports = [
    ../../modules/common.nix
    ./network.nix
    ../../modules/desktop.nix
    ../../modules/home
    ../../modules/users.nix
    ../../modules/serial-access.nix
    ../../modules/packages.nix
  ];

  system.stateVersion = "26.11";
}
