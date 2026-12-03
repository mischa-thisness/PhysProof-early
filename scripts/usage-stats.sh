#!/bin/bash
# usage-stats.sh — Query and report Claude usage for live emissions
#
# Sources (in priority order):
#   1. Anthropic OAuth API: api.anthropic.com/api/oauth/usage
#      (the Claude Code login's own token in ~/.claude/.credentials.json)
#   2. Estimation from session elapsed time (last resort)
#
# The claude.ai browser-cookie source (CLAUDE_SESSION_KEY_* / CLAUDE_ORG_ID_*
# in .env) was removed by the 2026-11 audit (SEC-4): a sessionKey cookie is a
# full logged-in browser session for the account, and .env was exported into
# every build and deploy process. Delete those keys from .env and log those
# browser sessions out at claude.ai so the copied cookies stop working.
#
# Usage:
#   ./scripts/usage-stats.sh              # Print stats
#   ./scripts/usage-stats.sh --json       # JSON output
#   ./scripts/usage-stats.sh --oneline    # One-line for embedding in emit.sh messages
#
# Active account is auto-detected via `claude auth status`; OAuth always uses
# the current login. Nothing is read from .env.
#
# Rate limit: Cache results for at least 60s. Do NOT poll more than 1x/min.

set -uo pipefail

CREDS_FILE="$HOME/.claude/.credentials.json"
export STATS_FILE="$HOME/.claude/stats-cache.json"
CACHE_TTL=60  # seconds

# --- Auto-detect active account ---
ACTIVE_ORG=""
ACTIVE_EMAIL=""

detect_active_account() {
    local auth_json
    auth_json=$(claude auth status 2>&1) || return 1
    ACTIVE_ORG=$(echo "$auth_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('orgId',''))" 2>/dev/null) || return 1
    ACTIVE_EMAIL=$(echo "$auth_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('email',''))" 2>/dev/null) || true
}

detect_active_account

# Per-account cache file (so switching accounts doesn't serve stale data)
# The cache lives in a directory only this user can write (SEC-19, audit
# 2026-11): a fixed name in /tmp could be planted by another local user, and
# its contents flow into the public `limits` gauge.
CACHE_DIR="${XDG_RUNTIME_DIR:-$HOME/.cache}/physproof"
mkdir -p "$CACHE_DIR" 2>/dev/null && chmod 700 "$CACHE_DIR" 2>/dev/null
CACHE_ORG=$(printf '%s' "${ACTIVE_ORG:-default}" | tr -c 'A-Za-z0-9_-' '_')
CACHE_FILE="$CACHE_DIR/usage-cache-${CACHE_ORG}.json"
if [ -L "$CACHE_FILE" ] || { [ -e "$CACHE_FILE" ] && [ ! -O "$CACHE_FILE" ]; }; then
    rm -f "$CACHE_FILE" 2>/dev/null
fi

