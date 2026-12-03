#!/bin/bash
# sorry-scan.sh — Scans all .lean files and generates/updates .sorry-db
# Groups sorrys by parent declaration (theorem/def/lemma/etc.)
# Writes with backup + post-write JSON validation (restores .sorry-db.bak on corruption)
# Refuses to run on an unparseable .sorry-db, and refuses any write that would
# shed done-entry provenance (count-floor guard; SORRY_SCAN_ALLOW_DONE_DROP=1
# overrides). Entries whose file disappeared flip to 'orphaned', never 'done'.
# Usage: ./scripts/sorry-scan.sh

set -euo pipefail

LEAN_DIR="PhysProof"
if [ ! -d "$LEAN_DIR" ]; then
    for d in physproof src lib; do
        if [ -d "$d" ]; then LEAN_DIR="$d"; break; fi
    done
fi
[ ! -d "$LEAN_DIR" ] && echo "ERROR: Cannot find Lean source directory." && exit 1

# Serialize the whole read-modify-write under flock (same pattern as
# lake-build.sh). The pre-commit hook and the session loop both run scans;
# unserialized writers race on .sorry-db. SORRY_SCAN_NO_LOCK=1 skips.
LOCK_FILE=".sorry-db.lock"
if [ "${SORRY_SCAN_NO_LOCK:-}" != "1" ]; then
    exec 9>"$LOCK_FILE"
    if ! flock -w 120 9; then
        echo "ERROR: sorry-scan: could not acquire $LOCK_FILE within 120s — another .sorry-db writer is running." >&2
        exit 1
    fi
fi

DB_OUT="${SORRY_DB_OUT:-.sorry-db}"
DB_IN="${SORRY_DB_IN:-$DB_OUT}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Scanning $LEAN_DIR/ (and vendored sources, counted separately) for sorry's..."

python3 - "$LEAN_DIR" "$DB_OUT" "$DB_IN" "$SCRIPT_DIR" << 'PYEOF'
import json, re, os, sys, glob
import importlib.util
from datetime import datetime

lean_dir = sys.argv[1]
db_file = sys.argv[2]
db_in_file = sys.argv[3] if len(sys.argv) > 3 else db_file
script_dir = sys.argv[4] if len(sys.argv) > 4 else 'scripts'

# Vendored Lean sources (vendor/lean-quantuminfo) are compiled into the package
# and imported by the root module, so their sorry/axiom tokens belong to the
# trusted base. They are scanned with the same tokenizer but reported ONLY in
# stats.vendored: they never become .sorry-db entries, never feed the project's
# open/done/total headline, and never touch done-provenance. The root list
# comes from scripts/_lean_sources.py, the one source-root list (COR-9).
_ls_spec = importlib.util.spec_from_file_location(
    '_lean_sources', os.path.join(script_dir, '_lean_sources.py'))
_lean_sources = importlib.util.module_from_spec(_ls_spec)
_ls_spec.loader.exec_module(_lean_sources)
vendored_files = []
for _vd in _lean_sources.vendored_dirs():
    vendored_files += sorted(glob.glob(os.path.join(_vd, '**/*.lean'), recursive=True))
vendored_set = set(vendored_files)
vendored_bucket = {
    'roots': list(_lean_sources.vendored_dirs()),
    'files_scanned': len(vendored_files),
    'files_with_sorry': 0,
    'sorry_tokens': 0,
    'axioms': [],
    'by_file': {},
}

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
    r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*'
    r'(theorem|def|opaque|abbrev|lemma|instance|structure|class)\s+'
    r'([A-Za-z_\u0391-\u03C9]'                     # first char: letter or Greek
    r'[A-Za-z0-9_.:\'\u00b7\u2070-\u209f\u0391-\u03C9]*)',  # rest: + superscript/subscript + Greek
    re.MULTILINE
)

