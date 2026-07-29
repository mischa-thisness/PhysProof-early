#!/bin/bash
# audit-scan.sh -- Parses @audit tags from .lean files, outputs .audit-db
# Groups findings by file, computes integrity scores, extracts @dashboard audit fields
# Usage: ./scripts/audit-scan.sh [--check] [--stats]

set -euo pipefail

LEAN_DIR="PhysProof"
DB_FILE=".audit-db"
CHECK_MODE=false
STATS_MODE=false

for arg in "$@"; do
    case "$arg" in
        --check) CHECK_MODE=true ;;
        --stats) STATS_MODE=true ;;
    esac
done

if [ ! -d "$LEAN_DIR" ]; then
    for d in physproof src lib; do
        if [ -d "$d" ]; then LEAN_DIR="$d"; break; fi
    done
fi
[ ! -d "$LEAN_DIR" ] && echo "ERROR: Cannot find Lean source directory." && exit 1

python3 - "$LEAN_DIR" "$DB_FILE" "$CHECK_MODE" "$STATS_MODE" << 'PYEOF'
import json, re, os, sys, glob
from datetime import datetime

lean_dir = sys.argv[1]
db_file = sys.argv[2]
check_mode = sys.argv[3] == "true"
stats_mode = sys.argv[4] == "true"

# ============================================================================
# TYPE TAXONOMY
# ============================================================================
# Each @audit tag must have a `type:` field from this taxonomy:
#
#   vacuous-existential   -- `exists x, True` or `exists! x, True`
#   vacuous-conjunction   -- `0 < x /\ True`
#   true-placeholder      -- Structure field `foo : True := trivial`
#   true-return-type      -- `def foo : True := by trivial` (wrong return type)
#   sorryd-type           -- `def Foo : Type := sorry`
#   sorryd-prop           -- `def Foo : Prop := sorry`
#   sorryd-instance       -- `instance : Class X := sorry` or fields sorry'd
#   poisoned-morphism     -- sorry'd MonoidHom/GroupHom used in group law
#   missing-sorry-doc     -- sorry without full template
#   incomplete-sorry-doc  -- some template fields missing
#   incomplete-condition  -- weaker than physics requires
#   proved-trivial        -- theorem proved by `trivial` with non-trivial name
#   axiom-trace           -- #print axioms output
#   done-vacuous          -- "done" sorry that proves something trivial
#
# Severity levels: CRITICAL, HIGH, MEDIUM, WEAK, LOW
# axiom-trace type does not require a severity field.
# ============================================================================

VALID_TYPES = {
    'vacuous-existential', 'vacuous-conjunction', 'true-placeholder',
    'true-return-type', 'sorryd-type', 'sorryd-prop', 'sorryd-instance',
    'poisoned-morphism', 'missing-sorry-doc', 'incomplete-sorry-doc',
    'incomplete-condition', 'proved-trivial', 'axiom-trace', 'done-vacuous',
}

VALID_SEVERITIES = {'CRITICAL', 'HIGH', 'MEDIUM', 'WEAK', 'LOW'}

SEVERITY_WEIGHTS = {
    'CRITICAL': 10,
    'HIGH': 5,
    'MEDIUM': 2,
    'WEAK': 1,
    'LOW': 0.5,
}

# ── Regexes ──
AUDIT_TAG_RE = re.compile(r'^--\s*@audit\s+(.+)$')
BLOCK_AUDIT_RE = re.compile(r'@audit\s+')  # detect @audit inside block comments
DASHBOARD_RE = re.compile(r'/- @dashboard\s*\n(.*?)-/', re.DOTALL)

# Declaration counter regex (for integrity score denominator)
DECL_RE = re.compile(
    r'^\s*(?:private\s+|protected\s+|unsafe\s+|partial\s+|noncomputable\s+)*'
    r'(?:theorem|def|lemma|instance)\s+',
    re.MULTILINE
)

# ── Field parser for @audit tag content ──
def parse_audit_fields(tag_content):
    """Parse key:value pairs from an @audit tag line.

    Handles simple fields with (word+):(nonspace+) regex and then
    checks for reason: specially since it can contain spaces
    (captures everything after reason: to end of line).
    """
    fields = {}

    # Extract reason: first (it may contain spaces)
    reason_match = re.search(r'\breason:(.+)$', tag_content)
    if reason_match:
        # Remove the reason part from the content for simple field parsing
        reason_text = reason_match.group(1).strip()
        # The reason text may have other key:value pairs embedded if not careful.
        # Actually, reason should be the LAST field. But to be safe, strip any
        # trailing key:value pairs that follow.
        # We'll handle this by finding where the next key: starts in the reason text
        next_key = re.search(r'\s\w+:\S', reason_text)
        if next_key:
            reason_text = reason_text[:next_key.start()].strip()
        fields['reason'] = reason_text
        # Remove reason from content for remaining parsing
        content_for_simple = tag_content[:reason_match.start()]
    else:
        content_for_simple = tag_content

    # Parse simple key:value pairs
    for m in re.finditer(r'(\w+):(\S+)', content_for_simple):
        key, val = m.group(1), m.group(2)
        if key != 'reason':  # already handled
            fields[key] = val

    return fields


