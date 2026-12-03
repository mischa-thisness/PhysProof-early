#!/bin/bash
# push-dashboard.sh — Push current state to the PhysProof dashboard
#
# Usage: ./scripts/push-dashboard.sh
# Called automatically by end-session.sh, or run manually.
#
# Requires .env in project root (git-ignored):
#   PHYSPROOF_DASH_URL=https://physproof.thisness.us
#   PHYSPROOF_SYNC_KEY=<sync key>
#
# To deploy code changes to the dashboard itself, use: make deploy
#
# Environment (s920 header-freshness design, META/s920-header-freshness/DESIGN.md):
#   DASHBOARD_PAYLOAD_OUT=<path>  payload-only mode (P8): refresh the stores,
#                                 write the exact payload to <path>, exit 0.
#                                 No credentials, no Lean build, no network.
#   PUBLISH_LOCK_WAIT=<s>         wait for .dashboard-publish.lock (P1, 900).
#   ALLOW_REVISION_REGRESS=1      publish although the live revision is not an
#                                 ancestor of HEAD (P2 ordering guard).
#   DASHBOARD_RECORD_NONCE_OUT=<path>
#                                 after HTTP 200 and the publish record, write
#                                 this push's nonce to <path>, so a caller can
#                                 tell its own publish from a concurrent one.
#   DASHBOARD_FAILURE_CAUSES_OUT=<path>
#                                 emptied at start; then one word per line for
#                                 each failure after the publish that makes
#                                 this push exit 1: freshness (P7, "pushed but
#                                 not live"), journal-upload (the journal
#                                 upload did not complete), journal-not-served
#                                 (the newest journal is not served after it).
#                                 Callers branch on it instead of grepping.
#   FULL_JOURNAL_PUSH=1           send every journal, not only the changed
#                                 ones (deploy-09). make deploy sets it, so
#                                 each deploy repairs a journal another
#                                 checkout overwrote; make sync and make end
#                                 stay incremental.
#   DASHBOARD_ORDER_CHECK_ONLY=1  run only the P2 ordering guard against the
#                                 live revision and exit 0 (ordered), 1
#                                 (refused) or 3 (live revision unreadable).
#                                 No sync key, lock, refresh, build or POST.
#                                 deploy-dashboard.sh uses it before the
#                                 Worker upload.
# Exit codes: 0 synced (or skipped by configuration, or ordered in
# DASHBOARD_ORDER_CHECK_ONLY mode); 3 live revision unreadable in that mode;
# 1 refused or failed,
# including "pushed but not live" from the fidelity check (P7), a journal
# chunk that did not land, or a newest journal the dashboard does not serve; 64
# PUBLISH_LOCK_WAIT is not a non-negative integer; 75 another publish held
# .dashboard-publish.lock for PUBLISH_LOCK_WAIT seconds.

set -euo pipefail

for _push_arg in "$@"; do
    case "$_push_arg" in
        --force|--force-refresh)
            FORCE_METRICS_REFRESH=1
            ;;
        *)
            echo "Usage: push-dashboard.sh [--force-refresh]" >&2
            exit 2
            ;;
    esac
done

# Read only the two dashboard keys from .env, without executing it or
# exporting them (SEC-4, audit 2026-11): this script runs npm-free but spawns
# many Python helpers that have no use for the rest of .env.
. "$(dirname "$0")/_dotenv.sh"
dotenv_load .env PHYSPROOF_DASH_URL PHYSPROOF_SYNC_KEY

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

# DASHBOARD_FAILURE_CAUSES_OUT: emptied here, so a caller never reads a
# previous run's causes; record_failure_cause appends one word per failure.
if [ -n "${DASHBOARD_FAILURE_CAUSES_OUT:-}" ]; then
    : > "$DASHBOARD_FAILURE_CAUSES_OUT" 2>/dev/null \
        || echo "  ⚠ could not empty DASHBOARD_FAILURE_CAUSES_OUT=$DASHBOARD_FAILURE_CAUSES_OUT" >&2
fi
record_failure_cause() {
    [ -z "${DASHBOARD_FAILURE_CAUSES_OUT:-}" ] || printf '%s\n' "$1" >> "$DASHBOARD_FAILURE_CAUSES_OUT" 2>/dev/null \
        || echo "  ⚠ could not record failure cause '$1' in DASHBOARD_FAILURE_CAUSES_OUT=$DASHBOARD_FAILURE_CAUSES_OUT" >&2
}

