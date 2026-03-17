#!/bin/bash
# sorry-scan.sh — Scans all .lean files and generates/updates .sorry-db
# Groups sorrys by parent declaration (theorem/def/lemma/etc.)
# Usage: ./scripts/sorry-scan.sh

set -euo pipefail

LEAN_DIR="PhysProof"
if [ ! -d "$LEAN_DIR" ]; then
    for d in physproof src lib; do
        if [ -d "$d" ]; then LEAN_DIR="$d"; break; fi
    done
fi
[ ! -d "$LEAN_DIR" ] && echo "ERROR: Cannot find Lean source directory." && exit 1

echo "Scanning $LEAN_DIR/ for sorry's..."

python3 - "$LEAN_DIR" ".sorry-db" << 'PYEOF'
import json, re, os, sys, glob
from datetime import datetime

lean_dir = sys.argv[1]
db_file = sys.argv[2]

# ── @dashboard block parser ──
DASHBOARD_RE = re.compile(r'/- @dashboard\s*\n(.*?)-/', re.DOTALL)

def parse_dashboard_block(block_text, filepath):
    """Parse a /- @dashboard ... -/ block into a node dict.

    Format: metadata key:value pairs, optionally followed by a --- separator
    and a markdown body (the unified module documentation).
    """
    node = {'file': filepath}
    links = []
    in_links = False

    # Split on --- separator: metadata above, body below
    parts = re.split(r'\n---\s*\n', block_text, maxsplit=1)
    metadata_text = parts[0]
    if len(parts) > 1:
        node['body'] = parts[1].strip()

    for line in metadata_text.strip().split('\n'):
        line = line.rstrip()

        # Links section: lines starting with "  - "
        if in_links:
            m = re.match(r'\s+-\s+(.+)\s*\|\s*(\S+)\s*\|\s*(\S+)', line)
            if m:
                links.append({'title': m.group(1).strip(), 'url': m.group(2).strip(), 'type': m.group(3).strip()})
                continue
            # Non-link line while in links section means links ended
            if line.strip() and not line.startswith('  '):
                in_links = False
            else:
                continue

        # Key: value pairs
        m = re.match(r'^(\w+):\s*(.*)', line)
        if m:
            key, val = m.group(1), m.group(2).strip()
            if key == 'links':
                in_links = True
                continue
            elif key == 'phase':
                node[key] = int(val) if val else 0
            elif key in ('blocks', 'blockedBy'):
                node[key] = [x.strip() for x in val.split(',') if x.strip()] if val else []
            elif key == 'milestone':
                node[key] = val.lower() == 'true'
            elif key == 'audit':
                node[key] = val.lower() == 'true'
            else:
                node[key] = val

    if links:
        node['links'] = links

    return node

def extract_dashboard_nodes(filepath, content):
    """Extract all @dashboard blocks from a file."""
    nodes = []
    for m in DASHBOARD_RE.finditer(content):
        node = parse_dashboard_block(m.group(1), filepath)
        if 'id' in node:
            nodes.append(node)
    return nodes

# ── sorry scanner ──

DECL_RE = re.compile(
    r'^(theorem|def|noncomputable\s+def|lemma|instance|structure|class)\s+'
    r'([A-Za-z_][A-Za-z0-9_.:\'\u00b7]*)',
    re.MULTILINE
)

# Load old db for preserving annotations
old_db = {}
if os.path.exists(db_file):
    try:
        with open(db_file) as f:
            for s in json.load(f).get("sorrys", []):
                key = (s.get("file", ""), s.get("name", ""))
                old_db[key] = s
    except (json.JSONDecodeError, KeyError):
        pass

entries = []  # grouped by (file, declaration)
all_nodes = []  # @dashboard nodes extracted from source files

