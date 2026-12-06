{ ... }:
{
  imports = [
    ../../modules/common.nix
    ./network.nix
    ../../modules/desktop.nix
    ../../modules/home
    ../../modules/remote-monitor-sender.nix
    ../../modules/secondary-storage.nix
    ../../modules/users.nix
    ../../modules/packages.nix
    ../../modules/openbot.nix
    ../../modules/codex-chatgpt-web.nix
  ];

  system.stateVersion = "26.11";
}
