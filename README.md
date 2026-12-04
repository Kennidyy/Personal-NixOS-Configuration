# Personal NixOS Configuration

A personal, declarative NixOS desktop configuration for x86_64-linux, built
around my own computer, hardware, development workflow and desktop preferences.
It uses Nix Flakes, a pinned Nixpkgs revision, Hyprland, Fish, OpenBot and
development tools. Shared settings are versioned; filesystem identifiers and
boot settings belong to each installation.

## Disclaimer

**This repository is designed and maintained for my personal computer. Use it
at your own risk.**

Anyone who uses, modifies or deploys this configuration assumes responsibility
for reviewing it and adapting it to their own hardware and requirements.
Successful installation, hardware compatibility, system stability and data
integrity are not guaranteed. Back up important data and your existing system
configuration before making changes. The configuration is provided as is,
without warranty, under the terms of the MIT License.

## Features

- Declarative NixOS configuration with modular Nix expressions and locked Flake inputs.
- Hyprland Wayland desktop with dark GTK/Qt appearance and Bibata cursors.
- Fish shell, development tools and desktop applications.
- Machine-specific hardware and boot configuration isolated from Git.
- Automated secret scanning, shell script validation and NixOS VM integration testing.
- SHA-256 integrity verification of tracked repository files.
- Version-controlled configuration and NixOS generation rollback.

## Repository structure

| Location | Responsibility |
| --- | --- |
| `flake.nix`, `flake.lock` | Pinned inputs, physical host composition and VM test |
| `configuration.nix` | Shared module imports, Nix features and state version |
| `modules/boot.nix` | Kernel selection |
| `modules/desktop.nix` | Hyprland with UWSM, Ly, GTK/Qt themes, cursor and Bluetooth |
| `modules/networking.nix` | Hostname and NetworkManager |
| `modules/localization.nix` | Timezone, locale, XKB and console keymap |
| `modules/users.nix` | Fish, user account and group membership |
| `modules/packages.nix` | System-wide packages |
| `modules/openbot.nix` | Official OpenBot package |
| `modules/codex-chatgpt-web.nix` | Codex Web GPT desktop launcher |
| `config/hypr/hyprland.lua` | Shared Hyprland configuration |
| `local-hardware/` | Local hardware and boot modules, ignored by Git |
| `tests/vm-smoke.nix` | NixOS integration test using QEMU/KVM |
| `SHA256SUMS` | SHA-256 checksums of all other tracked files |
| `LICENSE` | MIT license for the original repository content |

## Requirements

- An existing x86_64-linux NixOS installation with Git and Nix Flakes enabled.
- A hardware and boot configuration appropriate for the target machine.
- Internet access to fetch locked dependencies when they are not cached.
- Administrative privileges to activate a system generation.
- KVM access for running the VM integration test locally.

## Deploy on an installed NixOS machine

Clone this repository and run the following commands from its root. On a
fresh checkout, the physical host is deliberately unavailable until local
hardware is supplied. Enable `nix-command` and `flakes` on the existing
NixOS system if necessary.

```sh
./scripts/setup-hardware.sh
./scripts/rebuild.sh build
sudo ./scripts/rebuild.sh switch
```

`setup-hardware.sh` copies `/etc/nixos/hardware-configuration.nix` into
`local-hardware/` and, on UEFI machines, copies the systemd-boot template.
It refuses to overwrite an existing local configuration. To specify both
files explicitly (for example, on a BIOS machine or with custom encryption):

```sh
./scripts/setup-hardware.sh /path/to/hardware-configuration.nix /path/to/boot-configuration.nix
```

If the generated hardware file is missing, use
`sudo nixos-generate-config --show-hardware-config` on the target machine
and save its output to a file, then pass that file to the script.

Review **both** local modules before activation. In particular, preserve the
existing bootloader, encrypted root/swap mappings, filesystem mount options,
and any custom kernel modules. The UEFI template assumes systemd-boot and
an EFI system partition; it does not partition disks, configure encryption,
or migrate an existing bootloader. A legacy BIOS installation requires its
own boot module. On an existing system, preserve its original
`system.stateVersion` rather than treating it as a package version; adjust
the shared setting as appropriate for that installation. Review the user
account in `modules/users.nix` and set any required login password locally
with `passwd` after activation.

