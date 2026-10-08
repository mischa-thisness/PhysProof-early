#!/usr/bin/env python3
"""
axiom-dependency-matrix.py -- Build axiom-to-experiment dependency matrix.

For each axiom in the PhysProof codebase, determines which experimental
validation tests depend on it (transitively through the sorry-db dependency
graph). Answers: "If Wightman axiom W3 were wrong, which experiments break?"

Outputs:
  .axiom-dependency-matrix.json   -- machine-readable matrix
  stderr                          -- human-readable summary

Data sources:
  - Lean files under PhysProof/    (axiom declarations via grep)
  - PhysProof/Validation/*.lean    (@experiment YAML blocks)
  - .sorry-db                      (node dependency graph: blocks/blockedBy)
  - .contagion-db                  (sorry-in-def poison chains)

Usage:
  python3 scripts/axiom-dependency-matrix.py              # full run
  python3 scripts/axiom-dependency-matrix.py --summary    # one-line stats
  python3 scripts/axiom-dependency-matrix.py --json       # JSON to stdout
  python3 scripts/axiom-dependency-matrix.py --if-stale   # skip if inputs unchanged

Input fingerprint (s920, R5 of META/s920-header-freshness/DESIGN.md): every
written matrix records `inputs_fingerprint` (scripts/_input_fingerprint.py)
over exactly what this script reads: PhysProof/**/*.lean by (path, size,
mtime_ns), this script and the two modules it imports
(`_lean_decl_re.py`, `detect-kernel-trust-extension.py`), the
`nodes[].{id, file, blocks, blockedBy}` projection of `.sorry-db` and the
`chains[].{name, direct_user_names}` projection of `.contagion-db`.
`--if-stale` exits 0 without writing when the recorded fingerprint equals
the current one, so the dashboard refresh helper can run it on every
publish (a full run costs ~38 s) and an unchanged matrix stays
byte-identical.
"""

import argparse
import glob
import importlib.util
import json
import os
import re
import sys
import yaml
from collections import defaultdict
from datetime import datetime, timezone

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _lean_decl_re import AXIOM_RE, MODIFIERS  # noqa: E402
from _input_fingerprint import fingerprint  # noqa: E402

# Use the same code/prose lexer as axiom-stratification.py. Unlike raw
# delimiter counting, it handles nested comments and multiline diagnostic
# strings without moving declaration offsets, line numbers, or namespaces.
_dkte_spec = importlib.util.spec_from_file_location(
    "_dkte", os.path.join(os.path.dirname(os.path.abspath(__file__)),
                         "detect-kernel-trust-extension.py"))
_dkte = importlib.util.module_from_spec(_dkte_spec)
_dkte_spec.loader.exec_module(_dkte)
split_code_and_prose = _dkte.split_code_and_prose

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MATHLIBDEBT_FILE = "PhysProof/Axioms/MathLibDebt.lean"
MATRIX_PATH = os.path.join(PROJECT_DIR, ".axiom-dependency-matrix.json")


def _sorry_db_edges(db):
    """The part of `.sorry-db` load_dependency_graph reads."""
    nodes = db.get("nodes", []) if isinstance(db, dict) else []
    return sorted(([n.get("id"), n.get("file"), sorted(n.get("blocks") or []),
                    sorted(n.get("blockedBy") or [])]
                   for n in nodes if isinstance(n, dict)), key=json.dumps)


def _contagion_chains(db):
    """The part of `.contagion-db` load_contagion_chains reads."""
    chains = db.get("chains", []) if isinstance(db, dict) else []
    return sorted(([c.get("name"), c.get("direct_user_names")]
                   for c in chains if isinstance(c, dict)), key=json.dumps)


INPUT_SPEC = {
    "tag": "axiom-dependency-matrix:v1",
    "globs": ["PhysProof/**/*.lean"],
    "files": ["scripts/axiom-dependency-matrix.py", "scripts/_lean_decl_re.py",
              "scripts/detect-kernel-trust-extension.py"],
    "stores": [{"path": ".sorry-db", "project": _sorry_db_edges},
               {"path": ".contagion-db", "project": _contagion_chains}],
}


def inputs_fingerprint():
    return fingerprint(INPUT_SPEC, PROJECT_DIR)

# Lean kernel axioms (built into the type theory, not physics)
LEAN_KERNEL_AXIOM_NAMES = {
    "propext", "Classical.choice", "Quot.mk", "Quot.ind", "Quot.lift",
    "Quot.sound",
}


# ============================================================
# CLI
# ============================================================

def parse_args():
    parser = argparse.ArgumentParser(
        description="Build axiom-to-experiment dependency matrix."
    )
    parser.add_argument("--summary", action="store_true",
                        help="Print one-line summary to stdout")
    parser.add_argument("--json", action="store_true",
                        help="Print JSON to stdout instead of writing file")
    parser.add_argument("--verbose", action="store_true",
                        help="Verbose progress to stderr")
    parser.add_argument("--self-test", action="store_true",
                        help="Run inline experiment-parser and axiom-scanner "
                             "regression tests and exit.")
    parser.add_argument("--if-stale", action="store_true",
                        help="Exit 0 without writing when the recorded "
                             "inputs_fingerprint of .axiom-dependency-matrix.json "
                             "equals the current inputs' fingerprint")
    return parser.parse_args()


# ============================================================
# Inline smoke test (session-268 Part-A regression guard)
# ============================================================

