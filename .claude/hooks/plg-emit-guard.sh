#!/bin/bash
# PreToolUse hook on Bash: block a live-feed emit of a Plain-Language-Gloss
# type that carries no gloss confidence.
#
# WHY (s912). The PLG is a hard 100%-coverage surface
# (docs/PLAIN-LANGUAGE-PROTOCOL.md), but emit.sh only WARNS at emit time and
# the activity log is append-only, so a glossless event is permanent. The
# same lapse recurred in s848, s849, s904 and s911 — each time with a memory
# note in context that says exactly this (feedback_emit_needs_plg_always).
# A note is read at session start and does not fire at use time; a hook
# fires at use time. This one sees only commands the agent types into the
# Bash tool, so lifecycle scripts that call emit.sh internally are untouched.
#
# RULE. A command that invokes scripts/emit.sh with a type in
# emission-schema.py's PLG_REQUIRED_TYPES (proved, milestone, discovery,
# insight, connection, counterexample) or an alias that maps onto one
# (aha -> discovery, think -> insight) must carry `--plg-conf N`
# (both accepted forms need it: "<formal> || <analogy>" --plg-conf N, or
# --plg "<analogy>" --plg-conf N). An SVG payload is a figure, not prose,
# and is exempt. Bypass for a deliberate case: PHYSPROOF_PLG_GUARD=0.
#
# Self-test: bash .claude/hooks/plg-emit-guard.sh --self-test

decide() {
    python3 - "$1" <<'PY'
import json, re, sys
cmd = sys.argv[1]
TYPES = r"(proved|milestone|discovery|insight|connection|counterexample|aha|think)"
pat = re.compile(r"(?:^|[\s;&|(])(?:\./)?(?:scripts/)?emit\.sh\s+" + TYPES + r"\b")
hits = [m for m in pat.finditer(cmd)]
if not hits:
    sys.exit(0)
bad = []
for m in hits:
    # the invocation runs to the next unquoted command separator; approximate
    # with the text up to the next emit.sh call or end of command
    nxt = pat.search(cmd, m.end())
    seg = cmd[m.start(): nxt.start() if nxt else len(cmd)]
    if "<svg" in seg:
        continue
    if re.search(r"--plg-conf\s+\d+", seg):
        continue
    bad.append(m.group(1))
if bad:
    reason = ("Live-feed emit of type(s) " + ", ".join(sorted(set(bad))) +
              " has no Plain-Language Gloss confidence. Add the everyday analogy and "
              "its rating with the flag OUTSIDE the quotes: "
              "./scripts/emit.sh TYPE TARGET \"<formal> || <analogy>\" --plg-conf N "
              "(docs/PLAIN-LANGUAGE-PROTOCOL.md). The activity log is append-only, so a "
              "glossless event cannot be repaired afterwards. Bypass deliberately with "
              "PHYSPROOF_PLG_GUARD=0.")
    print(json.dumps({"decision": "block", "reason": reason}))
PY
}

if [ "$1" = "--self-test" ]; then
    fail=0
    check() { # expect(block|pass) command
        out=$(decide "$2")
        if [ "$1" = block ] && [ -z "$out" ]; then echo "FAIL (should block): $2"; fail=1; fi
        if [ "$1" = pass ] && [ -n "$out" ]; then echo "FAIL (should pass): $2"; fail=1; fi
    }
    check block './scripts/emit.sh discovery foo "found a lemma"'
    check block 'cd /x && ./scripts/emit.sh proved bar "closed it || like a door" 2>&1 | tail -1'
    check block 'bash scripts/emit.sh aha t "x"'
    check pass  './scripts/emit.sh discovery foo "found || like a key" --plg-conf 80'
    check pass  './scripts/emit.sh strategy foo "plan"'
    check pass  './scripts/emit.sh insight t "<svg viewBox=\"0 0 900 70\"></svg>"'
    check pass  'grep -n "scripts/emit.sh proved" docs/x.md'
    check block './scripts/emit.sh calibration a "x || y" --plg-conf 70; ./scripts/emit.sh insight b "no gloss"'
    [ "$fail" = 0 ] && echo "plg-emit-guard self-test: all 8 cases pass"
    exit $fail
fi

[ "${PHYSPROOF_PLG_GUARD:-1}" = "0" ] && { cat >/dev/null; exit 0; }
input=$(cat)
cmd=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -z "$cmd" ] && exit 0
case "$cmd" in
    *emit.sh*) decide "$cmd" ;;
esac
exit 0