# Load old db for preserving annotations
old_db = {}
old_db_by_decl = {}  # secondary index by (file, decl_name) for cross-kind matching
old_db_parsed_ok = False  # gates the .bak refresh below
old_done_count = 0        # raw done-status entries in the old db
old_published_done = 0    # previously-PUBLISHED headline (stats.done); provenance-aware floor
old_prov_census = {}      # previous provenance census, for the anti-laundering delta check
old_meta = {}             # previous `meta` block (holds the vacuous-gate baseline)
if os.path.exists(db_in_file):
    try:
        with open(db_in_file) as f:
            _old_json = json.load(f)
        for s in _old_json.get("sorrys", []):
            key = (s.get("file", ""), s.get("name", ""))
            old_db[key] = s
            if s.get("status") == "done":
                old_done_count += 1
            decl_name = s.get("decl_name", "")
            if decl_name:
                old_db_by_decl[(s.get("file", ""), decl_name)] = s
        _old_stats = _old_json.get("stats", {})
        old_published_done = _old_stats.get("done", old_done_count)
        old_prov_census = _old_stats.get("provenance_census", {}) or {}
        # s891: carry `meta` across the rebuild. The db literal below is a fresh
        # four-key dict (generated/stats/sorrys/nodes), so every scan dropped
        # `meta` -- and `meta.vacuous_count` is the BASELINE of end-session.sh's
        # vacuous-regression gate. That gate reads it at line ~135 (default -1)
        # and at line ~592 treats -1 as "first baseline", i.e. it SKIPS the
        # comparison. With the key destroyed by the scan, the "!! VACUOUS
        # REGRESSION" branch cannot be reached. Invisible in git because
        # end-session.sh re-adds the key at line ~798 before the commit, so
        # every committed .sorry-db has it and only the working tree between
        # scan and close-out does not. Observed live in the s891 working tree
        # (index and HEAD carry meta, worktree does not) and in the s839/s840
        # close-out logs, both of which print "(first baseline)". s849 printed
        # "(unchanged)", so the baseline does sometimes survive and the full
        # story is not established -- but carrying it forward is correct in
        # every case, and makes the gate's baseline durable rather than
        # dependent on which lifecycle path ran.
        old_meta = _old_json.get("meta") or {}
        old_db_parsed_ok = True
    except (json.JSONDecodeError, KeyError, AttributeError, TypeError, ValueError) as e:
        # An unparseable db must never degrade to an empty old_db: the rewrite
        # below would silently drop every done entry (the proof-provenance
        # record). Refuse instead.
        print(f"ERROR: existing {db_file} cannot be parsed: {e}", file=sys.stderr)
        print(f"ERROR: refusing to scan — restore {db_file} from {db_file}.bak or git, then re-run.", file=sys.stderr)
        sys.exit(1)

entries = []  # grouped by (file, declaration)
all_nodes = []  # @dashboard nodes extracted from source files

def _strip_block_comments(src: str) -> str:
    """Replace `/- ... -/` block comments (nested-aware) with same-shape whitespace
    so that line numbers and column positions are preserved. Prevents DECL_RE
    from matching English prose like "theorem applies directly" inside /-! blocks
    (phantom-entry bug observed in session 241)."""
    out = []
    i = 0
    n = len(src)
    depth = 0
    while i < n:
        if depth == 0 and i + 1 < n and src[i] == '/' and src[i+1] == '-':
            depth = 1
            out.append('  ')
            i += 2
            continue
        if depth > 0:
            if i + 1 < n and src[i] == '/' and src[i+1] == '-':
                depth += 1
                out.append('  ')
                i += 2
                continue
            if i + 1 < n and src[i] == '-' and src[i+1] == '/':
                depth -= 1
                out.append('  ')
                i += 2
                continue
            out.append('\n' if src[i] == '\n' else ' ')
            i += 1
            continue
        out.append(src[i])
        i += 1
    return ''.join(out)


# Node axiom_count regex. Must accept the modifier prefixes and leading
# indentation that real declarations carry: the original `^axiom\s+` counted
# only column-0 `axiom`, so every `private axiom` was invisible and 11 dashboard
# nodes shipped axiom_count=0 for files carrying 1-16 axioms (worst:
# ScalarField.lean, 16 `private axiom freeScalarField_*`). The node-inspect
# panel reads this field to choose between "proved" and "N axioms", so an
# undercount renders an axiom-carrying module as clean. Same shape as AXIOM_RE
# below, which is defined after this loop runs and so cannot be reused here.
_NODE_AXIOM_RE = re.compile(
    r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*axiom\s+',
    re.MULTILINE)

# `axiom <name>` also occurs at line-start INSIDE Lean string literals — e.g.
# the linter's own `m!"... silent \<newline> axiom contagion ..."` message,
# which wraps across lines via a trailing backslash. Those are prose, not
# declarations, so drop string spans before counting. The class deliberately
# admits newlines: a Lean string may span lines, and a single-line-only pattern
# leaves exactly the wrapped case (the one that actually bites) unstripped.
# re.S matters: without it the escape branch `\\.` cannot match a backslash
# followed by a newline, which is exactly how Lean continues a wrapped string —
# the one shape this strip exists to catch.
_STRING_LITERAL_RE = re.compile(r'"(?:[^"\\]|\\.)*"', re.S)


def _strip_string_literals(src: str) -> str:
    return _STRING_LITERAL_RE.sub('""', src)


