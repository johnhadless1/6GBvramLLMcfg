#!/usr/bin/env bash
# Vision with the projector on the GPU: fast images (~14 s), 48k context, ~24 t/s text.
# Text-only use should pick away-600mb.sh instead; it is much faster.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="vision"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="48k context, images on GPU (~14 s/image), ~24 t/s text."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --mmproj "$ROOT/mmproj-Q8_0.gguf" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b-vision \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 49152 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 512 --moe-cache-cpu-share 0.7 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics --image-min-tokens 1024 \
  >> "$ROOT/logs/$NAME.log" 2>&1
