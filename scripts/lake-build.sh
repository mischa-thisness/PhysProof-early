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
# this script waits for it to finish, then asks Lake to check the current
# dependency graph. Lake's incremental cache decides what needs rebuilding;
# a recent wrapper result cannot establish that source inputs are unchanged.
# If the lock is still held after LAKE_LOCK_WAIT seconds, the script exits 75
# (EX_TEMPFAIL) — it never runs an unlocked concurrent build (the stampede
# from sessions 187/251/253 is exactly what the lock exists to prevent).
#
# Usage:
#   bash scripts/lake-build.sh                          # full project build
#   bash scripts/lake-build.sh PhysProof.Module.Name    # single module
#   bash scripts/lake-build.sh PhysProof.Module.Name :olean  # specific facet
#
# Environment:
#   LAKE_BUILD_LOG     — override log path (default: <project root>/.last-build-output)
#   LAKE_QUIET=1       — suppress verbose flag (still saves log)
#   LAKE_NO_EMIT=1     — skip dashboard emission (useful for nested calls)
#   LAKE_NO_LOCK=1     — skip lockfile (for nested calls that already hold the lock)
#   LAKE_LOCK_WAIT     — seconds to wait for the build lock (default: 600).
#                        On timeout the script exits 75 instead of building.
#   LAKE_BUILD_REASON  — short "why this build" hint, appended to the live-feed
#                        event in [brackets]. Example:
#                          LAKE_BUILD_REASON="bosonSectorInner_le ladder step 3" \
#                            bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.FockSpace

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# Default the log (and its .target/.exit sidecars) to the PROJECT ROOT, not
# the caller's cwd: the lock is project-wide, so two invocations from different
# directories must share one log and its status sidecars. LAKE_BUILD_LOG
# still overrides.
LOG_FILE="${LAKE_BUILD_LOG:-$PROJECT_ROOT/.last-build-output}"
LOCK_FILE="$PROJECT_ROOT/.lake-build.lock"

VERBOSE_FLAG="-v"
if [ "${LAKE_QUIET:-}" = "1" ]; then
    VERBOSE_FLAG=""
fi

# Wall-time start: covers lock wait + actual build, so the elapsed reported
# in the dashboard event matches what the user actually waited for.
BUILD_START=$(date +%s)

# ── Concurrent build protection ──────────────────────────────────────
# Uses flock(1) to serialize lake build invocations. If another build is
# already running, wait for it before checking the current sources with Lake.

if [ "${LAKE_NO_LOCK:-}" != "1" ]; then
    LOCK_WAIT="${LAKE_LOCK_WAIT:-600}"
    if ! [[ "$LOCK_WAIT" =~ ^[0-9]+$ ]]; then
        echo "lake-build.sh: LAKE_LOCK_WAIT must be a non-negative integer (got '$LOCK_WAIT')." >&2
        exit 64
    fi

    exec 9>"$LOCK_FILE"

    if ! flock -n 9 2>/dev/null; then
        echo "lake-build.sh: another build is running (lock held). Waiting up to ${LOCK_WAIT}s..." >&2

        WAIT_START=$(date +%s)
        if ! flock -w "$LOCK_WAIT" 9 2>/dev/null; then
            # Never build unlocked: two concurrent lake builds in the same
            # .lake tree are the RAM/CPU stampede this lock exists to prevent.
            HOLDER=$(lsof -t "$LOCK_FILE" 2>/dev/null | head -1 || true)
            echo "lake-build.sh: lock still held after ${LOCK_WAIT}s (holder PID: ${HOLDER:-unknown})." >&2
            echo "lake-build.sh: another build is running; re-run later or raise LAKE_LOCK_WAIT." >&2
            exit 75  # EX_TEMPFAIL — distinguishable from a real build failure
        else
            # Lock acquired — the other build finished
            WAIT_ELAPSED=$(( $(date +%s) - WAIT_START ))
            echo "lake-build.sh: lock acquired after ${WAIT_ELAPSED}s wait." >&2
        fi
    fi
fi

# Always invoke Lake, including after waiting and when SKIP_BUILD was inherited
# from a lifecycle caller. Only Lake knows whether its dependency inputs match.
# Clear the exit sidecar before the check so a crash cannot preserve an old pass.
printf '%s' "$*" > "${LOG_FILE}.target"
rm -f "${LOG_FILE}.exit"
python3 "$SCRIPT_DIR/build-status.py" start --pid "$$" --log "$LOG_FILE" --target "$*" || true
lake build ${VERBOSE_FLAG:+"$VERBOSE_FLAG"} "$@" 2>&1 | tee "$LOG_FILE"
BUILD_EXIT=${PIPESTATUS[0]}
python3 "$SCRIPT_DIR/build-status.py" finish --pid "$$" --exit-code "$BUILD_EXIT" || true
printf '%s' "$BUILD_EXIT" > "${LOG_FILE}.exit"

# Release lock
[ "${LAKE_NO_LOCK:-}" != "1" ] && exec 9>&- || true

