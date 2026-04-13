#!/bin/bash
# _session-lib.sh — Shared functions for start-session.sh, end-session.sh, session-loop.sh
#
# Source this file: . "$(dirname "$0")/_session-lib.sh"
#
# Provides:
#   sysmetrics_stop     — Kill sysmetrics + inverter daemons via PID files
#   git_add_tracked     — Stage all tracked + known files (no hardcoded lists)
#   emit_pipeline       — Non-blocking pipeline event emission for dashboard viewers
#   check_lean_changes  — Check if .lean files changed since a stamp file

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# ── Daemon management ────────────────────────────────────────────────

sysmetrics_stop() {
    # Kill sysmetrics + inverter daemons via PID file, fallback to pkill
    local daemon_stopped=false
    for pidfile in "$PROJECT_DIR/.sysmetrics.pid" "$PROJECT_DIR/.inverter.pid"; do
        [ -f "$pidfile" ] || continue
        local pid
        pid=$(cat "$pidfile" 2>/dev/null)
        if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null
            # Wait up to 6s for graceful shutdown
            for _ in $(seq 1 12); do
                kill -0 "$pid" 2>/dev/null || break
                sleep 0.5
            done
            kill -0 "$pid" 2>/dev/null && kill -9 "$pid" 2>/dev/null
            daemon_stopped=true
        fi
        rm -f "$pidfile"
    done

    # Fallback: pkill any orphaned processes
    if ! $daemon_stopped; then
        pkill -f 'emit-sysmetrics.py' 2>/dev/null || true
        pkill -f 'push-inverter.sh.*--loop' 2>/dev/null || true
    fi

    $daemon_stopped && echo "  Daemons: stopped" || echo "  Daemons: none running"
}

# ── Git staging ──────────────────────────────────────────────────────

git_add_tracked() {
    # Stage all modified tracked files + known database files + tracked directories
    # Replaces the hardcoded file list — auto-discovers new files in tracked dirs

    # 1. Stage already-tracked files with modifications
    git diff --name-only | xargs -r git add 2>/dev/null || true

    # 2. Stage known database files (may be untracked on first creation)
    local db_files=(.sorry-db .audit-db .contagion-db .signature-registry
                    .proof-metrics-db .strategy-index.json .emit-stats-done
                    .emission-compliance.json .emission-analytics.json
                    .retrospective.json .daemon-registry.json)
    for f in "${db_files[@]}"; do
        [ -f "$PROJECT_DIR/$f" ] && git add "$PROJECT_DIR/$f" 2>/dev/null || true
    done

    # 3. Stage new files in tracked directories
    local tracked_dirs=(PhysProof/ JOURNAL/ scripts/ dashboard/ dashboard-v2/
                        docs/ tests/ .claude/sessions/ .devlog/)
    for d in "${tracked_dirs[@]}"; do
        [ -d "$PROJECT_DIR/$d" ] && git add "$PROJECT_DIR/$d" 2>/dev/null || true
    done

    # 4. Stage named top-level files
    local top_files=(CLAUDE.md README.md Makefile lakefile.toml lean-toolchain
                     PhysProof.lean .gitignore Linter.lean)
    for f in "${top_files[@]}"; do
        [ -f "$PROJECT_DIR/$f" ] && git add "$PROJECT_DIR/$f" 2>/dev/null || true
    done

    # 5. Glob patterns
    git add "$PROJECT_DIR"/GEMINI*.md 2>/dev/null || true
}

# ── Pipeline emissions ───────────────────────────────────────────────

emit_pipeline() {
    # Non-blocking pipeline event for dashboard live feed.
    # Usage: emit_pipeline <target> <message>
    # Fires in background — zero latency impact on the pipeline.
    local target="$1" msg="$2"
    bash "$SCRIPT_DIR/emit.sh" pipeline_step "$target" "$msg" 1 2>/dev/null &
}

# ── Lean change detection ────────────────────────────────────────────

check_lean_changes() {
    # Returns 0 (true) if .lean files changed since the given stamp file.
    # Returns 1 (false) if no changes detected.
    local stamp_file="$1"
    [ ! -f "$stamp_file" ] && return 0  # no stamp = assume changes

    local lean_changed lakefile_changed toolchain_changed
    lean_changed=$(find "$PROJECT_DIR/PhysProof/" -name '*.lean' -newer "$stamp_file" -print -quit 2>/dev/null || true)
    lakefile_changed=$(find "$PROJECT_DIR" -maxdepth 1 -name 'lakefile.*' -newer "$stamp_file" -print -quit 2>/dev/null || true)
    toolchain_changed=$(find "$PROJECT_DIR" -maxdepth 1 -name 'lean-toolchain' -newer "$stamp_file" -print -quit 2>/dev/null || true)

    [ -n "$lean_changed" ] || [ -n "$lakefile_changed" ] || [ -n "$toolchain_changed" ]
}

# ── Loop state ───────────────────────────────────────────────────────

write_loop_state() {
    # Write session loop state for warm-start optimization
    local session_id="$1" build_clean="$2" iteration="${3:-0}"
    python3 -c "
import json, time
state = {
    'last_end_time': int(time.time()),
    'last_session_id': '$session_id',
    'last_build_clean': $( [ "$build_clean" = "true" ] && echo "True" || echo "False" ),
    'loop_iteration': $iteration,
}
with open('.session-loop-state.json', 'w') as f:
    json.dump(state, f, indent=2)
" 2>/dev/null || true
}

read_loop_state() {
    # Read loop state. Sets global variables: LOOP_LAST_END, LOOP_SESSION_ID, LOOP_BUILD_CLEAN, LOOP_ITERATION
    if [ ! -f "$PROJECT_DIR/.session-loop-state.json" ]; then
        LOOP_LAST_END=0; LOOP_SESSION_ID=""; LOOP_BUILD_CLEAN=false; LOOP_ITERATION=0
        return 1
    fi
    eval "$(python3 -c "
import json, time
with open('.session-loop-state.json') as f:
    s = json.load(f)
age = int(time.time()) - s.get('last_end_time', 0)
print(f'LOOP_LAST_END={s.get(\"last_end_time\", 0)}')
print(f'LOOP_SESSION_ID={s.get(\"last_session_id\", \"\")}')
print(f'LOOP_BUILD_CLEAN={\"true\" if s.get(\"last_build_clean\") else \"false\"}')
print(f'LOOP_ITERATION={s.get(\"loop_iteration\", 0)}')
print(f'LOOP_AGE_S={age}')
" 2>/dev/null)" || { LOOP_LAST_END=0; LOOP_SESSION_ID=""; LOOP_BUILD_CLEAN=false; LOOP_ITERATION=0; return 1; }
}