_VENDORED_AXIOM_NAME_RE = re.compile(
    r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*axiom\s+(\S+)',
    re.MULTILINE)

for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)) + vendored_files:
    is_vendored = filepath in vendored_set
    with open(filepath, encoding='utf-8') as f:
        lines = f.readlines()
        content = ''.join(lines)
    # Declarations must be scanned against comment-stripped content so that
    # English prose inside `/-! ... -/` blocks (e.g. "theorem applies directly")
    # is not mistaken for a Lean declaration.
    scan_content = _strip_block_comments(content)

    if is_vendored:
        # Blank string literals in place (newlines kept) so line numbers hold.
        _vstripped = _STRING_LITERAL_RE.sub(
            lambda _s: re.sub(r'[^\n]', ' ', _s.group(0)), scan_content)
        for _m in _VENDORED_AXIOM_NAME_RE.finditer(_vstripped):
            vendored_bucket['axioms'].append({
                'name': _m.group(1), 'file': filepath.replace(os.sep, '/'),
                'line': _vstripped[:_m.start()].count('\n') + 1})

    # Extract @dashboard metadata blocks (project sources only)
    file_nodes = [] if is_vendored else extract_dashboard_nodes(filepath, content)
    all_nodes.extend(file_nodes)

    # Count axiom declarations in this file
    axiom_count = len(_NODE_AXIOM_RE.findall(_strip_string_literals(scan_content)))
    for fn in file_nodes:
        fn['axiom_count'] = axiom_count

    # Find all declarations with their line numbers
    # Also detect anonymous instances: "instance : Foo" or "instance (args) : Foo"
    ANON_INST_RE = re.compile(
        r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
        r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*'
        r'instance\s+(?=[:({\[])',
        re.MULTILINE,
    )

    decls = []
    for m in DECL_RE.finditer(scan_content):
        kind = m.group(1).replace('noncomputable ', '')
        name = m.group(2)
        line = content[:m.start()].count('\n') + 1
        decls.append((line, kind, name))

    for m in ANON_INST_RE.finditer(scan_content):
        line = scan_content[:m.start()].count('\n') + 1
        # Skip if already captured by DECL_RE (named instance at same line)
        if not any(dl == line for dl, _, _ in decls):
            # Generate a unique name from the type after the outermost colon
            rest = scan_content[m.end():m.end()+300]
            # Skip parameters: find the colon that introduces the type (not inside parens)
            paren_depth = 0
            type_start = -1
            for ci, ch in enumerate(rest):
                if ch in '([{':
                    paren_depth += 1
                elif ch in ')]}':
                    paren_depth = max(0, paren_depth - 1)
                elif ch == ':' and paren_depth == 0:
                    type_start = ci + 1
                    break
            if type_start >= 0:
                type_str = rest[type_start:type_start+100].strip()
                # Extract the main type name (first identifier, possibly with args)
                tm = re.match(r'(\w[\w.]*(?:\s+\w[\w.]*)?)', type_str)
                # Always include line number for stability — type renames won't
                # cause false "done" entries in .sorry-db
                inst_name = f'inst_{tm.group(1).replace(" ", "_")}_L{line}' if tm else f'inst_L{line}'
            else:
                inst_name = f'inst_L{line}'
            decls.append((line, 'instance', inst_name))

    decls.sort(key=lambda d: d[0])

    # Find all sorry occurrences (not in comments)
    # Uses character-level scanning to correctly handle Lean's comment syntax:
    #   /- opens block comment (even in /--)
    #   -/ closes block comment
    #   -- starts line comment ONLY when not inside a block comment
    def extract_code(line, depth, in_string=False):
        """Extract code portion of a line, respecting block/line comment nesting
        and string literals. Returns (code_str, new_depth, in_string)."""
        code = []
        i = 0
        while i < len(line):
            if in_string:
                # Inside string literal: skip until closing "
                if line[i] == '\\' and i + 1 < len(line):
                    i += 2  # skip escaped character
                elif line[i] == '"':
                    in_string = False
                    i += 1
                else:
                    i += 1  # skip string content (don't add to code)
            elif depth > 0:
                # Inside block comment: only track /- and -/
                if line[i:i+2] == '/-':
                    depth += 1
                    i += 2
                elif line[i:i+2] == '-/':
                    depth -= 1
                    i += 2
                else:
                    i += 1
            else:
                # Outside block comment and string
                if line[i:i+2] == '/-':
                    depth += 1
                    i += 2
                elif line[i:i+2] == '--':
                    break  # rest of line is a line comment
                elif line[i] == '"':
                    in_string = True
                    i += 1
                else:
                    code.append(line[i])
                    i += 1
        return ''.join(code), depth, in_string

    sorry_lines = []
    comment_depth = 0
    in_string = False
    for i, line_text in enumerate(lines, 1):
        code_part, comment_depth, in_string = extract_code(line_text, comment_depth, in_string)
        if not code_part.strip():
            continue
        # Strip backtick-quoted identifiers (e.g., `sorry` in metaprogramming)
        code_part = re.sub(r'`[^`\n]*`', '', code_part)
        # Skip sorry mentions in metadata references.
        # `admit` is a literal sorry synonym in this toolchain (Init/Tactics.lean:
        # `macro "admit" => sorry`, elaborating to `sorryAx`), so an admit-closed
        # proof is NOT sorry-free — count it as a sorry token so it cannot flip to
        # 'done'/genuine in .sorry-db. extract_code already stripped comments and
        # docstrings; backtick idents stripped above; \b excludes admits/admitted.
        # (audit 2026-06-16, #8)
        if 'sorry' in code_part or 'admit' in code_part:
            if any(skip in code_part for skip in ['sorry-db', 'sorry-scan', '.sorry', 'SORRY STATUS']):
                continue
            # Count actual sorry/admit tokens (not substrings of other words)
            for m in re.finditer(r'\b(?:sorry|admit)\b', code_part):
                sorry_lines.append(i)

    if not sorry_lines:
        continue

    if is_vendored:
        vendored_bucket['files_with_sorry'] += 1
        vendored_bucket['sorry_tokens'] += len(sorry_lines)
        vendored_bucket['by_file'][filepath.replace(os.sep, '/')] = len(sorry_lines)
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
        old = old_db.get(old_key) or old_db_by_decl.get((g['file'], g['name']))
        if old:
            for field in ['status', 'difficulty', 'estimated_lines', 'blocked_by',
                          'blocks', 'attempts', 'attempt_history',
                          'last_attempt', 'last_attempt_notes', 'verification',
                          'strategy', 'reference', 'tags',
                          'dummy_model_candidate', 'is_axiom_candidate',
                          'downgrade_strategy', 'universe_polymorphism',
                          'missing_typeclasses', 'known_elaborator_errors',
                          'required_mathlib_imports', 'external_tracker_url',
                          'statement_typechecks']:
                if field in old and old[field]:
                    entry[field] = old[field]
            # Entry was just scanned with sorry — never inherit "done" status,
            # nor "orphaned" (a restored file with a live sorry is open again)
            if entry['status'] in ('done', 'orphaned'):
                entry['status'] = 'open'

        entries.append(entry)

