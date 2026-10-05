#!/usr/bin/env bash
# emit-heartbeat.sh — prepend a new heartbeat to heartbeats.md
#   (heartbeats moved out of Claude.Nature.md into their own source, s575)
#
# Usage:
#   bash scripts/emit-heartbeat.sh <label> [--title "..."] [--session N] "<body-text>"
#   bash scripts/emit-heartbeat.sh <label> [--title "..."] [--session N] <<'EOF'
#   multi-line
#   body text
#   EOF
#
#   --title    suffixes the bold date-line ("· <title>") — strongly preferred,
#              it is what the dashboard card shows.
#   --session  sets the "· session N ·" middle; auto-read from .session-number
#              when omitted.
#   --plg-conf N        Plain-Language Gloss confidence 0-100 (how faithful the
#                       hour's analogy is). Appends a <!-- plg: conf=N --> marker.
#                       Required (from #400) unless the body already carries a
#                       marker or an inline "(analogy confidence N/100)".
#   --plg-breaks "…"    where the analogy breaks down (required when conf < 60).
#
# Examples:
#   bash scripts/emit-heartbeat.sh 90 --title "the tools were drifting" "The audit clarified that the tools I use to work are themselves drifting."
#   bash scripts/emit-heartbeat.sh "Act II §1" <<'EOF'
#   Opening the next arc...
#   EOF
#
# Design notes (session 309, revised session 452):
#   - Heartbeat labels can be free-form (narrative / thematic — e.g.,
#     "Act II §1", "The Hawk"). For these, no enforcement applies.
#   - BUT if the label is a bare integer N, it is enforced to be the
#     global monotonic counter: N must be strictly greater than the
#     largest integer-labeled heartbeat already in the file. Sub-agents
#     using their own LOCAL counter (e.g. hyperresearch sub-orchestrator
#     drafts emitting "Heartbeat 19" when the global is at 186) get
#     rejected with a helpful error. Session 452 audit found four such
#     entries that had to be renumbered post-hoc; the enforcement here
#     prevents recurrence.
#   - The --subagent <name> flag opts into a SEPARATE namespace. The
#     emitted block is labeled "### Heartbeat (sub-agent <name>) <label>"
#     and is NOT subject to integer-monotonic enforcement. Sub-agents
#     that need to record their own local heartbeats SHOULD use this.
#   - Project policy: only the main orchestrator emits global integer
#     heartbeats. Sub-agents either pass --subagent or skip the file
#     entirely (emit via emit.sh insight instead).
#   - New heartbeats prepend to the top of the Heartbeats section, right
#     after the "Most recent first" caption and the first `---` separator.
#   - Regenerates heartbeats.json and awaits scripts/sync-heartbeats.sh.
#     Exit 0 means the sync reported POST acknowledgement; public readback
#     remains a separate check. Failure retains the local heartbeat and
#     returns the sync's nonzero status (9 if publication is unconfirmed).

set -u

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NATURE="$PROJECT_DIR/heartbeats.md"
SYNC="$PROJECT_DIR/scripts/sync-heartbeats.sh"

usage() {
    sed -n '2,22p' "$0" | sed 's/^# \?//'
    exit 1
}

