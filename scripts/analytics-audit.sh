#!/usr/bin/env bash
# analytics-audit.sh — sanity-check every analytics tool + DB in one pass.
#
# Runs each analytics script in --summary mode, checks freshness of the
# persisted JSON stores, and flags anything that silently returns empty.
# Designed to be shallow but exhaustive: the kind of check that would have
# caught "Sessions analyzed: 1" before it survived many sessions.

set -uo pipefail

cd "$(dirname "$0")/.." || exit 1

RED='\033[0;31m'
YEL='\033[1;33m'
GRN='\033[0;32m'
GRY='\033[0;90m'
NC='\033[0m'

pass=0; warn=0; fail=0

# Per-run temp dir (audit 2026-06-10): fixed /tmp names (triage.log,
# pk.log) let concurrent runs clobber each other's logs and grep counts
# out of another run's half-written file.
AA_TMP=$(umask 077 && mktemp -d /tmp/physproof-analytics-XXXXXX) || exit 1
trap 'rm -rf "$AA_TMP"' EXIT

emit_row() {
    local tag=$1 name=$2 detail=$3
    case "$tag" in
        PASS) pass=$((pass+1)); printf "  ${GRN}[PASS]${NC} %-28s %s\n" "$name" "$detail" ;;
        WARN) warn=$((warn+1)); printf "  ${YEL}[WARN]${NC} %-28s %s\n" "$name" "$detail" ;;
        FAIL) fail=$((fail+1)); printf "  ${RED}[FAIL]${NC} %-28s %s\n" "$name" "$detail" ;;
        INFO) printf "  ${GRY}[info]${NC} %-28s %s\n" "$name" "$detail" ;;
    esac
}

printf "\n== Analytics Audit ==\n"
printf "%s\n" "======================================================"

# 1) Shared activity log reader
if out=$(python3 scripts/activity_log.py --stats 2>&1); then
    sessions=$(echo "$out" | awk -F': ' '/^Distinct sessions/{print $2}' | awk '{print $1}')
    total=$(echo "$out" | awk -F': ' '/^Total events/{print $2}')
    if [ "${sessions:-0}" -lt 10 ] 2>/dev/null; then
        emit_row WARN activity_log "only $sessions sessions in corpus"
    else
        emit_row PASS activity_log "$sessions sessions, $total events"
    fi
else
    emit_row FAIL activity_log "scripts/activity_log.py failed"
fi

# 2) emission-analytics
if out=$(python3 scripts/emission-analytics.py --summary 2>&1); then
    if echo "$out" | grep -q "0 log-sessions"; then
        emit_row FAIL emission-analytics "reports 0 log-sessions"
    elif echo "$out" | grep -qE "[^0-9]1 log-sessions"; then
        emit_row FAIL emission-analytics "only 1 log-session (rotation bug returned?)"
    else
        emit_row PASS emission-analytics "$(echo "$out" | sed 's/^  *//')"
    fi
else
    emit_row FAIL emission-analytics "script failed"
fi

# 3) emission-compliance
if out=$(python3 scripts/emission-compliance.py --summary 2>&1); then
    emit_row PASS emission-compliance "$(echo "$out" | sed 's/^  *//')"
else
    emit_row FAIL emission-compliance "script failed"
fi

# 4) freshness-watchdog
if out=$(python3 scripts/freshness-watchdog.py --summary 2>&1); then
    emit_row PASS freshness-watchdog "$(echo "$out" | sed 's/^  *//')"
else
    emit_row FAIL freshness-watchdog "script failed"
fi

# 5) retrospective
if out=$(python3 scripts/retrospective.py --summary 2>&1); then
    if echo "$out" | grep -qE "[^0-9]0 sessions recorded|insufficient"; then
        emit_row WARN retrospective "$(echo "$out" | sed 's/^  *//')"
    else
        emit_row PASS retrospective "$(echo "$out" | sed 's/^  *//')"
    fi
else
    emit_row FAIL retrospective "script failed"
fi