for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
    with open(filepath) as f:
        lines = f.readlines()
        content = ''.join(lines)

    # Extract @dashboard metadata blocks
    file_nodes = extract_dashboard_nodes(filepath, content)
    all_nodes.extend(file_nodes)

    # Count axiom declarations in this file
    axiom_count = len(re.findall(r'^axiom\s+', content, re.MULTILINE))
    for fn in file_nodes:
        fn['axiom_count'] = axiom_count

    # Find all declarations with their line numbers
    decls = []
    for m in DECL_RE.finditer(content):
        kind = m.group(1).replace('noncomputable ', '')
        name = m.group(2)
        line = content[:m.start()].count('\n') + 1
        decls.append((line, kind, name))

    # Find all sorry occurrences (not in comments)
    sorry_lines = []
    comment_depth = 0
    for i, line_text in enumerate(lines, 1):
        stripped = line_text.strip()
        # Track nested block comments: /- can nest inside /- ... -/
        opens = stripped.count('/-')
        closes = stripped.count('-/')
        if opens > 0 or closes > 0:
            comment_depth = max(0, comment_depth + opens - closes)
        if comment_depth > 0:
            continue
        # Skip lines that are entirely within block comment transitions
        if opens > 0 and closes > 0 and opens == closes:
            # Line like "/- comment -/ sorry" — conservatively skip
            # (sorry on same line as block comment is rare in Lean)
            continue
        if opens > 0 or (closes > 0 and comment_depth == 0 and opens == 0):
            # Line that opens or only closes a comment — skip
            continue
        if stripped.startswith('--'):
            continue
        # Skip sorry mentions in comment suffixes, string literals, and metadata
        code_part = line_text.split('--')[0]  # strip line comments
        if 'sorry' in code_part:
            # Skip if it's in a string or metadata reference
            if any(skip in code_part for skip in ['sorry-db', 'sorry-scan', '.sorry', 'SORRY STATUS']):
                continue
            # Count actual sorry tokens (not substrings of other words)
            for m in re.finditer(r'\bsorry\b', code_part):
                sorry_lines.append(i)

    if not sorry_lines:
        continue

    # Group sorry lines by enclosing declaration
    groups = {}  # name -> {info}
    for sl in sorry_lines:
        # Find enclosing declaration (last decl before this line)
        enclosing = None
        for dl, dk, dn in reversed(decls):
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
                'sorry_lines': [],
            }
        groups[key]['sorry_count'] += 1
        groups[key]['sorry_lines'].append(sl)

    # Extract metadata for each group
    for name, g in groups.items():
        # Get the declaration line and extract a description
        decl_line_idx = g['line'] - 1
        decl_text = lines[decl_line_idx].strip() if decl_line_idx < len(lines) else ''

        # Look for docstring above the declaration (up to 10 lines back)
        description = ''
        for i in range(max(0, decl_line_idx - 10), decl_line_idx):
            l = lines[i].strip()
            if l.startswith('/--'):
                # Collect docstring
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

        # Look for SORRY STATUS / DIFFICULTY / STRATEGY in nearby lines
        context_start = min(g['sorry_lines']) - 1
        context_end = min(context_start + 12, len(lines))
        context = ''.join(lines[context_start:context_end])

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

        reference = ''
        rm = re.search(r'REFERENCE:\s*(.+)', context)
        if rm:
            reference = rm.group(1).strip()[:200]

        entry = {
            'file': g['file'],
            'line': g['line'],
            'name': f"{g['kind']} {g['name']}",
            'kind': g['kind'],
            'decl_name': g['name'],
            'status': 'open',
            'difficulty': difficulty,
            'sorry_count': g['sorry_count'],
            'description': description,
            'strategy': strategy,
            'reference': reference,
            'estimated_lines': 0,
            'blocked_by': [],
            'blocks': [],
            'attempts': 0,
            'last_attempt': None,
            'last_attempt_notes': '',
            'tags': [],
            'dummy_model_candidate': None,
            'is_axiom_candidate': False,
            'downgrade_strategy': '',
            'universe_polymorphism': [],
            'missing_typeclasses': [],
            'known_elaborator_errors': '',
            'required_mathlib_imports': [],
            'external_tracker_url': '',
            'statement_typechecks': True,
        }

        # Preserve old annotations
        old_key = (g['file'], entry['name'])
        # Also try old format (name without kind prefix)
        old_key2 = (g['file'], g['name'])
        old = old_db.get(old_key) or old_db.get(old_key2)
        if old:
            for field in ['status', 'difficulty', 'estimated_lines', 'blocked_by',
                          'blocks', 'attempts', 'last_attempt', 'last_attempt_notes',
                          'strategy', 'reference', 'tags',
                          'dummy_model_candidate', 'is_axiom_candidate',
                          'downgrade_strategy', 'universe_polymorphism',
                          'missing_typeclasses', 'known_elaborator_errors',
                          'required_mathlib_imports', 'external_tracker_url',
                          'statement_typechecks']:
                if field in old and old[field]:
                    entry[field] = old[field]

        entries.append(entry)

# Mark old entries that disappeared as done, and preserve already-done entries
for (old_file, old_name), old_entry in old_db.items():
    if not any((s['name'] == old_name or s.get('decl_name', '') == old_name) for s in entries if s['file'] == old_file):
        if old_entry.get('status') != 'done':
            old_entry['status'] = 'done'
            old_entry['last_attempt'] = datetime.now().isoformat()
            if 'sorry_count' not in old_entry:
                old_entry['sorry_count'] = 1
        # Always preserve done entries (both newly-done and previously-done)
        entries.append(old_entry)

