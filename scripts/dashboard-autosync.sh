#!/bin/bash
# dashboard-autosync.sh — publish the dashboard when the tree moves.
#
# s920 header-freshness design §2.7 (META/s920-header-freshness/DESIGN.md).
# "Regenerate on publish" cannot help while nothing publishes: λ₂, S_vN,
# classical and K/decl sat 8h25m behind HEAD on 2026-10-05 because no path
# published (verify-physics-signature). This coalescing autosync runs
# push-dashboard.sh after the tree moves (a commit, merge or rewrite, a new
# continuity record), at most once per PHYSPROOF_AUTOSYNC_MIN_S.
#
# DEFAULT ON on this seat only (orchestrator decision, s920: the KV write quota
# is not a constraint; the live sysmetrics ring already writes every 5 s). The
# design makes the cross-seat cutover an owner-scheduled ROLLOUT (§2.7, §5.1),
# so the default is on only on the seats named in PHYSPROOF_AUTOSYNC_SEATS
# (default: legion-cachy, this seat's `uname -n`). Any other seat that pulls
# these hooks stays off until it opts in, with PHYSPROOF_AUTOSYNC=1 or a file
# .dashboard-autosync.enabled in the checkout. Opt out anywhere with
# PHYSPROOF_AUTOSYNC=0 or a file .dashboard-autosync.disabled (which wins).
# Both files are gitignored, so each seat decides for itself.
#
# Usage:
#   bash scripts/dashboard-autosync.sh --detach [--reason TEXT]
#       What the hooks call. Checks the guards and the trigger, marks
#       .dashboard-sync.pending, starts one detached waiter, returns at once.
#   bash scripts/dashboard-autosync.sh --wait [--reason TEXT]
#       The waiter itself (foreground). Also the backstop entry for a timer:
#       it exits at once when nothing is pending.
#   bash scripts/dashboard-autosync.sh --status
#       Print the guards, the trigger, the pacing and the locks; change nothing.
#   --dry-run (with --detach or --wait), or PHYSPROOF_AUTOSYNC_DRY_RUN=1
#       Everything above runs for real (guards, trigger, pending mark, waiter,
#       debounce, pacing, busy locks) except the publish: the waiter logs
#       "DRY RUN: would run ..." instead of starting push-dashboard.sh. Nothing
#       is refreshed or sent. For tests and for checking a seat's wiring.
#
# Guards (all must hold, else exit 0 and do nothing):
#   not disabled; enabled for this seat (see above); primary worktree
#   (git-dir = git-common-dir); branch main; .env present. Linked worktrees fire the same hooks (shared hooksPath,
#   memory worktree_session_side_effects); they never publish from here.
# Trigger (any):
#   HEAD:PhysProof or HEAD:PhysProof.lean differs from what
#   .dashboard-last-sync.json shipped (physproof_tree, physproof_root; see
#   scripts/_tree_identity.py); a
#   JOURNAL/continuity/*.json record newer than that record; ROADMAP.md or
#   heartbeats.md newer than it; no publish record on this seat yet.
# Pacing:
#   PHYSPROOF_AUTOSYNC_DEBOUNCE_S (90) after the latest trigger, and at least
#   PHYSPROOF_AUTOSYNC_MIN_S (600) since the last sync AND the last attempt.
# Skip while busy (the pending mark stays):
#   .lake-build.lock, .session-loop.lock (loop_publish covers it) or
#   .dashboard-publish.lock is open by a process. "Open" is probed without
#   taking the lock (a probe that took .session-loop.lock for an instant could
#   make a loop iteration starting in that instant skip). Also busy while this
#   checkout's start-session.sh, end-session.sh, superend-session.sh,
#   deploy-dashboard.sh or refresh-dashboard-metrics.sh runs: they run the
#   refresh helper's producers outside the publish lock (end-session Phase B,
#   the deploy's atlas refresh) and end-session commits what they wrote, so an
#   autosync push in that window could ship, or get committed, half-written
#   stores. Matched by command line, not by a lock, so a daemon one of them
#   starts can never pin autosync busy (the s786 class). The waiter re-checks
#   every PHYSPROOF_AUTOSYNC_POLL_S (30, at least 1) seconds for up to
#   PHYSPROOF_AUTOSYNC_MAX_WAIT_S (1800), then leaves the pending mark for the
#   next trigger or a backstop --wait.
# Run:
#   SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh
#   >> .dashboard-autosync.log. push-dashboard.sh derives the build pill from
#   disk (P3), so an unbuilt edit reads "unknown", never "clean". A failed
#   push is retried (at the minimum interval, at most 3 in a row), except
#   when it recorded a new publish first: that is "pushed but not live" (P7),
#   and re-sending the same data cannot fix it, so it is logged, not retried.
#
#   The push runs with the publish overrides ALLOW_REVISION_REGRESS,
#   DASHBOARD_ORDER_CHECK_ONLY, DASHBOARD_PAYLOAD_OUT,
#   DASHBOARD_RECORD_NONCE_OUT, PUBLISH_LOCK_WAIT and REQUIRE_DASHBOARD_SYNC
#   removed: an unattended publish never inherits them from the shell that
#   made the commit.
#
# Files (all gitignored): .dashboard-sync.pending (trigger reasons, one per
# line), .dashboard-autosync.lock (one waiter; holds the last attempt epoch),
# .dashboard-autosync.log (moved to .dashboard-autosync.log.1 when a waiter
# starts and it is over PHYSPROOF_AUTOSYNC_LOG_MAX bytes, 2 MB).
# Backstop: freshness-watchdog.py --repair (run by start-session.sh and
# make freshness) starts a --wait waiter for a pending mark no waiter holds.