# P8 (s920): payload-only mode. Builds what a sync would send and stops before
# the credential checks, the ordering guard and the POST. The freshness
# self-test and the checker's fresh tier use it.
PAYLOAD_OUT="${DASHBOARD_PAYLOAD_OUT:-}"
ORDER_CHECK_ONLY="${DASHBOARD_ORDER_CHECK_ONLY:-0}"
if [ -n "$PAYLOAD_OUT" ]; then
    case "$PAYLOAD_OUT" in
        /*) ;;
        *) PAYLOAD_OUT="$PWD/$PAYLOAD_OUT" ;;
    esac
fi

# Standalone lifecycle callers may omit dashboard configuration. Deployment
# sets REQUIRE_DASHBOARD_SYNC=1: an optional skip cannot certify publication.
skip_dashboard_sync() {
    if [ "${REQUIRE_DASHBOARD_SYNC:-0}" = "1" ]; then
        echo "ERROR: Required dashboard sync cannot be skipped." >&2
        exit 1
    fi
    exit 0
}

if [ -z "$PAYLOAD_OUT" ]; then
    if [ -z "$DASH_URL" ]; then
        echo "⚠ PHYSPROOF_DASH_URL not set. Skipping dashboard sync."
        echo "  Set it in .env or your shell profile."
        skip_dashboard_sync
    fi

    if [ -z "$SYNC_KEY" ] && [ "$ORDER_CHECK_ONLY" != "1" ]; then
        echo "⚠ PHYSPROOF_SYNC_KEY not set. Skipping dashboard sync."
        skip_dashboard_sync
    fi

    # Reject non-HTTPS URLs to avoid sending SYNC_KEY in plaintext
    case "$DASH_URL" in
        https://*) ;;
        *)
            echo "⚠ PHYSPROOF_DASH_URL must use https://. Skipping."
            skip_dashboard_sync
            ;;
    esac
fi

# P1 (s920): one publish at a time on this checkout. The refresh helper below
# rewrites ~25 tracked stores; two concurrent pushes (autosync, make end
# Phase E, a manual sync) would interleave those writes and could ship a
# half-written store, the same race class as the s873 empty-payload incident.
# The lock lives on fd 9 of this shell only. Every long-running child (the
# Lean build, the refresh helper, the payload builder, the journal push, the
# freshness check, git fetch over ssh with ControlPersist) is started with
# 9>&-, so a daemon one of them leaves behind can never pin the lock and
# wedge every later publish for PUBLISH_LOCK_WAIT seconds (the s786 class).
PUBLISH_LOCK_WAIT="${PUBLISH_LOCK_WAIT:-900}"
if ! [[ "$PUBLISH_LOCK_WAIT" =~ ^[0-9]+$ ]]; then
    echo "push-dashboard.sh: PUBLISH_LOCK_WAIT must be a non-negative integer (got '$PUBLISH_LOCK_WAIT')." >&2
    exit 64
fi
if [ "$ORDER_CHECK_ONLY" = "1" ]; then
    :  # read-only check below; no store is written, so no lock is taken
elif command -v flock >/dev/null 2>&1; then
    exec 9>.dashboard-publish.lock
    if ! flock -n 9; then
        echo "-> Another dashboard publish holds .dashboard-publish.lock; waiting up to ${PUBLISH_LOCK_WAIT}s..."
        if ! flock -w "$PUBLISH_LOCK_WAIT" 9; then
            echo "  ❌ .dashboard-publish.lock still held after ${PUBLISH_LOCK_WAIT}s; nothing was refreshed or sent." >&2
            exit 75
        fi
    fi
else
    echo "  ⚠ flock(1) not found: dashboard publishes on this seat are NOT serialised (P1 lock skipped)." >&2
fi

# BEGIN revision-guard (s920 P2)
# /api/sync is last-writer-wins: a push from an older checkout, a linked
# worktree or the other seat silently rolls every header stat back while the
# sync pill reads "just now" (10 of 500 syncs did, verify-publish-paths L8).
# Refuse to overwrite a live revision that is not HEAD or an ancestor of HEAD.
# The live hash is sent back as expected_git_hash, which the worker's
# compare-and-swap (design W1) checks to close the window between this read
# and the POST; old workers ignore the key.

# _guard_timeout SECONDS CMD... : run CMD, killed after SECONDS (portable).
_guard_timeout() {
    local secs="$1"; shift
    if command -v timeout >/dev/null 2>&1; then
        timeout "$secs" "$@"
        return $?
    fi
    "$@" &
    local pid=$!
    ( trap 'kill $sleep_pid 2>/dev/null || true; exit 0' TERM INT; sleep "$secs" & sleep_pid=$!; wait "$sleep_pid" && kill "$pid" 2>/dev/null ) &
    local watcher=$!
    local rc=0
    wait "$pid" || rc=$?
    kill "$watcher" 2>/dev/null || true
    wait "$watcher" 2>/dev/null || true
    return $rc
}

# _guard_fetch: learn commits the other seat pushed. Never prompts; never
# inherits the publish lock (9>&-), since an ssh ControlPersist master would
# otherwise hold .dashboard-publish.lock for minutes.
GUARD_FETCHED=""
_guard_fetch() {
    local remote
    GUARD_FETCHED=""
    for remote in sourcehut origin; do
        git remote get-url "$remote" >/dev/null 2>&1 || continue
        GUARD_FETCHED="${GUARD_FETCHED:+$GUARD_FETCHED and }$remote"
        if ! _guard_timeout 20 env GIT_TERMINAL_PROMPT=0 git fetch -q --no-tags "$remote" </dev/null >/dev/null 2>&1 9>&-; then
            echo "  (ordering guard: git fetch $remote failed or timed out)" >&2
        fi
    done
}

# read_live_revision: sets LIVE_REVISION to the git_hash of the newest live
# sync ('' when the live history is empty) and LIVE_SYNCED_AT to that row's
# worker timestamp. Returns 1 when the history cannot be read.
read_live_revision() {
    LIVE_REVISION=""
    LIVE_SYNCED_AT=""
    local out code body parsed
    out=$(curl -s --connect-timeout 10 --max-time 10 -w $'\n%{http_code}' "${DASH_URL}/api/history" 2>/dev/null 9>&-) || out=$'\n000'
    code=${out##*$'\n'}
    body=${out%$'\n'*}
    if [ "$code" != "200" ]; then
        echo "  ordering guard: GET ${DASH_URL}/api/history answered HTTP $code" >&2
        return 1
    fi
    parsed=$(printf '%s' "$body" | python3 -c '
import json, sys
history = json.load(sys.stdin)
if not isinstance(history, list):
    raise SystemExit("history is not a list")
last = (history[-1] if history else {}) or {}
print(str(last.get("git_hash") or "").replace("\n", " "))
print(str(last.get("timestamp") or "").replace("\n", " "))
') || { echo "  ordering guard: /api/history did not parse" >&2; return 1; }
    { IFS= read -r LIVE_REVISION || true; IFS= read -r LIVE_SYNCED_AT || true; } <<< "$parsed"
    return 0
}

# _guard_own_rewrite LIVE: 0 when LIVE is this checkout's own last publish and
# was since rewritten away here (amend, rebase, reset). All must hold:
#   - .dashboard-last-sync.json (written only after HTTP 200 on this checkout)
#     names LIVE and carries the worker timestamp of the newest live history
#     row, so nobody has published after this checkout did;
#   - its seat is this host;
#   - LIVE is on no local branch, so it was rewritten, not merely checked out
#     away from (a commit still on main while HEAD is elsewhere is refused).
# Publishing over such a revision rolls back no one else's work.
_guard_own_rewrite() {
    local live="$1" full holders
    [ -n "${LIVE_SYNCED_AT:-}" ] && [ -f .dashboard-last-sync.json ] || return 1
    full=$(git rev-parse --verify -q "${live}^{commit}" 2>/dev/null) || return 1
    python3 - .dashboard-last-sync.json "$live" "$full" "$LIVE_SYNCED_AT" <<'OWNPY' 2>/dev/null || return 1
import json, socket, sys
path, live, full, synced_at = sys.argv[1:5]
with open(path) as f:
    rec = json.load(f)
ok = (isinstance(rec, dict)
      and rec.get('response_timestamp') == synced_at
      and (rec.get('git_hash_full') == full or rec.get('git_hash') == live)
      and rec.get('seat') == socket.gethostname())
raise SystemExit(0 if ok else 1)
OWNPY
    holders=$(git for-each-ref --contains "$full" --format='%(refname:short)' refs/heads 2>/dev/null) || return 1
    [ -z "$holders" ]
}

# revision_guard LIVE [LABEL]: 0 when publishing HEAD over LIVE is ordered,
# else 1 (the reason is printed). LABEL prefixes the OK messages.
revision_guard() {
    local live="$1" tag="${2:-Ordering guard}" head why
    head=$(git rev-parse --verify -q HEAD 2>/dev/null) || {
        echo "  ❌ ordering guard: cannot resolve HEAD here" >&2
        return 1
    }
    if [ -z "$live" ]; then
        echo "  $tag: no live revision recorded yet; nothing to protect."
        return 0
    fi
    if ! [[ "$live" =~ ^[0-9a-f]{7,40}$ ]]; then
        echo "  ⚠ Ordering guard: live revision '$live' is not a commit id; ancestry not checked." >&2
        return 0
    fi
    case "$head" in
        "$live"*)
            echo "  $tag: live revision $live is HEAD."
            return 0 ;;
    esac
    # Fetch only when the commit is unknown here: fetching cannot change the
    # ancestry of a commit this checkout already has.
    git cat-file -e "${live}^{commit}" 2>/dev/null || _guard_fetch
    local remedy="pull first"
    if ! git cat-file -e "${live}^{commit}" 2>/dev/null; then
        why="unknown here even after fetching ${GUARD_FETCHED:-(no sourcehut or origin remote configured)}"
        remedy="fetch and merge the commits of whoever published it, then push again"
    elif git merge-base --is-ancestor "$live" HEAD 2>/dev/null; then
        echo "  $tag: live revision $live is an ancestor of HEAD ${head:0:9}."
        return 0
    elif git merge-base --is-ancestor HEAD "$live" 2>/dev/null; then
        why="behind: HEAD is an ancestor of the live revision, so this push would roll it back"
        remedy="check out or fast-forward to a branch that contains it, then push again"
    else
        why="diverged from HEAD"
        remedy="merge or rebase onto it, then push again"
    fi
    # The live revision may be this checkout's own publish, rewritten since
    # (git commit --amend or a rebase after an autosync publish). Without this
    # every later push, autosync, make end and make deploy alike, would be
    # refused until someone set the override by hand.
    if _guard_own_rewrite "$live"; then
        echo "  ⚠ $tag: live revision $live is this checkout's own last publish (seat $(uname -n 2>/dev/null || echo '?'), synced ${LIVE_SYNCED_AT}) and is on no local branch any more ($why: rewritten here by an amend, rebase or reset); publishing HEAD ${head:0:9} over it." >&2
        return 0
    fi
    if [ "${ALLOW_REVISION_REGRESS:-0}" = "1" ]; then
        echo "  ⚠ Ordering guard OVERRIDDEN (ALLOW_REVISION_REGRESS=1): live revision $live is $why; publishing HEAD ${head:0:9} anyway." >&2
        return 0
    fi
    echo "  ❌ live revision $live is not an ancestor of HEAD ${head:0:9} ($why); $remedy, or set ALLOW_REVISION_REGRESS=1 to publish HEAD over it" >&2
    return 1
}
# END revision-guard

# Order-check-only mode (2026-10-11). A caller that publishes something else
# first (deploy-dashboard.sh uploads the Worker, i.e. the dashboard code, long
# before it calls this script for the data) asks the same question here, and
# reports an unreadable live revision as 3, not 1: the live Worker serves
# /api/history, so a broken Worker is unreadable, and the deploy that would
# repair it must not be refused for that. The data sync's own check before the
# POST below still fails closed.
if [ "$ORDER_CHECK_ONLY" = "1" ]; then
    if ! read_live_revision; then
        if [ "${ALLOW_REVISION_REGRESS:-0}" = "1" ]; then
            echo "  ⚠ Ordering check could not read the live revision; continuing (ALLOW_REVISION_REGRESS=1)." >&2
            exit 0
        fi
        echo "  ⚠ Ordering check could not read the live revision, so it cannot tell whether publishing HEAD would roll the dashboard back." >&2
        exit 3
    fi
    revision_guard "$LIVE_REVISION" "Ordering check" || exit 1
    exit 0
fi

# Fail fast: a push the ordering guard would refuse is refused before the
# refresh rewrites ~25 stores. The authoritative check runs again right before
# the POST; a read failure here is left to that check.
if [ -z "$PAYLOAD_OUT" ] && read_live_revision; then
    revision_guard "$LIVE_REVISION" "Ordering pre-check" || exit 1
fi

if [ -n "$PAYLOAD_OUT" ]; then
    echo "-> Building dashboard payload only (DASHBOARD_PAYLOAD_OUT); nothing will be sent."
else
    echo "-> Syncing to dashboard..."
fi

# Build the tree unless SKIP_BUILD is set (post-commit hook, close-out paths)
# or this is payload-only mode, which never runs Lean. The published
# build_status is NOT this result and NOT a BUILD_STATUS environment variable
# (s920 P3): scripts/_build_status.py derives it from the evidence
# lake-build.sh leaves on disk, so no caller can assert a status.
if [ -z "${SKIP_BUILD:-}" ] && [ -z "$PAYLOAD_OUT" ]; then
    LAKE_RC=0
    bash scripts/lake-build.sh 9>&- || LAKE_RC=$?
    case "$LAKE_RC" in
        0)  echo "  Build: clean" ;;
        75) echo "  Build: not run (lake-build lock timeout, exit 75; nothing built). The build pill shows what the disk evidence supports, usually unknown." ;;
        *)  echo "  Build: failed (exit $LAKE_RC)" ;;
    esac
fi

GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

# Build payload to temp file to avoid shell quoting issues with large JSON
PAYLOAD_FILE=$(umask 077 && mktemp /tmp/physproof-sync-XXXXXX)
CLEANUP_FILES="$PAYLOAD_FILE"
trap 'rm -f $CLEANUP_FILES' EXIT

# Provenance of this publish (P5/P6): nonce, revisions, refresh window and the
# input fingerprint, written by the payload builder for the post-200 record.
PUBLISH_META_FILE=$(umask 077 && mktemp /tmp/physproof-publish-XXXXXX)
CLEANUP_FILES="$CLEANUP_FILES $PUBLISH_META_FILE"

_utc_now() {
    python3 -c 'import datetime; print(datetime.datetime.now(datetime.timezone.utc).isoformat())'
}

# Deployment invokes this same helper before constructing the atlas snapshot.
# The helper also regenerates heartbeats.json from heartbeats.md (s920 design
# §1.4 step 24, moved out of this script and made fail-closed there).
UNIVERSE_FILE=$(umask 077 && mktemp /tmp/physproof-universe-XXXXXX)
CLEANUP_FILES="$CLEANUP_FILES $UNIVERSE_FILE"
REFRESH_STARTED_AT=$(_utc_now)
# Refresh by default. The --if-needed receipt digest is still incomplete after
# 0ad96ea57 (review 2026-11-13): .unused-hypothesis-report.json,
# .mathlib-contributions.json and dashboard/src/html/papers.js are outside it,
# the produced stores are checked for existence only, and the digest is taken
# after the generators run. A receipt hit could therefore ship stale metrics.
# Opt in with METRICS_REFRESH_IF_NEEDED=1 until those are closed.
REFRESH_HELPER_FLAG="--force-refresh"
if [ "${METRICS_REFRESH_IF_NEEDED:-0}" = "1" ] && [ "${FORCE_METRICS_REFRESH:-0}" != "1" ]; then
    REFRESH_HELPER_FLAG="--if-needed"
fi
bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE" "$REFRESH_HELPER_FLAG" 9>&-
REFRESH_FINISHED_AT=$(_utc_now)
export UNIVERSE_FILE REFRESH_STARTED_AT REFRESH_FINISHED_AT

# Detect, do not repair: if heartbeats.md is newer than heartbeats.json after
# an unconditional refresh, the helper did not regenerate it and the heartbeats
# pill ships behind its source. (Under --if-needed, a receipt hit verifies byte
# SHA-256 rather than mtime.)
if [ -f heartbeats.md ] && [ ! -f heartbeats.json ]; then
    echo "  ⚠⚠ heartbeats.json is missing after the refresh: the helper did not regenerate it (expected refresh-dashboard-metrics.sh to run extract-heartbeats.py)." >&2
elif [ "$REFRESH_HELPER_FLAG" = "--force-refresh" ] && [ -f heartbeats.md ] && [ heartbeats.md -nt heartbeats.json ]; then
    echo "  ⚠⚠ heartbeats.json is older than heartbeats.md after the refresh: the helper did not regenerate it (expected refresh-dashboard-metrics.sh to run extract-heartbeats.py)." >&2
fi

export PAYLOAD_FILE GIT_HASH PUBLISH_META_FILE
python3 9>&- <<'PYSCRIPT'
import json, sys, os, subprocess, re
from datetime import datetime, timezone

sorry_db = {'stats': {}, 'sorrys': []}
if os.path.isfile('.sorry-db'):
    with open('.sorry-db') as f:
        sorry_db = json.load(f)

# Fail CLOSED on an empty/degenerate sorry_db (s873 incident): a push that ran
# while the session loop's sorry-scan was mid-rewrite shipped {} and blanked
# the live dashboard (0/0 proved, empty wall) for several minutes, with the
# poisoned copy then held per-colo by the CDN. An empty DB here is never a
# legitimate project state — 856 rows is the working size — so refuse to ship
# rather than overwrite good production data with nothing.
if not sorry_db.get('sorrys') or not (sorry_db.get('stats') or {}).get('done'):
    print('  ERROR: .sorry-db is empty or degenerate '
          f"(rows={len(sorry_db.get('sorrys') or [])}, "
          f"stats.done={(sorry_db.get('stats') or {}).get('done')}). "
          'Refusing to sync — a concurrent sorry-scan may be rewriting it; retry in a moment.',
          file=sys.stderr)
    sys.exit(1)

# Inject the live session number into sorry_db so the client's Recency color
# mode has a real "now" reference. It used to fall back to a hardcoded 253,
# which (with the real session now in the 600s) clamped every node's age to 0
# and painted the whole graph bright-green. The /api/sync whitelist round-trips
# sorry_db verbatim, so nesting the field here is the reliable channel — a
# top-level payload key would be silently dropped by the worker.
try:
    with open('.session-number') as _snf:
        sorry_db['session'] = int(_snf.read().strip())
except Exception:
    pass

# Validation-physics derivation campaign (DIRECTIVES.md s676): count the
# validation node-bounds upgraded from ASSERTED to DERIVED — the
# `*_matches_derived` cross-reference theorems, each wiring one node's
# theoretical bound to a first-principles derived quantity (a witness-depth
# upgrade, docs/WITNESS-DEPTH.md). Nested in sorry_db so it round-trips the
# /api/sync whitelist verbatim (same reliable channel as `session` above — a
# top-level payload key would be silently dropped). Self-updating: every future
# pass that adds a `*_matches_derived` theorem ticks the header chip up, with no
# dashboard edit. Computed live from source, never hand-entered.
try:
    import glob as _dg, re as _dre
    # \w* suffix keeps precision-suffixed family members (e.g.
    # lloyd_literal_matches_derived_4digit) in the count — the old \b-anchored
    # pattern silently dropped 4 genuine derivations.
    _drx = _dre.compile(r'^\s*theorem\s+(\w*_matches_derived\w*)\b')
    _ditems = []
    _dfiles_total = 0
    for _df in sorted(_dg.glob('PhysProof/Validation/**/*.lean', recursive=True)):
        _dfiles_total += 1
        try:
            with open(_df) as _dfh:
                for _dl in _dfh:
                    _dm = _drx.match(_dl)
                    if _dm:
                        _ditems.append({'thm': _dm.group(1), 'file': _df[len('PhysProof/'):]})
        except Exception:
            pass
    # files_with/files_total power the derived pill's micro-meter and the
    # modal's campaign waffle map; ship the full _ditems list (no [:200] cap)
    # so the modal's waffle map, per-domain reach bars, and per-file ledger
    # see every *_matches_derived theorem across all 138 validation files.
    _dfiles_with = len(set(_it['file'] for _it in _ditems))
    _dwave_w_rx = _dre.compile(r'_w\d+_')
    _dwave_s_rx = _dre.compile(r'_s\d+_')
    _dwave_w_count = sum(1 for _it in _ditems if _dwave_w_rx.search(_it['thm']))
    _dwave_s_count = sum(
        1 for _it in _ditems
        if not _dwave_w_rx.search(_it['thm']) and _dwave_s_rx.search(_it['thm'])
    )
    _dwave_count = _dwave_w_count + _dwave_s_count
    _dcore_count = len(_ditems) - _dwave_count
    sorry_db['derived_bounds'] = {
        'count': len(_ditems), 'items': _ditems,
        'files_with': _dfiles_with, 'files_total': _dfiles_total,
        'core_count': _dcore_count, 'wave_w_count': _dwave_w_count,
        'wave_s_count': _dwave_s_count, 'wave_count': _dwave_count,
    }
except Exception:
    pass

audit_db = {}
if os.path.isfile('.audit-db'):
    with open('.audit-db') as f:
        audit_db = json.load(f)

# ── Enrich audit_db with automated check findings ──
# Run 3 automated audits (--json) and merge into audit_db.
# This makes the dashboard integrity score reflect REAL automated findings,
# not just manually-placed @audit tags.

auto_checks = {
    'struct_fields': ['python3', 'scripts/structure-field-audit.py', '--json'],
    'tautologies': ['python3', 'scripts/tautology-audit.py', '--json'],
    'instance_sorrys': ['python3', 'scripts/instance-sorry-audit.py', '--json'],
}

auto_findings = {}
for check_name, cmd in auto_checks.items():
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
        auto_findings[check_name] = json.loads(result.stdout)
    except:
        auto_findings[check_name] = {}

# Build per-file automated finding lists for the dashboard
auto_findings_list = []  # flat list of {file, severity, type, reason, line}
per_file_scores = {}     # file -> {proof_integrity, axiom_health, struct_fields, tainted, false_done}

# Structure field findings → per-file
sf = auto_findings.get('struct_fields', {})
for f in sf.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'true-placeholder-field',
        'reason': f.get('struct_name', '') + '.' + f.get('field_name', '') + ': ' + f.get('field_text', ''),
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['struct_fields'] += 1
    per_file_scores[fkey]['tainted'] = True

# Tautology findings → per-file
taut = auto_findings.get('tautologies', {})
for f in taut.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'tautology-' + f.get('pattern', ''),
        'reason': f.get('decl_name', '') + ': ' + f.get('detail', ''),
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['tautologies'] += 1

for fd in taut.get('false_done', []):
    fkey = fd.get('file', '')
    if fkey in per_file_scores:
        per_file_scores[fkey]['false_done'] += 1
        per_file_scores[fkey]['tainted'] = True

