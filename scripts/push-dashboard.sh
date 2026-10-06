#!/bin/bash
# push-dashboard.sh — Push current state to the PhysProof dashboard
#
# Usage: ./scripts/push-dashboard.sh
# Called automatically by end-session.sh, or run manually.
#
# Requires .env in project root (git-ignored):
#   PHYSPROOF_DASH_URL=https://physproof.thisness.us
#   PHYSPROOF_SYNC_KEY=<sync key>
#
# To deploy code changes to the dashboard itself, use: make deploy

set -euo pipefail

# Load .env if present
if [ -f .env ]; then
    set -a
    source .env
    set +a
fi

DASH_URL="${PHYSPROOF_DASH_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

# Standalone lifecycle callers may omit dashboard configuration. Deployment
# sets REQUIRE_DASHBOARD_SYNC=1: an optional skip cannot certify publication.
skip_dashboard_sync() {
    if [ "${REQUIRE_DASHBOARD_SYNC:-0}" = "1" ]; then
        echo "ERROR: Required dashboard sync cannot be skipped." >&2
        exit 1
    fi
    exit 0
}

if [ -z "$DASH_URL" ]; then
    echo "⚠ PHYSPROOF_DASH_URL not set. Skipping dashboard sync."
    echo "  Set it in .env or your shell profile."
    skip_dashboard_sync
fi

if [ -z "$SYNC_KEY" ]; then
    echo "⚠ PHYSPROOF_SYNC_KEY not set. Skipping dashboard sync."
    skip_dashboard_sync
fi

# Reject non-HTTPS URLs to avoid sending SYNC_KEY in plaintext
case "$DASH_URL" in
    https://*) ;;
    *)
        echo "⚠ PHYSPROOF_DASH_URL must use https://. Skipping."
        skip_dashboard_sync
        ;;
esac

echo "-> Syncing to dashboard..."

# Gather state (skip lake build if SKIP_BUILD is set — used by post-commit hook)
BUILD_STATUS="${BUILD_STATUS:-unknown}"
if [ -z "${SKIP_BUILD:-}" ]; then
    if bash scripts/lake-build.sh; then
        BUILD_STATUS="clean"
    else
        BUILD_STATUS="broken"
    fi
fi

GIT_HASH=$(git rev-parse --short HEAD 2>/dev/null || echo "unknown")

# Build payload to temp file to avoid shell quoting issues with large JSON
PAYLOAD_FILE=$(umask 077 && mktemp /tmp/physproof-sync-XXXXXX)
CLEANUP_FILES="$PAYLOAD_FILE"
trap 'rm -f $CLEANUP_FILES' EXIT

# Deployment invokes this same helper before constructing the atlas snapshot.
UNIVERSE_FILE=$(umask 077 && mktemp /tmp/physproof-universe-XXXXXX)
CLEANUP_FILES="$CLEANUP_FILES $UNIVERSE_FILE"
bash scripts/refresh-dashboard-metrics.sh "$UNIVERSE_FILE"
export UNIVERSE_FILE

# Regenerate heartbeats.json from heartbeats.md so the synced payload is fresh
# (single source of truth; cheap). Non-fatal if the source is absent.
if [ -f scripts/extract-heartbeats.py ] && [ -f heartbeats.md ]; then
    python3 scripts/extract-heartbeats.py >/dev/null 2>&1 || true
fi

export PAYLOAD_FILE BUILD_STATUS GIT_HASH
python3 <<'PYSCRIPT'
import json, sys, os, subprocess, re
from datetime import datetime

sorry_db = {'stats': {}, 'sorrys': []}
if os.path.isfile('.sorry-db'):
    with open('.sorry-db') as f:
        sorry_db = json.load(f)

# Fail CLOSED on an empty/degenerate sorry_db (s873 incident): a push that ran
# while the session loop's sorry-scan was mid-rewrite shipped {} and blanked
# the live dashboard (0/0 proved, empty wall) for several minutes, with the
# poisoned copy then held per-colo by the CDN. An empty DB here is never a
# legitimate project state — 856 rows is the working size — so refuse to ship
# rather than overwrite good production data with nothing.
if not sorry_db.get('sorrys') or not (sorry_db.get('stats') or {}).get('done'):
    print('  ERROR: .sorry-db is empty or degenerate '
          f"(rows={len(sorry_db.get('sorrys') or [])}, "
          f"stats.done={(sorry_db.get('stats') or {}).get('done')}). "
          'Refusing to sync — a concurrent sorry-scan may be rewriting it; retry in a moment.',
          file=sys.stderr)
    sys.exit(1)

# Inject the live session number into sorry_db so the client's Recency color
# mode has a real "now" reference. It used to fall back to a hardcoded 253,
# which (with the real session now in the 600s) clamped every node's age to 0
# and painted the whole graph bright-green. The /api/sync whitelist round-trips
# sorry_db verbatim, so nesting the field here is the reliable channel — a
# top-level payload key would be silently dropped by the worker.
try:
    with open('.session-number') as _snf:
        sorry_db['session'] = int(_snf.read().strip())
except Exception:
    pass

# Validation-physics derivation campaign (DIRECTIVES.md s676): count the
# validation node-bounds upgraded from ASSERTED to DERIVED — the
# `*_matches_derived` cross-reference theorems, each wiring one node's
# theoretical bound to a first-principles derived quantity (a witness-depth
# upgrade, docs/WITNESS-DEPTH.md). Nested in sorry_db so it round-trips the
# /api/sync whitelist verbatim (same reliable channel as `session` above — a
# top-level payload key would be silently dropped). Self-updating: every future
# pass that adds a `*_matches_derived` theorem ticks the header chip up, with no
# dashboard edit. Computed live from source, never hand-entered.
try:
    import glob as _dg, re as _dre
    # \w* suffix keeps precision-suffixed family members (e.g.
    # lloyd_literal_matches_derived_4digit) in the count — the old \b-anchored
    # pattern silently dropped 4 genuine derivations.
    _drx = _dre.compile(r'^\s*theorem\s+(\w*_matches_derived\w*)\b')
    _ditems = []
    _dfiles_total = 0
    for _df in sorted(_dg.glob('PhysProof/Validation/**/*.lean', recursive=True)):
        _dfiles_total += 1
        try:
            with open(_df) as _dfh:
                for _dl in _dfh:
                    _dm = _drx.match(_dl)
                    if _dm:
                        _ditems.append({'thm': _dm.group(1), 'file': _df[len('PhysProof/'):]})
        except Exception:
            pass
    # files_with/files_total power the derived pill's micro-meter and the
    # modal's campaign waffle map; cap raised 40 -> 200 so the modal's
    # per-file grouping sees every theorem (59 x ~90 B is ~5 KB, well
    # within the sync budget).
    _dfiles_with = len(set(_it['file'] for _it in _ditems))
    sorry_db['derived_bounds'] = {
        'count': len(_ditems), 'items': _ditems[:200],
        'files_with': _dfiles_with, 'files_total': _dfiles_total,
    }
except Exception:
    pass

audit_db = {}
if os.path.isfile('.audit-db'):
    with open('.audit-db') as f:
        audit_db = json.load(f)

# ── Enrich audit_db with automated check findings ──
# Run 3 automated audits (--json) and merge into audit_db.
# This makes the dashboard integrity score reflect REAL automated findings,
# not just manually-placed @audit tags.

auto_checks = {
    'struct_fields': ['python3', 'scripts/structure-field-audit.py', '--json'],
    'tautologies': ['python3', 'scripts/tautology-audit.py', '--json'],
    'instance_sorrys': ['python3', 'scripts/instance-sorry-audit.py', '--json'],
}

auto_findings = {}
for check_name, cmd in auto_checks.items():
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
        auto_findings[check_name] = json.loads(result.stdout)
    except:
        auto_findings[check_name] = {}

# Build per-file automated finding lists for the dashboard
auto_findings_list = []  # flat list of {file, severity, type, reason, line}
per_file_scores = {}     # file -> {proof_integrity, axiom_health, struct_fields, tainted, false_done}

# Structure field findings → per-file
sf = auto_findings.get('struct_fields', {})
for f in sf.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'true-placeholder-field',
        'reason': f.get('struct_name', '') + '.' + f.get('field_name', '') + ': ' + f.get('field_text', ''),
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['struct_fields'] += 1
    per_file_scores[fkey]['tainted'] = True

# Tautology findings → per-file
taut = auto_findings.get('tautologies', {})
for f in taut.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'tautology-' + f.get('pattern', ''),
        'reason': f.get('decl_name', '') + ': ' + f.get('detail', ''),
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['tautologies'] += 1

