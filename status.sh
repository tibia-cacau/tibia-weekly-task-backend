#!/bin/bash
# Check Weekly Tasks Backend Status (by port: ps cannot see other SSH sessions here)

cd "$(dirname "$0")"

if [ -f .env ]; then
    set -a
    source <(tr -d '\r' < .env)
    set +a
fi

echo "Weekly Tasks Backend - Status Check"
echo "===================================="
echo ""

if curl -s -o /dev/null -m 3 "http://127.0.0.1:${PORT:-8080}/"; then
    echo "Status: ✓ RUNNING (answers on port ${PORT:-8080})"
else
    echo "Status: ✗ STOPPED (nothing on port ${PORT:-8080})"
fi

echo ""
echo "Recent logs (last 10 lines of ~/logs/weekly-tasks-backend.log):"
echo "----------------------------"
tail -n 10 "${LOG_FILE:-$HOME/logs/weekly-tasks-backend.log}" 2>/dev/null || echo "No log file yet"
echo ""
echo "Console (warnings/errors, backend.log):"
tail -n 5 backend.log 2>/dev/null
