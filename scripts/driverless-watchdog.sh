#!/bin/bash
# driverless-watchdog.sh — detect a DRIVERLESS session (prop-2026-08-02-002).
#
# Three sessions in two days shared one shape: a session-loop resume's warm
# start composes the briefing and emits session_start, but no agent ever
# ingests the briefing — the machinery survives while the cognition goes
# missing. The s772 improvised watcher caught one on first real use; this
# makes it permanent.
#
# COGNITION-SHAPED, NOT LIVENESS-SHAPED. Trigger: "session_start emitted AND
# no briefing-ingestion signal within DRIVERLESS_MIN minutes". Process
# liveness is never consulted. On fire: ONE 'stuck' event per episode.
# NEVER auto-drives, never restarts anything. All failure modes exit 0.
#
# Ingestion signal — two, either one silences (bias to silence):
#   (a) PRIMARY, file-based: mark-briefing-ingested.sh stamps
#       .state/stamps/briefing-ingested (legacy .briefing-ingested). Marker
#       mtime >= .session-briefing.md mtime  <=>  the CURRENT briefing was
#       ingested. Chosen primary because mtimes are date-aware epochs;
#       activity.log's [HH:MM:SS] prefixes alias at 24h and the log rotates.
#   (b) SECONDARY, log-based: mark-briefing-ingested.sh also emits
#       `strategy | session_<N> | session <N>: briefing ingested; ...` and
#       `session_start | session_<N> | briefing ingested — ...`. A full-log
#       grep for either, keyed on the session number of the LAST session_start
#       in the tail. Rescues (a) when a briefing is recomposed mid-session
#       after ingestion; also means a re-used session number that ingested
#       earlier stays silent by design (the live s797 warm re-start shape).
# Grace is anchored on the briefing's mtime: the warm start emits
# session_start FIRST, then composes (s797: start 17:20:36, compose complete
# 17:22:57), so the briefing mtime is the later, conservative anchor.
#
# Companion invariant (same tail scan, the ghost-773 shape): a recent
# `session_end | <M> | ...` with no `session_start | session_<M> |` earlier
# in the log → one 'stuck' per session number. (Log rotation could orphan a
# legitimate end; the per-number sentinel caps that at one alert ever.)
#
# Detection window: the tail scan covers ~1.5-2 h of pure-telemetry lines at
# the daemons' ~65 s cadence — ample for a 25-min grace on a timer-cadence
# caller (daemon-watchdog.sh hosts us next to its dormancy sibling).
#
# Env: PHYSPROOF_DRIVERLESS_MIN (grace, default 25), PHYSPROOF_ACTIVITY_LOG,
# PHYSPROOF_DRIVERLESS_TAIL (default 400). Test seams (defaults = live
# behavior): PHYSPROOF_DRIVERLESS_ROOT (dir holding briefing / marker /
# sentinels), PHYSPROOF_EMIT_SH (stubbed in the sandbox test).
#
# WHAT THIS MEASURES, AND WHAT IT DOES NOT (s894, measured over the whole
# archive: 26 firings, 23 distinct sessions, 2026-03 → 2026-08).
#   * 22 of the 23 flagged sessions went on to author commits and write a real
#     journal (8.8–46 KB). They were not abandoned; the HANDSHAKE was late or
#     skipped.
#   * The one exception, s827, lost nothing either: s826's own journal records
#     that a warm start minted `.session-number = 827` while a detached
#     environment replay held the loop lock, and the phantom-session guard
#     rewound the number before close-out. Its single artifact, heartbeat 548,
#     survives in heartbeats.md.
#   * One session did orphan work — s819, 93 lines across deploy-dashboard.sh
#     and DASHBOARD-GUIDE.md — and s820 rescued it by reading the tree. The
#     alarm did not do the rescuing.
#   * The ages pile at the threshold: 16 of 26 firings report 25–28 minutes.
#     The alarm fires the instant the grace expires and NEVER WITHDRAWS, so a
#     transient two-minute overrun became a permanent record that the
#     cross-session digest then counted 21 times as a current blocker.
#   * The one true positive (s827) fired at 26 minutes, inside that same
#     cluster. Age carries no discriminating signal, so raising the grace does
#     not fix it — RETRACTION does, and `mark-briefing-ingested.sh` now clears
#     the sentinel and emits a `calibration` retraction when it stamps.
# So the message says what was measured (no handshake yet) and stops asserting
# what this predicate cannot see (that no cognition is happening).
set -u
cd "$(dirname "$0")/.." 2>/dev/null || exit 0

