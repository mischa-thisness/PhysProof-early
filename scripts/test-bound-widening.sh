#!/usr/bin/env bash
# test-bound-widening.sh — smoke test for scripts/check-bound-widening.py.
#
# Builds a throwaway git repo containing PhysProof/Validation/FixtureTest.lean
# with three consistency bounds, commits a baseline, then exercises the
# checker against three scenarios:
#
#   Case A  widen one bound (others tightened / unchanged)  -> expect exit 1
#   Case B  tighten one bound only                          -> expect exit 0
#   Case C  change a bound into an unparseable expression   -> expect exit 2
#
# Exits 0 only if every assertion holds.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECKER="$SCRIPT_DIR/check-bound-widening.py"

if [ ! -f "$CHECKER" ]; then
    echo "FAIL: checker not found at $CHECKER"
    exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

FIX="$TMP/PhysProof/Validation/FixtureTest.lean"
FIX2="$TMP/PhysProof/Validation/FixtureNewFormsTest.lean"
FAILS=0

# ── fixture writers ───────────────────────────────────────────
# Baseline: tighten-target [0,10], widen-target [1,5], unchanged [100,200].
# Also writes FixtureNewFormsTest.lean (the two non-consistentWith bound forms
# added by audit 2026-06-16 #7), unchanged in Cases A-C, widened in Case D.
write_baseline() {
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- Smoke-test fixture for scripts/check-bound-widening.py.
-- Three consistency bounds exercised by test-bound-widening.sh.

theorem fixture_tighten_consistent :
    foo.consistentWith (Set.Icc 0 10) := sorry

theorem fixture_widen_consistent :
    bar.consistentWith (Set.Icc 1 5) := sorry

theorem fixture_unchanged_consistent :
    baz.consistentWith (Set.Icc 100 200) := sorry

end PhysProof
EOF
write_newforms_baseline
}

# Baseline for the new bound forms: a `theoreticalBound := Set.Icc` field and a
# `⊆ Set.Icc` containment.
write_newforms_baseline() {
cat > "$FIX2" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- New-form bound fixture (audit 2026-06-16 #7): theoreticalBound field + ⊆.

def fixtureFieldPred : TestablePrediction := {
  theoreticalBound := Set.Icc 0 10 }

theorem fixture_subset_consistent :
    measuredInterval ⊆ Set.Icc 1 5 := sorry

end PhysProof
EOF
}

# Case D: widen both new-form bounds (field lo 0 -> -1, subset hi 5 -> 8).
write_newforms_widened() {
cat > "$FIX2" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- New-form bound fixture (audit 2026-06-16 #7): theoreticalBound field + ⊆.

def fixtureFieldPred : TestablePrediction := {
  theoreticalBound := Set.Icc (-1) 10 }

theorem fixture_subset_consistent :
    measuredInterval ⊆ Set.Icc 1 8 := sorry

end PhysProof
EOF
}

# Case A: tighten one bound, WIDEN another, leave the third.
write_widened() {
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- Smoke-test fixture for scripts/check-bound-widening.py.
-- Three consistency bounds exercised by test-bound-widening.sh.

theorem fixture_tighten_consistent :
    foo.consistentWith (Set.Icc 1 9) := sorry

theorem fixture_widen_consistent :
    bar.consistentWith (Set.Icc 1 8) := sorry

theorem fixture_unchanged_consistent :
    baz.consistentWith (Set.Icc 100 200) := sorry

end PhysProof
EOF
}

# Case B: tighten one bound only — no widening anywhere.
write_tightened_only() {
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- Smoke-test fixture for scripts/check-bound-widening.py.
-- Three consistency bounds exercised by test-bound-widening.sh.

theorem fixture_tighten_consistent :
    foo.consistentWith (Set.Icc 1 9) := sorry

theorem fixture_widen_consistent :
    bar.consistentWith (Set.Icc 1 5) := sorry

theorem fixture_unchanged_consistent :
    baz.consistentWith (Set.Icc 100 200) := sorry

end PhysProof
EOF
}

# Case C: change a bound into a non-rational-literal expression.
write_unparseable() {
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

-- Smoke-test fixture for scripts/check-bound-widening.py.
-- Three consistency bounds exercised by test-bound-widening.sh.

theorem fixture_tighten_consistent :
    foo.consistentWith (Set.Icc 0 10) := sorry

theorem fixture_widen_consistent :
    bar.consistentWith (Set.Icc 1 (2 * Real.sqrt 2)) := sorry

theorem fixture_unchanged_consistent :
    baz.consistentWith (Set.Icc 100 200) := sorry

end PhysProof
EOF
}

# ── assertion helpers ─────────────────────────────────────────
check() {  # check <description> <condition-true?>
    if [ "$2" = "1" ]; then
        echo "  ok   — $1"
    else
        echo "  FAIL — $1"
        FAILS=$((FAILS + 1))
    fi
}

contains() { case "$1" in *"$2"*) echo 1 ;; *) echo 0 ;; esac; }

