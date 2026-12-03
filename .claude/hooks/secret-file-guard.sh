#!/bin/bash
# PreToolUse hook on Bash (Claude Code and Codex): refuse a command that names
# a local credential file (audit 2026-11, SEC-4).
#
# .env holds the dashboard sync key, Home Assistant token, API keys and
# Cloudflare tokens; ~/.config/physproof/deploy.env and
# ~/.claude/.credentials.json hold deploy and login tokens. An agent session
# that has been steered by injected text should not be able to print them.
# Scripts that need a key read it themselves (scripts/_dotenv.sh), so an agent
# never has to open these files directly. Claude Code's Read tool is covered by
# the permissions.deny rules in .claude/settings.json; this hook covers shell
# commands, which is the only file access Codex has.
#
# Best effort, not a sandbox: a command can still reach a file through a
# variable or a glob. .env.example and other .env.* templates are allowed.
#
# Reads stdin JSON with tool_input.command; prints a block decision or nothing.

input=$(cat)
if command -v jq >/dev/null 2>&1; then
    cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
else
    # No jq: match against the raw JSON rather than let the guard fail open.
    cmd=$input
fi
[ -n "$cmd" ] || exit 0

# A path component that is exactly .env / .env.local / deploy.env /
# .credentials.json (not .env.example, .envrc, .venv, _dotenv.sh, os.environ).
if printf '%s' "$cmd" | grep -Eq '(^|[^A-Za-z0-9_.-])(\.env(\.local)?|deploy\.env|\.credentials\.json)($|[^A-Za-z0-9_.-])'; then
    echo '{"decision": "block", "reason": "This command names a local credential file (.env, deploy.env or .credentials.json). Agents do not read these files: the scripts load the single key they need themselves (scripts/_dotenv.sh). Use .env.example for the list of key names, or ask the owner to check the value."}'
    exit 0
fi

# Allow everything else
