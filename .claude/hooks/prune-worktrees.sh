#!/bin/bash
# SessionStart inventory only; the historical hook path remains compatible.
# Both default invocation and the old --worker argument are synchronous and
# read-only. Cleanup requires explicit owner review after preservation and
# handoff. Worktree age, clean status, and merged branches never authorize
# automatic deletion. Do not consume old prune state or start a worker.

inventory=$(GIT_OPTIONAL_LOCKS=0 git worktree list --porcelain 2>/dev/null) || exit 0
count=0
while IFS= read -r record; do
    case "$record" in
        "worktree "*) count=$((count + 1)) ;;
    esac
done <<< "$inventory"

printf '{"systemMessage":"Worktree inventory: %s registered checkouts retained. Automatic worktree and branch cleanup is disabled; cleanup requires explicit owner review after preservation and handoff."}\n' "$count"