# Mark old entries that disappeared as done, and preserve already-done entries.
# A disappeared entry only counts as done when its FILE still exists — a
# deleted/renamed file takes its open sorrys with it, so those flip to
# 'orphaned', never 'done' (deletion-driven done-inflation, audit 2026-06-10).
orphaned_now = 0       # entries newly orphaned by this scan
orphaned_total = 0     # all not-done entries whose file is missing
done_missing_file = 0  # historical 'done' entries whose file is missing (report only)
for (old_file, old_name), old_entry in old_db.items():
    # Skip phantom entries from previous scans (no real declaration)
    decl_name = old_entry.get('decl_name', '')
    if decl_name.startswith('unknown_line_'):
        continue
    # Check if this entry is already covered by a new scan entry
    # Match by: exact name, decl_name, or same file+line (handles renamed declarations)
    old_line = old_entry.get('line', 0)
    already_in_scan = any(
        s['name'] == old_name
        or s.get('decl_name', '') == decl_name
        or (s.get('line', -1) == old_line and decl_name and old_line > 0)
        for s in entries if s['file'] == old_file
    )
    if already_in_scan:
        continue
    file_exists = bool(old_file) and os.path.exists(old_file)
    if old_entry.get('status') == 'done':
        # Never rewrite historical statuses — report missing files for audit
        if not file_exists:
            done_missing_file += 1
        old_entry['sorry_count'] = 0  # no remaining sorrys for done entries
    elif file_exists:
        old_entry['status'] = 'done'
        old_entry['last_attempt'] = datetime.now().isoformat()
        old_entry['sorry_count'] = 0  # no remaining sorrys for done entries
    else:
        # File gone with sorrys still open: orphaned. Keeps its sorry_count.
        if old_entry.get('status') != 'orphaned':
            old_entry['status'] = 'orphaned'
            old_entry['last_attempt'] = datetime.now().isoformat()
            orphaned_now += 1
        orphaned_total += 1
    entries.append(old_entry)

# Re-derive line numbers for done entries from current source files
file_content_cache = {}
stripped_content_cache = {}