DRIVERLESS_MIN="${PHYSPROOF_DRIVERLESS_MIN:-25}"
ROOT="${PHYSPROOF_DRIVERLESS_ROOT:-.}"
LOG="${PHYSPROOF_ACTIVITY_LOG:-$ROOT/JOURNAL/activity.log}"
EMIT="${PHYSPROOF_EMIT_SH:-scripts/emit.sh}"
TAIL_N="${PHYSPROOF_DRIVERLESS_TAIL:-400}"

# ── Self-test ─────────────────────────────────────────────────────────────
# s894. The header has advertised these seams (PHYSPROOF_DRIVERLESS_ROOT,
# PHYSPROOF_EMIT_SH) as "stubbed in the sandbox test" since the script was
# written. There was no sandbox test — the seams existed and nothing drove
# them. Seven cases, both sides of every branch, run against the REAL script
# through the seams rather than against a reimplementation.
_dw_selftest() {
    local tmp fails=0
    tmp="$(mktemp -d)" || return 1
    trap 'rm -rf "$tmp"' RETURN
    mkdir -p "$tmp/JOURNAL"
    cat > "$tmp/emit-stub.sh" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >> "$PHYSPROOF_DW_EMITLOG"
STUB
    chmod +x "$tmp/emit-stub.sh"
    _seed() {  # $1 = session number
        printf '[10:00:00] session_start | session_%s | session %s starting\n' "$1" "$1" \
            > "$tmp/JOURNAL/activity.log"
    }
    _run() {   # runs the real script through the seams; echoes what was emitted
        : > "$tmp/emitted"
        PHYSPROOF_DRIVERLESS_ROOT="$tmp" \
        PHYSPROOF_ACTIVITY_LOG="$tmp/JOURNAL/activity.log" \
        PHYSPROOF_EMIT_SH="$tmp/emit-stub.sh" \
        PHYSPROOF_DW_EMITLOG="$tmp/emitted" \
        PHYSPROOF_DRIVERLESS_MIN="${1:-25}" \
            bash "$0" >/dev/null 2>&1
        # `grep -c` prints 0 AND exits 1 on no match, so a `|| echo 0` fallback
        # emits a second line and every comparison below fails. Count lines.
        local n; n=$(grep 'driverless_session' "$tmp/emitted" 2>/dev/null | wc -l)
        printf '%s' "$n"
    }
    _chk() {   # $1 expected-count $2 actual $3 label
        if [ "$1" = "$2" ]; then printf '  ok   %s\n' "$3"
        else printf '  FAIL %s (expected %s driverless emissions, got %s)\n' "$3" "$1" "$2"; fails=$((fails+1)); fi
    }
    _stale() { touch -d "@$(( $(date +%s) - $1 ))" "$2"; }

    _seed 900
    # A. briefing 60m old, no marker at all → MUST fire
    rm -f "$tmp/.driverless-alerted" "$tmp/.state/stamps/briefing-ingested" "$tmp/.briefing-ingested"
    echo briefing > "$tmp/.session-briefing.md"; _stale 3600 "$tmp/.session-briefing.md"
    _chk 1 "$(_run)" "A fires when the briefing is 60m old and never ingested"
    # B. same episode again → MUST be silent (sentinel dedup)
    _chk 0 "$(_run)" "B stays silent on the same episode (sentinel dedup)"
    # C. re-compose (fresh mtime, still stale) → MUST re-arm and fire.
    # The staleness differs from A's on purpose: the sentinel keys on
    # (session, briefing mtime) at ONE-SECOND resolution, so two composes
    # landing in the same second are one episode. Harmless live (composes are
    # minutes apart); fatal to a test that reuses A's offset. Found by this
    # test on its first run.
    echo briefing2 > "$tmp/.session-briefing.md"; _stale 3000 "$tmp/.session-briefing.md"
    _chk 1 "$(_run)" "C re-arms on a fresh compose"
    # D. marker NEWER than the briefing → MUST be silent (ingestion signal a)
    rm -f "$tmp/.driverless-alerted"
    mkdir -p "$tmp/.state/stamps"; touch "$tmp/.state/stamps/briefing-ingested"
    _chk 0 "$(_run)" "D stays silent once the marker is newer than the briefing"
    # E. briefing inside the grace → MUST be silent
    rm -f "$tmp/.driverless-alerted" "$tmp/.state/stamps/briefing-ingested"
    echo briefing3 > "$tmp/.session-briefing.md"; _stale 300 "$tmp/.session-briefing.md"
    _chk 0 "$(_run)" "E stays silent inside the 25m grace (briefing 5m old)"
    # F. per-session ingestion line in the log → MUST be silent (signal b)
    rm -f "$tmp/.driverless-alerted"
    echo briefing4 > "$tmp/.session-briefing.md"; _stale 3600 "$tmp/.session-briefing.md"
    printf '[10:05:00] strategy | session_900 | session 900: briefing ingested; more to follow\n' \
        >> "$tmp/JOURNAL/activity.log"
    _chk 0 "$(_run)" "F stays silent on the logged ingestion signal (b)"
    # G. a session_end after the last session_start closes the episode
    rm -f "$tmp/.driverless-alerted"
    _seed 901
    printf '[10:06:00] session_end | 901 | done\n' >> "$tmp/JOURNAL/activity.log"
    printf '[10:07:00] session_start | session_901 | session 901 starting\n' \
        >> "$tmp/JOURNAL/activity.log"
    printf '[10:08:00] session_end | 901 | done\n' >> "$tmp/JOURNAL/activity.log"
    echo briefing5 > "$tmp/.session-briefing.md"; _stale 3600 "$tmp/.session-briefing.md"
    _chk 0 "$(_run)" "G stays silent when a session_end follows the session_start"
    # H. COUPLING GUARD. The retraction lives in the other script, and the only
    # thing joining them is the sentinel's filename. If either side renames it
    # the retraction becomes a silent no-op and the alert goes back to never
    # withdrawing — with both self-tests still green. So pin the name here,
    # where the sentinel is written.
    # Anchored on the ASSIGNMENT, not on any occurrence of the string: the
    # first version of this check grepped the bare name and passed on the
    # comment three lines above the code. Renaming the variable's value left it
    # green. Caught by mutation, which is the only thing that would have.
    if grep -qE '^DRIVERLESS_SENTINEL="\.driverless-alerted"$' \
            scripts/mark-briefing-ingested.sh 2>/dev/null; then
        printf '  ok   H mark-briefing-ingested.sh assigns this script'"'"'s sentinel name\n'
    else
        printf '  FAIL H mark-briefing-ingested.sh no longer ASSIGNS .driverless-alerted — the retraction is a silent no-op\n'
        fails=$((fails+1))
    fi

    if [ "$fails" -eq 0 ]; then echo "driverless-watchdog self-test: 8 checks, 0 failed"; echo PASS; return 0
    else echo "driverless-watchdog self-test: 8 checks, $fails failed"; echo FAIL; return 1; fi
}
if [ "${1:-}" = "--self-test" ]; then _dw_selftest; exit $?; fi