def _run_self_test():
    """Regression tests for experiment parsing and axiom source scanning.

    Added in session 269 per session-268 Part-A audit. Verifies that a
    malformed `@experiment` YAML block still produces at least a
    name/lean_def pair via the regex fallback.
    """
    failures = []

    def _assert(cond, msg):
        if not cond:
            failures.append(msg)

    # Case 1: malformed YAML (unbalanced quote) -- fallback should still
    # extract name + lean_def.
    malformed = (
        '- name: bell_chsh_test\n'
        '  display_name: "CHSH (loophole-free\n'   # unbalanced quote
        '  lean_def: bell_chsh_proven\n'
        '  pass: true\n'
    )
    entries = _regex_extract_experiment_entries(malformed)
    _assert(len(entries) == 1,
            f"case 1 expected 1 entry, got {len(entries)}")
    if entries:
        e = entries[0]
        _assert(e.get("name") == "bell_chsh_test",
                f"case 1 name: {e.get('name')!r}")
        _assert(e.get("lean_def") == "bell_chsh_proven",
                f"case 1 lean_def: {e.get('lean_def')!r}")
        _assert(e.get("pass") is True,
                f"case 1 pass: {e.get('pass')!r}")

    # Case 2: two entries, second is malformed -- both should be recovered
    # from the block-level regex (we can't rely on YAML here).
    two = (
        '- name: exp_a\n'
        '  lean_def: def_a\n'
        '  pass: true\n'
        '- name: exp_b\n'
        '  lean_def: def_b\n'
        '  value: "oops\n'   # unterminated string
    )
    entries = _regex_extract_experiment_entries(two)
    names = {e.get("name") for e in entries}
    _assert(names == {"exp_a", "exp_b"},
            f"case 2 names: {names}")

    # Case 3: single-dict style (no leading "-"): should still extract.
    single = 'name: solo\nlean_def: solo_def\n'
    entries = _regex_extract_experiment_entries(single)
    _assert(len(entries) == 1 and entries[0].get("name") == "solo",
            f"case 3: {entries}")

    # Case 4: empty block -> no entries.
    entries = _regex_extract_experiment_entries("")
    _assert(entries == [],
            f"case 4: {entries}")

    # Session 270 cases: axiom-usage scanner (Agent H fix).

    # Case 5: comment stripping — nested block, line, and doc comments.
    sample = (
        "axiom foo : Nat\n"
        "-- this mentions foo but is a comment\n"
        "/- foo inside block comment -/\n"
        "/- outer /- foo nested -/ still foo -/\n"
        "def bar : Nat := foo\n"
    )
    stripped = _strip_lean_comments(sample)
    _assert('foo' in stripped, "case 5a: foo should survive in non-comment code")
    _assert('comment' not in stripped, "case 5b: comment body should be stripped")
    _assert('nested' not in stripped,
            "case 5c: nested block comment body should be stripped")

    # Case 6: axiom decl region ends at blank line before next decl.
    sample = (
        "axiom OSHamiltonian_axiom (rp : ReflectionPositive) :\n"
        "    Nonempty (Hamiltonian rp)\n"
        "\n"
        "noncomputable def OSHamiltonian (rp : ReflectionPositive) :=\n"
        "  OSHamiltonian_axiom rp\n"
    )
    regions = _find_axiom_decl_regions(sample)
    _assert(len(regions) == 1, f"case 6a: one axiom region, got {len(regions)}")
    if regions:
        sl, el, name = regions[0]
        _assert(name == "OSHamiltonian_axiom",
                f"case 6b: name {name!r}")
        _assert(sl == 1 and el == 2,
                f"case 6c: region {sl}-{el} should be 1-2")

    # Case 7: namespace tracker records opened paths (including nested).
    sample = (
        "namespace PhysProof\n"
        "namespace ReflPos\n"
        "axiom foo : Nat\n"
        "end ReflPos\n"
        "end PhysProof\n"
    )
    opened = _namespaces_opened_in_file(sample)
    _assert("PhysProof" in opened and "PhysProof.ReflPos" in opened,
            f"case 7a: opened {opened}")

    # Case 8: shorthand `namespace A.B` is treated as nested.
    sample = (
        "namespace PhysProof.GUT.Spin10\n"
        "axiom instGroup : Group Spin10\n"
        "end PhysProof.GUT.Spin10\n"
    )
    opened = _namespaces_opened_in_file(sample)
    _assert("PhysProof" in opened, f"case 8a: {opened}")
    _assert("PhysProof.GUT" in opened, f"case 8b: {opened}")
    _assert("PhysProof.GUT.Spin10" in opened, f"case 8c: {opened}")

    # Case 9: census ignores prose while retaining names AND source lines.
    # The continuation lines below reproduce the diagnostic-string false
    # positives in Linter.lean and Util/AxiomCarriers.lean.
    import tempfile
    from pathlib import Path

    sample = (
        'namespace PhysProof\n'
        'axiom before : Nat\n'
        'def diagnostic := m!"definition body contains `sorry` \\\n'
        '  axiom contagion. Downstream code inheriting this value gets an \\\n'
        '  invisible sorry dependency."\n'
        'def diagnostic2 := "Check spelling, or whether the \\\n'
        '  axiom was renamed or retired."\n'
        '/- outer comment with "quoted text"\n'
        '  /- nested comment -/\n'
        'axiom hiddenInComment : Nat\n'
        'namespace Fake\n'
        '-/\n'
        '-- /- misleading block opener in line comment\n'
        'def delimiter := "/- escaped quote \\" -- still a string"\n'
        '@[irreducible] private axiom after : Nat\n'
        'end PhysProof\n'
    )
    global PROJECT_DIR
    old_project_dir = PROJECT_DIR
    try:
        with tempfile.TemporaryDirectory() as temp_dir:
            PROJECT_DIR = temp_dir
            fixture = Path(temp_dir) / 'PhysProof' / 'Fixture.lean'
            fixture.parent.mkdir()
            fixture.write_text(sample)
            found = find_axiom_declarations()
    finally:
        PROJECT_DIR = old_project_dir
    expected = [('PhysProof.before', 2), ('PhysProof.after', 15)]
    actual = [(a['name'], a['line']) for a in found]
    _assert(actual == expected, f"case 9 census: {actual!r}, expected {expected!r}")
    regions = _find_axiom_decl_regions(sample)
    _assert([(sl, name) for sl, _, name in regions] == [(2, 'before'), (15, 'after')],
            f"case 9 regions: {regions!r}")

    if failures:
        print("SELF-TEST FAILED:", file=sys.stderr)
        for f in failures:
            print(f"  - {f}", file=sys.stderr)
        return 1
    print("SELF-TEST PASSED (9 cases)", file=sys.stderr)
    return 0


