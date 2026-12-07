{ pkgs }:
let
  connect = pkgs.writeShellScript "remote-monitor-connect" ''
    while ${pkgs.sway}/bin/swaymsg -s "$SWAYSOCK" -t get_version >/dev/null 2>&1; do
      ${pkgs.tigervnc}/bin/vncviewer -ViewOnly=1 -RemoteResize=0 -FullScreen=1 -AlertOnFatalError=0 127.0.0.1::15900
      ${pkgs.coreutils}/bin/sleep 3
    done
  '';
  swayConfig = pkgs.writeText "remote-monitor-sway.conf" ''
    output LVDS-1 disable
    output HDMI-A-1 mode 1360x768
    output HDMI-A-1 transform normal
    output HDMI-A-1 bg #000000 solid_color
    xwayland enable
    default_border none
    for_window [class=".*"] fullscreen enable
    bindsym Mod4+Shift+e exit
    exec ${connect}
  '';
in
pkgs.writeShellScriptBin "remote-monitor-viewer" ''
  exec ${pkgs.sway}/bin/sway --config ${swayConfig} "$@"
''
