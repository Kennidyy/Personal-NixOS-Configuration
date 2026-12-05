{ mkSystem, inputSources }:
{ config, lib, pkgs, ... }:
let
  keys = import (pkgs.path + "/nixos/tests/ssh-keys.nix") pkgs;
  qemu = import (pkgs.path + "/nixos/lib/qemu-common.nix") { inherit lib; inherit (pkgs) stdenv; };
  source = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../flake.nix ../flake.lock ../hardware ../hosts ../modules ../config
      ../configuration.nix ../scripts ../tests ../README.md ../SYSTEM-REFERENCE.md ../LICENSE
      ../.gitignore ../.github ../AGENTS.md ../SHA256SUMS
    ];
  };
  gitRepo = pkgs.runCommand "configuration-repository" { nativeBuildInputs = [ pkgs.git ]; } ''
    mkdir "$out"
    cp -r ${source}/. "$out/"
    chmod -R u+w "$out"
    cd "$out"
    git init --initial-branch=main
    git add .
    git -c user.name=Test -c user.email=test@example.invalid commit -m "VM fixture"
  '';
  mkFixture = { name, iface, user, profile, access ? {} }:
    let
      mac = qemu.qemuNicMac 50 config.nodes.${name}.virtualisation.test.nodeNumber;
      hardwareText = ''
        { modulesPath, ... }: {
          imports = [
            (modulesPath + "/profiles/qemu-guest.nix")
            (modulesPath + "/testing/test-instrumentation.nix")
          ];
          fileSystems."/" = { device = "/dev/disk/by-label/nixos"; fsType = "ext4"; };
          fileSystems."/boot" = { device = "/dev/disk/by-label/ESP"; fsType = "vfat"; };
          fileSystems."/nix/.ro-store" = {
            device = "nix-store";
            fsType = "virtiofs";
            neededForBoot = true;
            options = [ "ro" ];
          };
          fileSystems."/nix/store".overlay = {
            lowerdir = [ "/nix/.ro-store" ];
            upperdir = "/nix/.rw-store/upper";
            workdir = "/nix/.rw-store/work";
          };
          boot.initrd.services.udev.rules = ${builtins.toJSON ''SUBSYSTEM=="net", ACTION=="add", ATTR{address}=="${mac}", NAME="${iface}"''};
          boot.kernelParams = [ "console=ttyS0" ];
        }
      '';
      boot = {
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        boot.initrd.luks = {};
      };
      hardware = builtins.toFile "hardware-configuration.nix" hardwareText;
      # Match Calamares and nixos-generate-config: boot options live in
      # configuration.nix, mount and hardware options in the imported module.
      installerConfig = pkgs.writeText "configuration.nix" ''
        { ... }: {
          imports = [ ./hardware-configuration.nix ];
          system.stateVersion = "26.11";
          boot.loader.systemd-boot.enable = true;
          boot.loader.efi.canTouchEfiVariables = true;
          users.users.${user} = { isNormalUser = true; extraGroups = [ "wheel" ]; };
        }
      '';
      target = (mkSystem profile [ (import hardware) boot access ]).config.system.build.toplevel;
      cache = pkgs.closureInfo {
        rootPaths = [ target gitRepo hardware installerConfig keys.snakeOilEd25519PrivateKey ] ++ inputSources;
      };
    in {
      inherit cache hardware installerConfig target user iface;
      node = {
        virtualisation = {
          useBootLoader = true;
          useEFIBoot = true;
          mountHostNixStore = true;
          writableStoreUseTmpfs = false;
          memorySize = 4096;
          cores = 2;
          interfaces.${iface}.vlan = 50;
        };
        system.stateVersion = "26.11";
        boot.loader.systemd-boot.enable = true;
        boot.loader.efi.canTouchEfiVariables = true;
        environment.systemPackages = [ pkgs.git ];
        security.sudo.wheelNeedsPassword = false;
        users.users.${user} = {
          isNormalUser = true;
          extraGroups = [ "wheel" ];
        };
      };
    };
  main = mkFixture { name = "main"; user = "tux"; iface = "enp8s0"; profile = ../hosts/main; };
  secondary = mkFixture {
    name = "secondary";
    user = "tuxserver";
    iface = "enp2s0";
    profile = ../hosts/secondary;
    access.users.users.tuxserver.openssh.authorizedKeys.keys = [ keys.snakeOilEd25519PublicKey ];
  };
