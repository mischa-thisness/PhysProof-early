#!/bin/bash
# SessionStart hook: prune worktrees older than 24 hours
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

count=0
now=$(date +%s)
threshold=$((24 * 3600))

while IFS= read -r wt_path; do
    [ -z "$wt_path" ] && continue
    [ ! -d "$wt_path" ] && continue
    wt_age=$(( now - $(stat -c%Y "$wt_path" 2>/dev/null || echo "$now") ))
    if [ "$wt_age" -gt "$threshold" ]; then
        git worktree remove --force "$wt_path" 2>/dev/null || rm -rf "$wt_path"
        count=$((count + 1))
    fi
done < <(git worktree list 2>/dev/null | grep '\.claude/worktrees/' | awk '{print $1}')

# Clean orphaned branches
while IFS= read -r branch; do
    [ -z "$branch" ] && continue
    branch=$(echo "$branch" | xargs)
    git branch -D "$branch" 2>/dev/null && count=$((count + 1))
done < <(git branch 2>/dev/null | grep 'worktree-agent' | while read -r b; do
    b=$(echo "$b" | xargs)
    git worktree list 2>/dev/null | grep -q "$b" || echo "$b"
done)

if [ "$count" -gt 0 ]; then
    echo "{\"systemMessage\": \"Pruned $count stale worktrees/branches (>24h old)\"}"
fi
