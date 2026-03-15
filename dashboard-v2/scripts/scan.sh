#!/bin/bash
# scan.sh -- v2 sorry scanner for PhysProof dashboard
#
# Scans all PhysProof/*.lean files and extracts:
#   - Sorry entries grouped by parent declaration
#   - Dependency edges (import relationships between PhysProof modules)
#   - Proved theorem/lemma bodies for the proof showcase
#   - Stats by file, phase, and totals
#
# Outputs JSON to stdout and optionally POSTs to the v2 dashboard API.
#
# Usage:
#   ./dashboard-v2/scripts/scan.sh              # Print JSON + POST to v2 API
#   ./dashboard-v2/scripts/scan.sh | jq .       # Pretty-print output
#   PHYSPROOF_V2_URL="" ./dashboard-v2/scripts/scan.sh  # JSON only, no POST
#
# Environment:
#   PHYSPROOF_V2_URL   - v2 dashboard URL (e.g. https://gsd.physproof.thisness.us)
#   PHYSPROOF_SYNC_KEY - API auth token for writes
#
# This script is INDEPENDENT of v1's scripts/sorry-scan.sh.
# It reads .sorry-db only to preserve existing annotations.

set -euo pipefail

# Find project root relative to script location
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# Load env
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs) 2>/dev/null || true
fi

V2_URL="${PHYSPROOF_V2_URL:-}"
SYNC_KEY="${PHYSPROOF_SYNC_KEY:-}"