set -uo pipefail

MODE="--detach"
REASON="manual"
DRY_RUN=0
case "${PHYSPROOF_AUTOSYNC_DRY_RUN:-0}" in 1|true|yes|on) DRY_RUN=1 ;; esac
while [ "$#" -gt 0 ]; do
    case "$1" in
        --detach|--wait|--status) MODE="$1" ;;
        --dry-run) DRY_RUN=1 ;;
        --reason) shift; REASON="${1:-manual}" ;;
        -h|--help) sed -n '2,60p' "$0"; exit 0 ;;
        *) echo "dashboard-autosync.sh: unknown argument '$1'" >&2; exit 2 ;;
    esac
    shift
done

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -n "$ROOT" ] || exit 0

PENDING="$ROOT/.dashboard-sync.pending"
LOCK="$ROOT/.dashboard-autosync.lock"
LOG="$ROOT/.dashboard-autosync.log"
RECORD="$ROOT/.dashboard-last-sync.json"

_int_or() {  # _int_or VALUE DEFAULT
    if [[ "${1:-}" =~ ^[0-9]+$ ]]; then echo "$1"; else echo "$2"; fi
}
DEBOUNCE_S=$(_int_or "${PHYSPROOF_AUTOSYNC_DEBOUNCE_S:-}" 90)
MIN_S=$(_int_or "${PHYSPROOF_AUTOSYNC_MIN_S:-}" 600)
MAX_WAIT_S=$(_int_or "${PHYSPROOF_AUTOSYNC_MAX_WAIT_S:-}" 1800)
POLL_S=$(_int_or "${PHYSPROOF_AUTOSYNC_POLL_S:-}" 30)
[ "$POLL_S" -ge 1 ] || POLL_S=1
LOG_MAX=$(_int_or "${PHYSPROOF_AUTOSYNC_LOG_MAX:-}" 2097152)
# Seats on which autosync is on by default (space-separated `uname -n` names).
DEFAULT_SEATS="${PHYSPROOF_AUTOSYNC_SEATS-legion-cachy}"
SEAT=$(uname -n 2>/dev/null) || SEAT=""

log() {
    printf '%s autosync[%s] %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$$" "$*" >> "$LOG" 2>/dev/null || true
}

_mtime() {  # epoch seconds, 0 when absent
    stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0
}