for fd in taut.get('false_done', []):
    fkey = fd.get('file', '')
    if fkey in per_file_scores:
        per_file_scores[fkey]['false_done'] += 1
        per_file_scores[fkey]['tainted'] = True

# Instance sorry findings → per-file
inst = auto_findings.get('instance_sorrys', {})
for f in inst.get('findings', []):
    auto_findings_list.append({
        'file': f.get('file', ''),
        'severity': f.get('severity', 'medium'),
        'type': 'instance-sorry',
        'reason': f.get('instance_name', '') + ' [' + f.get('typeclass', '') + '] — ' + str(f.get('sorry_count', 0)) + ' sorry fields',
        'line': f.get('line', 0),
    })
    fkey = f.get('file', '')
    if fkey not in per_file_scores:
        per_file_scores[fkey] = {'struct_fields': 0, 'tautologies': 0, 'instance_sorrys': 0, 'instance_sorry_fields': 0, 'false_done': 0, 'tainted': False}
    per_file_scores[fkey]['instance_sorrys'] += 1
    per_file_scores[fkey]['instance_sorry_fields'] += f.get('sorry_count', 0)
    per_file_scores[fkey]['tainted'] = True

# Merge auto_findings_list into audit_db.findings
if 'findings' not in audit_db:
    audit_db['findings'] = []
audit_db['findings'].extend(auto_findings_list)

# Merge per_file_scores into audit_db.nodes (for dashboard integrity display)
if 'nodes' not in audit_db:
    audit_db['nodes'] = []
existing_nodes = {n.get('id', ''): n for n in audit_db['nodes']}

# Map file paths to sorry-db node IDs
file_to_node_id = {}
for node in sorry_db.get('nodes', []):
    if isinstance(node, dict) and node.get('file'):
        file_to_node_id[node['file']] = node.get('id', '')

for fpath, scores in per_file_scores.items():
    node_id = file_to_node_id.get(fpath, '')
    if not node_id:
        continue
    if node_id in existing_nodes:
        existing_nodes[node_id].update({
            'struct_fields': scores['struct_fields'],
            'tautologies': scores['tautologies'],
            'instance_sorrys': scores['instance_sorrys'],
            'instance_sorry_fields': scores['instance_sorry_fields'],
            'false_done': scores['false_done'],
            'tainted': scores['tainted'],
        })
    else:
        audit_db['nodes'].append({
            'id': node_id,
            'struct_fields': scores['struct_fields'],
            'tautologies': scores['tautologies'],
            'instance_sorrys': scores['instance_sorrys'],
            'instance_sorry_fields': scores['instance_sorry_fields'],
            'false_done': scores['false_done'],
            'tainted': scores['tainted'],
        })

# Compute split integrity scores per node:
#   proof_integrity: penalized by tautologies + false-done + struct_fields
#   axiom_health: penalized by instance sorrys (sorry'd fields)
for node in audit_db['nodes']:
    nid = node.get('id', '')
    # Get total declarations from sorry-db for this node
    total_decls = 0
    for sn in sorry_db.get('nodes', []):
        if isinstance(sn, dict) and sn.get('id') == nid:
            total_decls = sn.get('sorry_count', 0)
            # Rough: use sorry_count as proxy; real count is from audit-scan
            # Use a higher estimate to avoid division issues
            total_decls = max(total_decls, 10)
            break
    total_decls = max(total_decls, 1)

    WEIGHTS = {'critical': 10, 'high': 5, 'medium': 2, 'low': 0.5}
    # Proof integrity: struct_fields + tautologies penalize
    proof_penalty = node.get('struct_fields', 0) * 10 + node.get('tautologies', 0) * 5 + node.get('false_done', 0) * 10
    node['proof_integrity'] = max(0, round(100 * (1 - proof_penalty / max(total_decls, 1))))

    # Axiom health: instance sorrys penalize
    axiom_penalty = node.get('instance_sorry_fields', 0) * 5
    node['axiom_health'] = max(0, round(100 * (1 - axiom_penalty / max(total_decls, 1))))

    # Combined integrity (weighted: 60% proof, 40% axiom — or just min if either is bad)
    if 'integrity' not in node:
        p = node.get('proof_integrity', 100)
        a = node.get('axiom_health', 100)
        node['integrity'] = min(p, a) if min(p, a) < 50 else round(0.6 * p + 0.4 * a)

# Add auto check summary stats
import subprocess
weak_axiom_count = 0
try:
    # The bracket MUST be escaped: an unescaped '@[nolint...' is an invalid
    # pattern ("Unmatched ["), grep exits 2 with empty stdout, and the
    # detector silently reported 0 weak axioms forever. Exit 2 (error) is
    # loud now; exit 1 just means zero matches. Anchored to line start so a
    # prose mention of the syntax (Linter.lean's docstring) doesn't count as
    # a real suppression.
    result = subprocess.run(
        ['grep', '-rcE', r'^[[:space:]]*@\[nolint.*barePropField',
         'PhysProof/', '--include=*.lean'],
        capture_output=True, text=True)
    if result.returncode > 1:
        print(f"  WARNING: weak_axioms grep failed (rc={result.returncode}): "
              f"{result.stderr.strip()[:200]}", file=sys.stderr)
    weak_axiom_count = sum(int(l.split(':')[1]) for l in result.stdout.strip().split('\n') if ':' in l and not l.endswith(':0'))
except Exception as e:
    print(f"  WARNING: weak_axioms check failed: {e}", file=sys.stderr)

audit_db['auto_checks'] = {
    'struct_fields': sf.get('total', 0),
    'tautologies': taut.get('total', 0),
    'false_done': len(taut.get('false_done', [])),
    'instance_sorrys': inst.get('total_instances', 0),
    'instance_sorry_fields': inst.get('total_sorry_fields', 0),
    'tainted_files': sum(1 for s in per_file_scores.values() if s.get('tainted')),
    'weak_axioms': weak_axiom_count,
}

claude_md = ''
if os.path.isfile('CLAUDE.md'):
    with open('CLAUDE.md') as f:
        claude_md = f.read()[:130000]

# Claude.Nature.md — Claude's self-authored nature doc with hourly heartbeats.
# Shared metadata computation in scripts/_nature_meta.py — both this script
# and scripts/sync-nature.sh consume it.  (The two scripts carried copies of
# the ~100-line logic and drifted; the shared module is the fix.)
sys.path.insert(0, 'scripts')
try:
    from _nature_meta import compute_meta as _compute_nature_meta
except Exception as _e:
    _compute_nature_meta = None
    print(f"[warn] _nature_meta not importable: {_e}", file=sys.stderr)

claude_nature = ''
claude_nature_meta = {
    'updated_at': '',
    'added_lines': 0,
    'removed_lines': 0,
    'added_sections': [],
    'removed_sections': [],
    'changed_sections': [],
    'is_new': False,
    'mtime_iso': '',
}
if _compute_nature_meta is not None and os.path.isfile('Claude.Nature.md'):
    _nm = _compute_nature_meta('Claude.Nature.md')
    claude_nature = _nm['content']
    claude_nature_meta = _nm['meta']

readme = ''
if os.path.isfile('README.md'):
    with open('README.md') as f:
        readme = f.read()[:50000]

# Reference docs for modal popups on dashboard
docs_payload = {}
for doc_name in ['ARCHITECTURE', 'SESSION-PROTOCOL', 'BRIEFING-SYSTEM', 'PARALLEL-SESSIONS', 'AUDIT-PROTOCOL', 'DASHBOARD-GUIDE', 'GOTCHAS', 'FRONTIER-RESEARCH']:
    doc_path = os.path.join('docs', doc_name + '.md')
    if os.path.isfile(doc_path):
        with open(doc_path) as f:
            docs_payload[doc_name] = f.read()[:100000]

def _read_milestone(name):
    """Read milestone essay. Prefer docs/milestones/ (current location);
    fall back to repo root for backwards compatibility with older checkouts."""
    for path in (os.path.join('docs', 'milestones', name), name):
        if os.path.isfile(path):
            with open(path) as f:
                return f.read()
    return ''

fun100      = _read_milestone('FUN-100-DONE.md')
crazy200    = _read_milestone('CRAZY-200-DONE.md')
curious300  = _read_milestone('CURIOUS-300-DONE.md')
deep400     = _read_milestone('DEEP-400-DONE.md')
honest500   = _read_milestone('HONEST-500-DONE.md')
patient600  = _read_milestone('PATIENT-600-DONE.md')
lucid700    = _read_milestone('LUCID-700-DONE.md')
building800 = _read_milestone('BUILDING-800-DONE.md')