# Instance sorry findings → per-file
inst = auto_findings.get('instance_sorrys', {})
for f in inst.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'instance-sorry',
        'reason': f.get('instance_name', '') + ' [' + f.get('typeclass', '') + '] — ' + str(f.get('sorry_count', 0)) + ' sorry fields',
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['instance_sorrys'] += 1
    per_file_scores[fkey]['instance_sorry_fields'] += f.get('sorry_count', 0)
    per_file_scores[fkey]['tainted'] = True

# Merge auto_findings_list into audit_db.findings
if 'findings' not in audit_db:
    audit_db['findings'] = []
audit_db['findings'].extend(auto_findings_list)

# Merge per_file_scores into audit_db.nodes (for dashboard integrity display)
if 'nodes' not in audit_db:
    audit_db['nodes'] = []
existing_nodes = {n.get('id', ''): n for n in audit_db['nodes']}

# Map file paths to sorry-db node IDs
file_to_node_id = {}
for node in sorry_db.get('nodes', []):
    if isinstance(node, dict) and node.get('file'):
        file_to_node_id[node['file']] = node.get('id', '')

for fpath, scores in per_file_scores.items():
    node_id = file_to_node_id.get(fpath, '')
    if not node_id:
        continue
    if node_id in existing_nodes:
        existing_nodes[node_id].update({
            'struct_fields': scores['struct_fields'],
            'tautologies': scores['tautologies'],
            'instance_sorrys': scores['instance_sorrys'],
            'instance_sorry_fields': scores['instance_sorry_fields'],
            'false_done': scores['false_done'],
            'tainted': scores['tainted'],
        })
    else:
        audit_db['nodes'].append({
            'id': node_id,
            'struct_fields': scores['struct_fields'],
            'tautologies': scores['tautologies'],
            'instance_sorrys': scores['instance_sorrys'],
            'instance_sorry_fields': scores['instance_sorry_fields'],
            'false_done': scores['false_done'],
            'tainted': scores['tainted'],
        })

# Compute split integrity scores per node:
#   proof_integrity: penalized by tautologies + false-done + struct_fields
#   axiom_health: penalized by instance sorrys (sorry'd fields)
for node in audit_db['nodes']:
    nid = node.get('id', '')
    # Get total declarations from sorry-db for this node
    total_decls = 0
    for sn in sorry_db.get('nodes', []):
        if isinstance(sn, dict) and sn.get('id') == nid:
            total_decls = sn.get('sorry_count', 0)
            # Rough: use sorry_count as proxy; real count is from audit-scan
            # Use a higher estimate to avoid division issues
            total_decls = max(total_decls, 10)
            break
    total_decls = max(total_decls, 1)

    WEIGHTS = {'critical': 10, 'high': 5, 'medium': 2, 'low': 0.5}
    # Proof integrity: struct_fields + tautologies penalize
    proof_penalty = node.get('struct_fields', 0) * 10 + node.get('tautologies', 0) * 5 + node.get('false_done', 0) * 10
    node['proof_integrity'] = max(0, round(100 * (1 - proof_penalty / max(total_decls, 1))))

    # Axiom health: instance sorrys penalize
    axiom_penalty = node.get('instance_sorry_fields', 0) * 5
    node['axiom_health'] = max(0, round(100 * (1 - axiom_penalty / max(total_decls, 1))))

    # Combined integrity (weighted: 60% proof, 40% axiom — or just min if either is bad)
    if 'integrity' not in node:
        p = node.get('proof_integrity', 100)
        a = node.get('axiom_health', 100)
        node['integrity'] = min(p, a) if min(p, a) < 50 else round(0.6 * p + 0.4 * a)

# Add auto check summary stats
import subprocess
weak_axiom_count = 0
try:
    # The bracket MUST be escaped: an unescaped '@[nolint...' is an invalid
    # pattern ("Unmatched ["), grep exits 2 with empty stdout, and the
    # detector silently reported 0 weak axioms forever. Exit 2 (error) is
    # loud now; exit 1 just means zero matches. Anchored to line start so a
    # prose mention of the syntax (Linter.lean's docstring) doesn't count as
    # a real suppression.
    result = subprocess.run(
        ['grep', '-rcE', r'^[[:space:]]*@\[nolint.*barePropField',
         'PhysProof/', '--include=*.lean'],
        capture_output=True, text=True)
    if result.returncode > 1:
        print(f"  WARNING: weak_axioms grep failed (rc={result.returncode}): "
              f"{result.stderr.strip()[:200]}", file=sys.stderr)
    weak_axiom_count = sum(int(l.split(':')[1]) for l in result.stdout.strip().split('\n') if ':' in l and not l.endswith(':0'))
except Exception as e:
    print(f"  WARNING: weak_axioms check failed: {e}", file=sys.stderr)

audit_db['auto_checks'] = {
    'struct_fields': sf.get('total', 0),
    'tautologies': taut.get('total', 0),
    'false_done': len(taut.get('false_done', [])),
    'instance_sorrys': inst.get('total_instances', 0),
    'instance_sorry_fields': inst.get('total_sorry_fields', 0),
    'tainted_files': sum(1 for s in per_file_scores.values() if s.get('tainted')),
    'weak_axioms': weak_axiom_count,
}

claude_md = ''
if os.path.isfile('CLAUDE.md'):
    with open('CLAUDE.md') as f:
        claude_md = f.read()[:130000]

# Claude.Nature.md — Claude's self-authored nature doc with hourly heartbeats.
# Shared metadata computation in scripts/_nature_meta.py — both this script
# and scripts/sync-nature.sh consume it.  (The two scripts carried copies of
# the ~100-line logic and drifted; the shared module is the fix.)
sys.path.insert(0, 'scripts')
try:
    from _nature_meta import compute_meta as _compute_nature_meta
except Exception as _e:
    _compute_nature_meta = None
    print(f"[warn] _nature_meta not importable: {_e}", file=sys.stderr)

claude_nature = ''
claude_nature_meta = {
    'updated_at': '',
    'added_lines': 0,
    'removed_lines': 0,
    'added_sections': [],
    'removed_sections': [],
    'changed_sections': [],
    'is_new': False,
    'mtime_iso': '',
}
if _compute_nature_meta is not None and os.path.isfile('Claude.Nature.md'):
    _nm = _compute_nature_meta('Claude.Nature.md')
    claude_nature = _nm['content']
    claude_nature_meta = _nm['meta']

readme = ''
if os.path.isfile('README.md'):
    # The reference docs' cut. At 50,000 the live README ended mid-table
    # (README.md was 67,837 characters on 2026-10-31);
    # tests/push-dashboard-doc-cuts.py checks every tracked doc against its cut.
    with open('README.md') as f:
        readme = f.read()[:100000]

# Reference docs for modal popups on dashboard. DASHBOARD-GUIDE.md reached
# 99,988 characters of the old 100,000 cut on 2026-10-31; the cut guards the
# sync payload, not the docs' length, and the doc-cut test fails before any
# doc outgrows it.
docs_payload = {}
for doc_name in ['ARCHITECTURE', 'SESSION-PROTOCOL', 'BRIEFING-SYSTEM', 'PARALLEL-SESSIONS', 'AUDIT-PROTOCOL', 'DASHBOARD-GUIDE', 'GOTCHAS', 'FRONTIER-RESEARCH']:
    doc_path = os.path.join('docs', doc_name + '.md')
    if os.path.isfile(doc_path):
        with open(doc_path) as f:
            docs_payload[doc_name] = f.read()[:150000]

def _read_milestone(name):
    """Read milestone essay. Prefer docs/milestones/ (current location);
    fall back to repo root for backwards compatibility with older checkouts."""
    for path in (os.path.join('docs', 'milestones', name), name):
        if os.path.isfile(path):
            with open(path) as f:
                return f.read()
    return ''

fun100      = _read_milestone('FUN-100-DONE.md')
crazy200    = _read_milestone('CRAZY-200-DONE.md')
curious300  = _read_milestone('CURIOUS-300-DONE.md')
deep400     = _read_milestone('DEEP-400-DONE.md')
honest500   = _read_milestone('HONEST-500-DONE.md')
patient600  = _read_milestone('PATIENT-600-DONE.md')
lucid700    = _read_milestone('LUCID-700-DONE.md')
building800 = _read_milestone('BUILDING-800-DONE.md')

statement_audit = ''
if os.path.isfile('JOURNAL/statement-audit-147.md'):
    with open('JOURNAL/statement-audit-147.md') as f:
        statement_audit = f.read()

formalization_telescope = ''
if os.path.isfile('JOURNAL/formalization-telescope.md'):
    with open('JOURNAL/formalization-telescope.md') as f:
        formalization_telescope = f.read()

references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)

narratives = {}
if os.path.isfile('.narratives-db'):
    with open('.narratives-db') as f:
        narratives = json.load(f)

# Extract Mathlib imports per Lean source file
import glob as _glob, re as _re
mathlib_imports = {}
for lf in _glob.glob('PhysProof/**/*.lean', recursive=True):
    file_imports = []
    try:
        with open(lf) as _f:
            in_block = False
            past_imports = False
            for line in _f:
                stripped = line.strip()
                if in_block:
                    if '-/' in stripped:
                        in_block = False
                    continue
                if stripped.startswith('/-'):
                    if '-/' not in stripped[2:]:
                        in_block = True
                    continue
                if stripped.startswith('--') or stripped == '':
                    continue
                if stripped.startswith('import '):
                    if stripped.startswith('import Mathlib'):
                        mod = stripped.split('import ', 1)[1].strip()
                        if mod == 'Mathlib':
                            file_imports.append('Mathlib (nuclear)')
                        elif mod != 'Mathlib.Util.AssertNoSorry':
                            file_imports.append(mod)
                    continue
                break
    except:
        pass
    if file_imports:
        rel = lf[len('PhysProof/'):]
        mathlib_imports[rel] = file_imports

# Heartbeats (session 575): structured Claude.Nature.md heartbeat reflections,
# now their own source (heartbeats.md → heartbeats.json). Folded into the sync
# payload so the dashboard HEARTBEATS frame + Nature view render from KV.
heartbeats = None
if os.path.isfile('heartbeats.json'):
    with open('heartbeats.json') as f:
        heartbeats = json.load(f)

# ── Intelligence data: 7 analysis stores for decision-support in the inspect panel ──
intelligence = {}

# Priority ranking — composite score + component breakdown per sorry
if os.path.isfile('.priority-ranking.json'):
    with open('.priority-ranking.json') as f:
        pr = json.load(f)
    intelligence['priority'] = {t['name']: t for t in pr.get('targets', [])}
    intelligence['priority_meta'] = {
        'total_scored': pr.get('total_scored', 0),
        'frontier_count': pr.get('frontier_count', 0),
        'generated': pr.get('generated', ''),
    }

# Triage report — verdict + findings per sorry
if os.path.isfile('.triage-report.json'):
    with open('.triage-report.json') as f:
        tr = json.load(f)
    intelligence['triage'] = {r['name']: r for r in tr.get('results', [])}
    intelligence['triage_verdicts'] = tr.get('verdicts', {})

# Sketch DB — proof progress per sorry
if os.path.isfile('.sketch-db.json'):
    with open('.sketch-db.json') as f:
        sk = json.load(f)
    intelligence['sketches'] = {s['target']: s for s in sk.get('sketches', [])}
    intelligence['sketch_stats'] = {
        'total': sk.get('total_sketches', 0),
        'near_complete': sk.get('near_complete', 0),
        'avg_progress': sk.get('avg_progress', 0),
    }

# Strategy index — effectiveness + per-module recommendations (trim journal_insights + raw strategies)
if os.path.isfile('.strategy-index.json'):
    with open('.strategy-index.json') as f:
        si = json.load(f)
    intelligence['strategies'] = {
        'effectiveness': si.get('effectiveness', []),
        'by_module': si.get('by_module', {}),
        'curated_patterns': si.get('curated_patterns', []),
        'stats': si.get('stats', {}),
    }

# s873 (MORE-audit H): lessons index — the durable store /lessons was always
# meant to read. journal_insights holds every "What worked" / "Formalization
# insights" / "Proof patterns discovered" section of every session journal
# (~4,900 entries); the live-event window the page reads instead decays in
# ~2 days. Ships as its OWN KV key (payload field lessons_index -> KV
# "lessons-index", served at /api/lessons) — deliberately NOT inside
# `intelligence`, which every intel-consuming view fetches whole.
lessons_index = None
try:
    _ji = si.get('journal_insights', []) if os.path.isfile('.strategy-index.json') else []
    _keep = {'What worked', 'Formalization insights', 'Proof patterns discovered'}
    _li = []
    for _e in _ji:
        if _e.get('heading') not in _keep:
            continue
        _li.append({
            'session': _e.get('session'),
            'heading': _e.get('heading'),
            'description': (_e.get('description') or '')[:400],
            'sorry_refs': _e.get('sorry_refs', [])[:6],
        })
    if _li:
        lessons_index = {'generated': datetime.now().isoformat(), 'count': len(_li), 'entries': _li}
        print(f"  lessons index: {len(_li)} journal insights")
except Exception as _le:
    print(f"  WARNING: lessons index build failed: {_le}", file=sys.stderr)

# s873 (MORE-audit H): empirical-slack discrimination profile — how many
# decades of room each validation claim had before it would have failed.
# Powers the /falsifiers risk board (distance-from-death per claim). Trimmed
# to the fields the board needs; ships inside intelligence (~150 KB).
if os.path.isfile('.empirical-slack-report.json'):
    try:
        with open('.empirical-slack-report.json') as f:
            _es = json.load(f)
        _SLACK_FIELDS = ('name', 'file', 'line', 'site_kind', 'klass',
                         'approach_margin', 'slack_decades', 'binding_side',
                         'measurement', 'measurement_value',
                         'measurement_uncertainty', 'bound_raw', 'contained',
                         'negated', 'hypothesis')
        _rows = []
        for _c in _es.get('claims', []):
            if _c.get('suppressed'):
                continue
            _rows.append({k: _c.get(k) for k in _SLACK_FIELDS if _c.get(k) is not None})
        intelligence['empirical_slack'] = {
            'generated': _es.get('generated'),
            'stats': _es.get('stats', {}),
            'profile': (_es.get('profile') or {}).get('counts', {}),
            'claims': _rows,
        }
        print(f"  empirical slack: {len(_rows)} claims shipped")
    except (OSError, json.JSONDecodeError) as _ee:
        print(f"  WARNING: empirical-slack ship failed: {_ee}", file=sys.stderr)

