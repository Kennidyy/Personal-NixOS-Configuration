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
# Always evaluate the current source, including new files before committing.
exec nixos-rebuild "$mode" --flake "path:$repo#$host" \
  --override-input hardware "path:$hardware" --no-write-lock-file
