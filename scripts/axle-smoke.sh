#!/bin/bash
# axle-smoke.sh — Phase 0 AXLE smoke test. MEASURES what works on which content
# class today; it does not assume. Fail-soft: without AXLE_API_KEY it still runs
# the unauthenticated env probe and reports the gap, exit 0.
#
# Steps (from META/axle-integration-proposal-2026-06-08.md §8 Phase 0):
#   D  env probe        — report available environments against the project pin (no key needed)
#   B  control check    — `import Mathlib` + trivial theorem ⇒ okay=true   (auth/env/round-trip)
#   C  disprove         — a known-FALSE stmt ⇒ counterexample; a TRUE one ⇒ inconclusive
#   A  Track-B feasibility — extract_decls + sorry2lemma on a real target file; which
#                            produced leaves are Mathlib-only (the fraction AXLE can touch today)
#
# Usage: bash scripts/axle-smoke.sh [TARGET_FILE.lean]
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
AXLE="python3 scripts/axle.py"
TARGET="${1:-}"
TMP="$(mktemp -d /tmp/axle-smoke-XXXXXX)"
trap 'rm -rf "$TMP"' EXIT

hr() { printf '\n──────── %s ────────\n' "$1"; }

hr "D · environment probe (no key needed)"
$AXLE selftest

if ! python3 -c "import sys; sys.path.insert(0,'scripts'); import axle; sys.exit(0 if axle.is_enabled() else 1)"; then
  echo ""
  echo "NO AXLE_API_KEY → tool steps (B/C/A) skipped. Set it in .env (free key:"
  echo "https://axle.axiommath.ai/app/console) and re-run for the full smoke test."
  echo ""
  echo "Phase 0 partial result: tool steps skipped; see the environment probe result above."
  echo "Project imports require an environment matching the toolchain, dependencies, and source."
  exit 0
fi

hr "B · control check (import Mathlib + trivial theorem ⇒ okay=true)"
printf 'import Mathlib\n\ntheorem axle_smoke_control : 1 + 1 = 2 := by norm_num\n' > "$TMP/ctrl.lean"
$AXLE check "$TMP/ctrl.lean"

hr "C1 · disprove a KNOWN-FALSE statement (expect a counterexample)"
printf 'import Mathlib\n\ntheorem axle_smoke_false (n : Nat) : n + 1 = n := by sorry\n' > "$TMP/false.lean"
$AXLE disprove "$TMP/false.lean"

hr "C2 · disprove a TRUE statement (expect inconclusive — NOT proof of truth)"
printf 'import Mathlib\n\ntheorem axle_smoke_true (n : Nat) : n + 0 = n := by sorry\n' > "$TMP/true.lean"
$AXLE disprove "$TMP/true.lean"

if [ -n "$TARGET" ] && [ -f "$TARGET" ]; then
  hr "A · Track-B feasibility on a REAL target: $TARGET"
  echo "extract_decls (per-decl kind / type_hash / is_sorry / deps):"
  $AXLE extract-decls "$TARGET" --json | python3 -c '
import json, sys
r = json.load(sys.stdin)
if not r.get("ok") or r.get("axle_disabled"):
    print("  (fail-soft / disabled:", r.get("error") or r.get("reason"), ")"); sys.exit(0)
docs = r.get("documents") or {}
if not docs:
    print("  no documents -- env could not elaborate (expected under a stock Mathlib-only")
    print("  env for PhysProof modules; needs the Track-A custom env).")
    errs = r.get("lean_messages", {}).get("errors")
    if errs: print("  first error:", str(errs)[:200])
    sys.exit(0)
print("  %d declarations extracted" % len(docs))
for name, d in list(docs.items())[:12]:
    ext = len(d.get("external_value_dependencies", [])) + len(d.get("external_type_dependencies", []))
    print("    %-42s kind=%-9s is_sorry=%s ext_deps=%s type_hash=%s" % (
        name, d.get("kind"), d.get("is_sorry"), ext, d.get("type_hash")))
'
  echo ""
  echo "sorry2lemma (atomize sorries/error-goals into standalone leaves):"
  $AXLE sorry2lemma "$TARGET"
else
  hr "A · Track-B feasibility — SKIPPED (pass a target .lean file as \$1)"
  echo "e.g. bash scripts/axle-smoke.sh PhysProof/Foundations/Metatheory/HonestGaps.lean"
fi

hr "Phase 0 smoke complete"
echo "Record the one-pager: what works on which content class, the version gap, Track-A status."
