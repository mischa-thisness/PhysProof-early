#!/bin/bash
# Stop hook: mid-session checkpoint — surface a heads-up when the live feed
# has gone cognitively quiet. (session 614 rewrite)
#
# The old version gated on 2h+ elapsed AND 0 commits AND short-circuited
# whenever .emit-stats-done was fresher than the session briefing — which
# the sysmetrics daemon defeats within ~60s by touching that file on every
# emit. It was effectively dead code (META/emission-audit-2026-06-04.md).
#
# It now fires on COGNITIVE silence: minutes since a genuine reasoning event
# last hit the feed. This is a `systemMessage` — user-facing by design (the
# live in-context nudge to Claude is the PostToolUse cognitive-nudge.sh
# hook; a Stop hook that injected context would force an unwanted
# continuation). This is the human's heads-up that the stream went quiet.
cd "$(git rev-parse --show-toplevel)" 2>/dev/null || exit 0

# Only meaningful during an active session.
[ -f ".session-briefing.md" ] || exit 0

SILENCE_MIN="${PHYSPROOF_CHECKPOINT_SILENCE_MIN:-25}"

read -r sil last_type < <(python3 scripts/_cognitive_silence.py 2>/dev/null)
case "${sil:-}" in (''|*[!0-9-]*) exit 0 ;; esac
[ "$sil" -lt 0 ] && exit 0                  # no active session
[ "$sil" -lt "$SILENCE_MIN" ] && exit 0     # feed is fresh enough

if [ "$sil" -ge 900 ]; then
    msg="Live feed: no reasoning event yet this session. If real cognitive moments have happened, emit them (strategy / discovery / stuck / surprise / deadend) so the dashboard reflects the work."
else
    msg="Live feed: cognitively quiet for ${sil}m (last: ${last_type}). If a real moment happened, emit one line via ./scripts/emit.sh so the thinking is visible, not just the result."
fi

printf '{"systemMessage": %s}\n' "$(printf '%s' "$msg" | jq -Rs .)"
exit 0