# Axiom stratification — trust levels per node
if os.path.isfile('.axiom-stratification.json'):
    with open('.axiom-stratification.json') as f:
        ax = json.load(f)
    intelligence['trust'] = {s['node_id']: s for s in ax.get('trust_scores', [])}
    intelligence['axioms'] = ax.get('axioms', [])
    # Ship the stats block too (s724 axiom-ledger redesign): the node-trust
    # distribution (nodes_total / nodes_at_level_0_1 / nodes_at_level_3_plus)
    # powers the modal's blast-radius panel. ~120 B.
    intelligence['axiom_stats'] = ax.get('stats', {})
    intelligence['trust_stats'] = ax.get('stats', {})
    # s849: attach real kernel-closure carriers as `dependents` so the
    # /axiom-simulator dependents panel renders. It reads a.dependents ||
    # a.unblocks || a.affects, and .axiom-stratification.json entries carry
    # none of those keys — the panel had shown "No tracked dependents" for
    # every axiom in production since it shipped. Source:
    # .axiom-closure-census.json (scripts/axiom-closure-census.py, a
    # Lean.collectAxioms sweep). Match a stratification axiom (short name,
    # possibly private) to census keys (fully-qualified, possibly mangled
    # `_private.<Module>.0.PhysProof.<name>`) by exact suffix; ambiguity → the
    # candidate whose mangled module matches the axiom's file, else the
    # union is NOT taken — we ship nothing rather than a wrong list.
    if os.path.isfile('.axiom-closure-census.json'):
        try:
            with open('.axiom-closure-census.json') as f:
                census = json.load(f)
            _census_current = True
            _census_status = 'current'
            _census_reasons = []
            try:
                import importlib.util
                _cs_spec = importlib.util.spec_from_file_location(
                    '_push_census_status', os.path.join('scripts', 'axiom-closure-census.py'))
                _cs_mod = importlib.util.module_from_spec(_cs_spec)
                _cs_spec.loader.exec_module(_cs_mod)
                if hasattr(_cs_mod, 'census_status') and (
                        census.get('query_scope') == 'declaring-module-v2-all-constants'
                        or 'binding' in census or 'binding_sha256' in census):
                    _cs_res = _cs_mod.census_status(census, root='.')
                    _census_current = bool(_cs_res.get('current'))
                    _census_status = _cs_res.get('status') or ('current' if _census_current else 'unverified')
                    _census_reasons = list(_cs_res.get('reasons') or [])
                elif hasattr(_cs_mod, 'cache_usable'):
                    _census_current = bool(_cs_mod.cache_usable(census, _cs_mod.lean_max_mtime()))
                    _census_status = 'current' if _census_current else 'unverified'
                    if not _census_current:
                        _census_reasons = ['census mtime is stale relative to current source/olean tree']
            except Exception as _cs_err:
                _census_current = False
                _census_status = 'unverified'
                _census_reasons = [str(_cs_err)]
            carriers = census.get('carriers', {}) if _census_current else {}
            attached = 0
            for a in intelligence['axioms']:
                a['dependents_census_current'] = _census_current
                a['dependents_census_status'] = _census_status
                if not _census_current:
                    continue
                nm = a.get('name', '')
                # full stratification name as a dot-bounded suffix of the
                # census key (names like `Foo.placeholder` need both parts)
                cands = [c for c in carriers if c == nm or c.endswith('.' + nm)]
                if len(cands) > 1:
                    mod = (a.get('file') or '').replace('/', '.').replace('.lean', '')
                    cands = [c for c in cands if mod and mod in c] or cands
                if len(cands) == 1:
                    deps = carriers.get(cands[0], [])
                    # user-facing names, deduped, capped for payload size
                    seen, out = set(), []
                    _aux = re.compile(r'\.(eq_\d+|match_\d+|proof_\d+|eq_def|'
                                      r'noConfusion|noConfusionType|rec|recOn|'
                                      r'casesOn|below|brecOn|binductionOn|inj|'
                                      r'injEq|sizeOf_spec|ctorIdx|toCtorIdx)$')
                    for d in deps:
                        u = d
                        if u.startswith('_private.'):
                            # _private.<Module>.0.PhysProof.foo → PhysProof.foo
                            parts = u.split('.0.', 1)
                            u = parts[1] if len(parts) == 2 else u
                        # drop compiler-generated auxiliaries (eq_n, casesOn,
                        # …) — the panel is a triage list of theorems/defs,
                        # the raw census keeps every carrier
                        if _aux.search(u):
                            continue
                        if u not in seen:
                            seen.add(u); out.append(u)
                    a['dependents'] = out[:400]
                    a['dependents_total'] = len(out)
                    a['dependents_source'] = 'collectAxioms'
                    attached += 1
            # s849: also ship the axiom → experiments matrix (~70 KB) that
            # axiom-dependency-matrix.py has produced since s213 but nothing
            # ever pushed. The simulator can then show, per axiom, both the
            # theorems above it (collectAxioms) and the experiments that would
            # break if it were wrong (make axiom-matrix).
            if os.path.isfile('.axiom-dependency-matrix.json'):
                try:
                    with open('.axiom-dependency-matrix.json') as f2:
                        adm = json.load(f2)
                    intelligence['axiom_matrix'] = {
                        'generated': adm.get('generated'),
                        'stats': adm.get('stats', {}),
                        'axioms': adm.get('axioms', []),
                    }
                except (OSError, json.JSONDecodeError):
                    pass
            intelligence['axiom_carriers_meta'] = {
                'generated': census.get('generated'),
                'scanned': census.get('scanned'),
                'query_scope': census.get('query_scope'),
                'scanned_scope': ('all compiled module constants including private and generated internal constants'
                                  if census.get('query_scope') == 'declaring-module-v2-all-constants'
                                  else 'authored module constants'),
                'impure_count': census.get('impure_count'),
                'census_current': _census_current,
                'census_status': _census_status,
                'census_reasons': _census_reasons,
                'source_to_artifact_correspondence': 'not-established-by-census',
                'attached': attached,
            }
        except (OSError, json.JSONDecodeError, KeyError):
            pass

    # s873 (MORE-audit F): join per-axiom retirement plans / justifications out
    # of the two MathLibDebt.lean registries. The simulator's lede has promised
    # "paired with a retirement plan" since it shipped, and its render slots for
    # retirement_plan/justification existed — but no pipeline ever populated
    # them (0 of 158 shipped axioms carried either). The registries hold the
    # plans as comment blocks after each quoted identifier; identifiers match
    # stratification names exactly (58/58 at introduction). Exact-name join
    # only — ship nothing rather than a wrong plan.
    try:
        _ml_src = ''
        if os.path.isfile('PhysProof/Axioms/MathLibDebt.lean'):
            with open('PhysProof/Axioms/MathLibDebt.lean') as _mf:
                _ml_src = _mf.read()
        def _reg_body(_name):
            _m = re.search(r'def ' + _name + r' : List String :=\s*\n', _ml_src)
            if not _m:
                return ''
            # Line-based walk, counting brackets only OUTSIDE `--` comments:
            # the registry's comment prose contains unbalanced brackets
            # (arXiv refs, interval notation), and a char-level walk ran off
            # the end of the file on mathlibDebtItems — which is why the
            # first shipped join carried 0 retirement plans.
            _out, _depth, _started = [], 0, False
            for _ln in _ml_src[_m.end():].split('\n'):
                _code = _ln.split('--', 1)[0]
                for _ch in _code:
                    if _ch == '[':
                        _depth += 1; _started = True
                    elif _ch == ']':
                        _depth -= 1
                _out.append(_ln)
                if _started and _depth <= 0:
                    break
            return '\n'.join(_out)
        _plans = {}
        for _reg in ('mathlibDebtItems', 'frontierResearchItems'):
            _body = _reg_body(_reg)
            _parts = re.split(r'"([A-Za-z0-9_.\']+)"', _body)
            for _k in range(1, len(_parts) - 1, 2):
                _nm2, _tail = _parts[_k], _parts[_k + 1]
                _com = [re.sub(r'^--\s?', '', _l.strip())
                        for _l in _tail.split('\n') if _l.strip().startswith('--')]
                _text = re.sub(r'\s+', ' ', ' '.join(_com)).strip()
                _mm = re.search(r'retirement plan:?\s*(.*)', _text, re.I)
                if _mm and _mm.group(1).strip():
                    _text = _mm.group(1).strip()
                _text = _text[:700]
                if _text and _nm2 not in _plans:
                    _plans[_nm2] = (_reg, _text)
        _joined = 0
        for a in intelligence['axioms']:
            _hit = _plans.get(a.get('name', ''))
            if not _hit:
                continue
            # Debt-queue entries carry a build plan; frontier entries carry the
            # citation for why the physics is deliberately deferred.
            if _hit[0] == 'mathlibDebtItems':
                a['retirement_plan'] = _hit[1]
            else:
                a['justification'] = _hit[1]
            a['plan_source'] = 'MathLibDebt.lean'
            _joined += 1
        print(f"  axiom retirement plans joined: {_joined}/{len(_plans)} registry entries")
    except Exception as _pe:
        print(f"  WARNING: retirement-plan join failed: {_pe}", file=sys.stderr)

# Conditional form report — tautological/conditional theorems
if os.path.isfile('.conditional-form-report.json'):
    with open('.conditional-form-report.json') as f:
        cf = json.load(f)
    cond_items = cf.get('conditional_form', []) + cf.get('tautological', [])
    intelligence['conditional'] = {r['name']: r for r in cond_items}
    intelligence['conditional_stats'] = cf.get('stats', {})
    intelligence['done_adjustment'] = cf.get('done_count_adjustment', 0)

# Proof-kind summary — honest breakdown of done count (session 247)
if os.path.isfile('.proof-kind-summary.json'):
    with open('.proof-kind-summary.json') as f:
        pkind = json.load(f)
    intelligence['proof_kind'] = {
        'counts': pkind.get('counts', {}),
        'proof_form_counts': pkind.get('proof_form_counts', pkind.get('counts', {})),
        'proof_form_headline_done': pkind.get('proof_form_headline_done', pkind.get('headline_done')),
        'silent_findings': pkind.get('silent_findings', {}),
        'honest_genuine_count': pkind.get('honest_genuine_count'),
        'headline_done': pkind.get('headline_done'),
        'confirmed_headline_done': pkind.get('confirmed_headline_done'),
        'confirmed_genuine_count': pkind.get('confirmed_genuine_count'),
        'evidence_status': pkind.get('evidence_status'),
        'counts_complete': pkind.get('counts_complete'),
        'census_current': pkind.get('census_current'),
        'census_generated': pkind.get('census_generated'),
        'census_reasons': pkind.get('census_reasons', []),
        'unverified_done_count': pkind.get('unverified_done_count'),
        'incomplete_done_count': pkind.get('incomplete_done_count'),
        'census_impure_genuine_count': pkind.get('census_impure_genuine_count'),
        'headline_done_scope': pkind.get('headline_done_scope'),
        'confirmed_headline_done_scope': pkind.get('confirmed_headline_done_scope'),
        'honest_genuine_count_scope': pkind.get('honest_genuine_count_scope'),
        'confirmed_genuine_count_scope': pkind.get('confirmed_genuine_count_scope'),
        'kernel_certification': pkind.get('kernel_certification'),
        'source_to_artifact_correspondence': pkind.get('source_to_artifact_correspondence'),
        'total_declarations': pkind.get('total_declarations'),
        'methodology': pkind.get('methodology', {}),
    }

# Axiom-discharge report — theorems whose body is an axiom invocation (session 247)
if os.path.isfile('.axiom-discharge-report.json'):
    with open('.axiom-discharge-report.json') as f:
        ad = json.load(f)
    intelligence['axiom_discharged'] = {r['theorem']: r for r in ad.get('findings', [])}
    intelligence['axiom_discharge_stats'] = {
        'total_findings': ad.get('total_findings', 0),
        'total_axioms': ad.get('total_axioms', 0),
    }

# Exfalso-vacuous report — False→anything proofs (session 247)
if os.path.isfile('.exfalso-vacuous-report.json'):
    with open('.exfalso-vacuous-report.json') as f:
        ef = json.load(f)
    intelligence['exfalso_vacuous'] = {r['name']: r for r in ef.get('findings', [])}
    intelligence['exfalso_stats'] = {
        'total': ef.get('total_findings', 0),
        'high_severity': ef.get('high_severity', 0),
    }

# Unused-hypothesis report — cosmetic binder detection (session 247)
if os.path.isfile('.unused-hypothesis-report.json'):
    with open('.unused-hypothesis-report.json') as f:
        uh = json.load(f)
    intelligence['unused_hypothesis'] = {r['name']: r for r in uh.get('findings', [])}
    intelligence['unused_hypothesis_stats'] = uh.get('stats', {})

# Honesty machinery self-test — adversarial fraud-corpus gate (session 319)
if os.path.isfile('.honesty-self-test.json'):
    with open('.honesty-self-test.json') as f:
        hst = json.load(f)
    intelligence['honesty_self_test'] = {
        'generated': hst.get('generated'),
        'detectors_total': hst.get('detectors_total'),
        'detectors_passed': hst.get('detectors_passed'),
        'detectors_failed': hst.get('detectors_failed'),
        'all_pass': hst.get('all_pass'),
        'cases': hst.get('cases', []),
    }