statement_audit = ''
if os.path.isfile('JOURNAL/statement-audit-147.md'):
    with open('JOURNAL/statement-audit-147.md') as f:
        statement_audit = f.read()

formalization_telescope = ''
if os.path.isfile('JOURNAL/formalization-telescope.md'):
    with open('JOURNAL/formalization-telescope.md') as f:
        formalization_telescope = f.read()

references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)

narratives = {}
if os.path.isfile('.narratives-db'):
    with open('.narratives-db') as f:
        narratives = json.load(f)

# Extract Mathlib imports per Lean source file
import glob as _glob, re as _re
mathlib_imports = {}
for lf in _glob.glob('PhysProof/**/*.lean', recursive=True):
    file_imports = []
    try:
        with open(lf) as _f:
            in_block = False
            past_imports = False
            for line in _f:
                stripped = line.strip()
                if in_block:
                    if '-/' in stripped:
                        in_block = False
                    continue
                if stripped.startswith('/-'):
                    if '-/' not in stripped[2:]:
                        in_block = True
                    continue
                if stripped.startswith('--') or stripped == '':
                    continue
                if stripped.startswith('import '):
                    if stripped.startswith('import Mathlib'):
                        mod = stripped.split('import ', 1)[1].strip()
                        if mod == 'Mathlib':
                            file_imports.append('Mathlib (nuclear)')
                        elif mod != 'Mathlib.Util.AssertNoSorry':
                            file_imports.append(mod)
                    continue
                break
    except:
        pass
    if file_imports:
        rel = lf[len('PhysProof/'):]
        mathlib_imports[rel] = file_imports

# Heartbeats (session 575): structured Claude.Nature.md heartbeat reflections,
# now their own source (heartbeats.md → heartbeats.json). Folded into the sync
# payload so the dashboard HEARTBEATS frame + Nature view render from KV.
heartbeats = None
if os.path.isfile('heartbeats.json'):
    with open('heartbeats.json') as f:
        heartbeats = json.load(f)

# ── Intelligence data: 7 analysis stores for decision-support in the inspect panel ──
intelligence = {}

# Priority ranking — composite score + component breakdown per sorry
if os.path.isfile('.priority-ranking.json'):
    with open('.priority-ranking.json') as f:
        pr = json.load(f)
    intelligence['priority'] = {t['name']: t for t in pr.get('targets', [])}
    intelligence['priority_meta'] = {
        'total_scored': pr.get('total_scored', 0),
        'frontier_count': pr.get('frontier_count', 0),
        'generated': pr.get('generated', ''),
    }

# Triage report — verdict + findings per sorry
if os.path.isfile('.triage-report.json'):
    with open('.triage-report.json') as f:
        tr = json.load(f)
    intelligence['triage'] = {r['name']: r for r in tr.get('results', [])}
    intelligence['triage_verdicts'] = tr.get('verdicts', {})

# Sketch DB — proof progress per sorry
if os.path.isfile('.sketch-db.json'):
    with open('.sketch-db.json') as f:
        sk = json.load(f)
    intelligence['sketches'] = {s['target']: s for s in sk.get('sketches', [])}
    intelligence['sketch_stats'] = {
        'total': sk.get('total_sketches', 0),
        'near_complete': sk.get('near_complete', 0),
        'avg_progress': sk.get('avg_progress', 0),
    }

# Strategy index — effectiveness + per-module recommendations (trim journal_insights + raw strategies)
if os.path.isfile('.strategy-index.json'):
    with open('.strategy-index.json') as f:
        si = json.load(f)
    intelligence['strategies'] = {
        'effectiveness': si.get('effectiveness', []),
        'by_module': si.get('by_module', {}),
        'curated_patterns': si.get('curated_patterns', []),
        'stats': si.get('stats', {}),
    }

# s873 (MORE-audit H): lessons index — the durable store /lessons was always
# meant to read. journal_insights holds every "What worked" / "Formalization
# insights" / "Proof patterns discovered" section of every session journal
# (~4,900 entries); the live-event window the page reads instead decays in
# ~2 days. Ships as its OWN KV key (payload field lessons_index -> KV
# "lessons-index", served at /api/lessons) — deliberately NOT inside
# `intelligence`, which every intel-consuming view fetches whole.
lessons_index = None
try:
    _ji = si.get('journal_insights', []) if os.path.isfile('.strategy-index.json') else []
    _keep = {'What worked', 'Formalization insights', 'Proof patterns discovered'}
    _li = []
    for _e in _ji:
        if _e.get('heading') not in _keep:
            continue
        _li.append({
            'session': _e.get('session'),
            'heading': _e.get('heading'),
            'description': (_e.get('description') or '')[:400],
            'sorry_refs': _e.get('sorry_refs', [])[:6],
        })
    if _li:
        lessons_index = {'generated': datetime.now().isoformat(), 'count': len(_li), 'entries': _li}
        print(f"  lessons index: {len(_li)} journal insights")
except Exception as _le:
    print(f"  WARNING: lessons index build failed: {_le}", file=sys.stderr)

# s873 (MORE-audit H): empirical-slack discrimination profile — how many
# decades of room each validation claim had before it would have failed.
# Powers the /falsifiers risk board (distance-from-death per claim). Trimmed
# to the fields the board needs; ships inside intelligence (~150 KB).
if os.path.isfile('.empirical-slack-report.json'):
    try:
        with open('.empirical-slack-report.json') as f:
            _es = json.load(f)
        _SLACK_FIELDS = ('name', 'file', 'line', 'site_kind', 'klass',
                         'approach_margin', 'slack_decades', 'binding_side',
                         'measurement', 'measurement_value',
                         'measurement_uncertainty', 'bound_raw', 'contained',
                         'negated', 'hypothesis')
        _rows = []
        for _c in _es.get('claims', []):
            if _c.get('suppressed'):
                continue
            _rows.append({k: _c.get(k) for k in _SLACK_FIELDS if _c.get(k) is not None})
        intelligence['empirical_slack'] = {
            'generated': _es.get('generated'),
            'stats': _es.get('stats', {}),
            'profile': (_es.get('profile') or {}).get('counts', {}),
            'claims': _rows,
        }
        print(f"  empirical slack: {len(_rows)} claims shipped")
    except (OSError, json.JSONDecodeError) as _ee:
        print(f"  WARNING: empirical-slack ship failed: {_ee}", file=sys.stderr)