[ -f "$LOG" ] || exit 0
now=$(date +%s)
tailbuf=$(tail -n "$TAIL_N" "$LOG" 2>/dev/null) || exit 0

# ── Companion: ghost session_end (no session_start earlier in the log) ──
ends=$(printf '%s\n' "$tailbuf" | grep -E '^\[[0-9:]+\] session_end \| [0-9]+ \|' 2>/dev/null)
while IFS= read -r end_line; do
    [ -n "$end_line" ] || continue
    M=$(printf '%s' "$end_line" | sed -E 's/^\[[0-9:]+\] session_end \| ([0-9]+) \|.*/\1/')
    case "$M" in ''|*[!0-9]*) continue ;; esac
    grep -qx "$M" "$ROOT/.ghost-session-alerted" 2>/dev/null && continue
    end_ln=$(grep -nF "$end_line" "$LOG" 2>/dev/null | head -1 | cut -d: -f1)
    [ -n "$end_ln" ] || continue
    if ! head -n "$(( end_ln - 1 ))" "$LOG" 2>/dev/null \
            | grep -qE "^\[[0-9:]+\] session_start \| session_${M} \|"; then
        bash "$EMIT" stuck "ghost_session_end" \
            "session_end for session ${M} has no session_start earlier in the log (ghost-773 shape) — a close-out ran for a session that never opened; investigate the loop's session accounting, do not auto-repair" 2>/dev/null || true
        echo "$M" >> "$ROOT/.ghost-session-alerted" 2>/dev/null || true
    fi
