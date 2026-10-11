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
# Only isolation worktrees are pruned (2026-10-11): agent-* (Agent tool) and
# wf_* (workflow agents), the only kinds this hook has ever removed. Remote
# Control thread worktrees (.claude/worktrees/<name>) belong to the desktop
# app, can wait a day or more for an answer with work uncommitted, and are
# never touched here. The old remove used --force, which deletes uncommitted
# work, and fell back to rm -rf, which also deletes a locked worktree (three
# locked agent entries with no folder are left from that). Now an isolation
# worktree is removed, with a plain `git worktree remove`, only when it is
# idle for THRESHOLD, unlocked, not this session's own checkout, not any live
# process's working directory, has no worktree nested inside it, is clean
# (nothing modified or untracked, no ignored source files), and its HEAD is
# on main or a remote branch. Anything else is logged with the reason and
# kept. Every git call here skips optional locks, so it never rewrites the
# index of a worktree a live seat is committing in.
export GIT_OPTIONAL_LOCKS=0
porcelain=$(git worktree list --porcelain 2>/dev/null)
all_worktrees=$(printf '%s\n' "$porcelain" | awk '/^worktree /{print substr($0,10)}')
locked_worktrees=$(printf '%s\n' "$porcelain" \
    | awk '/^worktree /{p=substr($0,10)} /^locked/{print p}')
self_root=$(cd "$ROOT" && pwd -P)
process_cwds=$(for d in /proc/[0-9]*; do
    [ -O "$d" ] && readlink "$d/cwd" 2>/dev/null
done | sort -u)

# Newest of the folder's mtime and its git admin files (index, HEAD, reflog),
# which move on every git operation in the worktree.
wt_idle_seconds() {
    local wt="$1" gd newest m f
    newest=$(stat -c%Y "$wt" 2>/dev/null || echo "$now")
    gd=$(git -C "$wt" rev-parse --absolute-git-dir 2>/dev/null) || gd=""
    for f in "$gd/index" "$gd/HEAD" "$gd/logs/HEAD"; do
        [ -n "$gd" ] && [ -e "$f" ] || continue
        m=$(stat -c%Y "$f" 2>/dev/null || echo 0)
        [ "$m" -gt "$newest" ] && newest=$m
    done
    echo $(( now - newest ))
}

wt_keep_reason() {
    local wt="$1" real status ignored unpushed
    real=$(cd "$wt" && pwd -P)
    if printf '%s\n' "$locked_worktrees" | grep -qxF "$wt"; then
        echo "locked"; return 0
    fi
    case "$self_root/" in "$real"/*) echo "this session's own checkout"; return 0 ;; esac
    if printf '%s\n' "$process_cwds" | grep -q -e "^$real\$" -e "^$real/"; then
        echo "a live process works in it"; return 0
    fi
    if printf '%s\n' "$all_worktrees" | grep -qF "$wt/"; then
        echo "another worktree is nested inside it"; return 0
    fi
    if ! status=$(git -C "$wt" status --porcelain 2>/dev/null); then
        echo "git status failed"; return 0
    fi
    if [ -n "$status" ]; then
        echo "$(printf '%s\n' "$status" | grep -c .) uncommitted entries"; return 0
    fi
    # Ignored files are mostly regenerable (.lake, caches, state stamps), but
    # an ignored scratch source file (.work/Probe.lean) may be the only copy.
    ignored=$(git -C "$wt" status --porcelain --ignored --untracked-files=all -- . \
        ':!.lake' ':!.claude' ':!**/node_modules' ':!**/__pycache__' \
        ':!dashboard/dist' ':!dashboard/.wrangler' 2>/dev/null \
        | grep '^!! ' | grep -E '\.(lean|md|py|sh|js|mjs|ts|tex|svg|html)$' | head -3)
    if [ -n "$ignored" ]; then
        echo "ignored source files ($(printf '%s' "$ignored" | sed 's/^!! //' | tr '\n' ' '))"; return 0
    fi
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
    case "$(basename "$wt_path")" in agent-*|wf_*) ;; *) continue ;; esac
    wt_age=$(wt_idle_seconds "$wt_path")
    if [ "$wt_age" -gt "$THRESHOLD" ]; then
        if reason=$(wt_keep_reason "$wt_path"); then
            log "keeping worktree (idle ${wt_age}s, $reason): $wt_path"
            continue
        fi
        log "removing worktree (idle ${wt_age}s, clean, HEAD on main or a remote): $wt_path"
        # Bounded: a wedged remove must not leave the worker resident forever.
        # No --force and no rm -rf: if git refuses, the worktree stays.
        if timeout "$WORKER_TIMEOUT" git worktree remove "$wt_path" 2>/dev/null; then
            count=$((count + 1))
        else
            log "FAILED or timed out after ${WORKER_TIMEOUT}s (kept): $wt_path"
        fi
    fi
done < <(printf '%s\n' "$all_worktrees" | grep '/\.claude/worktrees/')

# --- orphaned worktree-agent branches --------------------------------
# A branch still checked out in some worktree is skipped. -d, not -D: an
# agent branch whose commits were never merged is the only name for that
# work once its worktree is gone (2026-10-11); git's refusal is logged.
while IFS='|' read -r branch wtpath; do
    [ -z "$branch" ] && continue
    case "$branch" in *worktree-agent*) ;; *) continue ;; esac
    [ -n "$wtpath" ] && continue
    if out=$(git branch -d "$branch" 2>&1); then
        log "deleted orphaned branch: $branch"
        count=$((count + 1))
    else
        log "keeping orphaned branch $branch: $(printf '%s' "$out" | head -1)"
    fi
done < <(git for-each-ref --format='%(refname:short)|%(worktreepath)' refs/heads/ 2>/dev/null)

# Drop admin entries for worktrees whose directories are already gone.
git worktree prune 2>/dev/null

elapsed=$(( $(date +%s) - start ))
log "prune complete: $count removed in ${elapsed}s"

# Hand the count to the next session's foreground pass.
printf '%s %s\n' "$(date +%s)" "$count" > "$LAST"