# ============================================================
# Step 1: Parse axiom declarations from Lean files
# ============================================================

def find_axiom_declarations(verbose=False):
    """Scan all .lean files under PhysProof/ for `axiom` declarations.

    Returns list of dicts with keys: name, file, line, level.
    Level classification:
      0 = Lean kernel (propext, Classical.choice, Quot.*)
      1 = Mathlib debt (in MathLibDebt.lean)
      2 = Physics axioms (Wightman, digital physics, etc.)
      3 = Placeholder (conclusion type is True or trivially satisfiable)
    """
    lean_dir = os.path.join(PROJECT_DIR, "PhysProof")
    axioms = []
    seen = set()

    # Canonical census regex from _lean_decl_re: `axiom <name>` at start of
    # line, with same-line attributes and modifiers — crucially including
    # `private axiom`, which the old `^axiom` copy missed entirely (43
    # private axioms across 13 files were invisible to the matrix).
    axiom_re = AXIOM_RE

    for filepath in sorted(glob.glob(os.path.join(lean_dir, "**", "*.lean"), recursive=True)):
        relpath = os.path.relpath(filepath, PROJECT_DIR)
        try:
            content = open(filepath).read()
        except OSError:
            continue

        content, _ = split_code_and_prose(content)
        for m in axiom_re.finditer(content):
            name = m.group("name")

            # Compute line number
            line_num = content[:m.start()].count('\n') + 1

            # Classify level
            level = classify_axiom(name, relpath, content, m)

            # Build full qualified name hint from namespace
            full_name = extract_full_name(name, content, m.start())

            if full_name not in seen:
                seen.add(full_name)
                axioms.append({
                    "name": full_name,
                    "short_name": name,
                    "file": relpath,
                    "line": line_num,
                    "level": level,
                })

    if verbose:
        print(f"  Found {len(axioms)} axiom declarations", file=sys.stderr)
        for lvl in range(4):
            count = sum(1 for a in axioms if a["level"] == lvl)
            labels = {0: "kernel", 1: "mathlib-debt", 2: "physics", 3: "placeholder"}
            print(f"    Level {lvl} ({labels[lvl]}): {count}", file=sys.stderr)

    return axioms


def classify_axiom(name, relpath, content, match):
    """Classify axiom into level 0-3."""
    # Level 0: Lean kernel axioms
    if name in LEAN_KERNEL_AXIOM_NAMES:
        return 0

    # Level 1: Mathlib debt
    if MATHLIBDEBT_FILE in relpath:
        return 1

    # Level 3: Placeholder -- conclusion is True or Prop with trivial body
    # Look at the rest of the axiom signature for `: True` or `= True`
    # Get the full declaration text up to the next blank line or declaration
    start = match.start()
    # Find end of this declaration (next blank line or next top-level decl)
    rest = content[match.end():]
    end_match = re.search(r'\n\n|\n(?:axiom|theorem|def|lemma|instance|class|structure|namespace|section|end)\s', rest)
    if end_match:
        decl_text = rest[:end_match.start()]
    else:
        decl_text = rest[:500]  # safety limit

    # Check for True conclusion
    if re.search(r':\s*True\b', decl_text) or re.search(r'→\s*True\b', decl_text):
        return 3

    # Level 2: Physics axiom (default for anything not kernel/debt/placeholder)
    return 2


def extract_full_name(short_name, content, pos):
    """Try to extract a namespace-qualified name from context."""
    # Find enclosing namespace(s)
    namespaces = []
    for m in re.finditer(r'^namespace\s+(\S+)', content[:pos], re.MULTILINE):
        namespaces.append(m.group(1))
    # Check for end namespace
    for m in re.finditer(r'^end\s+(\S+)', content[:pos], re.MULTILINE):
        ns = m.group(1)
        if namespaces and namespaces[-1] == ns:
            namespaces.pop()

    if namespaces:
        return ".".join(namespaces) + "." + short_name
    return short_name


# ============================================================
# Step 2: Parse @experiment YAML blocks from Validation files
# ============================================================

def _regex_extract_experiment_entries(block):
    """Regex fallback for a malformed @experiment YAML block.

    Session-268 Part-A audit: a single malformed block previously dropped
    the whole file's experiment list via the `except yaml.YAMLError` path.
    This helper slices the block at each top-level `- name:` marker and
    pulls the minimum fields (`name`, `lean_def`) plus `display_name`,
    `pass`, `value`, `unit` when they can be matched by a simple
    one-line regex. Missing keys are tolerated by downstream consumers
    (all reads use `.get(...)` with defaults).

    Only intended to preserve graph nodes — not a full YAML replacement.

    Mirrors the fallback pattern in
    `scripts/extract-experiment-benchmark.py:parse_dashboard_block`.
    """
    entries = []

    # Split on lines that start with "- name:" (YAML list-of-dicts entry)
    # to approximate per-experiment sub-blocks. Allow leading whitespace
    # since some blocks are indented in the Lean docstring.
    starts = [mm.start() for mm in re.finditer(
        r'^\s*-\s+name:\s*', block, re.MULTILINE)]
    if not starts:
        # Single-dict style (no leading "-"): treat whole block as one entry.
        chunks = [block]
    else:
        chunks = []
        for i, s in enumerate(starts):
            end = starts[i + 1] if i + 1 < len(starts) else len(block)
            chunks.append(block[s:end])

    simple_fields = ('name', 'display_name', 'lean_def', 'value', 'unit')
    for chunk in chunks:
        entry = {}
        for key in simple_fields:
            # allow optional leading whitespace + optional "- " for the
            # first key of a list entry
            km = re.search(
                r'^\s*(?:-\s+)?' + re.escape(key) + r':\s*(.+)$',
                chunk, re.MULTILINE,
            )
            if km:
                val = km.group(1).strip()
                # strip surrounding quotes
                if len(val) >= 2 and val[0] == val[-1] and val[0] in ('"', "'"):
                    val = val[1:-1]
                entry[key] = val
        # pass is a bool — handle specially
        pm = re.search(r'^\s*(?:-\s+)?pass:\s*(true|false|True|False)\b',
                       chunk, re.MULTILINE)
        if pm:
            entry['pass'] = pm.group(1).lower() == 'true'
        if entry.get('name'):
            entries.append(entry)
    return entries


