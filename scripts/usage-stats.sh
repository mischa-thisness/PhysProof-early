#!/bin/bash
# usage-stats.sh — Query and report Claude usage for live emissions
#
# Sources:
#   1. Anthropic OAuth API: api.anthropic.com/api/oauth/usage
#      → 5h/7d utilization (requires anthropic-beta header)
#   2. ~/.claude/.credentials.json: OAuth access token
#   3. ~/.claude/stats-cache.json: today's cumulative tokens
#   4. Session dir timestamps: elapsed time
#
# Usage:
#   ./scripts/usage-stats.sh              # Print stats
#   ./scripts/usage-stats.sh --json       # JSON output
#   ./scripts/usage-stats.sh --oneline    # One-line for embedding in emit.sh messages
#
# Rate limit: The /api/oauth/usage endpoint is aggressively rate-limited.
# Cache results for at least 60s. Do NOT poll more than 1x/min.
#
# References:
#   - https://codelynx.dev/posts/claude-code-usage-limits-statusline
#   - https://github.com/f-is-h/Usage4Claude
#   - https://github.com/anthropics/claude-code/issues/31637

set -uo pipefail

CREDS_FILE="$HOME/.claude/.credentials.json"
STATS_FILE="$HOME/.claude/stats-cache.json"
CACHE_FILE="/tmp/.physproof-usage-cache.json"
CACHE_TTL=60  # seconds

# --- Cached API query ---
query_usage_api() {
    # Check cache first
    if [ -f "$CACHE_FILE" ]; then
        CACHE_AGE=$(( $(date +%s) - $(stat -c %Y "$CACHE_FILE" 2>/dev/null || echo 0) ))
        if [ "$CACHE_AGE" -lt "$CACHE_TTL" ]; then
            cat "$CACHE_FILE"
            return
        fi
    fi

    # Read credentials
    TOKEN=$(python3 -c "
import json
with open('$CREDS_FILE') as f:
    print(json.load(f).get('claudeAiOauth',{}).get('accessToken',''))
" 2>/dev/null)

    if [ -z "$TOKEN" ]; then
        echo '{"error":"no_token"}'
        return
    fi

    # Query with required anthropic-beta header
    RESULT=$(curl -s --max-time 5 \
        -H "Accept: application/json" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $TOKEN" \
        -H "anthropic-beta: oauth-2025-04-20" \
        -H "User-Agent: physproof-usage/1.0" \
        "https://api.anthropic.com/api/oauth/usage" 2>/dev/null)

    # Check for valid response
    if echo "$RESULT" | python3 -c "import sys,json; d=json.load(sys.stdin); assert 'five_hour' in d" 2>/dev/null; then
        echo "$RESULT" > "$CACHE_FILE"
        echo "$RESULT"
    else
        # Return cached data if available, else error
        if [ -f "$CACHE_FILE" ]; then
            cat "$CACHE_FILE"
        else
            echo '{"error":"api_failed","raw":"'"$(echo "$RESULT" | head -c 200)"'"}'
        fi
    fi
}

# --- Parse usage data ---
parse_usage() {
    python3 -c "
import json, sys, datetime

# Parse API response
try:
    api = json.loads('''$1''')
except:
    api = {}

five_h = api.get('five_hour', {})
seven_d = api.get('seven_day', {})

five_util = five_h.get('utilization', -1) if five_h else -1
seven_util = seven_d.get('utilization', -1) if seven_d else -1
five_reset = five_h.get('resets_at', '') if five_h else ''
seven_reset = seven_d.get('resets_at', '') if seven_d else ''

# Today's tokens from stats-cache
today_tokens = 0
try:
    with open('$STATS_FILE') as f:
        data = json.load(f)
    today = datetime.date.today().isoformat()
    for entry in data.get('dailyModelTokens', []):
        if entry.get('date') == today:
            for model, count in entry.get('tokensByModel', {}).items():
                today_tokens = count
except:
    pass

# Session elapsed
import os, glob
session_dirs = sorted(glob.glob('/tmp/claude-1000/-home-mischa-projects-PhysProof/*/'), key=os.path.getmtime)
elapsed_min = 0
if session_dirs:
    start = os.path.getmtime(session_dirs[-1])
    elapsed_min = int((datetime.datetime.now().timestamp() - start) / 60)

# Budget remaining
if five_util >= 0:
    budget_remaining = 100 - five_util
else:
    budget_remaining = max(0, 100 - (elapsed_min * 100 / 300))

result = {
    'five_hour_pct': round(five_util, 1),
    'seven_day_pct': round(seven_util, 1),
    'budget_remaining_pct': round(budget_remaining, 1),
    'five_hour_resets': five_reset,
    'seven_day_resets': seven_reset,
    'today_tokens': today_tokens,
    'elapsed_min': elapsed_min,
    'source': 'api' if five_util >= 0 else 'estimate'
}

fmt = sys.argv[1] if len(sys.argv) > 1 else 'pretty'

if fmt == 'json':
    print(json.dumps(result))
elif fmt == 'oneline':
    src = '(api)' if result['source'] == 'api' else '(est)'
    print(f\"[5h: {result['five_hour_pct']:.0f}% used, {result['budget_remaining_pct']:.0f}% left {src} | 7d: {result['seven_day_pct']:.0f}% | {elapsed_min}m elapsed | {today_tokens:,} tokens today]\")
else:
    print('=== PhysProof Usage Stats ===')
    src = '(from API)' if result['source'] == 'api' else '(estimated)'
    print(f\"5-hour utilization: {result['five_hour_pct']:.1f}% {src}\")
    print(f\"Budget remaining:   {result['budget_remaining_pct']:.1f}%\")
    print(f\"7-day utilization:  {result['seven_day_pct']:.1f}%\")
    if five_reset:
        print(f\"5-hour resets at:   {five_reset}\")
    print(f\"Session elapsed:    {elapsed_min} min\")
    print(f\"Today tokens:       {today_tokens:,}\")
" "$2"
}

# --- Main ---
API_RESULT=$(query_usage_api)

case "${1:-}" in
    --json)
        parse_usage "$API_RESULT" "json"
        ;;
    --oneline)
        parse_usage "$API_RESULT" "oneline"
        ;;
    *)
        parse_usage "$API_RESULT" "pretty"
        ;;
esac