# Rigor suite — the nine physics-rigor + honesty detectors (session 739).
# Distinct from honesty_self_test: that is a pass/fail gate on the fraud
# corpus, this is the visible rigor backlog. `actionable` (critical + high) is
# the number the pill shows; `total_findings` sums heterogeneous detectors and
# is carried only so the modal can show the per-detector table honestly.
if os.path.isfile('.rigor-suite.json'):
    with open('.rigor-suite.json') as f:
        rs = json.load(f)
    intelligence['rigor_suite'] = {
        'generated': rs.get('generated'),
        'detector_count': rs.get('detector_count'),
        'reports_present': rs.get('reports_present'),
        'by_severity': rs.get('by_severity', {}),
        'total_findings': rs.get('total_findings'),
        'actionable': rs.get('actionable'),
        'families': rs.get('families', {}),
        'selftests_passed': rs.get('selftests_passed'),
        'selftests_total': rs.get('selftests_total'),
        # Per-detector self-test map + the aggregator's own caveat: the modal
        # states "each detector is itself validated" and "total_findings is not
        # a score", and both claims should be sourced from the file rather than
        # retyped in the dashboard (session 740).
        'selftests': rs.get('selftests', {}),
        'caveat': rs.get('caveat'),
        'native_scale_detectors': rs.get('native_scale_detectors', []),
        # Input freshness (2026-09-07). `generated` above says only when the
        # nine detector reports were ADDED UP; the aggregator never re-runs
        # them, so a fresh stamp can sit on a sum of months-old files. This
        # block carries oldest_generated, files_scanned_min against the live
        # tree, and the detectors below that floor, so the pill's own payload
        # discloses its staleness instead of implying currency it does not
        # have. Without it a consumer cannot tell a current 35 from a
        # July 35.
        'inputs': rs.get('inputs', {}),
        'detectors': [
            # `scope` carries each detector's denominator (files scanned,
            # claims parsed) — without it the modal can show findings but not
            # what they were found over.
            {k: d.get(k) for k in ('key', 'label', 'family', 'asks', 'script',
                                   'scale', 'counts', 'total', 'actionable',
                                   'native', 'present', 'scope')}
            for d in rs.get('detectors', [])
        ],
    }

# Witness-depth report — `_unconditional` companion ladder (session 319)
if os.path.isfile('.witness-depth-report.json'):
    with open('.witness-depth-report.json') as f:
        wd = json.load(f)
    intelligence['witness_depth'] = {
        'generated': wd.get('generated'),
        'stats': wd.get('stats', {}),
        'pairs': wd.get('pairs', []),
        'orphan_specified': wd.get('orphan_specified', []),
    }

# Trust-weighted done — per-bucket weighted aggregate (session 319)
if os.path.isfile('.trust-weighted.json'):
    with open('.trust-weighted.json') as f:
        tw = json.load(f)
    intelligence['trust_weighted'] = {
        'generated': tw.get('generated'),
        'raw_headline_done': tw.get('raw_headline_done'),
        'trust_weighted_done': tw.get('trust_weighted_done'),
        'trust_ratio': tw.get('trust_ratio'),
        'per_bucket': tw.get('per_bucket', {}),
        'weights_used': tw.get('weights_used', {}),
        'unknown_axioms_count': tw.get('unknown_axioms_count', 0),
        # s920 R2: whether the kernel-closure census these buckets were
        # classified against measured the current tree. The producer chain
        # (classify-proof-kind -> compute-trust-weighted) records it; None
        # means the producer predates R2, never "current".
        'census_current': tw.get('census_current'),
        'census_generated': tw.get('census_generated'),
        'census_reasons': tw.get('census_reasons', (intelligence.get('proof_kind') or {}).get('census_reasons', [])),
        'evidence_status': tw.get('evidence_status', (intelligence.get('proof_kind') or {}).get('evidence_status')),
        'counts_complete': tw.get('counts_complete', (intelligence.get('proof_kind') or {}).get('counts_complete')),
        'confirmed_headline_done': tw.get('confirmed_headline_done', (intelligence.get('proof_kind') or {}).get('confirmed_headline_done')),
        'confirmed_genuine_count': tw.get('confirmed_genuine_count', (intelligence.get('proof_kind') or {}).get('confirmed_genuine_count')),
    }

# Effort summary — per-target investment verdicts (session 248)
if os.path.isfile('.effort-summary.json'):
    with open('.effort-summary.json') as f:
        eff = json.load(f)
    intelligence['effort'] = {
        'generated_at': eff.get('generated_at'),
        'thresholds': eff.get('thresholds', {}),
        'counts': eff.get('counts', {}),
        'strategy_families': eff.get('strategy_families', []),
        'ladder': eff.get('ladder', []),
        'targets': {t['name']: t for t in eff.get('targets', [])},
    }

# Retrospective — prediction accuracy + session scores
if os.path.isfile('.retrospective.json'):
    with open('.retrospective.json') as f:
        retro = json.load(f)
    intelligence['retrospective'] = {
        'sessions': retro.get('sessions', [])[-30:],
        'target_accuracy': retro.get('target_accuracy', []),
        'difficulty_accuracy': retro.get('difficulty_accuracy', []),
    }

# Emission analytics — cross-session proved/signal trends (session 269 overhaul)
if os.path.isfile('.emission-analytics.json'):
    with open('.emission-analytics.json') as f:
        emi_an = json.load(f)
    intelligence['emission_analytics'] = {
        'trends': emi_an.get('trends', {}),
        'compliance': emi_an.get('compliance', {}),
        'retrospective': emi_an.get('retrospective', {}),
        'recent_sessions': emi_an.get('session_stats', [])[-30:],
    }

# Axiom debt — 128 axioms classified by trust level
if os.path.isfile('.axiom-stratification.json'):
    # Already loaded above into intelligence['axioms']. Compute a tiny
    # summary card for the dashboard without re-reading the 90KB blob.
    from collections import Counter as _Counter
    _lvl = _Counter(a.get('level_name') for a in intelligence.get('axioms', []))
    intelligence['axiom_debt_summary'] = {
        'total': sum(_lvl.values()),
        'by_level': dict(_lvl),
    }

# Experiment benchmark — ~198 experiments across 7 physics domains. Surfaced on the
# stats bar as the merged EMPIRICAL-VALIDATION pill and in the consolidated
# validation modal (Proved-depth, two-column). Ship the stats block AND a COMPACT
# per-row index so the modal can deep-link each experiment to its Lean source
# (source_path), its DOI, and the relevant paper. The trimmed rows carry only the
# display/link fields (~150 B each, ~30 KB total) — the verbose theory_bound prose
# and lean_def stay on disk.
if os.path.isfile('data/experiment-benchmark.json'):
    try:
        with open('data/experiment-benchmark.json') as _ebf:
            _eb = json.load(_ebf)
        _ebStats = _eb.get('stats') or {}
        if _ebStats:
            _EB_ROW_FIELDS = (
                'display_name', 'name', 'source_path', 'source_file', 'domain',
                'pass', 'sorry_free', 'year', 'lab', 'doi', 'unit',
                'value', 'uncertainty', 'theory_bound_name', 'theory_bound',
            )
            _ebRows = []
            for _e in (_eb.get('experiments') or []):
                _row = {_k: _e[_k] for _k in _EB_ROW_FIELDS if _k in _e and _e[_k] not in (None, '')}
                if _row:
                    _ebRows.append(_row)
            intelligence['experiment_benchmark'] = {
                'stats': _ebStats,
                'generated': _eb.get('generated'),
                'experiments': _ebRows,
            }
    except Exception:
        pass

# Module import graph — 218 PhysProof modules, ~430 internal edges (session 308).
# The concrete data side of the paper's §6 promise
# ("... the dependency graph is available as a JSON file served at
#   /api/intelligence"). Source of truth for SheafOfSorries.lean's
# abstract ModuleDAG. Ships as `intelligence.module_graph` — the full
# modules+edges list is already compact (~80KB) and cheaper to ship
# whole than to recompute downstream.
if os.path.isfile('.module-import-graph.json'):
    try:
        with open('.module-import-graph.json') as _mgf:
            _mg = json.load(_mgf)
        intelligence['module_graph'] = {
            'generated': _mg.get('generated'),
            'schema': _mg.get('schema'),
            'stats': _mg.get('stats', {}),
            'modules': _mg.get('modules', []),
            'edges': _mg.get('edges', []),
            'roots': _mg.get('roots', []),
            'leaves': _mg.get('leaves', []),
        }
    except Exception:
        pass

# Transitive contagion heatmap (.contagion-heatmap.json) — real per-node
# downstream-poison structure (poisons / poisoned_by / cascade) from
# scripts/contagion-priority.py. Powers the graph's Contagion overlay with
# genuine transitive edges instead of a shallow 1-hop curated walk. Tiny
# (~11 nodes), ships whole. When the project is clean every cascade is 0, and
# the overlay shows an honest "no active contamination" state.
if os.path.isfile('.contagion-heatmap.json'):
    try:
        with open('.contagion-heatmap.json') as _chf:
            _ch = json.load(_chf)
        intelligence['contagion_heatmap'] = {
            'generated': _ch.get('generated'),
            'nodes': _ch.get('nodes', []),
        }
    except Exception:
        pass

# File confidence — 8-axis honest rating per Lean file (session 438).
# Generated by `reports/file-confidence-YYYYMMDD.md` pipeline; the JSON sibling
# (.file-confidence.json) keys per file path with confidence + axes + justification.
# Surfaced as the inspect-panel Confidence card (renderDetail in shell.js).
if os.path.isfile('.file-confidence.json'):
    try:
        with open('.file-confidence.json') as _fcf:
            _fc = json.load(_fcf)
        intelligence['file_confidence'] = {
            'generated_utc': _fc.get('generated_utc'),
            'session': _fc.get('session'),
            'rubric_version': _fc.get('rubric_version'),
            'stats': _fc.get('stats', {}),
            'files': _fc.get('files', {}),
        }
    except Exception:
        pass

# Honest-count history — a per-session trust-ratio series so the modal can show
# a trend sparkline (session 576). We append the CURRENT snapshot (deduped by
# session number) to .proof-kind-history.jsonl every push, then ship the last
# 400 rows (raised from 60 in the s873 MORE-audit: /honest-history now renders
# this series as its primary chart, and the whole file is ~60 KB — the full
# 811 -> 677 descent is the page's content). This builds history forward; no
# backfill.
try:
    _pk = intelligence.get('proof_kind') or {}
    _tw = intelligence.get('trust_weighted') or {}
    _pkc = _pk.get('counts') or {}
    _sess = 0
    try:
        with open('.session-number') as _snf:
            _sess = int(_snf.read().strip())
    except Exception:
        _sess = 0
    _row = {
        'session': _sess,
        'date': _pk.get('generated') or _tw.get('generated'),
        'raw': _tw.get('raw_headline_done') or _pk.get('headline_done'),
        'trust_weighted': _tw.get('trust_weighted_done'),
        'trust_ratio': _tw.get('trust_ratio'),
        'genuine': _pkc.get('genuine'),
        'specified': _pkc.get('specified'),
        'axiom_discharged': _pkc.get('axiom_discharged'),
        'vacuous': _pkc.get('vacuous'),
    }
    _hist_by_sess = {}
    if os.path.isfile('.proof-kind-history.jsonl'):
        with open('.proof-kind-history.jsonl') as _hf:
            for _ln in _hf:
                _ln = _ln.strip()
                if not _ln:
                    continue
                try:
                    _r = json.loads(_ln)
                    _hist_by_sess[_r.get('session', 0)] = _r
                except Exception:
                    pass
    if _row.get('trust_ratio') is not None:
        _hist_by_sess[_sess] = _row
    # s905 merge: the Mac-seat line's sessions 902-905 are string keys "902m".."905m";
    # a bare sorted() over int+str keys raises TypeError (swallowed below, so the
    # history would silently stop shipping). Order N < "Nm" < N+1.
    def _sess_order(k):
        _s = str(k)
        _n = _s.rstrip('m')
        return (int(_n) if _n.isdigit() else 0, _s != _n)
    _hist = [_hist_by_sess[k] for k in sorted(_hist_by_sess.keys(), key=_sess_order)]
    with open('.proof-kind-history.jsonl', 'w') as _hf:
        for _r in _hist:
            _hf.write(json.dumps(_r) + '\n')
    if 'proof_kind' in intelligence:
        intelligence['proof_kind']['history'] = _hist[-400:]
except Exception:
    pass

# Pillar progress — the 5-pillar campaign spine (.pillar-progress.json). NOTE:
# "SHAPED" means the scaffold / proof-DAG is complete, NOT that the target is
# proven — the dashboard modal must surface that distinction (s581).
if os.path.isfile('.pillar-progress.json'):
    try:
        with open('.pillar-progress.json') as _ppf:
            _pp = json.load(_ppf)
        intelligence['pillars'] = {
            'generated': _pp.get('generated'),
            'pillars': _pp.get('pillars', {}),
        }
    except Exception:
        pass

# Literature index — distinct sources cited across journal Literature sections
# (scripts/extract-literature.py → .literature-index.json). A forgiving aggregate
# ("distinct sources cited in journals"), not a precise bibliography (s581).
if os.path.isfile('.literature-index.json'):
    try:
        with open('.literature-index.json') as _ltf:
            _lt = json.load(_ltf)
        intelligence['literature'] = {
            'generated': _lt.get('generated'),
            'total_distinct': _lt.get('total_distinct', 0),
            'total_citations': _lt.get('total_citations', 0),
            'journals_with_literature': _lt.get('journals_with_literature', 0),
            'journals_parsed': _lt.get('journals_parsed', 0),
            'by_type': _lt.get('by_type', {}),
            'top_sources': _lt.get('top_sources', [])[:25],
            'per_session_counts': _lt.get('per_session_counts', {}),
        }
    except Exception:
        pass

