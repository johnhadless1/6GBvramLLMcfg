#!/usr/bin/env bash
# Shared launcher helpers. Source this, set NAME / PROBE_URL / DESCRIPTION,
# then call qwen4_start with the server flags.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="${LLAMA_BIN:-<CHANGE THIS>/llama.cpp/build/bin/llama-server}"
MODEL="${QWEN4_MODEL:-$HOME<CHANGE THIS>/Qwen4-35B-A3B-UD-IQ3_XXS-00001-of-00002.gguf}"
TS_IP="$(tailscale ip -4 2>/dev/null | head -n1 || true)"
AWAY_HOSTS="127.0.0.1,$TS_IP"
KEY="$(cat "$ROOT/api-key.txt" 2>/dev/null || true)"
mkdir -p "$ROOT/logs"

qwen4_pid() {
    [ -f "$ROOT/server.pid" ] || return 1
    local pid
    pid="$(cat "$ROOT/server.pid" 2>/dev/null)"
    [ -n "$pid" ] || return 1
    kill -0 "$pid" 2>/dev/null || return 1
    printf '%s' "$pid"
}

qwen4_start() {
    local base="$PROBE_URL"
    local self
    self="$(readlink -f "$0")"

    case "$base" in
        *"://:"*) echo "Tailscale is not connected (no 100.x address). Start tailscale first."; exit 1 ;;
    esac
    if [[ "$base" == "http://$TS_IP:12345" && -z "$KEY" ]]; then
        echo "Missing API key: $ROOT/api-key.txt" >&2
        exit 1
    fi

    if [ "${QWEN4_BG:-0}" != "1" ]; then
        local pid
        if pid="$(qwen4_pid)"; then
            echo "Qwen4 is already running (pid $pid)."
            echo "Stop it first: $ROOT/stop.sh"
            exit 1
        fi
        echo "Starting $NAME ..."
        QWEN4_BG=1 setsid nohup "$self" "$@" </dev/null >/dev/null 2>&1 &
        local child=$!
        local i
        for ((i = 1; i <= 240; i++)); do
            if curl -sf --max-time 2 "$base/health" >/dev/null 2>&1; then
                if declare -F qwen4_extra_ready >/dev/null && ! qwen4_extra_ready; then
                    sleep 1
                    continue
                fi
                echo "Ready in ${i}s.  $DESCRIPTION"
                echo "Base URL: $base/v1"
                if [[ "$base" == "http://$TS_IP:12345" ]]; then
                    echo "Local URL: http://127.0.0.1:12345/v1"
                fi
                echo "Log:      $ROOT/logs/$NAME.log"
                echo "Stop:     $ROOT/stop.sh"
                exit 0
            fi
            if ! kill -0 "$child" 2>/dev/null; then
                echo "Failed to start. Last lines of $ROOT/logs/$NAME.log:"
                tail -n 8 "$ROOT/logs/$NAME.log" 2>/dev/null
                exit 1
            fi
            sleep 1
        done
        echo "Still loading after 240s. Check $ROOT/logs/$NAME.log (the server keeps running)."
        exit 0
    fi

    # Detached child: become the server.
    echo $$ > "$ROOT/server.pid"
}
