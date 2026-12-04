#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
hardware="$repo/local-hardware"
mode=${1:-build}

if (( $# > 1 )); then
  echo "Usage: $0 [build|dry-build|test|boot|switch]" >&2
  exit 2
fi
case "$mode" in
  build|dry-build|test|boot|switch) ;;
  *) echo "Unsupported rebuild mode: $mode" >&2; exit 2 ;;
esac
if [[ ! -f "$hardware/hardware-configuration.nix" || ! -f "$hardware/boot-configuration.nix" ]]; then
  echo "Missing machine configuration. Run scripts/setup-hardware.sh first." >&2
  exit 1
fi

exec nixos-rebuild "$mode" --flake "$repo#nixos" \
  --override-input hardware "path:$hardware" --no-write-lock-file
