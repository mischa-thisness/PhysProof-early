#!/bin/bash
# S1: signature-drift test of the MERGED tree against "OURS-HEAD + Mac-only declarations".
# Writes only under the unit dir. Usage: sigcheck-merged.sh [TREE]   (default: the merge worktree)
set -euo pipefail
U=/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand/S1
TREE=${1:-/home/mischa/projects/.physproof-merge-s913}
SB=$U/sig/MERGED; mkdir -p "$SB/scripts"
if [ -d "$SB/PhysProof" ]; then mv "$SB/PhysProof" "$SB/PhysProof.old.$(date +%s)"; fi
cp -r "$TREE/PhysProof" "$SB/PhysProof"
cp "$TREE/scripts/signature-registry.py" "$TREE/scripts/_atomic_json.py" "$SB/scripts/"
cp "$U/signature-registry.MERGE-BASELINE.json" "$SB/.signature-registry"
python3 "$SB/scripts/signature-registry.py" --summary || true
python3 - "$SB/.signature-drift.json" "$U/signature-registry.OURS-HEAD.json" <<'PY'
import json,sys
d=json.load(open(sys.argv[1])); ours=set(json.load(open(sys.argv[2]))["signatures"])
print("findings:",d["total_findings"],d["by_severity"])
lost_ours=[f for f in d["findings"] if f"{f.get('file')}::{f.get('name')}" in ours]
print("findings touching an OURS-HEAD declaration (hypothesis says 0):",len(lost_ours))
for f in lost_ours: print("  OURS:",f.get("type"),f.get("file"),f.get("name"))
for f in d["findings"]:
    if f not in lost_ours: print("  MAC :",f.get("type"),f.get("file"),f.get("name"))
PY