# Axiom stratification — trust levels per node
if os.path.isfile('.axiom-stratification.json'):
    with open('.axiom-stratification.json') as f:
        ax = json.load(f)
    intelligence['trust'] = {s['node_id']: s for s in ax.get('trust_scores', [])}
    intelligence['axioms'] = ax.get('axioms', [])
    # Ship the stats block too (s724 axiom-ledger redesign): the node-trust
    # distribution (nodes_total / nodes_at_level_0_1 / nodes_at_level_3_plus)
    # powers the modal's blast-radius panel. ~120 B.
    intelligence['axiom_stats'] = ax.get('stats', {})
    intelligence['trust_stats'] = ax.get('stats', {})
    # s849: attach real kernel-closure carriers as `dependents` so the
    # /axiom-simulator dependents panel renders. It reads a.dependents ||
    # a.unblocks || a.affects, and .axiom-stratification.json entries carry
    # none of those keys — the panel had shown "No tracked dependents" for
    # every axiom in production since it shipped. Source:
    # .axiom-closure-census.json (scripts/axiom-closure-census.py, a
    # Lean.collectAxioms sweep). Match a stratification axiom (short name,
    # possibly private) to census keys (fully-qualified, possibly mangled
    # `_private.<Module>.0.PhysProof.<name>`) by exact suffix; ambiguity → the
    # candidate whose mangled module matches the axiom's file, else the
    # union is NOT taken — we ship nothing rather than a wrong list.
    if os.path.isfile('.axiom-closure-census.json'):
        try:
            with open('.axiom-closure-census.json') as f:
                census = json.load(f)
            carriers = census.get('carriers', {})
            attached = 0
            for a in intelligence['axioms']:
                nm = a.get('name', '')
                # full stratification name as a dot-bounded suffix of the
                # census key (names like `Foo.placeholder` need both parts)
                cands = [c for c in carriers if c == nm or c.endswith('.' + nm)]
                if len(cands) > 1:
                    mod = (a.get('file') or '').replace('/', '.').replace('.lean', '')
                    cands = [c for c in cands if mod and mod in c] or cands
                if len(cands) == 1:
                    deps = carriers.get(cands[0], [])
                    # user-facing names, deduped, capped for payload size
                    seen, out = set(), []
                    _aux = re.compile(r'\.(eq_\d+|match_\d+|proof_\d+|eq_def|'
                                      r'noConfusion|noConfusionType|rec|recOn|'
                                      r'casesOn|below|brecOn|binductionOn|inj|'
                                      r'injEq|sizeOf_spec|ctorIdx|toCtorIdx)$')
                    for d in deps:
                        u = d
                        if u.startswith('_private.'):
                            # _private.<Module>.0.PhysProof.foo → PhysProof.foo
                            parts = u.split('.0.', 1)
                            u = parts[1] if len(parts) == 2 else u
                        # drop compiler-generated auxiliaries (eq_n, casesOn,
                        # …) — the panel is a triage list of theorems/defs,
                        # the raw census keeps every carrier
                        if _aux.search(u):
                            continue
                        if u not in seen:
                            seen.add(u); out.append(u)
                    a['dependents'] = out[:400]
                    a['dependents_total'] = len(out)
                    a['dependents_source'] = 'collectAxioms'
                    attached += 1
            # s849: also ship the axiom → experiments matrix (~70 KB) that
            # axiom-dependency-matrix.py has produced since s213 but nothing
            # ever pushed. The simulator can then show, per axiom, both the
            # theorems above it (collectAxioms) and the experiments that would
            # break if it were wrong (make axiom-matrix).
            if os.path.isfile('.axiom-dependency-matrix.json'):
                try:
                    with open('.axiom-dependency-matrix.json') as f2:
                        adm = json.load(f2)
                    intelligence['axiom_matrix'] = {
                        'generated': adm.get('generated'),
                        'stats': adm.get('stats', {}),
                        'axioms': adm.get('axioms', []),
                    }
                except (OSError, json.JSONDecodeError):
                    pass
            intelligence['axiom_carriers_meta'] = {
                'generated': census.get('generated'),
                'scanned': census.get('scanned'),
                'impure_count': census.get('impure_count'),
                'attached': attached,
            }
        except (OSError, json.JSONDecodeError, KeyError):
            pass

    # s873 (MORE-audit F): join per-axiom retirement plans / justifications out
    # of the two MathLibDebt.lean registries. The simulator's lede has promised
    # "paired with a retirement plan" since it shipped, and its render slots for
    # retirement_plan/justification existed — but no pipeline ever populated
    # them (0 of 158 shipped axioms carried either). The registries hold the
    # plans as comment blocks after each quoted identifier; identifiers match
    # stratification names exactly (58/58 at introduction). Exact-name join
    # only — ship nothing rather than a wrong plan.
    try:
        _ml_src = ''
        if os.path.isfile('PhysProof/Axioms/MathLibDebt.lean'):
            with open('PhysProof/Axioms/MathLibDebt.lean') as _mf:
                _ml_src = _mf.read()
        def _reg_body(_name):
            _m = re.search(r'def ' + _name + r' : List String :=\s*\n', _ml_src)
            if not _m:
                return ''
            # Line-based walk, counting brackets only OUTSIDE `--` comments:
            # the registry's comment prose contains unbalanced brackets
            # (arXiv refs, interval notation), and a char-level walk ran off
            # the end of the file on mathlibDebtItems — which is why the
            # first shipped join carried 0 retirement plans.
            _out, _depth, _started = [], 0, False
            for _ln in _ml_src[_m.end():].split('\n'):
                _code = _ln.split('--', 1)[0]
                for _ch in _code:
                    if _ch == '[':
                        _depth += 1; _started = True
                    elif _ch == ']':
                        _depth -= 1
                _out.append(_ln)
                if _started and _depth <= 0:
                    break
            return '\n'.join(_out)
        _plans = {}
        for _reg in ('mathlibDebtItems', 'frontierResearchItems'):
            _body = _reg_body(_reg)
            _parts = re.split(r'"([A-Za-z0-9_.\']+)"', _body)
            for _k in range(1, len(_parts) - 1, 2):
                _nm2, _tail = _parts[_k], _parts[_k + 1]
                _com = [re.sub(r'^--\s?', '', _l.strip())
                        for _l in _tail.split('\n') if _l.strip().startswith('--')]
                _text = re.sub(r'\s+', ' ', ' '.join(_com)).strip()
                _mm = re.search(r'retirement plan:?\s*(.*)', _text, re.I)
                if _mm and _mm.group(1).strip():
                    _text = _mm.group(1).strip()
                _text = _text[:700]
                if _text and _nm2 not in _plans:
                    _plans[_nm2] = (_reg, _text)
        _joined = 0
        for a in intelligence['axioms']:
            _hit = _plans.get(a.get('name', ''))
            if not _hit:
                continue
            # Debt-queue entries carry a build plan; frontier entries carry the
            # citation for why the physics is deliberately deferred.
            if _hit[0] == 'mathlibDebtItems':
                a['retirement_plan'] = _hit[1]
            else:
                a['justification'] = _hit[1]
            a['plan_source'] = 'MathLibDebt.lean'
            _joined += 1
        print(f"  axiom retirement plans joined: {_joined}/{len(_plans)} registry entries")
    except Exception as _pe:
        print(f"  WARNING: retirement-plan join failed: {_pe}", file=sys.stderr)

# Conditional form report — tautological/conditional theorems
if os.path.isfile('.conditional-form-report.json'):
    with open('.conditional-form-report.json') as f:
        cf = json.load(f)
    cond_items = cf.get('conditional_form', []) + cf.get('tautological', [])
    intelligence['conditional'] = {r['name']: r for r in cond_items}
    intelligence['conditional_stats'] = cf.get('stats', {})
    intelligence['done_adjustment'] = cf.get('done_count_adjustment', 0)

# Proof-kind summary — honest breakdown of done count (session 247)
if os.path.isfile('.proof-kind-summary.json'):
    with open('.proof-kind-summary.json') as f:
        pkind = json.load(f)
    intelligence['proof_kind'] = {
        'counts': pkind.get('counts', {}),
        'silent_findings': pkind.get('silent_findings', {}),
        'honest_genuine_count': pkind.get('honest_genuine_count'),
        'headline_done': pkind.get('headline_done'),
        'total_declarations': pkind.get('total_declarations'),
        'methodology': pkind.get('methodology', {}),
    }

# Axiom-discharge report — theorems whose body is an axiom invocation (session 247)
if os.path.isfile('.axiom-discharge-report.json'):
    with open('.axiom-discharge-report.json') as f:
        ad = json.load(f)
    intelligence['axiom_discharged'] = {r['theorem']: r for r in ad.get('findings', [])}
    intelligence['axiom_discharge_stats'] = {
        'total_findings': ad.get('total_findings', 0),
        'total_axioms': ad.get('total_axioms', 0),
    }

# Exfalso-vacuous report — False→anything proofs (session 247)
if os.path.isfile('.exfalso-vacuous-report.json'):
    with open('.exfalso-vacuous-report.json') as f:
        ef = json.load(f)
    intelligence['exfalso_vacuous'] = {r['name']: r for r in ef.get('findings', [])}
    intelligence['exfalso_stats'] = {
        'total': ef.get('total_findings', 0),
        'high_severity': ef.get('high_severity', 0),
    }

# Unused-hypothesis report — cosmetic binder detection (session 247)
if os.path.isfile('.unused-hypothesis-report.json'):
    with open('.unused-hypothesis-report.json') as f:
        uh = json.load(f)
    intelligence['unused_hypothesis'] = {r['name']: r for r in uh.get('findings', [])}
    intelligence['unused_hypothesis_stats'] = uh.get('stats', {})

# Honesty machinery self-test — adversarial fraud-corpus gate (session 319)
if os.path.isfile('.honesty-self-test.json'):
    with open('.honesty-self-test.json') as f:
        hst = json.load(f)
    intelligence['honesty_self_test'] = {
        'generated': hst.get('generated'),
        'detectors_total': hst.get('detectors_total'),
        'detectors_passed': hst.get('detectors_passed'),
        'detectors_failed': hst.get('detectors_failed'),
        'all_pass': hst.get('all_pass'),
        'cases': hst.get('cases', []),
    }

