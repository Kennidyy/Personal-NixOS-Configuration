{ home-manager, ... }:

{
  imports = [ home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "pre-home-manager";

    users.tux = {
      home.stateVersion = "26.11";
    };
  };
}
