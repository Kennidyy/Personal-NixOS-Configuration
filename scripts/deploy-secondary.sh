#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
mode=build
if (( $# > 0 )); then
  case "$1" in
    build|dry-build|test|boot|switch) mode=$1; shift ;;
    *) echo "Usage: $0 [build|dry-build|test|boot|switch] [--cores N]" >&2; exit 2 ;;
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
remote=tuxserver@192.168.50.2
identity=${NIXOS_SECONDARY_IDENTITY:-$HOME/.ssh/id_ed25519_nixos_secondary}
ssh_cmd=(ssh -o BatchMode=yes -o IdentitiesOnly=yes -i "$identity")
"$repo/scripts/bootstrap-secondary.sh"
# Transfer only configuration source and the secondary's hardware, excluding Git and credentials.
"${ssh_cmd[@]}" "$remote" 'umask 077; mkdir -p ~/Nixos-Config/local-hardware/secondary'
# Quote the identity path for rsync's remote-shell parser.
printf -v remote_shell '%q ' "${ssh_cmd[@]}"
rsync -a -e "$remote_shell" --relative \
  "$repo/./flake.nix" "$repo/./flake.lock" "$repo/./configuration.nix" \
  "$repo/./hosts" "$repo/./modules" "$repo/./config" "$repo/./tests" \
  "$repo/./scripts" "$repo/./hardware" "$repo/./README.md" "$repo/./SYSTEM-REFERENCE.md" "$repo/./LICENSE" "$repo/./.gitignore" \
  "$repo/./.github" "$repo/./AGENTS.md" "$repo/./SHA256SUMS" \
  "$repo/./local-hardware/secondary" "$remote:Nixos-Config/"
case "$mode" in
  build|dry-build)
    "${ssh_cmd[@]}" "$remote" "./Nixos-Config/scripts/rebuild.sh secondary $mode ${cores_args[*]}" ;;
  *)
    # Activation requires the installed system's existing sudo authorization.
    "${ssh_cmd[@]}" -t "$remote" "sudo ./Nixos-Config/scripts/rebuild.sh secondary $mode ${cores_args[*]}" ;;
esac
