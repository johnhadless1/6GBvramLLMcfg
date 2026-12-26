#!/usr/bin/env bash
# Vision with the projector in system RAM (-mmdev none): saves ~0.6 GB VRAM, so the
# context can be 128k instead of 48k. Images are slower (~26 s each). Text ~26 t/s.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="vision-cpu"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="128k context, images on CPU RAM (~26 s/image), ~26 t/s text."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --mmproj "$ROOT/mmproj-Q8_0.gguf" -mmdev none \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b-vision-cpu \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 131072 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 256 --moe-cache-cpu-share 0.7 \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics --image-min-tokens 1024 \
  >> "$ROOT/logs/$NAME.log" 2>&1
