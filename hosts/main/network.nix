{ ... }:
{
  networking.hostName = "nixos-main";
  site.directLink = {
    interface = "enp8s0";
    address = "192.168.50.1";
  };
}
