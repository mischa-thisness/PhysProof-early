#!/bin/bash
# sync-heartbeats.sh — Lightweight sync of heartbeats.json to dashboard KV.
#
# Pushes the structured heartbeats payload to /api/heartbeats (POST), which
# stores it under the KV key "heartbeats". Safe to call from emit-heartbeat.sh
# and the post-commit hook — fast, no side effects on other KV keys.
#
# Sibling of sync-nature.sh (which now syncs only the pointer-stub
# Claude.Nature.md). Since session 575 the heartbeats live in heartbeats.md →
# heartbeats.json; this is their dedicated fast path so the live dashboard's
# HEARTBEATS frame updates on every heartbeat without a full session sync.
#
# Usage: ./scripts/sync-heartbeats.sh
# Regenerate heartbeats.json first (extract-heartbeats.py) if stale.

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$DIR/.." && pwd)"
LOGFILE="${PROJECT_DIR}/.sync-heartbeats.log"

log_result() {
    local line="$1" stamp
    stamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf '%s %s\n' "$stamp" "$line" >> "$LOGFILE" 2>/dev/null || true
    if [ -f "$LOGFILE" ]; then
        tail -n 200 "$LOGFILE" > "$LOGFILE.tmp" 2>/dev/null && mv "$LOGFILE.tmp" "$LOGFILE" 2>/dev/null || true
    fi
}

# Narrow env load: only the two keys we need, parsed rather than eval'd so a
# value is never run as shell code (SEC-19).
. "$DIR/_dotenv.sh"
dotenv_load "$PROJECT_DIR/.env" PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    log_result "SKIP missing-creds"
    exit 0
fi

HB_FILE="$PROJECT_DIR/heartbeats.json"
# Regenerate if missing OR STALE so callers don't have to.
#
# s906 fix: this block used to read `[ ! -f "$HB_FILE" ]` alone, so it
# regenerated only when heartbeats.json did not exist — never when it was
# merely out of date — while the header three lines above promised
# "Regenerate heartbeats.json first (extract-heartbeats.py) if stale."
# The effect was that this "dedicated fast path so the live dashboard's
# HEARTBEATS frame updates on every heartbeat" published whatever the file
# happened to contain, and a freshly written heartbeat reached the dashboard
# only if some OTHER caller had regenerated first. Caught by publishing
# heartbeat 667 and reading `latest_label` back as 666.
#
# The extractor costs about 0.1s on the full 666-entry file, so the staleness
# test is the only thing standing between correct and cheap: regenerate when
# the source is newer than the artifact, and unconditionally when `stat`
# cannot answer.
if [ -f "$DIR/extract-heartbeats.py" ]; then
    _hb_src="$PROJECT_DIR/heartbeats.md"
    _hb_regen=0
    if [ ! -f "$HB_FILE" ]; then
        _hb_regen=1
    elif [ -f "$_hb_src" ]; then
        if [ "$_hb_src" -nt "$HB_FILE" ]; then
            _hb_regen=1
        fi
    fi
    if [ "$_hb_regen" = "1" ]; then
        python3 "$DIR/extract-heartbeats.py" >/dev/null 2>&1 || true
    fi
fi
if [ ! -f "$HB_FILE" ]; then
    log_result "SKIP no-heartbeats-json"
    exit 0
fi

cd "$PROJECT_DIR"

if ! HDR_FILE="$(umask 077 && mktemp /tmp/physproof-hb-hdr-XXXXXX)"; then
    log_result "FAIL header-tempfile"
    echo "  heartbeats.json sync failed: cannot create private auth headers" >&2
    exit 1
fi
trap 'rm -f "$HDR_FILE"' EXIT
if ! printf 'X-Sync-Key: %s\n' "$SYNC_KEY" > "$HDR_FILE"; then
    log_result "FAIL header-write"
    exit 1
fi

PAYLOAD_BYTES="$(wc -c < "$HB_FILE" | tr -d ' ')"

# The Worker refuses a POST body over 16 MiB with HTTP 413
# (dashboard/src/api/routes.js, POST /api/heartbeats; the two caps are a
# matched pair, checked by tests/heartbeats-post-cap.mjs). It counts UTF-16
# units and this counts bytes, which are never fewer, so the warning below
# comes early rather than late. Past 85% it says so on every sync, so the
# next ceiling is announced weeks before a 413, not discovered by one.
HB_CAP_BYTES=$((16 * 1024 * 1024))
if [ "$((PAYLOAD_BYTES * 100))" -gt "$((HB_CAP_BYTES * 85))" ]; then
    log_result "WARN near-cap bytes=$PAYLOAD_BYTES cap=$HB_CAP_BYTES"
    echo "  warning: heartbeats.json is $PAYLOAD_BYTES bytes, over 85% of the $HB_CAP_BYTES-byte POST cap; raise the cap in routes.js and here, or page the feed" >&2
fi

# POST the heartbeats.json body verbatim; the worker stores it under KV
# "heartbeats". Stream from file to sidestep argv limits on the multi-MB payload.
HTTP_CODE="$(curl -sS -X POST "${DASH_URL}/api/heartbeats" \
    -H "Content-Type: application/json" \
    -H @"$HDR_FILE" \
    --data-binary @"$HB_FILE" \
    --max-time 20 \
    -o /dev/null \
    -w '%{http_code}' 2>>"$LOGFILE.curlerr" || echo '')"

if [ "$HTTP_CODE" = "200" ]; then
    log_result "OK http=200 bytes=$PAYLOAD_BYTES"
    echo "  heartbeats.json synced to dashboard ($PAYLOAD_BYTES bytes)"
    exit 0
else
    curl_tail=""
    if [ -f "$LOGFILE.curlerr" ]; then
        curl_tail="$(tail -c 200 "$LOGFILE.curlerr" 2>/dev/null | tr '\n' ' ')"
        rm -f "$LOGFILE.curlerr"
    fi
    log_result "FAIL http=${HTTP_CODE:-empty} bytes=$PAYLOAD_BYTES stderr=${curl_tail:-none}"
    echo "  heartbeats.json sync failed (HTTP ${HTTP_CODE:-empty}, see $LOGFILE)" >&2
    exit 1
fi