def find_experiments(verbose=False):
    """Parse @experiment YAML blocks from PhysProof/Validation/*.lean.

    Returns list of dicts with keys: name, display_name, lean_def, pass, file,
    dashboard_id (from @dashboard block in same file).
    """
    val_dir = os.path.join(PROJECT_DIR, "PhysProof", "Validation")
    experiments = []

    for filepath in sorted(glob.glob(os.path.join(val_dir, "*.lean"))):
        relpath = os.path.relpath(filepath, PROJECT_DIR)
        try:
            content = open(filepath).read()
        except OSError:
            continue

        # Get dashboard id for this file
        dashboard_id = None
        dm = re.search(r'/- @dashboard\s*\n(.*?)(?:\n---|\n-/)', content, re.DOTALL)
        if dm:
            for line in dm.group(1).split('\n'):
                im = re.match(r'id:\s*(\S+)', line.strip())
                if im:
                    dashboard_id = im.group(1)
                    break

        # Parse @experiment blocks
        for m in re.finditer(r'/- @experiment\s*\n(.*?)-/', content, re.DOTALL):
            block = m.group(1)
            try:
                parsed = yaml.safe_load(block)
                if isinstance(parsed, list):
                    for exp in parsed:
                        if isinstance(exp, dict) and 'name' in exp:
                            experiments.append({
                                "name": exp.get("name", ""),
                                "display_name": exp.get("display_name", exp.get("name", "")),
                                "lean_def": exp.get("lean_def", ""),
                                "pass": exp.get("pass", False),
                                "file": relpath,
                                "dashboard_id": dashboard_id,
                                "value": exp.get("value"),
                                "unit": exp.get("unit", ""),
                            })
            except yaml.YAMLError as e:
                excerpt = block[:200].replace("\n", " | ")
                print(
                    f"WARNING: YAML parse error in {relpath}: {e}; "
                    f"attempting regex fallback. Block excerpt: {excerpt!r}",
                    file=sys.stderr,
                )
                # Regex fallback: per session-268 Part-A audit, a single
                # malformed YAML block should not drop the whole file's
                # experiment list. Extract each per-entry block (a block
                # usually starts with "- name: ..." for a list) and pull
                # the minimum fields (name, lean_def) plus a few more if
                # easily available. Missing keys are tolerated by
                # downstream consumers (all reads use .get with defaults).
                for entry in _regex_extract_experiment_entries(block):
                    if entry.get("name"):
                        experiments.append({
                            "name": entry.get("name", ""),
                            "display_name": entry.get(
                                "display_name", entry.get("name", "")
                            ),
                            "lean_def": entry.get("lean_def", ""),
                            "pass": entry.get("pass", False),
                            "file": relpath,
                            "dashboard_id": dashboard_id,
                            "value": entry.get("value"),
                            "unit": entry.get("unit", ""),
                        })

    if verbose:
        print(f"  Found {len(experiments)} experiments across "
              f"{len(set(e['file'] for e in experiments))} files", file=sys.stderr)

    return experiments


# ============================================================
# Step 3: Build dependency graph and trace axiom reachability
# ============================================================

def load_dependency_graph(verbose=False):
    """Load the dependency graph from .sorry-db nodes.

    The sorry-db graph has two relationship types:
    - blockedBy: "this node depends on those nodes" (upstream deps)
    - blocks: "this node is a prerequisite for those nodes" (downstream)

    For experiment nodes, `blocks` means "validates this milestone", not a
    genuine dependency. We build two separate edge sets:

    - blockedBy_edges: the canonical dependency graph (A depends on B).
      Used for tracing which axioms underpin a milestone.
    - blocks_targets: which milestones each experiment node validates.
      Used to connect experiments to their milestone targets.

    Returns:
      nodes: dict mapping node_id -> node dict
      file_to_nodes: dict mapping file path -> list of node_ids
      blockedby_edges: dict mapping node_id -> set of upstream deps (blockedBy)
    """
    sorry_db_path = os.path.join(PROJECT_DIR, ".sorry-db")
    if not os.path.isfile(sorry_db_path):
        print("ERROR: .sorry-db not found. Run 'make scan' first.", file=sys.stderr)
        sys.exit(1)

    with open(sorry_db_path) as f:
        db = json.load(f)

    nodes = {}
    file_to_nodes = defaultdict(list)
    # blockedby_edges: node_id -> set of nodes it depends on via blockedBy
    blockedby_edges = defaultdict(set)

    for n in db.get("nodes", []):
        nid = n.get("id", "")
        nodes[nid] = n
        fpath = n.get("file", "")
        if fpath:
            file_to_nodes[fpath].append(nid)

        # Only use blockedBy for the dependency graph.
        # The blocks field on non-experiment nodes also implies dependency,
        # but we handle that symmetrically: if A blocks B, it means
        # B blockedBy A. The sorry-db stores both sides, so blockedBy alone
        # is sufficient for the canonical edge set.
        for dep in n.get("blockedBy", []):
            blockedby_edges[nid].add(dep)

    if verbose:
        print(f"  Loaded {len(nodes)} nodes, "
              f"{sum(len(v) for v in blockedby_edges.values())} blockedBy edges",
              file=sys.stderr)

    return nodes, file_to_nodes, blockedby_edges


def load_contagion_chains(verbose=False):
    """Load contagion chains from .contagion-db.

    Returns dict mapping sorry'd def name -> list of downstream poisoned names.
    """
    cdb_path = os.path.join(PROJECT_DIR, ".contagion-db")
    if not os.path.isfile(cdb_path):
        if verbose:
            print("  .contagion-db not found, skipping contagion data", file=sys.stderr)
        return {}

    with open(cdb_path) as f:
        db = json.load(f)

    chains = {}
    for c in db.get("chains", []):
        name = c.get("name", "")
        chains[name] = c.get("direct_user_names", [])

    if verbose:
        print(f"  Loaded {len(chains)} contagion chains", file=sys.stderr)

    return chains