# Rigor suite — the nine physics-rigor + honesty detectors (session 739).
# Distinct from honesty_self_test: that is a pass/fail gate on the fraud
# corpus, this is the visible rigor backlog. `actionable` (critical + high) is
# the number the pill shows; `total_findings` sums heterogeneous detectors and
# is carried only so the modal can show the per-detector table honestly.
if os.path.isfile('.rigor-suite.json'):
    with open('.rigor-suite.json') as f:
        rs = json.load(f)
    intelligence['rigor_suite'] = {
        'generated': rs.get('generated'),
        'detector_count': rs.get('detector_count'),
        'reports_present': rs.get('reports_present'),
        'by_severity': rs.get('by_severity', {}),
        'total_findings': rs.get('total_findings'),
        'actionable': rs.get('actionable'),
        'families': rs.get('families', {}),
        'selftests_passed': rs.get('selftests_passed'),
        'selftests_total': rs.get('selftests_total'),
        # Per-detector self-test map + the aggregator's own caveat: the modal
        # states "each detector is itself validated" and "total_findings is not
        # a score", and both claims should be sourced from the file rather than
        # retyped in the dashboard (session 740).
        'selftests': rs.get('selftests', {}),
        'caveat': rs.get('caveat'),
        'native_scale_detectors': rs.get('native_scale_detectors', []),
        # Input freshness (2026-09-07). `generated` above says only when the
        # nine detector reports were ADDED UP; the aggregator never re-runs
        # them, so a fresh stamp can sit on a sum of months-old files. This
        # block carries oldest_generated, files_scanned_min against the live
        # tree, and the detectors below that floor, so the pill's own payload
        # discloses its staleness instead of implying currency it does not
        # have. Without it a consumer cannot tell a current 35 from a
        # July 35.
        'inputs': rs.get('inputs', {}),
        'detectors': [
            # `scope` carries each detector's denominator (files scanned,
            # claims parsed) — without it the modal can show findings but not
            # what they were found over.
            {k: d.get(k) for k in ('key', 'label', 'family', 'asks', 'script',
                                   'scale', 'counts', 'total', 'actionable',
                                   'native', 'present', 'scope')}
            for d in rs.get('detectors', [])
        ],
    }

# Witness-depth report — `_unconditional` companion ladder (session 319)
if os.path.isfile('.witness-depth-report.json'):
    with open('.witness-depth-report.json') as f:
        wd = json.load(f)
    intelligence['witness_depth'] = {
        'generated': wd.get('generated'),
        'stats': wd.get('stats', {}),
        'pairs': wd.get('pairs', []),
        'orphan_specified': wd.get('orphan_specified', []),
    }

# Trust-weighted done — per-bucket weighted aggregate (session 319)
if os.path.isfile('.trust-weighted.json'):
    with open('.trust-weighted.json') as f:
        tw = json.load(f)
    intelligence['trust_weighted'] = {
        'generated': tw.get('generated'),
        'raw_headline_done': tw.get('raw_headline_done'),
        'trust_weighted_done': tw.get('trust_weighted_done'),
        'trust_ratio': tw.get('trust_ratio'),
        'per_bucket': tw.get('per_bucket', {}),
        'weights_used': tw.get('weights_used', {}),
        'unknown_axioms_count': tw.get('unknown_axioms_count', 0),
    }

# Effort summary — per-target investment verdicts (session 248)
if os.path.isfile('.effort-summary.json'):
    with open('.effort-summary.json') as f:
        eff = json.load(f)
    intelligence['effort'] = {
        'generated_at': eff.get('generated_at'),
        'thresholds': eff.get('thresholds', {}),
        'counts': eff.get('counts', {}),
        'strategy_families': eff.get('strategy_families', []),
        'ladder': eff.get('ladder', []),
        'targets': {t['name']: t for t in eff.get('targets', [])},
    }

# Retrospective — prediction accuracy + session scores
if os.path.isfile('.retrospective.json'):
    with open('.retrospective.json') as f:
        retro = json.load(f)
    intelligence['retrospective'] = {
        'sessions': retro.get('sessions', [])[-30:],
        'target_accuracy': retro.get('target_accuracy', []),
        'difficulty_accuracy': retro.get('difficulty_accuracy', []),
    }

# Emission analytics — cross-session proved/signal trends (session 269 overhaul)
if os.path.isfile('.emission-analytics.json'):
    with open('.emission-analytics.json') as f:
        emi_an = json.load(f)
    intelligence['emission_analytics'] = {
        'trends': emi_an.get('trends', {}),
        'compliance': emi_an.get('compliance', {}),
        'retrospective': emi_an.get('retrospective', {}),
        'recent_sessions': emi_an.get('session_stats', [])[-30:],
    }

# Axiom debt — 128 axioms classified by trust level
if os.path.isfile('.axiom-stratification.json'):
    # Already loaded above into intelligence['axioms']. Compute a tiny
    # summary card for the dashboard without re-reading the 90KB blob.
    from collections import Counter as _Counter
    _lvl = _Counter(a.get('level_name') for a in intelligence.get('axioms', []))
    intelligence['axiom_debt_summary'] = {
        'total': sum(_lvl.values()),
        'by_level': dict(_lvl),
    }

# Experiment benchmark — ~198 experiments across 7 physics domains. Surfaced on the
# stats bar as the merged EMPIRICAL-VALIDATION pill and in the consolidated
# validation modal (Proved-depth, two-column). Ship the stats block AND a COMPACT
# per-row index so the modal can deep-link each experiment to its Lean source
# (source_path), its DOI, and the relevant paper. The trimmed rows carry only the
# display/link fields (~150 B each, ~30 KB total) — the verbose theory_bound prose
# and lean_def stay on disk.
if os.path.isfile('data/experiment-benchmark.json'):
    try:
        with open('data/experiment-benchmark.json') as _ebf:
            _eb = json.load(_ebf)
        _ebStats = _eb.get('stats') or {}
        if _ebStats:
            _EB_ROW_FIELDS = (
                'display_name', 'name', 'source_path', 'source_file', 'domain',
                'pass', 'sorry_free', 'year', 'lab', 'doi', 'unit',
                'value', 'uncertainty', 'theory_bound_name', 'theory_bound',
            )
            _ebRows = []
            for _e in (_eb.get('experiments') or []):
                _row = {_k: _e[_k] for _k in _EB_ROW_FIELDS if _k in _e and _e[_k] not in (None, '')}
                if _row:
                    _ebRows.append(_row)
            intelligence['experiment_benchmark'] = {
                'stats': _ebStats,
                'generated': _eb.get('generated'),
                'experiments': _ebRows,
            }
    except Exception:
        pass

# Module import graph — 218 PhysProof modules, ~430 internal edges (session 308).
# The concrete data side of the paper's §6 promise
# ("... the dependency graph is available as a JSON file served at
#   /api/intelligence"). Source of truth for SheafOfSorries.lean's
# abstract ModuleDAG. Ships as `intelligence.module_graph` — the full
# modules+edges list is already compact (~80KB) and cheaper to ship
# whole than to recompute downstream.
if os.path.isfile('.module-import-graph.json'):
    try:
        with open('.module-import-graph.json') as _mgf:
            _mg = json.load(_mgf)
        intelligence['module_graph'] = {
            'generated': _mg.get('generated'),
            'schema': _mg.get('schema'),
            'stats': _mg.get('stats', {}),
            'modules': _mg.get('modules', []),
            'edges': _mg.get('edges', []),
            'roots': _mg.get('roots', []),
            'leaves': _mg.get('leaves', []),
        }
    except Exception:
        pass

# Transitive contagion heatmap (.contagion-heatmap.json) — real per-node
# downstream-poison structure (poisons / poisoned_by / cascade) from
# scripts/contagion-priority.py. Powers the graph's Contagion overlay with
# genuine transitive edges instead of a shallow 1-hop curated walk. Tiny
# (~11 nodes), ships whole. When the project is clean every cascade is 0, and
# the overlay shows an honest "no active contamination" state.
if os.path.isfile('.contagion-heatmap.json'):
    try:
        with open('.contagion-heatmap.json') as _chf:
            _ch = json.load(_chf)
        intelligence['contagion_heatmap'] = {
            'generated': _ch.get('generated'),
            'nodes': _ch.get('nodes', []),
        }
    except Exception:
        pass

# File confidence — 8-axis honest rating per Lean file (session 438).
# Generated by `reports/file-confidence-YYYYMMDD.md` pipeline; the JSON sibling
# (.file-confidence.json) keys per file path with confidence + axes + justification.
# Surfaced as the inspect-panel Confidence card (renderDetail in shell.js).
if os.path.isfile('.file-confidence.json'):
    try:
        with open('.file-confidence.json') as _fcf:
            _fc = json.load(_fcf)
        intelligence['file_confidence'] = {
            'generated_utc': _fc.get('generated_utc'),
            'session': _fc.get('session'),
            'rubric_version': _fc.get('rubric_version'),
            'stats': _fc.get('stats', {}),
            'files': _fc.get('files', {}),
        }
    except Exception:
        pass