# 6) axiom-debt
if out=$(python3 scripts/axiom-debt.py --summary 2>&1); then
    if echo "$out" | grep -qE "0 axioms"; then
        emit_row FAIL axiom-debt "reports 0 axioms (naming bug?)"
    else
        emit_row PASS axiom-debt "$(echo "$out" | sed 's/^  *//')"
    fi
else
    emit_row FAIL axiom-debt "script failed"
fi

# 7) strategy-index
if out=$(python3 scripts/strategy-index.py --summary 2>&1); then
    emit_row PASS strategy-index "$(echo "$out" | sed 's/^  *//' | head -1)"
else
    emit_row FAIL strategy-index "script failed"
fi

# 8) triage-statements
if python3 scripts/triage-statements.py > "$AA_TMP/triage.log" 2>&1; then
    ct=$(grep -oE "[0-9]+ open sorrys analyzed" "$AA_TMP/triage.log" | awk '{print $1}')
    emit_row PASS triage-statements "${ct:-?} open sorrys analyzed"
else
    emit_row FAIL triage-statements "script failed"
fi

# 9) signal-health
if out=$(python3 scripts/signal-health.py 2>&1 | head -1); then
    emit_row PASS signal-health "$out"
else
    emit_row FAIL signal-health "script failed"
fi

# 10) classify-proof-kind
if python3 scripts/classify-proof-kind.py --markdown > "$AA_TMP/pk.log" 2>&1; then
    honest=$(grep -oE "Honest .proved.*[0-9]+" "$AA_TMP/pk.log" | head -1)
    emit_row PASS proof-kind "${honest:-summary produced}"
else
    emit_row FAIL proof-kind "script failed"
fi

# 11) cross-session-digest
if out=$(python3 scripts/cross-session-digest.py 2>&1 | head -20); then
    if echo "$out" | grep -qE "Patterns discovered|Discoveries|Pivots"; then
        emit_row PASS cross-session-digest "producing digest buckets"
    else
        emit_row WARN cross-session-digest "empty digest — activity log thin?"
    fi
else
    emit_row FAIL cross-session-digest "script failed"
fi

printf "\n== Persisted data stores ==\n"
printf "%s\n" "======================================================"

check_json() {
    local name=$1 path=$2 key=$3 min=$4
    if [ ! -f "$path" ]; then
        emit_row FAIL "$name" "missing: $path"
        return
    fi
    age=$(( $(date +%s) - $(stat -c%Y "$path" 2>/dev/null || echo 0) ))
    age_h=$((age / 3600))
    size=$(stat -c%s "$path" 2>/dev/null || echo 0)
    count=$(python3 -c "
import json, sys
try:
    d = json.load(open('$path'))
    v = d.get('$key')
    if isinstance(v, list): print(len(v))
    elif isinstance(v, dict): print(len(v))
    else: print(0)
except Exception:
    print('err')
" 2>&1)
    if [ "$count" = "err" ]; then
        emit_row FAIL "$name" "parse failed ($path)"
    elif [ "${count:-0}" -lt "$min" ] 2>/dev/null; then
        emit_row WARN "$name" "$count $key (<$min); age ${age_h}h; $size bytes"
    else
        emit_row PASS "$name" "$count $key; age ${age_h}h; $size bytes"
    fi
}

check_json emission-analytics.json  .emission-analytics.json      session_stats  10
check_json emission-compliance.json .emission-compliance.json     sessions       20
check_json retrospective.json       .retrospective.json           sessions       20
check_json axiom-stratification    .axiom-stratification.json    axioms         50
check_json sorry-db-nodes          .sorry-db                     nodes          50
check_json strategy-index          .strategy-index.json          effectiveness  10
check_json triage-report           .triage-report.json           results         1
check_json proof-kind-summary      .proof-kind-summary.json      counts          1

printf "\n== Summary ==\n"
printf "  PASS=%d  WARN=%d  FAIL=%d\n" "$pass" "$warn" "$fail"
if [ "$fail" -gt 0 ]; then
    echo "  => FAIL exits 1 (CI-friendly)"
    exit 1
fi
exit 0
