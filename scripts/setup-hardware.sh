#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
target="$repo/local-hardware"
source_file=${1:-/etc/nixos/hardware-configuration.nix}
boot_file=${2:-}

if (( $# > 2 )); then
  echo "Usage: $0 [hardware-configuration.nix] [boot-configuration.nix]" >&2
  exit 2
fi
if [[ -e "$target" || -L "$target" ]]; then
  echo "Local hardware already exists at $target; review it manually." >&2
  exit 1
fi
if [[ ! -f "$source_file" ]]; then
  echo "Hardware configuration not found: $source_file" >&2
  echo "Generate it with nixos-generate-config --show-hardware-config and pass its path." >&2
  exit 1
fi
if [[ -z "$boot_file" ]]; then
  if [[ ! -d /sys/firmware/efi ]]; then
    echo "Legacy BIOS requires an explicit boot-configuration.nix (second argument)." >&2
    exit 1
  fi
  boot_file="$repo/hardware/uefi-boot.nix"
fi
if [[ ! -f "$boot_file" ]]; then
  echo "Boot configuration not found: $boot_file" >&2
  exit 1
fi

umask 077
stage=$(mktemp -d "$repo/.local-hardware.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
install -m 0600 -- "$source_file" "$stage/hardware-configuration.nix"
install -m 0600 -- "$boot_file" "$stage/boot-configuration.nix"
mv -T --no-clobber -- "$stage" "$target"
if [[ -d "$stage" ]]; then
  echo "Local hardware appeared during setup; no existing configuration was replaced." >&2
  exit 1
fi
printf 'Hardware configuration copied to %s\n' "$target"
printf 'Review filesystems, encryption, bootloader and stateVersion before rebuilding.\n'