def _get_stripped_content(fp):
    if fp not in stripped_content_cache:
        if fp not in file_content_cache:
            try:
                with open(fp) as _f:
                    file_content_cache[fp] = _f.read()
            except OSError:
                file_content_cache[fp] = ''
        stripped_content_cache[fp] = _strip_block_comments(file_content_cache[fp])
    return stripped_content_cache[fp]


ANON_INST_RE2 = re.compile(
    r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*'
    r'instance\s+(?=[:({\[])',
    re.MULTILINE,
)
for entry in entries:
    if entry.get('status') != 'done':
        continue
    filepath = entry.get('file', '')
    decl_name = entry.get('decl_name', '')
    if not filepath or not decl_name or not os.path.exists(filepath):
        continue
    scan_c = _get_stripped_content(filepath)
    for m in DECL_RE.finditer(scan_c):
        if m.group(2) == decl_name:
            entry['line'] = scan_c[:m.start()].count('\n') + 1
            break
    else:
        # Also check anonymous instances by type name
        if decl_name.startswith('inst_'):
            type_part = decl_name[5:]
            for m in ANON_INST_RE2.finditer(scan_c):
                rest = scan_c[m.end():m.end()+300]
                if type_part.replace('_', ' ') in rest[:100] or type_part in rest[:100]:
                    entry['line'] = scan_c[:m.start()].count('\n') + 1
                    break

# Sort by file then line
entries.sort(key=lambda e: (e.get('file', ''), e.get('line', 0)))

# 'permanent' = permanent-by-design paper admission (an intentional open gap, NOT
# open work). Excluded from the open headline and tracked separately so `total`
# is close to the honest count of sorrys we are actually trying to close
# (audit 2026-06-18).
#
# CORRECTION (s855): `total` is open PLUS orphaned — an orphaned record has no
# live declaration, so it is not work anyone can do, and the sentence above was
# off by exactly that. Rather than change `total` (many consumers), the honest
# quantities are published beside it as `open` and `orphaned`; every surface
# that means "sorrys we are trying to close" should read `open`. Found by the
# partner-check sweep: the briefing printed `total` under the label "Open
# sorry's" (8) while its own honest-count block printed 7, and README/CLAUDE.md
# both already carried the orphan caveat.
open_entries = [s for s in entries if s['status'] not in ('done', 'permanent')]
done_entries = [s for s in entries if s['status'] == 'done']
permanent_entries = [s for s in entries if s['status'] == 'permanent']
total_sorry_tokens = sum(s.get('sorry_count', 1) for s in open_entries)

# ── Provenance census (audit 2026-06-16, #1) ──────────────────────────────
# .sorry-db's `done` is write-once/append-only: a sorry vanishing ALWAYS flips
# to done, conflating proved / deleted / renamed / axiomatized. A done entry is
# only a genuine completed proof if its declaration still EXISTS as a proof in
# the current tree. Classify every done entry so the headline can exclude the
# ones whose math no longer exists as a proof:
#   present      — decl found by DECL_RE / anon-instance match (a real proof)
#   axiomatized  — decl now exists as an `axiom` (math survives as an ASSUMPTION,
#                  not a proof — `axiom` is deliberately absent from DECL_RE)
#   vanished     — file present but neither a decl nor an axiom of that name
#   missing      — file deleted/renamed (already tracked as done_missing_file)
#   unverifiable — no decl_name recorded (cannot be checked structurally)
# Guards the universe-annotation false positive: `structure HKTheory.{w,x}` makes
# DECL_RE over-capture `HKTheory.`; _norm_decl strips it so a present decl is not
# mis-bucketed as vanished. A DECL_RE regression that mass-mismatched real decls
# would surface here as a vanished SPIKE — so a sudden census shift is itself the
# anti-laundering signal (see the census-delta warning at write time below).
AXIOM_RE = re.compile(
    r'^[ \t]*(?:@\[[^\]]*\][ \t]*)*'
    r'(?:(?:private|protected|unsafe|partial|noncomputable|scoped|local)[ \t]+)*axiom\s+'
    r'([A-Za-z_Α-ω][A-Za-z0-9_.:\'·⁰-₟Α-ω]*)',
    re.MULTILINE)


def _norm_decl(n):
    return re.split(r'\.\{', n or '')[0].rstrip('.')


_file_decls_cache = {}   # fp -> (set of normalized decl names, set of axiom names)


def _file_decl_sets(fp):
    if fp not in _file_decls_cache:
        scan_c = _get_stripped_content(fp)
        scan_no_str = _strip_string_literals(scan_c)
        _file_decls_cache[fp] = (
            {_norm_decl(m.group(2)) for m in DECL_RE.finditer(scan_c)},
            {_norm_decl(m.group(1)) for m in AXIOM_RE.finditer(scan_no_str)},
        )
    return _file_decls_cache[fp]