# Sort by file then line
entries.sort(key=lambda e: (e.get('file', ''), e.get('line', 0)))

open_entries = [s for s in entries if s['status'] != 'done']
done_entries = [s for s in entries if s['status'] == 'done']
total_sorry_tokens = sum(s.get('sorry_count', 1) for s in open_entries)

# ── Phase stats (authoritative, computed from nodes + sorrys) ──
# Build file → phase mapping from @dashboard nodes
file_to_phase = {}
for n in all_nodes:
    f = n.get('file', '')
    if f and 'phase' in n:
        file_to_phase[f] = n['phase']

phase_stats = {}
for p in range(6):
    phase_stats[str(p)] = {'open': 0, 'done': 0, 'open_tokens': 0, 'done_tokens': 0}

for s in entries:
    f = s.get('file', '')
    phase = file_to_phase.get(f)
    if phase is None:
        continue
    pk = str(phase)
    sc = s.get('sorry_count', 1)
    if s.get('status') == 'done':
        phase_stats[pk]['done'] += 1
        phase_stats[pk]['done_tokens'] += sc
    else:
        phase_stats[pk]['open'] += 1
        phase_stats[pk]['open_tokens'] += sc

# ── Derive node status from sorry data + dependency graph (authoritative) ──
# Group sorry statuses by file
file_sorry_statuses = {}
for s in entries:
    f = s.get('file', '')
    if f not in file_sorry_statuses:
        file_sorry_statuses[f] = []
    file_sorry_statuses[f].append(s.get('status', 'open'))

# Pass 1: derive base status from sorry data (ignoring dependencies)
node_by_id = {}
for n in all_nodes:
    node_by_id[n.get('id', '')] = n
    f = n.get('file', '')
    statuses = file_sorry_statuses.get(f, [])
    if not statuses:
        n['status'] = 'done'
        n['sorry_count'] = 0
    else:
        done_count = statuses.count('done')
        if done_count == len(statuses):
            n['status'] = 'done'
        elif 'stuck' in statuses:
            n['status'] = 'stuck'
        elif 'in-progress' in statuses:
            n['status'] = 'in-progress'
        elif 'blocked' in statuses and all(s in ('blocked', 'done') for s in statuses):
            n['status'] = 'blocked'
        else:
            n['status'] = 'open'  # tentative — may become 'ready' or 'blocked' after dep check
        n['sorry_count'] = sum(
            s.get('sorry_count', 1) for s in entries
            if s.get('file') == f and s.get('status') != 'done'
        )

# Pass 2: check dependencies to distinguish open → ready or blocked
# A node is 'ready' if all its blockedBy dependencies are 'done'
# A node is 'blocked' if any blockedBy dependency is not 'done'
for n in all_nodes:
    if n['status'] != 'open':
        continue  # only reclassify 'open' nodes
    blocked_by = n.get('blockedBy', [])
    if not blocked_by:
        n['status'] = 'ready'  # no dependencies → ready
    else:
        all_deps_done = all(
            node_by_id.get(dep, {}).get('status') == 'done'
            for dep in blocked_by
        )
        n['status'] = 'ready' if all_deps_done else 'blocked'

db = {
    'generated': datetime.now().isoformat(),
    'stats': {
        'total': len(open_entries),
        'total_sorry_tokens': total_sorry_tokens,
        'done': len(done_entries),
        'ready': len([s for s in entries if s['status'] in ('open', 'ready')]),
        'blocked': len([s for s in entries if s['status'] == 'blocked']),
        'stuck': len([s for s in entries if s['status'] == 'stuck']),
        'in_progress': len([s for s in entries if s['status'] == 'in-progress']),
        'phases': phase_stats,
    },
    'sorrys': entries,
    'nodes': all_nodes
}

tmp_file = db_file + '.tmp'
with open(tmp_file, 'w') as f:
    json.dump(db, f, indent=2)
os.replace(tmp_file, db_file)

print(f"Sorry database updated: {len(open_entries)} declarations, {total_sorry_tokens} sorry tokens, {len(done_entries)} done, {len(all_nodes)} dashboard nodes")
if done_entries:
    new_done = [s for s in done_entries if (s.get('last_attempt') or '').startswith(datetime.now().strftime('%Y-%m-%d'))]
    if new_done:
        print(f"  {len(new_done)} newly resolved today!")
PYEOF

echo "Database written to .sorry-db"
