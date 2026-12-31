{ home-manager, delta, openbot, ... }:

{
  imports = [ home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit delta openbot; };
    backupFileExtension = "pre-home-manager";

    users.tux = {
      imports = [
        ./packages.nix
        ./applications/openbot.nix
        ./applications/codex-chatgpt-web.nix
        ./shell/fish.nix
        ./shell/starship.nix
        ./development/git.nix
        ./development/neovim.nix
        ./development/zed.nix
        ./development/delta.nix
        ./desktop/hyprland.nix
        ./desktop/hyprpaper.nix
        ./desktop/waybar.nix
        ./desktop/mako.nix
        ./desktop/fuzzel.nix
        ./terminal/kitty.nix
        ./terminal/ranger.nix
        ./appearance/themes.nix
        ./appearance/fonts.nix
        ./appearance/cursor.nix
        ./services/remote-monitor.nix
        ./services/roblox-rmb-cursor-fix.nix
        ./services/secondary-storage.nix
        ./services/deskdive.nix
      ];
      home.stateVersion = "26.11";
    };
  };
}
