#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
usage() {
  echo "Usage: $0 main|secondary [--configuration FILE] [--public-key FILE] [--build-only]" >&2
  exit 2
}
host=${1:-}
case "$host" in
  main) username=tux; interface=enp8s0; target="$repo/local-hardware" ;;
  secondary) username=tuxserver; interface=enp2s0; target="$repo/local-hardware/secondary" ;;
  *) usage ;;
esac
shift
configuration=/etc/nixos/configuration.nix
public_key=
mode=boot
while (( $# )); do
  case "$1" in
    --configuration) (( $# >= 2 )) || usage; configuration=$2; shift 2 ;;
    --public-key) (( $# >= 2 )) || usage; public_key=$2; shift 2 ;;
    --build-only) mode=build; shift ;;
    *) usage ;;
  esac
done
[[ $(id -un) == "$username" ]] || { echo "Run as the installed user $username, with sudo access." >&2; exit 1; }
[[ -d /sys/class/net/$interface ]] || { echo "Expected Ethernet interface $interface is absent." >&2; exit 1; }
if [[ -n "$public_key" ]]; then
  [[ "$host" == secondary && -f "$public_key" ]] || usage
  ssh-keygen -lf "$public_key" >/dev/null
  key=$(cat -- "$public_key")
  if [[ "$key" != 'ssh-ed25519 '* || "$key" == *$'\n'* ]]; then
    echo 'Expected one Ed25519 public key.' >&2
    exit 1
  fi
fi
configuration=$(realpath -m -- "$configuration")
hardware_file="$(dirname -- "$configuration")/hardware-configuration.nix"
umask 077
mkdir -p -- "$repo/local-hardware"
exec 9>"$repo/local-hardware/.install.lock"
flock 9
if [[ ! -f "$target/hardware-configuration.nix" || ! -f "$target/boot-configuration.nix" ]]; then
  [[ -f "$configuration" && -f "$hardware_file" ]] || { echo 'Missing installer-generated NixOS configuration.' >&2; exit 1; }
  if [[ -e "$target/hardware-configuration.nix" || -e "$target/boot-configuration.nix" ]]; then
    echo "Incomplete hardware configuration at $target; refusing to replace it." >&2; exit 1
  fi
  stage=$(mktemp -d "$repo/.local-hardware.XXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  install -m 600 -- "$hardware_file" "$stage/hardware-configuration.nix"
  # Evaluate only the boot declarations of a standard installer-generated module.
  # The hardware module independently retains filesystems, swap and kernel modules.
  NIXOS_INSTALL_CONFIGURATION="$configuration" nix-instantiate --eval --strict --json -E '
    let c = import (builtins.toPath (builtins.getEnv "NIXOS_INSTALL_CONFIGURATION")) { config = {}; pkgs = {}; lib = {}; };
    in { boot.loader = c.boot.loader; boot.initrd.luks = c.boot.initrd.luks or {}; }
  ' > "$stage/boot.json"
  cat > "$stage/boot-configuration.nix" <<'NIX'
{ ... }: builtins.fromJSON (builtins.readFile ./boot.json)
NIX
  nix-instantiate --parse "$stage/hardware-configuration.nix" >/dev/null
  mkdir -p -- "$target"
  mv -- "$stage/boot.json" "$stage/boot-configuration.nix" "$stage/hardware-configuration.nix" "$target/"
fi
if [[ -n "$public_key" ]]; then
  # Store only a public key as a Nix string, preserving existing authorized keys.
  if [[ -e "$target/access.nix" ]] && ! cmp -s "$target/access.nix" <(printf '%s\n' '{ ... }: {' '  users.users.tuxserver.openssh.authorizedKeys.keys = builtins.fromJSON (builtins.readFile ./authorized-keys.json);' '}'); then
    echo 'Existing custom access module requires preservation; refusing to replace it.' >&2; exit 1
  fi
  key_file="$target/authorized-keys.json"
  NIXOS_INSTALL_PUBLIC_KEY="$key" NIXOS_INSTALL_KEYS_FILE="$key_file" nix-instantiate --eval --strict --json -E '
    let path = builtins.toPath (builtins.getEnv "NIXOS_INSTALL_KEYS_FILE");
        old = if builtins.pathExists path then builtins.fromJSON (builtins.readFile path) else [];
        key = builtins.getEnv "NIXOS_INSTALL_PUBLIC_KEY";
    in if builtins.elem key old then old else old ++ [ key ]
  ' > "$key_file.tmp"
  mv -- "$key_file.tmp" "$key_file"
  cat > "$target/access.nix" <<'NIX'
{ ... }: {
  users.users.tuxserver.openssh.authorizedKeys.keys = builtins.fromJSON (builtins.readFile ./authorized-keys.json);
}
NIX
fi
if [[ "$host" == main && "$mode" == boot ]]; then
  identity=${NIXOS_SECONDARY_IDENTITY:-$HOME/.ssh/id_ed25519_nixos_secondary}
  mkdir -p -- "$(dirname -- "$identity")"
  if [[ ! -e "$identity" ]]; then
    ssh-keygen -q -t ed25519 -N '' -f "$identity"
  elif [[ ! -f "$identity.pub" ]]; then
    ssh-keygen -y -f "$identity" > "$identity.pub"
  fi
fi
flock -u 9
exec 9>&-
# Build first, then make the new profile the default for the next boot.
"$repo/scripts/rebuild.sh" "$host" build
if [[ "$mode" == boot ]]; then
  sudo "$repo/scripts/rebuild.sh" "$host" boot
  printf 'Reboot to start the %s configuration.\n' "$host"
fi
