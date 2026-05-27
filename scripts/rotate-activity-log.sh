#!/bin/bash
# rotate-activity-log.sh — Cap JOURNAL/activity.log size proactively.
#
# Called from start-session.sh Step 0 (before freshness watchdog) and from
# session-loop.sh resume to prevent unbounded growth between `make end` runs.
#
# Default cap: 10000 lines (~200KB). Archive oldest 70% to monthly file.
# Override via ACTIVITY_LOG_MAX environment variable.
#
# F2.1 (META/journal-system-deep-audit-2026-05-27.md): event-aligned cut.
# The activity log is multi-line per event (SVG payloads, multi-line JSON).
# Cutting at an arbitrary line splits the cut event across the archive
# boundary, leaving the live log starting mid-record (e.g. with an
# unclosed JSON line). Consumers using `^\[HH:MM:SS\]` openers as event
# delimiters silently underreport. The fix below finds the nearest
# `^\[..:..:..\]` opener at-or-before the requested cut point and aligns
# the boundary there, preserving event integrity on both sides.
#
# Also: F2.1 preserves an "anchor tail" of the most recent K events in
# the live log even when nothing else changes, so tail-grep queries
# (e.g. autogen reading proved events for journal-stub gating) continue
# to see real cognitive events after rotation.

set -uo pipefail

PROJECT_DIR="${PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
LOG="$PROJECT_DIR/JOURNAL/activity.log"
MAX_LINES="${ACTIVITY_LOG_MAX:-10000}"

[ -f "$LOG" ] || exit 0

LINES=$(wc -l < "$LOG" 2>/dev/null || echo 0)
[ "$LINES" -le "$MAX_LINES" ] && exit 0

KEEP=$((MAX_LINES * 3 / 10))  # keep latest 30%
TARGET_CUT=$((LINES - KEEP))
MONTH=$(date +%Y-%m)
ARCHIVE_DIR="$PROJECT_DIR/JOURNAL/activity-archive"
ARCHIVE_FILE="$ARCHIVE_DIR/activity-$MONTH.log"
mkdir -p "$ARCHIVE_DIR"

# Find the nearest event-opener line at-or-after TARGET_CUT. Anchors:
#   [HH:MM:SS]            — short timestamp prefix (the common form)
#   [YYYY-MM-DDTHH:MM:SS] — ISO timestamp prefix (heartbeat lines etc.)
# Pick the first such line >= TARGET_CUT so the archive ends BEFORE
# that line and the live log starts ON that line — both sides
# event-aligned.
CUT_LINE=$(awk -v target="$TARGET_CUT" '
    /^\[[0-9][0-9]:[0-9][0-9]:[0-9][0-9]\]/ || /^\[[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]/ {
        if (NR >= target) { print NR; exit }
    }
' "$LOG")

if [ -z "$CUT_LINE" ] || [ "$CUT_LINE" -le 1 ] 2>/dev/null; then
    # No event opener found beyond the target — keep the whole file
    # rather than risk truncating mid-record.
    echo "  activity.log rotate: no event opener at/after line $TARGET_CUT — skipping rotation"
    exit 0
fi

ARCHIVE_N=$((CUT_LINE - 1))
KEEP_N=$((LINES - ARCHIVE_N))

# Archive the head [1 .. CUT_LINE-1], keep the tail [CUT_LINE .. end].
head -n "$ARCHIVE_N" "$LOG" >> "$ARCHIVE_FILE" 2>/dev/null
TMP=$(mktemp)
tail -n "+$CUT_LINE" "$LOG" > "$TMP" 2>/dev/null

# F2.1 — also preserve an anchor tail of the last 500 event-opener
# lines (and their continuations) from the archive so consumers
# parsing the live log keep seeing the most recent ~500 events even
# right after a large rotation. Only applied when the kept-tail is
# very small relative to MAX_LINES (i.e. the rotation reduced us hard).
ANCHOR_K=500
if [ "$KEEP_N" -lt "$ANCHOR_K" ] 2>/dev/null && [ -f "$ARCHIVE_FILE" ]; then
    # Pull the last ANCHOR_K event openers + their continuations from
    # the archive into a temp file and prepend to TMP.
    ANCHOR_TMP=$(mktemp)
    awk -v k="$ANCHOR_K" '
        /^\[[0-9][0-9]:[0-9][0-9]:[0-9][0-9]\]/ || /^\[[0-9]{4}-[0-9]{2}-[0-9]{2}T/ {
            opener_line[++oc] = NR
        }
        { all[NR] = $0; last = NR }
        END {
            cut_at = (oc > k) ? opener_line[oc - k + 1] : 1
            for (i = cut_at; i <= last; i++) print all[i]
        }
    ' "$ARCHIVE_FILE" > "$ANCHOR_TMP" 2>/dev/null

    # Prepend a separator + the anchor tail to the live log content.
    {
        printf '[%s] log_rotate | anchor-tail begin (last ~%d events restored)\n' \
            "$(date '+%H:%M:%S')" "$ANCHOR_K"
        cat "$ANCHOR_TMP"
        printf '[%s] log_rotate | anchor-tail end\n' "$(date '+%H:%M:%S')"
        cat "$TMP"
    } > "$TMP.with-anchor"
    mv "$TMP.with-anchor" "$TMP"
    rm -f "$ANCHOR_TMP"
fi

mv "$TMP" "$LOG"

echo "  activity.log rotated: kept $KEEP_N lines (event-aligned at line $CUT_LINE), archived $ARCHIVE_N to $ARCHIVE_FILE"
printf '[%s] log_rotate | archived %d lines, kept %d (event-aligned)\n' "$(date '+%H:%M:%S')" "$ARCHIVE_N" "$KEEP_N" >> "$LOG"
