#!/usr/bin/env bash
# One huge single context, KV kept in system RAM. 512k ctx, ~2.5 t/s, ~21 GB RAM.
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/_lib.sh"
NAME="away-ram-context"
PROBE_URL="http://$TS_IP:12345"
DESCRIPTION="512k context with KV in RAM, ~2.5 t/s, ~21 GB RAM."
qwen4_start "$@"
exec "$BIN" \
  --model "$MODEL" \
  --host "$AWAY_HOSTS" --port 12345 \
  --api-key "$KEY" \
  --alias qwen4-35b-a3b \
  --load-mode none --lazy-mode on \
  -ot per_layer_token_embd=CPU \
  -ngl 41 --n-cpu-moe 40 \
  -c 524288 -np 1 \
  -b 256 -ub 64 \
  -fa on -ctk q8_0 -ctv q8_0 -nkvo \
  -t 10 -tb 10 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \
  --no-context-shift --metrics \
  >> "$ROOT/logs/$NAME.log" 2>&1
