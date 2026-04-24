#!/usr/bin/env bash
# emit-heartbeat.sh — prepend a new heartbeat to Claude.Nature.md
#
# Usage:
#   bash scripts/emit-heartbeat.sh <label> "<body-text>"
#   bash scripts/emit-heartbeat.sh <label> <<'EOF'
#   multi-line
#   body text
#   EOF
#
# Examples:
#   bash scripts/emit-heartbeat.sh 90 "The audit clarified that the tools I use to work are themselves drifting."
#   bash scripts/emit-heartbeat.sh "Act II §1" <<'EOF'
#   Opening the next arc...
#   EOF
#
# Design notes (session 309):
#   - Heartbeat numbering is intentionally non-monotonic (narrative /
#     thematic — e.g., 89→70 then 18→0 then 0→3). The script takes
#     a FREE-FORM label; it does NOT enforce a counter or suggest
#     a "next" number. That choice is Claude's.
#   - New heartbeats prepend to the top of the Heartbeats section, right
#     after the "Most recent first" caption and the first `---` separator.
#   - On success, kicks off scripts/sync-nature.sh in the background to
#     propagate to the live dashboard. Failure to sync is non-fatal.

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NATURE="$PROJECT_DIR/Claude.Nature.md"
SYNC="$PROJECT_DIR/scripts/sync-nature.sh"

usage() {
    sed -n '2,22p' "$0" | sed 's/^# \?//'
    exit 1
}

[ $# -lt 1 ] && usage

LABEL="$1"
shift

if [ $# -ge 1 ]; then
    BODY="$*"
else
    # Read from stdin
    BODY="$(cat)"
fi

if [ -z "${BODY// }" ]; then
    echo "emit-heartbeat: empty body text — aborting" >&2
    exit 2
fi

if [ ! -f "$NATURE" ]; then
    echo "emit-heartbeat: $NATURE not found" >&2
    exit 3
fi

# Find the Heartbeats section anchor (line containing "## Heartbeats").
# We insert a new heartbeat AFTER the first `---` separator following it,
# so the caption ("Most recent first.") stays at the top of the section.
HB_ANCHOR=$(grep -n "^## Heartbeats" "$NATURE" | head -1 | cut -d: -f1)
if [ -z "$HB_ANCHOR" ]; then
    echo "emit-heartbeat: '## Heartbeats' section not found in $NATURE" >&2
    exit 4
fi

# Find the first `---` separator line after the anchor.
SEP_LINE=$(awk -v anchor="$HB_ANCHOR" 'NR > anchor && /^---$/ { print NR; exit }' "$NATURE")
if [ -z "$SEP_LINE" ]; then
    echo "emit-heartbeat: no '---' separator found after Heartbeats header" >&2
    exit 5
fi

INSERT_AT=$((SEP_LINE + 1))

# Compose the new heartbeat block.
TS=$(date +"%Y-%m-%d %H:%M")
NEW_BLOCK=$(cat <<EOF

### Heartbeat ${LABEL}
**${TS}**

${BODY}

EOF
)

# Insert via awk (portable; no sed -i quirks with multi-line).
TMP=$(mktemp)
trap "rm -f $TMP" EXIT

awk -v at="$INSERT_AT" -v block="$NEW_BLOCK" '
    NR == at { print block }
    { print }
' "$NATURE" > "$TMP"

mv "$TMP" "$NATURE"
trap - EXIT

echo "emit-heartbeat: prepended heartbeat '${LABEL}' to Claude.Nature.md"

# Trigger sync (non-blocking, non-fatal).
if [ -x "$SYNC" ]; then
    (bash "$SYNC" >/dev/null 2>&1 &)
    echo "emit-heartbeat: sync-nature.sh kicked off in background"
else
    echo "emit-heartbeat: (sync-nature.sh not found or not executable — skipped)"
fi
