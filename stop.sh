#!/bin/bash
# Stop Weekly Tasks Backend
#
# The host runs each SSH session in its own process namespace: ps/kill cannot reach a
# backend started from another session. stop.sh creates the stop file instead and
# StopFileWatcher (in the app) shuts the backend down.

cd "$(dirname "$0")"

if [ -f .env ]; then
    set -a
    source <(tr -d '\r' < .env)
    set +a
fi

PORT_URL="http://127.0.0.1:${PORT:-8080}/"
STOP_FILE="${STOP_FILE:-backend.stop}"

if ! curl -s -o /dev/null -m 3 "$PORT_URL"; then
    echo "⚠ Backend is not running (nothing on port ${PORT:-8080})"
    rm -f "$STOP_FILE"
    exit 0
fi

echo "Stopping Weekly Tasks Backend..."
: > "$STOP_FILE"  # no touch: keep to bash builtins on the host

for ((attempt = 0; attempt < 30; attempt++)); do  # no seq: blocked on the host
    if ! curl -s -o /dev/null -m 2 "$PORT_URL"; then
        echo "✓ Backend stopped"
        exit 0
    fi
    sleep 1
done

echo "✗ Backend still answers after 30 s."
echo "  If it was started before StopFileWatcher existed, it ignores the stop file:"
echo "  ask KingHost support to end the java process of this account."
rm -f "$STOP_FILE"
exit 1
