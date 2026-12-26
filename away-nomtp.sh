#!/usr/bin/env bash
# Fallback if MTP ever fails to fit: no speculative decoding.
# 72k context, ~28 t/s, ~4.89 GB server VRAM.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="away-nospec"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="72k context, ~28 t/s, no speculative decoding."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 39 \
  -c 73728 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 768 --moe-cache-cpu-share 0.7 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
  >> "$ROOT/logs/$NAME.log" 2>&1