# --- Refresh the verified-clean stamp (s826) ---
# `.build-clean-stamp` is the marker `closeout-build-guard.sh` reads to decide
# whether a close-out ships a build that was re-verified after the session's own
# edits. Until s826 the ONLY writer was start-session.sh:325 — so the guard's own
# printed remedy, "To ship a verified-clean close-out: bash scripts/lake-build.sh",
# was a no-op: running it changed nothing and the close-out still reported
# "build not verified". Found by executing the remedy and watching the warning
# survive. A clean FULL build (no module argument) is exactly the condition the
# stamp asserts, so it refreshes it here; a targeted build must NOT, since it
# verifies one module rather than the tree.
if [ "$BUILD_EXIT" = "0" ] && [ -z "${1:-}" ]; then
    touch "$PROJECT_ROOT/.build-clean-stamp" 2>/dev/null || true
fi

# --- Emit to live dashboard ---
if [ "${LAKE_NO_EMIT:-}" = "1" ]; then
    exit $BUILD_EXIT
fi

EMIT="$SCRIPT_DIR/emit.sh"
if [ ! -f "$EMIT" ] || [ ! -f "$PROJECT_ROOT/.env" ]; then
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

# Single interpreted summary per invocation. Earlier versions tail-chunked the
# build log into ~11 separate `raw:$MODULE_LABEL` events; the dashboard hid
# those messages inside <details> blocks, producing rows of empty-looking
# "LAKE BUILD <module>" headers (11+ per failed build) with no visible
# content. The full log lives at .last-build-output for anyone who needs it;
# the live feed gets one enriched event with what + why + result.

ELAPSED=$(( $(date +%s) - BUILD_START ))

# Optional caller-supplied "why this build" hint, appended in brackets.
# Set LAKE_BUILD_REASON in the calling shell, e.g.
#   LAKE_BUILD_REASON="bosonSectorInner_le ladder step 3" bash scripts/lake-build.sh ...
REASON_TAG=""
if [ -n "${LAKE_BUILD_REASON:-}" ]; then
    CLEAN_REASON=$(printf '%s' "$LAKE_BUILD_REASON" | tr -d '\n\r\t' | head -c 120)
    REASON_TAG=" [${CLEAN_REASON}]"
fi

# Compact errors: drop the long PhysProof/.../ path prefix, keep basename + line:col.
# Two errors fit comfortably in the 600-char message budget along with the prefix.
build_err_sample() {
    grep "error:" "$LOG_FILE" 2>/dev/null \
        | head -2 \
        | sed -E 's|[^ ]*/([^/]+\.lean)|\1|g' \
        | tr '\n' ' ' \
        | head -c 360
}

STATUS=$([ "$BUILD_EXIT" -eq 0 ] && echo "pass" || echo "fail")

if [ "$BUILD_EXIT" -eq 0 ]; then
    MSG="PASS ${ELAPSED}s · ${LINES} lines · ${WARNINGS} warn · ${SORRYS} sorry${REASON_TAG}"
else
    MSG="FAIL ${ELAPSED}s · ${ERRORS} errors · $(build_err_sample)${REASON_TAG}"
fi

# Dedupe to keep the live feed signal-rich during proof iteration.
# Suppress when: same module + same status + no explicit reason + within cooldown.
# Status transitions (PASS↔FAIL), reason-tagged builds, new modules, and gaps
# beyond the cooldown still emit. Override with LAKE_FORCE_EMIT=1.
COOLDOWN="${LAKE_EMIT_COOLDOWN_SEC:-300}"
LAST_EMIT_FILE="$PROJECT_ROOT/.last-build-emit"
SUPPRESS_EMIT=0
if [ "${LAKE_FORCE_EMIT:-}" != "1" ] && [ -z "${LAKE_BUILD_REASON:-}" ] && [ -f "$LAST_EMIT_FILE" ]; then
    PREV_LINE=$(cat "$LAST_EMIT_FILE" 2>/dev/null || echo "")
    PREV_TS="${PREV_LINE%%|*}"
    PREV_REST="${PREV_LINE#*|}"
    PREV_STATUS="${PREV_REST%%|*}"
    PREV_MODULE="${PREV_REST#*|}"
    if [ -n "$PREV_TS" ] && [ "$PREV_MODULE" = "$MODULE_LABEL" ] && [ "$PREV_STATUS" = "$STATUS" ]; then
        AGE=$(( $(date +%s) - PREV_TS ))
        if [ "$AGE" -lt "$COOLDOWN" ]; then
            SUPPRESS_EMIT=1
        fi
    fi
fi

if [ "$SUPPRESS_EMIT" = "0" ]; then
    "$EMIT" lakebuild "$MODULE_LABEL" "$MSG" 2>/dev/null || true
    printf '%s|%s|%s' "$(date +%s)" "$STATUS" "$MODULE_LABEL" > "$LAST_EMIT_FILE" 2>/dev/null || true
fi

exit $BUILD_EXIT