done <<GHOST_EOF
$ends
GHOST_EOF

# ── Main: driverless session (session_start, briefing never ingested) ──
last_start=$(printf '%s\n' "$tailbuf" | grep -E '^\[[0-9:]+\] session_start \| session_[0-9]+ \|' | tail -1)
[ -n "$last_start" ] || exit 0            # no recent session_start — nothing to check
N=$(printf '%s' "$last_start" | sed -E 's/^\[[0-9:]+\] session_start \| session_([0-9]+) \|.*/\1/')
case "$N" in ''|*[!0-9]*) exit 0 ;; esac

# A session_end after the last session_start closes the episode → silent.
start_ln=$(printf '%s\n' "$tailbuf" | grep -nF "$last_start" | tail -1 | cut -d: -f1)
[ -n "$start_ln" ] || exit 0
if printf '%s\n' "$tailbuf" | tail -n "+$(( start_ln + 1 ))" \
        | grep -qE '^\[[0-9:]+\] session_end \| [0-9]+ \|'; then
    exit 0
fi

# Ingestion signal (b): per-session-number emissions, anywhere in the log.
if grep -qE "^\[[0-9:]+\] (strategy|session_start) \| session_${N} \| .*briefing ingested" "$LOG" 2>/dev/null; then
    exit 0
fi

# Ingestion signal (a): marker mtime vs briefing mtime.
BRIEFING="$ROOT/.session-briefing.md"
[ -f "$BRIEFING" ] || exit 0              # nothing composed — not the driverless shape
b_mtime=$(stat -c %Y "$BRIEFING" 2>/dev/null) || exit 0
case "$b_mtime" in ''|*[!0-9]*) exit 0 ;; esac
marker=""
[ -f "$ROOT/.state/stamps/briefing-ingested" ] && marker="$ROOT/.state/stamps/briefing-ingested"
[ -z "$marker" ] && [ -f "$ROOT/.briefing-ingested" ] && marker="$ROOT/.briefing-ingested"
if [ -n "$marker" ]; then
    m_mtime=$(stat -c %Y "$marker" 2>/dev/null || echo 0)
    [ "$m_mtime" -ge "$b_mtime" ] 2>/dev/null && exit 0   # current briefing WAS ingested
fi

# Grace: the agent may legitimately still be reading the briefing.
age=$(( now - b_mtime ))
[ "$age" -lt $(( DRIVERLESS_MIN * 60 )) ] && exit 0

# Once per episode — keyed on session number + the triggering compose's mtime
# (a fresh compose re-arms the alert, exactly like .loop-dormant-alerted).
episode="${N}:${b_mtime}"
[ "$(cat "$ROOT/.driverless-alerted" 2>/dev/null || echo '')" = "$episode" ] && exit 0

age_min=$(( age / 60 ))
bash "$EMIT" stuck "driverless_session" \
    "session ${N}: briefing composed ${age_min}m ago with no ingestion handshake (>${DRIVERLESS_MIN}m grace). This measures the HANDSHAKE, not the cognition — measured s894 over the whole archive, 22 of 23 sessions ever flagged went on to author commits and write a real journal, and the one that did not was caught downstream by the phantom-session guard. If you have read the briefing, run scripts/mark-briefing-ingested.sh; that retracts this. If you have not, re-enter with the briefing. NOT auto-driving." 2>/dev/null || true
echo "$episode" > "$ROOT/.driverless-alerted" 2>/dev/null || true
exit 0
