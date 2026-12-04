{ ... }:
{
  imports = [ ./boot.nix ./localization.nix ./networking.nix ];
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
