#!/usr/bin/env bash

URL="http://localhost:3000"
mkdir -p logs
rm -f cookies.txt

{ node -v; curl --version | head -1; uname -sr; } > logs/environment.txt

echo "== Test A: stateless" | tee logs/test-a.txt
curl -sv "$URL/stateless" 2>&1 | tee -a logs/test-a.txt
curl -sv "$URL/stateless" 2>&1 | tee -a logs/test-a.txt

echo "== Test B: global counter" | tee logs/test-b.txt
curl -s "$URL/counter" | tee -a logs/test-b.txt
curl -s "$URL/counter" | tee -a logs/test-b.txt

echo "== Test C: session with cookie storage" | tee logs/test-c.txt
curl -sv -c cookies.txt -b cookies.txt "$URL/session-counter" 2>&1 | tee -a logs/test-c.txt
curl -sv -c cookies.txt -b cookies.txt "$URL/session-counter" 2>&1 | tee -a logs/test-c.txt

echo "== Test D: session without cookie storage" | tee logs/test-d.txt
curl -sv "$URL/session-counter" 2>&1 | tee -a logs/test-d.txt
curl -sv "$URL/session-counter" 2>&1 | tee -a logs/test-d.txt

echo "== Test E: same connection, no cookie" | tee logs/test-e.txt
curl -sv "$URL/session-counter" "$URL/session-counter" 2>&1 | tee -a logs/test-e.txt

rm -f cookies.txt
echo
echo "Logs saved in ./logs"
