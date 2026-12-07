# Personal NixOS Configuration

A personal NixOS configuration designed for my own computers, hardware,
development workflow and desktop preferences.

## Disclaimer

**Use this repository at your own risk.** It is maintained for my personal
machines. Anyone using or adapting it is responsible for reviewing the
configuration, preserving their hardware and boot settings, and backing up
important data. Hardware compatibility, system stability and data integrity
are not guaranteed. See the MIT License for warranty and liability terms.

## Host overview

Single declarative NixOS configuration for two x86_64-linux computers. Both
hosts share the pinned inputs and common modules while keeping their hardware,
users, and desktop configuration independent.

| Host | Main | Secondary |
| --- | --- | --- |
| Flake target | `main` | `secondary` |
| Hostname | `nixos-main` | `nixos-secondary` |
| User | `tux` | `tuxserver` |
| Ethernet | `enp8s0` | `enp2s0` |
| Address | `192.168.50.1/24` | `192.168.50.2/24` |
| Desktop | Hyprland / UWSM / Ly | Console + on-demand Sway/TigerVNC viewer |

## Documentation index

Use this index to find operational instructions, machine details, or the source
file responsible for a system feature. The README explains how to operate and
maintain the configuration. The System Reference records the inspected machine
inventory and software state. The hardware reference explains the public
hardware input and its machine-specific override.

### Start here

