#!/usr/bin/env bash
set -euo pipefail

# Compute-only solution script for Oracle agent.
# Reads /app/input.json, writes /app/output.json (absolute paths required).

INPUT="/app/input.json"
OUTPUT="/app/output.json"

# Basic check
if [ ! -f "$INPUT" ]; then
  echo "Input file not found: $INPUT" >&2
  exit 2
fi

python3 - <<'PY'
import json
from pathlib import Path

inp = Path("/app/input.json")
out = Path("/app/output.json")

data = json.loads(inp.read_text(encoding="utf-8"))
result = []
for rec in data:
    rid = rec.get("id")
    name = rec.get("name", "")
    # Title-case name (cover mixed cases)
    name = " ".join([p.capitalize() for p in name.split()])
    email = rec.get("email")
    purchases = rec.get("purchases", [])
    total_spent = sum(float(p.get("amount", 0)) for p in purchases)
    high_value = total_spent >= 100.0
    result.append({
        "id": rid,
        "name": name,
        "email": email,
        "total_spent": round(total_spent, 4),
        "high_value": high_value
    })

out.write_text(json.dumps(result, indent=2, ensure_ascii=False), encoding="utf-8")
PY

# Make sure output exists and is readable
if [ ! -f "$OUTPUT" ]; then
  echo "Failed to produce output file" >&2
  exit 3
fi

echo "Solution written to $OUTPUT"