def _strip_lean_comments(text):
    """Strip ``--`` line comments and ``/- ... -/`` block comments (nesting-aware).

    Preserves newlines so downstream line-based logic still aligns. Session
    270 helper for :func:`find_axiom_usage` — Agent H (session 269) flagged
    file co-location as over-attributing axioms, and comment stripping is a
    prerequisite for honest identifier matching.
    """
    out = []
    i, n = 0, len(text)
    depth = 0
    line_comment = False
    while i < n:
        c = text[i]
        if line_comment:
            if c == '\n':
                line_comment = False
                out.append(c)
            i += 1
            continue
        if depth > 0:
            if c == '/' and i + 1 < n and text[i + 1] == '-':
                depth += 1
                i += 2
                continue
            if c == '-' and i + 1 < n and text[i + 1] == '/':
                depth -= 1
                i += 2
                continue
            if c == '\n':
                out.append(c)
            i += 1
            continue
        if c == '-' and i + 1 < n and text[i + 1] == '-':
            line_comment = True
            i += 2
            continue
        if c == '/' and i + 1 < n and text[i + 1] == '-':
            depth = 1
            i += 2
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def _find_axiom_decl_regions(content):
    """Return [(start_line, end_line, short_name), ...] for all top-level ``axiom`` declarations.

    Lines are 1-indexed and inclusive. The region runs from the ``axiom``
    keyword line through the end of its type signature — approximated as
    the next blank line OR the next top-level keyword (another ``axiom``,
    ``theorem``, ``def``, etc.). Inside the region, any textual appearance
    of the axiom's name is treated as part of its declaration, not as
    external usage.

    Skips matches inside comments and string literals, preserving positions.
    """
    content, _ = split_code_and_prose(content)
    regions = []
    axiom_re = AXIOM_RE  # canonical census regex — includes `private axiom`
    terminator_re = re.compile(
        r'\n\n|\n' + MODIFIERS +
        r'(?:axiom|theorem|def|lemma|instance|class|structure|'
        r'namespace|section|end|opaque|abbrev)\s'
    )
    for m in axiom_re.finditer(content):
        start_line = content[:m.start()].count('\n') + 1
        rest = content[m.end():]
        end_match = terminator_re.search(rest)
        if end_match:
            end_pos = m.end() + end_match.start()
            end_line = content[:end_pos].count('\n') + 1
        else:
            end_line = content.count('\n') + 1
        regions.append((start_line, end_line, m.group("name")))
    return regions


def _namespaces_opened_in_file(content):
    """Return the set of namespace paths ever opened in this file.

    Lean's ``namespace`` / ``end`` blocks stack. This helper tracks the
    stack and records every fully-qualified path that becomes the active
    namespace at some point. Handles shorthand ``namespace A.B`` (which is
    equivalent to ``namespace A; namespace B`` nested) by treating each dot
    as a nesting level.

    Used by :func:`find_axiom_usage` to scope bare short-name matches to
    files that actually open the axiom's enclosing namespace. Without this
    scope check, a bare short name like ``instGroup`` would be attributed
    across every file that declares any instance named ``instGroup``.
    """
    opened = set()
    stack = []
    lines = content.split('\n')
    in_block_comment = 0
    for ln in lines:
        stripped = ln.lstrip()
        # Track block-comment state line-by-line (approximate — good enough).
        # Count /- and -/ on this line, ignoring --.
        #   Precise tracking isn't necessary for namespace extraction since
        #   namespace keywords inside comments are rare and harmless.
        opens = ln.count('/-')
        closes = ln.count('-/')
        line_starts_in_comment = in_block_comment > 0
        in_block_comment = max(0, in_block_comment + opens - closes)
        if line_starts_in_comment:
            continue
        if stripped.startswith('namespace '):
            name = stripped[len('namespace '):].split()[0].rstrip()
            parts = name.split('.')
            for i in range(len(parts)):
                prefix_path = '.'.join(parts[:i + 1])
                parent = '.'.join(stack) if stack else ''
                full_path = prefix_path if not parent else parent + '.' + prefix_path
                opened.add(full_path)
            stack.append(name)
        elif stripped.startswith('end '):
            name = stripped[len('end '):].split()[0].rstrip()
            if stack and stack[-1] == name:
                stack.pop()
    return opened