prov_census = {'present': 0, 'axiomatized': 0, 'vanished': 0, 'missing': 0, 'unverifiable': 0}
for entry in done_entries:
    fp = entry.get('file', '')
    dn = entry.get('decl_name') or ''
    if not fp or not os.path.exists(fp):
        bucket = 'missing'
    elif not dn:
        bucket = 'unverifiable'
    elif dn.startswith('inst_'):
        # Anonymous instance: verified by type-name proximity (mirrors the
        # re-derive loop's heuristic), never by exact-name match.
        type_part = re.sub(r'_L\d+$', '', dn[5:])
        scan_c = _get_stripped_content(fp)
        bucket = 'present' if (type_part.replace('_', ' ') in scan_c or type_part in scan_c) else 'vanished'
    else:
        decl_set, axiom_set = _file_decl_sets(fp)
        ndn = _norm_decl(dn)
        if ndn in decl_set:
            bucket = 'present'
        elif ndn in axiom_set:
            bucket = 'axiomatized'
        else:
            bucket = 'vanished'
    entry['provenance'] = bucket
    prov_census[bucket] += 1

# ── Phase stats (authoritative, computed from nodes + sorrys) ──
# Build file → phase mapping from @dashboard nodes
file_to_phase = {}
for n in all_nodes:
    f = n.get('file', '')
    if f and 'phase' in n:
        file_to_phase[f] = n['phase']

phase_stats = {}
# Cover phases 0..max(declared phase, 10). Phase 11 was introduced in session
# 306 by `sheaf_of_sorries`; the scanner needs to include it dynamically so
# adding sorrys under any new phase doesn't crash with KeyError.
max_phase = max([int(p) for p in file_to_phase.values()] + [10])
for p in range(max_phase + 1):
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
        phase_stats[pk]['done_tokens'] += max(sc, 1)  # at least 1 per resolved entry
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

# Count how many nodes share each file and track assignment order
from collections import Counter as _Counter
_nodes_per_file = _Counter(n.get('file', '') for n in all_nodes)
_file_node_idx = {}  # track which index this node is within its file's node list

# Precompute per-file open sorry token totals
_file_sorry_tokens = {}
for s in entries:
    f = s.get('file', '')
    if s.get('status') != 'done':
        _file_sorry_tokens[f] = _file_sorry_tokens.get(f, 0) + s.get('sorry_count', 1)

# Pass 1: derive base status from sorry data (ignoring dependencies)
node_by_id = {}
for n in all_nodes:
    node_by_id[n.get('id', '')] = n
    f = n.get('file', '')
    # Track this node's index among nodes sharing its file
    idx = _file_node_idx.get(f, 0)
    _file_node_idx[f] = idx + 1
    statuses = file_sorry_statuses.get(f, [])
    if not statuses:
        n['status'] = 'done'
        n['sorry_count'] = 0
    else:
        done_count = statuses.count('done')
        if done_count == len(statuses):
            n['status'] = 'done'
        elif all(s in ('permanent', 'done') for s in statuses):
            # Module's only remaining sorrys are permanent-by-design admissions —
            # the module IS complete; the sorrys are intentional content, not open
            # work. Read as done so it never surfaces as "stuck"/"open" (audit 2026-06-18).
            n['status'] = 'done'
        elif 'stuck' in statuses:
            n['status'] = 'stuck'
        elif 'in-progress' in statuses:
            n['status'] = 'in-progress'
        elif 'blocked' in statuses and all(s in ('blocked', 'done') for s in statuses):
            n['status'] = 'blocked'
        else:
            n['status'] = 'open'  # tentative — may become 'ready' or 'blocked' after dep check
        # Split sorry tokens among nodes sharing this file to avoid double-counting
        total_tokens = _file_sorry_tokens.get(f, 0)
        n_nodes = _nodes_per_file.get(f, 1)
        base = total_tokens // n_nodes
        remainder = total_tokens % n_nodes
        # First 'remainder' nodes get one extra token
        n['sorry_count'] = base + (1 if idx < remainder else 0)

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

# Pass 3: propagate node-level blockedBy/blocks into sorry-level blocked_by/blocks
# This makes the scoring algorithm (blocks*10 - difficulty*3) aware of mathematical importance.
#
# Strategy:
#   - file_to_node_ids: file → [node_id, ...] (a sorry belongs to all nodes for its file)
#   - reverse_blocks: node_id → [node_ids that depend on it] (reverse of blockedBy)
#   - For each sorry: blocked_by = union of blockedBy from all its file's nodes
#                     blocks = union of reverse_blocks from all its file's nodes
#   - Only fill empty fields (preserve manually-set values from old DB)

