#!/usr/bin/env python3
"""
emission-schema.py — Event payload schema validation for emit.sh.

Defines required/optional fields per event type and validates payloads.
Called by emit.sh before pushing events. On violation, returns exit 1
and prints a warning (event still emits for backward compatibility).

Usage:
  echo '{"type":"proved","target":"foo","message":"bar"}' | python3 scripts/emission-schema.py
  python3 scripts/emission-schema.py --list          # list all event types
  python3 scripts/emission-schema.py --docs          # schema documentation
"""

import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    import plg_lib
except ImportError:
    plg_lib = None

# Cognitive / result events that should carry a Plain-Language Gloss (an
# everyday-objects analogy + a self-rated confidence). Advisory at emit time;
# coverage is enforced once at session close (emission-compliance.py). See
# docs/PLAIN-LANGUAGE-PROTOCOL.md.
PLG_REQUIRED_TYPES = {
    'proved', 'milestone', 'discovery', 'insight', 'connection', 'counterexample',
}

# ── Schema definitions ──────────────────────────────────────────────
# Each type: { required: [fields], optional: [fields], constraints: {field: rule} }

# Session 310: `deprecated` marks types kept for backward compatibility
# but not in the primary protocol table. emit.sh warns once per process
# when a deprecated type fires (non-fatal).
EVENT_SCHEMAS = {
    # ── Manual activity events ──
    'proved': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'target': {'min_len': 1, 'max_len': 120},
            'message': {'min_len': 10,
                        'hint': 'Include the key insight, not just the name'},
        },
    },
    'strategy': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'Name the approach, not just "working on X"'},
        },
    },
    'pivot': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'Explain WHY you pivoted and what you switched to'},
        },
    },
    'stuck': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 5},
        },
    },
    'insight': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10},
        },
    },
    'discovery': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10},
        },
    },
    'milestone': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 5},
        },
    },
    'pattern': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'Name the pattern and when it applies'},
        },
    },
    'translation': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
        'deprecated': 'session 310 — use `connection` instead (0 uses in S260–S309)',
    },
    'counterexample': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'State the concrete counterexample, not just "X is false"'},
        },
    },
    # ── Session 614: capture currently-invisible cognition ──
    # The audit (META/emission-audit-2026-06-04.md) found ZERO events across
    # 226 cognitive emissions that named a surprise, a corrected prediction,
    # or an abandoned approach. These two types exist to make that visible —
    # a surprise is the purest evidence of a mind updating; a dead-end shows
    # a proof was hard-won, not frictionless.
    'surprise': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 15,
                        'hint': 'Template: "Expected X, got Y" — say what you predicted and what actually happened'},
        },
    },
    'deadend': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 15,
                        'hint': 'Name the approach you abandoned, the concrete reason it failed, and the cost'},
        },
    },
    # `figure` is the decoration channel: auto-celebration cards, briefing
    # strips, and other SVG-only payloads route here so they stop diluting
    # the cognitive `insight` stream (the audit found 79% of `insight`
    # events were content-free SVG). Not counted as cognitive.
    'figure': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'axiom_alarm': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
        'deprecated': 'session 310 — use `stuck` (or `discovery` if positive)',
    },
    'difficulty_revision': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
        'deprecated': 'session 310 — use `calibration` instead',
    },
    'attempt': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'code': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'dependency': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'struggle': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'Show the friction, make it real'},
        },
        'deprecated': 'session 310 — use `stuck` with a named blocker',
    },
    'explain': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10},
        },
    },
    'connection': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'wrong': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {
            'message': {'min_len': 10,
                        'hint': 'Say what you got wrong and what you learned'},
        },
        'deprecated': 'session 310 — use `calibration` instead (1 use in S260–S309)',
    },
    'question': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
        'deprecated': 'session 310 — use `connection` instead (2 uses in S260–S309)',
    },
    'calibration': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'hypothesis': {
        'required': ['target', 'message'],
        'optional': ['depth'],
        'constraints': {},
    },
    'note': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },

    # ── Auto/pipeline events ──
    'session_start': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'session_end': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'build': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'error': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'lakebuild': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },
    'pipeline_step': {
        'required': ['message'],
        'optional': ['target', 'depth'],
        'constraints': {},
    },

    # ── Gauge/telemetry events ──
    'context': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
    'limits': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
    'sysmetrics': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
    'vitals': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
    'inverter': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },

    # ── New system events ──
    'compliance': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
    'freshness': {
        'required': ['message'],
        'optional': ['target'],
        'constraints': {},
    },
}