# guards_ok: 0 when this checkout may autosync; else sets SKIP_WHY.
SKIP_WHY=""
guards_ok() {
    local setting="${PHYSPROOF_AUTOSYNC:-}"
    case "$setting" in
        0|false|no|off|FALSE|NO|OFF) SKIP_WHY="disabled (PHYSPROOF_AUTOSYNC=${PHYSPROOF_AUTOSYNC})"; return 1 ;;
    esac
    if [ -e "$ROOT/.dashboard-autosync.disabled" ]; then
        SKIP_WHY="disabled (.dashboard-autosync.disabled present)"; return 1
    fi
    case "$setting" in
        1|true|yes|on|TRUE|YES|ON) ;;
        *)
            if [ ! -e "$ROOT/.dashboard-autosync.enabled" ] \
                    && ! { [ -n "$SEAT" ] && [[ " $DEFAULT_SEATS " == *" $SEAT "* ]]; }; then
                SKIP_WHY="not enabled on seat '${SEAT:-?}' (default-on seats: ${DEFAULT_SEATS:-none}); opt in with .dashboard-autosync.enabled or PHYSPROOF_AUTOSYNC=1"
                return 1
            fi ;;
    esac
    local gd gcd
    gd=$(cd "$ROOT" && cd "$(git rev-parse --git-dir 2>/dev/null)" 2>/dev/null && pwd -P) || gd=""
    gcd=$(cd "$ROOT" && cd "$(git rev-parse --git-common-dir 2>/dev/null)" 2>/dev/null && pwd -P) || gcd=""
    if [ -z "$gd" ] || [ "$gd" != "$gcd" ]; then
        SKIP_WHY="not the primary worktree"; return 1
    fi
    local branch
    branch=$(git -C "$ROOT" symbolic-ref --short -q HEAD 2>/dev/null) || branch=""
    if [ "$branch" != "main" ]; then
        SKIP_WHY="branch is '${branch:-detached}', not main"; return 1
    fi
    if [ ! -f "$ROOT/.env" ]; then
        SKIP_WHY="no .env (no dashboard credentials on this checkout)"; return 1
    fi
    return 0
}

# trigger_reason: prints why a sync is due and returns 0, or returns 1.
trigger_reason() {
    if [ ! -f "$RECORD" ]; then
        echo "no publish record on this seat yet"; return 0
    fi
    local behind rc newer f
    # Lean-source identity: HEAD:PhysProof and HEAD:PhysProof.lean against
    # what the record shipped, judged by scripts/_tree_identity.py (the module
    # push-dashboard.sh records them with). Comparing HEAD:PhysProof alone
    # missed a commit whose only Lean change was to the root module: its
    # imports decide what is built and censused, and the tree object does not
    # cover it. Exit 3 is "current"; 4 (HEAD unreadable) gives no verdict, as
    # an unreadable HEAD did before; anything else (1 is a crash, 2 is Python
    # unable to open the helper) is a failed check, which republishes rather
    # than reading as current.
    rc=0
    behind=$(python3 "$ROOT/scripts/_tree_identity.py" behind "$RECORD" --root "$ROOT" 2>/dev/null) || rc=$?
    case "$rc" in
        0) echo "$behind"; return 0 ;;
        3|4) ;;
        *) echo "Lean-source identity check failed (exit $rc)"; return 0 ;;
    esac
    if [ -d "$ROOT/JOURNAL/continuity" ]; then
        newer=$(find "$ROOT/JOURNAL/continuity" -maxdepth 1 -name '*.json' -newer "$RECORD" -print 2>/dev/null | head -1)
        if [ -n "$newer" ]; then
            echo "continuity record $(basename "$newer") is newer than the last sync"; return 0
        fi
    fi
    for f in ROADMAP.md heartbeats.md; do
        if [ -f "$ROOT/$f" ] && [ "$ROOT/$f" -nt "$RECORD" ]; then
            echo "$f changed since the last sync"; return 0
        fi
    done
    return 1
}

