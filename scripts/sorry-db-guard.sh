#!/usr/bin/env bash
# sorry-db-guard.sh — pre-commit consistency check for .lean ↔ .sorry-db (QW-11, s469).
#
# When a developer (or autopilot cycle) stages .lean changes, .sorry-db
# may need a refresh — sorry-scan.sh rebuilds it from the source tree.
# Forgetting to stage the rebuilt .sorry-db produces a commit where the
# database is silently stale relative to the source. This guard catches
# that case.
#
# ── 2026-08-06 rewrite (prop-2026-08-02-005 + prop-2026-08-03-001, approved) ──
# The pre-rewrite guard had two defects, both landed on the permanent-
# admission records:
#   1. It ran sorry-scan.sh against the LIVE .sorry-db and left the rebuilt
#      DB on disk. sorry-scan.sh does not write `proof_kind` (that is
#      classify-proof-kind.py's job, run by `make end`), so the guard's own
#      diagnosis erased proof_kind from all 26 permanent-by-design records
#      plus the meta block (whose absence makes `make end` print a spurious
#      VACUOUS REGRESSION against a -1 fallback).
#   2. Its advice text ("git add .sorry-db && git commit --amend") invited
#      committing exactly that erasure.
# This version is DIAGNOSIS-ONLY: it snapshots .sorry-db, rebuilds, compares
# a NORMALIZED view (proof_kind / meta / generated-timestamp stripped, so
# classifier-owned fields and clock noise can never create or mask drift),
# and ALWAYS restores the original working-tree DB before exiting.
#
# Behaviour:
#   * No staged .lean files          → exit 0 silently (no-op).
#   * Staged .lean + .sorry-db too   → exit 0 (assume the rebuild was done).
#   * Staged .lean, .sorry-db NOT    → rebuild on a snapshot, compare
#     staged                            normalized, warn if it would change.
#                                       STRICT=1 escalates warn → block.
#
# Bypass: git commit --no-verify (standard) or SKIP_SORRY_DB_GUARD=1.

set -uo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

# Bypass switches
if [ "${SKIP_SORRY_DB_GUARD:-0}" = "1" ]; then
    exit 0
fi

# Find staged .lean files. Use diff --cached --name-only to respect the
# git index, not the working tree.
STAGED_LEAN=$(git diff --cached --name-only --diff-filter=ACMR 2>/dev/null \
              | grep -E '\.lean$' \
              | grep -v -E '^(\.lake/|lake-packages/|build/)' \
              || true)

if [ -z "$STAGED_LEAN" ]; then
    exit 0
fi

# Is .sorry-db already staged? (developer remembered to add it)
STAGED_SDB=$(git diff --cached --name-only --diff-filter=ACMR 2>/dev/null \
             | grep -E '^\.sorry-db$' \
             || true)

if [ -n "$STAGED_SDB" ]; then
    # .sorry-db is in the commit; trust the rebuild was done.
    exit 0
fi

# Lean changes staged, .sorry-db not — check if rebuild would change it.
if [ ! -x "$SCRIPT_DIR/sorry-scan.sh" ]; then
    echo "  sorry-db-guard: scripts/sorry-scan.sh missing or not executable; skipping."
    exit 0
fi

# Normalized hash: classifier-owned fields (proof_kind), the meta block,
# and the generated timestamp are stripped before hashing, so only the
# scanner-owned catalogue content participates in the drift comparison.
normalized_hash() {
    python3 - "$1" <<'PYEOF'
import hashlib, json, sys
try:
    with open(sys.argv[1], encoding='utf-8') as f:
        db = json.load(f)
except Exception:
    print("unparseable")
    sys.exit(0)
db.pop('generated', None)
db.pop('meta', None)
stats = db.get('stats')
if isinstance(stats, dict):
    stats.pop('meta', None)
for s in db.get('sorrys', []) or []:
    if isinstance(s, dict):
        s.pop('proof_kind', None)
print(hashlib.sha256(
    json.dumps(db, sort_keys=True, ensure_ascii=False).encode()).hexdigest())
PYEOF
}

OLD_HASH=$( [ -f .sorry-db ] && normalized_hash .sorry-db || echo "absent" )

# Snapshot so the guard can never mutate the working DB (diagnosis-only).
SNAP=".sorry-db.guard-snapshot"
[ -f .sorry-db ] && cp .sorry-db "$SNAP" 2>/dev/null || true
restore_snapshot() {
    if [ -f "$SNAP" ]; then
        mv -f "$SNAP" .sorry-db 2>/dev/null || true
    fi
}
trap restore_snapshot EXIT

# Quiet sorry-scan: redirect stdout, keep stderr for genuine errors.
if ! bash "$SCRIPT_DIR/sorry-scan.sh" >/dev/null 2>&1; then
    # Scanner failure is its own problem; don't block the commit on it.
    echo "  sorry-db-guard: sorry-scan failed; not blocking (run \`bash scripts/sorry-scan.sh\` manually to diagnose)."
    exit 0
fi

NEW_HASH=$( [ -f .sorry-db ] && normalized_hash .sorry-db || echo "absent" )

# Restore the original DB now (trap also covers early exits above).
restore_snapshot
trap - EXIT

if [ "$OLD_HASH" = "$NEW_HASH" ]; then
    # Rebuild produced no normalized change — the staged .lean changes don't
    # affect the sorry catalogue (docstring edits, namespace-only changes,
    # or classifier/timestamp-only churn).
    exit 0
fi

# Real drift: rebuild changed the scanner-owned catalogue content.
LEAN_COUNT=$(echo "$STAGED_LEAN" | wc -l)
STRICT="${STRICT:-0}"

if [ "$STRICT" = "1" ]; then
    SEVERITY="BLOCK"
    EXIT_CODE=1
else
    SEVERITY="WARN"
    EXIT_CODE=0
fi

cat >&2 <<EOF

  ╔══════════════════════════════════════════════════════════╗
  ║  sorry-db-guard: $SEVERITY                                  ║
  ╚══════════════════════════════════════════════════════════╝

  Staged $LEAN_COUNT .lean file(s), but \`.sorry-db\` is NOT staged, and a
  fresh scan would change the catalogue (normalized sha256
  $(echo "$OLD_HASH" | cut -c1-8) → $(echo "$NEW_HASH" | cut -c1-8)).
  Your working-tree .sorry-db was NOT modified by this check.

  To refresh honestly (scan + classifier — NEVER the scan alone, which
  strips the 26 permanent-by-design proof_kind tags):
      bash scripts/sorry-scan.sh && python3 scripts/classify-proof-kind.py
      git add .sorry-db && git commit --amend --no-edit

  Or, if the drift is intended noise, proceed as-is — \`make end\` runs
  the full scan+classify pipeline at close-out.

  Bypass switches:
      SKIP_SORRY_DB_GUARD=1 git commit ...   # skip this check
      git commit --no-verify                  # skip all hooks
      STRICT=1                                # escalates this WARN
                                              # to a BLOCK in shell env

EOF

exit $EXIT_CODE
