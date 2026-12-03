#!/bin/bash
# _session-lib.sh — Shared functions for start-session.sh, end-session.sh, session-loop.sh
#
# Source this file: . "$(dirname "$0")/_session-lib.sh"
#
# Provides:
#   sysmetrics_stop     — Kill sysmetrics + inverter daemons via PID files
#   git_add_tracked     — Stage all tracked + known files (no hardcoded lists)
#   emit_pipeline       — Non-blocking pipeline event emission for dashboard viewers
#   check_lean_changes  — Check if a build input changed since a stamp file
#   loop_publish_mode   — branch (default) or main: where the loop publishes
#   loop_review_branch  — the loop/* branch the loop pushes in branch mode
#   is_integrator       — true only for an explicit integrator role

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Cooperative lifecycle boundary: the assigned integrator runs these entrypoints
# from the primary checkout on main. This checks location, not human identity,
# and is not a lifecycle lease or a cross-machine publication fence.
require_canonical_lifecycle() {
    local action="$1" root common git_dir branch inherited_git_var
    # Parent shells/hooks must not redirect repository, index, objects or Git
    # configuration. Keep this scrub in the calling shell for subsequent work.
    for inherited_git_var in "${!GIT_@}"; do
        unset "$inherited_git_var"
    done
    root=$(git -C "$PROJECT_DIR" rev-parse --show-toplevel 2>/dev/null) || return 1
    common=$(git -C "$PROJECT_DIR" rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || return 1
    git_dir=$(git -C "$PROJECT_DIR" rev-parse --absolute-git-dir 2>/dev/null) || return 1
    branch=$(git -C "$PROJECT_DIR" symbolic-ref --quiet --short HEAD 2>/dev/null) || branch="detached"
    if [ "${PHYSPROOF_COORDINATION_ROLE:-}" = "worker" ] \
       || [ "$branch" != "main" ] \
       || [ "$(realpath "$root")" != "$(realpath "$PROJECT_DIR")" ] \
       || [ "$(realpath "$git_dir")" != "$(realpath "$common")" ] \
       || [ "$(realpath "$root")" != "$(realpath "$common/..")" ]; then
        echo "ERROR: $action belongs to the assigned integrator in the canonical checkout on main." >&2
        echo "       Current checkout: $root ($branch). Submit worker evidence through coordination.py." >&2
        return 1
    fi
}

# ── Publication target and role (SEC-7, audit 2026-11) ─────────────
# Pushing refs/heads/main belongs to the integrator, and that role is never
# assumed: an unset PHYSPROOF_COORDINATION_ROLE counts as worker for
# publication. The autonomous loop publishes to a review branch by default:
#   PHYSPROOF_LOOP_PUBLISH=branch (default) — push HEAD to
#       refs/heads/$PHYSPROOF_LOOP_BRANCH (default loop/main), open a pull
#       request into main, and skip the live deploy; the integrator deploys
#       after the pull request merges.
#   PHYSPROOF_LOOP_PUBLISH=main — the legacy s615 behaviour (push main, then
#       deploy). Still needs PHYSPROOF_COORDINATION_ROLE=integrator exported.
loop_publish_mode() {
    case "${PHYSPROOF_LOOP_PUBLISH:-branch}" in
        main) echo main ;;
        branch) echo branch ;;
        *)
            echo "WARNING: unknown PHYSPROOF_LOOP_PUBLISH='${PHYSPROOF_LOOP_PUBLISH}'; using 'branch'" >&2
            echo branch
            ;;
    esac
}

