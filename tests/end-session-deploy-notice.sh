#!/usr/bin/env bash
#
# end-session-deploy-notice.sh — exercise the close-out deploy notice in
# scripts/end-session.sh (prop-2026-08-30-004 option (a), s891 + s903).
#
# The block under test is sed-extracted from end-session.sh between the
# "# BEGIN deploy-notice block" / "# END deploy-notice block" markers, so the
# text that runs here is the text that runs at close-out (the s861 standard:
# plant the defect, watch the check fire — never retype the code under test).
#
# Four cases, each in a throwaway git repo with a stub scripts/emit.sh that
# records every emission it receives:
#   A  a fresh commit touching dashboard/src   -> box + make deploy + one
#                                                 pipeline_step deploy_needed
#   B  a fresh commit not touching dashboard/src -> silent, no emission
#   C  nothing to commit (HEAD unchanged) while HEAD itself touched
#      dashboard/src                            -> silent (the s903 defect:
#                                                 the s891 form re-warned here)
#   D  as A but inside the autonomous loop in legacy main mode
#      (.session-loop-state.json present,
#      PHYSPROOF_LOOP_PUBLISH=main)             -> one-line note, no box, no
#                                                 emission (loop_publish deploys)
#   E  as D but in the default branch mode      -> one-line note that the deploy
#                                                 follows the PR merge, no box,
#                                                 no emission
#
# Usage: bash tests/end-session-deploy-notice.sh
# Exit 0 when every assertion holds; 1 otherwise. No network, no repo writes.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$REPO_ROOT/scripts/end-session.sh"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/deploy-notice.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

BLOCK="$WORK/block.sh"
sed -n '/^# BEGIN deploy-notice block/,/^# END deploy-notice block/p' "$SCRIPT" > "$BLOCK"
if [ ! -s "$BLOCK" ] || ! grep -q '^# END deploy-notice block' "$BLOCK"; then
    echo "FAIL: could not extract the deploy-notice block from $SCRIPT (markers missing?)"
    exit 1
fi
echo "extracted $(grep -c . "$BLOCK") lines of end-session.sh between the deploy-notice markers"

PASS=0
FAIL=0
ok() {      # ok <description> <command...>   — passes when the command succeeds
    local desc="$1"; shift
    if "$@"; then PASS=$((PASS + 1)); echo "  ok   $desc"
    else FAIL=$((FAIL + 1)); echo "  FAIL $desc"; fi
}
not_ok() {  # not_ok <description> <command...> — passes when the command fails
    local desc="$1"; shift
    if "$@"; then FAIL=$((FAIL + 1)); echo "  FAIL $desc"
    else PASS=$((PASS + 1)); echo "  ok   $desc"; fi
}
contains() { grep -q -- "$2" <<< "$1"; }

# ── throwaway repo ────────────────────────────────────────────────────────
SANDBOX="$WORK/repo"
mkdir -p "$SANDBOX/scripts" "$SANDBOX/dashboard/src/html"
cd "$SANDBOX"
git init -q .
git config user.email "test@example.invalid"
git config user.name "deploy-notice test"
git config commit.gpgsign false
EMIT_LOG="$WORK/emit.log"
: > "$EMIT_LOG"
cat > scripts/emit.sh <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$EMIT_LOG"
EOF
chmod +x scripts/emit.sh
echo "readme" > README.md
echo "// v0" > dashboard/src/html/glossary.js
git add -A
git commit -q -m "initial"

# run_block <pre-commit-head>  — runs the extracted block exactly as
# end-session.sh does: under `set -euo pipefail`, from the repo root, with
# PRE_COMMIT_HEAD set to the sha Phase D saw before `git commit`. Sets OUT/RC.
run_block() {
    RC=0
    OUT=$(PRE_COMMIT_HEAD="$1" bash -euo pipefail -c 'source "$1"' _ "$BLOCK" 2>&1) || RC=$?
}
emit_count() { grep -c 'pipeline_step deploy_needed' "$EMIT_LOG" || true; }

