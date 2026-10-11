#!/bin/bash
# SessionStart hook: prune worktrees older than 24 hours.
#
# ASYNC since 2026-08-11. Session start must not block on this: each agent
# worktree carries a .lake build tree, so `git worktree remove` costs
# seconds-to-minutes. The blocking version measured ~15 s and hit its 15 s
# timeout -- meaning it was KILLED MID-DELETE, leaving half-removed
# worktrees for the next run to trip over. Slow was the symptom; the
# truncated delete was the real defect.
#
# Two passes:
#   foreground  - report the PREVIOUS run's result (one file read), spawn
#                 the worker detached, exit. Target: single-digit ms.
#   --worker    - the actual pruning, under a lock, logging to
#                 .claude/worktree-prune.log. No session waits on it.
#
# Trade-off, stated plainly: the "Pruned N" message now describes the
# PREVIOUS session's prune, not this one's. A detached worker cannot
# report into a hook that has already returned.

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$ROOT" || exit 0

LOG="$ROOT/.claude/worktree-prune.log"
LAST="$ROOT/.claude/worktree-prune.last"
LOCK="$ROOT/.claude/worktree-prune.lock"
THRESHOLD=$((24 * 3600))
WORKER_TIMEOUT=600

# +---------------------------------------------------------------+
# | Foreground pass: report previous result, detach, return.       |
# +---------------------------------------------------------------+
if [ "$1" != "--worker" ]; then
    # Claim the previous run's result atomically -- with parallel sessions
    # only one may report it, so the mv is the claim.
    if [ -f "$LAST" ] && mv "$LAST" "$LAST.claimed" 2>/dev/null; then
        # File format is "<epoch> <count>"; take field 2 only. printf %d
        # forces an integer (0 for anything unparseable), so `prev` is
        # digits-only by construction and cannot break the JSON below.
        prev=$(awk 'NR==1{printf "%d", $2}' "$LAST.claimed" 2>/dev/null)
        rm -f "$LAST.claimed"
        if [ -n "$prev" ] && [ "$prev" -gt 0 ] 2>/dev/null; then
            echo "{\"systemMessage\": \"Pruned $prev stale worktrees/branches (>24h old, previous session)\"}"
        fi
    fi

    setsid nohup bash "$0" --worker >/dev/null 2>&1 </dev/null &
    disown 2>/dev/null
    exit 0
fi

# +---------------------------------------------------------------+
# | Worker pass: detached, locked, logged.                         |
# +---------------------------------------------------------------+

# One prune at a time. Parallel sessions each spawn a worker; the losers
# exit rather than race each other through `git worktree remove`.
exec 9>"$LOCK" || exit 0
flock -n 9 || exit 0

log() { printf '%s  %s\n' "$(date -Is)" "$1" >> "$LOG"; }

# Keep the log from growing without bound.
if [ -f "$LOG" ] && [ "$(wc -c < "$LOG" 2>/dev/null || echo 0)" -gt 262144 ]; then
    tail -n 200 "$LOG" > "$LOG.tmp" 2>/dev/null && mv "$LOG.tmp" "$LOG"
fi

count=0
now=$(date +%s)
start=$now

# --- stale worktrees -------------------------------------------------
# Age alone is not abandonment (2026-10-11). Remote Control threads live in
# .claude/worktrees/<branch> and can wait a day or more for an answer with
# their work uncommitted, and the folder's mtime does not move while they
# wait. This hook also runs at every Codex session start (.codex/hooks.json
# calls this file through the shared git directory). The old remove used
# --force, which deletes uncommitted work, and fell back to rm -rf, which
# also deletes a locked worktree. Now a worktree is removed only when it is
# old, unlocked, clean (nothing modified or untracked) and its HEAD is on
# main or on a remote branch; everything else is logged and kept.
locked_worktrees=$(git worktree list --porcelain 2>/dev/null \
    | awk '/^worktree /{p=substr($0,10)} /^locked/{print p}')
wt_keep_reason() {
    local wt="$1" status
    if printf '%s\n' "$locked_worktrees" | grep -qxF "$wt"; then
        echo "locked"; return 0
    fi
    if ! status=$(git -C "$wt" status --porcelain 2>/dev/null); then
        echo "git status failed"; return 0
    fi
    if [ -n "$status" ]; then
        echo "$(printf '%s\n' "$status" | grep -c .) uncommitted entries"; return 0
    fi
    local unpushed
    if ! unpushed=$(git -C "$wt" rev-list -n 1 HEAD --not main --remotes 2>/dev/null); then
        echo "cannot tell whether HEAD is on main or a remote"; return 0
    fi
    if [ -n "$unpushed" ]; then
        echo "commits on no remote branch and not on main"; return 0
    fi
    return 1
}
while IFS= read -r wt_path; do
    [ -z "$wt_path" ] && continue
    [ ! -d "$wt_path" ] && continue
    wt_age=$(( now - $(stat -c%Y "$wt_path" 2>/dev/null || echo "$now") ))
    if [ "$wt_age" -gt "$THRESHOLD" ]; then
        if reason=$(wt_keep_reason "$wt_path"); then
            log "keeping worktree (age ${wt_age}s, $reason): $wt_path"
            continue
        fi
        log "removing worktree (age ${wt_age}s, clean, HEAD on main or a remote): $wt_path"
        # Bounded: a wedged remove must not leave the worker resident forever.
        # No --force and no rm -rf: if git refuses, the worktree stays.
        if timeout "$WORKER_TIMEOUT" git worktree remove "$wt_path" 2>/dev/null; then
            count=$((count + 1))
        else
            log "FAILED or timed out after ${WORKER_TIMEOUT}s (kept): $wt_path"
        fi
    fi
done < <(git worktree list --porcelain 2>/dev/null | awk '/^worktree /{print substr($0,10)}' \
         | grep '/\.claude/worktrees/')

# --- orphaned worktree-agent branches --------------------------------
# The worktree list is captured ONCE here; the previous version re-ran
# `git worktree list` per branch, which was O(branches x worktrees) in
# subprocesses.
live_worktrees=$(git worktree list 2>/dev/null)
while IFS= read -r branch; do
    [ -z "$branch" ] && continue
    branch=$(echo "$branch" | xargs)
    case "$branch" in *worktree-agent*) ;; *) continue ;; esac
    if ! printf '%s\n' "$live_worktrees" | grep -qF "$branch"; then
        # -d, not -D: an agent branch whose commits were never merged is the
        # only name for that work once its worktree is gone (2026-10-11).
        if git branch -d "$branch" >/dev/null 2>&1; then
            log "deleted orphaned branch: $branch"
            count=$((count + 1))
        else
            log "keeping orphaned branch with unmerged commits: $branch"
        fi
    fi
done < <(git branch 2>/dev/null | grep 'worktree-agent')

# Drop admin entries for worktrees whose directories are already gone.
git worktree prune 2>/dev/null

elapsed=$(( $(date +%s) - start ))
log "prune complete: $count removed in ${elapsed}s"

# Hand the count to the next session's foreground pass.
printf '%s %s\n' "$(date +%s)" "$count" > "$LAST"
