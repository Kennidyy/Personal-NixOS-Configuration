{ pkgs, ... }:
let
  cursorFix = pkgs.callPackage ../../roblox-rmb-cursor-fix.nix { };
in
{
  systemd.user.services.roblox-rmb-cursor-fix = {
    Unit = {
      Description = "Preserve Roblox Studio camera dragging on XWayland";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      ConditionEnvironment = "DISPLAY";
    };

    Service = {
      ExecStart = "${cursorFix}/bin/roblox-rmb-cursor-fix";
      Restart = "on-failure";
      RestartSec = 2;
    };

    Install.WantedBy = [ "graphical-session.target" ];
  };
}
