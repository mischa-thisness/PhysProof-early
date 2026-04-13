#!/bin/bash
# emit.sh — Unified emission CLI for the PhysProof live dashboard
#
# Single entry point for ALL dashboard emissions: activity events, metrics,
# health checks, and queue management.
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
QUEUE_FILE="$PROJECT_DIR/.emit-queue"

# ── Load env ─────────────────────────────────────────────────────────
if [ -f "$PROJECT_DIR/.env" ]; then
    PHYSPROOF_DASH_URL="${PHYSPROOF_DASH_URL:-$(grep PHYSPROOF_DASH_URL "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2-)}"
    PHYSPROOF_SYNC_KEY="${PHYSPROOF_SYNC_KEY:-$(grep PHYSPROOF_SYNC_KEY "$PROJECT_DIR/.env" 2>/dev/null | cut -d= -f2-)}"
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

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

    if [ $CURL_EXIT -ne 0 ] || [ "${HTTP_CODE:-0}" -ge 400 ]; then
        return 1
    fi
    return 0
}

# ── Queue management ─────────────────────────────────────────────────
queue_event() {
    local payload="$1"
    echo "$payload" >> "$QUEUE_FILE"
}

flush_queue() {
    [ -f "$QUEUE_FILE" ] || return 0
    [ -s "$QUEUE_FILE" ] || { rm -f "$QUEUE_FILE"; return 0; }
    local TEMP
    TEMP=$(mktemp)
    local flushed=0 failed=0
    while IFS= read -r line; do
        if [ -n "$line" ] && push_event "$line"; then
            flushed=$((flushed + 1))
        elif [ -n "$line" ]; then
            echo "$line" >> "$TEMP"
            failed=$((failed + 1))
        fi
    done < "$QUEUE_FILE"
    if [ -s "$TEMP" ]; then
        mv "$TEMP" "$QUEUE_FILE"
    else
        rm -f "$TEMP" "$QUEUE_FILE"
    fi
    [ $flushed -gt 0 ] && printf '[%s] queue_flush | %d sent, %d remain\n' "$(date '+%H:%M:%S')" "$flushed" "$failed" >> "$PROJECT_DIR/JOURNAL/activity.log"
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
        RESULT=$(python3 -c "
import json, os, glob, sys, time
base = '$SESSION_BASE'
max_ctx = $CONTEXT_MAX
main_files = sorted(glob.glob(f'{base}/*.jsonl'), key=os.path.getmtime, reverse=True)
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
" 2>/dev/null)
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
    exec "$0" limits "" "5h:${H5_U}/${H5_T}/${H5_R},7d:${D7_U}/${D7_T}/${D7_R}"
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
            API_FILE=$(umask 077 && mktemp /tmp/physproof-api-XXXXXX.json)
            VARS_FILE=$(umask 077 && mktemp /tmp/physproof-vars-XXXXXX.sh)
            trap "rm -f '$API_FILE' '$VARS_FILE'" EXIT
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
            rm -f "$API_FILE" "$VARS_FILE"
        fi
    fi
    if [ "$H5_TOTAL" -gt 0 ] 2>/dev/null || [ "$D7_TOTAL" -gt 0 ] 2>/dev/null; then
        "$0" --limits "$H5_USED" "$H5_TOTAL" "$H5_RESET" "$D7_USED" "$D7_TOTAL" "$D7_RESET"
    fi

    # Session vitals
    "$0" --vitals

    # Mark stats as emitted
    date -Iseconds > "$PROJECT_DIR/.emit-stats-done"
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
DEPTH="${4:-2}"

# Channel routing: gauge events → metrics, everything else → activity
case "$EVENT_TYPE" in
    context|limits|sysmetrics|vitals|inverter) CHANNEL="metrics" ;;
    *) CHANNEL="activity" ;;
esac

# ── Auto-enrich proved events ────────────────────────────────────────
CASCADE_EMIT=""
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

# ── Truncate fields ──────────────────────────────────────────────────
TARGET="${TARGET:0:120}"
if [ "$EVENT_TYPE" != "sysmetrics" ] && [ "$EVENT_TYPE" != "vitals" ]; then
    case "$MESSAGE" in
        *"<svg"*) MAX_MSG=4000 ;;
        *) MAX_MSG=600 ;;
    esac
    MESSAGE="${MESSAGE:0:$MAX_MSG}"
fi

# ── Always log locally first ─────────────────────────────────────────
mkdir -p "$PROJECT_DIR/JOURNAL"
printf '[%s] %s | %s | %s\n' "$(date '+%H:%M:%S')" "$EVENT_TYPE" "$TARGET" "$MESSAGE" >> "$PROJECT_DIR/JOURNAL/activity.log"

# ── Build payload and push ───────────────────────────────────────────
if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    exit 0
fi
case "$DASH_URL" in https://*) ;; *) exit 0 ;; esac

