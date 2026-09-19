#!/bin/bash
# emit-flush-selftest.sh — exercises every branch of emit.sh's bounded flush
# (prop-2026-08-24-002, s905) against a stubbed `curl`, in a throwaway
# project directory. Never touches the real queue or the network.
#
#   bash tests/emit-flush-selftest.sh      # exit 0 = all cases pass
#
# Cases: (1) dashboard down — the failure streak stops the flush after
# FAIL_STREAK attempts and every other event is deferred, none lost;
# (2) dashboard up — the MAX_EVENTS ceiling sends exactly that many and
# defers the rest; (3) day-old events are archived, not replayed;
# (4) a killed-flush orphan is reclaimed under a fixed-form name, its events
# processed, and no ".r<pid>" suffix chain is created;
# (5) conservation — sent + requeued + archived == events in;
# (6) the wall-time budget stops the flush.
set -uo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
mkdir -p "$T/scripts" "$T/JOURNAL" "$T/bin"
cp "$REPO/scripts/emit.sh" "$T/scripts/emit.sh"
Q="$T/.emit-queue"; A="$T/.emit-queue-archive"

# Stub curl: `CURL_MODE=up` answers 200, `down` answers 000 with exit 7.
# Counts every POST so the test can see how many pushes were attempted.
cat > "$T/bin/curl" <<'EOF'
#!/bin/bash
echo x >> "$STUB_COUNT"
ls "$STUB_DIR"/.emit-queue.flushing* >> "$STUB_SEEN" 2>/dev/null
if [ "${CURL_MODE:-down}" = "up" ]; then printf '\n200'; exit 0; fi
printf '\n000'; exit 7
EOF
chmod +x "$T/bin/curl"
export PATH="$T/bin:$PATH"
export PHYSPROOF_DASH_URL="https://stub.invalid" PHYSPROOF_SYNC_KEY="k"
export STUB_COUNT="$T/count" STUB_SEEN="$T/seen" STUB_DIR="$T"

FAILS=0
check() { if eval "$1"; then echo "  ok   $2"; else echo "  FAIL $2  ($1)"; FAILS=$((FAILS+1)); fi; }
lines() { [ -f "$1" ] || { echo 0; return; }; grep -c . "$1" || true; }  # grep -c prints 0 AND exits 1 on no match
now_ts() { date -d "$1" '+%Y-%m-%dT%H:%M:%S.000000'; }
mkq() { # mkq <file> <n> <age-spec>
    local i; for i in $(seq 1 "$2"); do
        printf '{"type": "t", "message": "%s-%d", "timestamp": "%s"}\n' "$3" "$i" "$(now_ts "$3")"
    done >> "$1"; }
reset() { rm -f "$Q" "$A" "$T"/.emit-queue.flushing* "$STUB_COUNT" "$STUB_SEEN"; : > "$STUB_COUNT"; : > "$STUB_SEEN"; }
run_flush() { EMIT_FLUSH_FAIL_STREAK=3 EMIT_FLUSH_MAX_EVENTS=5 EMIT_FLUSH_BUDGET_S=60 \
    EMIT_FLUSH_STALE_H=24 bash "$T/scripts/emit.sh" --flush >/dev/null 2>&1; }

echo "case 1: dashboard down"
reset; mkq "$Q" 40 "now"
CURL_MODE=down run_flush
check '[ "$(lines "$STUB_COUNT")" -eq 3 ]' "exactly FAIL_STREAK=3 pushes attempted"
check '[ "$(lines "$Q")" -eq 40 ]' "all 40 events still queued (3 failed + 37 deferred)"
check '[ "$(lines "$A")" -eq 0 ]' "nothing archived"
check 'grep -q "stopped: fail_streak" "$T/JOURNAL/activity.log"' "log names the stop reason"

echo "case 2: dashboard up, ceiling"
reset; mkq "$Q" 12 "now"
CURL_MODE=up run_flush
check '[ "$(lines "$STUB_COUNT")" -eq 5 ]' "exactly MAX_EVENTS=5 pushes"
check '[ "$(lines "$Q")" -eq 7 ]' "7 deferred to the next invocation"
CURL_MODE=up run_flush; CURL_MODE=up run_flush
check '[ "$(lines "$Q")" -eq 0 ]' "backlog drains across invocations (5+5+2)"

echo "case 3: horizon"
reset; mkq "$Q" 4 "3 days ago"; mkq "$Q" 3 "now"
CURL_MODE=up run_flush
check '[ "$(lines "$A")" -eq 4 ]' "4 day-old events archived"
check '[ "$(lines "$STUB_COUNT")" -eq 3 ]' "only the 3 fresh events pushed"
check '[ "$(lines "$Q")" -eq 0 ]' "queue empty"

echo "case 4: orphan reclaim"
reset
O="$T/.emit-queue.flushing.111.r222.r333"; mkq "$O" 2 "now"
touch -d "20 minutes ago" "$O"
CURL_MODE=down run_flush
check '[ ! -e "$O" ]' "orphan reclaimed (old name gone)"
check '! ls "$T"/.emit-queue.flushing* >/dev/null 2>&1' "no snapshot left behind"
check '[ "$(lines "$Q")" -eq 2 ]' "orphan's events requeued, not lost"
# The name the orphan is held under DURING the push is what a killed flush
# would leave behind; it must be the fixed form, not the old name + ".r<pid>".
check 'grep -q "flushing.reclaim." "$STUB_SEEN"' "held under the fixed-form reclaim name"
check '! grep -q "r333.r" "$STUB_SEEN"' "no .r<pid> appended to the old name"

echo "case 6: wall-time budget"
reset; mkq "$Q" 6 "now"
CURL_MODE=up EMIT_FLUSH_FAIL_STREAK=3 EMIT_FLUSH_MAX_EVENTS=50 EMIT_FLUSH_BUDGET_S=0 \
    EMIT_FLUSH_STALE_H=24 bash "$T/scripts/emit.sh" --flush >/dev/null 2>&1
check '[ "$(lines "$STUB_COUNT")" -eq 0 ]' "budget 0 s: no push attempted"
check '[ "$(lines "$Q")" -eq 6 ]' "all 6 deferred"
check 'grep -q "stopped: budget" "$T/JOURNAL/activity.log"' "log names the budget stop"

echo "case 5: conservation"
reset; mkq "$Q" 3 "2 days ago"; mkq "$Q" 9 "now"
CURL_MODE=up run_flush
sent=$(lines "$STUB_COUNT"); left=$(lines "$Q"); arch=$(lines "$A")
check '[ $((sent + left + arch)) -eq 12 ]' "sent($sent) + queued($left) + archived($arch) == 12"

if [ "$FAILS" -gt 0 ]; then echo "emit-flush-selftest: $FAILS FAILED"; exit 1; fi
echo "emit-flush-selftest: all cases pass"
