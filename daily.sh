#!/usr/bin/env bash
# Desktop ~1 GB VRAM: 56k context, MTP, ~30 t/s, ~4.59 GB server VRAM. Localhost only.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="daily"
PROBE_URL="http://127.0.0.1:12345"
DESCRIPTION="56k context, ~30 t/s, localhost only (no API key)."
qwen4_start "$@"
exec nice -n 10 "$BIN" \
  --model "$MODEL" \
  --host 127.0.0.1 --port 12345 \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 57344 -np 1 \
  -fa on -ctk q8_0 -ctv q8_0 \
  --moe-cache-mib 384 --moe-cache-cpu-share 0.7 \
  --spec-type draft-mtp --spec-draft-n-max 1 --spec-draft-n-ubatch 64 \
  --spec-draft-type-k q8_0 --spec-draft-type-v q8_0 \
  -t 6 -tb 6 \
  --prio -1 --poll 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --no-webui \
  >> "$ROOT/logs/$NAME.log" 2>&1