# --- OAuth API query ---
query_oauth_api() {
    # Check cache first
    if [ -f "$CACHE_FILE" ]; then
        CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
        if [ "$CACHE_AGE" -lt "$CACHE_TTL" ]; then
            cat "$CACHE_FILE"
            return
        fi
    fi

    # The path goes in as argv, never into the Python source.
    TOKEN=$(python3 -c "
import json, sys
with open(sys.argv[1]) as f:
    print(json.load(f).get('claudeAiOauth',{}).get('accessToken',''))
" "$CREDS_FILE" 2>/dev/null)

    if [ -z "$TOKEN" ]; then
        echo '{"error":"no_token"}'
        return 1
    fi

    # Pass Bearer token via stdin (@-) to avoid leaking in ps aux
    RESULT=$(printf 'Authorization: Bearer %s\n' "$TOKEN" | \
        curl -s --max-time 5 \
        -H "Accept: application/json" \
        -H "Content-Type: application/json" \
        -H @- \
        -H "anthropic-beta: oauth-2025-04-20" \
        -H "User-Agent: physproof-usage/1.0" \
        "https://api.anthropic.com/api/oauth/usage" 2>/dev/null)

    if echo "$RESULT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'five_hour' in d" 2>/dev/null; then
        (umask 077 && echo "$RESULT" > "$CACHE_FILE") 2>/dev/null
        echo "$RESULT"
        return 0
    else
        # Return cached data if available
        if [ -f "$CACHE_FILE" ]; then
            cat "$CACHE_FILE"
            return 0
        fi
        echo '{"error":"api_failed"}'
        return 1
    fi
}

# --- Parse usage data ---
parse_usage() {
    # Pipe API response via stdin to avoid shell interpolation injection
    echo "$1" | python3 -c "
import json, sys, datetime, os, glob

# Parse API response from stdin (safe — no shell interpolation)
try:
    api = json.load(sys.stdin)
except:
    api = {}

five_h = api.get('five_hour', {})
seven_d = api.get('seven_day', {})

five_util = five_h.get('utilization', -1) if five_h else -1
seven_util = seven_d.get('utilization', -1) if seven_d else -1
five_reset = five_h.get('resets_at', '') if five_h else ''
seven_reset = seven_d.get('resets_at', '') if seven_d else ''

# Today's tokens from stats-cache
stats_file = os.environ.get('STATS_FILE', '')
today_tokens = 0
if stats_file:
    try:
        with open(stats_file) as f:
            data = json.load(f)
        today = datetime.date.today().isoformat()
        for entry in data.get('dailyModelTokens', []):
            if entry.get('date') == today:
                for model, count in entry.get('tokensByModel', {}).items():
                    today_tokens = count
    except:
        pass

# Session elapsed
session_dirs = sorted(glob.glob('/tmp/claude-1000/-home-mischa-projects-PhysProof/*/'), key=os.path.getmtime)
elapsed_min = 0
if session_dirs:
    start = os.path.getmtime(session_dirs[-1])
    elapsed_min = int((datetime.datetime.now().timestamp() - start) / 60)

# 5h window-elapsed complement (pct of window NOT YET elapsed). This
# used to be called budget remaining but is a window-elapsed metric,
# not a capacity cap — when the window resets the allowance refreshes.
if five_util >= 0:
    window_unelapsed_pct = 100 - five_util
else:
    window_unelapsed_pct = max(0, 100 - (elapsed_min * 100 / 300))

fmt = sys.argv[1] if len(sys.argv) > 1 else 'pretty'
source = sys.argv[2] if len(sys.argv) > 2 else 'unknown'
acct = sys.argv[3] if len(sys.argv) > 3 else ''

result = {
    'five_hour_pct': round(five_util, 1),
    'seven_day_pct': round(seven_util, 1),
    # window_unelapsed_pct: pct of the 5h window NOT yet elapsed.
    # Counterintuitive: more elapsed = closer to refresh = MORE allowance
    # available shortly. Keeping legacy key budget_remaining_pct so
    # existing dashboards/consumers do not break, with the value reframed
    # by the renamed local variable.
    'budget_remaining_pct': round(window_unelapsed_pct, 1),
    'five_hour_resets': five_reset,
    'seven_day_resets': seven_reset,
    'today_tokens': today_tokens,
    'elapsed_min': elapsed_min,
    'source': source,
    'account': acct,
}

acct_short = acct.split('@')[0] if acct else ''

if fmt == 'json':
    print(json.dumps(result))
elif fmt == 'oneline':
    src = '(' + source + ')'
    acct_tag = f' [{acct_short}]' if acct_short else ''
    print(f\"[5h: {result['five_hour_pct']:.0f}% of window elapsed {src}{acct_tag} | 7d: {result['seven_day_pct']:.0f}% | session {elapsed_min}m | {today_tokens:,} tokens today]\")
else:
    print('=== PhysProof Usage Stats ===')
    src = '(' + source + ')'
    if acct:
        print(f\"Account:            {acct}\")
    print(f\"5h window elapsed:  {result['five_hour_pct']:.1f}% {src}\")
    print(f\"5h window remaining: {result['budget_remaining_pct']:.1f}% (countdown to allowance refresh)\")
    print(f\"7-day utilization:  {result['seven_day_pct']:.1f}%\")
    if five_reset:
        print(f\"5-hour resets at:   {five_reset}\")
    print(f\"Session elapsed:    {elapsed_min} min\")
    print(f\"Today tokens:       {today_tokens:,}\")
" "$2" "$3" "$4"
}

# --- Main ---
API_RESULT=$(query_oauth_api)
if [ $? -eq 0 ] && ! echo "$API_RESULT" | grep -q '"error"'; then
    SOURCE="oauth"
else
    API_RESULT='{}'
    SOURCE="estimate"
fi

case "${1:-}" in
    --json)
        parse_usage "$API_RESULT" "json" "$SOURCE" "$ACTIVE_EMAIL"
        ;;
    --oneline)
        parse_usage "$API_RESULT" "oneline" "$SOURCE" "$ACTIVE_EMAIL"
        ;;
    *)
        parse_usage "$API_RESULT" "pretty" "$SOURCE" "$ACTIVE_EMAIL"
        ;;
esac
