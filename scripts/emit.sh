#!/bin/bash
# emit.sh — Unified emission CLI for the PhysProof live dashboard
#
# Single entry point for ALL dashboard emissions: activity events, metrics,
# health checks, and queue management.
#
# Session 310 architecture note. The activity log at JOURNAL/activity.log
# is a UNION of two streams:
#   (1) cognitive stream — proved/strategy/discovery/pivot/... bracketed
#       by session_start/session_end events.
#   (2) continuous telemetry stream — context/limits/vitals/sysmetrics/
#       inverter pumped by daemons at ~65 s cadence regardless of session
#       activity.
# emission-compliance.py and emission-analytics.py subtract the telemetry
# stream from the cognitive-ratio denominator so scores reflect live
# cognition, not daemon uptime. Daemons can call scripts/_session_active.py
# to detect whether a session is currently bracketed.
#
# Activity events:
#   ./scripts/emit.sh <type> <target> "<message>" [depth]
#   ./scripts/emit.sh proved "spectrum_real" "47 lines, bounded transform" 2
#
# Subcommands (replace former wrapper scripts):
#   ./scripts/emit.sh --stats                    # emit context + limits + vitals
#   ./scripts/emit.sh --context [used total]     # context window (auto-detect if no args)
#   ./scripts/emit.sh --limits 5h_u 5h_t 5h_r 7d_u 7d_t 7d_r
#   ./scripts/emit.sh --vitals                   # session-level metrics
#   ./scripts/emit.sh --health                   # check dashboard connectivity
#   ./scripts/emit.sh --flush                    # replay queued events

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$DIR/.." && pwd)"