loop_review_branch() {
    local b="${PHYSPROOF_LOOP_BRANCH:-loop/main}"
    case "$b" in
        loop/*)
            if git check-ref-format "refs/heads/$b" 2>/dev/null; then
                echo "$b"
                return 0
            fi
            ;;
    esac
    echo "WARNING: PHYSPROOF_LOOP_BRANCH='$b' is not a valid loop/* branch; using loop/main" >&2
    echo loop/main
}

is_integrator() {
    [ "${PHYSPROOF_COORDINATION_ROLE:-}" = "integrator" ]
}

# True when this run is the autonomous loop publishing to a review branch.
loop_publishes_branch() {
    [ "${PHYSPROOF_LOOP_ACTIVE:-}" = "1" ] && [ "$(loop_publish_mode)" = "branch" ]
}

# ── Daemon management ────────────────────────────────────────────────

session_daemon_matches() {
    local name
    case "$2" in
        emit-sysmetrics.py) name=sysmetrics ;;
        push-inverter.sh) name=inverter ;;
        *) return 1 ;;
    esac
    python3 "$SCRIPT_DIR/_daemon_identity.py" --root "$PROJECT_DIR" --pid "$1" --name "$name"
}

# kill -0 can fail for lack of permission while a process still exists.
session_pid_exists() {
    kill -0 "$1" 2>/dev/null || [ -d "/proc/$1" ]
}

session_stop_one_daemon() {
    local pid="$1" script="$2" attempt
    session_pid_exists "$pid" || return 0
    if ! session_daemon_matches "$pid" "$script"; then
        echo "  ERROR: PID $pid does not identify this checkout's $script; preserved without signalling" >&2
        return 1
    fi
    if ! kill -TERM "$pid" 2>/dev/null; then
        if session_pid_exists "$pid"; then
            echo "  ERROR: TERM failed for $script PID $pid; shutdown unconfirmed" >&2
            return 1
        fi
        return 0  # The process exited between the identity check and signal.
    fi
    for ((attempt=0; attempt<12; attempt++)); do
        session_pid_exists "$pid" || return 0
        sleep 0.5 || return 1
    done
    session_pid_exists "$pid" || return 0
    # Recheck command/checkout identity after the graceful wait. This does not
    # fence a PID reused with the same command (there is no generation handle).
    if ! session_daemon_matches "$pid" "$script"; then
        echo "  ERROR: PID $pid identity changed during shutdown; no KILL sent" >&2
        return 1
    fi
    if ! kill -KILL "$pid" 2>/dev/null; then
        if session_pid_exists "$pid"; then
            echo "  ERROR: KILL failed for $script PID $pid; shutdown unconfirmed" >&2
            return 1
        fi
        return 0
    fi
    # A successful signal request is not evidence of process termination.
    for ((attempt=0; attempt<12; attempt++)); do
        session_pid_exists "$pid" || return 0
        sleep 0.1 || return 1
    done
    if session_pid_exists "$pid"; then
        echo "  ERROR: $script PID $pid survived KILL; shutdown unconfirmed" >&2
        return 1
    fi
}

sysmetrics_stop() (
    # Share the launcher's lock for snapshot, signalling and receipt cleanup.
    # The subshell releases its dynamic descriptor even on failure, preserving
    # caller fd9 and preventing a later lifecycle phase from retaining the lock.
    local stop_lock_fd
    if ! exec {stop_lock_fd}>"$PROJECT_DIR/.start-daemons.lock"; then
        echo "  ERROR: cannot open daemon startup lock; shutdown not attempted" >&2
        return 1
    fi
    if ! flock -w 5 "$stop_lock_fd"; then
        echo "  ERROR: daemon startup lock unavailable after 5s; shutdown not attempted" >&2
        return 1
    fi
    local stopped=0 failures=0 pidfile pid script key was_alive
    local -a pidfiles=("$PROJECT_DIR/.sysmetrics.pid" "$PROJECT_DIR/.inverter.pid" "$PROJECT_DIR/.push-inverter.pid")
    local -A recorded=() seen=() confirmed=()
    # Snapshot all aliases first. A daemon started during shutdown is not part
    # of this attempt, even when another alias is visited later.
    for pidfile in "${pidfiles[@]}"; do
        [ -f "$pidfile" ] || continue
        recorded["$pidfile"]=$(cat "$pidfile" 2>/dev/null) || recorded["$pidfile"]=""
    done
    for pidfile in "${pidfiles[@]}"; do
        [ "${recorded[$pidfile]+present}" ] || continue
        pid="${recorded[$pidfile]}"
        case "${pidfile##*/}" in
            .sysmetrics.pid) script=emit-sysmetrics.py ;;
            *) script=push-inverter.sh ;;
        esac
        if ! [[ "$pid" =~ ^[0-9]+$ ]] || [ "$pid" -le 1 ]; then
            echo "  ERROR: invalid daemon PID in $pidfile; preserved for review" >&2
            failures=$((failures + 1))
            continue
        fi
        key="$pid:$script"
        [ "${seen[$key]+present}" ] && continue
        if [ ! -e "$pidfile" ] && ! session_pid_exists "$pid"; then
            seen["$key"]=1
            confirmed["$key"]=1
            continue  # An already-exited daemon may remove its own receipt.
        fi
        if [ "$(cat "$pidfile" 2>/dev/null)" != "$pid" ]; then
            echo "  ERROR: daemon PID record changed during shutdown: $pidfile; preserved" >&2
            failures=$((failures + 1))
            continue
        fi
        seen["$key"]=1
        was_alive=false
        session_pid_exists "$pid" && was_alive=true
        if session_stop_one_daemon "$pid" "$script"; then
            confirmed["$key"]=1
            if "$was_alive"; then stopped=$((stopped + 1)); fi
        else
            failures=$((failures + 1))
        fi
    done
    for pidfile in "${pidfiles[@]}"; do
        [ "${recorded[$pidfile]+present}" ] || continue
        pid="${recorded[$pidfile]}"
        case "${pidfile##*/}" in
            .sysmetrics.pid) script=emit-sysmetrics.py ;;
            *) script=push-inverter.sh ;;
        esac
        [ "${confirmed[$pid:$script]+present}" ] || continue
        # Recheck both the receipt and liveness before removing any alias.
        if session_pid_exists "$pid"; then
            echo "  ERROR: daemon or PID record changed before cleanup: $pidfile; preserved" >&2
            failures=$((failures + 1))
        elif [ ! -e "$pidfile" ]; then
            :  # Normal daemon exit may have already removed its own PID file.
        elif [ "$(cat "$pidfile" 2>/dev/null)" != "$pid" ]; then
            echo "  ERROR: daemon PID record changed before cleanup: $pidfile; preserved" >&2
            failures=$((failures + 1))
        elif ! rm -f -- "$pidfile"; then
            echo "  ERROR: could not remove confirmed stale PID record: $pidfile" >&2
            failures=$((failures + 1))
        fi
    done
    # Missing bookkeeping is not authorization to kill matching global processes.
    if [ "$failures" -gt 0 ]; then
        echo "  Daemons: shutdown incomplete ($failures unresolved check(s), $stopped termination(s) observed)" >&2
        return 1
    fi
    if [ "$stopped" -gt 0 ]; then
        echo "  Daemons: stopped ($stopped termination(s) observed)"
    else
        echo "  Daemons: none running in recorded PIDs"
    fi
)

