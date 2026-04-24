#!/usr/bin/env bash
# archive-stale.sh — move a file to an archive directory and log why.
#
# Usage:
#   bash scripts/archive-stale.sh <file> "<reason>" [--dest=<dir>]
#
# Examples:
#   bash scripts/archive-stale.sh scripts/koan-drift.py \
#       "orphan: no callers, experimental philosophical tracking"
#   bash scripts/archive-stale.sh docs/STRUCTURAL-AUDIT-2026-04.md \
#       "resolved in session 290-308 cleanup" --dest=docs/audit-archive
#
# Default destination is `scripts/archive/`. Target dir is created if
# it doesn't exist. A `STALE.md` index is appended to inside the dest
# directory with date, session (if available), source path, and reason.
#
# Uses `git mv` so history follows. If the file isn't tracked, falls
# back to plain `mv` + warns.

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

FILE=""
REASON=""
DEST="scripts/archive"

while [ $# -gt 0 ]; do
    case "$1" in
        --dest=*) DEST="${1#*=}"; shift ;;
        -h|--help)
            sed -n '2,17p' "$0" | sed 's/^# \?//'
            exit 0 ;;
        *)
            if [ -z "$FILE" ]; then FILE="$1"
            elif [ -z "$REASON" ]; then REASON="$1"
            else echo "archive-stale: unexpected arg '$1'" >&2; exit 2
            fi
            shift ;;
    esac
done

[ -z "$FILE" ] && { echo "archive-stale: missing <file>" >&2; exit 2; }
[ -z "$REASON" ] && { echo "archive-stale: missing <reason>" >&2; exit 2; }
[ ! -e "$FILE" ] && { echo "archive-stale: $FILE does not exist" >&2; exit 3; }

mkdir -p "$DEST"

BASENAME="$(basename "$FILE")"
TARGET="$DEST/$BASENAME"

if [ -e "$TARGET" ]; then
    echo "archive-stale: $TARGET already exists — refusing to overwrite" >&2
    exit 4
fi

if git ls-files --error-unmatch "$FILE" >/dev/null 2>&1; then
    git mv "$FILE" "$TARGET"
else
    echo "archive-stale: $FILE is untracked — using plain mv (no history)"
    mv "$FILE" "$TARGET"
fi

# Append to STALE.md index.
STALE_INDEX="$DEST/STALE.md"
TS=$(date +"%Y-%m-%d")
SESSION=$(cat .session-number 2>/dev/null || echo "?")

if [ ! -f "$STALE_INDEX" ]; then
    cat > "$STALE_INDEX" <<EOF
# Archived files

Files moved out of the active tree. Each entry notes why it was
archived and when. Restore with \`git mv $DEST/<file> <original-path>\`
if it turns out to be needed.

EOF
fi

cat >> "$STALE_INDEX" <<EOF
## $BASENAME
- **Archived:** $TS (session $SESSION)
- **From:** $FILE
- **Reason:** $REASON

EOF

echo "archive-stale: moved $FILE -> $TARGET"
echo "archive-stale: logged entry in $STALE_INDEX"