def parse_dashboard_block(block_text, filepath):
    """Parse a /- @dashboard ... -/ block into a node dict.
    Same logic as sorry-scan.sh for compatibility.
    """
    node = {'file': filepath}
    parts = re.split(r'\n---\s*\n', block_text, maxsplit=1)
    metadata_text = parts[0]

    for line in metadata_text.strip().split('\n'):
        line = line.rstrip()
        m = re.match(r'^(\w+):\s*(.*)', line)
        if m:
            key, val = m.group(1), m.group(2).strip()
            if key == 'id':
                node[key] = val
            elif key == 'phase':
                node[key] = int(val) if val else 0
            elif key in ('integrity', 'findings', 'contagion'):
                try:
                    node[key] = int(val) if val else 0
                except ValueError:
                    node[key] = 0
            elif key == 'auditDate':
                node[key] = val
            elif key == 'axioms':
                node[key] = val
            elif key == 'label':
                node[key] = val

    return node


def extract_code_line(line, depth):
    """Extract code portion of a line, respecting block/line comment nesting.
    Returns (code_str, new_depth).
    Used to detect @audit tags inside block comments (which is an error).
    """
    code = []
    i = 0
    while i < len(line):
        if depth > 0:
            if line[i:i+2] == '/-':
                depth += 1
                i += 2
            elif line[i:i+2] == '-/':
                depth -= 1
                i += 2
            else:
                i += 1
        else:
            if line[i:i+2] == '/-':
                depth += 1
                i += 2
            elif line[i:i+2] == '--':
                break
            else:
                code.append(line[i])
                i += 1
    return ''.join(code), depth


# ── Main scan ──
findings = []
nodes = []
check_errors = []
block_comment_warnings = []
files_scanned = 0
files_with_findings = set()

for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
    with open(filepath) as f:
        lines = f.readlines()
        content = ''.join(lines)

    files_scanned += 1

    # ── Find nearest enclosing declaration for a given line ──
    decl_positions = []
    for m in re.finditer(
        r'^(?:(?:private|protected|unsafe|partial|noncomputable)\s+)*'
        r'(theorem|def|opaque|abbrev|lemma|instance|structure|class)\s+'
        r'([A-Za-z_\u0391-\u03C9][A-Za-z0-9_.:\']*)',
        content, re.MULTILINE
    ):
        decl_line = content[:m.start()].count('\n') + 1
        decl_positions.append((decl_line, m.group(1), m.group(2)))
    decl_positions.sort(key=lambda d: d[0])

    def find_enclosing_decl(line_num):
        """Find the nearest declaration at or before line_num."""
        best = None
        for dl, dk, dn in decl_positions:
            if dl <= line_num:
                best = (dk, dn)
            else:
                break
        return best

    # Count total declarations for integrity score
    total_decls = len(DECL_RE.findall(content))

    # ── Check for @audit inside block comments (warning) ──
    comment_depth = 0
    for i, line in enumerate(lines, 1):
        # Track block comment depth
        old_depth = comment_depth
        _, comment_depth = extract_code_line(line, comment_depth)
        if old_depth > 0 and BLOCK_AUDIT_RE.search(line):
            block_comment_warnings.append(
                f"WARNING: {filepath}:{i}: @audit tag found inside block comment -- "
                "use '-- @audit' line comments instead"
            )

    # ── Parse @audit tags ──
    file_findings = []
    for i, line in enumerate(lines, 1):
        stripped = line.strip()
        m = AUDIT_TAG_RE.match(stripped)
        if not m:
            continue

        fields = parse_audit_fields(m.group(1))
        fields['file'] = filepath
        fields['line'] = i

        # Find enclosing declaration
        decl = find_enclosing_decl(i)
        if decl:
            fields['declaration'] = decl[1]  # declaration name

        tag_type = fields.get('type', '')
        severity = fields.get('severity', '').upper()
        if severity:
            fields['severity'] = severity

        # Validation for --check mode
        if tag_type != 'axiom-trace' and not severity:
            check_errors.append(
                f"{filepath}:{i}: @audit tag missing severity field"
            )
        if severity and severity not in VALID_SEVERITIES:
            check_errors.append(
                f"{filepath}:{i}: invalid severity '{severity}' "
                f"(must be one of {', '.join(sorted(VALID_SEVERITIES))})"
            )
        if tag_type and tag_type not in VALID_TYPES:
            check_errors.append(
                f"{filepath}:{i}: invalid type '{tag_type}' "
                f"(not in taxonomy)"
            )

        file_findings.append(fields)

    if file_findings:
        files_with_findings.add(filepath)

    findings.extend(file_findings)

    # ── Parse @dashboard blocks for audit-specific fields ──
    for dm in DASHBOARD_RE.finditer(content):
        node = parse_dashboard_block(dm.group(1), filepath)
        if 'id' not in node:
            continue

        # If @dashboard block has no explicit integrity/findings fields,
        # compute them from @audit tags in this file
        if 'integrity' not in node and file_findings:
            severity_counts_file = {}
            for ff in file_findings:
                sev = ff.get('severity', '')
                if sev:
                    severity_counts_file[sev] = severity_counts_file.get(sev, 0) + 1
            weighted = sum(
                SEVERITY_WEIGHTS.get(s, 0) * c
                for s, c in severity_counts_file.items()
            )
            node['integrity'] = max(0, round(100 * (1 - weighted / max(total_decls, 1))))
        elif 'integrity' not in node:
            # No findings, no explicit integrity -> compute as 100
            node['integrity'] = 100

        if 'findings' not in node:
            node['findings'] = len(file_findings)

        if 'auditDate' not in node and file_findings:
            node['auditDate'] = datetime.now().strftime('%Y-%m-%d')

        nodes.append(node)

