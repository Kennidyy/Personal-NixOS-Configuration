# System Reference

Repository and main PC profile inspected on December 7, 2026. The secondary
PC hardware inventory is retained from December 4, 2026; its current runtime
state has not been rechecked. Package versions are a point-in-time snapshot.
Declarative settings, observed installed packages and unverified runtime
capabilities are identified separately.

## Contents

- [Operating systems and hardware](#1-operating-systems-and-hardware)
- [Main PC installed applications](#2-main-pc-installed-applications)
  - [Development](#development)
  - [Desktop and graphical interface](#desktop-and-graphical-interface)
  - [Browsing and files](#browsing-and-files)
  - [Audio and Bluetooth](#audio-and-bluetooth)
  - [Capture and cloud utilities](#capture-and-cloud-utilities)
- [Krusader auxiliary packages](#3-krusader-auxiliary-packages)
  - [Compression and extraction](#compression-and-extraction)
- [Shared infrastructure](#4-shared-infrastructure)
- [Hyprland configuration](#5-hyprland-configuration)
- [Declarative repository](#6-declarative-repository)
- [Outstanding software and capabilities](#7-outstanding-software-and-capabilities)
- [Known inconsistencies](#8-known-inconsistencies)
- [Overall status](#9-overall-status)
  - [Refreshing the inventory](#refreshing-the-inventory)

## 1. Operating systems and hardware

| Component | Main PC | Secondary PC |
| --- | --- | --- |
| Distribution | NixOS 26.11 (Zokor) | NixOS 26.11 (Zokor) |
| Kernel | Linux 7.3.7 | Linux 7.3.7 |
| Architecture | x86_64 | x86_64 |
| User | tux | tuxserver |
| Processor | Intel Core i5-10300H | Intel Celeron 1007U |
| RAM | 32 GB | 8 GB |
| Swap | 34 GB | 8.8 GB |
| Shell | Fish | Fish (declared) |
| Graphical interface | Hyprland / UWSM / Ly | Console with on-demand Sway/TigerVNC viewer (declared) |
| Encryption | LUKS | LUKS |
| Dedicated Ethernet | 192.168.50.1/24 (enp8s0) | 192.168.50.2/24 (enp2s0) |
| SSH | Enabled declaratively | Enabled declaratively |

## 2. Main PC installed applications

### Development

| Application | Version | Purpose |
| --- | --- | --- |
| Zed | 1.30.2 | Code editor |
| Delta | 0.31.2 | Zed Industries graphical editor from the locked delta-nix input |
| Neovim | 0.12.6 | Terminal editor with LazyVim, Nix-managed plugins and custom themes |
| Git | 2.56.1 | Version control |
| Codex | 0.171.0 | Coding agent |
| OpenBot | 0.84.0 | Automation and agents |
| Codex ChatGPT Web | 6.2.1 | Codex interface |
| Nano | 9.3 (previous inventory) | Terminal editor |

Zed declares 22 extensions and Nix-managed language servers and formatters
(including Prettier, nixfmt and nixd). Neovim declares its own plugin,
Tree-sitter and language-server dependencies. Delta is installed as an
application; no Git pager integration is declared. Git identity remains local.

### Desktop and graphical interface

| Component | Version | Purpose |
| --- | --- | --- |
| Hyprland | 0.57.2 | Wayland compositor |
| Ly | 1.5.0 | Login manager |
| UWSM | 0.27.2 | Graphical session management |
| Kitty | 0.51.1 | Terminal |
| Waybar | 0.16.0 | Status bar |
| Fuzzel | 1.15.0 | Application launcher |
| Mako | 1.11.0 | Notifications |
| Hyprpaper | 0.8.5 | Wallpaper |
| Hyprpolkitagent | 0.2.0 | Graphical authentication |
| XWayland | 24.1.15 | X11 compatibility |
| WL-Clipboard | 2.3.0 | Clipboard |
| wl-clip-persist | — | Regular clipboard persistence during the graphical session |
| brightnessctl | — | Brightness controls |
| playerctl | — | Media controls |
| Adwaita | — | XCursor theme declared in Home Manager and Hyprland |
| Adwaita Qt | 1.4.2 | Dark Qt theme |
| Dconf | 51.0 | Graphical preferences |
| QGnomePlatform | 0.8.4 (previous inventory) | Qt visual integration |
| Fish | 4.9.3 | Login shell |
| Starship | 1.27.0 | Segmented prompt |
| eza | 0.23.5 | Directory listing |
| fzf | 0.75.0 | Fuzzy selection |
| zoxide | 0.10.0 | Directory navigation |
| Atuin | 18.24.8 | Local command history, auto-sync disabled |
| Btop | 1.4.8 | System monitoring |

### Browsing and files

| Application | Version |
| --- | --- |
| Brave | 1.100.59 |
| Krusader | 2.9.0 (dark wrapper; version from previous inventory) |
| Ranger | 1.9.4-unstable-2026-09-09 |
| FFmpeg | 9.0.2 |
| ImageMagick | 7.1.2-36 |
| mpv | 0.42.0 |

Ranger provides Kitty image previews and custom mount sorting and coloring.
Fish's mount-aware ll function mirrors the placement of Secondary-HDD and
Kingston at the bottom of the home listing. Secondary-HDD is mounted
by the SSHFS user service. Kingston is declared in the ignored main-host
`local-hardware/boot-configuration.nix` and was observed mounted on December 7.
Thunar was in the earlier inventory
but is not declared in the current profile.

### Audio and Bluetooth

| Component | Version |
| --- | --- |
| PipeWire | 1.6.11 |
| WirePlumber | 0.5.19 |
| RTKit | 0.14 |
| Speech Dispatcher | 0.12.1 |
| BlueZ | 5.87 |
| Blueman | 2.4.6 |

### Capture and cloud utilities

The following applications are now declared in the main Home Manager profile.
Versions below are from the previously observed personal Nix profile; actual
managed versions follow the locked nixpkgs input.

| Application | Version | Purpose |
| --- | --- | --- |
| Flameshot | 15.0.0 | Screenshot capture and annotation |
| OBS Studio | 32.2.2 | Screen recording and streaming |
| Kooha | 2.3.1 | Screen recording |
| rclone | 1.76.0 | Cloud storage transfers and mounts |

No rclone remote, Google Drive synchronization job, or OpenBot backup
service is defined in the repository. Account authorization, chosen folders
and sync state have not been verified.

## 3. Krusader auxiliary packages

Declared in [modules/home/packages.nix](modules/home/packages.nix).
The selected main system generation contains the Home Manager user profile
with the Krusader wrapper and KDiff3; individual helper runtime behavior was
not tested during this documentation review.

| Package | Purpose |
| --- | --- |
| KDiff3 | File comparison |
| Kompare | Diff visualization |
| KRename | Batch renaming |
| Kate | Text editor |
| Konsole | Integrated terminal |
| Ark | Archive management |
| KGet | Download manager |
| KMail | Email client |
| KIO Extras | File protocols and integration |
| KIO Fuse | Remote filesystem mounting |
| KDE CLI Tools | KDE utilities |
| KDESu | Administrative authentication |
| PLocate | Indexed file search |
| Hashdeep | Integrity verification |
| CFV | Checksum verification |
| RHash | Hash calculation |

### Compression and extraction

| Package | Formats |
| --- | --- |
| P7Zip | 7z |
| ARJ | arj |
| RAR | rar |
| UnRAR (provided by RAR) | rar |
| ZIP | zip |
| UnZIP | zip |
| LHA | lha, lzh |
| GNU Tar | tar |
| Gzip | gz |
| Bzip2 | bz2 |
| XZ | xz, lzma |
| Zstandard | zst |
| CPIO | cpio |
| DPKG | deb |
| RPM | rpm |
| Libarchive | Multiple formats |

PLocate indexing is configured declaratively. RAR and LHA are explicitly
allowed by the unfree package predicate. The legacy unace and unarj helpers
are unavailable in the pinned Nixpkgs revision.

## 4. Shared infrastructure

| Category | Components |
| --- | --- |
| Package management | Nix, Flakes |
| Services | Systemd, D-Bus Broker |
| Networking | NetworkManager, IPRoute2, IPUtils |
| Security | OpenSSH, IPTables, Polkit, Sudo, PAM |
| Wi-Fi | WPA Supplicant |
| DNS | BIND Host, OpenResolv |
| File transfer | Rsync, SCP, SFTP, cURL |
| Storage | Btrfs Tools, LVM2, Cryptsetup, Bcache Tools, Mtools, Dosfstools |
| Filesystems | ACL, Attr, FUSE |
| Diagnostics | Strace, Procps, Kmod |
| GNU utilities | Coreutils, Findutils, Grep, Sed, Gawk, Diffutils |
| Shells and languages | Bash, Perl, Fish (declared for both hosts) |
| Documentation | Man-db, Texinfo, NixOS Manual |
| Administration | Nixos-rebuild, Nixos-install, Nixos-generate-config |

The secondary host additionally declares Btop, Git, Rsync, Kitty terminfo,
Sway and the remote-monitor viewer. The main host declares coreutils and
PLocate at system scope; most desktop and development applications are
managed per user through Home Manager. Main permits only the explicitly
listed unfree archivers (RAR and LHA), while secondary allows unfree
packages generally.

## 5. Hyprland configuration

See [config/hypr/hyprland.lua](config/hypr/hyprland.lua).
The configuration is deployed to the main user by Home Manager; see
[README.md](README.md#home-manager) for migration and activation details.

| Setting | Value |
| --- | --- |
| Internal display | 1920×1080 @ 60 Hz |
| HDMI display | 1920×1080 @ 74.97 Hz |
| Physical display scales | eDP-1: 1; HDMI-A-1: 5/6 (83.33%) |
| Physical display positions | eDP-1 at 0x0; HDMI-A-1 at 1920x-216 (bottom-aligned) |
| Remote output | REMOTE-1, 1360×768 @ 60 Hz, scale 0.8, position 4224x0 |
| Gaps / border width | 0 / 0 |
| Window layout | Dwindle |
| Animations | Enabled |
| Blur | Enabled |
| Shadows | Enabled |
| Corner radius | 10 px |
| Theme | Dark |
| Cursor | Adwaita; size 24 in Home Manager, Dconf and Hyprland |
| Cursor rendering | Hyprcursor disabled; software cursor requested |
| Keyboard | US International |
| Workspace shortcuts | Super+1–0; Super+Shift+1–0 moves windows |
| Special workspace | Super+S toggles; Super+Shift+S moves windows |
| Terminal / file manager | Super+Q: Kitty; Super+E: Krusader |
| Application launcher binding | Super+R: Fuzzel |
| Screenshot bindings | Print: Flameshot editor; Shift+Print: all displays; Ctrl+Print: display containing the pointer |
| Clipboard persistence | wl-clip-persist, regular clipboard, graphical-session.target |

Fuzzel, Waybar and Mako are declared by Home Manager. Hyprpaper loads the
versioned black Nix wallpaper with cover fitting. The remote monitor uses
WayVNC with input and resizing disabled, and a loopback-only SSH reverse
tunnel. The secondary viewer uses HDMI in landscape mode, with LVDS-1
disabled, and runs on tty2 when started as a service.

## 6. Declarative repository

Both machines share a single Flake with host-specific profiles, common
modules, deployment scripts and integration tests. Machine-specific hardware
and access configuration are kept in the ignored local-hardware directory.

```text
Nixos-Config/
├── .github/
│   └── workflows/
│       └── ci.yml
├── config/
│   ├── hypr/
│   │   ├── hyprland.lua
│   │   └── hyprpaper.conf
│   ├── nvim/
│   │   ├── colors/
│   │   │   ├── aurora.lua
│   │   │   ├── ember.lua
│   │   │   └── obsidian.lua
│   │   └── lua/
│   │       └── plugins/
│   │           ├── core.lua
│   │           └── themes.lua
│   ├── ranger/
│   │   ├── colorschemes/
│   │   │   └── pinned_mounts.py
│   │   └── plugins/
│   │       └── pinned_mounts.py
│   └── wallpapers/
│       └── nix-wallpaper-binary-black_8k.png
├── hardware/
│   ├── README.md
│   └── uefi-boot.nix
├── hosts/
│   ├── main/
│   │   ├── default.nix
│   │   └── network.nix
│   └── secondary/
│       └── default.nix
├── modules/
│   ├── home/
│   │   ├── appearance/
│   │   │   ├── cursor.nix
│   │   │   ├── fonts.nix
│   │   │   └── themes.nix
│   │   ├── applications/
│   │   │   ├── codex-chatgpt-web.nix
│   │   │   └── openbot.nix
│   │   ├── desktop/
│   │   │   ├── fuzzel.nix
│   │   │   ├── hyprland.nix
│   │   │   ├── hyprpaper.nix
│   │   │   ├── mako.nix
│   │   │   └── waybar.nix
│   │   ├── development/
│   │   │   ├── delta.nix
│   │   │   ├── git.nix
│   │   │   ├── neovim.nix
│   │   │   └── zed.nix
│   │   ├── services/
│   │   │   ├── remote-monitor.nix
│   │   │   └── secondary-storage.nix
│   │   ├── shell/
│   │   │   ├── fish.nix
│   │   │   └── starship.nix
│   │   ├── terminal/
│   │   │   ├── kitty.nix
│   │   │   └── ranger.nix
│   │   ├── default.nix
│   │   └── packages.nix
│   ├── boot.nix
│   ├── common.nix
│   ├── desktop.nix
│   ├── krusader-dark.nix
│   ├── localization.nix
│   ├── networking.nix
│   ├── packages.nix
│   ├── remote-monitor-viewer.nix
│   └── users.nix
├── scripts/
│   ├── bootstrap-secondary.sh
│   ├── deploy-secondary.sh
│   ├── install.sh
│   ├── rebuild.sh
│   ├── setup-hardware.sh
│   └── start-remote-monitor.sh
├── tests/
│   ├── direct-link.nix
│   ├── fresh-install.nix
│   ├── neovim-smoke.lua
│   └── vm-smoke.nix
├── .gitignore
├── AGENTS.md
├── LICENSE
├── README.md
├── SHA256SUMS
├── SYSTEM-REFERENCE.md
├── configuration.nix
├── flake.lock
├── flake.nix
└── local-hardware/ (local, ignored)
```

The Flake pins nixpkgs (nixos-26.11), Home Manager (release-26.11), OpenBot,
Delta and the public local hardware input. Home Manager and Delta follow the
main nixpkgs input; OpenBot retains its own nixpkgs input. Physical host
outputs are exposed only when the corresponding local hardware files are
present. Public outputs include the Krusader wrapper, remote viewer and
three VM checks.

## 7. Outstanding software and capabilities

The absence observations below originate from the December 4 inventory
unless otherwise specified. They are not a fresh PATH audit. Project-specific
Nix shells and editor dependencies may provide additional tools; a package
in an editor closure is not necessarily available as a global command.

| Component | Status at inspection |
| --- | --- |
| Node.js | Absent from PATH |
| Bun | Absent from PATH |
| Python 3 | Absent from PATH |
| Java/JDK | Absent from PATH |
| Docker | Absent from PATH |
| Podman | Absent from PATH |
| GitHub CLI | Absent from PATH |
| Btop | Installed in main Home Manager profile; declared on secondary |
| Fastfetch | Absent from PATH |
| KVM | Available |
| QEMU | Absent from PATH |
| Virt-Manager | Absent from PATH |
| Libvirt CLI | Absent from PATH |
| Samba | Absent |
| Syncthing | Absent |
| WayVNC | Declared in the main user service; managed unit link observed, runtime operation unverified |
| TigerVNC | Declared by the secondary host's remote-monitor viewer; runtime activation not verified |
| Sunshine | Absent |
| Moonlight | Absent |
| Proprietary NVIDIA driver | Not in use |
| Nouveau driver | In use |
| Third virtual monitor | Declaratively configured; service is started on demand and runtime status was not verified |

## 8. Known inconsistencies

| Issue | Affected feature |
| --- | --- |
| Clipboard persistence and Flameshot copy require runtime verification after activation | Screenshot copying |
| Kingston relies on private machine-specific declarations | Preserve local hardware files for reinstall |
| Google Drive synchronization is not configured declaratively | Cloud synchronization |

Krusader now replaces the former Dolphin shortcut. The active user's
Hyprland Lua link matches the repository at inspection time. These are
configuration observations; the graphical shortcuts themselves were not
exercised.

## 9. Overall status

| Indicator | Result at inspection |
| --- | --- |
| Main system release | 26.11.20261203.dd3cfca (Zokor) |
| Main generation | System profile generation 45 selected on December 7 |
| Main Home Manager | Managed Git, Hyprland, Ranger and service links observed; user package profile present |
| Main booted generation | Older than the selected/current system; reboot into the new generation not verified |
| Secondary runtime | Last physical inventory December 4; current generation not verified |
| Dedicated Ethernet and SSH | Working in the December 4 inventory; not retested |
| Remote display / SSHFS | Declared; end-to-end operation not retested |
| GitHub Actions | Configured; current run result not inspected |
| Integration tests | Desktop smoke test covers the new packages and clipboard service; VM execution pending |

Package availability was checked through the selected main system's user
environment and personal Nix profile. This does not establish that every
application launches or that every service is active. The older package
counts have been removed because they no longer describe the current
generation.

### Refreshing the inventory

Run these commands on each host to inspect the current state:

```sh
nixos-version
uname -r
getent passwd "$(id -un)"
readlink -f /run/current-system
readlink -f /run/booted-system
nix-store -q --references /run/current-system/sw
nix-store -q --references /etc/profiles/per-user/"$(id -un)"  # main Home Manager profile
nix profile list  # personal packages, separate from Home Manager
systemctl status home-manager-tux.service  # main only
systemctl --user status secondary-storage.service remote-monitor.service  # main only
systemctl list-units --type=service --state=running
ip -br address
```

See the [README](README.md) for deployment, rebuilding and integration tests.