The rebuild wrapper passes the ignored directory as an explicit non-flake
input and prevents it from modifying the public lockfile. Direct equivalent:

```sh
sudo nixos-rebuild switch --flake .#nixos \
  --override-input hardware "path:$PWD/local-hardware" --no-write-lock-file
```

Back up local hardware separately. Only hardware/boot configuration belongs
in that directory. Never place passwords, tokens, private keys or LUKS
keyfiles in a Nix module or flake input: Nix store contents are readable by
other local users. Keep secrets in an appropriate external secret store.

The desktop module installs Bibata and declares GTK and Qt appearance. On a
fresh installation, user tmpfiles links the Hyprland configuration through
`/etc/xdg/hypr`; an existing checkout may link directly to the versioned
file. Monitor layout can be adapted to the target machine in that file.

## Updates and verification

Keep `flake.nix` and `flake.lock` together. OpenBot has its own upstream
Nixpkgs pin. Add Nixpkgs packages to `modules/packages.nix`; import new shared
modules from `configuration.nix`. Stage new files before Flake evaluation
because Git-backed flakes only include tracked paths.

```sh
nix flake update
nix flake update openbot
nix flake check --no-write-lock-file --print-build-logs
./scripts/rebuild.sh build
```

GitHub Actions runs on every push, pull request, daily at 06:00 UTC, and
manual dispatch. It scans the full Git history and checkout with Gitleaks,
checks scripts with ShellCheck, and builds the NixOS configuration as a
QEMU/KVM VM using the same shared modules. The test checks system startup,
Ly, NetworkManager, Hyprland configuration, the user shell, cursor assets
and installed executables. It does not validate physical disks, GPU drivers,
UEFI firmware or graphical application interaction. A physical rebuild
remains necessary to validate a specific machine's hardware settings.

The VM test boots an isolated NixOS guest and exercises system services and
installed programs. It provides runtime coverage beyond successful Nix
evaluation or compilation. It cannot establish compatibility with the
physical computer's GPU, firmware, storage layout or display setup.

Run the same VM check locally (requires KVM access):

```sh
nix build --no-link --print-build-logs .#checks.x86_64-linux.vm-smoke
```

The repository ignores common secret file types and the local hardware
input. Ignoring files does not remove previously committed data from Git
history or make arbitrary Nix expressions safe to publish. Review staged
changes before committing.

## SHA-256 integrity verification

From the repository root, verify the recorded checksums:

```sh
sha256sum --check --strict SHA256SUMS
```

After intentionally changing tracked files, stage any new files and regenerate
the manifest before committing. Run this on a working tree containing only
the changes intended for the commit:

```sh
git ls-files -z -- ':!SHA256SUMS' | LC_ALL=C sort -z | xargs -0 sha256sum -- > SHA256SUMS
git add SHA256SUMS
```

CI verifies both the checksums and the manifest's coverage of tracked files.
The manifest excludes itself and ignored local hardware configuration. A
checksum detects changes relative to the recorded digest; it does not
authenticate the author or protect against an attacker who can also replace
the manifest. Verify the repository revision through a trusted source.

## Rollback

```sh
sudo nixos-rebuild switch --rollback
```

You can also select a previous generation in the boot menu. Keep a separate
backup of the original `/etc/nixos` files when migrating an existing system.

## OpenBot

After activation, run `openbot` in a terminal or select **OpenBot** in
Fuzzel. The official Flake exports Linux packages for x86_64 and aarch64,
plus aarch64-darwin. On Linux its build extracts a hash-pinned release
AppImage into an FHS environment and provides the executable, desktop
entry, and icon. The wrapper uses Linux user namespaces. Upstream strips
the bundled remote-desktop runtime from this package. Provider tools and
credentials are configured separately. The application can register its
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
# Personal-NixOS-Configuration
