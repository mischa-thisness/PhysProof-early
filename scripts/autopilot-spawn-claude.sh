#!/usr/bin/env bash
# autopilot-spawn-claude.sh — invoke `claude -p` headless with the
# continuation prompt, hard timeout, and rate-limit exit-code passthrough.
#
# This is the autonomy-bridge for the OTS autopilot. The autopilot's
# EXECUTING branch (see scripts/ots-autopilot.sh) conditionally calls
# this wrapper when SPAWN_FRESH_CLAUDE=1, instead of the file-mechanics-
# only `session-loop.sh resume` path.
#
# Behaviour:
#   - Reads .next-session-prompt.md (refreshed at end-session Phase E by
#     refresh-next-session-prompt.py).
#   - Invokes `claude -p --continue --dangerously-skip-permissions <prompt>`.
#   - Hard timeout (default 14400s = 4h) so a runaway session can't burn
#     the whole 5h budget window.
#   - Captures stdout/stderr to .ots-claude-spawn.log (latest run only).
#   - Detects rate-limit signatures (429/529, "rate limit", "5h window")
#     and exits 75 so the autopilot's WINDOW_WAIT path activates.
#   - Detects "no actionable" signatures and exits 0 so the autopilot
#     can re-check for queue completion gracefully.
#   - All other non-zero exits propagate as exit 1 (autopilot logs +
#     continues; the post-claude end-session.sh refresh will update
#     the prompt for the next iteration).
#
# Env vars (all optional):
#   SPAWN_TIMEOUT_SECS  — hard timeout (default: 14400)
#   SPAWN_PROMPT_FILE   — prompt path (default: .next-session-prompt.md)
#   SPAWN_LOG_FILE      — log path (default: .ots-claude-spawn.log)
#   SPAWN_EXTRA_FLAGS   — extra flags passed to `claude` (default: "")
#
# Exit codes:
#   0   — claude finished cleanly
#   1   — generic failure (network, claude binary not found, prompt missing)
#   2   — prompt file missing
#   3   — claude binary missing
#   75  — rate-limit hit (autopilot should WINDOW_WAIT)
#   124 — timeout (passed through from `timeout`)
#
# Used by: scripts/ots-autopilot.sh main loop (EXECUTING branch).
# Established: session 470 (PRIORITY-1 of next-session-prompt.md).

set -uo pipefail

PROJECT_DIR="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$PROJECT_DIR"

PROMPT_FILE="${SPAWN_PROMPT_FILE:-.next-session-prompt.md}"
LOG_FILE="${SPAWN_LOG_FILE:-.ots-claude-spawn.log}"
TIMEOUT_SECS="${SPAWN_TIMEOUT_SECS:-14400}"
EXTRA_FLAGS="${SPAWN_EXTRA_FLAGS:-}"

ts() { date +%Y-%m-%dT%H:%M:%S%z; }

log() { echo "[$(ts)] $*" >> "$LOG_FILE"; }

# Pre-flight checks
if [ ! -f "$PROMPT_FILE" ]; then
    log "FATAL: prompt file missing: $PROMPT_FILE"
    echo "autopilot-spawn-claude: prompt file missing: $PROMPT_FILE" >&2
    exit 2
fi

if ! command -v claude >/dev/null 2>&1; then
    log "FATAL: claude binary not found in PATH"
    echo "autopilot-spawn-claude: claude binary not found in PATH" >&2
    exit 3
fi

PROMPT_BYTES=$(wc -c < "$PROMPT_FILE")
log "spawn starting; prompt=$PROMPT_FILE bytes=$PROMPT_BYTES timeout=${TIMEOUT_SECS}s"
log "claude binary: $(command -v claude)"

# Emit a dashboard event so the live feed shows the spawn moment.
if [ -x "$PROJECT_DIR/scripts/emit.sh" ]; then
    bash "$PROJECT_DIR/scripts/emit.sh" "ots_spawn" "claude" \
        "spawn-loop iteration starting (timeout=${TIMEOUT_SECS}s)" 1 \
        >/dev/null 2>&1 || true
fi

# Run claude with timeout. Capture both streams to the log; tee to a
# temp file so we can grep the output for rate-limit signatures after
# the run finishes.
SPAWN_OUT="$(mktemp -t ots-claude-spawn-XXXXXX.out)"
trap 'rm -f "$SPAWN_OUT"' EXIT

# Session continuity (session 574): default to a FRESH session each
# iteration rather than `--continue`. `--continue` resumes whatever the
# most recent conversation was — which, when the autopilot fires right
# after an interactive session, drags that interactive context (and any
# "stop and wait" instruction in it) into the headless run. On 2026-05-27
# this caused spawned Claudes to self-halt in ~53s with zero commits,
# tripping the phantom-streak guard. The continuation prompt
# (.next-session-prompt.md) is fully self-contained — it tells the fresh
# Claude exactly what to read (DIRECTIVES, memory, ots-status, heartbeats,
# briefing) and how to ship — so cross-iteration memory lives in files, not
# in conversation state. Set SPAWN_CONTINUE=1 to restore `--continue`.
CONTINUE_FLAG=""
if [ "${SPAWN_CONTINUE:-0}" = "1" ]; then
    CONTINUE_FLAG="--continue"
    log "SPAWN_CONTINUE=1 — resuming previous conversation (legacy mode)"
else
    log "fresh-session mode (default) — driving purely from $PROMPT_FILE"
fi

# shellcheck disable=SC2086  # EXTRA_FLAGS / CONTINUE_FLAG are intentionally word-split
timeout --signal=TERM --kill-after=60s "${TIMEOUT_SECS}s" \
    claude -p $CONTINUE_FLAG --dangerously-skip-permissions $EXTRA_FLAGS \
    "$(cat "$PROMPT_FILE")" 2>&1 | tee -a "$LOG_FILE" > "$SPAWN_OUT"
CLAUDE_RC=${PIPESTATUS[0]}

log "claude exited rc=$CLAUDE_RC"

# Rate-limit detection. Claude headless exits with various codes when
# it hits the API's rate limit; we also pattern-match the output text
# because exit codes alone aren't reliable across versions.
if grep -qiE "rate.?limit|429|529|5h.window|reset.in|usage.limit.reached" "$SPAWN_OUT"; then
    log "rate-limit signature detected; exit 75 → autopilot WINDOW_WAIT"
    if [ -x "$PROJECT_DIR/scripts/emit.sh" ]; then
        bash "$PROJECT_DIR/scripts/emit.sh" "stuck" "ots_spawn" \
            "rate-limit hit; window-wait" 1 >/dev/null 2>&1 || true
    fi
    exit 75
fi

# Timeout passthrough (124 is `timeout`'s exit code for SIGTERM kill).
if [ "$CLAUDE_RC" = "124" ] || [ "$CLAUDE_RC" = "137" ]; then
    log "timeout hit (${TIMEOUT_SECS}s); exit 124"
    if [ -x "$PROJECT_DIR/scripts/emit.sh" ]; then
        bash "$PROJECT_DIR/scripts/emit.sh" "stuck" "ots_spawn" \
            "claude spawn timed out at ${TIMEOUT_SECS}s" 1 >/dev/null 2>&1 || true
    fi
    exit 124
fi

# Generic non-zero exit. Log and propagate as exit 1 so the autopilot
# logs but continues (the end-session hook in this Claude's last act
# will refresh the prompt for the next iteration anyway).
if [ "$CLAUDE_RC" != "0" ]; then
    log "non-zero exit from claude (rc=$CLAUDE_RC); exit 1"
    exit 1
fi

log "spawn completed cleanly"
exit 0
