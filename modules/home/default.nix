{ home-manager, delta, ... }:

{
  imports = [ home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit delta; };
    backupFileExtension = "pre-home-manager";

    users.tux = {
      imports = [ ./fish.nix ./hyprland.nix ./packages.nix ];
      home.stateVersion = "26.11";
    };
  };
}
