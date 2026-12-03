#!/bin/bash
# axiom-audit.sh — Full axiom audit of ALL PhysProof declarations
#
# For every PhysProof declaration, checks:
#   - Whether the value expression contains sorry (Expr.hasSorry)
#   - Cross-references with sorry-db to detect FALSE DONE entries
#     (marked done in DB but still contain sorry in their proof term)
#
# Declarations from the vendored libraries (modules under QuantumInfo.* and
# ClassicalInfo.*, see scripts/_lean_sources.py) are in the root environment
# too. They are selected by DECLARING MODULE, not by name (vendored names are
# not under a common namespace), and reported on a separate "Vendored" line:
# declarations checked, those with sorry in the value, and axioms. They are not
# part of the PhysProof totals above.
#
# This is more reliable than grep-based sorry scanning because it
# checks the actual elaborated proof terms, not source text.

set -euo pipefail

SUMMARY_MODE=false
[ "${1:-}" = "--summary" ] && SUMMARY_MODE=true

# Portable temp file (s902): BSD mktemp does not randomise a template with a
# suffix — `mktemp /tmp/physproof-axioms-XXXXXX.lean` created that literal name, so an
# interrupted run left a file that made the next run die with "File exists".
# A random directory with the .lean inside works on GNU and BSD alike.
TMPDIR_X=$(umask 077 && mktemp -d /tmp/physproof-axioms-XXXXXX)
TMPFILE="$TMPDIR_X/probe.lean"
trap 'rm -rf "$TMPDIR_X"' EXIT

cat > "$TMPFILE" << 'LEANEOF'
import PhysProof

open Lean in
#eval show Lean.CoreM Unit from do
  let env ← getEnv
  let totalRef ← IO.mkRef (0 : Nat)
  let sorryRef ← IO.mkRef (0 : Nat)
  let sorryDeclsRef ← IO.mkRef (Array.empty : Array Name)
  let noncompRef ← IO.mkRef (0 : Nat)
  let vendTotalRef ← IO.mkRef (0 : Nat)
  let vendSorryRef ← IO.mkRef (Array.empty : Array Name)
  let vendAxiomRef ← IO.mkRef (Array.empty : Array Name)
  let vendoredRoots : Array Name := #[`QuantumInfo, `ClassicalInfo]

  env.constants.map₁.forM fun name info => do
    let vendored : Bool := match env.getModuleIdxFor? name with
      | some idx => vendoredRoots.contains (env.header.moduleNames[idx.toNat]!).getRoot
      | none => false
    if vendored then
      vendTotalRef.modify (· + 1)
      match info with
      | ConstantInfo.axiomInfo _ => vendAxiomRef.modify (·.push name)
      | ConstantInfo.thmInfo v => if v.value.hasSorry then vendSorryRef.modify (·.push name)
      | ConstantInfo.defnInfo v => if v.value.hasSorry then vendSorryRef.modify (·.push name)
      | _ => pure ()
      return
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
  let vendTotal ← vendTotalRef.get
  let vendSorry ← vendSorryRef.get
  let vendAxioms ← vendAxiomRef.get
  IO.println s!"VENDORED_TOTAL:{vendTotal}"
  IO.println s!"VENDORED_HAS_SORRY:{vendSorry.size}"
  IO.println s!"VENDORED_AXIOMS:{vendAxioms.size}"
  IO.println s!"VENDORED_AXIOM_NAMES:{vendAxioms.toList}"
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
V_TOTAL=$(echo "$AUDIT_OUT" | grep '^VENDORED_TOTAL:' | cut -d: -f2 || echo "?")
V_SORRY=$(echo "$AUDIT_OUT" | grep '^VENDORED_HAS_SORRY:' | cut -d: -f2 || echo "?")
V_AXIOMS=$(echo "$AUDIT_OUT" | grep '^VENDORED_AXIOMS:' | cut -d: -f2 || echo "?")
V_AXIOM_NAMES=$(echo "$AUDIT_OUT" | grep '^VENDORED_AXIOM_NAMES:' | cut -d: -f2- || echo "?")
VENDORED_LINE="Vendored (QuantumInfo/ClassicalInfo, not in the totals): ${V_TOTAL:-?} declarations, ${V_SORRY:-?} with sorry, ${V_AXIOMS:-?} axiom(s) ${V_AXIOM_NAMES}"

