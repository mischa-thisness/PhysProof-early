#!/bin/bash
# sync-nature.sh — Lightweight sync of Claude.Nature.md to dashboard KV.
#
# Pushes just the nature file + metadata to /api/claude-nature (POST).
# Safe to call from post-commit hooks — fast, no side effects on other KV keys.
#
# Usage: ./scripts/sync-nature.sh
# Called automatically by .git/hooks/post-commit when Claude.Nature.md changes.
#
# Failure handling:
#   - Writes a one-line timestamped result to $LOGFILE (kept for 200 lines).
#   - POSTs via --data-binary @tmpfile to avoid argv size / newline issues
#     that silently broke the -d "$PAYLOAD" path on larger heartbeats.
#   - Preserves curl stderr (no 2>/dev/null) so background hook runs still
#     log the HTTP reason.

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(cd "$DIR/.." && pwd)"
LOGFILE="${PROJECT_DIR}/.sync-nature.log"

log_result() {
    # Append one line, prune to last 200.
    local line="$1"
    local stamp
    stamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf '%s %s\n' "$stamp" "$line" >> "$LOGFILE" 2>/dev/null || true
    if [ -f "$LOGFILE" ]; then
        tail -n 200 "$LOGFILE" > "$LOGFILE.tmp" 2>/dev/null && mv "$LOGFILE.tmp" "$LOGFILE" 2>/dev/null || true
    fi
}

# Narrow env load: only the two keys we need, not everything in .env (avoids
# leaking unrelated secrets into the subprocess / bash -x output). Parsed, not
# eval'd, so a value is never run as shell code (SEC-19).
. "$DIR/_dotenv.sh"
dotenv_load "$PROJECT_DIR/.env" PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

if [ -z "$DASH_URL" ] || [ -z "$SYNC_KEY" ]; then
    log_result "SKIP missing-creds"
    exit 0
fi

NATURE_FILE="$PROJECT_DIR/Claude.Nature.md"
if [ ! -f "$NATURE_FILE" ]; then
    log_result "SKIP no-nature-file"
    exit 0
fi

cd "$PROJECT_DIR"

# Payload file + header file — mktemp so concurrent hook invocations don't
# clobber each other.  Cleaned up on any exit path.
PAYLOAD_FILE="$(umask 077 && mktemp /tmp/physproof-nature-XXXXXX.json)"
HDR_FILE="$(umask 077 && mktemp /tmp/physproof-nature-hdr-XXXXXX.txt)"
trap 'rm -f "$PAYLOAD_FILE" "$HDR_FILE"' EXIT

# Emit payload JSON via the shared metadata module.  Keeping Python stderr
# visible on failure instead of silently swallowing it.
if ! python3 "${DIR}/_nature_meta.py" "$NATURE_FILE" > "$PAYLOAD_FILE" 2>/tmp/physproof-nature-err.$$; then
    err="$(cat /tmp/physproof-nature-err.$$ 2>/dev/null | head -c 200)"
    rm -f /tmp/physproof-nature-err.$$
    log_result "FAIL payload-build: $err"
    echo "  Claude.Nature.md sync failed (payload build: $err)" >&2
    exit 1
fi
rm -f /tmp/physproof-nature-err.$$

PAYLOAD_BYTES="$(wc -c < "$PAYLOAD_FILE" | tr -d ' ')"

# X-Sync-Key via header file so the key never appears in argv / ps.
printf 'X-Sync-Key: %s\n' "$SYNC_KEY" > "$HDR_FILE"

# POST — stream body from file to sidestep shell argv limits on large
# payloads (226KB+ Nature.md + embedded UTF-8 used to silently fail on the
# old -d "$PAYLOAD" path).  stderr retained for hook-level diagnostics.
HTTP_CODE="$(curl -sS -X POST "${DASH_URL}/api/claude-nature" \
    -H "Content-Type: application/json" \
    -H @"$HDR_FILE" \
    --data-binary @"$PAYLOAD_FILE" \
    --max-time 15 \
    -o /dev/null \
    -w '%{http_code}' 2>>"$LOGFILE.curlerr" || echo '')"

if [ "$HTTP_CODE" = "200" ]; then
    log_result "OK http=200 bytes=$PAYLOAD_BYTES"
    echo "  Claude.Nature.md synced to dashboard ($PAYLOAD_BYTES bytes)"
    exit 0
else
    # Include a tail of curl stderr in the log for debuggability.
    curl_tail=""
    if [ -f "$LOGFILE.curlerr" ]; then
        curl_tail="$(tail -c 200 "$LOGFILE.curlerr" 2>/dev/null | tr '\n' ' ')"
        rm -f "$LOGFILE.curlerr"
    fi
    log_result "FAIL http=${HTTP_CODE:-empty} bytes=$PAYLOAD_BYTES stderr=${curl_tail:-none}"
    echo "  Claude.Nature.md sync failed (HTTP ${HTTP_CODE:-empty}, see $LOGFILE)" >&2
    exit 1
fi
