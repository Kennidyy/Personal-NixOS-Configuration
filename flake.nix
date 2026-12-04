{
  description = "NixOS configuration for nixos";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    openbot.url = "github:nightly-labs/openbot/main";
    delta.url = "github:zed-industries/delta-nix";
    delta.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, openbot, delta, ... }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit openbot delta; };
        modules = [ ./configuration.nix ];
      };
    };
}
