#!/bin/bash
# lake-build.sh — Central wrapper for all lake build invocations.
#
# Always runs with -v (verbose) and saves full output to .last-build-output.
# All arguments are forwarded to `lake build`.
# After build completes, emits chunked raw logs and an interpreted summary
# to the live dashboard via emit.sh.
#
# Concurrent build protection: uses a lockfile (.lake-build.lock) so that
# only one `lake build` runs at a time. If another build is already running,
# this script waits for it to finish and reuses its exit code + log output,
# avoiding redundant CPU/RAM usage from duplicate compilations.
# Target-aware caching: cached output is only reused if the build target matches.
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
#   LAKE_NO_LOCK=1  — skip lockfile (for nested calls that already hold the lock)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
LOG_FILE="${LAKE_BUILD_LOG:-.last-build-output}"
LOCK_FILE="$PROJECT_ROOT/.lake-build.lock"

VERBOSE_FLAG="-v"
if [ "${LAKE_QUIET:-}" = "1" ]; then
    VERBOSE_FLAG=""
fi

# ── Concurrent build protection ──────────────────────────────────────
# Uses flock(1) to serialize lake build invocations. If another build is
# already running, we wait (with periodic status messages) then reuse its
# output if the build artifacts are fresh enough.

if [ "${LAKE_NO_LOCK:-}" != "1" ]; then
    exec 9>"$LOCK_FILE"

    if ! flock -n 9 2>/dev/null; then
        # Another build is running — find its PID and wait
        OTHER_PID=$(flock -n 9 echo "free" 2>/dev/null || lsof -t "$LOCK_FILE" 2>/dev/null | head -1 || echo "?")
        echo "lake-build.sh: another build is running (lock held). Waiting..." >&2

        # Wait for the lock with a timeout (10 minutes max, matching lake's typical build time)
        WAIT_START=$(date +%s)
        if ! flock -w 600 9 2>/dev/null; then
            echo "lake-build.sh: timed out waiting for lock after 600s. Proceeding anyway." >&2
            # Fall through — run the build even without the lock
        else
            # Lock acquired — the other build finished
            WAIT_ELAPSED=$(( $(date +%s) - WAIT_START ))
            echo "lake-build.sh: lock acquired after ${WAIT_ELAPSED}s wait." >&2

            # If the log file was updated recently (within last 30s), the previous
            # build just finished — reuse its result instead of rebuilding.
            # Also verify the target argument matches to avoid reusing output
            # from a different module build.
            TARGET_FILE="${LOG_FILE}.target"
            CURRENT_TARGET="$*"
            if [ -f "$LOG_FILE" ]; then
                LOG_AGE=$(( $(date +%s) - $(stat -c %Y "$LOG_FILE" 2>/dev/null || echo 0) ))
                PREV_TARGET=""
                [ -f "$TARGET_FILE" ] && PREV_TARGET=$(cat "$TARGET_FILE" 2>/dev/null || echo "")
                if [ "$LOG_AGE" -lt 30 ] && [ "$CURRENT_TARGET" = "$PREV_TARGET" ]; then
                    echo "lake-build.sh: reusing output from build that just finished (${LOG_AGE}s ago, target='${CURRENT_TARGET:-full}')." >&2
                    cat "$LOG_FILE"
                    # Infer exit code from log content
                    if grep -q "error:" "$LOG_FILE" 2>/dev/null; then
                        BUILD_EXIT=1
                    else
                        BUILD_EXIT=0
                    fi
                    # Release lock and skip to emit
                    exec 9>&-
                    # Jump past the build step
                    SKIP_BUILD=true
                elif [ "$LOG_AGE" -lt 30 ]; then
                    echo "lake-build.sh: previous build was for '${PREV_TARGET:-full}', current target is '${CURRENT_TARGET:-full}' — rebuilding." >&2
                fi
            fi
        fi
    fi
fi

# Run lake build (unless we're reusing a previous result)
if [ "${SKIP_BUILD:-}" != "true" ]; then
    # Record the target argument so cached output can be matched
    printf '%s' "$*" > "${LOG_FILE}.target"
    lake build ${VERBOSE_FLAG:+"$VERBOSE_FLAG"} "$@" 2>&1 | tee "$LOG_FILE"
    BUILD_EXIT=${PIPESTATUS[0]}

    # Release lock
    [ "${LAKE_NO_LOCK:-}" != "1" ] && exec 9>&- || true
fi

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

# Count errors/warnings/sorrys/lines from the log.
# `grep -c` exits 1 on zero matches; plain `|| echo 0` would append a second
# "0" to the already-printed "0", producing a two-line value that rendered
# as "0 0 sorry" in the dashboard summary. Swallow the exit code with
# `|| true` instead, then default via parameter expansion.
ERRORS=$(grep -c "error:" "$LOG_FILE" 2>/dev/null || true)
WARNINGS=$(grep -c "warning:" "$LOG_FILE" 2>/dev/null || true)
SORRYS=$(grep -c "uses 'sorry'" "$LOG_FILE" 2>/dev/null || true)
LINES=$(wc -l < "$LOG_FILE" 2>/dev/null || true)
ERRORS=${ERRORS:-0}
WARNINGS=${WARNINGS:-0}
SORRYS=${SORRYS:-0}
LINES=${LINES:-0}

# Raw log chunks flood the live feed with ~20-25 near-identical events per
# invocation. Only emit them when the build actually failed (where they help
# diagnose) or when LAKE_ALWAYS_EMIT_RAW=1 is set. Successful builds emit
# the PASS summary only.
if [ "$BUILD_EXIT" -ne 0 ] || [ "${LAKE_ALWAYS_EMIT_RAW:-}" = "1" ]; then
    {
        tail -50 "$LOG_FILE" 2>/dev/null | while IFS= read -r line; do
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
        if [ -n "$CHUNK" ]; then
            "$EMIT" lakebuild "raw:$MODULE_LABEL" "$CHUNK" 2>/dev/null || true
        fi
    } 2>/dev/null
fi

# Emit interpreted summary (single event per invocation).
if [ "$BUILD_EXIT" -eq 0 ]; then
    "$EMIT" lakebuild "$MODULE_LABEL" "PASS ($LINES lines, $WARNINGS warnings, $SORRYS sorry)" 2>/dev/null || true
else
    ERR_SAMPLE=$(grep "error:" "$LOG_FILE" 2>/dev/null | head -3 | tr '\n' ' | ' | head -c 350)
    "$EMIT" lakebuild "$MODULE_LABEL" "FAIL $ERRORS errors: $ERR_SAMPLE" 2>/dev/null || true
fi

exit $BUILD_EXIT
