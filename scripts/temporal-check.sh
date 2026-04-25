#!/usr/bin/env bash
# temporal-check.sh — capture temporal awareness at session start
#
# Writes .temporal-state.json with:
#   - current timestamp (ISO + human)
#   - last session end timestamp (from JOURNAL/activity.log)
#   - hours-since-last-session (wall-clock)
#   - budget window status (from activity.log limits events)
#   - day-of-week, calendar context
#
# Consumed by:
#   - compose-briefing.py (Temporal capsule — session 311+)
#   - governance-state.py (aggregator)
#   - session-loop.sh (resume vs cold-start decisions)
#
# Safe to run repeatedly. Idempotent. No side effects outside
# the state file.

set -uo pipefail
cd "$(git rev-parse --show-toplevel)"

STATE=".temporal-state.json"

now_iso=$(date -u '+%Y-%m-%dT%H:%M:%SZ')
now_human=$(date '+%Y-%m-%d %H:%M:%S %Z')
now_epoch=$(date '+%s')
dow=$(date '+%A')
date_only=$(date '+%Y-%m-%d')

# Find last session end: look for the most recent `session_end` pipeline event
# in activity.log, or failing that, the most recent `limits` line.
last_end_ts=""
last_end_epoch=0
if [ -f JOURNAL/activity.log ]; then
    # activity.log format: [HH:MM:SS] event_type | detail
    # We need date context — get the last file modification as an anchor.
    # Simpler: take the last line with timestamp; if wall-clock-ambiguous,
    # fall back to mtime of the file.
    last_line=$(tail -200 JOURNAL/activity.log 2>/dev/null | grep -E '^\[' | tail -1 || true)
    if [ -n "$last_line" ]; then
        # mtime approximation — activity.log updates on every emit,
        # so its mtime is within seconds of the last event.
        last_end_epoch=$(stat -c '%Y' JOURNAL/activity.log 2>/dev/null || echo 0)
        if [ "$last_end_epoch" -gt 0 ]; then
            last_end_ts=$(date -u -d "@$last_end_epoch" '+%Y-%m-%dT%H:%M:%SZ')
        fi
    fi
fi

# Hours since last session
hours_since="null"
gap_class="unknown"
if [ "$last_end_epoch" -gt 0 ]; then
    diff_sec=$((now_epoch - last_end_epoch))
    hours_since=$(awk -v s="$diff_sec" 'BEGIN { printf "%.2f", s/3600 }')
    # Classify the gap
    if [ "$diff_sec" -lt 1800 ]; then
        gap_class="active"       # < 30 min — same work stream
    elif [ "$diff_sec" -lt 14400 ]; then
        gap_class="warm"         # < 4 hr — same day
    elif [ "$diff_sec" -lt 86400 ]; then
        gap_class="overnight"    # < 24 hr — next session
    elif [ "$diff_sec" -lt 604800 ]; then
        gap_class="multi-day"    # < 1 week
    else
        gap_class="long-gap"     # 1+ week — expect context drift
    fi
fi

# Budget snapshot from activity.log
budget_used_pct="null"
budget_secs_left="null"
latest_limits=$(grep '^\[.*\] limits' JOURNAL/activity.log 2>/dev/null | tail -1 || true)
if [ -n "$latest_limits" ]; then
    five_h=$(echo "$latest_limits" | grep -oP '5h:\K[0-9]+/[0-9]+/[0-9]+' || true)
    if [ -n "$five_h" ]; then
        used=$(echo "$five_h" | cut -d/ -f1)
        cap=$(echo  "$five_h" | cut -d/ -f2)
        secs=$(echo "$five_h" | cut -d/ -f3)
        if [ "$cap" -gt 0 ] 2>/dev/null; then
            budget_used_pct=$((used * 100 / cap))
            budget_secs_left="$secs"
        fi
    fi
fi

# Session number (best effort — from JOURNAL/ or .session-number)
session_num="null"
if [ -f .session-number ]; then
    session_num=$(cat .session-number | tr -d '[:space:]')
elif ls JOURNAL/session-*.md >/dev/null 2>&1; then
    session_num=$(ls JOURNAL/session-*.md | sed 's/.*session-\([0-9]\+\).md/\1/' | sort -n | tail -1)
fi

# Commits since last session
commits_today=$(git log --since="24 hours ago" --oneline 2>/dev/null | wc -l)
commits_7d=$(git log   --since="7 days ago"    --oneline 2>/dev/null | wc -l)

# Write state file (compact JSON, machine-readable)
cat > "$STATE" <<EOF
{
  "version": 1,
  "captured_at": "$now_iso",
  "captured_at_human": "$now_human",
  "date": "$date_only",
  "day_of_week": "$dow",
  "last_session_end": $([ -n "$last_end_ts" ] && echo "\"$last_end_ts\"" || echo "null"),
  "hours_since_last_session": $hours_since,
  "gap_class": "$gap_class",
  "budget_used_pct": $budget_used_pct,
  "budget_secs_remaining": $budget_secs_left,
  "session_number": $session_num,
  "commits_24h": $commits_today,
  "commits_7d": $commits_7d
}
EOF

# Human-readable preview (only if stdout is a tty, avoids spam in pipelines)
if [ -t 1 ]; then
    echo "Temporal state captured → $STATE"
    echo "  Now:            $now_human ($dow)"
    if [ -n "$last_end_ts" ]; then
        echo "  Last session:   $last_end_ts ($gap_class — ${hours_since}h ago)"
    else
        echo "  Last session:   unknown"
    fi
    if [ "$budget_used_pct" != "null" ]; then
        mins=$((budget_secs_left / 60))
        echo "  Reset countdown: ${mins}m until refresh (${budget_used_pct}% of 5h window elapsed)"
    fi
    if [ "$session_num" != "null" ]; then
        echo "  Session:        $session_num"
    fi
    echo "  Commits:        $commits_today (24h) / $commits_7d (7d)"
fi