# Worktree guard (session 269): if emit.sh is invoked from inside a
# `.claude/worktrees/*/` worktree, writes would land in that worktree's
# ephemeral JOURNAL/activity.log and .emit-queue, then get destroyed by
# Phase C's worktree cleanup at session end. Session 268 lost 3 manual
# insights to this path. Redirect PROJECT_DIR to the canonical main repo
# root so all emissions persist.
case "$PROJECT_DIR" in
    */.claude/worktrees/*)
        CANONICAL_ROOT="${PROJECT_DIR%/.claude/worktrees/*}"
        if [ -f "$CANONICAL_ROOT/lakefile.lean" ] || [ -f "$CANONICAL_ROOT/lakefile.toml" ]; then
            PROJECT_DIR="$CANONICAL_ROOT"
        fi
        ;;
esac

# Native Codex and other managed Git worktrees use the common Git directory
# too. Keep authored event archives beside the canonical session number.
#
# Only a script that IS a checkout's own scripts/emit.sh is redirected. A COPY
# of this file under a temp directory that merely sits inside a worktree
# (tests/test-emission-identity.py, tests/emit-flush-selftest.sh when TMPDIR is
# inside the repository) must stay in its sandbox: redirected, such a copy read
# the canonical checkout's .env, archived into it and queued into its
# .emit-queue, and the next real emit flushed the test payloads to production
# (s913 merge verification, 2026-10-04: eight test payloads were flushed to production
# that way, six of them public).
COMMON_GIT_DIR=$(git -C "$PROJECT_DIR" rev-parse --git-common-dir 2>/dev/null || true)
OWN_TOPLEVEL=$(git -C "$PROJECT_DIR" rev-parse --show-toplevel 2>/dev/null || true)
if [ -n "$COMMON_GIT_DIR" ] && [ -n "$OWN_TOPLEVEL" ] \
   && [ "$(cd "$OWN_TOPLEVEL" 2>/dev/null && pwd -P)" = "$(cd "$PROJECT_DIR" 2>/dev/null && pwd -P)" ]; then
    case "$COMMON_GIT_DIR" in /*) ;; *) COMMON_GIT_DIR="$PROJECT_DIR/$COMMON_GIT_DIR" ;; esac
    CANONICAL_GIT_PARENT=$(cd "$COMMON_GIT_DIR/.." 2>/dev/null && pwd -P || true)
    if [ -n "$CANONICAL_GIT_PARENT" ] && { [ -f "$CANONICAL_GIT_PARENT/lakefile.lean" ] || [ -f "$CANONICAL_GIT_PARENT/lakefile.toml" ]; }; then
        PROJECT_DIR="$CANONICAL_GIT_PARENT"
    fi
fi

QUEUE_FILE="$PROJECT_DIR/.emit-queue"
ACTIVITY_LOG="$PROJECT_DIR/JOURNAL/activity.log"
ACTIVITY_LOCK="$PROJECT_DIR/.activity-log.lock"

# Append one line to activity.log under the shared .activity-log.lock
# sidecar. rotate-activity-log.sh holds the same lock across its
# snapshot→mv window; an unserialized append landing inside that window
# is silently lost with the snapshot. On lock timeout we append anyway —
# losing serialization for one line beats dropping the event — with a
# stderr note so a wedged lock-holder is visible.
#
# Stderr and a dead reader (session 1062). When stderr is a pipe whose reader
# has exited and SIGPIPE has its default action, an echo or printf run by
# this shell itself raises SIGPIPE and kills emit.sh at that line. SIGPIPE is
# a signal, not an exit status, so "|| true" alone cannot catch it. Every
# advisory line this shell writes to stderr on the event path (this WARN,
# the offline block, the truncation warning, SCHEMA_WARN, PLG_HINT) therefore
# runs as `( ... >&2 ) || true`: the signal can kill only that subshell, and
# emit.sh goes on to log, archive, send or queue the same bytes. With a live
# stderr the text printed is the same as before (the offline block has one
# deliberate exception, noted there). This WARN can fire before the archive
# step, since log_activity runs just before it, and again for the
# emit_queued, queue_rotate and queue_flush lines. Lines followed by an exit
# (ERROR, FAIL, DEGRADED, Unknown option) and the --stats delivery note are
# left as they were. tests/test-emit-stderr-robustness.py runs each of the
# four sites changed here with a dead stderr reader.
log_activity() {
    mkdir -p "$PROJECT_DIR/JOURNAL"
    {
        flock -w 5 9 2>/dev/null \
            || ( echo "emit.sh: WARN — .activity-log.lock busy/unavailable >5s; appending unserialized" >&2 ) \
            || true
        printf '%s\n' "$1" >> "$ACTIVITY_LOG"
    } 9>>"$ACTIVITY_LOCK"
}

# ── Load env ─────────────────────────────────────────────────────────
# Anchored lookups (audit 2026-06-10): an unanchored grep also matched
# commented-out lines (# PHYSPROOF_DASH_URL=old), yielding a multi-line
# value that failed the https:// guard and silently queued every event.
# Mirrors the anchored form in sync-nature.sh / sync-heartbeats.sh.
if [ -f "$PROJECT_DIR/.env" ]; then
    PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-$(grep -E '^PHYSPROOF_DASH_URL=' "$PROJECT_DIR/.env" 2>/dev/null | head -1 | cut -d= -f2-)}"
    PHYSPROOF_SYNC_KEY="${PHYSPROOF_SYNC_KEY:-$(grep -E '^PHYSPROOF_SYNC_KEY=' "$PROJECT_DIR/.env" 2>/dev/null | head -1 | cut -d= -f2-)}"
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

# ── Offline-mode warning ─────────────────────────────────────────────
# Previously, missing env vars caused silent event drops — a remote
# observer watching the dashboard saw nothing and had no idea why.
# Now emit a one-per-process warning to stderr so scripts don't spam.
#
# "Once per process" means once per PID. --context, --limits and --vitals
# re-enter this script with `exec "$0" ...`, which keeps the PID, and the
# re-entered run must not print the block a second time. Until session 1062
# a marker file /tmp/physproof-emit-offline-warned.$$ did that, and it left
# one empty file in /tmp per offline run, never removed. The exported
# _EMIT_OFFLINE_WARNED_PID now carries the PID across the exec instead: the
# re-entered run sees its own PID and stays quiet, while a child started
# with "$0" (not exec) has a new PID and prints its own block, as it did
# with the marker. One difference is deliberate: a stale marker left by an
# earlier process with a reused PID used to hide the block; nothing does
# now. The block runs in a subshell (see "Stderr and a dead reader" above):
# it comes before the archive step.
if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    if [ "${_EMIT_OFFLINE_WARNED_PID:-}" != "$$" ]; then
        export _EMIT_OFFLINE_WARNED_PID="$$"
        (   # offline warning block
            if [ -z "$DASH_URL" ]; then
                echo "emit.sh: WARNING — PHYSPROOF_DASH_URL not set; events land in activity.log only." >&2
            fi
            if [ -z "$SYNC_KEY" ]; then
                echo "emit.sh: WARNING — PHYSPROOF_SYNC_KEY not set; events land in activity.log only." >&2
            fi
            echo "emit.sh: (set via .env or environment; this warning prints once per process.)" >&2
        ) || true
    fi
fi

# ── Core push function (used by events + queue flush) ────────────────
push_event() {
    local payload="$1"
    [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ] && return 1
    case "$DASH_URL" in https://*) ;; *) return 1 ;; esac

    local CURL_OUT
    CURL_OUT=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -X POST "${DASH_URL}/api/event" \
        -H "Content-Type: application/json" \
        -H @- \
        -d "$payload" \
        --max-time 5 \
        -w '\n%{http_code}' 2>&1)
    local CURL_EXIT=$?
    local HTTP_CODE
    HTTP_CODE=$(echo "$CURL_OUT" | tail -1)

    # HTTP_CODE is tail -1 of curl's combined output; on some curl errors it
    # is a non-numeric error line, and `[ "foo" -ge 400 ]` errors out and
    # evaluates FALSE — dropping a failed push as a success (2026-08-06
    # audit). Treat any non-numeric code as failure so the event is queued.
    case "$HTTP_CODE" in
        ''|*[!0-9]*) return 1 ;;
    esac
    if [ $CURL_EXIT -ne 0 ] || [ "$HTTP_CODE" -ge 400 ]; then
        return 1
    fi
    return 0
}

# ── Queue management ─────────────────────────────────────────────────
# Max queue depth before rotating old events to archive.
# Prevents runaway .emit-queue if dashboard is down for long periods.
QUEUE_MAX_LINES=1000
QUEUE_ARCHIVE="$PROJECT_DIR/.emit-queue-archive"

queue_event() {
    local payload="$1"
    echo "$payload" >> "$QUEUE_FILE"
    # Rotate if oversized: keep latest QUEUE_MAX_LINES/2 in queue,
    # append the rest (oldest) to .emit-queue-archive.
    if [ -f "$QUEUE_FILE" ]; then
        local lines
        lines=$(wc -l < "$QUEUE_FILE" 2>/dev/null || echo 0)
        if [ "$lines" -gt "$QUEUE_MAX_LINES" ]; then
            local keep=$((QUEUE_MAX_LINES / 2))
            local archive_count=$((lines - keep))
            head -n "$archive_count" "$QUEUE_FILE" >> "$QUEUE_ARCHIVE" 2>/dev/null || true
            local tmp
            # Temp next to the queue → atomic same-fs rename (a /tmp
            # mktemp would make the mv a non-atomic cross-fs copy).
            tmp=$(mktemp "$QUEUE_FILE.XXXXXX") || return 0
            tail -n "$keep" "$QUEUE_FILE" > "$tmp" 2>/dev/null
            chmod 644 "$tmp"
            mv "$tmp" "$QUEUE_FILE"
            log_activity "$(printf '[%s] queue_rotate | archived %d old events (queue was %d lines, kept latest %d)' \
                "$(date '+%H:%M:%S')" "$archive_count" "$lines" "$keep")"
        fi
    fi
}

# Flush ceiling (prop-2026-08-24-002, approved by Mischa 2026-09-18 s905).
# Until s905 a flush pushed EVERY queued line, each with a 5 s curl timeout,
# and re-queued every failure — so with the dashboard unreachable a 5037-line
# backlog was ~7 h of wall-clock inside one emit.sh call, and every lifecycle
# emit re-entered it (s883: a close-out stalled 44 min in Phase D). Now each
# invocation is bounded three ways, and what it does not send stays queued
# for the next one — the backlog drains across calls instead of wedging one:
#   * FAIL_STREAK consecutive failed pushes stop the flush (dashboard down:
#     three 5 s timeouts, not five thousand);
#   * MAX_EVENTS pushes per invocation;
#   * BUDGET_S seconds of wall-clock per invocation.
# And one horizon: an event older than STALE_H hours is moved to
# .emit-queue-archive rather than replayed — a live feed of day-old
# telemetry has negative information value (s883 peer addendum), and the
# archive is where queue rotation already keeps old events, so nothing is
# deleted. All four are env-overridable (EMIT_FLUSH_*) for the self-test.
FLUSH_FAIL_STREAK="${EMIT_FLUSH_FAIL_STREAK:-3}"
FLUSH_MAX_EVENTS="${EMIT_FLUSH_MAX_EVENTS:-100}"
FLUSH_BUDGET_S="${EMIT_FLUSH_BUDGET_S:-20}"
FLUSH_STALE_H="${EMIT_FLUSH_STALE_H:-24}"

flush_queue() {
    local snapshots=() leftover

    # Reclaim snapshots left behind by crashed or killed flushes. A live
    # flush deletes its snapshot within seconds of finishing, so one older
    # than 10 minutes is abandoned — process its events ahead of the current
    # batch. The reclaim takes a FIXED-FORM PID-private name: until s905 it
    # appended ".r$$" to whatever name it found, so a snapshot reclaimed and
    # killed repeatedly grew a chain of suffixes (one s883 orphan carried 29).
    # (Unmatched globs stay literal; the -f test skips them.)
    for leftover in "$QUEUE_FILE".flushing "$QUEUE_FILE".flushing.*; do
        [ -f "$leftover" ] || continue
        local fl_age=$(( $(date +%s) - $(stat -c %Y "$leftover" 2>/dev/null || echo 0) ))
        if [ "$fl_age" -ge 600 ]; then
            local reclaimed="$QUEUE_FILE.flushing.reclaim.$$.${#snapshots[@]}"
            mv "$leftover" "$reclaimed" 2>/dev/null && snapshots+=("$reclaimed")
        fi
    done

    # Rename the live queue aside before flushing: events queued during
    # the (network-bound, multi-second) push loop land in a fresh
    # $QUEUE_FILE instead of being deleted with the snapshot at the end.
    # The snapshot name is PID-unique so concurrent flushes can never
    # clobber each other's (or a fresh crashed) snapshot.
    if [ -s "$QUEUE_FILE" ]; then
        mv "$QUEUE_FILE" "$QUEUE_FILE.flushing.$$" 2>/dev/null \
            && snapshots+=("$QUEUE_FILE.flushing.$$")
    fi
    # NOTE: an empty $QUEUE_FILE is deliberately left in place. The old
    # `rm -f` of an empty queue raced concurrent queue_event appends —
    # an event landing between the [-s] test and the rm was silently
    # deleted (the exact drop class this audit fix targets). A zero-byte
    # queue file is harmless to every consumer (--health, flush, append).

    [ "${#snapshots[@]}" -gt 0 ] || return 0

    # Legacy events use local naive timestamps; identified events use UTC.
    # Compare each against its own clock basis. Python is portable to macOS,
    # whose BSD date does not support the former GNU `date -d` expression.
    local cutoff cutoff_utc selected_cutoff
    read -r cutoff cutoff_utc < <(python3 - "$FLUSH_STALE_H" <<'PY'
import sys
from datetime import datetime, timedelta, timezone
try:
    moment = datetime.now(timezone.utc) - timedelta(hours=float(sys.argv[1]))
    print(moment.astimezone().strftime('%Y-%m-%dT%H:%M:%S'), moment.strftime('%Y-%m-%dT%H:%M:%S'))
except (ValueError, OverflowError):
    print(' ')
PY
    )
    local t0 now
    t0=$(date +%s)

    local flushed=0 failed=0 deferred=0 archived=0 streak=0 attempts=0
    local stop="" snap line ts
    for snap in "${snapshots[@]}"; do
        while IFS= read -r line; do
            [ -n "$line" ] || continue
            # Horizon: archive, never replay, day-old events.
            ts=""
            if [[ "$line" =~ \"timestamp\":\ *\"([^\"]+)\" ]]; then ts="${BASH_REMATCH[1]}"; fi
            case "$ts" in *Z|*+00:00) selected_cutoff="$cutoff_utc" ;; *) selected_cutoff="$cutoff" ;; esac
            if [ -n "$selected_cutoff" ] && [ -n "$ts" ] && [[ "$ts" < "$selected_cutoff" ]]; then
                echo "$line" >> "$QUEUE_ARCHIVE"
                archived=$((archived + 1))
                continue
            fi
            # Ceiling: once stopped, everything left goes back to the queue
            # untried (cheap — no network).
            if [ -z "$stop" ]; then
                now=$(date +%s)
                if [ "$streak" -ge "$FLUSH_FAIL_STREAK" ]; then stop="fail_streak"
                elif [ "$attempts" -ge "$FLUSH_MAX_EVENTS" ]; then stop="max_events"
                elif [ $((now - t0)) -ge "$FLUSH_BUDGET_S" ]; then stop="budget"
                fi
            fi
            if [ -n "$stop" ]; then
                echo "$line" >> "$QUEUE_FILE"
                deferred=$((deferred + 1))
                continue
            fi
            attempts=$((attempts + 1))
            if push_event "$line"; then
                flushed=$((flushed + 1))
                streak=0
            else
                # Failed push — requeue into the LIVE queue, which may
                # already hold events that arrived during this flush.
                echo "$line" >> "$QUEUE_FILE"
                failed=$((failed + 1))
                streak=$((streak + 1))
            fi
        done < "$snap"
        rm -f "$snap"
    done
    if [ $((flushed + failed + archived + deferred)) -gt 0 ]; then
        log_activity "$(printf '[%s] queue_flush | %d sent, %d failed, %d deferred, %d archived (>%sh old)%s' \
            "$(date '+%H:%M:%S')" "$flushed" "$failed" "$deferred" "$archived" "$FLUSH_STALE_H" \
            "${stop:+ | stopped: $stop}")"
    fi
    return 0
}

# ── Subcommand dispatch ──────────────────────────────────────────────
case "${1:-}" in

# ── --health: check dashboard connectivity ───────────────────────────
--health)
    if [ -z "$DASH_URL" ]; then
        echo "FAIL: PHYSPROOF_DASH_URL not set (check .env)" >&2; exit 2
    fi
    if [ -z "$SYNC_KEY" ]; then
        echo "FAIL: PHYSPROOF_SYNC_KEY not set (check .env)" >&2; exit 2
    fi
    case "$DASH_URL" in https://*) ;; *)
        echo "FAIL: DASH_URL must use https://" >&2; exit 2 ;; esac
    HTTP=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$DASH_URL/api/events" 2>/dev/null)
    if [ "${HTTP:-0}" -ge 200 ] && [ "${HTTP:-0}" -lt 400 ]; then
        echo "OK: dashboard reachable ($DASH_URL, HTTP $HTTP)"
        if [ -f "$QUEUE_FILE" ]; then
            QUEUED=$(wc -l < "$QUEUE_FILE")
            [ "$QUEUED" -gt 0 ] && echo "QUEUE: $QUEUED events pending"
        fi
        exit 0
    else
        echo "DEGRADED: dashboard returned HTTP ${HTTP:-timeout}" >&2; exit 1
    fi
    ;;

# ── --flush: replay queued events ────────────────────────────────────
--flush)
    flush_queue
    exit 0
    ;;

# ── --context: emit context window usage ─────────────────────────────
--context)
    shift
    CTX_USED="${1:-}"
    CTX_TOTAL="${2:-}"
    if [ -z "$CTX_TOTAL" ]; then
        # Auto-detect from Claude Code JSONL files
        PROJECT_PATH_SLUG="$(echo "$PROJECT_DIR" | sed 's|^/||; s|/|-|g')"
        SESSION_BASE="$HOME/.claude/projects/-${PROJECT_PATH_SLUG}"
        CONTEXT_MAX=1000000
        # Paths go in as argv, never into the Python source (SEC-19).
        RESULT=$(python3 -c "
import json, os, glob, sys, time
base = sys.argv[1]
max_ctx = int(sys.argv[2])
main_files = sorted(glob.glob(os.path.join(glob.escape(base), '*.jsonl')), key=os.path.getmtime, reverse=True)
if not main_files:
    print('0/0'); sys.exit(0)
current_session = main_files[0]
session_id = os.path.basename(current_session).replace('.jsonl', '')
def get_last_context(path):
    last_usage = None
    try:
        with open(path) as f:
            for line in f:
                d = json.loads(line)
                if d.get('type') == 'assistant' and 'message' in d:
                    msg = d['message']
                    if isinstance(msg, dict) and 'usage' in msg:
                        last_usage = msg['usage']
    except: pass
    if last_usage:
        return (last_usage.get('input_tokens', 0)
                + last_usage.get('cache_read_input_tokens', 0)
                + last_usage.get('cache_creation_input_tokens', 0))
    return 0
main_ctx = get_last_context(current_session)
sub_dir = f'{base}/{session_id}/subagents'
active_agents = []
if os.path.isdir(sub_dir):
    for f in os.listdir(sub_dir):
        if f.endswith('.jsonl'):
            ctx = get_last_context(f'{sub_dir}/{f}')
            active = (time.time() - os.path.getmtime(f'{sub_dir}/{f}')) < 1800
            if active and ctx > 0: active_agents.append(ctx)
colony_ctx = main_ctx + sum(active_agents)
colony_max = max_ctx * (1 + len(active_agents))
print(f'{colony_ctx}/{colony_max}')
" "$SESSION_BASE" "$CONTEXT_MAX" 2>/dev/null)
        [ -z "$RESULT" ] || [ "$RESULT" = "0/0" ] && exit 0
        exec "$0" context "" "$RESULT"
    else
        exec "$0" context "" "${CTX_USED:-0}/${CTX_TOTAL}"
    fi
    ;;

# ── --limits: emit usage limits ──────────────────────────────────────
--limits)
    shift
    H5_U="${1:-0}"; H5_T="${2:-0}"; H5_R="${3:-0}"
    D7_U="${4:-0}"; D7_T="${5:-0}"; D7_R="${6:-0}"
    [ "$H5_T" -eq 0 ] 2>/dev/null && [ "$D7_T" -eq 0 ] 2>/dev/null && exit 0
    # ts:EPOCH is APPENDED (never reordered) so budget-guard.py gets an
    # exact, date-aware line age — the [HH:MM:SS] log prefix aliases at
    # 24h. Existing parsers regex/split on the 5h:/7d: fields and ignore
    # trailing parts; the dashboard's split(",") skips the 2-field ts part.
    exec "$0" limits "" "5h:${H5_U}/${H5_T}/${H5_R},7d:${D7_U}/${D7_T}/${D7_R},ts:$(date +%s)"
    ;;

# ── --vitals: emit session vitals ────────────────────────────────────
--vitals)
    if [ -f "$DIR/session-vitals.py" ]; then
        VITALS=$(python3 "$DIR/session-vitals.py" 2>/dev/null)
        if [ -n "$VITALS" ] && [ "$VITALS" != "{}" ]; then
            exec "$0" vitals "" "$VITALS"
        fi
    fi
    exit 0
    ;;

# ── --stats: orchestrator (context + limits + vitals) ────────────────
--stats)
    shift
    # Context window
    CTX_USED="${1:-${CTX_USED:-}}"
    CTX_TOTAL="${2:-${CTX_TOTAL:-}}"
    if [ -n "$CTX_TOTAL" ] && [ "$CTX_TOTAL" -gt 0 ] 2>/dev/null; then
        "$0" --context "${CTX_USED:-0}" "$CTX_TOTAL"
    else
        "$0" --context
    fi

    # Usage limits — from env or auto-query API
    H5_USED="${H5_USED:-0}"; H5_TOTAL="${H5_TOTAL:-0}"; H5_RESET="${H5_RESET:-0}"
    D7_USED="${D7_USED:-0}"; D7_TOTAL="${D7_TOTAL:-0}"; D7_RESET="${D7_RESET:-0}"
    if [ "$H5_TOTAL" -eq 0 ] 2>/dev/null && [ "$D7_TOTAL" -eq 0 ] 2>/dev/null; then
        if [ -x "$DIR/usage-stats.sh" ]; then
            # BSD mktemp does not randomise a template with a suffix, so
            # `mktemp /tmp/physproof-api-XXXXXX.json` creates that LITERAL name
            # on macOS and the next run dies with "mkstemp failed … File exists"
            # (docs/GOTCHAS.md PhysProof-6; s902 fixed four other scripts, this
            # one was missed and took the s904 dashboard sync down). Make the
            # directory, name the files inside it.
            TMP_EMIT_DIR=$(umask 077 && mktemp -d "${TMPDIR:-/tmp}/physproof-emit.XXXXXX")
            API_FILE="$TMP_EMIT_DIR/api.json"
            VARS_FILE="$TMP_EMIT_DIR/vars.sh"
            trap "rm -rf '$TMP_EMIT_DIR'" EXIT
            "$DIR/usage-stats.sh" --json > "$API_FILE" 2>/dev/null || echo '{}' > "$API_FILE"
            python3 -c "
import json, sys, datetime, re
try:
    with open(sys.argv[1]) as f: d = json.load(f)
except: d = {}
h5 = d.get('five_hour_pct', -1); d7 = d.get('seven_day_pct', -1)
h5r = d.get('five_hour_resets', ''); d7r = d.get('seven_day_resets', '')
lines = []
lines.append(f'H5_USED={round(h5)}' if h5 >= 0 else 'H5_USED=0')
lines.append('H5_TOTAL=100' if h5 >= 0 else 'H5_TOTAL=0')
lines.append(f'D7_USED={round(d7)}' if d7 >= 0 else 'D7_USED=0')
lines.append('D7_TOTAL=100' if d7 >= 0 else 'D7_TOTAL=0')
now = datetime.datetime.now(datetime.timezone.utc)
for var, iso in [('H5_RESET', h5r), ('D7_RESET', d7r)]:
    if iso:
        try:
            secs = max(0, int((datetime.datetime.fromisoformat(iso) - now).total_seconds()))
            lines.append(f'{var}={secs}')
        except: lines.append(f'{var}=0')
    else: lines.append(f'{var}=0')
with open(sys.argv[2], 'w') as out:
    for l in lines:
        if re.match(r'^[A-Z0-9_]+=\d+$', l): out.write(l + '\n')
" "$API_FILE" "$VARS_FILE" 2>/dev/null || true
            [ -f "$VARS_FILE" ] && . "$VARS_FILE"
            rm -rf "$TMP_EMIT_DIR"
        fi
    fi
    if [ "$H5_TOTAL" -gt 0 ] 2>/dev/null || [ "$D7_TOTAL" -gt 0 ] 2>/dev/null; then
        "$0" --limits "$H5_USED" "$H5_TOTAL" "$H5_RESET" "$D7_USED" "$D7_TOTAL" "$D7_RESET"
    fi

    # Session vitals
    "$0" --vitals

    # Mark stats as emitted — ONLY if the dashboard is actually reachable
    # (2026-06-18). Previously this stamp advanced unconditionally even when
    # PHYSPROOF_DASH_URL was unset or every push failed, so the freshness
    # watchdog read "delivered" on a fully push-broken daemon and never
    # self-healed a stale live header. Decouple liveness (process alive) from
    # delivery (dashboard reachable): if a URL is configured, probe it and stamp
    # only on a 2xx/3xx; with no URL configured keep the old behavior (nothing
    # to deliver to, so process-liveness is the only meaningful signal).
    if [ -n "$DASH_URL" ]; then
        STATS_HTTP=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$DASH_URL/api/events" 2>/dev/null || echo 000)
        if [ "${STATS_HTTP:-000}" -ge 200 ] 2>/dev/null && [ "${STATS_HTTP:-000}" -lt 400 ] 2>/dev/null; then
            date -Iseconds > "$PROJECT_DIR/.emit-stats-done"
        else
            echo "emit.sh --stats: dashboard unreachable (HTTP ${STATS_HTTP}); NOT advancing .emit-stats-done so the freshness watchdog can detect the delivery gap." >&2
        fi
    else
        date -Iseconds > "$PROJECT_DIR/.emit-stats-done"
    fi
    exit 0
    ;;

# ── Default: activity event ──────────────────────────────────────────
-*) echo "Unknown option: $1" >&2; exit 1 ;;
esac

# ═══════════════════════════════════════════════════════════════════════
# ACTIVITY EVENT EMISSION (original emit.sh logic, enhanced)
# ═══════════════════════════════════════════════════════════════════════

EVENT_TYPE="${1:-note}"
TARGET="${2:-}"
MESSAGE="${3:-}"

# Depth: 1 general audience · 2 math-literate · 3 Lean/Mathlib-specific.
#
# s890 (LEI-B A15). `explain` defaults to 1, everything else keeps 2. Both
# halves are what the docs already say and the code did not do:
# DASHBOARD-GUIDE's event table specifies "`explain` | Educate viewers
# (depth=1)" while its depth paragraph specifies 2 as the general default,
# and client-app.js:15274 carries `d = 1  // explain defaults to general
# audience` — but that line is an OUT-OF-RANGE fallback, and emit.sh always
# sent a value, so it could never fire. The result: no explain event ever
# reached the Intuitive rung unless an author typed the 1 by hand.
#
# The package proposed flipping the global default to 1. That is broader
# than the evidence: it would re-rung every strategy/discovery/proved event
# too, and contradict the same file's documented "2 (default)". Narrow fix
# only — one event type, matching its own spec.
if [ "$EVENT_TYPE" = "explain" ]; then
    DEPTH="${4:-1}"
else
    DEPTH="${4:-2}"
fi

# Plain-Language Gloss fields (docs/PLAIN-LANGUAGE-PROTOCOL.md). Cognitive /
# result events (proved, milestone, discovery, insight, connection,
# counterexample) carry an everyday-objects analogy + a self-rated confidence
# 0-100 of how faithfully it preserves the real structure. Author them with
# flags after the (optional) depth:
#   emit.sh proved <target> "<formal message>" 1 \
#       --plg "<everyday analogy>" --plg-conf 75 [--plg-breaks "<where it leaks>"]
# Shorthand: an "<formal> || <analogy>" message auto-fills the analogy when no
# --plg is given (reuses the existing || progressive-explain render). emit never
# blocks on a missing gloss; coverage is enforced once at session close
# (emission-compliance.py). The fields ride on the event verbatim (the dashboard
# stores unknown fields unchanged) and the render shows a confidence badge.
ANALOGY=""
ANALOGY_CONF=""
ANALOGY_BREAKS=""
# If $4 is a flag (not a numeric depth), depth was omitted — default it and
# start the flag scan at $4; else flags start at $5.
#
# s890 (LEI-B A15): this branch used to hardcode `DEPTH=2`, which silently
# undid the per-type default for every event authored WITH a PLG gloss — i.e.
# exactly the cognitive events the protocol asks for a gloss on. An
# `emit.sh explain t "…" --plg "…" --plg-conf 80` landed at depth 2 while the
# bare form landed at 1. Re-derive from the event type instead, so the two
# authoring forms agree.
case "$DEPTH" in
    --*) if [ "$EVENT_TYPE" = "explain" ]; then DEPTH=1; else DEPTH=2; fi
         _PLG_SCAN_FROM=4 ;;
    *)   _PLG_SCAN_FROM=5 ;;
esac
_plg_rest=( "${@:$_PLG_SCAN_FROM}" )
_plg_i=0
while [ "$_plg_i" -lt "${#_plg_rest[@]}" ]; do
    case "${_plg_rest[$_plg_i]}" in
        --plg)        ANALOGY="${_plg_rest[$((_plg_i+1))]:-}"; _plg_i=$((_plg_i+2)) ;;
        --plg-conf)   ANALOGY_CONF="${_plg_rest[$((_plg_i+1))]:-}"; _plg_i=$((_plg_i+2)) ;;
        --plg-breaks) ANALOGY_BREAKS="${_plg_rest[$((_plg_i+1))]:-}"; _plg_i=$((_plg_i+2)) ;;
        --session|--session-id) PHYSPROOF_SESSION_ID="${_plg_rest[$((_plg_i+1))]:-}"; export PHYSPROOF_SESSION_ID; _plg_i=$((_plg_i+2)) ;;
        --investigation|--investigation-id) PHYSPROOF_INVESTIGATION_ID="${_plg_rest[$((_plg_i+1))]:-}"; export PHYSPROOF_INVESTIGATION_ID; _plg_i=$((_plg_i+2)) ;;
        --agent) PHYSPROOF_AGENT="${_plg_rest[$((_plg_i+1))]:-}"; export PHYSPROOF_AGENT; _plg_i=$((_plg_i+2)) ;;
        *) _plg_i=$((_plg_i+1)) ;;
    esac
done
# || shorthand: split "<formal> || <analogy>" when no explicit --plg given.
if [ -z "$ANALOGY" ] && printf '%s' "$MESSAGE" | grep -q '||'; then
    ANALOGY="${MESSAGE##*||}"
    ANALOGY="${ANALOGY# }"
fi

# Sub-agent namespace prefix (session 452): when emit.sh is invoked from a
# sub-agent (hyperresearch sub-orchestrator, deep-research agent, etc.), the
# sub-agent's wrapper should `export PHYSPROOF_SUBAGENT=<role-name>`. Insight-
# style events with targets that look like sub-agent local counters (e.g.
# `heartbeat_19`) then get auto-prefixed to `subagent:<role>/<target>` so
# the dashboard de-dupes them away from the global namespace. Skips events
# already in the namespace and skips when target is empty.
if [ -n "${PHYSPROOF_SUBAGENT:-}" ] && [ -n "$TARGET" ]; then
    case "$TARGET" in
        subagent:*) ;;  # already namespaced — keep as is
        *) TARGET="subagent:${PHYSPROOF_SUBAGENT}/${TARGET}" ;;
    esac
fi

# ── Session 614: low-friction cognitive aliases ──────────────────────
# Short, intention-named verbs that lower the cost of externalizing the
# highest-value moments. Friction is a real cause of under-emission; a
# reflex `emit.sh hard …` is cheaper than recalling the canonical type.
# See docs/DASHBOARD-GUIDE.md "Live Feed Emit Protocol".
case "$EVENT_TYPE" in
    hard)  EVENT_TYPE="stuck" ;;      # "this is hard / it surprised me"
    aha)   EVENT_TYPE="discovery" ;;  # "found the key thing"
    think) EVENT_TYPE="insight" ;;    # general reasoning note
esac

# Channel routing (session 614 split):
#   metrics   — gauge telemetry, filtered to the gauges, never the feed
#   lifecycle — CI/pipeline scaffolding (build, briefing, pipeline_step);
#               real, but not cognition — the feed's Cognition lens hides it
#   figure    — decoration (auto-celebration SVG strips); not cognition
#   activity  — the human/cognitive stream (everything else)
case "$EVENT_TYPE" in
    context|limits|sysmetrics|vitals|inverter) CHANNEL="metrics" ;;
    lakebuild|pipeline_step|build|error|briefing|session_start|session_end|freshness|compliance|queue_flush|emit_queued|queue_rotate)
        CHANNEL="lifecycle" ;;
    figure) CHANNEL="figure" ;;
    *) CHANNEL="activity" ;;
esac

# ── Auto-enrich proved events ────────────────────────────────────────
CASCADE_EMIT=""
_EMIT_ENRICHED=""   # set to 1 when the .sorry-db note is appended (read by the cut warning)
if [ "$EVENT_TYPE" = "proved" ] && [ -n "$TARGET" ]; then
    SORRY_DB="$PROJECT_DIR/.sorry-db"
    if [ -f "$SORRY_DB" ]; then
        ENRICHMENT=$(python3 -c "
import json, sys
try:
    with open(sys.argv[1]) as f:
        db = json.load(f)
    target = sys.argv[2]
    for entry in db.get('sorrys', []):
        dn = entry.get('decl_name', '')
        if dn == target or dn.endswith('.' + target):
            parts = []
            diff = entry.get('difficulty', '')
            if diff: parts.append(f'rated {diff}')
            att = entry.get('attempts', 0)
            if att > 0: parts.append(f'{att} prior attempt{\"s\" if att != 1 else \"\"}')
            blocks = entry.get('blocks', [])
            if blocks:
                names = ', '.join(blocks[:5])
                suffix = f' +{len(blocks)-5} more' if len(blocks) > 5 else ''
                parts.append(f'unblocks: {names}{suffix}')
            if parts: print(' | '.join(parts))
            # Signal cascade for auto-milestone
            if len(blocks) >= 3:
                print(f'CASCADE:{len(blocks)}:{\";\".join(blocks[:5])}', file=sys.stderr)
            break
except Exception: pass
" "$SORRY_DB" "$TARGET" 2>"$PROJECT_DIR/.emit-cascade-tmp")
        if [ -n "$ENRICHMENT" ]; then
            MESSAGE="${MESSAGE} [${ENRICHMENT}]"
            _EMIT_ENRICHED=1
        fi
        # Check for cascade signal
        if [ -f "$PROJECT_DIR/.emit-cascade-tmp" ] && grep -q "^CASCADE:" "$PROJECT_DIR/.emit-cascade-tmp" 2>/dev/null; then
            CASCADE_LINE=$(cat "$PROJECT_DIR/.emit-cascade-tmp")
            CASCADE_COUNT=$(echo "$CASCADE_LINE" | cut -d: -f2)
            CASCADE_NAMES=$(echo "$CASCADE_LINE" | cut -d: -f3 | tr ';' ', ')
            CASCADE_EMIT="Cascade unlock: $TARGET proved, unblocking $CASCADE_COUNT sorrys ($CASCADE_NAMES)"
        fi
        rm -f "$PROJECT_DIR/.emit-cascade-tmp"
    fi
fi

# ── Truncate fields (text only — SVGs are unlimited) ─────────────────
# The caps and the cuts are unchanged. Session 1062 makes a cut audible: just
# before it, one stderr WARNING names the field, its length and how much of it
# the cut drops, so the author can re-emit a shorter text instead of
# finding a clipped record on the feed. Measured on JOURNAL/events/ at the
# change: 497 of 6915 archived non-SVG messages are exactly 600 long, against
# at most 4 at each length from 590 to 599, so most of those 497 were cut.
# Stderr only and no change to the exit status, including when stderr is a
# pipe whose reader has gone (see "Broken stderr" below): the archived target
# and message are byte-identical to what this block stored before
# (tests/test-emit-truncation-warning.py pins that). The caps are plain
# assignments, deliberately NOT read from the environment: an override would
# change what the archive stores.
#
# Units. ${#VAR} and ${VAR:0:N} count in the shell's locale: characters under
# a UTF-8 locale, bytes under LC_ALL=C. The warning reports the same unit the
# cut used, and names it by measuring one two-byte UTF-8 character (U+00E9).
# Known and unchanged here: under LC_ALL=C a byte cut through a multibyte
# character leaves invalid UTF-8, session-record.py then refuses the payload
# and the event is neither archived nor sent (exit 1). The warning still
# prints first, which is why it says what the cut does, not what is stored.
# On a proved event whose target is in .sorry-db the length includes the
# "[rated ...]" note appended above; the warning says so.
#
# Broken stderr. The warning is the first stderr write on the normal path and
# it comes before the archive step. Written by this shell, a write to a pipe
# whose reader has gone raises SIGPIPE and kills emit.sh before the event is
# archived (the session-1062 review reproduced that: rc -13, nothing stored).
# So the printf runs in a subshell: SIGPIPE can kill only the subshell, and
# emit.sh goes on to archive and send the same bytes (rc 0; pinned by the
# test's broken_stderr_pipe case, and a mutant without the subshell is
# killed). The other advisory stderr lines on the event path now do the same
# (see "Stderr and a dead reader" at log_activity).
_EMIT_TARGET_CAP=120
_EMIT_MESSAGE_CAP=600
_emit_cut_warning() {  # <field> <length> <cap> [<note>]
    local unit=characters sample=$'\xc3\xa9'
    [ "${#sample}" -eq 1 ] || unit=bytes
    ( printf 'emit.sh: WARNING — %s is %d %s%s; truncated to the first %d, dropping %d.\n' \
        "$1" "$2" "$unit" "${4:-}" "$3" "$(( $2 - $3 ))" >&2 ) || true
}
if [ "${#TARGET}" -gt "$_EMIT_TARGET_CAP" ]; then
    _emit_cut_warning target "${#TARGET}" "$_EMIT_TARGET_CAP"
fi
TARGET="${TARGET:0:$_EMIT_TARGET_CAP}"
if [ "$EVENT_TYPE" != "sysmetrics" ] && [ "$EVENT_TYPE" != "vitals" ]; then
    case "$MESSAGE" in
        *"<svg"*) ;; # no truncation for SVG payloads
        *)
            if [ "${#MESSAGE}" -gt "$_EMIT_MESSAGE_CAP" ]; then
                _emit_cut_warning message "${#MESSAGE}" "$_EMIT_MESSAGE_CAP" \
                    "${_EMIT_ENRICHED:+, including the .sorry-db note emit.sh appended to this proved event}"
            fi
            MESSAGE="${MESSAGE:0:$_EMIT_MESSAGE_CAP}" ;;
    esac
fi

# ── Always log locally first ─────────────────────────────────────────
# One event = one line, ALWAYS. Multi-line payloads (pretty-printed vitals
# JSON, multi-line SVGs) used to bleed raw newlines into activity.log — as
# of the 2026-05-27 forensic audit ~90% of the file was JSON continuation
# lines, corrupting every line-oriented consumer (the emission-floor awk
# tally, analytics, dashboard log parsers). Collapse newlines/CRs to spaces
# for the LOCAL LOG LINE only; the structured $MESSAGE is preserved verbatim
# for the dashboard payload built below. (s574 fix — META/ots-forensic-audit-2026-05-27.md T2.1)
LOG_MESSAGE="${MESSAGE//$'\n'/ }"
LOG_MESSAGE="${LOG_MESSAGE//$'\r'/ }"
# Fold the Plain-Language Gloss into the LOCAL log line only (the dashboard
# payload keeps the clean message + the structured analogy field, so the card
# renders it once). This lets emission-compliance.py verify PLG coverage from
# the activity.log it already reads, with no new tracked file. Skip when the
# analogy already rode in via the "<formal> || <analogy>" message shorthand.
if [ -n "$ANALOGY" ]; then
    case "$LOG_MESSAGE" in
        *"||"*) ;;  # analogy already present in the message
        *)
            _LOG_AN="${ANALOGY//$'\n'/ }"; _LOG_AN="${_LOG_AN//$'\r'/ }"
            LOG_MESSAGE="${LOG_MESSAGE} || ${_LOG_AN}"
            [ -n "$ANALOGY_CONF" ] && LOG_MESSAGE="${LOG_MESSAGE} (plg ${ANALOGY_CONF}/100)"
            ;;
    esac
fi
log_activity "$(printf '[%s] %s | %s | %s' "$(date '+%H:%M:%S')" "$EVENT_TYPE" "$TARGET" "$LOG_MESSAGE")"

# ── Build and archive before any transport decision ──────────────────

GIT_HASH=$(git -C "$PROJECT_DIR" rev-parse --short HEAD 2>/dev/null || echo "")
BRANCH=$(git -C "$PROJECT_DIR" branch --show-current 2>/dev/null || echo "")

PAYLOAD=$(GIT_HASH="$GIT_HASH" BRANCH="$BRANCH" CHANNEL="$CHANNEL" DEPTH="$DEPTH" \
    ANALOGY="$ANALOGY" ANALOGY_CONF="$ANALOGY_CONF" ANALOGY_BREAKS="$ANALOGY_BREAKS" python3 -c "
import json, sys, os
from datetime import datetime, timezone
event = {
    'type': sys.argv[1],
    'target': sys.argv[2],
    'message': sys.argv[3],
    'timestamp': datetime.now(timezone.utc).isoformat(),
    'git_hash': os.environ.get('GIT_HASH', ''),
    'branch': os.environ.get('BRANCH', ''),
    'channel': os.environ.get('CHANNEL', 'activity'),
    'depth': int(os.environ.get('DEPTH', '2')),
}
# Plain-Language Gloss fields — only attach when present, so non-cognitive
# events stay lean. analogy_conf coerces to int; left out if non-numeric.
_an = os.environ.get('ANALOGY', '').strip()
if _an:
    event['analogy'] = _an
    _c = os.environ.get('ANALOGY_CONF', '').strip()
    if _c.isdigit():
        event['analogy_conf'] = max(0, min(100, int(_c)))
    _b = os.environ.get('ANALOGY_BREAKS', '').strip()
    if _b:
        event['analogy_breaks'] = _b
print(json.dumps(event))
" "$EVENT_TYPE" "$TARGET" "$MESSAGE" 2>/dev/null)

if [ -z "$PAYLOAD" ]; then
    echo "emit.sh: ERROR — event payload could not be constructed" >&2
    exit 1
fi

# The immutable archive is the durable record; queue retries reuse this exact
# payload and event_id. An unknown author/session stays unassigned.
#
# Gauge telemetry is NOT archived (s913 merge, Linux seat). The metrics channel
# (context|limits|sysmetrics|vitals|inverter) is "filtered to the gauges, never
# the feed" (channel routing above); it is pumped by daemons and hooks, not
# authored. Measured on the Linux seat at the merge: one session's activity.log
# held 202 context + 202 limits + 202 vitals lines against 14 authored or lifecycle lines,
# and push-inverter.sh --loop 60 emits `inverter` every minute whether or not a
# session is open. Archived, each of those is a tracked file under
# JOURNAL/events/<session>/ that `git add JOURNAL/` commits at close-out, and
# together they evict authored events from the 4000-event published window.
# Telemetry still reaches the dashboard gauges below, without an event_id (the
# worker's legacy path).
if [ "$CHANNEL" != "metrics" ]; then
    if ! PAYLOAD=$(printf '%s' "$PAYLOAD" | python3 "$DIR/session-record.py" --root "$PROJECT_DIR" archive-event); then
        echo "emit.sh: ERROR — event archive failed; no network delivery attempted" >&2
        exit 1
    fi
fi
if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then exit 0; fi
case "$DASH_URL" in https://*) ;; *) exit 0 ;; esac

# ── Session 614: at-emit richness feedback (non-fatal) ───────────────
# Pipe the payload through emission-schema.py so the author sees a hint
# ("Include the key insight, not just the name"; "insight is SVG-only —
# emit as figure") the MOMENT a thin message goes out — not in next
# session's briefing. Activity channel only; telemetry/lifecycle/figure
# are exempt. The event still emits regardless (schema is advisory).
# The hint is printed in a subshell (see "Stderr and a dead reader" at
# log_activity): the event is archived by now, but not yet sent or queued.
if [ "$CHANNEL" = "activity" ] && [ -f "$DIR/emission-schema.py" ]; then
    SCHEMA_WARN=$(printf '%s' "$PAYLOAD" | timeout 3 python3 "$DIR/emission-schema.py" 2>&1 >/dev/null)
    if [ -n "$SCHEMA_WARN" ]; then
        ( printf '%s\n' "$SCHEMA_WARN" >&2 ) || true
    fi
fi

# ── s891: name the cause, not just the symptom ───────────────────────
# The gloss flags are parsed from the ARGUMENT LIST (see _PLG_SCAN_FROM
# above), so a `--plg-conf 80` typed INSIDE the quoted message is inert
# text: the schema check then reports "confidence rating missing" and the
# author re-reads the protocol instead of the shell quoting. Hit twice in
# one session by an author who had the memory note open. If the literal
# flag is sitting in the message while its parsed value is empty, that is
# the diagnosis and there is only one thing it can be.
# Tests the RAW argument, not $MESSAGE: long messages are truncated to 600
# chars upstream, and a swallowed flag typically sits at the very end.
# Printed in a subshell, like SCHEMA_WARN above and for the same reason.
case "${3:-}" in
    *--plg*)
        if [ -z "$ANALOGY_CONF" ] || [ -z "$ANALOGY" ]; then
            (   # PLG_HINT block
                printf 'PLG_HINT: a --plg flag is inside the quoted message, so it was never parsed.\n' >&2
                printf '          Put the message in a variable and the flags AFTER it:\n' >&2
                printf '            MSG="…"; ANA="…"\n' >&2
                printf '            emit.sh %s <target> "$MSG" --plg "$ANA" --plg-conf 80\n' >&2
            ) || true
        fi ;;
esac

# Push with queue-on-failure
if push_event "$PAYLOAD"; then
    # Success — try flushing any queued events
    flush_queue
else
    # Failed — queue for later
    queue_event "$PAYLOAD"
    log_activity "$(printf '[%s] emit_queued | %s | dashboard unreachable' "$(date '+%H:%M:%S')" "$EVENT_TYPE")"
fi

# ── Auto-emit cascade event if proved unlocked 3+ sorrys ────────────
if [ -n "$CASCADE_EMIT" ]; then
    "$0" discovery "$TARGET" "$CASCADE_EMIT" &
fi

# ── Session 310: auto-emit celebration SVG on proved events ──────────
# Prior to 310 this was "Claude composes original SVG art when proving
# theorems" — i.e. a manual step that almost never fired (5 SVG-bearing
# insights across 30 sessions). Now emit.sh always auto-emits a
# non-deterministic 900×70 celebration SVG from the template generator;
# Claude can still hand-compose richer narrative SVGs when warranted and
# emit them as additional insights.
if [ "$EVENT_TYPE" = "proved" ] && [ -n "$TARGET" ]; then
    CELEB_GEN="$DIR/generate-celebration-svg.py"
    if [ -f "$CELEB_GEN" ]; then
        # The generator looks the theorem up in .sorry-db itself — its plain
        # meaning, symbolic identifier, Lean locator, and honesty bucket — and
        # emits a physics-bearing strip well under the 4 KB message cap (the old
        # ~16 KB fireworks were truncated by the API). The --explain block lets
        # the feed's "?" reveal the intuitive + grad levels.
        CELEB_SVG=$(python3 "$CELEB_GEN" "$TARGET" --explain \
            --db "$PROJECT_DIR/.sorry-db" 2>/dev/null)
        if [ -n "$CELEB_SVG" ]; then
            # Recurse into emit.sh as `figure` (NOT insight) — fire in the
            # background so the original `proved` event doesn't wait on it.
            # Session 614: the audit found 79% of `insight` events were these
            # content-free celebration SVGs, drowning real reasoning. Routing
            # them to `figure` keeps the cognitive stream honest; the feed
            # still renders the strip, just outside the Cognition lens.
            "$0" figure "celebration_${TARGET}" "$CELEB_SVG" &
        fi
    fi
fi
