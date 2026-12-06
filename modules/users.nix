{ pkgs, ... }:

{
  programs.fish.enable = true;

  users.users.tux = {
    isNormalUser = true;
    description = "TUX";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };
}
