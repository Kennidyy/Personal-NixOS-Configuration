{ config, lib, ... }:
let
  cfg = config.site.directLink;
in
{
  options.site.directLink = {
    interface = lib.mkOption { type = lib.types.str; };
    address = lib.mkOption { type = lib.types.str; };
  };

  config = {
    networking.networkmanager.enable = true;
    networking.networkmanager.unmanaged = [ "interface-name:${cfg.interface}" ];
    networking.interfaces.${cfg.interface} = {
      useDHCP = false;
      ipv4.addresses = [ { inherit (cfg) address; prefixLength = 24; } ];
    };
    # Apply the static address both at boot and when switching generations.
    systemd.services."network-addresses-${cfg.interface}".wantedBy = [ "multi-user.target" ];

    services.openssh = {
      enable = true;
      openFirewall = false;
      settings.PermitRootLogin = "no";
    };
    networking.firewall.interfaces.${cfg.interface}.allowedTCPPorts = [ 22 ];
  };
}
