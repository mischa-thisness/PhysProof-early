#!/bin/bash
# lake-build.sh — Central wrapper for all lake build invocations.
#
# Always runs with -v (verbose) and saves full output to .last-build-output.
# All arguments are forwarded to `lake build`.
# After build completes, emits chunked raw logs and an interpreted summary
# to the live dashboard via emit.sh.
#
# Usage:
#   bash scripts/lake-build.sh                          # full project build
#   bash scripts/lake-build.sh PhysProof.Module.Name    # single module
#   bash scripts/lake-build.sh PhysProof.Module.Name :olean  # specific facet
#
# Environment:
#   LAKE_BUILD_LOG  — override log path (default: .last-build-output)
#   LAKE_QUIET=1    — suppress verbose flag (still saves log)
#   LAKE_NO_EMIT=1  — skip dashboard emission (useful for nested calls)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="${LAKE_BUILD_LOG:-.last-build-output}"

VERBOSE_FLAG="-v"
if [ "${LAKE_QUIET:-}" = "1" ]; then
    VERBOSE_FLAG=""
fi

# Run lake build with verbose output, tee to log file, preserve exit code
lake build $VERBOSE_FLAG "$@" 2>&1 | tee "$LOG_FILE"
BUILD_EXIT=${PIPESTATUS[0]}

# --- Emit to live dashboard ---
if [ "${LAKE_NO_EMIT:-}" = "1" ]; then
    exit $BUILD_EXIT
fi

EMIT="$SCRIPT_DIR/emit.sh"
if [ ! -f "$EMIT" ] || [ ! -f .env ]; then
    exit $BUILD_EXIT
fi

# Derive module label from first argument (or "full" for whole project)
MODULE_LABEL="${1:-full}"
# Strip PhysProof. prefix for cleaner display
MODULE_LABEL="${MODULE_LABEL#PhysProof.}"

# Emit raw log chunks — last 50 lines, split into <=450 char chunks, max 10 events
# Uses fold to wrap long lines, then batches into multi-line chunks
{
    tail -50 "$LOG_FILE" 2>/dev/null | while IFS= read -r line; do
        # Truncate individual lines to 200 chars to keep chunks readable
        printf '%.200s\n' "$line"
    done
} | {
    CHUNK=""
    CHUNK_LINES=0
    while IFS= read -r line; do
        CANDIDATE="$CHUNK"
        if [ -n "$CANDIDATE" ]; then
            CANDIDATE="${CANDIDATE}
${line}"
        else
            CANDIDATE="$line"
        fi
        # If adding this line exceeds ~440 chars, emit current chunk and start new one
        if [ ${#CANDIDATE} -gt 440 ]; then
            if [ -n "$CHUNK" ]; then
                "$EMIT" lakebuild "raw:$MODULE_LABEL" "$CHUNK" 2>/dev/null || true
            fi
            CHUNK="$line"
            CHUNK_LINES=1
        else
            CHUNK="$CANDIDATE"
            CHUNK_LINES=$((CHUNK_LINES + 1))
        fi
    done
    # Emit final chunk
    if [ -n "$CHUNK" ]; then
        "$EMIT" lakebuild "raw:$MODULE_LABEL" "$CHUNK" 2>/dev/null || true
    fi
} 2>/dev/null

# Emit interpreted summary
ERRORS=$(grep -c "error:" "$LOG_FILE" 2>/dev/null || echo 0)
WARNINGS=$(grep -c "warning:" "$LOG_FILE" 2>/dev/null || echo 0)
SORRYS=$(grep -c "uses 'sorry'" "$LOG_FILE" 2>/dev/null || echo 0)
LINES=$(wc -l < "$LOG_FILE" 2>/dev/null || echo 0)

if [ "$BUILD_EXIT" -eq 0 ]; then
    "$EMIT" lakebuild "$MODULE_LABEL" "PASS ($LINES lines, $WARNINGS warnings, $SORRYS sorry)" 2>/dev/null || true
else
    # Include first 3 error lines in the summary
    ERR_SAMPLE=$(grep "error:" "$LOG_FILE" 2>/dev/null | head -3 | tr '\n' ' | ' | head -c 350)
    "$EMIT" lakebuild "$MODULE_LABEL" "FAIL $ERRORS errors: $ERR_SAMPLE" 2>/dev/null || true
fi

exit $BUILD_EXIT