# ── Git staging ──────────────────────────────────────────────────────

git_add_tracked() {
    # Stage all modified tracked files + known database files + tracked directories
    # Replaces the hardcoded file list — auto-discovers new files in tracked dirs

    # 1. Stage already-tracked files with modifications — EXCEPT .lean files
    # that belong to another session (prop-2026-08-05-003, approved
    # 2026-08-06). A dirty .lean file recorded in .session-lean-snapshot
    # with an UNCHANGED hash was dirty before this session started and was
    # never touched by it: staging it silently absorbs a parallel session's
    # in-flight work under this session's commit message (reproduced s787
    # commit 16452da21, s788 commit 9f9462ee6). Warn with filenames, stage
    # none of them. Every .lean file that IS staged is printed, so the
    # sweep is visible at close-out instead of discovered in the pushed diff.
    local snapshot="$PROJECT_DIR/.session-lean-snapshot"
    local foreign_lean="" staged_lean="" f h
    while IFS= read -r f; do
        [ -n "$f" ] || continue
        case "$f" in
            *.lean)
                if [ -f "$snapshot" ] && [ -f "$f" ]; then
                    h=$(sha256sum "$f" 2>/dev/null | cut -d' ' -f1)
                    if grep -qF "${h}	${f}" "$snapshot" 2>/dev/null; then
                        foreign_lean="${foreign_lean}${f}"$'\n'
                        continue
                    fi
                fi
                staged_lean="${staged_lean}${f}"$'\n'
                git add "$f" 2>/dev/null || true
                ;;
            *)
                git add "$f" 2>/dev/null || true
                ;;
        esac
    done <<EOF
