{
  description = "Portable NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    openbot.url = "github:nightly-labs/openbot/main";
    delta.url = "github:zed-industries/delta-nix";
    delta.inputs.nixpkgs.follows = "nixpkgs";
    hardware = {
      url = "path:./hardware";
      flake = false;
    };
  };

  outputs =
    { nixpkgs, openbot, delta, hardware, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      specialArgs = { inherit openbot delta; };
      hasHardware = builtins.pathExists (hardware + "/hardware-configuration.nix")
        && builtins.pathExists (hardware + "/boot-configuration.nix");
    in
    {
      nixosConfigurations = nixpkgs.lib.optionalAttrs hasHardware {
        nixos = nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = [
            ./configuration.nix
            (hardware + "/hardware-configuration.nix")
            (hardware + "/boot-configuration.nix")
          ];
        };
      };

      checks.${system}.vm-smoke = pkgs.testers.runNixOSTest {
        imports = [ ./tests/vm-smoke.nix ];
        node.specialArgs = specialArgs;
      };
    };
}
