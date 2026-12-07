# Hardware input

This directory is the public default for the non-Flake `hardware` input.
It contains a reusable UEFI boot module and no physical machine identifiers.
The Flake exposes physical host outputs only when the corresponding hardware
and boot configuration files are present.

The rebuild script stages a copy of the repository, then copies the ignored
`local-hardware/` contents into the staged hardware input. Its layout is:

- Main: `local-hardware/hardware-configuration.nix` and
  `local-hardware/boot-configuration.nix`.
- Secondary: the equivalent files under `local-hardware/secondary/`, plus
  `access.nix` for public SSH authorization when provisioned by the scripts.
- Generated JSON files referenced by these modules must accompany them.

The main machine's private boot configuration also declares the encrypted
Kingston data volume and its mount at `/home/tux/Kingston`. Preserve that
machine-specific configuration and its separate recovery credentials when
reinstalling.

For initial provisioning, use `scripts/install.sh` with the desired host.
For remote secondary provisioning, use `scripts/bootstrap-secondary.sh` or
`scripts/deploy-secondary.sh`. An explicit hardware input override can also
be used when invoking Nix directly. Keep private keys, passwords and recovery
credentials outside the repository and Nix store.

See [Reinstall after formatting](../README.md#reinstall-after-formatting)
and [Build and deploy](../README.md#build-and-deploy) for the full workflow.
