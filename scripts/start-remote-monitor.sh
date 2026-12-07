#!/usr/bin/env bash
set -euo pipefail

systemctl --user start remote-monitor.service

ssh -t \
  -o StrictHostKeyChecking=yes \
  -o IdentitiesOnly=yes \
  -i "$HOME/.ssh/id_ed25519_nixos_secondary" \
  tuxserver@192.168.50.2 \
  sudo systemctl start remote-monitor-viewer.service