# Heartbeats summary — count + how many carry inline SVG art, for the header pill.
# (`heartbeats` was loaded from heartbeats.json near the top of this script.)
try:
    if heartbeats:
        _hbe = heartbeats.get('entries', []) or []
        _svg_n = sum(1 for _e in _hbe if (_e.get('svg') or '').strip())
        intelligence['heartbeats_summary'] = {
            'count': heartbeats.get('count', len(_hbe)),
            'svg_count': _svg_n,
            'latest_label': heartbeats.get('latest_label'),
            'generated': heartbeats.get('generated'),
        }
except Exception:
    pass

# Plain-language summary (s920 P4): the header pill's mean gloss confidence,
# computed once at publish time so every route and tab shows the same number
# without downloading heartbeats. Same rule and scope as the client fallback
# (client-app.js renderStats "_plgVals" and the plain-lang modal): every
# numeric node PLAIN confidence, a narrative's plain_confidence only where the
# file has no ref gloss (the client's _hasRef test), and every heartbeat plg.
def _plg_number(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool)

def _js_truthy(value):
    # JavaScript truthiness: {} and [] are truthy there, falsy in Python.
    if value is None or value is False or value == '':
        return False
    if _plg_number(value):
        return value != 0 and value == value
    return True

try:
    _plg_vals = []
    _plg_ref = _plg_narr = _plg_hb = 0
    _ref_files = (references or {}).get('files') or {}
    for _rk, _rv in _ref_files.items():
        _rp = _rv.get('plain') if isinstance(_rv, dict) else None
        if isinstance(_rp, dict) and _plg_number(_rp.get('confidence')):
            _plg_vals.append(_rp['confidence']); _plg_ref += 1
    for _nk, _nv in ((narratives or {}).get('files') or {}).items():
        _ref_entry = _ref_files.get(_nk)
        _has_ref = _js_truthy(_ref_entry.get('plain')) if isinstance(_ref_entry, dict) else False
        _nc = _nv.get('plain_confidence') if isinstance(_nv, dict) else None
        if not _has_ref and _plg_number(_nc):
            _plg_vals.append(_nc); _plg_narr += 1
    for _he in ((heartbeats or {}).get('entries') or []):
        _hp = _he.get('plg') if isinstance(_he, dict) else None
        if isinstance(_hp, dict) and _plg_number(_hp.get('confidence')):
            _plg_vals.append(_hp['confidence']); _plg_hb += 1
    intelligence['plg_summary'] = {
        'mean': (sum(_plg_vals) / len(_plg_vals)) if _plg_vals else None,
        'n': len(_plg_vals),
        'n_ref': _plg_ref,
        'n_narr': _plg_narr,
        'n_hb': _plg_hb,
        'generated': datetime.now(timezone.utc).isoformat(),
    }
except Exception as _plge:
    print(f"  WARNING: plain-language summary failed: {_plge}", file=sys.stderr)

# Build lean file index: basename → full PhysProof/ path for ALL .lean files
lean_file_index = {}
for lf in _glob.glob('PhysProof/**/*.lean', recursive=True):
    basename = os.path.basename(lf)
    lean_file_index[basename] = lf

# Session briefing — the markdown written by `make session` (.session-briefing.md).
# Dashboard exposes this behind the "Live proof activity" title click.
# Cap at 500KB (briefings are usually 200-400KB; anything larger is flagged as
# a regression in start-session.sh).
briefing = ''
briefing_session_id = ''
if os.path.isfile('.session-briefing.md'):
    try:
        with open('.session-briefing.md') as f:
            briefing = f.read()[:500000]
        first_line = briefing.splitlines()[0] if briefing else ''
        import re as _re
        m = _re.search(r'Session\s+(\d+)', first_line)
        if m:
            briefing_session_id = m.group(1)
    except Exception:
        briefing = ''

# build_status / git_hash: what is ON DISK, never what a caller asserts.
# s903 moved this off the environment (every `make deploy` had published
# 'unknown'); s920 P3 finishes the job. The derivation is the shared
# scripts/_build_status.py (design R12), the same function session-vitals.py
# uses, and the BUILD_STATUS environment variable is no longer honoured: a
# caller that exported BUILD_STATUS=clean could otherwise certify an unbuilt
# tree. It answers only clean / broken / unknown, the client's documented set
# (the old 'errors' value made the pill vanish), and an old failed sidecar no
# longer overrides a newer clean stamp (superend's private-log build).
def _build_status_from_disk():
    import importlib.util as _ilu
    try:
        _spec = _ilu.spec_from_file_location('_physproof_build_status',
                                             os.path.join('scripts', '_build_status.py'))
        _mod = _ilu.module_from_spec(_spec)
        _spec.loader.exec_module(_mod)
        return _mod.build_status('.')
    except Exception as _bse:
        print(f"  WARNING: build status unavailable ({_bse}); publishing 'unknown'", file=sys.stderr)
        return 'unknown'

def _git_hash_from_disk():
    env = os.environ.get('GIT_HASH')
    if env:
        return env
    try:
        import subprocess as _sp
        r = _sp.run(['git', 'rev-parse', '--short', 'HEAD'],
                    capture_output=True, text=True, timeout=10)
        return r.stdout.strip() or 'unknown'
    except Exception:
        return 'unknown'

def _load_session_continuity(path='.session-continuity.json'):
    with open(path) as source:
        report = json.load(source)
    if not isinstance(report, dict) or report.get('schema_version') != 1:
        raise ValueError('Unsupported session continuity schema; refresh before publishing')
    if not isinstance(report.get('sessions'), dict):
        raise ValueError('Session continuity requires a session map')
    for field in ('investigations', 'followups', 'decisions', 'warnings'):
        if not isinstance(report.get(field), list):
            raise ValueError('Session continuity requires ' + field)
    if 'events' in report and not isinstance(report['events'], list):
        raise ValueError('Invalid continuity event archive')
    for field in ('source_revision', 'generated_at'):
        if not isinstance(report.get(field), str) or not report[field].strip():
            raise ValueError('Session continuity requires ' + field)
    return report

session_continuity = _load_session_continuity()

# ROADMAP.md as published at /roadmap (Worker KV "roadmap", GET /api/roadmap).
# Sent whole, never truncated: an over-limit file is left out with a warning
# and the Worker keeps serving its previous copy, whose synced_at says how old
# it is. The limit matches ROADMAP_MAX_CHARS in dashboard/src/api/routes.js.
def _load_roadmap(path='ROADMAP.md', limit=256 * 1024):
    if not os.path.isfile(path):
        return None
    with open(path, encoding='utf-8') as source:
        text = source.read()
    if not text.strip():
        return None
    if len(text.encode('utf-16-le')) // 2 > limit:
        print(f"  WARNING: ROADMAP.md exceeds {limit} characters; not sent (the dashboard keeps its previous copy)", file=sys.stderr)
        return None
    import subprocess as _sp
    revision = None
    uncommitted = None
    try:
        r = _sp.run(['git', 'log', '-1', '--format=%H', '--', path], capture_output=True, text=True, timeout=10)
        candidate = r.stdout.strip()
        if r.returncode == 0 and re.fullmatch(r'[0-9a-f]{7,40}', candidate):
            revision = candidate
        d = _sp.run(['git', 'diff', '--quiet', 'HEAD', '--', path], capture_output=True, timeout=10)
        uncommitted = {0: False, 1: True}.get(d.returncode)
    except Exception:
        pass
    return {'schema_version': 1, 'markdown': text, 'revision': revision, 'uncommitted': uncommitted}

roadmap = _load_roadmap()
with open('.progress-observatory.json') as progress_file:
    progress_report = json.load(progress_file)
if progress_report.get('schema_version') != 1:
    raise ValueError('Unsupported progress evidence schema; refresh before publishing')

# Provenance of this publish (s920 P5). Nested in sorry_db and intelligence,
# the two channels /api/sync round-trips verbatim (a top-level key would be
# dropped by the worker, see the `session` note above). The nonce lets the
# post-publish check tell "this push landed" from "an older copy is live".
def _git_out(*args):
    try:
        _r = subprocess.run(['git', *args], capture_output=True, text=True, timeout=20)
        return _r.stdout.strip() if _r.returncode == 0 else None
    except Exception:
        return None

# Which Lean source this publish carries: the HEAD:PhysProof tree, the
# HEAD:PhysProof.lean blob (the root module's imports decide what is built and
# censused, and the tree object does not cover it), tree_dirty (PhysProof/
# only, the meaning deployed clients word) and source_dirty (PhysProof/ and
# PhysProof.lean). scripts/_tree_identity.py also judges them in
# dashboard-autosync.sh and freshness-watchdog.py. Both dirty flags are None
# (unknown, never reported as clean) when git status fails.
from _tree_identity import publish_fields as _source_identity

import uuid as _uuid, socket as _socket
_head_full = _git_out('rev-parse', 'HEAD')
_head_parent = _git_out('rev-parse', 'HEAD~1')
if _head_full and _head_parent:
    # If pre-commit refresh generated stores on the exact same tree right before
    # `git commit` advanced HEAD from HEAD~1 -> HEAD, align in-memory payload
    # source_revision without dirtying tracked files on disk.
    if progress_report.get('source_revision') == _head_parent:
        progress_report = dict(progress_report, source_revision=_head_full)
    if session_continuity.get('source_revision') == _head_parent:
        session_continuity = dict(session_continuity, source_revision=_head_full)
publish = {
    'nonce': _uuid.uuid4().hex,
    'git_hash_full': _head_full,
    **_source_identity('.'),
    'seat': _socket.gethostname(),
    'refresh_started_at': os.environ.get('REFRESH_STARTED_AT'),
    'refresh_finished_at': os.environ.get('REFRESH_FINISHED_AT'),
}
sorry_db['publish'] = dict(publish)
intelligence['publish'] = dict(publish)

# Input fingerprint of the tree these stores were derived from (P6). The
# checker recomputes it with the same function; a difference means the tree
# moved after the ship and its verdict is INCONCLUSIVE, not STALE.
try:
    from _input_fingerprint import tree_fingerprint as _tree_fingerprint
    _fingerprint = _tree_fingerprint('.')
except Exception as _fpe:
    _fingerprint = None
    print(f"  WARNING: tree fingerprint unavailable ({_fpe}); the freshness check cannot tell whether the tree moved after this publish", file=sys.stderr)

_universe = json.load(open(os.environ['UNIVERSE_FILE']))
if not isinstance(_universe, dict) or 'provenance' not in _universe:
    print("  WARNING: universe metrics carry no provenance block (design R6); K/decl cannot be attributed to a seat or deflate library", file=sys.stderr)

payload = {
    'sorry_db': sorry_db,
    'universe_metrics': _universe,
    'audit': audit_db,
    'build_status': _build_status_from_disk(),
    'git_hash': _git_hash_from_disk(),
    'claude_md': claude_md,
    'claude_nature': claude_nature,
    'claude_nature_meta': claude_nature_meta,
    'readme': readme,
    'docs': docs_payload,
    'fun100': fun100,
    'crazy200': crazy200,
    'curious300': curious300,
    'deep400': deep400,
    'honest500': honest500,
    'patient600': patient600,
    'lucid700': lucid700,
    'building800': building800,
    'statement_audit': statement_audit,
    'formalization_telescope': formalization_telescope,
    'references': references,
    'narratives': narratives,
    'mathlib_imports': mathlib_imports,
    'heartbeats': heartbeats,
    'lean_file_index': lean_file_index,
    'intelligence': intelligence if intelligence else None,
    'progress': progress_report,
    'session_continuity': session_continuity,
    'lessons_index': lessons_index,
    'briefing': briefing,
    'briefing_session_id': briefing_session_id,
}
# Observe exactly the status/reference/narrative objects in this sync. This is
# a serving gate, not regeneration or retroactive review of retained drafts.
import runpy as _runpy
_paper_currentness = _runpy.run_path('scripts/paper-currentness.py')
payload['paper_currentness'] = _paper_currentness['build_manifest'](
    '.', publish['nonce'], sorry_db=sorry_db, references=references, narratives=narratives)
if roadmap is not None:
    payload['roadmap'] = roadmap
with open(os.environ['PAYLOAD_FILE'], 'w') as f:
    json.dump(payload, f)
with open(os.environ['PUBLISH_META_FILE'], 'w') as f:
    json.dump(dict(publish, git_hash=payload['git_hash'],
                   tree_fingerprint=_fingerprint), f)

# Validate: warn about nodes without labels
blank_nodes = [n for n in sorry_db.get('nodes', []) if not n.get('label', '').strip()]
if blank_nodes:
    print(f"  WARNING: {len(blank_nodes)} nodes missing labels: {[n.get('id','?') for n in blank_nodes]}", file=sys.stderr)
PYSCRIPT

if [ ! -s "$PAYLOAD_FILE" ]; then
    echo "  Failed to build payload. Skipping."
    exit 1
fi

# P8: payload-only mode stops here, before the size gate, the ordering guard
# and the POST. The copy is written owner-only and moved into place whole.
if [ -n "$PAYLOAD_OUT" ]; then
    mkdir -p "$(dirname "$PAYLOAD_OUT")"
    PAYLOAD_OUT_TMP="$PAYLOAD_OUT.$$.tmp"
    (umask 077 && cp "$PAYLOAD_FILE" "$PAYLOAD_OUT_TMP")
    mv -f "$PAYLOAD_OUT_TMP" "$PAYLOAD_OUT"
    PAYLOAD_OUT_SIZE=$(stat -c%s "$PAYLOAD_OUT" 2>/dev/null || stat -f%z "$PAYLOAD_OUT" 2>/dev/null || echo 0)
    echo "  ✅ Payload written to $PAYLOAD_OUT (${PAYLOAD_OUT_SIZE} bytes); nothing was sent."
    if [ "$PAYLOAD_OUT_SIZE" -gt 25165824 ]; then
        echo "  ⚠ This payload is over the 24MB sync limit; a real push would refuse it." >&2
    fi
    exit 0
