#!/usr/bin/env bash
# sorry-db-guard.sh — pre-commit consistency check for .lean ↔ .sorry-db (QW-11, s469).
#
# When a developer (or autopilot cycle) stages .lean changes, .sorry-db
# may need a refresh — sorry-scan.sh rebuilds it from the source tree.
# Forgetting to stage the rebuilt .sorry-db produces a commit where the
# database is silently stale relative to the source. This guard catches
# that case.
#
# Behaviour:
#   * No staged .lean files          → exit 0 silently (no-op).
#   * Staged .lean + .sorry-db too   → exit 0 (assume the rebuild was done).
#   * Staged .lean, .sorry-db NOT    → run sorry-scan.sh, diff result,
#     staged                            warn if it would change. STRICT=1
#                                       env var escalates warn → block.
#
# Bypass: git commit --no-verify (standard) or SKIP_SORRY_DB_GUARD=1.
#
# Wired into .git/hooks/pre-commit alongside the gitleaks and bound-
# widening checks. Cheap enough (~1s when nothing changed) to run on
# every commit.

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

# Snapshot current .sorry-db hash, run sorry-scan, compare.
OLD_HASH=$(sha256sum .sorry-db 2>/dev/null | cut -d' ' -f1 || echo "absent")

# Quiet sorry-scan: redirect stdout, keep stderr for genuine errors.
if ! bash "$SCRIPT_DIR/sorry-scan.sh" >/dev/null 2>&1; then
    # Scanner failure is its own problem; don't block the commit on it.
    echo "  sorry-db-guard: sorry-scan failed; not blocking (run \`bash scripts/sorry-scan.sh\` manually to diagnose)."
    exit 0
fi

NEW_HASH=$(sha256sum .sorry-db 2>/dev/null | cut -d' ' -f1 || echo "absent")

if [ "$OLD_HASH" = "$NEW_HASH" ]; then
    # Rebuild produced no change — the staged .lean changes don't affect
    # the sorry catalogue (e.g., docstring edits, namespace-only changes).
    exit 0
fi

# Real drift: rebuild changed .sorry-db. Decide whether to warn or block.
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

  Staged $LEAN_COUNT .lean file(s), but \`.sorry-db\` is NOT staged.
  A fresh \`bash scripts/sorry-scan.sh\` changed the database
  (sha256 $(echo "$OLD_HASH" | cut -c1-8) → $(echo "$NEW_HASH" | cut -c1-8)).

  The commit will go in with a stale \`.sorry-db\`. To fix:
      git add .sorry-db && git commit --amend --no-edit

  Or, if the drift is intended (e.g., docstring-only changes that
  happened to perturb the scanner output non-meaningfully):
      git checkout .sorry-db   # discard the rebuild
      git commit ...           # proceed with the original

  Bypass switches:
      SKIP_SORRY_DB_GUARD=1 git commit ...   # skip this check
      git commit --no-verify                  # skip all hooks
      STRICT=1                                # escalates this WARN
                                              # to a BLOCK in shell env

EOF

exit $EXIT_CODE
