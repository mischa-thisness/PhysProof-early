#!/bin/bash
# usage-stats.sh — Query and report Claude usage for live emissions
#
# Sources (in priority order):
#   1. Claude.ai cookie API: claude.ai/api/organizations/{orgId}/usage
#      → Most accurate, same data as the web UI (requires sessionKey + orgId)
#   2. Anthropic OAuth API: api.anthropic.com/api/oauth/usage
#      → Fallback, can lag behind reality (requires OAuth token)
#   3. Estimation from session elapsed time (last resort)
#
# Usage:
#   ./scripts/usage-stats.sh              # Print stats
#   ./scripts/usage-stats.sh --json       # JSON output
#   ./scripts/usage-stats.sh --oneline    # One-line for embedding in emit.sh messages
#
# Configuration (in .env — multiple accounts supported):
#   CLAUDE_SESSION_KEY_GMAIL=sk-ant-...   # From browser cookie
#   CLAUDE_ORG_ID_GMAIL=...               # From claude.ai/api/organizations
#   CLAUDE_SESSION_KEY_THISNESS=sk-ant-...
#   CLAUDE_ORG_ID_THISNESS=...
#
# Active account is auto-detected via `claude auth status`.
# Cookie API credentials are matched by org ID; OAuth always uses current login.
#
# Rate limit: Cache results for at least 60s. Do NOT poll more than 1x/min.

set -uo pipefail

# Load env
if [ -f "$(dirname "$0")/../.env" ]; then
    set -a
    source "$(dirname "$0")/../.env" 2>/dev/null
    set +a
fi

CREDS_FILE="$HOME/.claude/.credentials.json"
export STATS_FILE="$HOME/.claude/stats-cache.json"
CACHE_TTL=60  # seconds

SESSION_KEY="${CLAUDE_SESSION_KEY:-}"
ORG_ID="${CLAUDE_ORG_ID:-}"

# --- Auto-detect active account and match cookie credentials ---
ACTIVE_ORG=""
ACTIVE_EMAIL=""

detect_active_account() {
    local auth_json
    auth_json=$(claude auth status 2>&1) || return 1
    ACTIVE_ORG=$(echo "$auth_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('orgId',''))" 2>/dev/null) || return 1
    ACTIVE_EMAIL=$(echo "$auth_json" | python3 -c "import json,sys; print(json.load(sys.stdin).get('email',''))" 2>/dev/null) || true
}

# Find cookie credentials matching the active org ID.
# Checks CLAUDE_ORG_ID (bare) and _GMAIL, _THISNESS, _1, _2 suffixes.
find_cookie_creds_for_org() {
    local target="$1"
    for suffix in "" "_GMAIL" "_THISNESS" "_1" "_2"; do
        local org_var="CLAUDE_ORG_ID${suffix}"
        local key_var="CLAUDE_SESSION_KEY${suffix}"
        local org_val="${!org_var:-}"
        local key_val="${!key_var:-}"
        if [ "$org_val" = "$target" ] && [ -n "$key_val" ]; then
            SESSION_KEY="$key_val"
            ORG_ID="$org_val"
            return 0
        fi
    done
    return 1
}

# Detect active account and select matching cookie credentials
detect_active_account
if [ -n "$ACTIVE_ORG" ]; then
    if ! find_cookie_creds_for_org "$ACTIVE_ORG"; then
        # No cookie creds for this account — clear them so we skip to OAuth
        SESSION_KEY=""
        ORG_ID=""
    fi
fi

# Per-account cache file (so switching accounts doesn't serve stale data)
CACHE_FILE="/tmp/.physproof-usage-cache-${ACTIVE_ORG:-default}.json"

# --- Cookie-based API query (claude.ai, most accurate) ---
query_cookie_api() {
    if [ -z "$SESSION_KEY" ] || [ -z "$ORG_ID" ]; then
        echo '{"error":"no_cookie_credentials"}'
        return 1
    fi

    # Check cache first
    if [ -f "$CACHE_FILE" ]; then
        CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
        if [ "$CACHE_AGE" -lt "$CACHE_TTL" ]; then
            cat "$CACHE_FILE"
            return
        fi
    fi

    # Pass cookie via stdin (@-) to avoid leaking sessionKey in ps aux
    RESULT=$(printf 'Cookie: sessionKey=%s\n' "$SESSION_KEY" | \
        curl -s --max-time 5 \
        -H "Accept: */*" \
        -H "Content-Type: application/json" \
        -H "anthropic-client-platform: web_claude_ai" \
        -H "anthropic-client-version: 1.0.0" \
        -H "origin: https://claude.ai" \
        -H "referer: https://claude.ai/settings/usage" \
        -H "sec-fetch-dest: empty" \
        -H "sec-fetch-mode: cors" \
        -H "sec-fetch-site: same-origin" \
        -H @- \
        -H "User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36" \
        "https://claude.ai/api/organizations/${ORG_ID}/usage" 2>/dev/null)

    # Validate response has expected structure
    if echo "$RESULT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'five_hour' in d" 2>/dev/null; then
        echo "$RESULT" > "$CACHE_FILE"
        echo "$RESULT"
        return 0
    else
        return 1
    fi
}

# --- OAuth API query (fallback) ---
query_oauth_api() {
    # Check cache first
    if [ -f "$CACHE_FILE" ]; then
        CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
        if [ "$CACHE_AGE" -lt "$CACHE_TTL" ]; then
            cat "$CACHE_FILE"
            return
        fi
    fi

    TOKEN=$(python3 -c "
import json
with open('$CREDS_FILE') as f:
    print(json.load(f).get('claudeAiOauth',{}).get('accessToken',''))
" 2>/dev/null)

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
        echo "$RESULT" > "$CACHE_FILE"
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

# 5h window-elapsed complement (i.e. % of window NOT YET elapsed). This
# used to be called \"budget remaining\" but it's a window-elapsed metric,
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
    # window_unelapsed_pct: % of the 5h window that has NOT yet elapsed.
    # Counterintuitive: "more elapsed" = closer to refresh = MORE allowance
    # available shortly. Keeping legacy key 'budget_remaining_pct' so that
    # existing dashboards/consumers don't break, with the value reframed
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
# Try cookie API first (most accurate), fall back to OAuth
API_RESULT=""
SOURCE="estimate"

if [ -n "$SESSION_KEY" ] && [ -n "$ORG_ID" ]; then
    API_RESULT=$(query_cookie_api)
    if [ $? -eq 0 ] && ! echo "$API_RESULT" | grep -q '"error"'; then
        SOURCE="cookie"
    else
        API_RESULT=""
    fi
fi

if [ -z "$API_RESULT" ] || echo "$API_RESULT" | grep -q '"error"'; then
    API_RESULT=$(query_oauth_api)
    if [ $? -eq 0 ] && ! echo "$API_RESULT" | grep -q '"error"'; then
        SOURCE="oauth"
    else
        API_RESULT='{}'
        SOURCE="estimate"
    fi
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
