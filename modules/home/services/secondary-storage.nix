{ pkgs, ... }:
{
  home.packages = [ pkgs.sshfs ];

  systemd.user.services.secondary-storage = {
    Unit = {
      Description = "Mount secondary PC storage over SSHFS";
      ConditionUser = "tux";
      StartLimitIntervalSec = 0;
    };
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p -m 700 %h/Secondary-HDD";
      ExecStart = "${pkgs.sshfs}/bin/sshfs -f tuxserver@192.168.50.2:/home/tuxserver/storage %h/Secondary-HDD -o reconnect,idmap=user,ServerAliveInterval=15,ServerAliveCountMax=3,ConnectTimeout=10,BatchMode=yes,StrictHostKeyChecking=yes,IdentitiesOnly=yes,IdentityFile=%h/.ssh/id_ed25519_nixos_secondary,ssh_command=${pkgs.openssh}/bin/ssh";
      ExecStop = "-/run/wrappers/bin/fusermount3 -u %h/Secondary-HDD";
      Restart = "on-failure";
      RestartSec = 10;
    };
  };
}