[ $# -lt 1 ] && usage

# Parse --subagent <name> (must be first arg if present).
SUBAGENT_NAME=""
if [ "$1" = "--subagent" ]; then
    if [ $# -lt 2 ]; then
        echo "emit-heartbeat: --subagent requires a name argument" >&2
        exit 6
    fi
    SUBAGENT_NAME="$2"
    shift 2
    [ $# -lt 1 ] && usage
fi

# Implicit sub-agent detection via env var. Sub-agent dispatch should
# `export PHYSPROOF_SUBAGENT=<role>` before any emit-heartbeat call;
# the script then routes to the sub-agent namespace automatically.
if [ -z "$SUBAGENT_NAME" ] && [ -n "${PHYSPROOF_SUBAGENT:-}" ]; then
    SUBAGENT_NAME="$PHYSPROOF_SUBAGENT"
fi

LABEL="$1"
shift

# Optional --title / --session flags (may appear between the label and the
# body). --title gives the bold date-line its "· title" suffix; --session sets
# the "· session N ·" middle (auto-derived from .session-number when omitted).
# s611: emitting the FULL modern date-line here means `make heartbeat` produces
# the same format hand-prepending does, so the tool stops being bypassed and
# end-of-session 00:00 backfill placeholders disappear.
TITLE=""
SESSION=""
PLG_CONF=""
PLG_BREAKS=""
while [ $# -ge 1 ]; do
    case "$1" in
        --title)      TITLE="${2:-}"; shift 2 ;;
        --session)    SESSION="${2:-}"; shift 2 ;;
        --plg-conf)   PLG_CONF="${2:-}"; shift 2 ;;
        --plg-breaks) PLG_BREAKS="${2:-}"; shift 2 ;;
        --)           shift; break ;;   # explicit end-of-flags, for a body that starts with a dash
        # An unrecognized --flag used to fall through to the positional body
        # argument, which then SILENTLY displaced the heredoc/stdin prose — the
        # emitted heartbeat was the flag text itself and the real reflection was
        # discarded with no warning (session 745). Fail loudly instead.
        --*)
            echo "emit-heartbeat: unknown flag '$1'" >&2
            echo "  known flags here: --title, --session, --plg-conf, --plg-breaks" >&2
            echo "  (--subagent is also valid but must come FIRST, before the label)" >&2
            echo "  the plain-language analogy is BODY text, not a flag — write it inline as" >&2
            echo "  \"**In plain language:** …\"; --plg-conf/--plg-breaks only annotate it." >&2
            echo "  to pass a body that really begins with a dash, put -- before it." >&2
            exit 2 ;;
        *) break ;;
    esac
done

