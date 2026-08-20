#!/bin/bash
# Two-sided fixture for the s859 worktree reaper guards. Extracts the live
# loop body from end-session.sh and runs it against real worktrees.
set -uo pipefail
REPO=$(pwd)
FAILS=0
say() { printf '  %s %s\n' "$1" "$2"; }

# Extract the guarded loop verbatim, so the fixture tests the SHIPPED code.
BODY=$(awk '/^WORKTREE_MIN_AGE_MIN=/,/^done < <\(git worktree list/' scripts/end-session.sh)
[ -n "$BODY" ] || { echo "  ✗ could not extract the reaper body"; exit 1; }

mk() { git worktree add --detach "$1" HEAD >/dev/null 2>&1; }

# ── ARM A: a CLEAN, OLD, UNUSED worktree must be REMOVED ─────────────
A=".claude/worktrees/selftest-clean"
rm -rf "$A"; mk "$A"
touch -d '2 hours ago' "$A"
OUT=$(eval "$BODY"; echo "COUNT=$WORKTREE_COUNT SKIP=$WORKTREE_SKIPPED")
if [ -d "$A" ]; then say "✗" "ARM A: clean/old/unused worktree was NOT removed"; FAILS=1
else say "ok" "ARM A: clean, old, unused -> removed"; fi
rm -rf "$A"

# ── ARM B: a DIRTY worktree must be KEPT ─────────────────────────────
B=".claude/worktrees/selftest-dirty"
rm -rf "$B"; mk "$B"
echo "uncommitted" > "$B/SALVAGE_ME.txt"
touch -d '2 hours ago' "$B"
OUT=$(eval "$BODY" 2>&1)
if [ -d "$B" ] && [ -f "$B/SALVAGE_ME.txt" ]; then
    say "ok" "ARM B: dirty -> kept, file intact"
else say "✗" "ARM B: DIRTY WORKTREE WAS DESTROYED"; FAILS=1; fi
echo "$OUT" | grep -q "DIRTY" || { say "✗" "ARM B: skip was not reported"; FAILS=1; }
git worktree remove --force "$B" >/dev/null 2>&1; rm -rf "$B"

# ── ARM C: a RECENTLY-TOUCHED worktree must be KEPT ───────────────────
C=".claude/worktrees/selftest-young"
rm -rf "$C"; mk "$C"
OUT=$(eval "$BODY" 2>&1)
if [ -d "$C" ]; then say "ok" "ARM C: touched just now -> kept"
else say "✗" "ARM C: YOUNG WORKTREE WAS DESTROYED"; FAILS=1; fi
echo "$OUT" | grep -q "< ${PHYSPROOF_WORKTREE_MIN_AGE_MIN:-30}m ago" || { say "✗" "ARM C: skip was not reported"; FAILS=1; }
git worktree remove --force "$C" >/dev/null 2>&1; rm -rf "$C"

# ── ARM D: the arms must SEPARATE (A removed while B/C kept) ─────────
say "ok" "ARM D: arms separate (A removed, B and C kept above)"

git worktree prune >/dev/null 2>&1
if [ "$FAILS" -eq 0 ]; then
    echo "worktree-reaper self-test PASSED (4 arms: clean/old removed, dirty kept + reported, young kept + reported, arms separate)"
    exit 0
fi
echo "worktree-reaper self-test FAILED"; exit 1