$(git diff --name-only)
EOF
    if [ -n "$staged_lean" ]; then
        echo "  Staging .lean files modified this session:"
        printf '%s' "$staged_lean" | sed 's/^/    /'
    fi
    if [ -n "$foreign_lean" ]; then
        echo "  ⚠ FOREIGN-LEAN GUARD: NOT staging .lean file(s) dirty since before"
        echo "    this session started and untouched by it (another session's work):"
        printf '%s' "$foreign_lean" | sed 's/^/    /'
        echo "    (stage manually or let the owning session commit them)"
    fi

    # 2. Stage known database files (may be untracked on first creation)
    local db_files=(.sorry-db .audit-db .contagion-db .signature-registry
                    .proof-metrics-db .strategy-index.json .emit-stats-done
                    .emission-compliance.json .emission-analytics.json
                    .retrospective.json .daemon-registry.json .session-continuity.json)
    for f in "${db_files[@]}"; do
        [ -f "$PROJECT_DIR/$f" ] && git add "$PROJECT_DIR/$f" 2>/dev/null || true
    done

    # 3. Stage new files in tracked directories
    # NOTE (s671): keep this list in sync with the "session-owned" keep-list in
    # the end-session.sh foreign-staged-entries guard — Papers/ and META/ were
    # added so new files there auto-stage (no manual git add → no foreign-guard drop).
    local tracked_dirs=(PhysProof/ JOURNAL/ scripts/ dashboard/ dashboard-v2/
                        docs/ tests/ Papers/ META/ .devlog/)
    for d in "${tracked_dirs[@]}"; do
        [ -d "$PROJECT_DIR/$d" ] && git add "$PROJECT_DIR/$d" 2>/dev/null || true
    done
    # 3b. Re-apply the FOREIGN-LEAN GUARD after the directory adds (s850).
    # `git add PhysProof/` above stages EVERY dirty file under the tree —
    # including the foreign .lean files step 1 deliberately skipped — so the
    # guard was dead code in effect: its third live instance (s849 close-out
    # d043652c3, run from the s850 seat) swept three of the concurrent
    # session's in-progress .lean files with hashes that DID match the
    # snapshot. Un-stage them again here; step 1's warning names them.
    if [ -n "$foreign_lean" ]; then
        while IFS= read -r f; do
            [ -n "$f" ] || continue
            git restore --staged -- "$f" 2>/dev/null || git reset -q -- "$f" 2>/dev/null || true
        done <<EOF
$foreign_lean
EOF
    fi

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
    # Returns 0 (true) if a build input changed since the given stamp file.
    # Returns 1 (false) if no changes detected.
    #
    # The input set is _build_status.py's (PhysProof/**/*.lean, PhysProof.lean,
    # vendored vendor/**/*.lean, lakefile.*, lake-manifest.json, lean-toolchain;
    # source roots from scripts/_lean_sources.py), the one the dashboard
    # build pill judges the same stamp against. This used to be its own find
    # over PhysProof/, lakefile.* and lean-toolchain, which missed the root
    # module: an import added to PhysProof.lean, never built, still read as
    # clean here while the pill said unknown (review of 2026-10-11).
    local stamp_file="$1"
    [ ! -f "$stamp_file" ] && return 0  # no stamp = assume changes

    local changed
    changed=$(python3 "$SCRIPT_DIR/_build_status.py" --root "$PROJECT_DIR" \
                  --newer-than "$stamp_file" 2>/dev/null) || return 0  # cannot tell = assume changes
    [ -n "$changed" ]
}