# Run the Python scanner and capture JSON output
SCAN_OUTPUT=$(python3 - "PhysProof" << 'PYEOF'
import json, re, os, sys, glob

lean_dir = sys.argv[1]

if not os.path.isdir(lean_dir):
    print(json.dumps({"error": f"Directory {lean_dir} not found"}), file=sys.stderr)
    sys.exit(1)

# ----- Declaration regex -----
DECL_RE = re.compile(
    r'^(theorem|def|noncomputable\s+def|lemma|instance|structure|class)\s+'
    r'([A-Za-z_][A-Za-z0-9_.\'\u00b7]*)',
    re.MULTILINE
)

# ----- Import regex (PhysProof internal imports only) -----
IMPORT_RE = re.compile(r'^import\s+PhysProof\.(.+)$', re.MULTILINE)

# ----- Load old .sorry-db for annotation preservation -----
old_db = {}
if os.path.exists('.sorry-db'):
    try:
        with open('.sorry-db') as f:
            for s in json.load(f).get('sorrys', []):
                key = (s.get('file', ''), s.get('name', ''))
                old_db[key] = s
                # Also index by decl_name for fallback matching
                if 'decl_name' in s:
                    old_db[(s.get('file', ''), s['decl_name'])] = s
    except (json.JSONDecodeError, KeyError):
        pass

# ----- Phase classification by directory -----
def classify_phase(filepath):
    """Map a file path to a phase category."""
    parts = filepath.replace(lean_dir + '/', '').split('/')
    if not parts:
        return 'Other'
    top = parts[0]
    phase_map = {
        'Analysis': 'Analysis',
        'Geometry': 'Geometry',
        'Algebra': 'Algebra',
        'Foundations': 'Foundations',
        'Targets': 'Targets',
    }
    if top == 'Physics' and len(parts) > 1:
        sub = parts[1]
        return f'Physics/{sub}'
    return phase_map.get(top, 'Other')

# ----- File path to module path -----
def file_to_module(filepath):
    """Convert PhysProof/Foo/Bar.lean -> PhysProof.Foo.Bar"""
    mod = filepath.replace('/', '.').replace('.lean', '')
    return mod

# ----- Scan all .lean files -----
sorrys = []
edges = []
proofs = []
stats_by_file = {}
stats_by_phase = {}
total_files_scanned = 0

for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
    total_files_scanned += 1
    with open(filepath) as f:
        lines = f.readlines()
        content = ''.join(lines)

    source_module = file_to_module(filepath)

    # ----- Extract dependency edges (imports) -----
    for m in IMPORT_RE.finditer(content):
        target_module = 'PhysProof.' + m.group(1)
        edges.append({
            'source': source_module,
            'target': target_module,
        })

    # ----- Find all declarations with line numbers -----
    decls = []
    for m in DECL_RE.finditer(content):
        kind = m.group(1).replace('noncomputable ', '')
        name = m.group(2)
        line = content[:m.start()].count('\n') + 1
        decls.append((line, kind, name, m.start()))

    # ----- Find all sorry occurrences (not in comments) -----
    sorry_lines = []
    in_block_comment = False
    for i, line_text in enumerate(lines, 1):
        stripped = line_text.strip()
        # Track block comments
        if '/-' in stripped:
            in_block_comment = True
        if '-/' in stripped:
            in_block_comment = False
            continue
        if in_block_comment:
            continue
        if stripped.startswith('--'):
            continue
        # Strip line comments
        code_part = line_text.split('--')[0]
        if 'sorry' in code_part:
            # Skip references to sorry-db, sorry-scan, etc.
            if any(skip in code_part for skip in ['sorry-db', 'sorry-scan', '.sorry', 'SORRY STATUS', 'sorry_']):
                continue
            # Count actual sorry tokens
            for sm in re.finditer(r'\bsorry\b', code_part):
                sorry_lines.append(i)

    # ----- Group sorrys by enclosing declaration -----
    groups = {}
    for sl in sorry_lines:
        enclosing = None
        for dl, dk, dn, _ in reversed(decls):
            if dl <= sl:
                enclosing = (dl, dk, dn)
                break
        if enclosing is None:
            enclosing = (1, 'unknown', f'unknown_line_{sl}')

        dl, dk, dn = enclosing
        key = dn
        if key not in groups:
            groups[key] = {
                'kind': dk,
                'name': dn,
                'file': filepath,
                'line': dl,
                'sorry_count': 0,
            }
        groups[key]['sorry_count'] += 1

    # ----- Build sorry entries with annotations -----
    for name, g in groups.items():
        decl_line_idx = g['line'] - 1

        # Extract description from docstring
        description = ''
        for i in range(max(0, decl_line_idx - 10), decl_line_idx):
            l = lines[i].strip()
            if l.startswith('/--'):
                doc_lines = []
                for j in range(i, min(len(lines), decl_line_idx)):
                    doc_lines.append(lines[j].strip())
                    if '-/' in lines[j]:
                        break
                description = ' '.join(doc_lines)
                description = re.sub(r'/--\s*', '', description)
                description = re.sub(r'\s*-/.*', '', description)
                description = description[:200]
                break

        # Extract strategy/difficulty from nearby context
        context_lines = lines[max(0, g['line']-1):min(len(lines), g['line']+15)]
        context = ''.join(context_lines)

        difficulty = 'unknown'
        for d, pattern in [('trivial', r'trivial'), ('easy', r'\beasy\b'),
                           ('very-hard', r'very.hard'), ('hard', r'\bhard\b'),
                           ('medium', r'medium')]:
            if re.search(pattern, context, re.IGNORECASE):
                difficulty = d
                break

        strategy = ''
        sm = re.search(r'STRATEGY:\s*(.+)', context)
        if sm:
            strategy = sm.group(1).strip()[:300]

        entry = {
            'name': g['name'],
            'file': g['file'],
            'line': g['line'],
            'kind': g['kind'],
            'sorry_count': g['sorry_count'],
            'description': description,
            'strategy': strategy,
            'difficulty': difficulty,
            'status': 'open',
        }

        # Preserve annotations from old .sorry-db
        old_key1 = (g['file'], f"{g['kind']} {g['name']}")
        old_key2 = (g['file'], g['name'])
        old = old_db.get(old_key1) or old_db.get(old_key2)
        if old:
            for field in ['description', 'strategy', 'difficulty', 'status']:
                if field in old and old[field]:
                    entry[field] = old[field]

        sorrys.append(entry)

    # ----- Track per-file and per-phase stats -----
    file_sorry_count = len(groups)
    file_proved_count = 0
    phase = classify_phase(filepath)

    # ----- Extract proved theorem/lemma bodies -----
    sorry_decl_names = set(groups.keys())
    for idx, (dl, dk, dn, dstart) in enumerate(decls):
        if dk in ('theorem', 'lemma', 'def') and dn not in sorry_decl_names:
            # This declaration has no sorry -- it's proved
            file_proved_count += 1

            # Capture body: from declaration line to next declaration or end of file
            start_line = dl - 1
            if idx + 1 < len(decls):
                end_line = decls[idx + 1][0] - 1
            else:
                end_line = len(lines)

            body = ''.join(lines[start_line:end_line]).rstrip()
            # Only include substantial proofs (> 3 lines, skip trivial #check wrappers)
            if body.count('\n') >= 3 and len(body) > 80:
                proofs.append({
                    'name': dn,
                    'file': filepath,
                    'body': body[:2000],  # Cap at 2KB per proof
                })

    stats_by_file[filepath] = {
        'open': file_sorry_count,
        'proved': file_proved_count,
    }
    if phase not in stats_by_phase:
        stats_by_phase[phase] = {'open': 0, 'proved': 0, 'files': 0}
    stats_by_phase[phase]['open'] += file_sorry_count
    stats_by_phase[phase]['proved'] += file_proved_count
    stats_by_phase[phase]['files'] += 1

# ----- Compute overall stats -----
open_count = len(sorrys)
done_count = sum(v['proved'] for v in stats_by_file.values())
total_count = open_count + done_count

result = {
    'sorry_db': {
        'stats': {
            'open': open_count,
            'done': done_count,
            'total': total_count,
            'files_scanned': total_files_scanned,
            'by_file': stats_by_file,
            'by_phase': stats_by_phase,
        },
        'sorrys': sorrys,
        'edges': edges,
        'proofs': proofs,
    }
}

print(json.dumps(result))

# Summary to stderr (so stdout is clean JSON)
print(f"Scanned {total_files_scanned} files, found {open_count} sorrys in {open_count} declarations, {done_count} proved, {len(edges)} edges", file=sys.stderr)
PYEOF
)