GIT_HASH=$(git -C "$PROJECT_DIR" rev-parse --short HEAD 2>/dev/null || echo "")
BRANCH=$(git -C "$PROJECT_DIR" branch --show-current 2>/dev/null || echo "")

PAYLOAD=$(GIT_HASH="$GIT_HASH" BRANCH="$BRANCH" CHANNEL="$CHANNEL" DEPTH="$DEPTH" python3 -c "
import json, sys, os
from datetime import datetime
event = {
    'type': sys.argv[1],
    'target': sys.argv[2],
    'message': sys.argv[3],
    'timestamp': datetime.now().isoformat(),
    'git_hash': os.environ.get('GIT_HASH', ''),
    'branch': os.environ.get('BRANCH', ''),
    'channel': os.environ.get('CHANNEL', 'activity'),
    'depth': int(os.environ.get('DEPTH', '2')),
}
print(json.dumps(event))
" "$EVENT_TYPE" "$TARGET" "$MESSAGE" 2>/dev/null)

if [ -z "$PAYLOAD" ]; then
    exit 0
fi

# Push with queue-on-failure
if push_event "$PAYLOAD"; then
    # Success — try flushing any queued events
    flush_queue
else
    # Failed — queue for later
    queue_event "$PAYLOAD"
    printf '[%s] emit_queued | %s | dashboard unreachable\n' "$(date '+%H:%M:%S')" "$EVENT_TYPE" >> "$PROJECT_DIR/JOURNAL/activity.log"
fi

# ── Auto-emit cascade event if proved unlocked 3+ sorrys ────────────
if [ -n "$CASCADE_EMIT" ]; then
    "$0" discovery "$TARGET" "$CASCADE_EMIT" &
fi

# ── Auto-emit celebration SVG for high-impact proved events ──────────
if [ "$EVENT_TYPE" = "proved" ] && [ -n "$TARGET" ]; then
    UNBLOCK_COUNT=$(python3 -c "
import json, sys
try:
    with open(sys.argv[1]) as f:
        db = json.load(f)
    t = sys.argv[2]
    for e in db.get('sorrys', []):
        dn = e.get('decl_name', '')
        if dn == t or dn.endswith('.' + t):
            print(len(e.get('blocks', [])))
            break
    else:
        print(0)
except Exception:
    print(0)
" "$PROJECT_DIR/.sorry-db" "$TARGET" 2>/dev/null || echo 0)
    if [ "${UNBLOCK_COUNT:-0}" -ge 2 ]; then
        DIFF_LABEL=$(python3 -c "
import json, sys
try:
    with open(sys.argv[1]) as f:
        db = json.load(f)
    t = sys.argv[2]
    for e in db.get('sorrys', []):
        dn = e.get('decl_name', '')
        if dn == t or dn.endswith('.' + t):
            print(e.get('difficulty', 'UNKNOWN'))
            break
except Exception:
    print('UNKNOWN')
" "$PROJECT_DIR/.sorry-db" "$TARGET" 2>/dev/null || echo "UNKNOWN")
        STAR_R=$((4 + UNBLOCK_COUNT))
        [ "$STAR_R" -gt 12 ] && STAR_R=12
        CELEBRATION_SVG="<svg viewBox=\"0 0 900 70\" xmlns=\"http://www.w3.org/2000/svg\">
<rect width=\"900\" height=\"70\" fill=\"#0d1117\" rx=\"4\"/>
<circle cx=\"40\" cy=\"35\" r=\"${STAR_R}\" fill=\"#50fa7b\" opacity=\"0.9\">
<animate attributeName=\"r\" values=\"${STAR_R};$((STAR_R+3));${STAR_R}\" dur=\"2s\" repeatCount=\"indefinite\"/>
</circle>
<text x=\"65\" y=\"24\" fill=\"#50fa7b\" font-size=\"9\" font-family=\"monospace\" font-weight=\"bold\">PROVED</text>
<text x=\"65\" y=\"40\" fill=\"#f8f8f2\" font-size=\"8\" font-family=\"monospace\">${TARGET}</text>
<text x=\"65\" y=\"55\" fill=\"#bd93f9\" font-size=\"7\" font-family=\"monospace\">${DIFF_LABEL} | unblocks ${UNBLOCK_COUNT} sorrys</text>
<line x1=\"450\" y1=\"10\" x2=\"450\" y2=\"60\" stroke=\"#6272a4\" stroke-width=\"0.5\" opacity=\"0.3\"/>
<text x=\"470\" y=\"40\" fill=\"#8be9fd\" font-size=\"7\" font-family=\"monospace\" opacity=\"0.7\">cascade ripple</text>
</svg>"
        "$0" insight "$TARGET" "$CELEBRATION_SVG" 1 &
    fi
fi