# ── Loop state ───────────────────────────────────────────────────────

write_loop_state() {
    # Write session loop state for warm-start optimization.
    # F1.2 — also record HEAD sha + done-count at tick time for
    # empty-cycle gating (META/journal-system-deep-audit-2026-05-27.md).
    #
    # Robustness pass (2026-06-18):
    #   - ATOMIC write (tmp + os.replace). The previous truncate-then-dump
    #     could leave an empty/half-written JSON on a mid-write kill (rate-limit
    #     teardown / OOM), which read_loop_state then silently reset to a clean
    #     zero-state (iteration counter wiped, empty-cycle gating defeated).
    #   - PRESERVE consecutive_zero_commit_iters across calls. This field is the
    #     input to regime-detect.py's anti-spin LAND-redirect branch. It is
    #     UPDATED exactly once per iteration by the session-loop resume branch
    #     (the single point that knows the iteration boundary — write_loop_state
    #     is called ~twice per cycle with different iteration numbers, so
    #     computing the streak here would double-count). We only carry it
    #     forward unchanged.
    local session_id="$1" build_clean="$2" iteration="${3:-0}"
    local head_sha
    head_sha=$(git rev-parse HEAD 2>/dev/null || echo "")
    STATE_SESSION_ID="$session_id" \
    STATE_BUILD_CLEAN="$build_clean" \
    STATE_ITERATION="$iteration" \
    STATE_HEAD_SHA="$head_sha" \
    python3 - <<'PY' 2>/dev/null || true
import json, os, time
path = '.session-loop-state.json'
head_sha = os.environ.get('STATE_HEAD_SHA', '')
try:
    d = json.load(open('.sorry-db'))
    done_count = sum(1 for s in d.get('sorrys', []) if s.get('status') == 'done')
except Exception:
    done_count = 0
# Carry forward the zero-commit streak (resume branch owns its update).
prior = {}
try:
    prior = json.load(open(path))
except Exception:
    prior = {}
state = {
    'last_end_time': int(time.time()),
    'last_session_id': os.environ.get('STATE_SESSION_ID', ''),
    'last_build_clean': os.environ.get('STATE_BUILD_CLEAN', '') == 'true',
    'loop_iteration': int(os.environ.get('STATE_ITERATION', '0') or 0),
    'last_tick_head_sha': head_sha,
    'last_tick_done_count': done_count,
    'consecutive_zero_commit_iters': int(prior.get('consecutive_zero_commit_iters', 0) or 0),
}
tmp = path + '.tmp'
with open(tmp, 'w') as f:
    json.dump(state, f, indent=2)
os.replace(tmp, path)
PY
}

# Update the consecutive-zero-commit streak — the input to regime-detect.py's
# anti-spin LAND-redirect branch. Called ONCE per iteration by the session-loop
# resume branch, which knows whether THIS iteration moved HEAD past the tick sha
# recorded at the start of the iteration. zero-commit => increment; a real
# commit => reset to 0. Atomic, and a no-op if the state file is unreadable.
# Usage: update_zero_commit_streak <committed|zero>
update_zero_commit_streak() {
    local outcome="$1"
    STREAK_OUTCOME="$outcome" python3 - <<'PY' 2>/dev/null || true
import json, os
path = '.session-loop-state.json'
try:
    s = json.load(open(path))
except Exception:
    raise SystemExit(0)  # nothing to update; preserve whatever is there
prev = int(s.get('consecutive_zero_commit_iters', 0) or 0)
s['consecutive_zero_commit_iters'] = (prev + 1) if os.environ.get('STREAK_OUTCOME') == 'zero' else 0
tmp = path + '.tmp'
with open(tmp, 'w') as f:
    json.dump(s, f, indent=2)
os.replace(tmp, path)
PY
}