def find_axiom_usage(axioms, verbose=False):
    """Compute file-level usage for each axiom (session 270, Agent H fix).

    For each axiom, scans all PhysProof/**/*.lean files for textual
    references to the axiom's identifier OUTSIDE comments and OUTSIDE the
    axiom's own declaration region. An axiom is considered "used by file F"
    iff some non-comment, non-declaration line in F references the axiom
    via one of its qualified name forms:

    - The fully-qualified name (e.g., ``PhysProof.ReflPos.OSHamiltonian_axiom``).
    - The ``PhysProof``-stripped form (e.g., ``ReflPos.OSHamiltonian_axiom``).
    - The bare short name (e.g., ``OSHamiltonian_axiom``) — but only in
      files that actually open the axiom's enclosing namespace. This
      catches in-namespace bare usage (``OSHamiltonian_axiom rp`` inside
      ``namespace ReflPos``) without producing false positives from
      unrelated declarations that happen to share the same short name
      (e.g., the many ``instance instGroup`` declarations across Lie-group
      files).

    Replaces the prior file-co-location heuristic in :func:`map_axioms_to_nodes`.
    Session 269 (Agent H) flagged that co-location over-attributes truly-dead
    axioms (declared but never used) to every node in their declaring file,
    leaking phantom dependency edges to downstream experiments.

    Returns dict: ``axiom_full_name -> set(file_relpath)`` — files that
    actually reference the axiom. Empty set means the axiom is unused (dead).
    """
    lean_dir = os.path.join(PROJECT_DIR, "PhysProof")
    lean_files = sorted(
        glob.glob(os.path.join(lean_dir, "**", "*.lean"), recursive=True)
    )

    # One pass: strip comments, mask axiom decl regions, record opened namespaces.
    file_masked = {}
    file_namespaces = {}
    for fp in lean_files:
        rel = os.path.relpath(fp, PROJECT_DIR)
        try:
            content = open(fp).read()
        except OSError:
            continue
        stripped = _strip_lean_comments(content)
        regions = _find_axiom_decl_regions(content)
        if regions:
            lines = stripped.split('\n')
            for start_line, end_line, _ in regions:
                # Mask inclusive range [start_line, end_line] (1-indexed).
                lo = max(0, start_line - 1)
                hi = min(len(lines), end_line)
                for ln in range(lo, hi):
                    lines[ln] = ''
            stripped = '\n'.join(lines)
        file_masked[rel] = stripped
        file_namespaces[rel] = _namespaces_opened_in_file(content)

    # Collect short names that are unique across all axioms. Ambiguous short
    # names (e.g., 65 axioms share the short name "placeholder") would cause
    # cross-axiom pollution if matched bare — so bare-short matching is
    # restricted to unambiguous names.
    short_counts = defaultdict(int)
    for ax in axioms:
        short_counts[ax["name"].rsplit(".", 1)[-1]] += 1
    unique_shorts = {s for s, c in short_counts.items() if c == 1}

    usage = defaultdict(set)
    for ax in axioms:
        full = ax["name"]
        short = full.rsplit(".", 1)[-1]
        # Enclosing namespace path for scope-checking bare matches.
        enclosing_ns = full.rsplit(".", 1)[0] if "." in full else ""
        # Qualified variants are always safe to match globally.
        qualified_variants = {full}
        if full.startswith("PhysProof."):
            qualified_variants.add(full[len("PhysProof."):])
        # Bare short-name match is scope-restricted to files whose opened
        # namespaces include the axiom's enclosing namespace.
        allow_bare = short in unique_shorts and short != full
        qualified_pattern = re.compile(
            r'(?<![A-Za-z0-9_\.])(?:'
            + '|'.join(re.escape(v) for v in qualified_variants)
            + r')(?![A-Za-z0-9_])'
        )
        bare_pattern = None
        if allow_bare:
            bare_pattern = re.compile(
                r'(?<![A-Za-z0-9_\.])' + re.escape(short) + r'(?![A-Za-z0-9_])'
            )
        for rel, text in file_masked.items():
            if qualified_pattern.search(text):
                usage[full].add(rel)
            elif bare_pattern is not None and enclosing_ns in file_namespaces.get(rel, set()):
                if bare_pattern.search(text):
                    usage[full].add(rel)

    if verbose:
        covered = sum(1 for v in usage.values() if v)
        unused = len(axioms) - covered
        print(
            f"  Axiom usage: {covered}/{len(axioms)} axioms have ≥1 "
            f"referencing file; {unused} are textually unused (dead)",
            file=sys.stderr,
        )

    return usage


def map_axioms_to_nodes(axioms, nodes, file_to_nodes, verbose=False):
    """Map axiom declarations to sorry-db node ids via **actual textual usage**.

    Session 270 (Agent H, session 269) replaces the prior declaration-file
    co-location heuristic. The previous logic attributed every axiom in a
    file to every sorry-db node in that file — including axioms declared
    but never referenced, which leaked phantom dependency edges.

    New logic:

    1. Compute each axiom's usage set (files that textually reference the
       axiom outside comments and outside declaration regions) via
       :func:`find_axiom_usage`.
    2. Attribute the axiom to sorry-db nodes whose file is in that usage
       set.

    Consequence: truly-dead axioms attribute to zero nodes → zero
    experiments, as Agent H's finding intended.

    Returns dict: ``axiom_name -> set(node_ids)``.
    """
    usage = find_axiom_usage(axioms, verbose=verbose)
    axiom_to_nodes = defaultdict(set)
    for ax in axioms:
        full = ax["name"]
        referencing_files = usage.get(full, set())
        for fpath in referencing_files:
            if fpath in file_to_nodes:
                for nid in file_to_nodes[fpath]:
                    axiom_to_nodes[full].add(nid)
    return axiom_to_nodes


def trace_ancestors(start_id, backward_edges):
    """BFS backward from a node through the blockedBy graph.

    Returns set of all node_ids that start_id transitively depends on
    (its full ancestor set).
    """
    visited = set()
    queue = [start_id]
    while queue:
        current = queue.pop(0)
        if current in visited:
            continue
        visited.add(current)
        for ancestor in backward_edges.get(current, set()):
            if ancestor not in visited:
                queue.append(ancestor)
    return visited


