# Personal NixOS Configuration

A personal NixOS configuration designed for my own computers, hardware,
development workflow and desktop preferences.

## Disclaimer

**Use this repository at your own risk.** It is maintained for my personal
machines. Anyone using or adapting it is responsible for reviewing the
configuration, preserving their hardware and boot settings, and backing up
important data. Hardware compatibility, system stability and data integrity
are not guaranteed. See the MIT License for warranty and liability terms.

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
| Desktop | Hyprland / UWSM / Ly | Existing headless configuration |

## Layout

- `hosts/main/`: desktop, development tools and main network settings.
- `hosts/secondary/`: secondary system, user, network and Kitty terminfo.
- `modules/common.nix`: shared kernel, locale, networking and Nix features.
- `modules/networking.nix`: static Ethernet and interface-scoped SSH firewall.
- `local-hardware/`: existing main hardware and boot modules.
- `local-hardware/secondary/`: captured secondary hardware, boot and public SSH authorization.
- `scripts/`: host-aware builds and remote deployment.
- `tests/`: desktop smoke and two-machine network integration tests.

Both machines use NetworkManager for Wi-Fi. The dedicated Ethernet interface
is managed by the NixOS static-address service, enabled at boot and during
activation, with no default gateway. SSH is enabled only on the dedicated
interface's firewall. Root SSH login is disabled. Existing login passwords
are preserved and the secondary's authorized public keys are imported during
bootstrap. Hardware identifiers are ignored by Git and the private key stays
in `~/.ssh`, outside the repository and Nix store.

## Build and deploy

Run these commands from the main checkout. The existing main hardware files
are reused; on a fresh main installation, `scripts/setup-hardware.sh` copies
the generated hardware file and UEFI boot template (or explicit boot module).
Preserve the original filesystem, bootloader and LUKS settings.

```sh
./scripts/rebuild.sh main build
./scripts/deploy-secondary.sh build
```

The secondary deployment script automatically captures the existing hardware,
boot and public-key configuration on first use, synchronizes the shared source
and secondary-specific hardware over SSH, and builds on the secondary.
The default SSH identity is `~/.ssh/id_ed25519_nixos_secondary`; override it
with `NIXOS_SECONDARY_IDENTITY` if necessary. The secondary receives a source
snapshot of this checkout, including its locked inputs, without Git history.

After successful builds, activate with:

```sh
sudo ./scripts/rebuild.sh main switch
./scripts/deploy-secondary.sh switch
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

## Verification and CI

GitHub Actions runs on push, pull request, daily and manual dispatch. It
scans Git history and source with Gitleaks, checks scripts with ShellCheck,
and runs both real NixOS QEMU/KVM tests using the pinned inputs.

```sh
nix flake check --no-write-lock-file --print-build-logs
```

For local uncommitted source changes, run the same checks using
`nix flake check --no-write-lock-file --print-build-logs path:$PWD`.
The desktop test verifies system startup, the display manager, NetworkManager,
Hyprland configuration, user shell, cursor assets and installed programs.
The network test boots two VMs using the production network settings and
interface names. It verifies static IPv4, route selection, automatic service
startup, bidirectional ping and SSH key login, Kitty terminal support,
firewall isolation from a second network, and SSH recovery after reboot.
The tests use public Nixpkgs test-only SSH keys in isolated VMs.
Physical hardware builds are separate from the VM checks and do not replace
validation of physical boot, disks, GPU, cable and Wi-Fi connectivity.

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

CI checks the manifest and its coverage of tracked files. Ignored local hardware
and the manifest itself are excluded. Checksums verify content integrity relative
to the manifest; they do not independently authenticate the author or revision.

## System reference

See [System Reference](SYSTEM-REFERENCE.md) for the hardware inventory,
installed applications, Krusader helpers, shared infrastructure, desktop
configuration, repository layout, and outstanding capabilities of both PCs.
