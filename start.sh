#!/bin/bash
# Start Weekly Tasks Backend

echo "Starting Weekly Tasks Backend..."

# Navigate to script directory
cd "$(dirname "$0")"

# Load environment variables from .env file (optional)
if [ -f .env ]; then
    echo "Loading environment variables from .env..."
    set -a
    source <(tr -d '\r' < .env)
    set +a
fi

echo "Configured port: ${PORT:-8080}"

# Java installed in the user's home (the Node.js server has no system Java): ~/java/bin
export PATH="$HOME/java/bin:$PATH"
if ! command -v java > /dev/null; then
    echo "✗ Java not found. Install a Java 17 JRE in ~/java (see tools/deploy/README.md)."
    exit 1
fi

# Memory cap: the hosting plan has 512 MB shared with the Node apps (MCP, TibiaTools).
# Listen on loopback only: the server is shared with other customers.
JAVA_OPTS="${JAVA_OPTS:--Xms64m -Xmx256m -XX:MaxMetaspaceSize=160m -Xss512k -XX:+UseSerialGC}"
export SERVER_ADDRESS="${SERVER_ADDRESS:-127.0.0.1}"

# Find the JAR file (use the most recent one)
JAR_FILE=$(ls -t weekly-tasks-backend-*.jar 2>/dev/null | head -n 1)

if [ -z "$JAR_FILE" ]; then
    echo "✗ Error: No JAR file found!"
    echo "  Expected: weekly-tasks-backend-*.jar"
    exit 1
fi

echo "Using JAR: $JAR_FILE"

# Is something already answering on the port? (ps cannot see processes started in
# other SSH sessions on this host, so the port is the reliable check.)
PORT_URL="http://127.0.0.1:${PORT:-8080}/"
if curl -s -o /dev/null -m 3 "$PORT_URL"; then
    echo "⚠ Backend is already running on port ${PORT:-8080}!"
    echo "  Use ./stop.sh to stop it first, or ./restart.sh to restart"
    exit 1
fi

# A leftover stop file would shut the new process down right away
rm -f "${STOP_FILE:-backend.stop}"

# Start the backend. backend.log only gets the console (warnings, errors, startup
# failures); the full log rotates in ~/logs (see logging.file.name).
# shellcheck disable=SC2086 (JAVA_OPTS holds several flags on purpose)
nohup java $JAVA_OPTS -jar "$JAR_FILE" > backend.log 2>&1 &

echo "Waiting for the backend to answer on port ${PORT:-8080}..."
for ((attempt = 0; attempt < 60; attempt++)); do  # no seq: blocked on the host
    if curl -s -o /dev/null -m 2 "$PORT_URL"; then
        echo "✓ Backend started successfully!"
        echo "  Console: backend.log | Full log: ~/logs/weekly-tasks-backend.log"
        echo "  To stop: ./stop.sh"
        exit 0
    fi
    sleep 2
done

echo "✗ Backend did not answer within 2 minutes"
echo "Check backend.log for errors"
exit 1
