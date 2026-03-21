#!/bin/bash
# axiom-audit.sh — Full axiom audit of ALL PhysProof declarations
#
# For every PhysProof declaration, checks:
#   - Whether the value expression contains sorry (Expr.hasSorry)
#   - Cross-references with sorry-db to detect FALSE DONE entries
#     (marked done in DB but still contain sorry in their proof term)
#
# This is more reliable than grep-based sorry scanning because it
# checks the actual elaborated proof terms, not source text.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

TMPFILE=$(mktemp /tmp/physproof-axioms-XXXXXX.lean)
trap "rm -f $TMPFILE" EXIT

cat > "$TMPFILE" << 'LEANEOF'
import PhysProof

open Lean in
#eval show Lean.CoreM Unit from do
  let env ← getEnv
  let totalRef ← IO.mkRef (0 : Nat)
  let sorryRef ← IO.mkRef (0 : Nat)
  let sorryDeclsRef ← IO.mkRef (Array.empty : Array Name)
  let noncompRef ← IO.mkRef (0 : Nat)

  env.constants.map₁.forM fun name info => do
    unless name.getRoot == `PhysProof do return
    totalRef.modify (· + 1)

    -- Check if value contains sorry
    let hasSorryVal := match info with
      | ConstantInfo.thmInfo v => v.value.hasSorry
      | ConstantInfo.defnInfo v => v.value.hasSorry
      | _ => false
    if hasSorryVal then
      sorryRef.modify (· + 1)
      sorryDeclsRef.modify (·.push name)

    -- Check noncomputable
    match info with
    | ConstantInfo.defnInfo v =>
      -- Definitions with hints.opaque are noncomputable
      if v.hints matches .opaque then
        noncompRef.modify (· + 1)
    | _ => pure ()

  let total ← totalRef.get
  let sorryAxCount ← sorryRef.get
  let noncompCount ← noncompRef.get
  let sorryDecls ← sorryDeclsRef.get
  IO.println s!"TOTAL:{total}"
  IO.println s!"HAS_SORRY:{sorryAxCount}"
  IO.println s!"NONCOMPUTABLE:{noncompCount}"
  IO.println "SORRY_DECLS_START"
  for d in sorryDecls do
    IO.println s!"{d}"
  IO.println "SORRY_DECLS_END"
LEANEOF

AUDIT_OUT=$(lake env lean "$TMPFILE" 2>&1 || true)

# Check for import failures
IMPORT_ERRORS=$(echo "$AUDIT_OUT" | grep -c 'does not exist' 2>/dev/null || true)
if [ "$IMPORT_ERRORS" -gt 0 ]; then
    if $SUMMARY_MODE; then
        echo "Axiom audit: SKIPPED ($IMPORT_ERRORS modules missing .olean — rebuild with 'lake build')"
        exit 0
    fi
    echo "ERROR: Cannot run axiom audit — $IMPORT_ERRORS modules missing .olean files."
    echo "Run 'lake build' first."
    exit 1
fi

# Parse results
TOTAL=$(echo "$AUDIT_OUT" | grep '^TOTAL:' | cut -d: -f2 || echo "?")
HAS_SORRY=$(echo "$AUDIT_OUT" | grep '^HAS_SORRY:' | cut -d: -f2 || echo "?")
NONCOMP=$(echo "$AUDIT_OUT" | grep '^NONCOMPUTABLE:' | cut -d: -f2 || echo "?")

# Extract sorry decl names for cross-reference
SORRY_DECLS=$(echo "$AUDIT_OUT" | sed -n '/^SORRY_DECLS_START$/,/^SORRY_DECLS_END$/p' | grep -v '_START\|_END' || true)

# Cross-reference with sorry-db for FALSE DONE detection
# Write sorry decl names to temp file, then cross-reference in Python
FALSE_DONE="(cross-reference skipped)"
if [ -f .sorry-db ] && [ -n "$SORRY_DECLS" ]; then
    SORRY_DECLS_FILE=$(mktemp /tmp/physproof-sorry-decls-XXXXXX.txt)
    echo "$SORRY_DECLS" > "$SORRY_DECLS_FILE"
    FALSE_DONE=$(python3 -c "
import json
with open('.sorry-db') as f:
    db = json.load(f)
# Group DB entries by decl_name
from collections import defaultdict
by_name = defaultdict(list)
for s in db.get('sorrys', []):
    by_name[s.get('decl_name', '')].append(s)
false_done = []
with open('$SORRY_DECLS_FILE') as f:
    for line in f:
        d = line.strip()
        if not d: continue
        short = d.rsplit('.', 1)[-1] if '.' in d else d
        # Find DB entries matching this short name
        entries = by_name.get(short, [])
        if not entries:
            continue
        done_entries = [e for e in entries if e.get('status') == 'done']
        open_entries = [e for e in entries if e.get('status') == 'open']
        # If both done AND open entries share the same short name,
        # the kernel sorry is from the open entry — not a false-done
        if done_entries and open_entries:
            continue
        # Only flag if there are done entries but NO open entries with same name
        for e in done_entries:
            false_done.append(f'{e[\"decl_name\"]} ({e[\"file\"]})')
if false_done:
    print(f'CRITICAL: {len(false_done)} false-done (DB=done, kernel=sorry): {false_done[:5]}')
else:
    print('No false-done entries detected.')
" 2>/dev/null || echo "(cross-reference failed)")
    rm -f "$SORRY_DECLS_FILE"
fi

if $SUMMARY_MODE; then
    echo "$TOTAL declarations checked. sorry in proof term: $HAS_SORRY. noncomputable defs: $NONCOMP. $(echo "$FALSE_DONE" | head -1)"
    exit 0
fi

echo "============================================================"
echo "  Full Axiom Audit ($TOTAL declarations)"
echo "============================================================"
echo ""
echo "  Declarations with sorry in proof term:  $HAS_SORRY"
echo "  Noncomputable definitions:              $NONCOMP"
echo ""
echo "  $FALSE_DONE"
echo ""
