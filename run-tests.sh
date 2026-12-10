#!/usr/bin/env bash

PORT=3000
URL="http://localhost:$PORT"
DIR="$(cd "$(dirname "$0")" && pwd)"
LOGS="$DIR/logs"
COOKIES="$DIR/cookies.txt"

for cmd in node curl; do
  if ! command -v "$cmd" > /dev/null; then
    echo "[ERROR] '$cmd' is not installed." >&2
    exit 1
  fi
done

if [ ! -f "$DIR/server.js" ]; then
  echo "[ERROR] server.js not found in $DIR." >&2
  exit 1
fi

if curl -s -o /dev/null "$URL"; then
  echo "[ERROR] Port $PORT is already in use. Stop the process using it and try again." >&2
  exit 1
fi

mkdir -p "$LOGS"
rm -f "$COOKIES"

node "$DIR/server.js" > "$LOGS/server.txt" 2>&1 &
SERVER_PID=$!
trap 'kill "$SERVER_PID" 2> /dev/null; rm -f "$COOKIES"' EXIT

for _ in $(seq 1 50); do
  curl -s -o /dev/null "$URL" && break
  if ! kill -0 "$SERVER_PID" 2> /dev/null; then
    echo "[ERROR] The server stopped during startup. See logs/server.txt." >&2
    exit 1
  fi
  sleep 0.1
done

echo "Server started (PID $SERVER_PID)."
{ node -v; curl --version | head -1; uname -sr; } > "$LOGS/environment.txt"

echo "== Test A: stateless" | tee "$LOGS/test-a.txt"
curl -sv "$URL/stateless" 2>&1 | tee -a "$LOGS/test-a.txt"
curl -sv "$URL/stateless" 2>&1 | tee -a "$LOGS/test-a.txt"

echo "== Test B: global counter" | tee "$LOGS/test-b.txt"
curl -s "$URL/counter" | tee -a "$LOGS/test-b.txt"
curl -s "$URL/counter" | tee -a "$LOGS/test-b.txt"

echo "== Test C: session with cookie storage" | tee "$LOGS/test-c.txt"
curl -sv -c "$COOKIES" -b "$COOKIES" "$URL/session-counter" 2>&1 | tee -a "$LOGS/test-c.txt"
curl -sv -c "$COOKIES" -b "$COOKIES" "$URL/session-counter" 2>&1 | tee -a "$LOGS/test-c.txt"

echo "== Test D: session without cookie storage" | tee "$LOGS/test-d.txt"
curl -sv "$URL/session-counter" 2>&1 | tee -a "$LOGS/test-d.txt"
curl -sv "$URL/session-counter" 2>&1 | tee -a "$LOGS/test-d.txt"

echo "== Test E: same connection, no cookie" | tee "$LOGS/test-e.txt"
curl -sv "$URL/session-counter" "$URL/session-counter" 2>&1 | tee -a "$LOGS/test-e.txt"

echo
echo "== Summary"
if grep -q "Session recognized" "$LOGS/test-c.txt"; then
  echo "[OK] Test C: session recognized through the cookie."
else
  echo "[FAIL] Test C: session was not recognized." >&2
fi
if grep -q "Re-using existing connection" "$LOGS/test-e.txt" \
   && ! grep -q "Session recognized" "$LOGS/test-e.txt"; then
  echo "[OK] Test E: connection reused, no session recognized."
else
  echo "[FAIL] Test E: unexpected result." >&2
fi
echo "Logs saved in $LOGS. Server stopped."
