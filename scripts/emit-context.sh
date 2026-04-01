#!/bin/bash
# emit-context.sh — Emit current session context window usage to the live dashboard
#
# Reads context from Claude Code's JSONL session files (the last assistant
# message's usage.input_tokens + cache_read + cache_creation = context size).
#
# Usage:
#   ./scripts/emit-context.sh                  # auto-detect from JSONL (preferred)
#   ./scripts/emit-context.sh <used> <total>   # manual override
#
# The dashboard renders this as a progress bar in the live feed.

set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$DIR")"
SESSION_BASE="$HOME/.claude/projects/-home-mischa-projects-PhysProof"
CONTEXT_MAX=1000000  # 1M context window

# If explicit values provided, use them directly
if [ -n "${1:-}" ] && [ -n "${2:-}" ]; then
    exec "$DIR/emit.sh" context "" "${1}/${2}"
fi

# Auto-detect from JSONL files
RESULT=$(python3 -c "
import json, os, glob, sys

base = '$SESSION_BASE'
max_ctx = $CONTEXT_MAX

# Find the most recently modified main session JSONL
main_files = sorted(glob.glob(f'{base}/*.jsonl'), key=os.path.getmtime, reverse=True)
if not main_files:
    print('0/0')
    sys.exit(0)

current_session = main_files[0]
session_id = os.path.basename(current_session).replace('.jsonl', '')

def get_last_context(path):
    \"\"\"Get context size from last assistant message's usage data.\"\"\"
    last_usage = None
    try:
        with open(path) as f:
            for line in f:
                d = json.loads(line)
                if d.get('type') == 'assistant' and 'message' in d:
                    msg = d['message']
                    if isinstance(msg, dict) and 'usage' in msg:
                        last_usage = msg['usage']
    except:
        pass
    if last_usage:
        return (last_usage.get('input_tokens', 0)
                + last_usage.get('cache_read_input_tokens', 0)
                + last_usage.get('cache_creation_input_tokens', 0))
    return 0

# Main session context
main_ctx = get_last_context(current_session)

# Active subagents for this session
sub_dir = f'{base}/{session_id}/subagents'
agent_contexts = []
if os.path.isdir(sub_dir):
    for f in os.listdir(sub_dir):
        if f.endswith('.jsonl'):
            agent_path = f'{sub_dir}/{f}'
            # Only count agents modified in the last 30 minutes (active)
            age_s = os.time() - os.path.getmtime(agent_path) if hasattr(os, 'time') else 0
            try:
                import time
                age_s = time.time() - os.path.getmtime(agent_path)
            except:
                age_s = 0
            ctx = get_last_context(agent_path)
            active = age_s < 1800  # 30 min
            agent_contexts.append((f, ctx, active))

# Colony context = main + all active subagents
active_agents = [c for _, c, a in agent_contexts if a and c > 0]
colony_ctx = main_ctx + sum(active_agents)
colony_max = max_ctx * (1 + len(active_agents))  # each agent has its own 1M

# Output: used/total for the colony
print(f'{colony_ctx}/{colony_max}')
" 2>/dev/null)

if [ -z "$RESULT" ] || [ "$RESULT" = "0/0" ]; then
    exit 0
fi

exec "$DIR/emit.sh" context "" "$RESULT"