# file_open FILE: 0 when any process has FILE open. Never takes the lock.
file_open() {
    local f="$1"
    [ -e "$f" ] || return 1
    if [ -d /proc/self/fd ]; then
        python3 - "$f" <<'OPENPY'
import os, sys
target = os.path.realpath(sys.argv[1])
me = str(os.getpid())
for pid in os.listdir('/proc'):
    if not pid.isdigit() or pid == me:
        continue
    fd_dir = '/proc/%s/fd' % pid
    try:
        fds = os.listdir(fd_dir)
    except OSError:
        continue
    for fd in fds:
        try:
            if os.readlink(os.path.join(fd_dir, fd)) == target:
                sys.exit(0)
        except OSError:
            continue
sys.exit(1)
OPENPY
        return $?
    fi
    if command -v lsof >/dev/null 2>&1; then
        lsof -t -- "$f" >/dev/null 2>&1
        return $?
    fi
    # Last resort: an instant probe (takes the lock for a moment).
    ! flock -n "$f" true 2>/dev/null
}

# LIFECYCLE: scripts that write the refresh helper's stores outside the
# publish lock (see "Skip while busy" above).
LIFECYCLE="start-session.sh end-session.sh superend-session.sh deploy-dashboard.sh refresh-dashboard-metrics.sh"

# lifecycle_running: prints the first of LIFECYCLE that runs from this
# checkout's scripts/ and returns 0, or returns 1. Read from command lines
# only; takes no lock and opens nothing another process waits on.
lifecycle_running() {
    if [ -d /proc/self/fd ]; then
        python3 - "$ROOT/scripts" $LIFECYCLE <<'LIFEPY'
import os, sys
scripts = os.path.realpath(sys.argv[1])
names = set(sys.argv[2:])
me = os.getpid()
for pid in os.listdir('/proc'):
    if not pid.isdigit() or int(pid) in (me, os.getppid()):
        continue
    try:
        with open('/proc/%s/cmdline' % pid, 'rb') as f:
            argv = [a.decode('utf-8', 'replace') for a in f.read().split(b'\0') if a]
    except OSError:
        continue
    for arg in argv[:4]:
        if os.path.basename(arg) not in names:
            continue
        try:
            path = arg if os.path.isabs(arg) else os.path.join(os.readlink('/proc/%s/cwd' % pid), arg)
        except OSError:
            continue
        if os.path.dirname(os.path.realpath(path)) == scripts:
            print('%s is running (pid %s)' % (os.path.basename(arg), pid))
            sys.exit(0)
sys.exit(1)
LIFEPY
        return $?
    fi
    # No /proc (macOS): any process running one of them under a scripts/ path.
    local line name
    line=$(ps -A -o pid= -o command= 2>/dev/null) || return 1
    for name in $LIFECYCLE; do
        if printf '%s\n' "$line" | grep -E "(^|[ /])scripts/$name( |\$)" >/dev/null 2>&1; then
            echo "$name is running"; return 0
        fi
    done
    return 1
}

# busy_reason: prints the first busy lock or lifecycle script and returns 0,
# or returns 1.
busy_reason() {
    local f
    for f in .lake-build.lock .session-loop.lock .dashboard-publish.lock; do
        if file_open "$ROOT/$f"; then
            echo "$f is held"; return 0
        fi
    done
    lifecycle_running && return 0
    return 1
}

_last_sync_epoch() {
    [ -f "$RECORD" ] || { echo 0; return; }
    python3 - "$RECORD" <<'SYNCPY' 2>/dev/null || _mtime "$RECORD"
import datetime, json, os, sys
record = json.load(open(sys.argv[1]))
for key in ('response_timestamp', 'synced_at_local'):
    value = record.get(key)
    if isinstance(value, str) and value:
        try:
            parsed = datetime.datetime.fromisoformat(value.replace('Z', '+00:00'))
            if parsed.tzinfo is None:
                parsed = parsed.replace(tzinfo=datetime.timezone.utc)
            print(int(parsed.timestamp()))
            raise SystemExit(0)
        except ValueError:
            pass
print(int(os.stat(sys.argv[1]).st_mtime))
SYNCPY
}

_record_nonce() {  # nonce of the last recorded publish, '' when none
    [ -f "$RECORD" ] || return 0
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get("nonce") or "")' "$RECORD" 2>/dev/null || true
}

