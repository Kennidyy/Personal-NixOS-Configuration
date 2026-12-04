# NixOS configuration for `nixos`

`flake.nix` composes the `nixos` host for `x86_64-linux` and passes the
OpenBot input to its module. `configuration.nix` imports the modules and sets
`system.stateVersion` and Nix experimental features. The generated
`hardware-configuration.nix` defines filesystems, the root LUKS mapping, swap,
and hardware settings.

| Module | Responsibility |
| --- | --- |
| `boot.nix` | systemd-boot, EFI, latest kernel within the pinned release, and swap LUKS mapping |
| `desktop.nix` | Hyprland with UWSM, Ly, Bluetooth, and Blueman |
| `networking.nix` | Hostname and NetworkManager |
| `localization.nix` | Timezone, locale, XKB, and console keymap |
| `users.nix` | Fish, the `tux` account, and group membership |
| `packages.nix` | System-wide Nixpkgs packages |
| `openbot.nix` | Official OpenBot package |
| `codex-chatgpt-web.nix` | Codex Web GPT desktop launcher |

## Inputs and updates

Keep `flake.nix` and `flake.lock` together. The host uses the
`nixos-26.11` branch, initially locked to the running system's Nixpkgs
revision. OpenBot uses its own upstream Nixpkgs pin and its own allowance
for the OpenBot package. Edit the lock in a writable checkout and review
the diff before deploying it. In a Git checkout, add new modules to the
index so Flake evaluation can see them.

```sh
nix flake update         # Update all inputs
nix flake update openbot # Update OpenBot and its dependencies
nix flake check
nixos-rebuild build --flake .#nixos
```

Add Nixpkgs packages to `modules/packages.nix`. To add a module, place it
under `modules/` and import it in `configuration.nix`.

## Deploy, build, activate, and roll back

The repository is the source of truth. Build and activate directly from it:

```sh
cd ~/Nixos-Config
nixos-rebuild build --flake .#nixos
sudo nixos-rebuild switch --flake .#nixos
```

The desktop module installs the Bibata cursor package and declares the cursor
settings. The versioned Hyprland Lua file is in `config/hypr/hyprland.lua`.
On a new installation, user tmpfiles links it through `/etc/xdg/hypr`.
For the existing checkout, the user configuration links directly to the
repository so edits can be reviewed and committed.

The second command activates the built configuration. To return to the
previous system profile generation, use:

```sh
sudo nixos-rebuild switch --rollback
```

You can also select a previous generation in the systemd-boot menu.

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

## Recover the original files

The latest pre-deployment backup, including Git and the Nix experimental
features, is at `/home/tux/nixos-config-backup-ameOIvRB/nixos`. The first
snapshot is at `/home/tux/nixos-config-backup-XrsFSOr9/nixos`. If you deployed this Flake,
move the migrated directory aside and restore both original Nix files.
This restores configuration files without changing the active generation.

```sh
saved=$(sudo mktemp -d /etc/nixos-migrated-XXXXXXXX) &&
  sudo mv -- /etc/nixos "$saved/" &&
  sudo install -d -m 0755 /etc/nixos &&
  sudo install -m 0644 /home/tux/nixos-config-backup-ameOIvRB/nixos/{configuration,hardware-configuration}.nix /etc/nixos/
```
