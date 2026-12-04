{ pkgs, ... }:
{
  imports = [ ../../modules/common.nix ];
  networking.hostName = "nixos-secondary";
  site.directLink = {
    interface = "enp2s0";
    address = "192.168.50.2";
  };
  users.users.tuxserver = {
    isNormalUser = true;
    description = "tux-server";
    extraGroups = [ "networkmanager" "wheel" ];
  };
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = [ pkgs.kitty.terminfo pkgs.git pkgs.rsync ];
  system.stateVersion = "26.11";
}