_last_attempt_epoch() {
    local v
    v=$(head -1 "$LOCK" 2>/dev/null) || v=""
    _int_or "$v" 0
}

case "$MODE" in
--status)
    if guards_ok; then echo "guards:   ok (enabled on seat ${SEAT:-?}, primary worktree, main, .env)"; else echo "guards:   SKIP — $SKIP_WHY"; fi
    if why=$(trigger_reason); then echo "trigger:  due — $why"; else echo "trigger:  none (the live data matches this tree's inputs)"; fi
    if [ -f "$PENDING" ]; then echo "pending:  yes, since $(date -u -d "@$(_mtime "$PENDING")" +%FT%TZ 2>/dev/null || _mtime "$PENDING")"; else echo "pending:  no"; fi
    now=$(date +%s); ls_=$(_last_sync_epoch); la=$(_last_attempt_epoch)
    echo "pacing:   last sync $(( (now - ls_) ))s ago, last autosync attempt $(( la > 0 ? now - la : -1 ))s ago; debounce ${DEBOUNCE_S}s, min interval ${MIN_S}s"
    if busy=$(busy_reason); then echo "locks:    busy — $busy"; else echo "locks:    free"; fi
    if file_open "$LOCK"; then echo "waiter:   running"; else echo "waiter:   none"; fi
    exit 0
    ;;

--detach)
    guards_ok || exit 0
    why=$(trigger_reason) || exit 0
    printf '%s %s: %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$REASON" "$why" >> "$PENDING" 2>/dev/null || exit 0
    # Always spawn: a running waiter keeps the lock and sees the new mark on
    # its next pass, and the new one gives up after a few seconds; a waiter
    # that is just exiting hands the lock to the new one (no lost trigger).
    # Detach with every inherited descriptor closed (close_fds) and in a new
    # session. A hook can inherit .session-loop.lock (fd 8) or a build or
    # publish lock (fd 9) from the process that committed; a waiter that kept
    # it would pin that lock for its whole life (the s786 op-daemon wedge).
    # Repository-locating GIT_* variables set for the hook (GIT_INDEX_FILE may
    # name a temporary index that is gone in 90 s) are dropped.
    python3 - "$ROOT" "$0" "$REASON" "$LOG" "$DRY_RUN" <<'SPAWNPY' >/dev/null 2>&1 || true
import os, subprocess, sys
root, script, reason, log, dry_run = sys.argv[1:6]
drop = {'GIT_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_PREFIX', 'GIT_COMMON_DIR',
        'GIT_OBJECT_DIRECTORY', 'GIT_ALTERNATE_OBJECT_DIRECTORIES',
        'GIT_QUARANTINE_PATH', 'GIT_NAMESPACE', 'GIT_REFLOG_ACTION'}
env = {k: v for k, v in os.environ.items() if k not in drop}
script = os.path.join(root, 'scripts', 'dashboard-autosync.sh')
with open(log, 'ab') as out, open(os.devnull, 'rb') as devnull:
    argv = ['bash', script, '--wait', '--reason', reason] + (['--dry-run'] if dry_run == '1' else [])
    subprocess.Popen(argv, cwd=root,
                     stdin=devnull, stdout=out, stderr=out, env=env,
                     close_fds=True, start_new_session=True)
SPAWNPY
    exit 0
    ;;

