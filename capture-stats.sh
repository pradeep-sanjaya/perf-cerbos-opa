#!/usr/bin/env bash

# Usage:
#   ./capture-stats.sh cerbos opa
# or:
#   ./capture-stats.sh cerbos opa > stats-log.txt

INTERVAL_SECONDS=5   # how often to capture
TOTAL_DURATION=600   # total duration in seconds (e.g. 300 = 5 minutes)

SERVICES="$@"
if [ -z "$SERVICES" ]; then
  echo "Usage: $0 <container1> <container2> ..."
  exit 1
fi

END_TIME=$(( $(date +%s) + TOTAL_DURATION ))

while [ $(date +%s) -lt "$END_TIME" ]; do
  echo "==== $(date -Iseconds) ===="
  docker stats $SERVICES --no-stream
  echo
  sleep "$INTERVAL_SECONDS"
done