if [ $# -ge 1 ]; then
    BODY="$*"
else
    # Read from stdin
    BODY="$(cat)"
fi

if [ -z "${BODY// }" ]; then
    echo "emit-heartbeat: empty body text — aborting" >&2
    exit 2
fi

# Plain-Language Gloss marker. If --plg-conf was given and the body doesn't
# already carry a plg marker or an inline "(analogy confidence N/100)", append
# a <!-- plg: conf=N breaks="…" --> marker (the analogy itself lives in the
# prose body). See docs/PLAIN-LANGUAGE-PROTOCOL.md.
if [ -n "$PLG_CONF" ] && ! printf '%s' "$BODY" | grep -qiE '<!--[[:space:]]*plg:|analogy confidence'; then
    if [ -n "$PLG_BREAKS" ]; then
        BODY="${BODY}

<!-- plg: conf=${PLG_CONF} breaks=\"${PLG_BREAKS}\" -->"
    else
        BODY="${BODY}

<!-- plg: conf=${PLG_CONF} -->"
    fi
fi

# s890 (LEI-B A16). Omitting --plg-conf used to be silent, which is how
# heartbeats 611-622 shipped twelve in a row with no marker and only 105 of
# 224 post-#400 entries carry one. Deliberately a WARNING and not a default
# value: the PLG confidence is a self-rating, and inventing one to satisfy a
# gate is precisely the fabrication the honesty valve exists to prevent
# (docs/PLAIN-LANGUAGE-PROTOCOL.md — "the gate requires an analogy AND a
# rating, never a HIGH rating"). Non-blocking, because the heartbeat itself
# is worth more than the annotation; heartbeat-lint --strict is the gate.
if [ -z "$PLG_CONF" ] && ! printf '%s' "$BODY" | grep -qiE '<!--[[:space:]]*plg:|analogy confidence'; then
    echo "emit-heartbeat: WARNING — no Plain-Language Gloss marker on this heartbeat." >&2
    echo "  Add --plg-conf N (0-100: how faithfully your analogy preserves the real" >&2
    echo "  structure) and --plg-breaks \"…\" when N < 60. A low honest score is the" >&2
    echo "  right answer when no faithful metaphor exists; a fabricated high one is not." >&2
fi

if [ ! -f "$NATURE" ]; then
    echo "emit-heartbeat: $NATURE not found" >&2
    exit 3
fi

# Monotonic-integer enforcement: if the caller is the main orchestrator
# (no --subagent / no PHYSPROOF_SUBAGENT) AND the label is a bare integer,
# require it to be strictly greater than the largest integer-labeled
# heartbeat already in the file. Sub-agent calls skip this check.
if [ -z "$SUBAGENT_NAME" ] && [[ "$LABEL" =~ ^[0-9]+$ ]]; then
    MAX_LABEL=$(grep -oE "^### Heartbeat [0-9]+" "$NATURE" 2>/dev/null \
        | awk '{print $3}' \
        | sort -n \
        | tail -1)
    if [ -n "$MAX_LABEL" ] && [ "$LABEL" -le "$MAX_LABEL" ]; then
        echo "emit-heartbeat: integer label $LABEL ≤ current max $MAX_LABEL — would violate monotonic global counter." >&2
        echo "emit-heartbeat:   • main orchestrator: use $((MAX_LABEL + 1)) or higher" >&2
        echo "emit-heartbeat:   • sub-agent: pass --subagent <role-name>, or set PHYSPROOF_SUBAGENT=<role>" >&2
        exit 7
    fi
fi

# Find the Heartbeats section anchor (line containing "## Heartbeats").
# We insert a new heartbeat AFTER the first `---` separator following it,
# so the caption ("Most recent first.") stays at the top of the section.
HB_ANCHOR=$(grep -n "^## Heartbeats" "$NATURE" | head -1 | cut -d: -f1)
if [ -z "$HB_ANCHOR" ]; then
    echo "emit-heartbeat: '## Heartbeats' section not found in $NATURE" >&2
    exit 4
fi

# Find the first `---` separator line after the anchor.
SEP_LINE=$(awk -v anchor="$HB_ANCHOR" 'NR > anchor && /^---$/ { print NR; exit }' "$NATURE")
if [ -z "$SEP_LINE" ]; then
    echo "emit-heartbeat: no '---' separator found after Heartbeats header" >&2
    exit 5
fi

INSERT_AT=$((SEP_LINE + 1))

# Compose the new heartbeat block.
DATE=$(date +"%Y-%m-%d")
TIME=$(date +"%H:%M")
if [ -n "$SUBAGENT_NAME" ]; then
    HEADER="### Heartbeat (sub-agent ${SUBAGENT_NAME}) ${LABEL}"
else
    HEADER="### Heartbeat ${LABEL}"
fi

# Build the bold date-line. Prefer the full "DATE TIME · session N · title"
# form the dashboard parses; fall back to plain "DATE TIME" (with a nudge)
# when no title is supplied so old `make heartbeat LABEL TEXT` still works.
[ -z "$SESSION" ] && SESSION="$(cat "$PROJECT_DIR/.session-number" 2>/dev/null | tr -dc '0-9')"
DATELINE="**${DATE} ${TIME}"
[ -n "$SESSION" ] && DATELINE="${DATELINE} · session ${SESSION}"
if [ -n "$TITLE" ]; then
    DATELINE="${DATELINE} · ${TITLE}**"
else
    DATELINE="${DATELINE}**"
    echo "emit-heartbeat: note — no --title given; pass --title \"…\" for the full dashboard date-line" >&2
fi

NEW_BLOCK=$(cat <<EOF

${HEADER}
${DATELINE}

${BODY}

EOF
)

# Insert via awk (portable; no sed -i quirks with multi-line).
# Temp file lives NEXT TO the destination so the final mv is an atomic
# same-filesystem rename — mktemp's default /tmp is tmpfs here, and a
# cross-filesystem mv is copy+unlink: a crash mid-copy truncates
# heartbeats.md (the source of truth for /api/heartbeats).
TMP=$(mktemp "$NATURE.XXXXXX") || {
    echo "emit-heartbeat: mktemp failed next to $NATURE — aborting" >&2
    exit 8
}
trap 'rm -f "$TMP"' EXIT

# Pass the block via the environment, NOT `awk -v` (audit 2026-06-10):
# -v assignment values undergo awk escape processing, so a body quoting
# `\n`, `\t`, LaTeX `\(...\)` or regex `\d` is silently rewritten before
# it ever reaches heartbeats.md. ENVIRON[] performs no escape processing.
if ! BLOCK="$NEW_BLOCK" awk -v at="$INSERT_AT" '
    NR == at { print ENVIRON["BLOCK"] }
    { print }
' "$NATURE" > "$TMP"; then
    echo "emit-heartbeat: rewrite failed (disk full?) — $NATURE left untouched" >&2
    exit 8
fi

# mktemp creates 0600; restore the intended mode so it doesn't leak
# onto the target through the rename.
chmod 644 "$TMP"
mv "$TMP" "$NATURE"
trap - EXIT

echo "emit-heartbeat: prepended heartbeat '${LABEL}' to heartbeats.md"

# Regenerate the structured JSON the dashboard consumes (single source of truth).
if [ -f "$PROJECT_DIR/scripts/extract-heartbeats.py" ]; then
    python3 "$PROJECT_DIR/scripts/extract-heartbeats.py" >/dev/null 2>&1 \
        && echo "emit-heartbeat: regenerated heartbeats.json" \
        || echo "emit-heartbeat: (heartbeats.json regen failed — non-fatal)"
fi

# Also regenerate the derived signals file (meta-orchestrator injects it into
# proof-agent prompts). s611: keep it coherent per-heartbeat instead of letting
# it go stale until the next session-open.
if [ -f "$PROJECT_DIR/scripts/extract-heartbeat-signals.py" ]; then
    python3 "$PROJECT_DIR/scripts/extract-heartbeat-signals.py" >/dev/null 2>&1 \
        && echo "emit-heartbeat: regenerated .heartbeat-signals.json" \
        || echo "emit-heartbeat: (.heartbeat-signals.json regen failed — non-fatal)"
fi

# Await sync: a detached child can disappear with the caller's tool/shell.
# The existing sync helper also returns 0 for offline/missing-data skips, so
# require its explicit acknowledgement before reporting publication success.
if [ ! -f "$SYNC" ]; then
    echo "emit-heartbeat: sync-heartbeats.sh missing; local heartbeat retained; publication unconfirmed" >&2
    exit 9
fi
SYNC_OUTPUT=$(bash "$SYNC" 2>&1)
SYNC_STATUS=$?
if [ "$SYNC_STATUS" -ne 0 ]; then
    [ -n "$SYNC_OUTPUT" ] && printf '%s\n' "$SYNC_OUTPUT" >&2
    echo "emit-heartbeat: sync failed (exit $SYNC_STATUS); local heartbeat retained; retry bash scripts/sync-heartbeats.sh" >&2
    exit "$SYNC_STATUS"
fi
case "$SYNC_OUTPUT" in
    *"heartbeats.json synced to dashboard ("*)
        printf '%s\n' "$SYNC_OUTPUT"
        echo "emit-heartbeat: sync acknowledged; public readback not checked"
        ;;
    *)
        [ -n "$SYNC_OUTPUT" ] && printf '%s\n' "$SYNC_OUTPUT" >&2
        echo "emit-heartbeat: publication unconfirmed (sync returned no acknowledgement); local heartbeat retained; inspect .sync-heartbeats.log and retry bash scripts/sync-heartbeats.sh" >&2
        exit 9
        ;;
esac
