#!/bin/bash
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
URL="${LEASE_URL:-http://localhost:5678/webhook/lease-escalation-checker}"
run_one() {
  local key="$1"; local payload="$DIR/tests/test-${key}.json"; local out="$DIR/tests/test-${key}-response.json"
  echo "=== TEST $key $(TZ=America/Los_Angeles date '+%H:%M:%S PST') ==="
  local code start end elapsed
  start=$(date +%s)
  code=$(curl -s -o "$out" -w "%{http_code}" --max-time 240 -X POST "$URL" -H "Content-Type: application/json" --data @"$payload")
  end=$(date +%s); elapsed=$((end - start))
  echo "HTTP $code in ${elapsed}s"
  if [ "$code" = "200" ]; then python3 - "$out" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
print("verdict:", d.get("verdict"), "brief_route:", d.get("brief_route"), "totals:", d.get("totals"))
print("leases:", d.get("lease_lines"))
print("query:", d.get("query_lines"))
print("next_step:", (d.get("next_step") or "-")[:400])
print("query_brief:", (d.get("query_brief") or "-")[:900])
PYEOF
  else echo "FAILED - see $out"; head -c 500 "$out"; echo; fi
}
if [ $# -gt 0 ]; then for k in "$@" ; do run_one "$k"; done; else
run_one T2; run_one T3; run_one T4; run_one T5; sleep 75; run_one T1
fi