def validate_event(payload):
    """Validate an event payload against its schema.

    Returns (is_valid, warnings: list[str], errors: list[str]).
    """
    warnings = []
    errors = []

    if not isinstance(payload, dict):
        return False, [], ["Payload is not a JSON object"]

    event_type = payload.get('type', '')
    if not event_type:
        return False, [], ["Missing 'type' field"]

    # Identity is optional for historical events, explicit for new emit.sh
    # payloads. Never derive session/agent from prose or a target spelling.
    for field in ('event_id', 'session_id', 'investigation_id'):
        if field in payload and (not isinstance(payload[field], str)
                                 or not re.fullmatch(r'[A-Za-z0-9][A-Za-z0-9._-]{0,127}', payload[field])):
            errors.append(f"Invalid explicit {field}")
    if 'agent' in payload and (not isinstance(payload['agent'], str) or not payload['agent'].strip()):
        errors.append('Invalid explicit agent')

    schema = EVENT_SCHEMAS.get(event_type)
    if schema is None:
        warnings.append(f"Unknown event type '{event_type}' -- no schema defined")
        return not errors, warnings, errors

    # Session 310: surface deprecation notices to the caller (non-fatal).
    if schema.get('deprecated'):
        warnings.append(f"Type '{event_type}' is deprecated — {schema['deprecated']}")

    # Check required fields
    for field in schema['required']:
        val = payload.get(field, '')
        if not val and val != 0:
            errors.append(f"Missing required field '{field}' for type '{event_type}'")

    # Session 614: an `insight` whose message is essentially just an <svg>
    # payload (the auto-celebration pattern) carries no reasoning. Steer it
    # to `figure` so the cognitive stream stays honest.
    if event_type == 'insight':
        msg = str(payload.get('message', ''))
        svg_i = msg.find('<svg')
        if svg_i >= 0:
            prose = (msg[:svg_i] + msg.split('</svg>')[-1]).strip()
            # strip an [EXPLAIN]...[/EXPLAIN] block — that's teaching, not the headline
            prose = re.sub(r'\[EXPLAIN\].*?\[/EXPLAIN\]', '', prose, flags=re.S).strip()
            if len(prose) < 40:
                warnings.append(
                    "insight is SVG-only — add a one-line finding the picture "
                    "depicts, or emit as `figure` (decoration is not cognition)")

    # Plain-Language Gloss advisory (cognitive/result events). Warn — never
    # error — when a required-type event ships without an analogy, or with an
    # analogy that fails the shared plg_lib rule (missing confidence, or
    # confidence < 60 with no 'breaks down where').
    if event_type in PLG_REQUIRED_TYPES:
        analogy = str(payload.get('analogy', '')).strip()
        if not analogy:
            warnings.append(
                "no plain-language analogy — add --plg \"<everyday metaphor>\" "
                "--plg-conf N (or '<formal> || <analogy>'); see "
                "docs/PLAIN-LANGUAGE-PROTOCOL.md")
        elif plg_lib is not None:
            plg = {'text': analogy,
                   'confidence': payload.get('analogy_conf'),
                   'breaks': payload.get('analogy_breaks')}
            ok_plg, reasons = plg_lib.validate_plg(plg)
            if not ok_plg:
                warnings.append("analogy gloss incomplete — " + "; ".join(reasons))

    # Check constraints
    for field, rules in schema.get('constraints', {}).items():
        val = payload.get(field, '')
        if not val:
            continue

        if 'min_len' in rules and len(str(val)) < rules['min_len']:
            hint = rules.get('hint', '')
            msg = f"Field '{field}' too short ({len(str(val))} < {rules['min_len']})"
            if hint:
                msg += f" -- {hint}"
            warnings.append(msg)

        if 'max_len' in rules and len(str(val)) > rules['max_len']:
            warnings.append(f"Field '{field}' too long ({len(str(val))} > {rules['max_len']})")

    is_valid = len(errors) == 0
    return is_valid, warnings, errors


def main():
    parser = argparse.ArgumentParser(description='Event payload schema validation')
    parser.add_argument('--list', action='store_true', help='List all event types')
    parser.add_argument('--docs', action='store_true', help='Schema documentation')
    args = parser.parse_args()

    if args.list:
        for t in sorted(EVENT_SCHEMAS.keys()):
            s = EVENT_SCHEMAS[t]
            print(f"  {t:25s}  required: {', '.join(s['required'])}")
        return

    if args.docs:
        for t in sorted(EVENT_SCHEMAS.keys()):
            s = EVENT_SCHEMAS[t]
            print(f"\n  {t}:")
            print(f"    Required: {', '.join(s['required'])}")
            print(f"    Optional: {', '.join(s.get('optional', []))}")
            for field, rules in s.get('constraints', {}).items():
                parts = []
                if 'min_len' in rules:
                    parts.append(f"min={rules['min_len']}")
                if 'max_len' in rules:
                    parts.append(f"max={rules['max_len']}")
                if 'hint' in rules:
                    parts.append(rules['hint'])
                print(f"    {field}: {', '.join(parts)}")
        return

    # Read payload from stdin
    try:
        raw = sys.stdin.read().strip()
        if not raw:
            sys.exit(0)
        payload = json.loads(raw)
    except json.JSONDecodeError as e:
        print(f"SCHEMA_ERROR: Invalid JSON: {e}", file=sys.stderr)
        sys.exit(1)

    is_valid, warnings, errors = validate_event(payload)

    for w in warnings:
        print(f"SCHEMA_WARN: {w}", file=sys.stderr)
    for e in errors:
        print(f"SCHEMA_ERROR: {e}", file=sys.stderr)

    sys.exit(0 if is_valid else 1)


if __name__ == '__main__':
    main()