# Output JSON to stdout
echo "$SCAN_OUTPUT"

# POST to v2 API if configured
if [ -n "$V2_URL" ] && [ -n "$SYNC_KEY" ]; then
    # Reject non-HTTPS
    case "$V2_URL" in
        https://*)
            # Resolve DNS via Cloudflare
            DASH_HOST=$(echo "$V2_URL" | sed 's|https://||;s|/.*||')
            DASH_IP=$(dig +short "$DASH_HOST" @1.1.1.1 2>/dev/null | head -1)
            RESOLVE_OPT=""
            if [ -n "$DASH_IP" ]; then
                RESOLVE_OPT="--resolve ${DASH_HOST}:443:${DASH_IP}"
            fi

            curl -s $RESOLVE_OPT -X POST "${V2_URL}/api/state" \
                -H "Content-Type: application/json" \
                -H "X-Sync-Key: ${SYNC_KEY}" \
                -d "$SCAN_OUTPUT" \
                --max-time 10 \
                > /dev/null 2>&1 || true

            # Summary line to stderr
            SORRY_COUNT=$(echo "$SCAN_OUTPUT" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['sorry_db']['sorrys']))" 2>/dev/null || echo "?")
            EDGE_COUNT=$(echo "$SCAN_OUTPUT" | python3 -c "import sys,json; print(len(json.load(sys.stdin)['sorry_db']['edges']))" 2>/dev/null || echo "?")
            echo "Posted to ${V2_URL}/api/state: ${SORRY_COUNT} sorrys, ${EDGE_COUNT} edges" >&2
            ;;
        *)
            echo "Skipping POST: non-HTTPS URL" >&2
            ;;
    esac
fi