from collections import defaultdict as _defaultdict

# Build file → node_ids mapping
_file_to_node_ids = _defaultdict(list)
for n in all_nodes:
    f = n.get('file', '')
    nid = n.get('id', '')
    if f and nid:
        _file_to_node_ids[f].append(nid)

# Build reverse_blocks: node_id → [node_ids that list it in blockedBy]
_reverse_blocks = _defaultdict(set)
for n in all_nodes:
    nid = n.get('id', '')
    for dep in n.get('blockedBy', []):
        _reverse_blocks[dep].add(nid)

# Also incorporate the explicit 'blocks' field from nodes (if present in source)
for n in all_nodes:
    nid = n.get('id', '')
    for target in n.get('blocks', []):
        _reverse_blocks[nid].add(target)

# Propagate into sorry entries
_sorry_dep_stats = {'blocked_by_set': 0, 'blocks_set': 0}
for entry in entries:
    f = entry.get('file', '')
    node_ids = _file_to_node_ids.get(f, [])
    if not node_ids:
        continue

    # Collect blocked_by: union of blockedBy from all nodes for this file
    node_blocked_by = set()
    for nid in node_ids:
        node = node_by_id.get(nid)
        if node:
            for dep in node.get('blockedBy', []):
                node_blocked_by.add(dep)

    # Collect blocks: union of reverse_blocks for all nodes for this file
    node_blocks = set()
    for nid in node_ids:
        node_blocks.update(_reverse_blocks.get(nid, set()))

    # Only fill empty fields — preserve manually-set values
    if not entry.get('blocked_by'):
        if node_blocked_by:
            entry['blocked_by'] = sorted(node_blocked_by)
            _sorry_dep_stats['blocked_by_set'] += 1

    if not entry.get('blocks'):
        if node_blocks:
            entry['blocks'] = sorted(node_blocks)
            _sorry_dep_stats['blocks_set'] += 1

print(f"  Dependency propagation: {_sorry_dep_stats['blocked_by_set']} sorrys got blocked_by, {_sorry_dep_stats['blocks_set']} sorrys got blocks")

vacuous_entries = [s for s in done_entries if s.get('vacuous')]
genuine_done_entries = [s for s in done_entries if not s.get('vacuous')]
# Provenance-verified done: a proof that still EXISTS in the tree (present or
# unverifiable provenance) and is not vacuous. The honest genuine-proof headline.
# (audit 2026-06-16, #1) `unverifiable` is conservatively kept (cannot show it
# absent); vanished/missing/axiomatized are excluded — their math is gone or is
# now an assumption, not a proof.
present_done_entries = [s for s in genuine_done_entries
                        if s.get('provenance') in ('present', 'unverifiable')]
done_present_count = len(present_done_entries)

db = {
    'generated': datetime.now().isoformat(),
    'stats': {
        'total': len(open_entries),
        'open': len([s for s in entries if s['status'] == 'open']),
        'orphaned': len([s for s in entries if s['status'] == 'orphaned']),
        'total_sorry_tokens': total_sorry_tokens,
        'done': done_present_count,
        'done_historical': len(genuine_done_entries),
        'provenance_census': prov_census,
        'vacuous': len(vacuous_entries),
        'ready': len([s for s in entries if s['status'] in ('open', 'ready')]),
        'blocked': len([s for s in entries if s['status'] == 'blocked']),
        'stuck': len([s for s in entries if s['status'] == 'stuck']),
        'permanent': len(permanent_entries),
        'in_progress': len([s for s in entries if s['status'] == 'in-progress']),
        'phases': phase_stats,
        # Vendored sources: separate bucket, NOT part of any number above.
        'vendored': vendored_bucket,
    },
    'sorrys': entries,
    'nodes': all_nodes
}
# s891: preserve `meta` (see the old_meta load above). Written only when the
# previous db actually carried one, so a first-ever scan still produces the
# honest "first baseline" rather than a fabricated zero.
if old_meta:
    db['meta'] = old_meta

backup_file = db_file + '.bak'