- [Disclaimer](#disclaimer) — scope and responsibility for using this
  machine-specific configuration.
- [Host overview](#host-overview) — host names, users, network interfaces,
  addresses, and desktop roles.
- [Repository layout](#layout) — where host profiles, modules, scripts, tests,
  and documentation live.
- [System Reference](SYSTEM-REFERENCE.md) — hardware inventory, installed
  applications, desktop settings, repository structure, and current status.
- [Hardware reference](hardware/README.md) — how the public hardware input is
  replaced by local machine-specific configuration.

### Installation and system lifecycle

- [Reinstall after formatting](#reinstall-after-formatting) — prepare both
  computers, clone the repository, capture hardware settings, restore SSH
  access, and install the host profiles.
- [Build and deploy](#build-and-deploy) — build, dry-build, test, activate, or
  select a generation for the next boot on either host.
- [Rollback](#build-and-deploy) — return to a previous generation after a
  failed activation or boot.
- [SHA-256 integrity verification](#sha-256-integrity-verification) — verify
  the tracked source files against the repository checksum manifest.

### Networking, remote display, and shared storage

- [Third monitor over Ethernet](#third-monitor-over-ethernet) — create the
  virtual Hyprland output, start the WayVNC service, connect from the secondary
  PC with the Sway/TigerVNC viewer, and stop the session.
- [Secondary PC storage over Ethernet](#secondary-pc-storage-over-ethernet) —
  mount and unmount the secondary storage directory with SSHFS.
- [Direct Ethernet and SSH configuration](modules/networking.nix) — shared
  NetworkManager, SSH, and firewall behavior. Host-specific addresses and
  interface names are declared in [the main host](hosts/main/network.nix)
  and [the secondary host](hosts/secondary/default.nix).
- [Network and SSH verification](#test-both-pcs) — inspect routes, addresses,
  connectivity, host keys, and key-based authentication.

### Desktop, applications, and system settings

- [Hyprland configuration](SYSTEM-REFERENCE.md#5-hyprland-configuration) —
  display settings, scaling, keyboard, workspaces, effects, and the location
  of the Lua configuration.
- [Installed applications](SYSTEM-REFERENCE.md#2-main-pc-installed-applications)
  — development tools, desktop applications, file managers, audio, and
  Bluetooth components.
  - [Development tools](SYSTEM-REFERENCE.md#development)
  - [Desktop and graphical interface](SYSTEM-REFERENCE.md#desktop-and-graphical-interface)
  - [Browsing and files](SYSTEM-REFERENCE.md#browsing-and-files)
  - [Audio and Bluetooth](SYSTEM-REFERENCE.md#audio-and-bluetooth)
  - [Capture and cloud utilities](SYSTEM-REFERENCE.md#capture-and-cloud-utilities)
- [Shell and terminal workflow](#shell-and-terminal-workflow) — Fish shortcuts,
  history, navigation, Kitty and Ranger.
- [Screen capture and recording](#screen-capture-and-recording) — managed
  applications, keyboard shortcuts and clipboard persistence.
- [Krusader auxiliary packages](SYSTEM-REFERENCE.md#3-krusader-auxiliary-packages)
  — file comparison, KDE integration, archive formats, and checksum tools.
  - [Compression and extraction formats](SYSTEM-REFERENCE.md#compression-and-extraction)
- [Shared infrastructure](SYSTEM-REFERENCE.md#4-shared-infrastructure) — Nix,
  systemd, networking, security, storage, diagnostics, and administration.
- [Operating systems and hardware](SYSTEM-REFERENCE.md#1-operating-systems-and-hardware)
  — distribution, kernel, processor, memory, users, encryption, and network
  interfaces on both computers.
- [Declarative repository structure](SYSTEM-REFERENCE.md#6-declarative-repository)
  — how the Flake, host profiles, modules, scripts, hardware inputs, and tests
  fit together.
- [OpenBot](#openbot) — package integration, launcher, runtime notes, and
  licensing.
- [Codex ChatGPT Web](#codex-chatgpt-web) — launcher, pinned upstream release,
  and user-level model setup.
- [Outstanding software and capabilities](SYSTEM-REFERENCE.md#7-outstanding-software-and-capabilities)
  — tools absent from the inspected profiles and capabilities whose runtime
  status still needs verification.

### Testing, troubleshooting, and maintenance

- [Run the VM tests](#run-the-vm-tests) — prerequisites, isolated test source,
  complete test suite, and individual test execution.
- [GitHub Actions](#github-actions) — CI triggers, build and test job, secret
  scanning, ShellCheck, and checksum validation.
- [Test both PCs](#test-both-pcs) — post-install checks for networking, SSH,
  boot generations, and graphical login.
- [Known inconsistencies](SYSTEM-REFERENCE.md#8-known-inconsistencies) —
  recorded differences between the declarative configuration and the
  inspected active profile.
- [Overall system status](SYSTEM-REFERENCE.md#9-overall-status) — observed
  build, activation, network, and test status at the inventory date.
- [Refresh the system inventory](SYSTEM-REFERENCE.md#refreshing-the-inventory)
  — commands for collecting updated host and service information.
- [License](#license) — repository license and third-party licensing notes.

### Source code map

Use this map when the question is about changing a particular behavior.

| Area | Main files | Responsibility |
| --- | --- | --- |
| Flake and outputs | [`flake.nix`](flake.nix), [`flake.lock`](flake.lock) | Inputs, pinned dependencies, host outputs, packages, and VM checks |
| Main compatibility entry point | [`configuration.nix`](configuration.nix) | Imports the main host profile for standard NixOS tooling |
| Main host | [`hosts/main/default.nix`](hosts/main/default.nix), [`hosts/main/network.nix`](hosts/main/network.nix) | Main profile imports, hostname, and direct-link address |
| Secondary host | [`hosts/secondary/default.nix`](hosts/secondary/default.nix) | Secondary profile, account, Sway, and remote-monitor viewer package |
| Shared base | [`modules/common.nix`](modules/common.nix), [`modules/boot.nix`](modules/boot.nix) | Shared module imports, Flake features, and kernel selection |
| Locale and keyboard | [`modules/localization.nix`](modules/localization.nix) | Time zone, locale, XKB layout, and console keymap |
| Users | [`modules/users.nix`](modules/users.nix) | Main user account, Fish shell, and user groups |
| Home Manager | [`modules/home/default.nix`](modules/home/default.nix), [`modules/home/`](modules/home/) | Main user configuration and user packages |
| Editors and Git | [`development/`](modules/home/development/), [`config/nvim/`](config/nvim/) | Zed extensions and formatters, Delta editor, Git, LazyVim and themes |
| Shell and terminal | [`shell/`](modules/home/shell/), [`terminal/`](modules/home/terminal/), [`config/ranger/`](config/ranger/) | Fish, Starship, fzf, zoxide, Atuin, Kitty and Ranger |
| Appearance | [`appearance/`](modules/home/appearance/), [`config/wallpapers/`](config/wallpapers/) | Adwaita cursor, dark Qt/GTK preferences, Nerd Fonts and wallpaper |
| Desktop user modules | [`desktop/`](modules/home/desktop/), [`config/hypr/`](config/hypr/) | Fuzzel, Mako, Waybar and Hyprland/Hyprpaper configuration |
| Network and firewall | [`modules/networking.nix`](modules/networking.nix) | Static direct-link addressing, NetworkManager exclusion, SSH, and firewall |
| Desktop | [`modules/desktop.nix`](modules/desktop.nix), [`config/hypr/hyprland.lua`](config/hypr/hyprland.lua) | Ly, UWSM, Hyprland, Bluetooth, and desktop behavior |
| Applications and packages | [`modules/home/packages.nix`](modules/home/packages.nix), [`modules/packages.nix`](modules/packages.nix), [`modules/krusader-dark.nix`](modules/krusader-dark.nix) | System prerequisites, user applications, Krusader integration, and archive utilities |
| OpenBot and Codex launcher | [`modules/home/applications/openbot.nix`](modules/home/applications/openbot.nix), [`modules/home/applications/codex-chatgpt-web.nix`](modules/home/applications/codex-chatgpt-web.nix) | Third-party user packages and desktop launchers |
| Third monitor | [`modules/home/services/remote-monitor.nix`](modules/home/services/remote-monitor.nix), [`modules/remote-monitor-viewer.nix`](modules/remote-monitor-viewer.nix) | Virtual output, WayVNC, SSH tunnel, Sway, and TigerVNC |
| Secondary storage | [`modules/home/services/secondary-storage.nix`](modules/home/services/secondary-storage.nix) | User systemd service and SSHFS mount |
| Hardware | [`hardware/README.md`](hardware/README.md), [`hardware/uefi-boot.nix`](hardware/uefi-boot.nix), ignored `local-hardware/` | Public hardware input, UEFI boot defaults, and per-machine filesystem, boot, and access declarations |
| Installation and hardware capture | [`scripts/install.sh`](scripts/install.sh), [`scripts/setup-hardware.sh`](scripts/setup-hardware.sh) | First installation and local hardware preparation |
| Secondary bootstrap and deployment | [`scripts/bootstrap-secondary.sh`](scripts/bootstrap-secondary.sh), [`scripts/deploy-secondary.sh`](scripts/deploy-secondary.sh) | Capture secondary hardware/access data and deploy its profile over SSH |
| Rebuild | [`scripts/rebuild.sh`](scripts/rebuild.sh) | Stage the repository and run `nixos-rebuild` for a selected host |
| Start remote display | [`scripts/start-remote-monitor.sh`](scripts/start-remote-monitor.sh) | Start the local service and remote viewer over SSH |
| VM integration tests | [`tests/vm-smoke.nix`](tests/vm-smoke.nix), [`tests/direct-link.nix`](tests/direct-link.nix), [`tests/fresh-install.nix`](tests/fresh-install.nix), [`tests/neovim-smoke.lua`](tests/neovim-smoke.lua) | Desktop startup, direct Ethernet, and clean installation coverage |
| Continuous integration | [`.github/workflows/ci.yml`](.github/workflows/ci.yml), [`SHA256SUMS`](SHA256SUMS) | Secret scanning, ShellCheck, integrity checks, builds, and VM tests |
| Repository working rules | [`AGENTS.md`](AGENTS.md) | Documentation and configuration conventions for contributors |

## Layout

- `hosts/main/`: desktop, development tools and main network settings.
- `hosts/secondary/`: secondary system, user, network and Kitty terminfo.
- `modules/common.nix`: shared kernel, locale, networking and Nix features.
- `modules/home/`: Home Manager modules for the main user.
- `modules/networking.nix`: static Ethernet and interface-scoped SSH firewall.
- `local-hardware/`: existing main hardware and boot modules.
- `local-hardware/secondary/`: captured secondary hardware, boot and public SSH authorization.
- `scripts/`: host-aware builds and remote deployment.
- `tests/`: desktop, direct-link and clean-install VM tests.

Both machines use NetworkManager for Wi-Fi. The dedicated Ethernet interface
is managed by the NixOS static-address service, enabled at boot and during
activation, with no default gateway. SSH is enabled only on the dedicated
interface's firewall. Root SSH login is disabled. Existing login passwords
are preserved and the secondary's authorized public keys are imported during
bootstrap. Hardware identifiers are ignored by Git and the private key stays
in `~/.ssh`, outside the repository and Nix store.

## Home Manager

The main host integrates Home Manager as a NixOS module, pinned to the
`release-26.11` branch and sharing the system nixpkgs input. The `tux` user
receives modular user packages, shell and development tools, desktop
configuration, appearance, and user services for the remote monitor and SSHFS
storage. Starship provides a segmented prompt with operating system,
directory, version-control, runtime, and clock indicators through Fish
integration. The secondary host uses NixOS modules directly, without Home Manager. Its
system profile declares Fish, Sway, Btop, Git, Rsync, Kitty terminfo and the
on-demand remote-monitor viewer service.

Fish, Starship, fzf, zoxide, Atuin, Git, Neovim, Zed, Kitty, Ranger, Waybar,
Fuzzel and Mako use Home Manager modules. Zed extensions, language servers
and formatter settings are declared in [zed.nix](modules/home/development/zed.nix).
Git is enabled without a declared identity or pager. Keep personal Git
identity and other mutable editor preferences in local configuration as
appropriate.

Delta is the Zed Industries graphical editor, supplied by the locked
`github:zed-industries/delta-nix` input and installed by
[delta.nix](modules/home/development/delta.nix). It is a separate executable
from Zed. The configuration declares no Delta editor settings or Git pager
integration. A local Git pager configured as `delta` can invoke the graphical
application; use `git --no-pager diff` to inspect a diff without a pager.
Inspect local settings with `git config --show-origin --get core.pager`.
Hyprland Lua and Hyprpaper configuration remain versioned files; the NixOS
Hyprland module supplies the graphical session and UWSM integration.
Qt platform and style preferences are managed by Home Manager alongside GTK
preferences, cursor and font configuration. Home Manager declares Adwaita
at size 24; Hyprland uses the same size and disables Hyprcursor and hardware
cursors. Super+R launches Fuzzel. Brightness and media keys use the declared
brightnessctl and playerctl packages.
JetBrainsMono Nerd Font and Symbols Nerd Font are installed for the user.

### Shell and terminal workflow

Fish uses a segmented Starship prompt, eza for listings, fzf for fuzzy
selection, zoxide for directory navigation and Atuin for local shell history
(automatic synchronization is disabled). The fzf history widget command is
empty so the dedicated history integration can be used. Kitty uses a custom
dark palette, JetBrainsMono Nerd Font and 90% background opacity.

| Fish abbreviation | Action |
| --- | --- |
| `g`, `gst`, `ga`, `gc`, `gp` | Git, short status, add, commit and push |
| `l`, `ll` | eza listing; ll pins Secondary-HDD and Kingston at the bottom of home in red |
| `rbs` | Activate main with sudo and all available build cores |
| `rbss` | Deploy and activate secondary with all available build cores |
| `fullrbs` | Activate main, then secondary only if main succeeds |
| `rmv` | Start the third monitor and remote viewer |
| `icat`, `mpv-kitty` | Display images or play video inside Kitty |
| `ranger`, `zed`, `obs` | Start the respective application, disown it and exit the shell |
| `flame` (function) | Edit a screenshot, copy its PNG through `wl-copy` and report clipboard MIME types and image byte count |

Ranger enables Kitty image previews and a custom Python sorting plugin and
colorscheme under `config/ranger/`. In the home directory, Secondary-HDD and
Kingston appear last, in that order, with bright-red bold directory names.
FFmpeg, ImageMagick and mpv support previews and media playback. The
Secondary-HDD mount is declared by the SSHFS user service. Kingston is
declared in the ignored main-host `local-hardware/boot-configuration.nix`;
preserve the private hardware declarations when reinstalling. Fish skips
mount directories that do not exist.

### Screen capture and recording

Flameshot, OBS Studio, Kooha and rclone are declared in the main user's Home
Manager package list.
Use `flameshot gui` or the Fish function `flame` for screenshots,
`obs` for OBS Studio, or `kooha` for screen recording. A system tray or
portal-dependent feature may require a suitable running Wayland session.
The `flame` function skips clipboard updates when capture fails or returns no
image. Its diagnostic output helps verify that the PNG reached the clipboard.

Print opens the Flameshot region editor, Shift+Print copies all displays,
and Ctrl+Print copies the display containing the pointer. The regular Wayland
clipboard is persisted by `wl-clip-persist` during the graphical session;
`wl-copy` and `wl-paste` are available for clipboard operations and diagnostics.
The interactive copy behavior must be verified after activation.
No Google Drive remote or synchronization service is declared. Installing
rclone alone does not configure or start sync.

### Neovim and LazyVim

Neovim uses LazyVim with plugins, Tree-sitter parsers and language servers
supplied by the pinned nixpkgs input. The first launch does not need to clone
plugins. Mason and automatic plugin installation are disabled; update plugin
versions through the flake and declare additional plugins in
`modules/home/development/neovim.nix` alongside their Lua specifications in
`config/nvim/lua/plugins/`. LazyVim state and the lazy.nvim lockfile live in
the user's XDG state directory. Additional LazyVim extras require matching
Nix packages before they can be enabled.

The default theme is a customized Catppuccin Mocha. Use `:colorscheme` with
any of `catppuccin-mocha`, `tokyonight-night`, `kanagawa-dragon`,
`rose-pine-moon`, `gruvbox`, `nightfox`, `obsidian`, `aurora`, or `ember`.
Obsidian, Aurora and Ember are original palettes in `config/nvim/colors/`.
To persist a new default, edit the LazyVim colorscheme option in
`config/nvim/lua/plugins/themes.lua` and rebuild.

Edit the files under `modules/home/` and `config/hypr/`, then use
`./scripts/rebuild.sh main build` to validate the integrated configuration.
The standard NixOS activation also activates Home Manager. Existing regular
files with conflicting contents are backed up with the `.pre-home-manager`
suffix. Existing symlinks with different contents require manual review
before activation. The wallpaper is versioned under `config/wallpapers/` and
installed by
Home Manager at `~/.local/share/wallpapers/nix-wallpaper-binary-black_8k.png`
on fresh installations.

After activation, verify `systemctl status home-manager-tux.service` and the
managed links under `~/.config`. If activation fails, inspect the service
log with `journalctl -u home-manager-tux.service` and restore the previous
NixOS generation if needed. Review any Home Manager backup files before
restoring them.

## Reinstall after formatting

1. Install base NixOS using the official installer and log in to the
   installed system. Create `tux` on the main PC and `tuxserver` on the
   secondary PC, both with `sudo` access. Keep an internet connection
   available for the first build.
2. On each PC, check the Ethernet interface with `ip -br link`. The main
   PC uses `enp8s0` and the secondary PC uses `enp2s0`. The repository's
   installer checks these names before preparing the profile.
3. Clone the same revision on both PCs. To restore from GitHub, the
   published revision must contain `scripts/install.sh` and
   `tests/fresh-install.nix`. On freshly formatted drives, let the script
   generate the `local-hardware/` modules from the installed system.

   ```sh
   nix-shell -p git --run 'git clone https://github.com/Kennidyy/Personal-NixOS-Configuration.git ~/Nixos-Config && git -C ~/Nixos-Config rev-parse --short HEAD'
   cd ~/Nixos-Config
   test -x scripts/install.sh && test -f tests/fresh-install.nix
   ```

4. On the main PC, prepare the profile as `tux`.

   ```sh
   ./scripts/install.sh main
   ```

   When a new SSH identity is needed, the script creates
   `~/.ssh/id_ed25519_nixos_secondary` and its matching `.pub` file.
   To reuse an existing identity, restore the private key from your
   backup to that path with permissions set to `600` before running the
   script.
5. Transfer only `id_ed25519_nixos_secondary.pub` to the secondary PC as
   `~/main.pub`. On the secondary PC, prepare the profile as `tuxserver`
   and authorize that public key.

   ```sh
   ./scripts/install.sh secondary --public-key ~/main.pub
   ```

   To set up the secondary PC without key-based login, omit `--public-key`.
6. After both commands succeed, reboot each PC from its local console
   and [test both PCs](#test-both-pcs). The installer builds the selected
   profile and uses `sudo` to select the generation for the next boot.
   To build a profile without selecting it for boot, add `--build-only`
   to its command.

The script uses the installer-generated `hardware-configuration.nix`
and reads bootloader and LUKS settings from
`/etc/nixos/configuration.nix`. If the configuration lives elsewhere,
use `--configuration /path/to/configuration.nix` and keep the generated
hardware file in the same directory. Declare the boot settings directly
in that configuration file. Keep custom boot modules and disk recovery
credentials in your backup.

## Build and deploy

Run these commands from the main checkout after provisioning.

```sh
./scripts/rebuild.sh main build
./scripts/deploy-secondary.sh build
```

The secondary deployment script automatically captures the secondary's hardware,
boot and public-key declarations on first use, synchronizes the shared source
and secondary-specific hardware over SSH, and builds on the secondary.
The default SSH identity is `~/.ssh/id_ed25519_nixos_secondary`; override it
with `NIXOS_SECONDARY_IDENTITY` if necessary. The secondary receives a source
snapshot of this checkout, including its locked inputs, without Git history.

After successful builds, activate with:

```sh
sudo ./scripts/rebuild.sh main switch
./scripts/deploy-secondary.sh switch
```

Both scripts accept `build`, `dry-build`, `test`, `boot` and `switch`, with
an optional `--cores N` argument (0 lets Nix use all available cores).
Build is the default. The local rebuild also accepts an optional host
(`main` by default). Dry-build evaluates and reports planned work; build
creates a system closure; test activates it temporarily; boot selects it
for the next boot; switch activates it and selects it for boot.

```sh
./scripts/rebuild.sh main dry-build --cores 0
./scripts/deploy-secondary.sh build --cores 0
sudo ./scripts/rebuild.sh main switch --cores 0
```

Both activations use normal sudo authorization. The remote script requests a
TTY so the authorized operator can authenticate if required. It does not
change the sudo policy. `test` and `boot` are also supported. The legacy
`./scripts/rebuild.sh switch` still selects `main`.

Physical hardware modules must contain only hardware configuration and public
keys. Never put passwords, tokens, private keys or LUKS keyfiles in a Nix
expression or flake input: Nix store contents are readable by local users.
The original `/etc/nixos` files are preserved during migration. To roll back,
use `sudo nixos-rebuild switch --rollback` on the affected machine or select a
previous system generation at boot.

## Third monitor over Ethernet

The main PC creates a 1360x768 landscape virtual Hyprland output to the right of its
two physical displays, at logical position 4608x0 and scale 0.8. WayVNC
serves it at up to 60 FPS on loopback with input and resizing disabled.
WayVNC sends this output through a loopback-only SSH
reverse tunnel over the dedicated Ethernet link. The secondary PC runs a
fullscreen, view-only TigerVNC client in Sway on HDMI (landscape), with its laptop panel
disabled. No additional inbound firewall port is required.

After activating the updated configurations, run `rmv` in Fish on the main PC.
It starts the virtual display and SSH tunnel on the main PC, then starts the
fullscreen viewer on the secondary PC's dedicated VT (/dev/tty2). Press Super+Shift+E on
the secondary to exit the viewer.

The viewer can also be started manually on the secondary PC from its local
text console:

```bash
sudo systemctl start remote-monitor-viewer.service
```

On the main PC, `systemctl --user stop remote-monitor.service` removes the
virtual display and closes the tunnel. Start the service when the third
monitor is needed to avoid an unused virtual display.

## Secondary PC storage over Ethernet

The main PC mounts `/home/tuxserver/storage` from the secondary PC at
`~/Secondary-HDD` using SSHFS and the existing dedicated Ethernet link and SSH
key. The directory can use the available space on the secondary HDD. Files
remain on the secondary PC, and its operating system and private files retain
their existing permissions. No additional firewall ports are needed.

After activating both host configurations, the user service starts at login
and retries if the secondary PC is unavailable. Manage the mount on the main PC:

```bash
systemctl --user start secondary-storage.service
systemctl --user stop secondary-storage.service
df -h ~/Secondary-HDD
```

Close applications using the mount before stopping it. The secondary PC must
be powered on, its encrypted disk unlocked, and the Ethernet link connected.

## Testing

### Run the VM tests

Use an `x86_64` Linux system with Nix, Git, internet access, free disk
space, and access to `/dev/kvm`. The tests use QEMU with virtual disks
and can run while both PCs are in use. Run the commands below in Bash.

1. On the main PC, check hardware virtualization. The final command
   should print `KVM OK`. If the device is missing, check the PC's UEFI
   virtualization settings. If the device exists, check that your user
   has read and write access to it.

   ```bash
   uname -m
   nix --version
   df -h /nix
   test -r /dev/kvm && test -w /dev/kvm && echo 'KVM OK'
   ```

2. To test the current working tree, including edits to tracked files, make a
   temporary copy of the tracked files. Stage intended new source files
   first so the snapshot includes them. This excludes `local-hardware/`, `.git/`, and ignored
   files. If you already have a clean checkout of the revision you want
   to test, run the next commands there.

   ```bash
   cd ~/Nixos-Config
   test_checkout=$(mktemp -d)
   (
     set -o pipefail
     git ls-files -z --cached |
       LC_ALL=C sort -zu |
       tar --null -T - -cf - |
       tar -xf - -C "$test_checkout"
   ) && cd "$test_checkout"
   ```

3. Verify file integrity and run the full test suite.

   ```bash
   sha256sum --check --strict SHA256SUMS
   nix --extra-experimental-features 'nix-command flakes' flake check \
     --no-write-lock-file --print-build-logs "path:$PWD"
   ```

   A successful check exits with code `0`. The first build may download
   dependencies and take several minutes. Nix can reuse cached test
   results for the same derivation. To select only the reinstall test,
   run the command below.

   ```bash
   nix --extra-experimental-features 'nix-command flakes' build \
     --no-link --print-build-logs "path:$PWD#checks.x86_64-linux.fresh-install"
   ```

4. To rerun the reinstall test even when a result is cached, run the test
   driver in a temporary directory.

   ```bash
   driver=$(nix --extra-experimental-features 'nix-command flakes' build \
     --no-link --print-out-paths "path:$PWD#checks.x86_64-linux.fresh-install.driver")
   test_run=$(mktemp -d)
   (cd "$test_run" && "$driver/bin/nixos-test-driver" --no-interactive)
   ```

| Check | What it verifies |
| --- | --- |
| `vm-smoke` | Main profile startup, display manager startup, Hyprland configuration, and installed programs, including a headless Neovim smoke test |
| `direct-link` | Ethernet IPv4 addresses and routes, ping, key-based SSH, interface-scoped firewall rules, and SSH recovery after reboot |
| `fresh-install` | Repository clone on two VMs with fresh disks, installation of both profiles, UEFI boot into the installed generations, Ethernet routing, SSH with a restored key, and Kitty terminal support |

### GitHub Actions

After publishing the revision, open **NixOS CI** on the repository's
[Actions page](https://github.com/Kennidyy/Personal-NixOS-Configuration/actions).
The workflow runs on pushes, pull requests, and a daily schedule. If you
have write access, use **Run workflow** and select the branch to start it
manually. Open the run and check the commit and the result of the
**Build NixOS and test desktop, direct link and clean installs in VMs**
step. The job also verifies the SHA-256 manifest, checks the scripts
with ShellCheck, and scans the source and history for secrets with
Gitleaks.

### Test both PCs

Start with the read-only checks below while the Ethernet cable is
connected. Check the generation selected in step 4 before rebooting.
After reinstalling or scheduling an update for the next boot, reboot
each PC separately from its local console and repeat the checks.

1. On the main PC, check the route and local address.

   ```sh
   ip -br -4 addr show dev enp8s0
   ip route get 192.168.50.2
   ping -I enp8s0 -c 3 -W 2 192.168.50.2
   ```

   Expect `192.168.50.1/24`, `dev enp8s0 src 192.168.50.1` in the route,
   and successful ping replies.
2. On the secondary PC, check the return route, services, and terminal.

   ```sh
   ip -br -4 addr show dev enp2s0
   ip route get 192.168.50.1
   ping -I enp2s0 -c 3 -W 2 192.168.50.1
   systemctl is-active network-addresses-enp2s0.service sshd.service
   env TERM=xterm-kitty infocmp >/dev/null
   ```

   Expect `192.168.50.2/24`, `dev enp2s0 src 192.168.50.2` in the route,
   and two lines that say `active`. The Kitty check should exit with
   code `0`.
3. Check the SSH host key on the secondary PC's local console.

   ```sh
   ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
   ```

   Connect from the main PC and compare the fingerprint if SSH prompts
   you. A clean reinstall generates a new host key. If an old entry
   prevents you from connecting, verify the new fingerprint on the
   console before removing the old entry with `ssh-keygen -R 192.168.50.2`.

   ```sh
   ssh -o HostKeyAlgorithms=ssh-ed25519 -o IdentitiesOnly=yes \
     -i ~/.ssh/id_ed25519_nixos_secondary tuxserver@192.168.50.2
   ```

   After saving the host key, verify key-based login without a password
   prompt.

   ```sh
   ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o IdentitiesOnly=yes \
     -i ~/.ssh/id_ed25519_nixos_secondary tuxserver@192.168.50.2 whoami
   ```

   Expect `tuxserver`.
4. On **each PC**, compare the booted system with the selected generation
   before and after rebooting.

   ```sh
   hostname
   readlink -f /run/booted-system
   readlink -f /nix/var/nix/profiles/system
   ```

   Before rebooting, the second path shows the selected generation. If
   the paths differ, confirm that the selected generation is the one
   you intend to boot. After installing the profiles and rebooting,
   expect `nixos-main` or `nixos-secondary` and matching Nix store paths.
   Verify disk unlocking if you use LUKS, and check graphical login on
   the main PC.

If the Ethernet address is missing, check the interface name, the cable,
and the service log on the affected PC. On the secondary PC, run the
commands below.

```sh
ip -br link
sudo journalctl -b -u network-addresses-enp2s0.service -u sshd.service --no-pager -n 60
```

On the main PC, the address service is `network-addresses-enp8s0.service`.
If a new generation fails to start, select the previous generation from
the boot menu. Verify physical boot, LUKS unlocking, Wi-Fi, and GPU
operation on the PCs themselves.

## OpenBot

After activation, run `openbot` in a terminal or select **OpenBot** in
Fuzzel. The official Flake exports Linux packages for x86_64 and aarch64,
plus aarch64-darwin. On Linux its build extracts a hash-pinned release
AppImage into an FHS environment and provides the executable, desktop
entry, and icon. The wrapper uses Linux user namespaces. Upstream strips
the bundled remote-desktop runtime from this package. The pinned 0.84.0 package has a version-specific compatibility patch in
[openbot.nix](modules/home/applications/openbot.nix) for Codex Web text turns.
The patch is guarded by the upstream version and validates the expected
bundle before modification. Review it on upstream updates. Provider tools
and credentials are configured separately. OpenBot runtime data, agent
workspaces and credentials are outside the declarative package definition;
back up application data separately with appropriate protection for secrets.
No Drive backup of OpenBot is configured by this repository. The application can register its
launcher and `openbot://` URI handler in your home directory when launched.

OpenBot is source-available under the PolyForm Noncommercial License
1.0.0. Commercial use requires a separate license from the copyright
holder. See the [upstream source and license](https://github.com/nightly-labs/openbot).

## Codex ChatGPT Web

After activation, launch **Codex Web GPT** in Fuzzel or run
`codex-chatgpt-web`. The module pins the upstream Linux x86_64 release
and its SHA-256. The launcher is an unofficial browser integration.
Installing its models is a separate step in the launcher that changes
your user-level Codex configuration. See the
[upstream setup guide](https://github.com/miuuyy/codex-chatgpt-web/tree/v6.2.1#get-started).

## License

The original configuration and documentation in this repository are licensed
under the [MIT License](LICENSE). Third-party software and assets retain their
respective upstream licenses, including the OpenBot licensing terms described
above.

## SHA-256 integrity verification

From the repository root, verify the committed file checksums:

```sh
sha256sum --check --strict SHA256SUMS
```

After intentional changes, stage new files and regenerate the manifest from
an otherwise clean working tree before committing:

```sh
git ls-files -z -- ':!SHA256SUMS' | LC_ALL=C sort -z | xargs -0 sha256sum -- > SHA256SUMS
git add SHA256SUMS
```

CI checks the manifest and its coverage of tracked files. Ignored local hardware,
untracked files and the manifest itself are excluded. Regenerate after the
final source changes, including documentation, and include it in the commit. Checksums verify content integrity relative
to the manifest; they do not independently authenticate the author or revision.

## System reference

See [System Reference](SYSTEM-REFERENCE.md) for the hardware inventory,
installed applications, Krusader helpers, shared infrastructure, desktop
configuration, repository layout, and outstanding capabilities of both PCs.