# Honest-count history — a per-session trust-ratio series so the modal can show
# a trend sparkline (session 576). We append the CURRENT snapshot (deduped by
# session number) to .proof-kind-history.jsonl every push, then ship the last
# 400 rows (raised from 60 in the s873 MORE-audit: /honest-history now renders
# this series as its primary chart, and the whole file is ~60 KB — the full
# 811 -> 677 descent is the page's content). This builds history forward; no
# backfill.
try:
    _pk = intelligence.get('proof_kind') or {}
    _tw = intelligence.get('trust_weighted') or {}
    _pkc = _pk.get('counts') or {}
    _sess = 0
    try:
        with open('.session-number') as _snf:
            _sess = int(_snf.read().strip())
    except Exception:
        _sess = 0
    _row = {
        'session': _sess,
        'date': _pk.get('generated') or _tw.get('generated'),
        'raw': _tw.get('raw_headline_done') or _pk.get('headline_done'),
        'trust_weighted': _tw.get('trust_weighted_done'),
        'trust_ratio': _tw.get('trust_ratio'),
        'genuine': _pkc.get('genuine'),
        'specified': _pkc.get('specified'),
        'axiom_discharged': _pkc.get('axiom_discharged'),
        'vacuous': _pkc.get('vacuous'),
    }
    _hist_by_sess = {}
    if os.path.isfile('.proof-kind-history.jsonl'):
        with open('.proof-kind-history.jsonl') as _hf:
            for _ln in _hf:
                _ln = _ln.strip()
                if not _ln:
                    continue
                try:
                    _r = json.loads(_ln)
                    _hist_by_sess[_r.get('session', 0)] = _r
                except Exception:
                    pass
    if _row.get('trust_ratio') is not None:
        _hist_by_sess[_sess] = _row
    # s905 merge: the Mac-seat line's sessions 902-905 are string keys "902m".."905m";
    # a bare sorted() over int+str keys raises TypeError (swallowed below, so the
    # history would silently stop shipping). Order N < "Nm" < N+1.
    def _sess_order(k):
        _s = str(k)
        _n = _s.rstrip('m')
        return (int(_n) if _n.isdigit() else 0, _s != _n)
    _hist = [_hist_by_sess[k] for k in sorted(_hist_by_sess.keys(), key=_sess_order)]
    with open('.proof-kind-history.jsonl', 'w') as _hf:
        for _r in _hist:
            _hf.write(json.dumps(_r) + '\n')
    if 'proof_kind' in intelligence:
        intelligence['proof_kind']['history'] = _hist[-400:]
except Exception:
    pass

# Pillar progress — the 5-pillar campaign spine (.pillar-progress.json). NOTE:
# "SHAPED" means the scaffold / proof-DAG is complete, NOT that the target is
# proven — the dashboard modal must surface that distinction (s581).
if os.path.isfile('.pillar-progress.json'):
    try:
        with open('.pillar-progress.json') as _ppf:
            _pp = json.load(_ppf)
        intelligence['pillars'] = {
            'generated': _pp.get('generated'),
            'pillars': _pp.get('pillars', {}),
        }
    except Exception:
        pass

# Literature index — distinct sources cited across journal Literature sections
# (scripts/extract-literature.py → .literature-index.json). A forgiving aggregate
# ("distinct sources cited in journals"), not a precise bibliography (s581).
if os.path.isfile('.literature-index.json'):
    try:
        with open('.literature-index.json') as _ltf:
            _lt = json.load(_ltf)
        intelligence['literature'] = {
            'generated': _lt.get('generated'),
            'total_distinct': _lt.get('total_distinct', 0),
            'total_citations': _lt.get('total_citations', 0),
            'journals_with_literature': _lt.get('journals_with_literature', 0),
            'journals_parsed': _lt.get('journals_parsed', 0),
            'by_type': _lt.get('by_type', {}),
            'top_sources': _lt.get('top_sources', [])[:25],
            'per_session_counts': _lt.get('per_session_counts', {}),
        }
    except Exception:
        pass

# Heartbeats summary — count + how many carry inline SVG art, for the header pill.
# (`heartbeats` was loaded from heartbeats.json near the top of this script.)
try:
    if heartbeats:
        _hbe = heartbeats.get('entries', []) or []
        _svg_n = sum(1 for _e in _hbe if (_e.get('svg') or '').strip())
        intelligence['heartbeats_summary'] = {
            'count': heartbeats.get('count', len(_hbe)),
            'svg_count': _svg_n,
            'latest_label': heartbeats.get('latest_label'),
            'generated': heartbeats.get('generated'),
        }
except Exception:
    pass

# Build lean file index: basename → full PhysProof/ path for ALL .lean files
lean_file_index = {}
for lf in _glob.glob('PhysProof/**/*.lean', recursive=True):
    basename = os.path.basename(lf)
    lean_file_index[basename] = lf

# Session briefing — the markdown written by `make session` (.session-briefing.md).
# Dashboard exposes this behind the "Live proof activity" title click.
# Cap at 500KB (briefings are usually 200-400KB; anything larger is flagged as
# a regression in start-session.sh).
briefing = ''
briefing_session_id = ''
if os.path.isfile('.session-briefing.md'):
    try:
        with open('.session-briefing.md') as f:
            briefing = f.read()[:500000]
        first_line = briefing.splitlines()[0] if briefing else ''
        import re as _re
        m = _re.search(r'Session\s+(\d+)', first_line)
        if m:
            briefing_session_id = m.group(1)
    except Exception:
        briefing = ''

# build_status / git_hash: fall back to what is ON DISK rather than to the
# string 'unknown' (s903). These were read only from the environment, which
# start-session.sh sets and the deploy path does not, so every `make deploy`
# published build_status='unknown' no matter how the build had actually gone --
# the publish path re-measuring nothing, again. `.last-build-output.exit` is
# written by scripts/lake-build.sh and `.build-clean-stamp` only exists after a
# clean build, so between them the answer is already recorded.
def _build_status_from_disk():
    env = os.environ.get('BUILD_STATUS', '').strip()
    # The shell's default 'unknown' is not evidence. Preserve explicit error
    # or in-progress states, but even an explicit 'clean' needs a current stamp.
    if env not in ('', 'unknown', 'clean'):
        return env
    try:
        with open('.last-build-output.exit') as result:
            code = result.read().strip()
    except OSError:
        return 'unknown'
    if code != '0':
        return 'errors'
    try:
        stamp = os.stat('.build-clean-stamp').st_mtime_ns
        if not os.path.isdir('PhysProof'):
            return 'unknown'
        inputs = [name for name in os.listdir('.')
                  if name.endswith('.lean') or name.startswith('lakefile.')
                  or name in ('lean-toolchain', 'lake-manifest.json')]
        def unreadable(error):
            raise error
        for directory, _, names in os.walk('PhysProof', onerror=unreadable):
            inputs.extend(os.path.join(directory, name) for name in names if name.endswith('.lean'))
        if any(os.stat(name).st_mtime_ns > stamp for name in inputs):
            return 'unknown'
    except OSError:
        return 'unknown'
    return 'clean'

def _git_hash_from_disk():
    env = os.environ.get('GIT_HASH')
    if env:
        return env
    try:
        import subprocess as _sp
        r = _sp.run(['git', 'rev-parse', '--short', 'HEAD'],
                    capture_output=True, text=True, timeout=10)
        return r.stdout.strip() or 'unknown'
    except Exception:
        return 'unknown'

def _load_session_continuity(path='.session-continuity.json'):
    with open(path) as source:
        report = json.load(source)
    if not isinstance(report, dict) or report.get('schema_version') != 1:
        raise ValueError('Unsupported session continuity schema; refresh before publishing')
    if not isinstance(report.get('sessions'), dict):
        raise ValueError('Session continuity requires a session map')
    for field in ('investigations', 'followups', 'decisions', 'warnings'):
        if not isinstance(report.get(field), list):
            raise ValueError('Session continuity requires ' + field)
    if 'events' in report and not isinstance(report['events'], list):
        raise ValueError('Invalid continuity event archive')
    for field in ('source_revision', 'generated_at'):
        if not isinstance(report.get(field), str) or not report[field].strip():
            raise ValueError('Session continuity requires ' + field)
    return report

session_continuity = _load_session_continuity()

