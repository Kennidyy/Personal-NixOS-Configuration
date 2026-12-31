{ pkgs, ... }:
let
  hyprctl = "${pkgs.hyprland}/bin/hyprctl";
  createOutput = pkgs.writeShellScript "remote-monitor-create" ''
    if ! ${hyprctl} monitors | ${pkgs.gnugrep}/bin/grep -q '^Monitor REMOTE-1 '; then
      ${hyprctl} output create headless REMOTE-1
    fi
  '';
in
{
  systemd.user.services.remote-monitor = {
    Install.WantedBy = [ "graphical-session.target" ];
    Unit = {
      Description = "Virtual monitor for the secondary PC";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      Wants = [ "remote-monitor-tunnel.service" ];
    };
    Service = {
      ExecStartPre = createOutput;
      ExecStart = "${pkgs.wayvnc}/bin/wayvnc --config=/dev/null --disable-input --disable-resizing --render-cursor --max-fps=60 --output=REMOTE-1 127.0.0.1";
      ExecStopPost = "-${hyprctl} output remove REMOTE-1";
    };
  };

  systemd.user.services.remote-monitor-tunnel = {
    Unit = {
      Description = "Encrypted remote monitor transport over the dedicated Ethernet link";
      After = [ "remote-monitor.service" ];
      BindsTo = [ "remote-monitor.service" ];
      PartOf = [ "remote-monitor.service" ];
    };
    Service = {
      ExecStart = "${pkgs.openssh}/bin/ssh -NT -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes -o ExitOnForwardFailure=yes -o ServerAliveInterval=15 -o ServerAliveCountMax=3 -i %h/.ssh/id_ed25519_nixos_secondary -R 127.0.0.1:15901:127.0.0.1:5900 tuxserver@192.168.50.2";
      Restart = "on-failure";
      RestartSec = 3;
    };
  };
}
