#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
target="$repo/local-hardware/secondary"
remote=tuxserver@192.168.50.2
identity=${NIXOS_SECONDARY_IDENTITY:-$HOME/.ssh/id_ed25519_nixos_secondary}
ssh_cmd=(ssh -o BatchMode=yes -o IdentitiesOnly=yes -i "$identity" "$remote")
if [[ -d "$target" ]]; then
  for file in hardware-configuration.nix boot-configuration.nix access.nix; do
    test -f "$target/$file"
  done
  exit 0
fi
umask 077
mkdir -p "$repo/local-hardware"
stage=$(mktemp -d "$repo/.local-hardware.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
if "${ssh_cmd[@]}" 'test -r ~/Nixos-Config/local-hardware/secondary/access.nix'; then
  for file in hardware-configuration.nix boot-configuration.nix boot.json access.nix authorized-keys.json; do
    "${ssh_cmd[@]}" "cat ~/Nixos-Config/local-hardware/secondary/$file" > "$stage/$file"
  done
else
"${ssh_cmd[@]}" 'cat /etc/nixos/hardware-configuration.nix' > "$stage/hardware-configuration.nix"
# Preserve the installed bootloader and encryption definitions from the legacy configuration.
"${ssh_cmd[@]}" "nix-instantiate --eval --strict --json -E 'let c = import /etc/nixos/configuration.nix { config = {}; pkgs = {}; }; in { boot.loader = c.boot.loader; boot.initrd.luks = c.boot.initrd.luks; }'" > "$stage/boot.json"
cat > "$stage/boot-configuration.nix" <<'NIX'
{ ... }: builtins.fromJSON (builtins.readFile ./boot.json)
NIX
# Copy only the public authorization keys, never the private identity.
"${ssh_cmd[@]}" "nix-instantiate --eval --strict --json -E '(import /etc/nixos/secondary-access.nix { pkgs = {}; }).users.users.tuxserver.openssh.authorizedKeys.keys'" > "$stage/authorized-keys.json"
cat > "$stage/access.nix" <<'NIX'
{ ... }: {
  users.users.tuxserver.openssh.authorizedKeys.keys = builtins.fromJSON (builtins.readFile ./authorized-keys.json);
}
NIX
fi
nix-instantiate --parse "$stage/hardware-configuration.nix" >/dev/null
nix-instantiate --parse "$stage/boot-configuration.nix" >/dev/null
nix-instantiate --parse "$stage/access.nix" >/dev/null
mv -T --no-clobber -- "$stage" "$target"
if [[ -d "$stage" ]]; then
  echo "Secondary hardware already exists; refusing to overwrite it." >&2
  exit 1
fi
