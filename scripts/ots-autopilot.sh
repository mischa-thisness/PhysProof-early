#!/usr/bin/env bash
# ots-autopilot.sh — OPERATION TRANQUIL STALLMAN supervisor loop.
#
# The outer-loop driver that ties together budget-guard + context-probe +
# session-loop + ots-status. Runs as a detached process; cycles Claude
# sessions, paces against rate-limit windows, emits visibility events,
# escalates only when truly stuck.
#
# STATE MACHINE (see plan § OTS Autonomy):
#   IDLE         → select next deliverable from OTS tracker; transition to EXECUTING
#   EXECUTING    → invoke session-loop.sh resume so Claude works on it
#   CYCLING      → context >70%; session-loop.sh resume to warm-start fresh
#   WINDOW_WAIT  → 5h budget <5%; sleep until reset
#   WEEK_WAIT    → 7d budget <2%; sleep until reset
#   BLOCKED      → Effort Protocol exhausted; mark blocked; pick next
#   OTS_COMPLETE → all deliverables resolved; write final report, exit
#   ESCALATE     → human-only decision; pause until `make ots-resume`
#
# CONTROL (Mischa surface):
#   make ots-start     — launch autopilot detached
#   make ots-status    — one-line state read
#   make ots-pause     — graceful pause at next cycle boundary
#   make ots-resume    — restart from paused state
#   make ots-skip ID   — skip a deliverable
#   make ots-stop      — hard stop + final report
#
# Honest limits: this script supervises Claude sessions; it does not
# replace Claude. The actual proof work happens inside Claude sessions.
# As of session 574 the DEFAULT execution mode SPAWNS a fresh Claude each
# iteration (claude -p --continue against .next-session-prompt.md) via
# scripts/autopilot-spawn-claude.sh — there is a Claude in the loop doing
# real proof work, not an empty chair cycling state files. The autopilot's
# job is selection, pacing, cycling, and escalation — not judgment.
# Set SPAWN_FRESH_CLAUDE=0 to fall back to the manual file-mechanics mode
# (only correct when a human-driven Claude is already attached to the loop).

set -uo pipefail
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || cd "$(dirname "$0")/.."

PROJECT_DIR="$(pwd)"
OTS_JSON="$PROJECT_DIR/.operation-tranquil-stallman.json"
OTS_PID_FILE="$PROJECT_DIR/.ots.pid"
OTS_STATE_FILE="$PROJECT_DIR/.ots-state"
OTS_LOG="$PROJECT_DIR/.ots-autopilot.log"
OTS_PAUSE_FLAG="$PROJECT_DIR/.ots-pause"
OTS_STOP_FLAG="$PROJECT_DIR/.ots-stop"

# ── helpers ──────────────────────────────────────────────────────────

log() {
    local ts="$(date +%Y-%m-%dT%H:%M:%S%z)"
    echo "[$ts] $*" | tee -a "$OTS_LOG" >&2
}

emit() {
    local kind="$1" target="$2" message="$3"
    bash "$PROJECT_DIR/scripts/emit.sh" "$kind" "$target" "$message" 1 >/dev/null 2>&1 || true
}

set_state() {
    echo "$1" > "$OTS_STATE_FILE"
    log "state → $1"
    emit "ots_state" "autopilot" "$1"
}

get_state() {
    [ -f "$OTS_STATE_FILE" ] && cat "$OTS_STATE_FILE" || echo "IDLE"
}

require_jq() {
    if ! command -v jq >/dev/null 2>&1; then
        log "FATAL: jq not installed; required for OTS JSON manipulation"
        return 1
    fi
}

ots_field() {
    # Read a field from the OTS tracker via jq with safe defaults.
    jq -r "$1 // empty" "$OTS_JSON" 2>/dev/null
}

ots_update_field() {
    # Atomically update a top-level field. Args: jq_path, new_value (raw JSON).
    local tmp="${OTS_JSON}.tmp"
    jq "$1 = $2 | .last_updated = \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\" | .last_updated_session = (.current_session // 0)" \
        "$OTS_JSON" > "$tmp" && mv "$tmp" "$OTS_JSON"
}

