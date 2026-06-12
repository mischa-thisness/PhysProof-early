#!/bin/bash
# watch-build.sh — File watcher + incremental build + structured error output.
#
# Watches a single Lean module for changes and runs incremental builds.
# Provides structured error summaries with heartbeat tracking.
#
# Usage:
#   bash scripts/watch-build.sh Analysis.UnboundedOperator.PVMIntegration
#   bash scripts/watch-build.sh Analysis.UnboundedOperator.PVMIntegration --once
#   bash scripts/watch-build.sh --heartbeat-warn 400000   # warn at 400k heartbeats
#
# Features:
#   - Watches .lean file for changes (inotifywait)
#   - Runs only the target module build (not full project)
#   - Parses errors into structured summary (line, type, suggestion)
#   - Tracks compilation time trends (warns if exponentially slower)
#   - Heartbeat monitoring (warns before 500k limit)
#   - Emits build events to dashboard

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

MODULE=""
ONCE=false
HEARTBEAT_WARN=400000
BUILD_TIMES=()
MAX_TRACKED=10

# Parse flags with a while/case/shift loop. The old `for arg in "$@"` with a
# `shift` inside only worked when --heartbeat-warn happened to be $2; anywhere
# else HEARTBEAT_WARN ended up holding the flag string itself and the integer
# comparison against it later threw an error.
while [ $# -gt 0 ]; do
    case "$1" in
        --once)
            ONCE=true
            ;;
        --heartbeat-warn)
            if [ $# -ge 2 ]; then
                HEARTBEAT_WARN="$2"
                shift
            else
                HEARTBEAT_WARN=400000
            fi
            ;;
        *)
            if [ -z "$MODULE" ]; then
                MODULE="$1"
            fi
            ;;
    esac
    shift
done

if ! [[ "$HEARTBEAT_WARN" =~ ^[0-9]+$ ]]; then
    echo "ERROR: --heartbeat-warn requires a numeric value (got '$HEARTBEAT_WARN')"
    exit 64
fi

if [ -z "$MODULE" ]; then
    echo "Usage: bash scripts/watch-build.sh <Module.Path>"
    echo ""
    echo "Examples:"
    echo "  bash scripts/watch-build.sh Analysis.UnboundedOperator.PVMIntegration"
    echo "  bash scripts/watch-build.sh Physics.QFT.Axioms.WightmanAxioms --once"
    exit 1
fi

# Convert module path to file path
FILE_PATH="PhysProof/$(echo "$MODULE" | tr '.' '/')".lean
if [ ! -f "$FILE_PATH" ]; then
    echo "ERROR: File not found: $FILE_PATH"
    echo "Available modules:"
    find PhysProof -name '*.lean' | head -10 | sed 's|PhysProof/||; s|/|.|g; s|\.lean$||; s|^|  |'
    exit 1
fi

FULL_MODULE="PhysProof.$MODULE"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  WATCH BUILD: $MODULE"
echo "╠══════════════════════════════════════════════════════════════╣"
echo "║  File: $FILE_PATH"
echo "║  Target: lake build $FULL_MODULE"
echo "║  Heartbeat warn: $HEARTBEAT_WARN"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ── Parse build errors into structured format ──
parse_errors() {
    local build_output="$1"
    local error_count=0
    local warning_count=0

    echo ""
    echo "  ┌─ Build Results ──────────────────────────────────"

    while IFS= read -r line; do
        # Match error lines: file:line:col: error: message
        if echo "$line" | grep -qE '\.lean:[0-9]+:[0-9]+: error:'; then
            error_count=$((error_count + 1))
            local eline=$(echo "$line" | grep -oE ':[0-9]+:' | head -1 | tr -d ':')
            local emsg=$(echo "$line" | sed 's/.*error: //')
            echo "  │ ERROR line $eline: ${emsg:0:80}"

            # Suggest fixes for common errors
            if echo "$emsg" | grep -q "unknown identifier"; then
                local ident=$(echo "$emsg" | grep -oP "'[^']+'" | head -1)
                echo "  │   Suggestion: check import or spelling of $ident"
            elif echo "$emsg" | grep -q "type mismatch"; then
                echo "  │   Suggestion: check expected vs actual types"
            elif echo "$emsg" | grep -q "application type mismatch"; then
                echo "  │   Suggestion: wrong number or types of arguments"
            elif echo "$emsg" | grep -q "maximum number of heartbeats"; then
                echo "  │   WARNING: Heartbeat limit exceeded! Proof too complex."
                echo "  │   Suggestion: break into sub-lemmas or use native_decide"
            fi
        fi

        # Match warnings
        if echo "$line" | grep -qE '\.lean:[0-9]+:[0-9]+: warning:'; then
            warning_count=$((warning_count + 1))
        fi

        # Track heartbeat usage
        if echo "$line" | grep -qE 'used [0-9]+ heartbeats'; then
            local hb=$(echo "$line" | grep -oE '[0-9]+' | tail -1)
            if [ "$hb" -gt "$HEARTBEAT_WARN" ]; then
                echo "  │ HEARTBEAT WARNING: ${hb}/${HEARTBEAT_WARN} limit"
                echo "  │   Approaching maxHeartbeats — consider simplifying"
            fi
        fi
    done <<< "$build_output"

    echo "  │"
    if [ "$error_count" -eq 0 ]; then
        echo "  │ BUILD SUCCESS (${warning_count} warnings)"
    else
        echo "  │ BUILD FAILED: $error_count errors, $warning_count warnings"
    fi
    echo "  └──────────────────────────────────────────────────"
    echo ""

    return $error_count
}