# Snapshot .sorry-db -> .session-start-sorry-db for the auto-journal diff
# baseline. Atomic + validated: a torn/partial copy makes generate-auto-journal's
# load_json() silently return {} (before_done=0 -> inflated net_proved, or an
# empty diff). cp to a tmp, json-validate, then rename; on failure KEEP the
# prior snapshot rather than diffing against a corrupt baseline. (2026-06-18)
snapshot_sorry_db() {
    [ -f "$PROJECT_DIR/.sorry-db" ] || return 0
    local tmp="$PROJECT_DIR/.session-start-sorry-db.tmp"
    cp "$PROJECT_DIR/.sorry-db" "$tmp" 2>/dev/null || return 0
    if python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$tmp" 2>/dev/null; then
        mv -f "$tmp" "$PROJECT_DIR/.session-start-sorry-db" 2>/dev/null || rm -f "$tmp"
    else
        echo "  !! snapshot_sorry_db: .sorry-db copy did not parse — keeping prior snapshot" >&2
        rm -f "$tmp"
    fi
}

read_loop_state() {
    # Read loop state. Sets global variables: LOOP_LAST_END, LOOP_SESSION_ID,
    # LOOP_BUILD_CLEAN, LOOP_ITERATION, LOOP_TICK_HEAD_SHA, LOOP_TICK_DONE_COUNT,
    # LOOP_ZERO_STREAK.
    #
    # Robustness pass (2026-06-18): a MISSING state file is a legitimate
    # zero-state (first iteration). A PRESENT-but-unparseable file is CORRUPTION
    # — distinguish them so a torn write (now rare since write_loop_state is
    # atomic) is surfaced loudly + dropped to a sentinel, not silently reset to
    # a clean zero-state (which wipes the iteration counter and defeats
    # empty-cycle gating).
    if [ ! -f "$PROJECT_DIR/.session-loop-state.json" ]; then
        LOOP_LAST_END=0; LOOP_SESSION_ID=""; LOOP_BUILD_CLEAN=false; LOOP_ITERATION=0
        LOOP_TICK_HEAD_SHA=""; LOOP_TICK_DONE_COUNT=0; LOOP_ZERO_STREAK=0; LOOP_AGE_S=99999
        return 1
    fi
    local assignments
    if ! assignments=$(python3 - "$PROJECT_DIR/.session-loop-state.json" <<'PY_STATE'
import json, re, shlex, sys, time
with open(sys.argv[1]) as f:
    s = json.load(f)
if not isinstance(s, dict):
    raise ValueError('loop state must be an object')
required = {'last_end_time', 'last_session_id', 'last_build_clean', 'loop_iteration'}
if not required.issubset(s):
    raise ValueError('incomplete loop state')
def integer(key):
    value = s.get(key, 0)
    if type(value) is not int or value < 0:
        raise ValueError(f'{key} must be a nonnegative integer')
    return value
if integer('last_end_time') > int(time.time()):
    raise ValueError('loop state timestamp is in the future')
session = s['last_session_id']
if not isinstance(session, (int, str)) or not re.fullmatch(r'[0-9]+', str(session)):
    raise ValueError('invalid last_session_id')
head = s.get('last_tick_head_sha', '')
if not isinstance(head, str) or (head and not re.fullmatch(r'[0-9a-f]{40,64}', head)):
    raise ValueError('invalid last_tick_head_sha')
clean = s.get('last_build_clean', False)
if type(clean) is not bool:
    raise ValueError('last_build_clean must be boolean')
values = {
    'LOOP_LAST_END': integer('last_end_time'),
    'LOOP_SESSION_ID': str(session),
    'LOOP_BUILD_CLEAN': 'true' if clean else 'false',
    'LOOP_ITERATION': integer('loop_iteration'),
    'LOOP_AGE_S': max(0, int(time.time()) - integer('last_end_time')),
    'LOOP_TICK_HEAD_SHA': head,
    'LOOP_TICK_DONE_COUNT': integer('last_tick_done_count'),
    'LOOP_ZERO_STREAK': integer('consecutive_zero_commit_iters'),
}
for key, value in values.items():
    print(f'{key}={shlex.quote(str(value))}')
PY_STATE
    ); then
        echo "  !! read_loop_state: invalid .session-loop-state.json; warm state unavailable." >&2
        cp -f "$PROJECT_DIR/.session-loop-state.json" "$PROJECT_DIR/.session-loop-state.corrupt" 2>/dev/null || true
        LOOP_LAST_END=0; LOOP_SESSION_ID=""; LOOP_BUILD_CLEAN=false; LOOP_ITERATION=0
        LOOP_TICK_HEAD_SHA=""; LOOP_TICK_DONE_COUNT=0; LOOP_ZERO_STREAK=0; LOOP_AGE_S=99999
        return 2
    fi
    eval "$assignments"

}

