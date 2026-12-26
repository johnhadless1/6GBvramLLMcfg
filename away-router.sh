#!/usr/bin/env bash
# Router mode: serves a model catalog so harnesses can pick and switch models.
# Same tuned profile as away-600mb.sh (64k, MTP). Loads on demand.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="router"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="router mode: text 64k + vision 128k presets, load/unload on demand."

# Router: wait until the default text model has actually loaded.
qwen4_extra_ready() {
    curl -s --max-time 3 -H "Authorization: Bearer $KEY" "$PROBE_URL/models" 2>/dev/null \
        | python3 -c 'import json,sys
try:
    d = json.load(sys.stdin)["data"]
except Exception:
    raise SystemExit(1)
raise SystemExit(0 if any(m["id"] == "qwen4-35b-a3b" and m["status"]["value"] == "loaded" for m in d) else 1)' 2>/dev/null
}

qwen4_start "$@"

exec "$BIN" \
  --models-preset "$ROOT/qwen4-preset.ini" \
  --models-max 1 \
  --models-memory-margin 256 \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  >> "$ROOT/logs/$NAME.log" 2>&1
