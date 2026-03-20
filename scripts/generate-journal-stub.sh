#!/bin/bash
# generate-journal-stub.sh — Auto-generate a session journal stub from git history
#
# Called by end-session.sh when no journal was written for the current session.
# Produces a minimal but useful journal from:
#   - Git log (commits since last session journal)
#   - Sorry scanner output (open/done counts)
#   - Modified .lean files
#
# Usage: bash scripts/generate-journal-stub.sh <session_number>

set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

SID_RAW=${1:?Usage: generate-journal-stub.sh <session_number>}
# Strip leading zeros to avoid octal interpretation
SID=$((10#$SID_RAW))
PADDED=$(printf "%03d" "$SID")
JOURNAL_FILE="JOURNAL/session-${PADDED}.md"
TODAY=$(date +%Y-%m-%d)

if [ -f "$JOURNAL_FILE" ]; then
    echo "Journal already exists: $JOURNAL_FILE"
    exit 0
fi

# Find the commit of the previous session journal
PREV_JOURNAL=$(ls -t JOURNAL/session-*.md 2>/dev/null | head -1 || echo "")
if [ -n "$PREV_JOURNAL" ]; then
    # Find the commit that last touched this file
    PREV_COMMIT=$(git log -1 --format="%H" -- "$PREV_JOURNAL" 2>/dev/null || echo "")
fi
PREV_COMMIT=${PREV_COMMIT:-HEAD~20}

# Collect agent commit messages (from merge commits and direct agent commits)
AGENT_LINES=""
while IFS= read -r line; do
    # Skip merge commits themselves, keep the agent commits
    if echo "$line" | grep -qE '^agent:|^session '; then
        AGENT_LINES="${AGENT_LINES}
- ${line}"
    fi
done < <(git log --oneline "${PREV_COMMIT}..HEAD" --no-merges 2>/dev/null | sed 's/^[a-f0-9]* //' || true)

# Count sorry changes
SORRY_LINE=$(python3 scripts/next-target.py 2>/dev/null | head -3 | grep 'Total:' || echo "Total: ? open | ? done")
OPEN=$(echo "$SORRY_LINE" | grep -oP 'Total: \K\d+' || echo "?")
DONE=$(echo "$SORRY_LINE" | grep -oP '\| \K\d+(?= done)' || echo "?")

# List modified .lean files
LEAN_FILES=$(git diff --name-only "${PREV_COMMIT}..HEAD" -- 'PhysProof/*.lean' 2>/dev/null | sort || true)
LEAN_COUNT=$(echo "$LEAN_FILES" | grep -c '\.lean$' 2>/dev/null || true)
LEAN_COUNT=${LEAN_COUNT:-0}

# Count agents from merge commits
AGENT_COUNT=$(git log --oneline "${PREV_COMMIT}..HEAD" 2>/dev/null | grep -c 'Merge branch.*worktree-agent' 2>/dev/null || true)
AGENT_COUNT=${AGENT_COUNT:-0}

# Build the parallel suffix
PARALLEL_SUFFIX=""
if [ "${AGENT_COUNT}" -gt 0 ] 2>/dev/null; then
    PARALLEL_SUFFIX=" (Parallel: ${AGENT_COUNT} agents)"
fi

# Generate the stub
cat > "$JOURNAL_FILE" << JOURNAL_EOF
# Session ${PADDED} — ${TODAY}${PARALLEL_SUFFIX}

## Goal
(Auto-generated stub — session journal was not written before \`make end\`.)

## What we proved
${AGENT_LINES:-"(No agent commits detected.)"}

## What we advanced but didn't complete
(See git log for details.)

## Session audit
- Run \`make integrity\` for full automated audit.

## Sorry status changes
Scanner: ${OPEN} open, ${DONE} done

## What should happen next
1. Review this session's changes and update sorry-db difficulty ratings.

## What worked / what didn't
(Auto-generated — review agent transcripts for details.)

## Proof patterns discovered
(Review agent transcripts for new patterns.)

## Difficulty calibration
(Review agent results vs expected difficulty.)

## Files modified
$(echo "$LEAN_FILES" | sed 's/^/- /' || echo "- (none detected)")

Total: ${LEAN_COUNT} .lean files modified.

## How this connects to the mass gap
(Auto-generated stub — please edit with session-specific connections.)
JOURNAL_EOF

echo "Generated journal stub: $JOURNAL_FILE"
echo "  ${AGENT_COUNT} agent commits detected, ${LEAN_COUNT} .lean files modified"
