{ pkgs, ... }:
let
  deskdive = pkgs.callPackage ../../deskdive.nix { };
in
{
  systemd.user.services.deskdive = {
    Unit = {
      Description = "DeskDive resident desktop session";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    Service = {
      ExecStart = "${deskdive}/bin/deskdive --session wayland daemon run";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
