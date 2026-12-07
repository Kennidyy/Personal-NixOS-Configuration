# System Reference

Inventory based on the physical systems and repository inspected on December 4,
2026. Versions and runtime status are a snapshot, not a continuously updated
package manifest. Declarative changes awaiting activation are identified below.

## Contents

- [Operating systems and hardware](#1-operating-systems-and-hardware)
- [Main PC installed applications](#2-main-pc-installed-applications)
  - [Development](#development)
  - [Desktop and graphical interface](#desktop-and-graphical-interface)
  - [Browsing and files](#browsing-and-files)
  - [Audio and Bluetooth](#audio-and-bluetooth)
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
| Shell | Fish | Fish (declared; Bash until activation) |
| Graphical interface | Hyprland | Headless |
| Encryption | LUKS | LUKS |
| Dedicated Ethernet | 192.168.50.1/24 (enp8s0) | 192.168.50.2/24 (enp2s0) |
| SSH | Active | Active |

## 2. Main PC installed applications

### Development

| Application | Version | Purpose |
| --- | --- | --- |
| Zed | 1.30.2 | Code editor |
| Delta | 0.31.2 | Code editor |
| Neovim | 0.12.6 | Terminal editor with LazyVim, Nix-managed plugins and custom themes |
| Git | 2.56.1 | Version control |
| Codex | 0.171.0 | Coding agent |
| OpenBot | 0.84.0 | Automation and agents |
| Codex ChatGPT Web | 6.2.1 | Codex interface |
| Nano | 9.3 | Terminal editor |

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
| Bibata Cursors | 2.0.7 | Cursor theme |
| Adwaita Qt | 1.4.2 | Dark Qt theme |
| Dconf | 51.0 | Graphical preferences |
| QGnomePlatform | 0.8.4 | Qt visual integration |

### Browsing and files

| Application | Version |
| --- | --- |
| Brave | 1.100.59 |
| Krusader | 2.9.0 |
| Thunar | 4.20.10 |

### Audio and Bluetooth

| Component | Version |
| --- | --- |
| PipeWire | 1.6.11 |
| WirePlumber | 0.5.19 |
| RTKit | 0.14 |
| Speech Dispatcher | 0.12.1 |
| BlueZ | 5.87 |
| Blueman | 2.4.6 |

## 3. Krusader auxiliary packages

Declared in [modules/home/packages.nix](modules/home/packages.nix) and successfully
built. The new main generation had not been activated at inspection time.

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
| Shells and languages | Bash, Perl, Fish (secondary pending activation) |
| Documentation | Man-db, Texinfo, NixOS Manual |
| Administration | Nixos-rebuild, Nixos-install, Nixos-generate-config |

## 5. Hyprland configuration

See [config/hypr/hyprland.lua](config/hypr/hyprland.lua).
The configuration is deployed to the main user by Home Manager; see
[README.md](README.md#home-manager) for migration and activation details.

| Setting | Value |
| --- | --- |
| Internal display | 1920×1080 @ 60 Hz |
| HDMI display | 1920×1080 @ 74.97 Hz |
| Scale | 83.33% |
| Window layout | Dwindle |
| Animations | Enabled |
| Blur | Enabled |
| Shadows | Enabled |
| Corner radius | 10 px |
| Theme | Dark |
| Cursor | Bibata Original Classic |
| Keyboard | US International |
| Workspace shortcuts | 10 |

## 6. Declarative repository

Both machines share a single Flake with host-specific profiles, common
modules, deployment scripts and integration tests. Machine-specific hardware
and access configuration are kept in the ignored local-hardware directory.

```text
Nixos-Config/
├── .github/
│   └── workflows/
│       └── ci.yml
├── .gitignore
├── config/
│   └── hypr/
│       └── hyprland.lua
├── flake.nix
├── flake.lock
├── configuration.nix
├── hardware/
│   ├── README.md
│   └── uefi-boot.nix
├── hosts/
│   ├── main/
│   │   ├── default.nix
│   │   └── network.nix
│   └── secondary/
│       └── default.nix
├── local-hardware/              # Generated locally and ignored by Git
├── modules/
│   ├── boot.nix
│   ├── common.nix
│   ├── desktop.nix
│   ├── krusader-dark.nix
│   ├── localization.nix
│   ├── networking.nix
│   ├── packages.nix
│   ├── home/                     # Main user modules
│   │   └── applications/        # OpenBot and Codex desktop launcher
│   ├── remote-monitor-viewer.nix
│   └── users.nix
├── scripts/
│   ├── bootstrap-secondary.sh
│   ├── deploy-secondary.sh
│   ├── install.sh
│   ├── rebuild.sh
│   └── setup-hardware.sh
├── tests/
│   ├── direct-link.nix
│   ├── fresh-install.nix
│   └── vm-smoke.nix
├── AGENTS.md
├── LICENSE
├── README.md
├── SHA256SUMS
└── SYSTEM-REFERENCE.md
```

## 7. Outstanding software and capabilities

The following tools or capabilities were missing from the inspected system
profiles or executable search path. The inventory does not rule out
temporary Nix shells or project-specific development environments.

| Component | Status at inspection |
| --- | --- |
| Node.js | Absent from PATH |
| Bun | Absent from PATH |
| Python 3 | Absent from PATH |
| Java/JDK | Absent from PATH |
| Docker | Absent from PATH |
| Podman | Absent from PATH |
| GitHub CLI | Absent from PATH |
| Btop | Absent from PATH |
| Fastfetch | Absent from PATH |
| KVM | Available |
| QEMU | Absent from PATH |
| Virt-Manager | Absent from PATH |
| Libvirt CLI | Absent from PATH |
| Samba | Absent |
| Syncthing | Absent |
| WayVNC | Declared by the main host's remote-monitor service; runtime activation not verified |
| TigerVNC | Declared by the secondary host's remote-monitor viewer; runtime activation not verified |
| Sunshine | Absent |
| Moonlight | Absent |
| Proprietary NVIDIA driver | Not in use |
| Nouveau driver | In use |
| Third virtual monitor | Declaratively configured; service is started on demand and runtime status was not verified |

## 8. Known inconsistencies

The Hyprland configuration references four commands missing from the active
system profile.

| Missing command | Affected feature |
| --- | --- |
| Dolphin | Super + E shortcut |
| Hyprlauncher | Super + R shortcut |
| Brightnessctl | Brightness keys |
| Playerctl | Media keys |

Bibata Cursors is also installed in the personal Nix profile, duplicating
the declarative system package.

## 9. Overall status

| Indicator | Result at inspection |
| --- | --- |
| Package outputs in active main profile | 199 |
| Package outputs in built main profile | 228 |
| Dedicated Ethernet connection | Working |
| SSH access to secondary | Working |
| Declarative configuration | Present |
| GitHub Actions | Configured |
| Integration tests | Present |
| Tests executed during original inventory | No |
| Krusader helpers | Awaiting activation |
| Secondary Fish login shell | Declared, awaiting activation |

Package counts include separate documentation and executable outputs.
Transitive Nix Store dependencies are excluded. The development environment
and virtualization tools remain the main capabilities absent from the
inspected profiles. The repository also contains declarative configurations
for secondary storage over SSHFS and a third monitor over Ethernet. Their
runtime operation depends on activating the relevant host generations and was
not verified by this inventory.

### Refreshing the inventory

Run these commands on each host to inspect the current state:

```sh
nixos-version
uname -r
getent passwd "$(id -un)"
nix-store -q --references /run/current-system/sw
nix profile list
systemctl list-units --type=service --state=running
ip -br address
```

See the [README](README.md) for deployment, rebuilding and integration tests.