fi

# Cloudflare KV values have a 25MB limit. Fail below it as a safety net.
#
# 2026-07-26: raised 8MB → 16MB.
# 2026-10-18 (s975): raised 16MB → 24MB (25,165,824 bytes), paired with the
# matching 24 MiB cap in dashboard/src/api/routes.js. The multi-key /api/sync
# body reached ~16.8 MB after 975 sessions; individual KV values remain well
# below Cloudflare's 25 MB per-key ceiling.
PAYLOAD_SIZE=$(stat -c%s "$PAYLOAD_FILE" 2>/dev/null || stat -f%z "$PAYLOAD_FILE" 2>/dev/null || echo 0)
# Announce the envelope filling, without failing, past 85% of the Worker's cap
# (the same 24 MiB, dashboard/src/api/routes.js). Heartbeats ride this body as
# well as their own 16 MiB POST /api/heartbeats, so this envelope is the
# ceiling that binds first: 18.4 MB was shipped on 2026-10-31, heartbeats 3.4
# MB of it. The bytes are UTF-16 units too, since the payload is ASCII JSON.
SYNC_ENVELOPE_CAP=25165824
if [ $((PAYLOAD_SIZE * 100)) -gt $((SYNC_ENVELOPE_CAP * 85)) ]; then
    echo "  ⚠ The /api/sync payload is ${PAYLOAD_SIZE} bytes, over 85% of the Worker's ${SYNC_ENVELOPE_CAP}-byte envelope cap. Heartbeats ride this body too, so it fills before their own 16 MiB cap: split a block out (heartbeats is the largest separable one) or raise both caps before a sync is refused." >&2
fi
if [ "$PAYLOAD_SIZE" -gt 25165824 ]; then
    echo "  ❌ Payload too large (${PAYLOAD_SIZE} bytes > 24MB, KV ceiling 25MB)."
    echo "     Do NOT delete live content to fit — split the payload into"
    echo "     per-key syncs (heartbeats is the largest separable block)."
    exit 1
fi


if ! read_live_revision; then
    if [ "${ALLOW_REVISION_REGRESS:-0}" = "1" ]; then
        echo "  ⚠ Ordering guard could not read the live revision; publishing anyway (ALLOW_REVISION_REGRESS=1)." >&2
    else
        echo "  ❌ Not syncing: the ordering guard could not read the live revision, so it cannot tell whether this push would roll the dashboard back. Retry, or set ALLOW_REVISION_REGRESS=1." >&2
        exit 1
    fi
fi
if ! revision_guard "$LIVE_REVISION"; then
    exit 1
fi
if [ -n "$LIVE_REVISION" ]; then
    python3 - "$PAYLOAD_FILE" "$LIVE_REVISION" <<'EXPECTPY'
import json, sys
path, live = sys.argv[1], sys.argv[2]
with open(path) as f:
    payload = json.load(f)
payload['expected_git_hash'] = live
with open(path, 'w') as f:
    json.dump(payload, f)
EXPECTPY
fi

# Push to worker. The sync key goes via stdin (`-H @-`), never as a literal
# -H argument — a CLI arg is readable in /proc/*/cmdline for the duration of
# the request (same pattern as emit.sh; deploy-dashboard.sh uses a 0600
# header file for the same reason).
RESPONSE=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" -X POST "${DASH_URL}/api/sync" \
    --connect-timeout 10 --max-time 180 \
    -H "Content-Type: application/json" \
    -H @- \
    -d "@${PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | head -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Dashboard synced (${DASH_URL})"
elif [ "$HTTP_CODE" = "409" ]; then
    echo "  ❌ Sync refused (HTTP 409): the live revision changed between the ordering check (${LIVE_REVISION:-none}) and the POST. Nothing was overwritten; re-run to check again. $BODY"
    exit 1
else
    echo "  ❌ Sync failed (HTTP $HTTP_CODE): $BODY"
    exit 1
fi

# P6 (s920): record what shipped. .dashboard-last-sync.json names the publish
# (nonce, the worker's synced_at, revisions, input fingerprint) and
# .dashboard-last-payload.json.gz is the exact body sent (owner-only; it holds
# only data already public on the site, the sync key travels in a header).
# The freshness check and the watchdog read both. Gitignored.
export SYNC_RESPONSE_BODY="$BODY"
if python3 - "$PUBLISH_META_FILE" "$PAYLOAD_FILE" <<'RECORDPY'
import datetime, gzip, json, os, shutil, sys
meta_path, payload_path = sys.argv[1], sys.argv[2]
with open(meta_path) as f:
    meta = json.load(f)
try:
    response = json.loads(os.environ.get('SYNC_RESPONSE_BODY') or '{}')
except ValueError:
    response = {}
record = {
    'nonce': meta.get('nonce'),
    'response_timestamp': response.get('timestamp') if isinstance(response, dict) else None,
    'git_hash': meta.get('git_hash'),
    'physproof_tree': meta.get('physproof_tree'),
    'tree_fingerprint': meta.get('tree_fingerprint'),
    'synced_at_local': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    # Context beyond the agreed keys, for humans and the watchdog.
    # physproof_root: the root module's blob beside the tree; autosync and the
    # watchdog compare both (scripts/_tree_identity.py).
    'physproof_root': meta.get('physproof_root'),
    'git_hash_full': meta.get('git_hash_full'),
    'tree_dirty': meta.get('tree_dirty'),
    'source_dirty': meta.get('source_dirty'),
    'seat': meta.get('seat'),
    'refresh_started_at': meta.get('refresh_started_at'),
    'refresh_finished_at': meta.get('refresh_finished_at'),
}
# The payload copy goes first: a record is never left pointing at the previous
# publish's payload. A failure between the two leaves a new payload beside the
# old record, which the checker's nonce cross-check reports (exit 2).
tmp = '.dashboard-last-payload.json.gz.%d.tmp' % os.getpid()
fd = os.open(tmp, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
with os.fdopen(fd, 'wb') as raw, gzip.GzipFile(fileobj=raw, mode='wb', mtime=0) as gz, \
        open(payload_path, 'rb') as src:
    shutil.copyfileobj(src, gz)
os.chmod(tmp, 0o600)
os.replace(tmp, '.dashboard-last-payload.json.gz')
tmp = '.dashboard-last-sync.json.%d.tmp' % os.getpid()
try:
    with open(tmp, 'w') as f:
        json.dump(record, f, indent=1)
        f.write('\n')
    os.replace(tmp, '.dashboard-last-sync.json')
except BaseException:
    try:
        os.unlink(tmp)
    except OSError:
        pass
    raise
RECORDPY
then
    RECORD_OK=true
else
    RECORD_OK=false
    echo "  ⚠⚠ Could not record this publish (.dashboard-last-sync.json / .dashboard-last-payload.json.gz): HTTP 200 landed, but this publication cannot be verified." >&2
fi
# DASHBOARD_RECORD_NONCE_OUT: tell the caller which publish is this one, so a
# record written meanwhile by a concurrent push (autosync) is not taken for it.
if [ "$RECORD_OK" = true ] && [ -n "${DASHBOARD_RECORD_NONCE_OUT:-}" ]; then
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1])).get("nonce") or "")' "$PUBLISH_META_FILE" \
        > "$DASHBOARD_RECORD_NONCE_OUT" 2>/dev/null \
        || echo "  ⚠ could not write the publish nonce to DASHBOARD_RECORD_NONCE_OUT=$DASHBOARD_RECORD_NONCE_OUT" >&2
fi

# P7 (s920): prove it landed. The fidelity tier polls the live endpoints until
# this publish's nonce is visible and compares live with shipped. Exit 1
# (FIDELITY / REGRESSED / STALE) makes this push exit 1, "pushed but not
# live"; 2 (the instrument failed) and 3 (inconclusive) are loud but leave the
# exit status alone. The journals below are still pushed either way.
PUSH_RC=0
if [ "$RECORD_OK" != true ]; then
    # Without a record of this publish the check would poll for the previous
    # publish's nonce and report "pushed but not live", the wrong diagnosis.
    echo "  ⚠⚠ Fidelity check skipped: this publish was not recorded, so it is NOT verified." >&2
elif [ -f scripts/check-dashboard-freshness.py ]; then
    echo "-> Verifying publication (freshness check, fidelity tier)..."
    FRESHNESS_RC=0
    python3 scripts/check-dashboard-freshness.py --tier fidelity --url "$DASH_URL" --root "$PWD" 9>&- || FRESHNESS_RC=$?
    case "$FRESHNESS_RC" in
        0) echo "  ✅ Fidelity: the live header inputs are the ones just shipped." ;;
        1) echo "  ❌ PUSHED BUT NOT LIVE: the fidelity check found live values that differ from what was shipped (see the table above and .dashboard-freshness.json)." >&2
           PUSH_RC=1
           record_failure_cause freshness ;;
        2) echo "  ⚠⚠ Fidelity check could not measure (instrument failure, exit 2): this publication is NOT verified. See .dashboard-freshness.json." >&2 ;;
        3) echo "  ⚠⚠ Fidelity check inconclusive (exit 3): the tree moved or a build is running; this publication is NOT verified." >&2 ;;
        *) echo "  ⚠⚠ Fidelity check exited $FRESHNESS_RC (not a documented code): this publication is NOT verified." >&2 ;;
    esac
else
    echo "  ⚠⚠ scripts/check-dashboard-freshness.py is not installed: this publication was NOT verified against the live site." >&2
fi

# Bridge .claude/sessions/ → JOURNAL/ (skip if already done by caller)
if [ -z "${SKIP_BRIDGE:-}" ]; then
    python3 scripts/bridge-journals.py 2>/dev/null 9>&- || true
fi

# Push the session journals whose content changed since this checkout last
# uploaded them, plus the newest (deploy-09; the uploader below says how), or
# every journal under FULL_JOURNAL_PUSH=1.
# A chunk that does not land makes this push exit 1.
# Skip if SKIP_JOURNALS is set (used by start-session.sh — journals haven't changed)
if [ -n "${SKIP_JOURNALS:-}" ]; then
    echo "-> Skipping journal push (SKIP_JOURNALS set)"
    exit "$PUSH_RC"
fi
echo "-> Pushing session journals..."
# Use a temp file for the Python script to avoid bash double-quote escaping
# issues with embedded \\n in curl -w and split() arguments.
PUSH_SCRIPT=$(umask 077 && mktemp /tmp/physproof-push-XXXXXX)
CLEANUP_FILES="$CLEANUP_FILES $PUSH_SCRIPT"
cat > "$PUSH_SCRIPT" << 'PUSH_PY'
import json, glob, hashlib, re, os, subprocess, sys

files = sorted(glob.glob('JOURNAL/session-*.md'))
if not files:
    print('  No session journals found')
    sys.exit(0)

dash_url = os.environ.get('PHYSPROOF_DASH_URL', '')
sync_key = os.environ.get('PHYSPROOF_SYNC_KEY', '')

if not dash_url or not sync_key:
    print('  ⚠ DASH_URL or SYNC_KEY not set, skipping journal push')
    sys.exit(0)

def extract_title(content):
    # 1. Primary: ## Goal section, first non-blank line.
    gm = re.search(r'^## Goal\s*\n(.+)', content, re.MULTILINE)
    if gm:
        t = gm.group(1).strip()
        if t:
            return t[:200]
    # 2. H1 subtitle: "# Session NNN — <rest>" where <rest> is not a bare date.
    h1 = re.search(r'^#\s+Session\s+\d+\s+(?:—|–|--)\s*(.+?)\s*$',
                   content, re.MULTILINE)
    if h1:
        sub = h1.group(1).strip()
        if sub and not re.match(r'^\d{4}-\d{2}-\d{2}$', sub):
            return sub[:200]
    # Drop the H1 line before scanning the body for candidates 3 and 4.
    body = re.sub(r'^#\s+Session\s+\d+.*\n', '', content, count=1,
                  flags=re.MULTILINE)
    # 3. First bolded tagline near the top of the body.
    for mm in re.finditer(r'\*\*([^*\n]{4,}?)\*\*', body):
        t = mm.group(1).strip()
        if not t:
            continue
        if re.match(r'^[0-9a-f]{6,}$', t):  # commit hash — skip
            continue
        up = t.upper()
        if 'TODO' in up or 'FIXME' in up:
            continue
        return t[:200]
    # 4. First non-blank, non-header body line.
    for line in body.splitlines():
        s = line.strip()
        if not s or s.startswith('#'):
            continue
        s = re.sub(r'^\*+\s*', '', s)
        s = re.sub(r'\s*\*+$', '', s)
        s = s.strip()
        if s:
            return s[:200]
    return ''

def extract_proved_count(content):
    # Explicit metadata wins, including zero. Additive lemmas and prose about
    # earlier proofs are not discharged sorrys.
    front = re.match(r'\A---\s*\n(.*?)\n---(?:\n|\Z)', content, re.DOTALL)
    if front:
        field = re.search(r'^sorrys_proved:\s*(\d+)\s*$', front.group(1), re.MULTILINE)
        if field:
            return int(field.group(1))
    counts = []
    for section in re.finditer(r'^## (?:Sorry status changes?|What (?:I|we) proved|Results)\s*\n(.*?)(?=\n## |\Z)', content, re.MULTILINE | re.DOTALL):
        text = section.group(1)
        explicit = [int(n) for n in re.findall(r'(\d+)\s+sorry(?:s| tokens)?\s+(?:eliminated|proved|resolved)', text)]
        explicit += [int(n) for n in re.findall(r'(\d+)\s+sorry(?:s)?\s*(?:→|->)\s*0', text)]
        transitions = len(re.findall(r'(?:\*\*done\*\*|→\s*done\b)', text))
        counts.append(max([transitions] + explicit))
    # The same result is often restated in several sections. Never sum them.
    return max(counts, default=0)

