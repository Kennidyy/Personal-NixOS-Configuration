{ pkgs, ... }:
{
  imports = [ ../../modules/common.nix ];
  networking.hostName = "nixos-secondary";
  site.directLink = {
    interface = "enp2s0";
    address = "192.168.50.2";
  };
  programs.fish.enable = true;
  users.users.tuxserver = {
    isNormalUser = true;
    description = "tux-server";
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" ];
  };
  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = [ pkgs.kitty.terminfo pkgs.git pkgs.rsync ];
  system.stateVersion = "26.11";
}