# ROADMAP.md as published at /roadmap (Worker KV "roadmap", GET /api/roadmap).
# Sent whole, never truncated: an over-limit file is left out with a warning
# and the Worker keeps serving its previous copy, whose synced_at says how old
# it is. The limit matches ROADMAP_MAX_CHARS in dashboard/src/api/routes.js.
def _load_roadmap(path='ROADMAP.md', limit=256 * 1024):
    if not os.path.isfile(path):
        return None
    with open(path, encoding='utf-8') as source:
        text = source.read()
    if not text.strip():
        return None
    if len(text.encode('utf-16-le')) // 2 > limit:
        print(f"  WARNING: ROADMAP.md exceeds {limit} characters; not sent (the dashboard keeps its previous copy)", file=sys.stderr)
        return None
    import subprocess as _sp
    revision = None
    uncommitted = None
    try:
        r = _sp.run(['git', 'log', '-1', '--format=%H', '--', path], capture_output=True, text=True, timeout=10)
        candidate = r.stdout.strip()
        if r.returncode == 0 and re.fullmatch(r'[0-9a-f]{7,40}', candidate):
            revision = candidate
        d = _sp.run(['git', 'diff', '--quiet', 'HEAD', '--', path], capture_output=True, timeout=10)
        uncommitted = {0: False, 1: True}.get(d.returncode)
    except Exception:
        pass
    return {'schema_version': 1, 'markdown': text, 'revision': revision, 'uncommitted': uncommitted}

roadmap = _load_roadmap()
with open('.progress-observatory.json') as progress_file:
    progress_report = json.load(progress_file)
if progress_report.get('schema_version') != 1:
    raise ValueError('Unsupported progress evidence schema; refresh before publishing')

payload = {
    'sorry_db': sorry_db,
    'universe_metrics': json.load(open(os.environ['UNIVERSE_FILE'])),
    'audit': audit_db,
    'build_status': _build_status_from_disk(),
    'git_hash': _git_hash_from_disk(),
    'claude_md': claude_md,
    'claude_nature': claude_nature,
    'claude_nature_meta': claude_nature_meta,
    'readme': readme,
    'docs': docs_payload,
    'fun100': fun100,
    'crazy200': crazy200,
    'curious300': curious300,
    'deep400': deep400,
    'honest500': honest500,
    'patient600': patient600,
    'lucid700': lucid700,
    'building800': building800,
    'statement_audit': statement_audit,
    'formalization_telescope': formalization_telescope,
    'references': references,
    'narratives': narratives,
    'mathlib_imports': mathlib_imports,
    'heartbeats': heartbeats,
    'lean_file_index': lean_file_index,
    'intelligence': intelligence if intelligence else None,
    'progress': progress_report,
    'session_continuity': session_continuity,
    'lessons_index': lessons_index,
    'briefing': briefing,
    'briefing_session_id': briefing_session_id,
}
if roadmap is not None:
    payload['roadmap'] = roadmap
with open(os.environ['PAYLOAD_FILE'], 'w') as f:
    json.dump(payload, f)

# Validate: warn about nodes without labels
blank_nodes = [n for n in sorry_db.get('nodes', []) if not n.get('label', '').strip()]
if blank_nodes:
    print(f"  WARNING: {len(blank_nodes)} nodes missing labels: {[n.get('id','?') for n in blank_nodes]}", file=sys.stderr)
PYSCRIPT

if [ ! -s "$PAYLOAD_FILE" ]; then
    echo "  Failed to build payload. Skipping."
    exit 1
fi

# Cloudflare KV values have a 25MB limit. Fail below it as a safety net.
#
# 2026-07-26: raised 8MB → 16MB. The payload had grown to ~8.33MB — about 55KB
# of headroom — so the guard was set to fire on whatever landed next; 30 graph
# annotations (~85KB of .sorry-db) tripped it. Raising the net is the honest
# fix rather than deleting content to fit: nothing here is stale, and the real
# KV ceiling is still 9MB away.
#
# ~1.9MB of the payload is `heartbeats`, which /api/sync writes to the same KV
# key that sync-heartbeats.sh POSTs directly (routes.js "/api/sync" heartbeats
# branch). That duplication is deliberate belt-and-braces, so it is NOT trimmed
# here. The durable fix, when this net is approached again, is to split the
# monolith into per-key syncs rather than to keep raising the number — the
# client fetches this payload whole.
PAYLOAD_SIZE=$(stat -c%s "$PAYLOAD_FILE" 2>/dev/null || stat -f%z "$PAYLOAD_FILE" 2>/dev/null || echo 0)
if [ "$PAYLOAD_SIZE" -gt 16777216 ]; then
    echo "  ❌ Payload too large (${PAYLOAD_SIZE} bytes > 16MB, KV ceiling 25MB)."
    echo "     Do NOT delete live content to fit — split the payload into"
    echo "     per-key syncs (heartbeats is the largest separable block)."
    exit 1
fi

# Push to worker. The sync key goes via stdin (`-H @-`), never as a literal
# -H argument — a CLI arg is readable in /proc/*/cmdline for the duration of
# the request (same pattern as emit.sh; deploy-dashboard.sh uses a 0600
# header file for the same reason).
RESPONSE=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" -X POST "${DASH_URL}/api/sync" \
    --connect-timeout 10 --max-time 180 \
    -H "Content-Type: application/json" \
    -H @- \
    -d "@${PAYLOAD_FILE}" 2>/dev/null || echo -e "\n000")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | head -1)

if [ "$HTTP_CODE" = "200" ]; then
    echo "  ✅ Dashboard synced (${DASH_URL})"
else
    echo "  ❌ Sync failed (HTTP $HTTP_CODE): $BODY"
    exit 1
fi

# Bridge .claude/sessions/ → JOURNAL/ (skip if already done by caller)
if [ -z "${SKIP_BRIDGE:-}" ]; then
    python3 scripts/bridge-journals.py 2>/dev/null || true
fi

# Push ALL session journals with full markdown content (single bulk request)
# Skip if SKIP_JOURNALS is set (used by start-session.sh — journals haven't changed)
if [ -n "${SKIP_JOURNALS:-}" ]; then
    echo "-> Skipping journal push (SKIP_JOURNALS set)"
    exit 0
fi
echo "-> Pushing session journals..."
# Use a temp file for the Python script to avoid bash double-quote escaping
# issues with embedded \\n in curl -w and split() arguments.
PUSH_SCRIPT=$(umask 077 && mktemp /tmp/physproof-push-XXXXXX)
CLEANUP_FILES="$CLEANUP_FILES $PUSH_SCRIPT"
cat > "$PUSH_SCRIPT" << 'PUSH_PY'
import json, glob, re, os, subprocess, sys

files = sorted(glob.glob('JOURNAL/session-*.md'))
if not files:
    print('  No session journals found')
    sys.exit(0)

dash_url = os.environ.get('PHYSPROOF_DASH_URL', '')
sync_key = os.environ.get('PHYSPROOF_SYNC_KEY', '')

if not dash_url or not sync_key:
    print('  ⚠ DASH_URL or SYNC_KEY not set, skipping journal push')
    sys.exit(0)

def extract_title(content):
    # 1. Primary: ## Goal section, first non-blank line.
    gm = re.search(r'^## Goal\s*\n(.+)', content, re.MULTILINE)
    if gm:
        t = gm.group(1).strip()
        if t:
            return t[:200]
    # 2. H1 subtitle: "# Session NNN — <rest>" where <rest> is not a bare date.
    h1 = re.search(r'^#\s+Session\s+\d+\s+(?:—|–|--)\s*(.+?)\s*$',
                   content, re.MULTILINE)
    if h1:
        sub = h1.group(1).strip()
        if sub and not re.match(r'^\d{4}-\d{2}-\d{2}$', sub):
            return sub[:200]
    # Drop the H1 line before scanning the body for candidates 3 and 4.
    body = re.sub(r'^#\s+Session\s+\d+.*\n', '', content, count=1,
                  flags=re.MULTILINE)
    # 3. First bolded tagline near the top of the body.
    for mm in re.finditer(r'\*\*([^*\n]{4,}?)\*\*', body):
        t = mm.group(1).strip()
        if not t:
            continue
        if re.match(r'^[0-9a-f]{6,}$', t):  # commit hash — skip
            continue
        up = t.upper()
        if 'TODO' in up or 'FIXME' in up:
            continue
        return t[:200]
    # 4. First non-blank, non-header body line.
    for line in body.splitlines():
        s = line.strip()
        if not s or s.startswith('#'):
            continue
        s = re.sub(r'^\*+\s*', '', s)
        s = re.sub(r'\s*\*+$', '', s)
        s = s.strip()
        if s:
            return s[:200]
    return ''