# Count-floor guard (provenance-aware, audit 2026-06-16 #1): the PUBLISHED
# headline is now done_present_count (present proofs only, not the raw done list).
# A DECL_RE parsing regression that mass-mismatched real decls would mark them
# 'vanished' and silently shrink this number while the raw done list stayed put —
# so we guard the PUBLISHED count, not len(done_entries). The one-time honest
# correction (the inflated ~812 -> ~679 provenance recount) must be acknowledged
# with SORRY_SCAN_ALLOW_DONE_DROP=1; thereafter the number is protected.
if done_present_count < old_published_done - 5 and os.environ.get('SORRY_SCAN_ALLOW_DONE_DROP') != '1':
    print(f"ERROR: published done-count would drop {old_published_done} -> {done_present_count}; refusing to write {db_file}.", file=sys.stderr)
    print(f"ERROR: provenance census = {prov_census}", file=sys.stderr)
    print(f"ERROR: a sudden 'vanished' spike can mean a DECL_RE parsing regression, not real deletions — inspect before overriding.", file=sys.stderr)
    print(f"ERROR: if intentional (the one-time honest provenance recount, or real deletions), re-run with SORRY_SCAN_ALLOW_DONE_DROP=1.", file=sys.stderr)
    sys.exit(1)

# Refresh the backup only from a db that parsed cleanly this run — never
# propagate a damaged file over the last good backup
if db_file == db_in_file and os.path.exists(db_file) and old_db_parsed_ok:
    import shutil
    shutil.copy2(db_file, backup_file)

# Unique temp name (same idiom as update-sorry.py) — a fixed '.tmp' path lets
# two concurrent scans interleave writes on the same inode
import tempfile
fd, tmp_file = tempfile.mkstemp(dir=os.path.dirname(os.path.abspath(db_file)) or '.', suffix='.sorry-db.tmp')
try:
    with os.fdopen(fd, 'w') as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, db_file)
except BaseException:
    if os.path.exists(tmp_file):
        os.unlink(tmp_file)
    raise

# Post-write validation: verify the committed file is parseable JSON
try:
    with open(db_file) as f:
        validated = json.load(f)
    # Sanity check: must have the expected structure
    if 'sorrys' not in validated or 'stats' not in validated:
        raise ValueError("sorry-db missing required keys ('sorrys', 'stats')")
except (json.JSONDecodeError, ValueError) as e:
    print(f"  !! CORRUPTION DETECTED after write: {e}", file=sys.stderr)
    if db_file == db_in_file and os.path.exists(backup_file):
        os.replace(backup_file, db_file)
        print(f"  !! Restored from backup {backup_file}", file=sys.stderr)
    sys.exit(1)

print(f"Sorry database updated: {len(open_entries)} open, {total_sorry_tokens} sorry tokens, {done_present_count} done (present proofs; {len(genuine_done_entries)} historical), {len(vacuous_entries)} vacuous, {len(all_nodes)} dashboard nodes")
if orphaned_total:
    print(f"  !! {orphaned_total} entries orphaned — file deleted/renamed with open sorrys ({orphaned_now} newly this scan); NOT counted as done")
print(f"  Vendored (not in the counts above): {vendored_bucket['sorry_tokens']} sorry tokens in "
      f"{vendored_bucket['files_with_sorry']} of {vendored_bucket['files_scanned']} files, "
      f"{len(vendored_bucket['axioms'])} axiom(s)"
      + (f": {', '.join(a['name'] for a in vendored_bucket['axioms'])}" if vendored_bucket['axioms'] else ''))
if done_missing_file:
    print(f"  !! WARNING: {done_missing_file} 'done' entries reference files that no longer exist — historical record kept as-is, audit manually")

# ── Provenance census report (audit 2026-06-16, #1) ──
_stale = prov_census['vanished'] + prov_census['missing'] + prov_census['axiomatized']
print(f"  Provenance census ({len(genuine_done_entries)} done): "
      f"{prov_census['present']} present, {prov_census['vanished']} vanished, "
      f"{prov_census['missing']} missing-file, {prov_census['axiomatized']} axiomatized, "
      f"{prov_census['unverifiable']} unverifiable -> published done={done_present_count}")
if _stale:
    print(f"  !! {_stale} 'done' entries have NO live proof in the tree (excluded from the headline; status kept for audit)")
# Anti-laundering delta: a sudden 'vanished' spike vs the previous census is the
# signature of a DECL_RE parsing regression rather than real deletions. Advisory
# (the floor guard above is the hard stop) but loud, so a regression is visible.
if old_prov_census:
    _dv = prov_census['vanished'] - old_prov_census.get('vanished', 0)
    if _dv > 15:
        print(f"  !! CENSUS DELTA: 'vanished' jumped +{_dv} since last scan — verify this is real deletion, not a DECL_RE regression", file=sys.stderr)
if done_entries:
    new_done = [s for s in done_entries if (s.get('last_attempt') or '').startswith(datetime.now().strftime('%Y-%m-%d'))]
    if new_done:
        print(f"  {len(new_done)} newly resolved today!")
PYEOF

echo "Database written to $DB_OUT"
