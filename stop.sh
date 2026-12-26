#!/usr/bin/env bash
# Stop the Qwen4 server started by these launchers.
set -u
ROOT="$(cd "$(dirname "$0")" && pwd)"
PID=""
[ -f "$ROOT/server.pid" ] && PID="$(cat "$ROOT/server.pid" 2>/dev/null)"
if [ -z "$PID" ] || ! kill -0 "$PID" 2>/dev/null; then
    echo "No tracked server running."
    rm -f "$ROOT/server.pid"
    exit 0
fi
kill "$PID" 2>/dev/null
for _ in $(seq 1 40); do
    kill -0 "$PID" 2>/dev/null || break
    sleep 0.5
done
if kill -0 "$PID" 2>/dev/null; then
    kill -9 "$PID" 2>/dev/null
fi
rm -f "$ROOT/server.pid"
echo "Stopped pid $PID"
