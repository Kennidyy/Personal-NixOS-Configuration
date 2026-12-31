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
    pkgs.btop
    pkgs.kitty.terminfo
    pkgs.git
    pkgs.rsync
    (import ../../modules/remote-monitor-viewer.nix { inherit pkgs; })
  ];

  # Run the viewer on a dedicated VT so it can acquire the physical Wayland seat
  # when started remotely over SSH.
  systemd.services.remote-monitor-viewer = {
    description = "Fullscreen remote monitor viewer on the secondary PC";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-user-sessions.service" ];
    serviceConfig = {
      User = "tuxserver";
      PAMName = "login";
      TTYPath = "/dev/tty2";
      StandardInput = "tty";
      StandardOutput = "journal";
      StandardError = "journal";
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = false;
      ExecStartPre = "+${pkgs.kbd}/bin/chvt 2";
      ExecStart = "${(import ../../modules/remote-monitor-viewer.nix { inherit pkgs; })}/bin/remote-monitor-viewer";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  system.stateVersion = "26.11";
}
