{ ... }:

{
  name = "nixos-desktop-smoke";

  node.pkgsReadOnly = false;

  nodes.machine = {
    imports = [ ../configuration.nix ];
    virtualisation.memorySize = 4096;
    virtualisation.cores = 2;
    virtualisation.interfaces.enp8s0.vlan = 50;
  };

  testScript = ''
    machine.start()
    machine.wait_for_unit("multi-user.target")
    machine.wait_for_unit("graphical.target")
    machine.wait_for_unit("display-manager.service")
    machine.wait_for_unit("NetworkManager.service")
    machine.succeed("getent passwd tux | grep -q /fish$")
    machine.wait_for_unit("home-manager-tux.service")
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/hypr/hyprland.lua")
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/hypr/hyprpaper.conf")
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/fish/conf.d/00-nixos-greeting.fish")
    machine.succeed("systemctl start user-runtime-dir@1000.service")
    machine.succeed("runuser -u tux -- env XDG_RUNTIME_DIR=/run/user/1000 Hyprland --verify-config --config /home/tux/.config/hypr/hyprland.lua")
    machine.succeed("test -d /run/current-system/sw/share/icons/Bibata-Original-Classic")
    for package in ["Hyprland", "hyprctl", "fish", "kitty", "nvim", "brave", "git", "codex", "zeditor", "openbot", "codex-chatgpt-web"]:
        machine.succeed(f"test -x /run/current-system/sw/bin/{package}")
    for package in ["delta", "hyprshot", "satty", "screenshot"]:
        machine.succeed(f"test -x /etc/profiles/per-user/tux/bin/{package}")
  '';
}