# Extract sorry decl names for cross-reference
SORRY_DECLS=$(echo "$AUDIT_OUT" | sed -n '/^SORRY_DECLS_START$/,/^SORRY_DECLS_END$/p' | grep -v '_START\|_END' || true)

# Cross-reference with sorry-db for FALSE DONE detection
# Write sorry decl names to temp file, then cross-reference in Python
FALSE_DONE="(cross-reference skipped)"
if [ -f .sorry-db ] && [ -n "$SORRY_DECLS" ]; then
    SORRY_DECLS_FILE=$(umask 077 && mktemp /tmp/physproof-sorry-decls-XXXXXX.txt)
    echo "$SORRY_DECLS" > "$SORRY_DECLS_FILE"
    FALSE_DONE=$(python3 -c "
import json
with open('.sorry-db') as f:
    db = json.load(f)
# Build two indexes:
#   by_full: keyed by full decl_name as stored in sorry-db
#   by_short: keyed by last component of decl_name
from collections import defaultdict
by_full = defaultdict(list)
by_short = defaultdict(list)
for s in db.get('sorrys', []):
    dn = s.get('decl_name', '')
    by_full[dn].append(s)
    short = dn.rsplit('.', 1)[-1] if '.' in dn else dn
    by_short[short].append(s)
false_done = []
seen = set()  # deduplicate
with open('$SORRY_DECLS_FILE') as f:
    for line in f:
        d = line.strip()
        if not d: continue
        # Strip 'PhysProof.' prefix to match sorry-db naming convention
        qualified = d[len('PhysProof.'):] if d.startswith('PhysProof.') else d
        short = d.rsplit('.', 1)[-1] if '.' in d else d
        # Skip Lean auto-generated auxiliary declarations (_proof_N, _uniq, etc.)
        if '._proof_' in d or '._uniq.' in d:
            continue
        # Strategy: try to find the EXACT sorry-db entry this kernel decl corresponds to.
        # 1. Exact match on full qualified name (most reliable)
        entries = by_full.get(qualified, [])
        if entries:
            done_entries = [e for e in entries if e.get('status') == 'done']
            open_entries = [e for e in entries if e.get('status') == 'open']
            # If same decl_name has both done AND open entries, the kernel sorry
            # is from the open entry — not a false-done
            if done_entries and not open_entries:
                for e in done_entries:
                    key = (e['decl_name'], e.get('file', ''))
                    if key not in seen:
                        seen.add(key)
                        false_done.append(f'{e[\"decl_name\"]} ({e[\"file\"]})')
            continue
        # 2. Short name fallback: only if there's a UNIQUE done entry and NO open
        #    entries with the same short name. This avoids false positives from
        #    name collisions (e.g., BoseFockSpace.ccr vs HarmonicOscillator.ccr,
        #    or BosonNParticleSpace.instInnerProductSpace vs BoseFockSpace.instInnerProductSpace).
        entries = by_short.get(short, [])
        if not entries:
            continue
        done_entries = [e for e in entries if e.get('status') == 'done']
        open_entries = [e for e in entries if e.get('status') == 'open']
        # If ANY open entries share the same short name, the kernel sorry likely
        # corresponds to one of the open entries — conservative skip
        if open_entries:
            continue
        # Only flag if there's exactly one done entry (unambiguous)
        if len(done_entries) == 1:
            e = done_entries[0]
            key = (e['decl_name'], e.get('file', ''))
            if key not in seen:
                seen.add(key)
                false_done.append(f'{e[\"decl_name\"]} ({e[\"file\"]})')
if false_done:
    print(f'CRITICAL: {len(false_done)} false-done (DB=done, kernel=sorry): {false_done[:5]}')
else:
    print('No false-done entries detected.')
" 2>/dev/null || echo "(cross-reference failed)")
    rm -f "$SORRY_DECLS_FILE"
fi

if $SUMMARY_MODE; then
    echo "$TOTAL declarations checked. sorry in proof term: $HAS_SORRY. noncomputable defs: $NONCOMP. $(echo "$FALSE_DONE" | head -1) $VENDORED_LINE"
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
echo "  $VENDORED_LINE"
echo ""
