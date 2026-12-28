#!/usr/bin/env bash
set -uo pipefail
url="${1:?Usage: $0 <url>}"
tries="${2:-3}"
for i in $(seq 1 "$tries"); do
  if curl -fsS --max-time 3 -o /dev/null "$url"; then
    jq -nc --arg url "$url" --argjson attempt "$i" '{status:"ok",url:$url,attempt:$attempt}'
    exit 0
  fi
  echo "attempt $i failed" >&2
  sleep 1
done
jq -nc --arg url "$url" --argjson tries "$tries" '{status:"critical",url:$url,tries:$tries}'
exit 1