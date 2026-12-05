#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
hardware="$repo/local-hardware"
host=main
case "${1:-}" in
  main|secondary) host=$1; shift ;;
esac
mode=${1:-build}
if (( $# > 1 )); then
  echo "Usage: $0 [main|secondary] [build|dry-build|test|boot|switch]" >&2
  exit 2
fi
case "$mode" in
  build|dry-build|test|boot|switch) ;;
  *) echo "Unsupported rebuild mode: $mode" >&2; exit 2 ;;
esac
host_hardware="$hardware"
if [[ "$host" == secondary ]]; then host_hardware="$hardware/secondary"; fi
if [[ ! -f "$host_hardware/hardware-configuration.nix" || ! -f "$host_hardware/boot-configuration.nix" ]]; then
  echo "Missing machine configuration for $host at $host_hardware" >&2
  exit 1
fi
# Stage the current configuration without copying checkout metadata, result
# links or machine-specific files from the repository root.
source=$(mktemp -d)
trap 'rm -rf -- "$source"' EXIT
cp -r -- "$repo"/{flake.nix,flake.lock,configuration.nix,hardware,hosts,modules,config,scripts,tests,README.md,SYSTEM-REFERENCE.md,LICENSE,.github,.gitignore,AGENTS.md,SHA256SUMS} "$source/"
# A stock NixOS installation might not have these features enabled yet.
export NIX_CONFIG="${NIX_CONFIG:-}"$'\nextra-experimental-features = nix-command flakes'
nixos-rebuild "$mode" --flake "path:$source#$host" \
  --override-input hardware "path:$hardware" --no-write-lock-file