# ── Track compilation time trends ──
track_build_time() {
    local duration="$1"
    BUILD_TIMES+=("$duration")

    if [ ${#BUILD_TIMES[@]} -ge 3 ]; then
        # Check for exponential growth
        local prev=${BUILD_TIMES[-2]}
        local prev2=${BUILD_TIMES[-3]}

        if [ "$duration" -gt $((prev * 2)) ] && [ "$prev" -gt $((prev2 * 2)) ]; then
            echo "  TREND WARNING: Build time growing exponentially!"
            echo "    Last 3 builds: ${prev2}s -> ${prev}s -> ${duration}s"
            echo "    Consider: break proof into sub-lemmas to reduce complexity"
        fi
    fi

    # Keep only last N entries
    if [ ${#BUILD_TIMES[@]} -gt $MAX_TRACKED ]; then
        BUILD_TIMES=("${BUILD_TIMES[@]:1}")
    fi
}

# ── Single build iteration ──
do_build() {
    local start_time=$(date +%s)
    echo "  [$(date +%H:%M:%S)] Building $FULL_MODULE..."

    # Route through the flock wrapper so a watcher rebuild can never stampede
    # against a concurrent session/agent build (feedback_lake_build_wrapper —
    # every lake build goes through scripts/lake-build.sh). LAKE_NO_EMIT=1
    # because this script emits its own structured event below.
    local output rc=0
    output=$(LAKE_NO_EMIT=1 bash "$PROJECT_DIR/scripts/lake-build.sh" "$FULL_MODULE" 2>&1) || rc=$?

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))

    if [ "$rc" -eq 75 ]; then
        # EX_TEMPFAIL from the wrapper: build lock held elsewhere and the wait
        # timed out — not a compile failure, and not a success either.
        echo "  [$(date +%H:%M:%S)] Skipped: build lock held by another build (wrapper exit 75 after ${duration}s)"
        return 1
    fi

    echo "  [$(date +%H:%M:%S)] Build completed in ${duration}s"

    parse_errors "$output"
    local result=$?

    track_build_time "$duration"

    # Count sorrys in the file. `grep -c` prints "0" AND exits 1 on zero
    # matches, so `|| echo 0` appended a second line ("0\n0") that corrupted
    # the emitted message — swallow the exit code and default instead
    # (same fix lake-build.sh documents for its own counters).
    local sorry_count
    sorry_count=$(grep -c '\bsorry\b' "$FILE_PATH" 2>/dev/null || true)
    sorry_count=${sorry_count:-0}
    echo "  Sorry count in file: $sorry_count"

    # Emit build event
    if [ $result -eq 0 ]; then
        bash scripts/emit.sh code "$MODULE" "Build OK (${duration}s, ${sorry_count} sorrys)" 2>/dev/null || true
    else
        bash scripts/emit.sh error "$MODULE" "Build FAILED ($result errors, ${duration}s)" 2>/dev/null || true
    fi

    return $result
}

# ── Main loop ──
if [ "$ONCE" = true ]; then
    do_build
    exit $?
fi

# Check for inotifywait
if ! command -v inotifywait &> /dev/null; then
    echo "WARNING: inotifywait not found. Falling back to polling (2s interval)."
    echo "Install: sudo pacman -S inotify-tools"
    echo ""

    # Polling fallback
    LAST_MTIME=$(stat -c %Y "$FILE_PATH" 2>/dev/null || echo 0)
    while true; do
        CURR_MTIME=$(stat -c %Y "$FILE_PATH" 2>/dev/null || echo 0)
        if [ "$CURR_MTIME" != "$LAST_MTIME" ]; then
            LAST_MTIME="$CURR_MTIME"
            do_build || true
        fi
        sleep 2
    done
else
    # inotifywait-based watching
    echo "Watching $FILE_PATH for changes (Ctrl+C to stop)..."
    echo ""

    # Initial build
    do_build || true

    while true; do
        inotifywait -q -e modify "$FILE_PATH" > /dev/null 2>&1
        # Small debounce for editors that do save-delete-rename
        sleep 0.3
        do_build || true
    done
fi
