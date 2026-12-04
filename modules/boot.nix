{ pkgs, ... }:

{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.initrd.luks.devices."luks-4d891a45-9f4f-4cba-85d9-e237594c2236".device =
    "/dev/disk/by-uuid/4d891a45-9f4f-4cba-85d9-e237594c2236";
}
