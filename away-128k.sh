#!/usr/bin/env bash
# 128k context, KV in VRAM. q4_0 KV + a big expert cache: ~30 t/s, ~4.92 GB server VRAM.
# For better KV precision at a lower speed, change the two cache types to q8_0 and the
# expert cache to 256 (~26 t/s, ~4.95 GB).
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="away-128k"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="128k context, q4 KV, ~30 t/s, no speculative decoding."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 131072 -np 1 \
  -fa on -ctk q4_0 -ctv q4_0 \
  --moe-cache-mib 1024 --moe-cache-cpu-share 0.7 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
  >> "$ROOT/logs/$NAME.log" 2>&1
