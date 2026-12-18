#!/bin/bash
set -euo pipefail

# If AUTHORIZED_KEYS env var is set, write it to authorized_keys
if [[ -n "${AUTHORIZED_KEYS:-}" ]]; then
  echo "$AUTHORIZED_KEYS" > /home/relay/.ssh/authorized_keys
  chmod 600 /home/relay/.ssh/authorized_keys
  chown relay:relay /home/relay/.ssh/authorized_keys
fi

echo "[railway-bridge] Starting sshd on port 2222..."
exec /usr/sbin/sshd -D -e
