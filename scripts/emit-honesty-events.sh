#!/bin/bash
# emit-honesty-events.sh — Emit honest-count findings to the live feed.
#
# Runs after `classify-proof-kind.py` finishes (both at session start and
# session end). Emits:
#   - `pipeline_step honesty` — always — current bucket counts
#   - `insight honest_count_shift` — when genuine count moved since last session
#   - `axiom_alarm session_NNN` — when silent axiom-discharged count grew
#   - `note specified_new` — when new conditional-form theorems appeared
#   - `note vacuous_new` — when new exfalso/vacuous findings appeared
#
# Previous-session snapshot lives at `.proof-kind-summary.prev.json`.
# Session number passed in as $1 (default: computed from journal count).
#
# Usage:
#   bash scripts/emit-honesty-events.sh [SESSION_NUM]

set -u
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

SESSION_NUM="${1:-}"
if [ -z "$SESSION_NUM" ]; then
    SESSION_NUM=$(ls -1 JOURNAL/session-*.md 2>/dev/null \
        | sed 's|JOURNAL/session-0*||; s|\.md$||' \
        | grep -E '^[0-9]+$' | sort -n | tail -1 || echo 0)
fi
SESSION_ID=$(printf 'session_%03d' "${SESSION_NUM:-0}")

if [ ! -f .proof-kind-summary.json ]; then
    # Nothing to emit
    exit 0
fi

# Parse current counts
read -r gen spec axd vac stuck silent_axd silent_spec silent_vac total headline <<EOF
$(python3 -c "
import json
try:
    d = json.load(open('.proof-kind-summary.json'))
    c = d.get('counts', {})
    s = d.get('silent_findings', {})
    print(c.get('genuine',0), c.get('specified',0), c.get('axiom_discharged',0),
          c.get('vacuous',0), c.get('stuck',0),
          s.get('axiom_discharged',0), s.get('specified',0), s.get('vacuous',0),
          d.get('total_declarations',0), d.get('headline_done',0))
except Exception:
    print('0 0 0 0 0 0 0 0 0 0')
")
EOF

# Parse previous counts if snapshot exists
prev_exists=0
if [ -f .proof-kind-summary.prev.json ]; then
    read -r prev_gen prev_spec prev_axd prev_vac prev_stuck prev_silent_axd prev_silent_spec prev_silent_vac prev_total prev_headline <<EOF
$(python3 -c "
import json
try:
    d = json.load(open('.proof-kind-summary.prev.json'))
    c = d.get('counts', {})
    s = d.get('silent_findings', {})
    print(c.get('genuine',0), c.get('specified',0), c.get('axiom_discharged',0),
          c.get('vacuous',0), c.get('stuck',0),
          s.get('axiom_discharged',0), s.get('specified',0), s.get('vacuous',0),
          d.get('total_declarations',0), d.get('headline_done',0))
except Exception:
    print('0 0 0 0 0 0 0 0 0 0')
")
EOF
    prev_exists=1
fi

# ── Always: current bucket counts as pipeline telemetry ──
bash scripts/emit.sh pipeline_step "honesty" \
    "counts: ${gen}g / ${spec}s / ${axd}a / ${vac}v (+${silent_axd} silent-axd, ${stuck} stuck)" \
    2>/dev/null || true

# ── Only if we have a prior snapshot, emit deltas ──
if [ "$prev_exists" -eq 1 ]; then
    d_gen=$((gen - prev_gen))
    d_spec=$((spec - prev_spec))
    d_axd=$((axd - prev_axd))
    d_vac=$((vac - prev_vac))
    d_silent_axd=$((silent_axd - prev_silent_axd))
    d_silent_spec=$((silent_spec - prev_silent_spec))
    d_silent_vac=$((silent_vac - prev_silent_vac))

    # Genuine count shift — insight event
    if [ "$d_gen" -ne 0 ]; then
        sign=$([ "$d_gen" -gt 0 ] && echo "+" || echo "")
        bash scripts/emit.sh insight "honest_count_shift" \
            "genuine proofs: ${prev_gen} -> ${gen} (${sign}${d_gen} this session)" \
            2>/dev/null || true
    fi

    # Silent axiom-discharged grew — that's an alarm
    if [ "$d_silent_axd" -gt 0 ]; then
        bash scripts/emit.sh axiom_alarm "$SESSION_ID" \
            "silent axiom-discharged theorems grew: ${prev_silent_axd} -> ${silent_axd} (+${d_silent_axd}). These theorems are not tracked in sorry-db but detect-axiom-discharge.py sees them." \
            2>/dev/null || true
    fi

    # New specified (conditional-form) theorems — note event
    if [ "$d_spec" -gt 0 ]; then
        bash scripts/emit.sh note "conditional_form_new" \
            "+${d_spec} new conditional-form theorem(s) in sorry-db (now ${spec}). They take the conclusion as a hypothesis and tuple-project." \
            2>/dev/null || true
    fi

    # New vacuous findings — high-severity note
    if [ "$d_vac" -gt 0 ] || [ "$d_silent_vac" -gt 0 ]; then
        total_new_vac=$((d_vac + d_silent_vac))
        bash scripts/emit.sh note "vacuous_new" \
            "+${total_new_vac} new vacuous theorem(s) detected (exfalso on false hypothesis, or True conclusion). REVIEW." \
            2>/dev/null || true
    fi

    # Tracked axiom-discharged grew — quieter, insight
    if [ "$d_axd" -gt 0 ]; then
        bash scripts/emit.sh insight "axiom_discharge_grew" \
            "+${d_axd} new axiom-discharged theorem(s) in sorry-db (now ${axd}). Body is one axiom invocation." \
            2>/dev/null || true
    fi
else
    # First snapshot — emit a milestone so the dashboard shows the baseline
    bash scripts/emit.sh milestone "$SESSION_ID" \
        "honest-count baseline: ${gen} genuine / ${spec} specified / ${axd} axiom-discharged / ${vac} vacuous / ${stuck} stuck (of ${total} declarations)" \
        2>/dev/null || true
fi

# ── Snapshot current for next session ──
cp .proof-kind-summary.json .proof-kind-summary.prev.json 2>/dev/null || true
