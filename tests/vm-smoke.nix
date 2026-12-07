{ ... }:

{
  name = "nixos-desktop-smoke";

  node.pkgsReadOnly = false;

  nodes.machine = {
    imports = [ ../configuration.nix ];
    virtualisation.memorySize = 4096;
    virtualisation.cores = 2;
    virtualisation.interfaces.enp8s0.vlan = 50;
    environment.etc."neovim-smoke.lua".source = ./neovim-smoke.lua;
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
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/fish/config.fish")
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/kitty/kitty.conf")
    machine.succeed("runuser -u tux -- test -r /home/tux/.config/git/config")
    machine.succeed("runuser -u tux -- grep -q QT_QPA_PLATFORMTHEME=gnome /home/tux/.config/environment.d/10-home-manager.conf")
    machine.succeed("runuser -u tux -- grep -q QT_STYLE_OVERRIDE=adwaita-dark /home/tux/.config/environment.d/10-home-manager.conf")
    machine.succeed("runuser -u tux -- test -r /home/tux/.local/share/wallpapers/nix-wallpaper-binary-black_8k.png")
    for unit in ["remote-monitor", "remote-monitor-tunnel", "secondary-storage", "wl-clip-persist"]:
        machine.succeed(f"runuser -u tux -- test -r /home/tux/.config/systemd/user/{unit}.service")
    machine.succeed("systemctl start user-runtime-dir@1000.service")
    machine.succeed("runuser -u tux -- env XDG_RUNTIME_DIR=/run/user/1000 Hyprland --verify-config --config /home/tux/.config/hypr/hyprland.lua")
    machine.succeed("test -d /etc/profiles/per-user/tux/share/icons/Adwaita")
    for package in ["Hyprland", "hyprctl", "fish"]:
        machine.succeed(f"test -x /run/current-system/sw/bin/{package}")
    for package in ["openbot", "codex-chatgpt-web", "delta", "kitty", "nvim", "brave", "git", "codex", "zeditor", "hyprpaper", "waybar", "mako", "fuzzel", "sshfs", "flameshot", "flame", "obs", "kooha", "rclone", "wl-copy", "wl-paste", "wl-clip-persist", "brightnessctl", "playerctl"]:
        machine.succeed(f"test -x /etc/profiles/per-user/tux/bin/{package}")
    machine.succeed("runuser -u tux -- /etc/profiles/per-user/tux/bin/nvim --headless -c 'luafile /etc/neovim-smoke.lua'")
  '';
}
