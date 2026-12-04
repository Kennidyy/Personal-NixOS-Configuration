{
  description = "NixOS configuration for nixos";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    openbot.url = "github:nightly-labs/openbot/main";
  };

  outputs =
    { nixpkgs, openbot, ... }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit openbot; };
        modules = [ ./configuration.nix ];
      };
    };
}
