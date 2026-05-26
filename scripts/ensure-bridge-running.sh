#!/usr/bin/env bash
# Host-side runner: ensure a single nostr2notion bridge process is running
# inside the OpenClaw container.

set -euo pipefail

CONTAINER="${CONTAINER:-openclaw-b60d-openclaw-1}"
BRIDGE_DIR="${BRIDGE_DIR:-/data/skills/nostr2notion}"
LOG_FILE="${LOG_FILE:-/data/skills/nostr2notion/bridge.log}"
PROC_MATCH="${PROC_MATCH:-[n]ode bridge\\.js}"

docker exec -u node "${CONTAINER}" bash -lc "
set -euo pipefail
cd '${BRIDGE_DIR}'

if pgrep -u node -f '${PROC_MATCH}' >/dev/null 2>&1; then
  exit 0
fi

if [ ! -d node_modules ]; then
  npm install --no-audit --no-fund >/dev/null 2>&1
fi

nohup node bridge.js >> '${LOG_FILE}' 2>&1 < /dev/null &
sleep 1
pgrep -u node -f '${PROC_MATCH}' >/dev/null 2>&1
"
