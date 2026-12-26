#!/usr/bin/env bash
# Away, 600-700 MB VRAM from other apps: 64k context, MTP, ~33-34 t/s, ~5.04 GB server VRAM.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="away"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="64k context, ~34 t/s, API key required."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 65536 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 640 --moe-cache-cpu-share 0.7 \
  --spec-type draft-mtp --spec-draft-n-max 1 --spec-draft-n-ubatch 64 \
  --spec-draft-type-k q8_0 --spec-draft-type-v q8_0 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
  >> "$ROOT/logs/$NAME.log" 2>&1