# ── set up the throwaway repo ─────────────────────────────────
mkdir -p "$(dirname "$FIX")"
cd "$TMP" || { echo "FAIL: cannot cd to temp repo"; exit 1; }
git init -q
git config user.email "smoke@test.local"
git config user.name "smoke test"
git config commit.gpgsign false
write_baseline
git add -A
git commit -qm "baseline fixture"

run_checker() {  # populates OUT and RC
    git add -A
    RC=0
    OUT="$(python3 "$CHECKER" --base HEAD --target index 2>&1)" || RC=$?
}

echo "test-bound-widening: $TMP"
echo ""

# ── Case A — a widened bound must fail (exit 1) ────────────────
echo "Case A — widen one bound (expect exit 1):"
git reset --hard -q HEAD
write_widened
run_checker
check "exit code is 1"                       "$([ "$RC" = "1" ] && echo 1 || echo 0)"
check "names the widened bound"               "$(contains "$OUT" "fixture_widen_consistent")"
check "does not flag the tightened bound"     "$([ "$(contains "$OUT" "fixture_tighten_consistent")" = "0" ] && echo 1 || echo 0)"
check "does not flag the unchanged bound"     "$([ "$(contains "$OUT" "fixture_unchanged_consistent")" = "0" ] && echo 1 || echo 0)"
check "reports an upper-bound widening"       "$(contains "$OUT" "upper bound widened")"
echo ""

# ── Case B — tighten-only must pass (exit 0) ──────────────────
echo "Case B — tighten one bound only (expect exit 0):"
git reset --hard -q HEAD
write_tightened_only
run_checker
check "exit code is 0"                        "$([ "$RC" = "0" ] && echo 1 || echo 0)"
check "reports no widenings"                  "$(contains "$OUT" "no bound widenings")"
echo ""

# ── Case C — unparseable changed bound must fail loudly (exit 2)
echo "Case C — changed bound is not a rational literal (expect exit 2):"
git reset --hard -q HEAD
write_unparseable
run_checker
check "exit code is 2"                        "$([ "$RC" = "2" ] && echo 1 || echo 0)"
check "reports a parse error"                 "$(contains "$OUT" "PARSE ERROR")"
check "names the offending bound"             "$(contains "$OUT" "fixture_widen_consistent")"
echo ""

# ── Case D — new bound forms widen must fail (exit 1) ─────────
echo "Case D — widen theoreticalBound:= and ⊆ Set.Icc forms (expect exit 1):"
git reset --hard -q HEAD
write_newforms_widened
run_checker
check "exit code is 1"                        "$([ "$RC" = "1" ] && echo 1 || echo 0)"
check "names the widened field bound"          "$(contains "$OUT" "fixtureFieldPred")"
check "names the widened subset bound"         "$(contains "$OUT" "fixture_subset_consistent")"
check "reports a lower-bound widening"         "$(contains "$OUT" "lower bound widened")"
check "reports an upper-bound widening"        "$(contains "$OUT" "upper bound widened")"
echo ""

# ── Case E — inserting an anonymous instance must NOT shift keys ─
# (s721 fix: anonymous instances were keyed positionally, so an
#  insertion diffed untouched neighbours against each other — the
#  CasimirQHETest false-WIDENING class. Keys are now type-signature
#  based.)
echo "Case E — insert an anonymous instance above another (expect exit 0):"
git reset --hard -q HEAD
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

instance : FixtureAlpha where
  bound := by exact fixture_alpha.consistentWith (Set.Icc 3 4) |>.intro

end PhysProof
EOF
git add -A && git commit -qm "instance baseline"
cat > "$FIX" <<'EOF'
import PhysProof.Validation.TestablePrediction

namespace PhysProof

instance : FixtureInserted where
  bound := by exact fixture_new.consistentWith (Set.Icc 50 60) |>.intro

instance : FixtureAlpha where
  bound := by exact fixture_alpha.consistentWith (Set.Icc 3 4) |>.intro

end PhysProof
EOF
run_checker
check "exit code is 0"                        "$([ "$RC" = "0" ] && echo 1 || echo 0)"
check "reports no widenings"                  "$(contains "$OUT" "no bound widenings")"
echo ""

# ── verdict ───────────────────────────────────────────────────
if [ "$FAILS" -eq 0 ]; then
    echo "PASS — all assertions held."
    exit 0
fi
echo "FAIL — $FAILS assertion(s) failed."
exit 1
