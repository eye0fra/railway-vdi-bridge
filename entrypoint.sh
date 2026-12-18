#!/bin/bash
set -euo pipefail

# Inject authorized keys from env var
if [[ -n "${AUTHORIZED_KEYS:-}" ]]; then
  echo "$AUTHORIZED_KEYS" > /home/relay/.ssh/authorized_keys
  chmod 600 /home/relay/.ssh/authorized_keys
  chown relay:relay /home/relay/.ssh/authorized_keys
fi

echo "[railway-bridge] Starting sshd on port 2222..."
/usr/sbin/sshd -D -e &

echo "[railway-bridge] Starting wstunnel on port 8080 -> sshd:2222..."
echo "[railway-bridge] Clients connect via: wss://vdi.goofio.ai"
exec wstunnel server --restrict-to 127.0.0.1:2222 ws://0.0.0.0:8080