def extract_proved_count(content):
    # Explicit metadata wins, including zero. Additive lemmas and prose about
    # earlier proofs are not discharged sorrys.
    front = re.match(r'\A---\s*\n(.*?)\n---(?:\n|\Z)', content, re.DOTALL)
    if front:
        field = re.search(r'^sorrys_proved:\s*(\d+)\s*$', front.group(1), re.MULTILINE)
        if field:
            return int(field.group(1))
    counts = []
    for section in re.finditer(r'^## (?:Sorry status changes?|What (?:I|we) proved|Results)\s*\n(.*?)(?=\n## |\Z)', content, re.MULTILINE | re.DOTALL):
        text = section.group(1)
        explicit = [int(n) for n in re.findall(r'(\d+)\s+sorry(?:s| tokens)?\s+(?:eliminated|proved|resolved)', text)]
        explicit += [int(n) for n in re.findall(r'(\d+)\s+sorry(?:s)?\s*(?:→|->)\s*0', text)]
        transitions = len(re.findall(r'(?:\*\*done\*\*|→\s*done\b)', text))
        counts.append(max([transitions] + explicit))
    # The same result is often restated in several sections. Never sum them.
    return max(counts, default=0)

entries = []
for path in files:
    m = re.search(r'session-(\d+)', path)
    if not m:
        continue
    sid = m.group(1)
    with open(path) as f:
        content = f.read()
    goal = extract_title(content)
    proved = extract_proved_count(content)
    # Companion SVG(s). The canonical desktop artwork is session-NNN.svg
    # (docs/SVG-PROTOCOL.md); an optional re-composed portrait twin lives in
    # session-NNN.mobile.svg and ships as `svg_mobile`. Only emit svg_mobile
    # when the twin exists, so the hundreds of single-artwork sessions stay
    # lean.
    base = re.sub(r'\.md$', '', path)

    def _read_svg(p):
        try:
            with open(p) as sf:
                return sf.read()
        except OSError:
            return ''

    svg_content = _read_svg(base + '.svg')
    svg_mobile = _read_svg(base + '.mobile.svg')
    entry = {
        'session_id': sid,
        'goal': goal,
        'markdown': content,
        'sorrys_proved': proved,
        'svg': svg_content,
    }
    if svg_mobile:
        entry['svg_mobile'] = svg_mobile
    entries.append(entry)

entries.sort(key=lambda e: e['session_id'])

# Push in chunks to avoid 2MB request limit (102 sessions + SVGs > 2MB).
# QW-4 (s469): parallelize chunk POSTs via ThreadPoolExecutor. Each chunk is
# an independent I/O-bound HTTP call; sequential 32-chunk uploads took
# ~30-60s and accounted for most of session-end Phase E's wall time.
# Concurrency limit 8 keeps Cloudflare's per-zone burst protection happy
# while flooring sync time at ~3-8s for the same 32 chunks.
import tempfile, math
from concurrent.futures import ThreadPoolExecutor, as_completed

# `HTTP 000` means curl never got a response, which is FOUR different
# situations wearing one number. s856: 782/782 chunks reported `HTTP 000`
# while the dashboard was serving fine and the credentials were valid — the
# local stub resolver had gone deaf for this zone — and it took four probes
# to tell that apart from "the server is down". curl's own exit code already
# separates them, so report it.
CURL_CAUSES = {
    6: 'DNS: could not resolve host (local resolver, not the server)',
    7: 'could not connect to host',
    28: 'operation timed out',
    35: 'TLS handshake failed',
    60: 'certificate verification failed',
}


def _curl_cause(rc):
    return CURL_CAUSES.get(rc, 'curl exit %d' % rc)

CHUNK_SIZE = 15  # ~15 sessions per chunk keeps well under 2MB
# PARALLEL_WORKERS MUST be 1 (s576). The /api/session handler does a
# read-modify-write on ONE shared KV key ("sessions"): get -> merge -> put.
# Concurrent chunk POSTs race on that single key — Cloudflare throttles
# >1 write/sec to the same key, the un-try/caught put() throws -> HTTP 500
# (this caused 'Chunk 24/28 of 34 failed' on the s576 deploy), AND parallel
# read-modify-write silently clobbers each other's additions (last-write-wins,
# no transactions) even when chunks return 200. Serial writes fix both.
# The QW-4 (s469) parallelization was an unsafe optimization for this endpoint;
# payload prep is cheap, the POSTs are what must be serialized. ~34 sequential
# chunks at session-end is acceptable (~20-35s).
PARALLEL_WORKERS = 1  # MUST stay 1 — single shared-key write, see note above
chunks = [entries[i:i+CHUNK_SIZE] for i in range(0, len(entries), CHUNK_SIZE)]
total_pushed = 0
total_failed = 0


def _push_one_chunk(ci_chunk):
    """POST one chunk; return (ci, n_in_chunk, ok, err_msg)."""
    ci, chunk = ci_chunk
    payload = json.dumps({'sessions': chunk})
    payload_file = tempfile.NamedTemporaryFile(
        mode='w', suffix='.json', prefix='physproof-journals-', delete=False)
    payload_file.write(payload)
    payload_file.close()
    try:
        cmd = ['curl', '-s', '-w', '\n%{http_code}',
               '-X', 'POST',
               dash_url + '/api/session',
               '-H', 'Content-Type: application/json',
               # sync key fed via stdin (-H @-), never in argv — the curl
               # process's command line is readable in /proc/*/cmdline
               '-H', '@-',
               '-d', '@' + payload_file.name]
        try:
            r = subprocess.run(cmd, capture_output=True, timeout=30, text=True,
                               input='X-Sync-Key: ' + sync_key + '\n')
            lines = r.stdout.strip().split('\n')
            code = lines[-1] if lines else '?'
            if code == '200':
                return (ci, len(chunk), True, None)
            if code == '000':
                return (ci, len(chunk), False,
                        'HTTP 000 — ' + _curl_cause(r.returncode))
            return (ci, len(chunk), False, f'HTTP {code}')
        except Exception as e:
            return (ci, len(chunk), False, str(e))
    finally:
        try:
            os.unlink(payload_file.name)
        except Exception:
            pass


# Submit all chunks; results land as they complete (order-independent).
chunk_count = len(chunks)
with ThreadPoolExecutor(max_workers=min(PARALLEL_WORKERS, chunk_count)) as ex:
    futures = [ex.submit(_push_one_chunk, (ci, chunk)) for ci, chunk in enumerate(chunks)]
    for fut in as_completed(futures):
        ci, n, ok, err = fut.result()
        if ok:
            total_pushed += n
        else:
            total_failed += n
            print(f'  ⚠ Chunk {ci+1}/{chunk_count} failed ({err})')

if total_failed == 0:
    print(f'  ✅ Pushed {total_pushed} session journals ({chunk_count} chunks, {PARALLEL_WORKERS}-way parallel)')
else:
    print(f'  ⚠ Pushed {total_pushed}/{total_pushed+total_failed} journals ({total_failed} failed)')
PUSH_PY
python3 "$PUSH_SCRIPT" || echo "  Session journal push failed"

# Verify: check that the latest session journal made it to the dashboard
# `grep -oP` is GNU-only: BSD grep rejects -P, so on macOS this returned
# empty, the dashboard-presence verification below was SILENTLY SKIPPED on
# every satellite run, and the failed grep made the script exit non-zero —
# which `deploy-dashboard.sh` reported as "(push-dashboard failed)" after the
# sync had in fact succeeded (s904; docs/GOTCHAS.md PhysProof-6 family).
LATEST_SESSION=$(ls -1 JOURNAL/session-*.md 2>/dev/null | sort -V | tail -1 \
    | sed -n 's/.*session-\([0-9][0-9]*\)\.md$/\1/p')
if [ -n "$LATEST_SESSION" ]; then
    VERIFY=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" --connect-timeout 10 --max-time 20 "${DASH_URL}/api/session/${LATEST_SESSION}" \
        -H @- 2>/dev/null || echo -e "\n000")
    VERIFY_CODE=$(echo "$VERIFY" | tail -1)
    if [ "$VERIFY_CODE" = "200" ]; then
        echo "  ✅ Verified: session $LATEST_SESSION present on dashboard"
    else
        echo "  ⚠ Verification failed for session $LATEST_SESSION (HTTP $VERIFY_CODE) — retrying..."
        # Single retry
        sleep 2
        VERIFY2=$(printf 'X-Sync-Key: %s\n' "$SYNC_KEY" | curl -s -w "\n%{http_code}" --connect-timeout 10 --max-time 20 "${DASH_URL}/api/session/${LATEST_SESSION}" \
            -H @- 2>/dev/null || echo -e "\n000")
        VERIFY2_CODE=$(echo "$VERIFY2" | tail -1)
        if [ "$VERIFY2_CODE" = "200" ]; then
            echo "  ✅ Verified on retry: session $LATEST_SESSION present on dashboard"
        else
            echo "  ❌ Session $LATEST_SESSION NOT on dashboard after retry (HTTP $VERIFY2_CODE)"
        fi
    fi
fi
