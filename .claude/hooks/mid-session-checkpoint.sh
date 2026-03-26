#!/bin/bash
# Stop hook: mid-session checkpoint — warn if no progress detected
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

# Check session age from .session-briefing.md mtime
BRIEFING=".session-briefing.md"
[ ! -f "$BRIEFING" ] && exit 0

now=$(date +%s)
briefing_mtime=$(stat -c%Y "$BRIEFING" 2>/dev/null || echo "$now")
session_age_hours=$(( (now - briefing_mtime) / 3600 ))

# Only check if session is 2+ hours old
[ "$session_age_hours" -lt 2 ] && exit 0

# Count emitted events this session (proved events)
proved_count=0
if [ -f ".emit-stats-done" ]; then
    emit_mtime=$(stat -c%Y ".emit-stats-done" 2>/dev/null || echo 0)
    if [ "$emit_mtime" -gt "$briefing_mtime" ]; then
        # Stats were emitted after session started — session has activity
        exit 0
    fi
fi

# Check git log for commits since session start
commits_since=$(git log --since="$session_age_hours hours ago" --oneline 2>/dev/null | wc -l)

if [ "$commits_since" -eq 0 ]; then
    msg="Session checkpoint: ${session_age_hours}h elapsed, 0 commits, 0 emits. Consider pivoting strategy or targeting easier sorrys."
    echo "{\"systemMessage\": \"$msg\"}"
fi