--wait)
    cd "$ROOT" || exit 0
    unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_PREFIX GIT_COMMON_DIR \
          GIT_OBJECT_DIRECTORY GIT_ALTERNATE_OBJECT_DIRECTORIES \
          GIT_QUARANTINE_PATH GIT_NAMESPACE GIT_REFLOG_ACTION
    [ -f "$PENDING" ] || exit 0
    command -v flock >/dev/null 2>&1 || { log "flock(1) not found; autosync needs it to keep one waiter"; exit 0; }
    exec 7<>"$LOCK" || exit 0
    if ! flock -w 5 7; then
        exit 0  # another waiter holds it and will see the pending mark
    fi
    # Rotate the log under the waiter lock (one waiter at a time): every push
    # appends its full output, so it would otherwise grow without bound.
    if [ "$(stat -c %s "$LOG" 2>/dev/null || stat -f %z "$LOG" 2>/dev/null || echo 0)" -gt "$LOG_MAX" ]; then
        mv -f "$LOG" "$LOG.1" 2>/dev/null || true
    fi
    log "waiter started ($REASON)$([ "$DRY_RUN" = 1 ] && echo ', DRY RUN')"
    deadline=$(( $(date +%s) + MAX_WAIT_S ))
    failures=0
    while :; do
        if [ ! -f "$PENDING" ]; then
            log "nothing pending; waiter done"
            exit 0
        fi
        if ! guards_ok; then
            log "guards no longer hold ($SKIP_WHY); pending mark kept"
            exit 0
        fi
        now=$(date +%s)
        due=$(( $(_mtime "$PENDING") + DEBOUNCE_S ))
        by_sync=$(( $(_last_sync_epoch) + MIN_S ))
        by_attempt=$(( $(_last_attempt_epoch) + MIN_S ))
        [ "$by_sync" -gt "$due" ] && due=$by_sync
        [ "$by_attempt" -gt "$due" ] && due=$by_attempt
        if [ "$now" -lt "$due" ]; then
            nap=$(( due - now ))
            [ "$nap" -gt "$POLL_S" ] && nap=$POLL_S
            sleep "$nap"
            continue
        fi
        if busy=$(busy_reason); then
            if [ "$now" -ge "$deadline" ]; then
                log "still busy after ${MAX_WAIT_S}s ($busy); pending mark kept for the next trigger"
                exit 0
            fi
            sleep "$POLL_S"
            continue
        fi
        if ! why=$(trigger_reason); then
            log "the live data already matches this tree; pending mark cleared"
            rm -f "$PENDING"
            exit 0
        fi
        printf '%s\n' "$now" > "$LOCK"
        triggers=$(wc -l < "$PENDING" 2>/dev/null | tr -d ' ')
        rm -f "$PENDING"
        log "sync start: $why (${triggers:-?} trigger(s) coalesced)"
        rc=0
        nonce_before=$(_record_nonce)
        if [ "$DRY_RUN" = 1 ]; then
            log "DRY RUN: would run SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 bash scripts/push-dashboard.sh (nothing refreshed or sent)"
        else
            env -u ALLOW_REVISION_REGRESS -u DASHBOARD_PAYLOAD_OUT -u DASHBOARD_RECORD_NONCE_OUT \
                -u PUBLISH_LOCK_WAIT -u REQUIRE_DASHBOARD_SYNC -u DASHBOARD_ORDER_CHECK_ONLY \
                SKIP_BUILD=1 SKIP_BRIDGE=1 SKIP_JOURNALS=1 \
                bash scripts/push-dashboard.sh >> "$LOG" 2>&1 7>&- || rc=$?
        fi
        log "sync end: push-dashboard.sh exit $rc"
        nonce_after=$(_record_nonce)
        if [ "$rc" -ne 0 ] && [ -n "$nonce_after" ] && [ "$nonce_after" != "$nonce_before" ]; then
            # HTTP 200 landed (push-dashboard.sh records a publish only after
            # it) but the post-publish fidelity check failed (P7 exit 1). A
            # retry would only re-send the same data; the verdict is in
            # .dashboard-freshness.json and the watchdog reports it RED.
            log "published (nonce ${nonce_after:0:12}) but the post-publish check failed; not retrying, see .dashboard-freshness.json"
            failures=0
        elif [ "$rc" -ne 0 ]; then
            # Retry after the minimum interval, at most three times in a row
            # (a refused or unreachable publish must not loop forever), and
            # leave the mark for the next trigger or a backstop --wait.
            failures=$(( failures + 1 ))
            printf '%s retry: push-dashboard.sh exit %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$rc" >> "$PENDING"
            if [ "$failures" -ge 3 ]; then
                log "giving up after $failures failed syncs in a row; pending mark kept"
                exit 0
            fi
        else
            failures=0
        fi
        # A trigger that arrived during the push re-created the pending mark;
        # the loop honours the minimum interval before the next sync.
    done
    ;;
esac
