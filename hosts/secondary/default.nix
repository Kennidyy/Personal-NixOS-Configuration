{ pkgs, ... }:
{
  imports = [ ../../modules/common.nix ];
  networking.hostName = "nixos-secondary";
  site.directLink = {
    interface = "enp2s0";
    address = "192.168.50.2";
  };
  programs.fish.enable = true;
  programs.sway.enable = true;
  users.users.tuxserver = {
    isNormalUser = true;
    description = "tux-server";
    shell = pkgs.fish;
    extraGroups = [ "networkmanager" "wheel" ];
  };
  nixpkgs.config.allowUnfree = true;
  systemd.tmpfiles.rules = [
    "d /home/tuxserver/storage 0700 tuxserver users -"
  ];
  environment.systemPackages = [
    pkgs.kitty.terminfo
    pkgs.git
    pkgs.rsync
    (import ../../modules/remote-monitor-viewer.nix { inherit pkgs; })
  ];
  system.stateVersion = "26.11";
}