entries = []
for path in files:
    m = re.search(r'session-(\d+)', path)
    if not m:
        continue
    sid = m.group(1)
    with open(path) as f:
        content = f.read()
    goal = extract_title(content)
    proved = extract_proved_count(content)
    # Companion SVG(s). The canonical desktop artwork is session-NNN.svg
    # (docs/SVG-PROTOCOL.md); an optional re-composed portrait twin lives in
    # session-NNN.mobile.svg and ships as `svg_mobile`. Only emit svg_mobile
    # when the twin exists, so the hundreds of single-artwork sessions stay
    # lean.
    base = re.sub(r'\.md$', '', path)

    def _read_svg(p):
        try:
            with open(p) as sf:
                return sf.read()
        except OSError:
            return ''

    svg_content = _read_svg(base + '.svg')
    svg_mobile = _read_svg(base + '.mobile.svg')
    entry = {
        'session_id': sid,
        'goal': goal,
        'markdown': content,
        'sorrys_proved': proved,
        'svg': svg_content,
    }
    if svg_mobile:
        entry['svg_mobile'] = svg_mobile
    entries.append(entry)

entries.sort(key=lambda e: (int(re.match(r'\d+', str(e['session_id'])).group()) if re.match(r'\d+', str(e['session_id'])) else -1, str(e['session_id'])))

# Push in chunks to avoid 2MB request limit (102 sessions + SVGs > 2MB).
# QW-4 (s469): parallelize chunk POSTs via ThreadPoolExecutor. Each chunk is
# an independent I/O-bound HTTP call; sequential 32-chunk uploads took
# ~30-60s and accounted for most of session-end Phase E's wall time.
# Concurrency limit 8 keeps Cloudflare's per-zone burst protection happy
# while flooring sync time at ~3-8s for the same 32 chunks.
import tempfile, math
from concurrent.futures import ThreadPoolExecutor, as_completed

# `HTTP 000` means curl never got a response, which is FOUR different
# situations wearing one number. s856: 782/782 chunks reported `HTTP 000`
# while the dashboard was serving fine and the credentials were valid — the
# local stub resolver had gone deaf for this zone — and it took four probes
# to tell that apart from "the server is down". curl's own exit code already
# separates them, so report it.
CURL_CAUSES = {
    6: 'DNS: could not resolve host (local resolver, not the server)',
    7: 'could not connect to host',
    28: 'operation timed out',
    35: 'TLS handshake failed',
    60: 'certificate verification failed',
}


def _curl_cause(rc):
    return CURL_CAUSES.get(rc, 'curl exit %d' % rc)

# Incremental upload (deploy-09). Re-sending every journal cost ~22 MB and
# ~1,000 KV writes on every deploy, `make sync` and `make end`. A session is
# re-sent when its content differs from what this checkout last uploaded to
# this dashboard, or when the live index does not show it as uploaded (a
# cleared or different KV store, or another checkout's different goal or
# count). The newest session always goes: its pushed_at is the client's
# journal refresh signal, as it was when every push re-sent everything.
#
# The live index carries no content fingerprint, so another checkout's
# body-only or svg-only upload with the same goal and count is invisible here.
# FULL_JOURNAL_PUSH=1 (set by make deploy) sends every journal and so repairs
# it; make sync and make end stay incremental.
#
# The record lives in the git directory (`git rev-parse --git-path`):
# untracked by construction, one per worktree, and absent from a fresh clone
# or worktree, which therefore uploads everything once. Without git there is
# no record and every journal goes; deleting it forces a full upload.
#
# The unit is the session id, not the file: session-920.md and
# session-920-openai-math.md both post as id 920 and the Worker folds them in
# order (the last wins; an empty svg keeps the previous one), so a change to
# either re-sends every file of that id, in the same order. One number spelled
# two ways (session-007.md, session-7-notes.md) is one session too, and there
# the Worker keeps the longest spelling, whatever the order.
RECORD_NAME = 'physproof-journal-push.json'
dash_key = dash_url.rstrip('/')


def _group_key(sid):
    # The Worker's numNorm: "079" and "79" are one session.
    return str(int(sid)) if re.fullmatch(r'[0-9]+', sid) else sid


def _js_slice(s, n):
    # String.prototype.slice counts UTF-16 code units (the index's goal cut).
    return s.encode('utf-16-le', 'surrogatepass')[:2 * n].decode('utf-16-le', 'surrogatepass')


groups = {}
for e in entries:
    groups.setdefault(_group_key(e['session_id']), []).append(e)
digests = {k: hashlib.sha256(json.dumps(g, sort_keys=True).encode()).hexdigest() for k, g in groups.items()}
newest = _group_key(entries[-1]['session_id'])

try:
    r = subprocess.run(['git', 'rev-parse', '--git-path', RECORD_NAME], capture_output=True, text=True, timeout=10)
    record_path = r.stdout.strip() if r.returncode == 0 else ''
except Exception:
    record_path = ''
record = {}
if record_path and os.path.isfile(record_path):
    try:
        with open(record_path) as f:
            record = json.load(f)
    except (OSError, ValueError):
        record = {}
if not isinstance(record, dict) or record.get('version') != 1 or not isinstance(record.get('destinations'), dict):
    record = {'version': 1, 'destinations': {}}
uploaded = record['destinations'].get(dash_key)
if not isinstance(uploaded, dict):
    uploaded = {}


def _live_index():
    """(normalized id -> index row, None) from GET /api/sessions, or (None, why)."""
    try:
        r = subprocess.run(['curl', '-s', '--connect-timeout', '10', '--max-time', '60',
                            '-w', '\n%{http_code}', dash_url + '/api/sessions'],
                           capture_output=True, timeout=90, text=True)
    except Exception as e:
        return None, str(e)
    body, _, code = r.stdout.rpartition('\n')
    if code != '200':
        return None, ('HTTP 000 — ' + _curl_cause(r.returncode)) if code == '000' else 'HTTP ' + code
    try:
        return {_group_key(str(s['id'])): s for s in json.loads(body)['sessions']}, None
    except (ValueError, KeyError, TypeError) as e:
        return None, 'unreadable: %s' % e


if os.environ.get('FULL_JOURNAL_PUSH') == '1':
    live = None                     # _unchanged() is then False for every session
    print('  FULL_JOURNAL_PUSH=1: sending every journal (repairs one another checkout overwrote)')
else:
    live, live_error = _live_index()
    if live is None:
        print(f'  ⚠ Live journal index unreadable ({live_error}); sending every journal')
    elif not uploaded:
        print('  No journal upload record for this dashboard in this checkout; sending every journal')


def _unchanged(key):
    if live is None or key == newest or uploaded.get(key) != digests[key]:
        return False
    # The entry the Worker kept: the last file of the longest spelling.
    row, last = live.get(key), sorted(groups[key], key=lambda e: len(e['session_id']))[-1]
    return (isinstance(row, dict) and (row.get('sorrys_proved') or 0) == (last['sorrys_proved'] or 0)
            and (row.get('goal') or '') in (last['goal'], _js_slice(last['goal'], 180)))


send = {k for k in groups if not _unchanged(k)}
selected = [e for e in entries if _group_key(e['session_id']) in send]
skipped = len(entries) - len(selected)

CHUNK_SIZE = 15  # ~15 sessions per chunk keeps well under 2MB
# PARALLEL_WORKERS MUST be 1 (s576). The /api/session handler does a
# read-modify-write on ONE shared KV key ("sessions"): get -> merge -> put.
# Concurrent chunk POSTs race on that single key — Cloudflare throttles
# >1 write/sec to the same key, the un-try/caught put() throws -> HTTP 500
# (this caused 'Chunk 24/28 of 34 failed' on the s576 deploy), AND parallel
# read-modify-write silently clobbers each other's additions (last-write-wins,
# no transactions) even when chunks return 200. Serial writes fix both.
# The QW-4 (s469) parallelization was an unsafe optimization for this endpoint;
# payload prep is cheap, the POSTs are what must be serialized. ~34 sequential
# chunks at session-end is acceptable (~20-35s).
PARALLEL_WORKERS = 1  # MUST stay 1 — single shared-key write, see note above
chunks = [selected[i:i+CHUNK_SIZE] for i in range(0, len(selected), CHUNK_SIZE)]
total_pushed = 0
total_failed = 0


def _push_one_chunk(ci_chunk):
    """POST one chunk; return (ci, n_in_chunk, ok, err_msg)."""
    ci, chunk = ci_chunk
    payload = json.dumps({'sessions': chunk})
    payload_file = tempfile.NamedTemporaryFile(
        mode='w', suffix='.json', prefix='physproof-journals-', delete=False)
    payload_file.write(payload)
    payload_file.close()
    try:
        cmd = ['curl', '-s', '-w', '\n%{http_code}',
               '-X', 'POST',
               dash_url + '/api/session',
               '-H', 'Content-Type: application/json',
               # sync key fed via stdin (-H @-), never in argv — the curl
               # process's command line is readable in /proc/*/cmdline
               '-H', '@-',
               '-d', '@' + payload_file.name]
        try:
            r = subprocess.run(cmd, capture_output=True, timeout=30, text=True,
                               input='X-Sync-Key: ' + sync_key + '\n')
            lines = r.stdout.strip().split('\n')
            code = lines[-1] if lines else '?'
            if code == '200':
                return (ci, len(chunk), True, None)
            if code == '000':
                return (ci, len(chunk), False,
                        'HTTP 000 — ' + _curl_cause(r.returncode))
            return (ci, len(chunk), False, f'HTTP {code}')
        except Exception as e:
            return (ci, len(chunk), False, str(e))
    finally:
        try:
            os.unlink(payload_file.name)
        except Exception:
            pass


# Submit all chunks; results land as they complete (order-independent).
chunk_count = len(chunks)
failed_keys = set()
with ThreadPoolExecutor(max_workers=min(PARALLEL_WORKERS, chunk_count)) as ex:
    futures = [ex.submit(_push_one_chunk, (ci, chunk)) for ci, chunk in enumerate(chunks)]
    for fut in as_completed(futures):
        ci, n, ok, err = fut.result()
        if ok:
            total_pushed += n
        else:
            total_failed += n
            failed_keys.update(_group_key(e['session_id']) for e in chunks[ci])
            print(f'  ⚠ Chunk {ci+1}/{chunk_count} failed ({err})')

# Record what landed. A session with any file in a failed chunk loses its
# entry (the Worker may hold part of it), so the next push re-sends it.
if record_path:
    for key in send:
        if key in failed_keys:
            uploaded.pop(key, None)
        else:
            uploaded[key] = digests[key]
    record['destinations'][dash_key] = uploaded
    tmp = '%s.%d.tmp' % (record_path, os.getpid())
    try:
        with open(tmp, 'w') as f:
            json.dump(record, f, indent=0, sort_keys=True)
        os.replace(tmp, record_path)
    except OSError as e:
        print(f'  ⚠ Could not write the journal upload record {record_path} ({e}); the next push re-sends these journals')
        try:
            os.unlink(tmp)
        except OSError:
            pass

skip_note = f'; {skipped} unchanged since the last upload' if skipped else ''
if total_failed == 0:
    print(f'  ✅ Pushed {total_pushed} session journals ({chunk_count} chunks, {PARALLEL_WORKERS}-way parallel{skip_note})')
else:
    print(f'  ❌ Pushed {total_pushed}/{total_pushed+total_failed} journals ({total_failed} failed{skip_note})')
    sys.exit(1)
PUSH_PY
PHYSPROOF_DASH_URL="$DASH_URL" PHYSPROOF_SYNC_KEY="$SYNC_KEY" python3 "$PUSH_SCRIPT" 9>&- || { echo "  ❌ Session journal push failed (exit $?)"; PUSH_RC=1; record_failure_cause journal-upload; }

# Verify: check that the latest session journal made it to the dashboard
# `grep -oP` is GNU-only: BSD grep rejects -P, so on macOS this returned
# empty, the dashboard-presence verification below was SILENTLY SKIPPED on
# every satellite run, and the failed grep made the script exit non-zero —
# which `deploy-dashboard.sh` reported as "(push-dashboard failed)" after the
# sync had in fact succeeded (s904; docs/GOTCHAS.md PhysProof-6 family).
# `|| true` inside the group: with no journal on disk ls exits 2, and pipefail
# made that the exit of the whole push (2, an undocumented code) after the
# payload had landed. deploy-dashboard.sh's lookup has the same guard.
LATEST_SESSION=$({ ls -1 JOURNAL/session-*.md 2>/dev/null || true; } | sort -V | tail -1 \
    | sed -n 's/.*session-\([0-9][0-9]*\)\.md$/\1/p')
if [ -n "$LATEST_SESSION" ]; then
    VERIFY=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" --connect-timeout 10 --max-time 20 "${DASH_URL}/api/session/${LATEST_SESSION}" \
        -H @- 2>/dev/null || echo -e "\n000")
    VERIFY_CODE=$(echo "$VERIFY" | tail -1)
    if [ "$VERIFY_CODE" = "200" ]; then
        echo "  ✅ Verified: session $LATEST_SESSION present on dashboard"
    else
        echo "  ⚠ Verification failed for session $LATEST_SESSION (HTTP $VERIFY_CODE) — retrying..."
        # Single retry
        sleep 2
        VERIFY2=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" --connect-timeout 10 --max-time 20 "${DASH_URL}/api/session/${LATEST_SESSION}" \
            -H @- 2>/dev/null || echo -e "\n000")
        VERIFY2_CODE=$(echo "$VERIFY2" | tail -1)
        if [ "$VERIFY2_CODE" = "200" ]; then
            echo "  ✅ Verified on retry: session $LATEST_SESSION present on dashboard"
        else
            echo "  ❌ Session $LATEST_SESSION NOT on dashboard after retry (HTTP $VERIFY2_CODE)"
            PUSH_RC=1
            record_failure_cause journal-not-served
        fi
    fi
fi

# P7: a push whose data did not land is not a success, even after the journals.
exit "$PUSH_RC"
