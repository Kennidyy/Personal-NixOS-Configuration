#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
hardware="$repo/local-hardware"
host=main
case "${1:-}" in
  main|secondary) host=$1; shift ;;
esac
mode=build
if (( $# > 0 )); then
  case "$1" in
    build|dry-build|test|boot|switch) mode=$1; shift ;;
    *) echo "Usage: $0 [main|secondary] [build|dry-build|test|boot|switch] [--cores N]" >&2; exit 2 ;;
  esac
fi
cores_args=()
while (( $# > 0 )); do
  case "$1" in
    --cores)
      if (( $# < 2 )) || [[ ! "$2" =~ ^[0-9]+$ ]]; then
        echo "--cores requires a non-negative integer" >&2
        exit 2
      fi
      cores_args=(--cores "$2")
      shift 2
      ;;
    *) echo "Unexpected argument: $1" >&2; exit 2 ;;
  esac
done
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
# Put private machine declarations under the staged hardware input so the
# flake can use its locked local path without an input override.
cp -r -- "$hardware"/. "$source/hardware/"
# A stock NixOS installation might not have these features enabled yet.
export NIX_CONFIG="${NIX_CONFIG:-}"$'\nextra-experimental-features = nix-command flakes'
nixos-rebuild "$mode" --flake "path:$source#$host" \
  --no-write-lock-file "${cores_args[@]}"
