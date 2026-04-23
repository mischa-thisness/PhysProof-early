#!/usr/bin/env bash
# Called by Claude after ingesting the session briefing.
# Creates a flag file used as a convention gate (checked by Claude, not by a hook).
#
# Usage: bash scripts/mark-briefing-ingested.sh
#
# This should be called after:
# 1. Reading briefing metadata, sorry progress, session history synthesis (~600 lines)
# 2. Running the 6-dimension audit (build check, vacuous scan, axiom grep)
# 3. Reading specific target files relevant to chosen proof targets

set -euo pipefail

FLAGFILE=".briefing-ingested"

if [ ! -f ".session-briefing.md" ]; then
    echo "ERROR: No .session-briefing.md found. Run 'make session' first."
    exit 1
fi

LINES=$(wc -l < .session-briefing.md)
echo "Session briefing: ${LINES} lines"
echo "Creating flag: ${FLAGFILE}"
date -Iseconds > "${FLAGFILE}"
echo "Briefing ingestion confirmed at $(cat ${FLAGFILE})"

# Seed a generic session-plan strategy event so every session begins with at
# least one thinking-class emission. Claude should follow up with more
# specific strategy / question / connection events as decisions are made.
# Session 269: guarantees the creative-event stream opens on briefing ingest.
SESSION_NUM="$(cat .session-number 2>/dev/null || date +%y%m%d)"
PLAN_TEXT="session ${SESSION_NUM}: briefing ingested; specific strategy events to follow as work begins"
bash scripts/emit.sh strategy "session_${SESSION_NUM}" "${PLAN_TEXT}" 2>/dev/null || true

echo ""
echo "CREATIVE EMISSION REMINDER (compliance target: 10 thinking + 15 activity / session):"
echo "  emit.sh strategy <target> \"...\"       — declare approach before acting"
echo "  emit.sh discovery <target> \"...\"      — found key lemma / structure"
echo "  emit.sh pivot <target> \"...\"          — strategy failed, switching"
echo "  emit.sh stuck <target> \"...\"          — hit hard blocker"
echo "  emit.sh counterexample <target> \"...\" — statement is false"
echo "  emit.sh wrong <target> \"...\"          — was wrong, learned"
echo "  emit.sh question <target> \"...\"       — right question to ask"
echo "  emit.sh connection <target> \"...\"     — cross-domain link"
echo "  emit.sh pattern <target> \"...\"        — reusable approach"
echo "  emit.sh struggle <target> \"...\"       — audience-facing friction"
echo "  emit.sh explain <target> \"...\" 1      — physics intuition, depth 1"
echo ""
echo "You may now launch agents."
