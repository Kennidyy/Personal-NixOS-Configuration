{
  description = "Shared NixOS configuration for main and secondary PCs";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    openbot.url = "github:nightly-labs/openbot/main";
    delta.url = "github:zed-industries/delta-nix";
    delta.inputs.nixpkgs.follows = "nixpkgs";
    hardware = {
      url = "path:./hardware";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, home-manager, openbot, delta, hardware, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      specialArgs = { inherit home-manager openbot delta; };
      hasHardware = path: builtins.pathExists (path + "/hardware-configuration.nix")
        && builtins.pathExists (path + "/boot-configuration.nix");
      mkSystem = host: modules: nixpkgs.lib.nixosSystem {
        inherit system specialArgs;
        modules = [ host ] ++ modules;
      };
      mkHost = host: path: mkSystem host (
        [
          (path + "/hardware-configuration.nix")
          (path + "/boot-configuration.nix")
        ] ++ nixpkgs.lib.optional (builtins.pathExists (path + "/access.nix"))
          (path + "/access.nix")
      );
    in
    {
      packages.${system} = {
        remote-monitor-viewer = import ./modules/remote-monitor-viewer.nix { inherit pkgs; };
        krusader-dark = import ./modules/krusader-dark.nix { inherit pkgs; };
      };

      nixosConfigurations = nixpkgs.lib.optionalAttrs (hasHardware hardware) {
        main = mkHost ./hosts/main hardware;
        nixos = mkHost ./hosts/main hardware;
      } // nixpkgs.lib.optionalAttrs (hasHardware (hardware + "/secondary")) {
        secondary = mkHost ./hosts/secondary (hardware + "/secondary");
      };

      checks.${system} = {
        vm-smoke = pkgs.testers.runNixOSTest {
          imports = [ ./tests/vm-smoke.nix ];
          node.specialArgs = specialArgs;
        };
        direct-link = pkgs.testers.runNixOSTest {
          imports = [ ./tests/direct-link.nix ];
        };
        fresh-install = pkgs.testers.runNixOSTest (import ./tests/fresh-install.nix {
          inherit mkSystem;
          inputSources = [ home-manager.outPath nixpkgs.outPath openbot.outPath openbot.inputs.nixpkgs.outPath delta.outPath ];
        });
      };
    };
}