# ── Case A: fresh commit touching dashboard/src ───────────────────────────
echo "Case A: fresh commit touching dashboard/src"
PRE=$(git rev-parse HEAD)
echo "// v1" > dashboard/src/html/glossary.js
git commit -q -am "refresh glossary"
run_block "$PRE"
ok "block exits 0 under set -euo pipefail" [ "$RC" -eq 0 ]
ok "box printed" contains "$OUT" 'DASHBOARD SOURCE COMMITTED BUT NOT DEPLOYED'
ok "box names make deploy" contains "$OUT" 'make deploy'
ok "box names the touched file" contains "$OUT" 'dashboard/src/html/glossary.js'
ok "exactly one pipeline_step deploy_needed emitted" [ "$(emit_count)" -eq 1 ]
ok "emission names the touched file" grep -q 'glossary.js' "$EMIT_LOG"
printf '%s\n' "$OUT" | sed 's/^/    | /'

# ── Case B: fresh commit not touching dashboard/src ───────────────────────
echo "Case B: fresh commit not touching dashboard/src"
PRE=$(git rev-parse HEAD)
echo "more" >> README.md
git commit -q -am "readme only"
run_block "$PRE"
ok "block exits 0" [ "$RC" -eq 0 ]
not_ok "no box" contains "$OUT" 'NOT DEPLOYED'
ok "no output at all" [ -z "$OUT" ]
ok "no new emission (still 1)" [ "$(emit_count)" -eq 1 ]

# ── Case C: nothing to commit, HEAD is an older dashboard/src commit ─────
echo "Case C: nothing to commit while HEAD touched dashboard/src (s903 defect)"
echo "// v2" > dashboard/src/html/glossary.js
git commit -q -am "refresh glossary again"
PRE=$(git rev-parse HEAD)   # Phase D saw this HEAD and had nothing to commit
run_block "$PRE"
ok "block exits 0" [ "$RC" -eq 0 ]
not_ok "no box when Phase D committed nothing" contains "$OUT" 'NOT DEPLOYED'
ok "no new emission (still 1)" [ "$(emit_count)" -eq 1 ]
# Show the defect is real: the pre-s903 predicate (read HEAD unconditionally)
# would have fired on this HEAD.
HEAD_TOUCHES=$(git diff-tree --no-commit-id --name-only -r HEAD -- dashboard/src | grep -c . || true)
ok "planted: HEAD does touch dashboard/src, so an unconditional HEAD read would re-warn" [ "$HEAD_TOUCHES" -eq 1 ]

# ── Case D: inside the autonomous loop ────────────────────────────────────
echo "Case D: dashboard/src commit inside the autonomous loop (legacy main mode)"
PRE=$(git rev-parse HEAD)
echo "// v3" > dashboard/src/html/glossary.js
git commit -q -am "refresh glossary in loop"
touch .session-loop-state.json
PHYSPROOF_LOOP_PUBLISH=main run_block "$PRE"
rm -f .session-loop-state.json
ok "block exits 0" [ "$RC" -eq 0 ]
ok "one-line loop note" contains "$OUT" 'loop_publish will deploy'
not_ok "no box inside the loop" contains "$OUT" 'NOT DEPLOYED'
ok "no emission inside the loop (still 1)" [ "$(emit_count)" -eq 1 ]

# ── Case E: inside the autonomous loop, default branch mode ──────────────
echo "Case E: dashboard/src commit inside the autonomous loop (branch mode)"
PRE=$(git rev-parse HEAD)
echo "// v4" > dashboard/src/html/glossary.js
git commit -q -am "refresh glossary in loop, branch mode"
touch .session-loop-state.json
PHYSPROOF_LOOP_PUBLISH= run_block "$PRE"
rm -f .session-loop-state.json
ok "block exits 0" [ "$RC" -eq 0 ]
ok "one-line note: deploy follows the PR merge" contains "$OUT" 'deploy after the loop pull request merges'
not_ok "branch mode does not claim loop_publish deploys" contains "$OUT" 'loop_publish will deploy'
not_ok "no box inside the loop" contains "$OUT" 'NOT DEPLOYED'
ok "no emission inside the loop (still 1)" [ "$(emit_count)" -eq 1 ]

echo ""
echo "deploy-notice: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