# ── Aggregate stats ──
severity_counts = {'CRITICAL': 0, 'HIGH': 0, 'MEDIUM': 0, 'WEAK': 0, 'LOW': 0}
for f in findings:
    sev = f.get('severity', '')
    if sev in severity_counts:
        severity_counts[sev] += 1

files_clean = files_scanned - len(files_with_findings)

# Compute average integrity across nodes that have the field
integrity_values = [n.get('integrity', 100) for n in nodes]
integrity_avg = round(sum(integrity_values) / max(len(integrity_values), 1))

db = {
    'generated': datetime.now().isoformat(),
    'stats': {
        'total_findings': len(findings),
        'critical': severity_counts['CRITICAL'],
        'high': severity_counts['HIGH'],
        'medium': severity_counts['MEDIUM'],
        'weak': severity_counts['WEAK'],
        'low': severity_counts['LOW'],
        'files_audited': files_scanned,
        'files_with_findings': len(files_with_findings),
        'files_clean': files_clean,
        'integrity_avg': integrity_avg,
    },
    'findings': findings,
    'nodes': nodes,
}

# ── Write output ──
tmp_file = db_file + '.tmp'
with open(tmp_file, 'w') as f:
    json.dump(db, f, indent=2)
os.replace(tmp_file, db_file)

# ── Print warnings ──
for w in block_comment_warnings:
    print(w, file=sys.stderr)

# ── --check mode ──
if check_mode:
    if check_errors:
        for err in check_errors:
            print(f"CHECK ERROR: {err}", file=sys.stderr)
        print(f"\n{len(check_errors)} check error(s) found.", file=sys.stderr)
        sys.exit(1)
    else:
        print("CHECK OK: All @audit tags have required fields.")
        sys.exit(0)

# ── --stats mode ──
if stats_mode:
    s = db['stats']
    print("=" * 50)
    print("  PhysProof Audit Summary")
    print("=" * 50)
    print(f"  Files scanned:       {s['files_audited']}")
    print(f"  Files with findings: {s['files_with_findings']}")
    print(f"  Files clean:         {s['files_clean']}")
    print(f"  Average integrity:   {s['integrity_avg']}%")
    print("-" * 50)
    # audit 2026-07-28: this block printed "Total findings: 18" above five
    # severity lines all reading 0, which reads as an arithmetic error. It is
    # not — `axiom-trace` findings carry no severity by design (see
    # VALID_SEVERITIES above) — but the reader cannot know that from the
    # output. Separate the unsevered count so the total reconciles on its face.
    graded = s['critical'] + s['high'] + s['medium'] + s['weak'] + s['low']
    ungraded = s['total_findings'] - graded
    print(f"  Total findings:      {s['total_findings']}")
    print(f"    CRITICAL:          {s['critical']}")
    print(f"    HIGH:              {s['high']}")
    print(f"    MEDIUM:            {s['medium']}")
    print(f"    WEAK:              {s['weak']}")
    print(f"    LOW:               {s['low']}")
    if ungraded:
        print(f"    (unsevered):       {ungraded}  — axiom-trace records,"
              f" informational by design")
    print("=" * 50)
    sys.exit(0)

# Default output
print(f"Audit database updated: {len(findings)} findings across {len(files_with_findings)} files, {len(nodes)} nodes")
PYEOF