# ── F1.2 — Empty-cycle gating ───────────────────────────────────────
# Returns 0 if this cycle is meaningful (work happened since last tick),
# 1 if it is an empty cycle that should be suppressed.
#
# Inputs from read_loop_state(): LOOP_TICK_HEAD_SHA, LOOP_TICK_DONE_COUNT,
# LOOP_LAST_END.
#
# Decision: cycle is meaningful if ANY of:
#   - HEAD has moved since last tick (a commit happened)
#   - done count has gone up (a proof landed)
#   - 30+ minutes have passed since last tick (force a periodic refresh)
loop_cycle_is_meaningful() {
    local cur_head cur_done now_age
    cur_head=$(git rev-parse HEAD 2>/dev/null || echo "")
    cur_done=$(python3 -c "
import json
try:
    d = json.load(open('.sorry-db'))
    print(sum(1 for s in d.get('sorrys',[]) if s.get('status')=='done'))
except Exception:
    print(0)
" 2>/dev/null || echo 0)
    now_age=${LOOP_AGE_S:-99999}

    if [ -n "${LOOP_TICK_HEAD_SHA:-}" ] && [ "$cur_head" != "${LOOP_TICK_HEAD_SHA:-}" ]; then
        return 0
    fi
    if [ "${cur_done:-0}" -gt "${LOOP_TICK_DONE_COUNT:-0}" ] 2>/dev/null; then
        return 0
    fi
    # s826: UNCOMMITTED work product also counts.
    #
    # The two signals above both read COMMITTED state — HEAD moved, or the
    # sorry-db done count rose. Neither can move when a close-out's commit is
    # BLOCKED by one of the pre-commit gates, so a session whose work was
    # gated reads as a session that did nothing, and the loop then declines to
    # retry the very commit that needs retrying. Measured in s826: the
    # close-out was blocked by two stale .olean artifacts, and the next resume
    # skipped as an "empty cycle" while the tree held 289 lines of new Lean, a
    # hand-written journal, two SVGs and three script fixes.
    #
    # Deliberately NARROW — tracked .lean files and session journals only.
    # A blanket `git status --porcelain` check would fire on every tick, since
    # the regenerated state files (.sorry-db, .audit-db, reports) are dirty
    # almost always; that would disable the guard rather than fix it, which is
    # the padding this guard exists to prevent.
    if git diff --name-only HEAD -- '*.lean' 'JOURNAL/session-*.md' 2>/dev/null \
        | grep -q .; then
        return 0
    fi
    if [ "${now_age:-0}" -ge 1800 ] 2>/dev/null; then
        return 0
    fi
    return 1
}
