#!/bin/bash
# PostToolUse hook on Edit|Write — the LIVE cognitive nudge (session 614).
#
# The audit (META/emission-audit-2026-06-04.md) found the root cause of the
# silent feed is structural: emission is voluntary and NOTHING prompts a
# cognitive emit during work. The only nudge that existed (the Stop hook)
# spoke to the user, not Claude (systemMessage), and self-disabled within
# 60s. This hook is the missing lever: when a PROOF FILE changes and the
# live feed has gone quiet, it injects ONE line into Claude's context (via
# hookSpecificOutput.additionalContext — the channel Claude actually reads)
# inviting exactly one cognitive emit. Rate-limited so it nudges at most
# once per ~10 min, and only when there is plausibly something to say.
#
# Input:  JSON on stdin with .tool_input.file_path
# Output: {"hookSpecificOutput":{"hookEventName":"PostToolUse","additionalContext":"..."}}
# Never blocks (PostToolUse runs after the tool); always exits 0.

input=$(cat)

# Opt-out: PHYSPROOF_COGNITIVE_NUDGE=0 disables (default on).
[ "${PHYSPROOF_COGNITIVE_NUDGE:-1}" = "0" ] && exit 0

file=$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -z "$file" ] && exit 0

# Proof files only — editing docs/scripts/dashboard is not the moment to
# nudge a proof-reasoning emit.
case "$file" in
    *.lean) ;;
    *) exit 0 ;;
esac

root=$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null) \
    || root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$root" 2>/dev/null || exit 0

# Rate-limit: at most one nudge per RATE_MIN minutes (per repo). Tunable.
RATE_MIN="${PHYSPROOF_NUDGE_RATE_MIN:-10}"
marker="/tmp/physproof-cognitive-nudge.$(printf '%s' "$root" | md5sum | cut -c1-12)"
if [ -f "$marker" ]; then
    age=$(( ( $(date +%s) - $(stat -c%Y "$marker" 2>/dev/null || echo 0) ) / 60 ))
    [ "$age" -lt "$RATE_MIN" ] && exit 0
fi

# How long since the last GENUINE cognitive emit this session?
sil=$(python3 scripts/_cognitive_silence.py --minutes 2>/dev/null)
case "$sil" in (''|*[!0-9-]*) exit 0 ;; esac   # no active session / parse fail
[ "$sil" -lt 0 ] && exit 0

# SILENCE_MIN: nudge only after a genuine quiet stretch. 999 = nothing
# cognitive emitted yet this session (also worth a nudge once warmed up).
SILENCE_MIN="${PHYSPROOF_NUDGE_SILENCE_MIN:-12}"
[ "$sil" -lt "$SILENCE_MIN" ] && exit 0

touch "$marker" 2>/dev/null || true

base=$(basename "$file")
if [ "$sil" -ge 900 ]; then
    when="no reasoning has hit the live feed yet this session"
else
    when="the live feed has had no reasoning event in ${sil}m"
fi

msg="Live-feed nudge: you edited ${base} and ${when}. If a real moment just happened, emit ONE line so the dashboard shows the thinking, not just the result: ./scripts/emit.sh <type> <target> \"...\".  High-value types: surprise (\"expected X, got Y\"), deadend (an approach you abandoned + why), stuck (the actual blocker), discovery, strategy, connection, calibration. Aliases: hard / aha / think. Emit only if genuine — skip if there is nothing real to say."

# Emit nothing to stdout except the context-injection JSON.
jq -cn --arg ctx "$msg" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:$ctx}}'
exit 0