def build_matrix(axioms, experiments, nodes, file_to_nodes, backward_edges,
                 contagion_chains, verbose=False):
    """Build the axiom -> experiment dependency matrix.

    Strategy: The sorry-db graph has this shape:
      axiom_node --blocks--> ... --blocks--> milestone <--blocks-- experiment
    Experiments validate milestones; axioms underpin milestones. Both sides
    point toward the milestone.

    Algorithm:
    1. For each experiment node, collect the milestones it validates (its
       blocks field) plus all nodes it depends on (blockedBy, transitively).
    2. For each of those ancestor/milestone nodes, trace their full ancestor
       set via blockedBy.
    3. Check which ancestors are axiom-containing nodes.
    4. Also augment with contagion chain data.
    """
    axiom_to_nodes = map_axioms_to_nodes(axioms, nodes, file_to_nodes, verbose=verbose)

    # Build reverse: node_id -> set of axiom names in that node
    node_to_axioms = defaultdict(set)
    for ax_name, nids in axiom_to_nodes.items():
        for nid in nids:
            node_to_axioms[nid].add(ax_name)

    # Identify all node_ids that contain axioms
    axiom_node_ids = set()
    for nids in axiom_to_nodes.values():
        axiom_node_ids.update(nids)

    # Map experiment dashboard_ids to experiment names
    exp_node_to_names = defaultdict(set)
    for exp in experiments:
        did = exp.get("dashboard_id")
        if did:
            exp_node_to_names[did].add(exp["name"])

    # For each experiment node, find which axioms it depends on
    # by tracing its full ancestor chain (milestones it validates + their ancestors)
    matrix = defaultdict(set)  # axiom_name -> set of experiment names

    # Cache ancestor sets for milestones (they are shared across experiments)
    ancestor_cache = {}

    for exp_node_id, exp_names in exp_node_to_names.items():
        node = nodes.get(exp_node_id, {})

        # Collect all milestones this experiment validates (blocks field)
        # plus its own direct dependencies (blockedBy field)
        milestone_ids = set(node.get("blocks", []))
        direct_deps = set(node.get("blockedBy", []))

        # For each milestone, trace its full ancestor set
        all_ancestors = set()
        for mid in milestone_ids | direct_deps:
            if mid not in ancestor_cache:
                ancestor_cache[mid] = trace_ancestors(mid, backward_edges)
            all_ancestors.update(ancestor_cache[mid])

        # Also trace the experiment's own ancestors
        if exp_node_id not in ancestor_cache:
            ancestor_cache[exp_node_id] = trace_ancestors(exp_node_id, backward_edges)
        all_ancestors.update(ancestor_cache[exp_node_id])

        # Find axioms in the ancestor set
        for ancestor_id in all_ancestors:
            if ancestor_id in node_to_axioms:
                for ax_name in node_to_axioms[ancestor_id]:
                    matrix[ax_name].update(exp_names)

    # Augment with contagion chain data: if an axiom's short name matches
    # a contagion source, its poisoned downstream might reach experiment ancestors
    for ax in axioms:
        short = ax.get("short_name", "")
        if short in contagion_chains:
            for poisoned in contagion_chains[short]:
                # Check if any node references this poisoned def
                for nid in nodes:
                    if nid == poisoned or poisoned in str(nodes[nid].get("id", "")):
                        # Find experiments whose ancestors include this node
                        for exp_nid, exp_names in exp_node_to_names.items():
                            if exp_nid in ancestor_cache:
                                if nid in ancestor_cache[exp_nid]:
                                    matrix[ax["name"]].update(exp_names)

    # Ensure all axioms appear in the matrix (even with empty lists)
    result = {}
    for ax in axioms:
        result[ax["name"]] = sorted(matrix.get(ax["name"], set()))

    if verbose:
        covered = sum(1 for v in result.values() if v)
        print(f"  Matrix: {len(result)} axioms, {covered} with experiment coverage",
              file=sys.stderr)

    return result


# ============================================================
# Step 4: Annotate experiments with required axioms (reverse map)
# ============================================================

def reverse_matrix(matrix):
    """Build experiment -> axioms reverse mapping from axiom -> experiments."""
    reverse = defaultdict(list)
    for ax_name, exp_names in matrix.items():
        for exp in exp_names:
            reverse[exp].append(ax_name)
    # Sort each list
    return {k: sorted(v) for k, v in reverse.items()}


# ============================================================
# Step 5: Output
# ============================================================

def build_output(axioms, experiments, matrix, reverse_map, usage=None):
    """Build the output JSON structure.

    ``usage`` is an optional dict mapping each axiom's full name to a set of
    files that reference it (outside comments and outside declaration
    regions). When provided, the stats block gains a ``reachable_coverage``
    section distinguishing *live* coverage (axioms referenced in a file that
    contains at least one benchmark experiment — the existing
    ``axioms_with_experiment_coverage`` metric) from *reachable* coverage
    (axioms referenced in ANY Lean file — a broader denominator, added per
    session-272 heartbeat-72 observation that RESERVED-but-unexercised
    axioms should be distinguishable from genuinely-dead axioms).

    Reachable coverage is always ≥ live coverage; their difference is the
    set of axioms used somewhere in Lean proof source but not yet in any
    benchmark test file.
    """
    total_axioms = len(axioms)
    total_experiments = len(experiments)
    axioms_with_coverage = sum(1 for v in matrix.values() if v)
    coverage_pct = round(100 * axioms_with_coverage / total_axioms, 1) if total_axioms > 0 else 0

    # Reachable-coverage: count axioms that have ANY textual usage in the
    # Lean codebase, regardless of whether those usage sites happen to be
    # benchmark test files.
    if usage is not None:
        axioms_with_any_usage = sum(1 for ax in axioms if usage.get(ax["name"]))
    else:
        axioms_with_any_usage = 0
    reachable_coverage_pct = (
        round(100 * axioms_with_any_usage / total_axioms, 1)
        if total_axioms > 0 else 0
    )

    level_labels = {0: "kernel", 1: "mathlib-debt", 2: "physics", 3: "placeholder"}

    axiom_entries = []
    for ax in axioms:
        axiom_entries.append({
            "name": ax["name"],
            "file": ax["file"],
            "line": ax["line"],
            "level": ax["level"],
            "level_label": level_labels.get(ax["level"], "unknown"),
            "experiments_depending": matrix.get(ax["name"], []),
        })

    experiment_entries = []
    seen_exp = set()
    for exp in experiments:
        if exp["name"] not in seen_exp:
            seen_exp.add(exp["name"])
            experiment_entries.append({
                "name": exp["name"],
                "display_name": exp.get("display_name", exp["name"]),
                "file": exp["file"],
                "pass": exp.get("pass", False),
                "axioms_required": reverse_map.get(exp["name"], []),
            })

    return {
        "generated": datetime.now(timezone.utc).isoformat(),
        "axioms": axiom_entries,
        "experiments": experiment_entries,
        "matrix": matrix,
        "stats": {
            "total_axioms": total_axioms,
            "total_experiments": total_experiments,
            "axioms_with_experiment_coverage": axioms_with_coverage,
            "coverage_pct": coverage_pct,
            "axioms_with_any_usage": axioms_with_any_usage,
            "reachable_coverage_pct": reachable_coverage_pct,
            "dead_axioms": total_axioms - axioms_with_any_usage,
            "reserved_axioms": max(0, axioms_with_any_usage - axioms_with_coverage),
            "by_level": {
                level_labels[lvl]: {
                    "count": sum(1 for a in axioms if a["level"] == lvl),
                    "covered": sum(1 for a in axioms if a["level"] == lvl and matrix.get(a["name"])),
                }
                for lvl in range(4)
            },
        },
    }


