{ pkgs, ... }:
let
  keys = import (pkgs.path + "/nixos/tests/ssh-keys.nix") pkgs;
  alternateLink = { lib, ... }: {
    virtualisation.interfaces.aux0 = { vlan = 60; assignIP = true; };
    networking.networkmanager.unmanaged = [ "interface-name:aux0" ];
    networking.useDHCP = lib.mkForce false;
  };
in
{
  name = "nixos-direct-ethernet";
  node.pkgsReadOnly = false;
  nodes.main = {
    imports = [ ../modules/common.nix ../hosts/main/network.nix ../modules/users.nix alternateLink ];
    system.stateVersion = "26.11";
    virtualisation.interfaces.enp8s0.vlan = 50;
    users.users.tux.openssh.authorizedKeys.keys = [ keys.snakeOilEd25519PublicKey ];
  };
  nodes.secondary = {
    imports = [ ../hosts/secondary alternateLink ];
    virtualisation.interfaces.enp2s0.vlan = 50;
    users.users.tuxserver.openssh.authorizedKeys.keys = [ keys.snakeOilEd25519PublicKey ];
  };
  testScript = ''
    main.start(allow_reboot=True)
    secondary.start(allow_reboot=True)
    for node, iface, address, peer, username in [
        (main, "enp8s0", "192.168.50.1", "192.168.50.2", "tuxserver"),
        (secondary, "enp2s0", "192.168.50.2", "192.168.50.1", "tux"),
    ]:
        node.wait_for_unit("multi-user.target")
        node.wait_for_unit("NetworkManager.service")
        node.wait_for_unit(f"network-addresses-{iface}.service")
        node.wait_for_unit("sshd.service")
        node.succeed(f"ip -4 addr show dev {iface} | grep -F {address}/24")
        node.succeed(f"ip route get {peer} | grep -F 'dev {iface} src {address}'")
        node.succeed(f"nmcli -t -f DEVICE,STATE device status | grep -F '{iface}:unmanaged'")
        node.succeed("install -m 600 ${keys.snakeOilEd25519PrivateKey} /tmp/test-key")
        node.wait_until_succeeds(f"ping -c 1 -W 2 {peer}")
        node.wait_until_succeeds(f"ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -i /tmp/test-key {username}@{peer} whoami | grep -x {username}")
        node.succeed(f"! ip route show default dev {iface} | grep -q .")
    secondary.succeed("TERM=xterm-kitty infocmp >/dev/null")
    secondary.succeed("getent passwd tuxserver | cut -d: -f7 | grep -E '/fish$'")
    main.succeed("ssh -o BatchMode=yes -i /tmp/test-key tuxserver@192.168.50.2 'fish --version'")
    main.wait_until_succeeds("ping -c 1 -W 2 192.168.60.2")
    main.fail("timeout 3 bash -c 'echo >/dev/tcp/192.168.60.2/22'")
    secondary.fail("timeout 3 bash -c 'echo >/dev/tcp/192.168.60.1/22'")
    for node, iface, peer in [
        (secondary, "enp2s0", main),
        (main, "enp8s0", secondary),
    ]:
        boot_id = node.succeed("cat /proc/sys/kernel/random/boot_id").strip()
        node.reboot()
        node.wait_for_unit(f"network-addresses-{iface}.service")
        node.wait_for_unit("sshd.service")
        assert node.succeed("cat /proc/sys/kernel/random/boot_id").strip() != boot_id
        username = "tuxserver" if node == secondary else "tux"
        address = "192.168.50.2" if node == secondary else "192.168.50.1"
        peer.wait_until_succeeds(f"ssh -o BatchMode=yes -i /tmp/test-key {username}@{address} true")
  '';
}
