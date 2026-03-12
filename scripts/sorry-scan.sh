#!/bin/bash
# sorry-scan.sh — Scans all .lean files and generates/updates .sorry-db
# Usage: ./scripts/sorry-scan.sh
# Run after every session to track progress.

set -euo pipefail

OUTFILE=".sorry-db"
TMPFILE=".sorry-db.tmp"
LEAN_DIR="PhysProof"

# Find the lean source directory
if [ ! -d "$LEAN_DIR" ]; then
    # Try common alternatives
    for d in physproof src lib; do
        if [ -d "$d" ]; then LEAN_DIR="$d"; break; fi
    done
fi

if [ ! -d "$LEAN_DIR" ]; then
    echo "ERROR: Cannot find Lean source directory. Run from project root."
    exit 1
fi

echo "Scanning $LEAN_DIR/ for sorry's..."

# Collect all sorry occurrences with context
declare -a entries=()
count=0

while IFS= read -r match; do
    file=$(echo "$match" | cut -d: -f1)
    linenum=$(echo "$match" | cut -d: -f2)
    line_content=$(echo "$match" | cut -d: -f3-)

    # Skip sorry mentions in comments and string literals
    stripped=$(echo "$line_content" | sed 's/^[[:space:]]*//')
    if [[ "$stripped" == --* ]] || [[ "$stripped" == /-* ]]; then continue; fi
    if echo "$stripped" | grep -qE 'SORRY STATUS|sorry-db|sorry-scan|\.sorry'; then continue; fi

    # Extract the enclosing definition name (look backwards)
    name=$(head -n "$linenum" "$file" 2>/dev/null | \
        grep -oE '(theorem|def|noncomputable def|lemma|instance|structure|class)\s+[A-Za-z_][A-Za-z0-9_.:]*' | \
        tail -1 | \
        sed 's/\(theorem\|def\|noncomputable def\|lemma\|instance\|structure\|class\)\s\+//' || echo "unknown")

    [ -z "$name" ] && name="unknown_line_${linenum}"

    # Extract metadata from nearby comments (within 8 lines after sorry)
    context=$(sed -n "${linenum},$((linenum+8))p" "$file" 2>/dev/null || echo "")
    
    difficulty="unknown"
    strategy=""
    reference=""
    
    if echo "$context" | grep -qi "trivial"; then difficulty="trivial"
    elif echo "$context" | grep -qi "easy"; then difficulty="easy"  
    elif echo "$context" | grep -qi "very.hard\|very hard"; then difficulty="very-hard"
    elif echo "$context" | grep -qi "medium"; then difficulty="medium"
    elif echo "$context" | grep -qi "hard"; then difficulty="hard"
    fi

    strategy=$(echo "$context" | sed -n 's/.*STRATEGY:\s*//p' | head -1 | sed 's/"/\\"/g' || echo "")
    reference=$(echo "$context" | sed -n 's/.*REFERENCE:\s*//p' | head -1 | sed 's/"/\\"/g' || echo "")

    count=$((count + 1))
    entries+=("$(printf '{"file":"%s","line":%d,"name":"%s","difficulty":"%s","strategy":"%s","reference":"%s"}' \
        "$file" "$linenum" "$name" "$difficulty" "$strategy" "$reference")")

done < <(grep -rn 'sorry' --include='*.lean' "$LEAN_DIR/" 2>/dev/null | grep -v '^\s*--' || true)

# Build fresh scan as JSON
python3 - "$OUTFILE" "$count" "${entries[@]+"${entries[@]}"}" << 'PYEOF'
import json, sys, os
from datetime import datetime

old_file = sys.argv[1]
count = int(sys.argv[2])
raw_entries = sys.argv[3:]

# Parse raw entries
new_sorrys = []
for raw in raw_entries:
    try:
        entry = json.loads(raw)
        new_sorrys.append({
            "file": entry["file"],
            "line": entry["line"],
            "name": entry["name"],
            "status": "open",
            "difficulty": entry.get("difficulty", "unknown"),
            "estimated_lines": 0,
            "blocked_by": [],
            "blocks": [],
            "attempts": 0,
            "last_attempt": None,
            "last_attempt_notes": "",
            "strategy": entry.get("strategy", ""),
            "reference": entry.get("reference", ""),
            "tags": []
        })
    except json.JSONDecodeError:
        continue

# Load existing db to preserve manual annotations
old_db = {}
if os.path.exists(old_file):
    try:
        with open(old_file) as f:
            old_data = json.load(f)
        for s in old_data.get("sorrys", []):
            key = s["name"]
            old_db[key] = s
    except (json.JSONDecodeError, KeyError):
        pass

# Merge: new scan provides locations, old db preserves annotations
for s in new_sorrys:
    key = s["name"]
    if key in old_db:
        old = old_db[key]
        # Preserve manually-set fields
        for field in ["status", "difficulty", "estimated_lines", "blocked_by",
                      "blocks", "attempts", "last_attempt", "last_attempt_notes",
                      "strategy", "reference", "tags"]:
            if field in old and old[field]:
                # Don't overwrite with empty
                if old[field] != s.get(field, ""):
                    s[field] = old[field]

# Mark sorrys that existed before but are gone now as "done"
done_count = 0
for name, old_entry in old_db.items():
    if not any(s["name"] == name for s in new_sorrys):
        if old_entry.get("status") != "done":
            old_entry["status"] = "done"
            old_entry["last_attempt"] = datetime.now().isoformat()
            new_sorrys.append(old_entry)
            done_count += 1

db = {
    "generated": datetime.now().isoformat(),
    "stats": {
        "total": len([s for s in new_sorrys if s["status"] != "done"]),
        "done": len([s for s in new_sorrys if s["status"] == "done"]),
        "ready": len([s for s in new_sorrys if s["status"] in ("open", "ready")]),
        "blocked": len([s for s in new_sorrys if s["status"] == "blocked"]),
        "stuck": len([s for s in new_sorrys if s["status"] == "stuck"]),
        "in_progress": len([s for s in new_sorrys if s["status"] == "in-progress"]),
    },
    "sorrys": new_sorrys
}

with open(old_file, "w") as f:
    json.dump(db, f, indent=2)

print(f"Sorry database updated: {db['stats']['total']} open, {db['stats']['done']} done, {db['stats']['ready']} ready")
if done_count > 0:
    print(f"  {done_count} sorry's newly resolved since last scan!")
PYEOF

echo "Database written to $OUTFILE"