snapshot_ots() {
    local sid="$1"
    local snap_dir="$PROJECT_DIR/.state/snapshots"
    mkdir -p "$snap_dir"
    local padded=$(printf "%03d" "$sid")
    cp "$OTS_JSON" "$snap_dir/ots-${padded}.json" 2>/dev/null || true
}

next_actionable_id() {
    # First eligible deliverable: status=pending/in_progress, all deps done,
    # level < 4, no requires_mischa_approval flag, lowest priority.
    #
    # The level<4 + !requires_mischa_approval filters MUST match the picker
    # in .next-session-prompt.md (refresh-next-session-prompt.py) — otherwise
    # the autopilot picks one target and the briefing surfaces a different one,
    # which is exactly the s471–s474 phantom-session pattern: autopilot picked
    # EW-15 (L4, requires approval) every iteration, the loop committed state
    # files under the message "ots: working on EW-15", and zero deliverables
    # advanced for 2 days.
    jq -r '
        ([.deliverables[] | select(.status == "complete" or .status == "completed" or .status == "cancelled" or .status == "skipped") | .id]) as $done
        |
        .deliverables[]
        | select(.status == "pending" or .status == "in_progress")
        | select((.level // 0) < 4)
        | select((.requires_mischa_approval // false) | not)
        | select((.depends_on // []) | all(. as $d | $done | index($d)))
        | "\(.priority // 99) \(.est_effort_hours // 99) \(.id)"
    ' "$OTS_JSON" 2>/dev/null | sort -n | head -1 | awk '{print $3}'
}

next_three_actionable_ids() {
    # Same filter as next_actionable_id, returning the top 3 IDs as a JSON
    # array. Consumed by the .next_three_actionable update so the briefing
    # surfaces the corrected pick. Falls back to [] on empty.
    jq -c '
        ([.deliverables[] | select(.status == "complete" or .status == "completed" or .status == "cancelled" or .status == "skipped") | .id]) as $done
        |
        [.deliverables[]
         | select(.status == "pending" or .status == "in_progress")
         | select((.level // 0) < 4)
         | select((.requires_mischa_approval // false) | not)
         | select((.depends_on // []) | all(. as $d | $done | index($d)))]
        | sort_by(.priority // 99, .est_effort_hours // 99)
        | [.[0:3][].id]
    ' "$OTS_JSON" 2>/dev/null || echo "[]"
}

count_remaining() {
    jq '[.deliverables[] | select(.status == "pending" or .status == "in_progress")] | length' "$OTS_JSON" 2>/dev/null
}

# ── state-machine actions ────────────────────────────────────────────

check_completion() {
    local remaining
    remaining=$(count_remaining)
    if [ "${remaining:-1}" = "0" ]; then
        log "OTS_COMPLETE: all deliverables resolved"
        emit "ots_complete" "all_horizons" "OPERATION TRANQUIL STALLMAN complete"
        write_final_report
        set_state "OTS_COMPLETE"
        return 0
    fi
    return 1
}

check_escalations() {
    local n
    n=$(jq '.escalations | length // 0' "$OTS_JSON" 2>/dev/null)
    if [ "${n:-0}" -gt "0" ]; then
        log "ESCALATIONS PRESENT ($n) — pausing for human review"
        emit "ots_escalate" "autopilot" "$n unresolved escalations"
        set_state "ESCALATE"
        touch "$OTS_PAUSE_FLAG"
        return 0
    fi
    return 1
}

check_pause_flag() {
    if [ -f "$OTS_PAUSE_FLAG" ]; then
        log "pause flag present; sleeping 60s then re-checking"
        emit "ots_paused" "autopilot" "pause flag active"
        sleep 60
        return 0
    fi
    return 1
}

# F1.3 — empty-cycle streak backoff.
# session-loop.sh writes .session-loop-empty-streak when a resume action
# is suppressed for lack of work signals. The autopilot honors the streak:
# streak ≥ 5  → exponential backoff (2-10 min sleeps before next attempt).
# streak ≥ 10 → set pause flag, emit stuck event, autopilot suspends.
# Returns 0 when a sleep was performed (caller should `continue`).
# Returns 1 when no backoff is required.
# (META/journal-system-deep-audit-2026-05-27.md)
check_empty_streak() {
    local streak_file="$PROJECT_DIR/.session-loop-empty-streak"
    [ -f "$streak_file" ] || return 1
    local streak
    streak=$(cat "$streak_file" 2>/dev/null | head -1 | grep -E '^[0-9]+$' || echo 0)
    streak=${streak:-0}
    if [ "$streak" -ge 10 ]; then
        log "empty-cycle streak hit $streak — engaging pause flag"
        emit "stuck" "autopilot_empty_streak" \
            "$streak consecutive empty cycles — pausing autopilot for human review"
        touch "$OTS_PAUSE_FLAG"
        set_state "BLOCKED"
        return 0
    fi
    if [ "$streak" -ge 5 ]; then
        # Backoff: 120s per streak unit above 4. streak=5 → 120s, 9 → 600s.
        local backoff=$(( (streak - 4) * 120 ))
        log "empty-cycle streak=$streak — backoff sleep ${backoff}s"
        emit "ots_state" "autopilot" "empty-streak=$streak backoff=${backoff}s"
        sleep "$backoff"
        return 0
    fi
    return 1
}

check_stop_flag() {
    if [ -f "$OTS_STOP_FLAG" ]; then
        log "stop flag set; exiting cleanly"
        emit "ots_stopped" "autopilot" "stop flag set by user"
        rm -f "$OTS_PID_FILE"
        exit 0
    fi
}

check_budget() {
    # Returns 0 if work allowed; 1 if pause; 2 if cost-aware.
    local state
    state=$(python3 "$PROJECT_DIR/scripts/budget-guard.py" --state-only 2>/dev/null || echo "unknown")
    ots_update_field ".budget_state" "\"$state\""
    case "$state" in
        ok|warn)
            return 0
            ;;
        cost_aware|proof_only)
            ots_update_field ".cost_aware_mode" "true"
            log "cost-aware mode active: $state"
            # OTS-AUTO-6 (s469): cost-aware mode hooks. When budget-guard
            # reports cost_aware or proof_only, propagate three switches:
            #   PARALLEL_CAP=4   — halve the max-parallel-agents ceiling
            #                      (subagent dispatchers honor this env var)
            #   HAIKU_FALLBACK=1 — prefer Haiku models where dispatcher
            #                      supports model selection
            #   CONTEXT_PACK=lean — switch briefing composer to lean tier
            #                      (sheds REFERENCE + SELF-AUDIT sidecar
            #                      sections; BRIEFING_LAZY=1 already lazy-
            #                      loads REFERENCE so this is the next dial).
            # These propagate to child processes via export so session-loop
            # subprocesses inherit them. Persistent state in the tracker so
            # the next autopilot iteration honours the same setting.
            export PARALLEL_CAP=4
            export HAIKU_FALLBACK=1
            export CONTEXT_PACK=lean
            ots_update_field ".cost_aware_switches" \
                '{"parallel_cap":4,"haiku_fallback":true,"context_pack":"lean"}'
            emit "budget_warn" "autopilot" "state=$state cost-aware switches engaged (PARALLEL_CAP=4 HAIKU_FALLBACK=1 CONTEXT_PACK=lean)"
            return 2
            ;;
        window_wait)
            local reset
            reset=$(python3 "$PROJECT_DIR/scripts/budget-guard.py" --json 2>/dev/null | jq -r '.reset_in_seconds // 600')
            log "5h budget exhausted; WINDOW_WAIT for ${reset}s"
            emit "budget_pause" "autopilot" "5h pause ${reset}s"
            set_state "WINDOW_WAIT"
            sleep "$((reset + 60))"
            set_state "IDLE"
            return 1
            ;;
        critical)
            local reset
            reset=$(python3 "$PROJECT_DIR/scripts/budget-guard.py" --json 2>/dev/null | jq -r '.reset_in_seconds // 3600')
            log "7d budget critical; WEEK_WAIT for ${reset}s"
            emit "budget_critical" "autopilot" "7d critical ${reset}s"
            set_state "WEEK_WAIT"
            sleep "$((reset + 60))"
            set_state "IDLE"
            return 1
            ;;
        *)
            log "budget state unknown; treating as ok with caution"
            return 0
            ;;
    esac
}

check_context_cycle() {
    # If context >70%, cycle the session.
    local rc
    python3 "$PROJECT_DIR/scripts/context-probe.py" --check-cycle >/dev/null 2>&1
    rc=$?
    case "$rc" in
        0) return 1 ;;  # no cycle needed
        1|2)
            log "context cycle triggered (rc=$rc)"
            emit "ots_cycle" "autopilot" "context threshold reached"
            return 0
            ;;
    esac
    return 1
}

# ── Background pulser ──
# Emits a `pulse` event every 5 min while the autopilot PID file exists.
# Keeps the live feed from going dark during long WINDOW_WAIT / WEEK_WAIT
# sleeps. The dashboard's OTS pulse-light reads these events to set its
# active/warn/stale class. Spawned once from main_loop().
start_pulser() {
    (
        while [ -f "$OTS_PID_FILE" ]; do
            sleep 300
            [ -f "$OTS_PID_FILE" ] || break
            local state
            state=$(get_state 2>/dev/null || echo "?")
            local bstate
            bstate=$(python3 "$PROJECT_DIR/scripts/budget-guard.py" --state-only 2>/dev/null || echo "?")
            emit "pulse" "autopilot" "alive state=$state budget=$bstate $(date -u +%H:%M:%SZ)"
        done
    ) &
    echo $! > "$PROJECT_DIR/.ots-pulser.pid"
}

# ── Auto-deploy on dashboard/ changes ──
# Inspects the most recent cycle commit(s). If dashboard/ files changed,
# run the smoke test and (on pass) make deploy. Tracks last-deployed sha
# in .ots-last-deploy-sha so multiple cycles don't redeploy the same code.
maybe_auto_deploy() {
    local last_deploy_sha=""
    [ -f "$PROJECT_DIR/.ots-last-deploy-sha" ] && last_deploy_sha=$(cat "$PROJECT_DIR/.ots-last-deploy-sha")
    local current_sha
    current_sha=$(git -C "$PROJECT_DIR" rev-parse HEAD 2>/dev/null) || return 0
    [ "$current_sha" = "$last_deploy_sha" ] && return 0
    # Range to inspect for dashboard/ changes. If we have a last_deploy_sha,
    # use it as a lower bound; else just check the last 5 commits.
    local range
    if [ -n "$last_deploy_sha" ]; then
        range="${last_deploy_sha}..HEAD"
    else
        range="HEAD~5..HEAD"
    fi
    local changed
    changed=$(git -C "$PROJECT_DIR" diff --name-only "$range" 2>/dev/null | grep -E "^dashboard/" | head -1)
    if [ -z "$changed" ]; then
        return 0  # no dashboard/ code change, nothing to redeploy
    fi
    log "dashboard/ changes detected in $range — running smoke test"
    emit "ots_deploy_gate" "autopilot" "dashboard changed; smoke test running"
    if [ -f "$PROJECT_DIR/tests/dashboard-smoke.js" ] && command -v node >/dev/null 2>&1; then
        if ! ( cd "$PROJECT_DIR" && timeout 120 node tests/dashboard-smoke.js >> "$OTS_LOG" 2>&1 ); then
            log "smoke test FAILED — skipping deploy, escalating"
            emit "ots_escalate" "autopilot" "dashboard smoke test failed"
            return 1
        fi
        log "smoke test passed — invoking make deploy"
    else
        log "no smoke test available — proceeding with deploy"
    fi
    emit "ots_deploy" "autopilot" "make deploy starting"
    if ( cd "$PROJECT_DIR" && timeout 600 make deploy >> "$OTS_LOG" 2>&1 ); then
        echo "$current_sha" > "$PROJECT_DIR/.ots-last-deploy-sha"
        log "deploy succeeded; recorded sha=$current_sha"
        emit "ots_deploy" "autopilot" "deploy succeeded sha=${current_sha:0:8}"
    else
        log "deploy FAILED — escalating"
        emit "ots_escalate" "autopilot" "make deploy failed"
        return 1
    fi
    return 0
}

PHANTOM_STREAK_FILE="$PROJECT_DIR/.ots-phantom-streak"
PHANTOM_STREAK_THRESHOLD="${OTS_PHANTOM_THRESHOLD:-3}"

read_phantom_streak() {
    [ -f "$PHANTOM_STREAK_FILE" ] && cat "$PHANTOM_STREAK_FILE" 2>/dev/null || echo 0
}

write_phantom_streak() {
    echo "$1" > "$PHANTOM_STREAK_FILE"
}

check_phantom_escalation() {
    # Determine whether the just-completed cycle touched any source files.
    # "Source" = .lean / Papers/ / dashboard/ / scripts/. State-only commits
    # (analytics JSONs, .ots-autopilot.log, .session-number, journals) do
    # not count. If no source change for $PHANTOM_STREAK_THRESHOLD cycles
    # in a row, set the pause flag and emit an escalation event so a human
    # (or Claude session) can investigate.
    #
    # Established session 475 to break the s471–s474 wedged-loop pattern.
    local pre_sha="$1"
    local current_sha
    current_sha=$(git -C "$PROJECT_DIR" rev-parse HEAD 2>/dev/null || echo "")
    local streak
    streak=$(read_phantom_streak)

    local phantom=0
    if [ -z "$current_sha" ] || [ "$pre_sha" = "$current_sha" ]; then
        # No commit at all (end-session.sh phantom guard caught it)
        phantom=1
    elif ! git -C "$PROJECT_DIR" diff --name-only "$pre_sha..$current_sha" 2>/dev/null \
            | grep -qE '\.lean$|^Papers/|^dashboard/|^scripts/'; then
        # Commit landed but only state files moved
        phantom=1
    fi

    if [ "$phantom" = "0" ]; then
        if [ "$streak" -ne "0" ]; then
            log "real cycle (source files touched); resetting phantom streak from $streak to 0"
        fi
        write_phantom_streak 0
        return 0
    fi

    streak=$((streak + 1))
    write_phantom_streak "$streak"
    log "phantom cycle ($streak/$PHANTOM_STREAK_THRESHOLD): no source-file changes in commit range ${pre_sha:0:8}..${current_sha:0:8}"
    emit "ots_phantom" "autopilot" "phantom cycle $streak/$PHANTOM_STREAK_THRESHOLD"

    if [ "$streak" -ge "$PHANTOM_STREAK_THRESHOLD" ]; then
        log "ESCALATE: $streak consecutive phantom cycles — pausing autopilot"
        log "Likely causes: (a) no attached Claude doing proof work, (b) picker still picking blocked/approval-required deliverable, (c) all autonomous deliverables actually complete"
        emit "ots_escalate" "autopilot" "$streak consecutive phantom cycles — set pause flag; run 'make ots-resume' after diagnosis"
        touch "$OTS_PAUSE_FLAG"
        return 1
    fi
    return 0
}

write_final_report() {
    local report="$PROJECT_DIR/JOURNAL/ots-final-report.md"
    local current
    current=$(ots_field ".current_session")
    {
        echo "# OPERATION TRANQUIL STALLMAN — Final Report"
        echo ""
        echo "**Established:** session $(ots_field '.established_session') · $(ots_field '.established_date')"
        echo "**Completed:** session ${current:-?} · $(date -u +%Y-%m-%d)"
        echo ""
        echo "## Deliverables shipped"
        echo ""
        jq -r '.deliverables[] | select(.status == "complete" or .status == "completed") | "- **\(.id)** — \(.title) (s\(.session_completed // "?"))"' "$OTS_JSON" 2>/dev/null
        echo ""
        echo "## Cancelled / skipped"
        echo ""
        jq -r '.deliverables[] | select(.status == "cancelled" or .status == "skipped") | "- **\(.id)** — \(.title) (\(.status); blocker: \(.blocker // "none"))"' "$OTS_JSON" 2>/dev/null
        echo ""
        echo "## Horizons"
        echo ""
        jq -r '.horizons | to_entries[] | "- **\(.key) \(.value.label):** \(.value.status) (\(.value.pct_complete)%)"' "$OTS_JSON" 2>/dev/null
        echo ""
        echo "## Escalations encountered"
        echo ""
        jq -r '.escalations[] | "- s\(.session // "?"): \(.reason // "?")"' "$OTS_JSON" 2>/dev/null
    } > "$report"
    log "wrote final report: $report"
}

# ── main loop ────────────────────────────────────────────────────────

main_loop() {
    log "autopilot started; pid=$$"
    emit "ots_start" "autopilot" "OTS autopilot launched"
    set_state "IDLE"
    ots_update_field ".autopilot_state" "\"idle\""

    # Spawn background pulser so the live feed never goes dark even during
    # long WINDOW_WAIT / WEEK_WAIT sleeps. Dies with the autopilot PID file.
    start_pulser
    log "pulser spawned; pid=$(cat $PROJECT_DIR/.ots-pulser.pid 2>/dev/null || echo ?)"

    while true; do
        check_stop_flag

        # Honor manual pause
        if check_pause_flag; then continue; fi

        # F1.3 — honor empty-cycle streak before doing anything expensive.
        # Backoff (or pause) on accumulated empty cycles so the autopilot
        # stops thrashing when no work signals arrive.
        if check_empty_streak; then continue; fi

        # Terminal states
        if check_completion; then break; fi
        if check_escalations; then continue; fi

        # Budget check first — may suspend the loop
        check_budget || continue

        # Context cycle: if buffer too full, warm session-loop cycle
        if check_context_cycle; then
            log "invoking session-loop.sh resume (cycle)"
            set_state "CYCLING"
            ots_update_field ".autopilot_state" "\"cycling\""
            bash "$PROJECT_DIR/scripts/session-loop.sh" resume "ots autopilot cycle" >> "$OTS_LOG" 2>&1 || \
                log "session-loop resume returned non-zero; continuing"
            set_state "IDLE"
            ots_update_field ".autopilot_state" "\"idle\""
            snapshot_ots "$(ots_field '.current_session')"
            maybe_auto_deploy || log "auto-deploy attempted but did not complete cleanly"
            continue
        fi

        # IDLE: pick next deliverable + invoke session-loop resume to work on it
        local did
        did=$(next_actionable_id)
        if [ -z "${did:-}" ]; then
            log "no actionable deliverable; sleeping 5min then re-checking"
            sleep 300
            continue
        fi

        log "next deliverable: $did"
        emit "ots_advance" "$did" "selected by autopilot"
        # Update the full next_three_actionable array (not just [0]) so the
        # briefing surfaces the same three the autopilot is iterating on.
        # Prior behavior overwrote index 0 only, leaving stale targets at
        # [1] and [2]. (s475 picker fix.)
        local three_actionable
        three_actionable=$(next_three_actionable_ids)
        ots_update_field ".next_three_actionable" "${three_actionable:-[]}"
        set_state "EXECUTING"
        ots_update_field ".autopilot_state" "\"executing\""

        # Capture HEAD before the cycle so we can detect phantom iterations
        # (cycles that committed no source-file changes). See
        # check_phantom_escalation below for the escalation criterion.
        local pre_cycle_sha
        pre_cycle_sha=$(git -C "$PROJECT_DIR" rev-parse HEAD 2>/dev/null || echo "unknown")

        # EXECUTING — two modes. SPAWN is the DEFAULT (session 574).
        #
        # 1. (DEFAULT — SPAWN_FRESH_CLAUDE unset or =1) autopilot-spawn-claude.sh:
        #    invokes `claude -p --continue --dangerously-skip-permissions
        #    "$(cat .next-session-prompt.md)"` headless. Each iteration spawns
        #    a fresh Claude process that does ACTUAL PROOF WORK; the wrapper
        #    times out at ~4h, detects rate-limit signatures, and exits 75 so
        #    WINDOW_WAIT activates. This is what makes the autopilot a true
        #    autopilot: there is a Claude in the loop, not an empty chair.
        #
        #    WHY THIS IS THE DEFAULT (the s471–s574 phantom-cycle fix):
        #    the prior default (mode 2) did file-mechanics only and assumed a
        #    human-attached Claude was already in the terminal. When no Claude
        #    was attached, the loop cycled ~45×/hour committing state-file
        #    churn with ZERO proof work — telemetry mistaken for cognition.
        #    See META/ots-forensic-audit-2026-05-27.md. The autopilot exists
        #    to keep a Claude proving things while Mischa is away, so its
        #    default execution path must spawn one.
        #
        # 2. (opt-out — SPAWN_FRESH_CLAUDE=0) session-loop.sh resume:
        #    file-mechanics only — warm end→start→yield, NO Claude spawned.
        #    Correct ONLY when a human-driven Claude is already attached to the
        #    loop in an interactive terminal and is doing the proof work itself.
        #    Set SPAWN_FRESH_CLAUDE=0 explicitly to use this mode.
        if [ "${SPAWN_FRESH_CLAUDE:-1}" = "1" ]; then
            # Pre-flight: a spawn loop with no `claude` binary and no prompt is
            # an empty chair — it would spin doing nothing. Escalate loudly
            # instead of silently cycling (the exact phantom-cycle pathology).
            if ! command -v claude >/dev/null 2>&1; then
                log "FATAL: SPAWN mode but the claude binary is not in PATH — escalating (cannot do proof work)"
                emit "ots_escalate" "autopilot" "spawn mode but claude binary missing — set SPAWN_FRESH_CLAUDE=0 for manual mode or install the claude CLI"
                touch "$OTS_PAUSE_FLAG"
                set_state "ESCALATE"
                continue
            fi
            log "SPAWN mode (default) — invoking autopilot-spawn-claude.sh for $did"
            bash "$PROJECT_DIR/scripts/autopilot-spawn-claude.sh" \
                >> "$OTS_LOG" 2>&1
            spawn_rc=$?
            log "autopilot-spawn-claude.sh returned rc=$spawn_rc"
            case "$spawn_rc" in
                0)
                    : ;;  # clean exit, continue normally
                75)
                    # Rate-limit detected; force WINDOW_WAIT on next loop turn
                    log "spawn reported rate-limit; deferring next iteration"
                    set_state "WINDOW_WAIT"
                    sleep 600
                    set_state "IDLE"
                    ;;
                124)
                    log "spawn timed out; treating as soft retry"
                    ;;
                2|3)
                    # 2 = prompt file missing, 3 = claude binary missing.
                    # Either way the chair is empty: do NOT soft-retry-spin,
                    # escalate so a human (or this Claude) fixes the wiring.
                    log "spawn cannot run (rc=$spawn_rc: missing prompt or binary) — escalating"
                    emit "ots_escalate" "autopilot" "spawn unrunnable (rc=$spawn_rc); pausing — run 'make ots-resume' after fixing"
                    touch "$OTS_PAUSE_FLAG"
                    set_state "ESCALATE"
                    ;;
                *)
                    log "spawn returned non-zero rc=$spawn_rc; soft retry"
                    ;;
            esac
        else
            # SPAWN_FRESH_CLAUDE=0 — manual mode. A human-driven Claude is
            # already attached to the loop; it reads the briefing's OTS-STATUS
            # block (.next_three_actionable[0] = $did), works on it, updates the
            # OTS JSON status as deliverables ship, then cycles back. The
            # phantom-streak guard below catches the case where no Claude is
            # actually attached and nothing lands.
            bash "$PROJECT_DIR/scripts/session-loop.sh" resume "ots: working on $did" >> "$OTS_LOG" 2>&1 || \
                log "session-loop resume non-zero; will retry"
        fi

        set_state "IDLE"
        ots_update_field ".autopilot_state" "\"idle\""
        snapshot_ots "$(ots_field '.current_session')"

        # Phantom-cycle detection. If $PHANTOM_STREAK_THRESHOLD consecutive
        # cycles have committed no source-file changes (.lean / Papers/ /
        # dashboard/ / scripts/), set the pause flag and escalate. This is
        # the missing guard that let s471–s474 spin for 2 days committing
        # state-file churn under the message "ots: working on EW-15" with
        # zero deliverable progress.
        check_phantom_escalation "$pre_cycle_sha" || log "phantom escalation triggered"

        # If the cycle's commits touched dashboard/ files, smoke-test + redeploy.
        maybe_auto_deploy || log "auto-deploy attempted but did not complete cleanly"
    done

    log "autopilot exiting cleanly"
    # Reap pulser
    if [ -f "$PROJECT_DIR/.ots-pulser.pid" ]; then
        kill "$(cat $PROJECT_DIR/.ots-pulser.pid)" 2>/dev/null || true
        rm -f "$PROJECT_DIR/.ots-pulser.pid"
    fi
    rm -f "$OTS_PID_FILE"
}

# ── entry point ──────────────────────────────────────────────────────

require_jq || exit 2

case "${1:-run}" in
    start)
        if [ -f "$OTS_PID_FILE" ] && kill -0 "$(cat "$OTS_PID_FILE")" 2>/dev/null; then
            echo "OTS autopilot already running (pid $(cat $OTS_PID_FILE))" >&2
            exit 1
        fi
        rm -f "$OTS_PAUSE_FLAG" "$OTS_STOP_FLAG"
        nohup bash "$0" run >> "$OTS_LOG" 2>&1 &
        echo $! > "$OTS_PID_FILE"
        echo "OTS autopilot started; pid $!; log: $OTS_LOG"
        ;;
    run)
        echo $$ > "$OTS_PID_FILE"
        trap 'rm -f "$OTS_PID_FILE"; exit 0' INT TERM
        main_loop
        ;;
    stop)
        touch "$OTS_STOP_FLAG"
        echo "OTS stop flag set; autopilot will exit at next cycle boundary"
        ;;
    pause)
        touch "$OTS_PAUSE_FLAG"
        echo "OTS pause flag set; autopilot will sleep at next cycle boundary"
        ;;
    resume)
        # A human acknowledgement fully clears the wedge: pause flag, stop
        # flag, AND the phantom-streak counter. Previously only the pause flag
        # was cleared, so a resume after a phantom escalation (streak at
        # threshold) re-paused on the very next cycle. (s574 fix.)
        rm -f "$OTS_PAUSE_FLAG" "$OTS_STOP_FLAG"
        echo 0 > "$PHANTOM_STREAK_FILE"
        rm -f "$PROJECT_DIR/.session-loop-empty-streak"
        emit "ots_state" "autopilot" "RESUMED (pause/stop/phantom-streak cleared)"
        echo "OTS resumed: pause + stop flags cleared, phantom-streak reset to 0"
        echo "  (run 'make ots-start' to relaunch if no autopilot process is running)"
        ;;
    status)
        if [ -f "$OTS_PID_FILE" ] && kill -0 "$(cat "$OTS_PID_FILE")" 2>/dev/null; then
            echo "running pid=$(cat $OTS_PID_FILE) state=$(get_state)"
        else
            echo "stopped"
        fi
        python3 "$PROJECT_DIR/scripts/ots-status.py" --format=terminal
        python3 "$PROJECT_DIR/scripts/budget-guard.py"
        python3 "$PROJECT_DIR/scripts/context-probe.py"
        ;;
    *)
        echo "Usage: $0 {start|stop|pause|resume|status|run}" >&2
        exit 1
        ;;
esac