in {
  name = "nixos-fresh-install";
  node.pkgsReadOnly = false;
  nodes = { main = main.node; secondary = secondary.node; };
  testScript = ''
    def as_user(node, user, command):
        import shlex
        node.succeed(f"runuser -u {user} -- bash -c {shlex.quote(command)}")

    def boot_base(node, user, hardware, config, cache):
        node.start(allow_reboot=True)
        node.wait_for_unit("multi-user.target")
        node.fail("systemctl is-active --quiet sshd.service")
        node.fail("ip -4 addr | grep -q 192.168.50.")
        node.succeed(f"nix-store --load-db < {cache}/registration")
        node.succeed(f"install -Dm644 {hardware} /etc/nixos/hardware-configuration.nix")
        node.succeed(f"install -Dm644 {config} /etc/nixos/configuration.nix")
        as_user(node, user, "cd ~; git -c safe.directory=${gitRepo} clone --no-local ${gitRepo} Nixos-Config")

    def verify_reboot(node, target, iface):
        boot_id = node.succeed("cat /proc/sys/kernel/random/boot_id").strip()
        node.succeed(f'test "$(readlink -f /nix/var/nix/profiles/system)" = {target}')
        node.reboot()
        node.wait_for_unit(f"network-addresses-{iface}.service")
        node.wait_for_unit("sshd.service")
        assert node.succeed("cat /proc/sys/kernel/random/boot_id").strip() != boot_id
        node.succeed(f'test "$(readlink -f /run/booted-system)" = {target}')
        node.succeed(f'test "$(readlink -f /run/current-system)" = {target}')

    boot_base(main, "${main.user}", "${main.hardware}", "${main.installerConfig}", "${main.cache}")
    boot_base(secondary, "${secondary.user}", "${secondary.hardware}", "${secondary.installerConfig}", "${secondary.cache}")

    # Restore just the main host's SSH identity from a backup. The secondary
    # transfers only its public part into the new NixOS generation.
    as_user(main, "tux", "install -Dm600 ${keys.snakeOilEd25519PrivateKey} ~/.ssh/id_ed25519_nixos_secondary")
    as_user(secondary, "tuxserver", "printf '%s\\n' '${keys.snakeOilEd25519PublicKey}' > ~/main.pub")
    as_user(main, "tux", "cd ~/Nixos-Config; ./scripts/install.sh main")
    as_user(secondary, "tuxserver", "cd ~/Nixos-Config; ./scripts/install.sh secondary --public-key ~/main.pub")

    verify_reboot(main, "${main.target}", "${main.iface}")
    verify_reboot(secondary, "${secondary.target}", "${secondary.iface}")
    main.succeed("ip route get 192.168.50.2 | grep -F 'dev enp8s0 src 192.168.50.1'")
    secondary.succeed("ip route get 192.168.50.1 | grep -F 'dev enp2s0 src 192.168.50.2'")
    as_user(main, "tux", "ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -i ~/.ssh/id_ed25519_nixos_secondary tuxserver@192.168.50.2 id -un | grep -x tuxserver")
    secondary.succeed("TERM=xterm-kitty infocmp >/dev/null")
    secondary.succeed("getent passwd tuxserver | cut -d: -f7 | grep -E '/fish$'")
    as_user(main, "tux", "ssh -o BatchMode=yes -i ~/.ssh/id_ed25519_nixos_secondary tuxserver@192.168.50.2 'fish --version'")
  '';
}
