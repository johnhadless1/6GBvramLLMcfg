#!/usr/bin/env bash
# 192k context, KV in VRAM. q4_0 KV, small ubatch so the compute buffers fit.
# ~28.6 t/s, ~4.92 GB server VRAM. Prefill of a very long prompt is slower (~108 t/s).
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="away-192k"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="192k context, q4 KV, ~28 t/s, no speculative decoding."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 196608 -np 1 \
  -b 256 -ub 64 \
  -fa on -ctk q4_0 -ctv q4_0 \
  --moe-cache-mib 640 --moe-cache-cpu-share 0.7 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
  >> "$ROOT/logs/$NAME.log" 2>&1
