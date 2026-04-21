#!/bin/bash
# rotate-activity-log.sh — Cap JOURNAL/activity.log size proactively.
#
# Called from start-session.sh Step 0 (before freshness watchdog) and from
# session-loop.sh resume to prevent unbounded growth between `make end` runs.
#
# Default cap: 10000 lines (~200KB). Archive oldest 70% to monthly file.
# Override via ACTIVITY_LOG_MAX environment variable.

set -uo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
LOG="$PROJECT_DIR/JOURNAL/activity.log"
MAX_LINES="${ACTIVITY_LOG_MAX:-10000}"

[ -f "$LOG" ] || exit 0

LINES=$(wc -l < "$LOG" 2>/dev/null || echo 0)
[ "$LINES" -le "$MAX_LINES" ] && exit 0

KEEP=$((MAX_LINES * 3 / 10))  # keep latest 30%
ARCHIVE_N=$((LINES - KEEP))
MONTH=$(date +%Y-%m)
ARCHIVE_DIR="$PROJECT_DIR/JOURNAL/activity-archive"
ARCHIVE_FILE="$ARCHIVE_DIR/activity-$MONTH.log"

mkdir -p "$ARCHIVE_DIR"
head -n "$ARCHIVE_N" "$LOG" >> "$ARCHIVE_FILE" 2>/dev/null
TMP=$(mktemp)
tail -n "$KEEP" "$LOG" > "$TMP" 2>/dev/null
mv "$TMP" "$LOG"

echo "  activity.log rotated: kept $KEEP lines, archived $ARCHIVE_N to $ARCHIVE_FILE"
printf '[%s] log_rotate | archived %d lines, kept %d\n' "$(date '+%H:%M:%S')" "$ARCHIVE_N" "$KEEP" >> "$LOG"