def print_summary(output, file=sys.stderr):
    """Print human-readable summary."""
    stats = output["stats"]
    print("", file=file)
    print("=" * 60, file=file)
    print("  AXIOM-EXPERIMENT DEPENDENCY MATRIX", file=file)
    print("=" * 60, file=file)
    print(f"  Axioms:      {stats['total_axioms']}", file=file)
    print(f"  Experiments:  {stats['total_experiments']}", file=file)
    print(f"  Live cov:    {stats['axioms_with_experiment_coverage']}/{stats['total_axioms']} axioms "
          f"({stats['coverage_pct']}%) have experiment coverage", file=file)
    # Session 274: reachable-coverage stats (live ≤ reachable).
    reachable_n = stats.get('axioms_with_any_usage', 0)
    reachable_pct = stats.get('reachable_coverage_pct', 0)
    reserved_n = stats.get('reserved_axioms', 0)
    dead_n = stats.get('dead_axioms', 0)
    print(f"  Reachable:   {reachable_n}/{stats['total_axioms']} axioms "
          f"({reachable_pct}%) referenced anywhere in Lean source", file=file)
    print(f"  Reserved:    {reserved_n} axioms used in source but not tied to a benchmark experiment", file=file)
    print(f"  Dead:        {dead_n} axioms not referenced anywhere (candidates for deletion)", file=file)
    print("", file=file)

    level_labels = {0: "kernel", 1: "mathlib-debt", 2: "physics", 3: "placeholder"}
    print("  By level:", file=file)
    for lvl in range(4):
        label = level_labels[lvl]
        info = stats["by_level"].get(label, {})
        count = info.get("count", 0)
        covered = info.get("covered", 0)
        pct = round(100 * covered / count, 1) if count > 0 else 0
        print(f"    {lvl} ({label:12s}): {covered:3d}/{count:3d} covered ({pct}%)", file=file)
    print("", file=file)

    # Top axioms by experiment count
    by_count = sorted(output["axioms"], key=lambda a: len(a["experiments_depending"]), reverse=True)
    print("  Top axioms by experiment impact:", file=file)
    for ax in by_count[:10]:
        n = len(ax["experiments_depending"])
        if n == 0:
            break
        print(f"    {ax['name']:55s} -> {n:2d} experiments", file=file)
    print("", file=file)

    # Uncovered physics axioms
    uncovered_physics = [a for a in output["axioms"]
                         if a["level"] == 2 and not a["experiments_depending"]]
    if uncovered_physics:
        print(f"  Uncovered physics axioms ({len(uncovered_physics)}):", file=file)
        for ax in uncovered_physics[:15]:
            print(f"    - {ax['name']} ({ax['file']}:{ax['line']})", file=file)
        if len(uncovered_physics) > 15:
            print(f"    ... and {len(uncovered_physics) - 15} more", file=file)
        print("", file=file)

    # Experiments with most axiom dependencies
    by_axiom_count = sorted(output["experiments"],
                            key=lambda e: len(e["axioms_required"]), reverse=True)
    print("  Top experiments by axiom dependency count:", file=file)
    for exp in by_axiom_count[:10]:
        n = len(exp["axioms_required"])
        if n == 0:
            break
        status = "PASS" if exp["pass"] else "FAIL"
        print(f"    {exp['name']:35s} [{status}] depends on {n:2d} axioms", file=file)
    print("", file=file)
    print("=" * 60, file=file)


# ============================================================
# Main
# ============================================================

def main():
    args = parse_args()
    verbose = args.verbose

    if args.self_test:
        sys.exit(_run_self_test())

    # Taken BEFORE the scan: an input that changes mid-run leaves a
    # mismatch, so the next --if-stale run re-measures it.
    fp = inputs_fingerprint()
    if args.if_stale and not (args.summary or args.json):
        try:
            with open(MATRIX_PATH) as fh:
                recorded = json.load(fh).get("inputs_fingerprint")
        except (OSError, ValueError, AttributeError):
            recorded = None
        if recorded == fp:
            print(f"axiom-matrix: inputs unchanged (fingerprint {fp[:12]}); "
                  f"{os.path.basename(MATRIX_PATH)} left as is", file=sys.stderr)
            return

    if verbose:
        print("Scanning axiom declarations...", file=sys.stderr)
    axioms = find_axiom_declarations(verbose)

    if verbose:
        print("Scanning experiments...", file=sys.stderr)
    experiments = find_experiments(verbose)

    if verbose:
        print("Loading dependency graph...", file=sys.stderr)
    nodes, file_to_nodes, backward_edges = load_dependency_graph(verbose)

    if verbose:
        print("Loading contagion chains...", file=sys.stderr)
    contagion_chains = load_contagion_chains(verbose)

    if verbose:
        print("Building matrix...", file=sys.stderr)
    matrix = build_matrix(axioms, experiments, nodes, file_to_nodes,
                          backward_edges, contagion_chains, verbose)

    reverse_map = reverse_matrix(matrix)

    # Session 274: compute any-usage (reachable) coverage separately from
    # experiment-coverage (live). See build_output docstring.
    if verbose:
        print("Computing reachable-coverage stats...", file=sys.stderr)
    usage_map = find_axiom_usage(axioms, verbose=verbose)
    output = build_output(axioms, experiments, matrix, reverse_map, usage=usage_map)
    output["inputs_fingerprint"] = fp

    if args.summary:
        stats = output["stats"]
        print(f"axiom-matrix: {stats['total_axioms']} axioms, "
              f"{stats['total_experiments']} experiments, "
              f"{stats['coverage_pct']}% coverage")
        return

    if args.json:
        json.dump(output, sys.stdout, indent=2)
        print()
    else:
        outpath = MATRIX_PATH
        with open(outpath, "w") as f:
            json.dump(output, f, indent=2)
            f.write("\n")
        print(f"Wrote {outpath}", file=sys.stderr)

    print_summary(output)


if __name__ == "__main__":
    main()
