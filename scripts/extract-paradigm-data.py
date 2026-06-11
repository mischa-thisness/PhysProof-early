#!/usr/bin/env python3
"""
extract-paradigm-data.py -- Extract paradigm page data from PhysProof codebase.

Reads .sorry-db, .contagion-db, .audit-db, and PhysProof source files to produce
.paradigm-data.json with trust hierarchy, axiom health, and metadata. This JSON
drives the /paradigm dashboard page.

Usage:
  python3 scripts/extract-paradigm-data.py               # full extraction
  python3 scripts/extract-paradigm-data.py --summary      # one-line summary
  python3 scripts/extract-paradigm-data.py --json          # machine-readable to stdout
  python3 scripts/extract-paradigm-data.py --verbose       # detailed progress
"""

import json
import os
import re
import sys
import argparse
import glob
import subprocess
import yaml
from collections import defaultdict
from datetime import datetime

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# ============================================================
# CLI
# ============================================================

def parse_args():
    """Parse command-line arguments."""
    parser = argparse.ArgumentParser(
        description="Extract paradigm page data from PhysProof codebase."
    )
    parser.add_argument("--summary", action="store_true",
                        help="Print one-line summary instead of full output")
    parser.add_argument("--json", action="store_true",
                        help="Print JSON to stdout instead of writing file")
    parser.add_argument("--verbose", action="store_true",
                        help="Print detailed progress to stderr")
    return parser.parse_args()


# ============================================================
# Data Loading
# ============================================================

def load_sources(verbose=False):
    """Load all data sources. Fail fast on missing critical files."""
    sources = {}

    # Critical: must exist
    sorry_db_path = os.path.join(PROJECT_DIR, '.sorry-db')
    if not os.path.isfile(sorry_db_path):
        print("ERROR: .sorry-db not found. Run 'make scan' first.", file=sys.stderr)
        sys.exit(1)
    with open(sorry_db_path) as f:
        sources['sorry_db'] = json.load(f)
    if verbose:
        print(f"  Loaded .sorry-db: {len(sources['sorry_db'].get('sorrys', []))} entries",
              file=sys.stderr)

    # Critical: must exist
    contagion_db_path = os.path.join(PROJECT_DIR, '.contagion-db')
    if not os.path.isfile(contagion_db_path):
        print("ERROR: .contagion-db not found. Run 'make contagion' first.", file=sys.stderr)
        sys.exit(1)
    with open(contagion_db_path) as f:
        sources['contagion_db'] = json.load(f)
    if verbose:
        print(f"  Loaded .contagion-db: {len(sources['contagion_db'].get('chains', []))} chains",
              file=sys.stderr)

    # Optional: graceful degradation
    audit_db_path = os.path.join(PROJECT_DIR, '.audit-db')
    if os.path.isfile(audit_db_path):
        with open(audit_db_path) as f:
            sources['audit_db'] = json.load(f)
        if verbose:
            print(f"  Loaded .audit-db: {len(sources['audit_db'].get('findings', []))} findings",
                  file=sys.stderr)
    else:
        sources['audit_db'] = {'stats': {}, 'findings': [], 'nodes': []}
        if verbose:
            print("  .audit-db not found, using empty defaults", file=sys.stderr)

    # Validation files — recursive: Validation/ gained 5 subdirectories in commit
    # e328d871 (2026-04-24); a flat glob silently drops them (incl. the Bell pillar)
    sources['validation_files'] = sorted(
        glob.glob(os.path.join(PROJECT_DIR, 'PhysProof', 'Validation', '**', '*.lean'),
                  recursive=True)
    )
    if verbose:
        print(f"  Found {len(sources['validation_files'])} validation files", file=sys.stderr)

    # Journal files
    sources['journal_files'] = sorted(
        glob.glob(os.path.join(PROJECT_DIR, 'JOURNAL', 'session-*.md'))
    )
    if verbose:
        print(f"  Found {len(sources['journal_files'])} journal files", file=sys.stderr)

    return sources


# ============================================================
# Trust Hierarchy (L0-L5)
# ============================================================

def discover_kernel_axioms(verbose=False):
    """Dynamically discover Lean4 kernel axioms by running a Lean metaprogram.

    Falls back to cached list if Lean invocation fails.
    """
    # Try running a small Lean program that prints axioms of True
    # This reveals the kernel axioms: propext, Quot.mk, Quot.lift, Quot.ind, Classical.choice
    lean_code = '#print axioms True'
    try:
        result = subprocess.run(
            ['lake', 'env', 'lean', '--run', '/dev/stdin'],
            input=lean_code, capture_output=True, text=True,
            cwd=PROJECT_DIR, timeout=30
        )
        # Parse the output for axiom names
        # Output format: "'True' depends on axioms: [propext, ...]" or lists axioms line by line
        output = result.stdout + result.stderr
        axioms = set()

        # Pattern 1: "depends on axioms: [list]"
        match = re.search(r'depends on axioms:\s*\[([^\]]+)\]', output)
        if match:
            for name in match.group(1).split(','):
                name = name.strip()
                if name:
                    axioms.add(name)

        # Pattern 2: Line-by-line axiom listing
        for line in output.splitlines():
            line = line.strip()
            # Skip empty and info lines
            if not line or line.startswith('info') or line.startswith('#'):
                continue
            # Known kernel axiom names
            for kax in ['propext', 'Quot.mk', 'Quot.lift', 'Quot.ind',
                        'Quot.sound', 'Classical.choice']:
                if kax in line:
                    axioms.add(kax)

        if axioms:
            if verbose:
                print(f"  Discovered {len(axioms)} kernel axioms via Lean: {sorted(axioms)}",
                      file=sys.stderr)
            return sorted(axioms)
    except (subprocess.TimeoutExpired, FileNotFoundError, OSError) as e:
        if verbose:
            print(f"  Lean subprocess failed: {e}", file=sys.stderr)

    # Fallback: discover axioms from grep across the entire project
    # Search all .lean files and scripts for kernel axiom names
    KERNEL_AXIOM_NAMES = ['propext', 'Quot.mk', 'Quot.lift', 'Quot.ind',
                          'Quot.sound', 'Classical.choice']
    try:
        # Search broadly: PhysProof/ .lean files + scripts/ for #print axioms output
        for search_dir in [os.path.join(PROJECT_DIR, 'PhysProof'),
                           os.path.join(PROJECT_DIR, 'scripts')]:
            result = subprocess.run(
                ['grep', '-r', '--include=*.lean', '--include=*.py', '--include=*.sh',
                 '-E', '|'.join(KERNEL_AXIOM_NAMES), search_dir],
                capture_output=True, text=True, timeout=10
            )
            axioms_found = set()
            for kax in KERNEL_AXIOM_NAMES:
                if kax in result.stdout:
                    axioms_found.add(kax)
            if len(axioms_found) >= 3:
                if verbose:
                    print(f"  Discovered {len(axioms_found)} kernel axioms from source grep",
                          file=sys.stderr)
                return sorted(axioms_found)
    except (subprocess.TimeoutExpired, FileNotFoundError):
        pass

    # Final fallback: use known Lean4 kernel axiom set with warning
    print("WARNING: Could not dynamically discover kernel axioms. "
          "Using cached Lean4 kernel axiom list.", file=sys.stderr)
    return ['Classical.choice', 'Quot.ind', 'Quot.lift', 'Quot.mk', 'Quot.sound', 'propext']


def count_mathlib_imports(verbose=False):
    """Count Mathlib module imports across PhysProof source files.

    Counts total import statements (including bare 'import Mathlib' and
    specific 'import Mathlib.X.Y' lines). This represents how many times
    PhysProof files reach into Mathlib -- the size of the trusted foundation.
    """
    lean_dir = os.path.join(PROJECT_DIR, 'PhysProof')
    try:
        result = subprocess.run(
            ['grep', '-rc', '--include=*.lean', '^import Mathlib', lean_dir],
            capture_output=True, text=True, timeout=30
        )
        # grep -c outputs "file:count" per file; sum all counts
        total = 0
        unique_paths = set()
        for line in result.stdout.splitlines():
            parts = line.rsplit(':', 1)
            if len(parts) == 2:
                try:
                    total += int(parts[1])
                except ValueError:
                    pass

        # Also collect unique import paths for metadata
        result2 = subprocess.run(
            ['grep', '-rh', '--include=*.lean', '^import Mathlib', lean_dir],
            capture_output=True, text=True, timeout=30
        )
        for line in result2.stdout.splitlines():
            path = line.strip()
            if path:
                unique_paths.add(path)

        if verbose:
            print(f"  Found {total} Mathlib import statements "
                  f"({len(unique_paths)} unique paths)", file=sys.stderr)
        return total
    except (subprocess.TimeoutExpired, FileNotFoundError) as e:
        print(f"WARNING: Could not count Mathlib imports: {e}", file=sys.stderr)
        return 0


def classify_trust_level(entry):
    """Classify a sorry-db entry into trust level L2-L5.

    Uses file path matching per D-01:
    - Validation/ files: kind in (def, structure, instance, abbrev) -> L4, else -> L5
    - Physics/QFT/Axioms/ files: -> L3
    - Everything else: -> L2
    """
    filepath = entry.get('file', '')
    kind = entry.get('kind', '')

    if 'Validation/' in filepath:
        if kind in ('def', 'structure', 'instance', 'abbrev'):
            return 4  # Experimental Data
        else:
            return 5  # Validation Proofs

    if 'Physics/QFT/Axioms/' in filepath:
        return 3  # Physics Hypotheses

    return 2  # PhysProof Definitions


def extract_trust_hierarchy(sources, verbose=False):
    """Extract the 6-level trust hierarchy.

    L0: Lean kernel axioms (dynamically discovered)
    L1: Mathlib imports (computed via grep)
    L2-L5: Classified from sorry-db entries
    """
    if verbose:
        print("Extracting trust hierarchy...", file=sys.stderr)

    # L0: Kernel axioms
    kernel_axioms = discover_kernel_axioms(verbose=verbose)

    # L1: Mathlib imports
    mathlib_count = count_mathlib_imports(verbose=verbose)

    # L2-L5: Classify from sorry-db sorrys[]
    sorrys = sources['sorry_db'].get('sorrys', [])
    level_entries = defaultdict(list)
    level_by_phase = defaultdict(lambda: defaultdict(int))
    level_by_status = defaultdict(lambda: defaultdict(int))

    for entry in sorrys:
        lvl = classify_trust_level(entry)
        status = entry.get('status', 'open')
        name = entry.get('decl_name', entry.get('name', '?'))
        desc = entry.get('description', '')
        if desc and len(desc) > 80:
            desc = desc[:77] + '...'

        difficulty = entry.get('difficulty', 'unknown')
        phase = _guess_phase(entry.get('file', ''))

        level_entries[lvl].append({
            'name': name,
            'status': status,
            'description': desc,
            'difficulty': difficulty,
            'phase': phase,
        })

        # Group by phase from sorry-db nodes (use phase from entry if available)
        # Entries in sorrys[] do not always have a phase field, so derive from file path
        phase = _guess_phase(entry.get('file', ''))
        level_by_phase[lvl][phase] += 1
        level_by_status[lvl][status] += 1

    # Normalize L0 axioms into declarations schema for consistent drill-down
    l0_declarations = [
        {"name": ax, "status": "kernel", "description": "Trusted by type checker"}
        for ax in kernel_axioms
    ]

    levels = [
        {
            "level": 0,
            "name": "Lean Kernel",
            "description": "Axioms trusted by the type checker",
            "count": len(kernel_axioms),
            "axioms": kernel_axioms,
            "declarations": l0_declarations,
        },
        {
            "level": 1,
            "name": "Mathlib",
            "description": "Unique Mathlib module imports across PhysProof source files",
            "count": mathlib_count,
            "note": "Counted via grep of 'import Mathlib.' in PhysProof/*.lean files",
        },
        {
            "level": 2,
            "name": "PhysProof Definitions",
            "description": "Project definitions and theorems",
            "count": len(level_entries[2]),
            "by_phase": dict(level_by_phase[2]),
            "by_status": dict(level_by_status[2]),
            "declarations": level_entries[2],
        },
        {
            "level": 3,
            "name": "Physics Hypotheses",
            "description": "Axiomatic structures (Wightman, OS, Haag-Kastler)",
            "count": len(level_entries[3]),
            "by_phase": dict(level_by_phase[3]),
            "by_status": dict(level_by_status[3]),
            "declarations": level_entries[3],
        },
        {
            "level": 4,
            "name": "Experimental Data",
            "description": "Measurement definitions from validation files",
            "count": len(level_entries[4]),
            "by_phase": dict(level_by_phase[4]),
            "by_status": dict(level_by_status[4]),
            "declarations": level_entries[4],
        },
        {
            "level": 5,
            "name": "Validation Proofs",
            "description": "Theorems proving consistency of experiments with theory",
            "count": len(level_entries[5]),
            "by_phase": dict(level_by_phase[5]),
            "by_status": dict(level_by_status[5]),
            "declarations": level_entries[5],
        },
    ]

    total = sum(lvl['count'] for lvl in levels)

    return {
        "levels": levels,
        "total_declarations": total,
    }


def _guess_phase(filepath):
    """Guess the phase number from a file path. Returns string '0'-'10' or 'unknown'."""
    # Map directory prefixes to phases (simplified)
    path_to_phase = {
        'Foundations/ItFromBit/': '0',
        'Foundations/Metatheory/': '9',
        'Foundations/AlgorithmicInfo/': '6',
        'Foundations/ConstructorTheory/': '6',
        'Foundations/Probability/': '6',
        'Foundations/QuantumDarwinism/': '6',
        'Foundations/ComputableAnalysis/': '7',
        'Foundations/Pregeometry/': '8',
        'Foundations/CellularAutomata': '6',
        'Foundations/ReversibleComputation': '6',
        'Analysis/UnboundedOperator/': '1',
        'Analysis/Distribution/': '2',
        'Analysis/FunctionalIntegral/': '3',
        'Analysis/SpectralTheory/': '1',
        'Analysis/SpectralGap/': '1',
        'Analysis/HilbertSchmidt': '1',
        'Analysis/PerronFrobenius': '1',
        'Geometry/': '2',
        'Algebra/': '2',
        'Physics/Classical/': '2',
        'Physics/Quantum/HilbertSpaceQM': '3',
        'Physics/Quantum/SchrodingerEquation': '3',
        'Physics/Quantum/HarmonicOscillator': '4',
        'Physics/Quantum/BekensteinBound': '6',
        'Physics/Quantum/BellTheorem': '6',
        'Physics/Quantum/JacobsonDerivation': '8',
        'Physics/Quantum/WheelerDeWitt': '8',
        'Physics/QFT/Axioms/': '3',
        'Physics/QFT/FreeField/': '4',
        'Physics/QFT/Constructive/': '4',
        'Physics/QFT/Renormalization/': '4',
        'Physics/QFT/TwoDimensional/': '5',
        'Physics/CondensedMatter/': '5',
        'Physics/GUT/': '9',
        'Targets/': '5',
        'Validation/': '10',
    }
    for prefix, phase in path_to_phase.items():
        if prefix in filepath:
            return phase
    return 'unknown'


# ============================================================
# Axiom Health
# ============================================================

def extract_axiom_health(sources, verbose=False):
    """Extract axiom health metrics from sorry-db, contagion-db, and audit-db."""
    if verbose:
        print("Extracting axiom health...", file=sys.stderr)

    sorry_db = sources['sorry_db']
    contagion_db = sources['contagion_db']
    audit_db = sources['audit_db']

    # Sorry counts from sorry-db stats
    stats = sorry_db.get('stats', {})
    sorry_count = stats.get('total', 0)
    done_count = stats.get('done', 0)

    # Contagion data from contagion-db
    contagion_stats = contagion_db.get('stats', {})
    contagion_chains = contagion_stats.get('sorry_definitions', 0)
    contagion_by_severity = {
        "critical": contagion_stats.get('critical', 0),
        "high": contagion_stats.get('high', 0),
        "medium": contagion_stats.get('medium', 0),
        "low": contagion_stats.get('low', 0),
    }

    # True placeholder count from audit-db findings
    true_placeholder_count = sum(
        1 for f in audit_db.get('findings', [])
        if f.get('type', '') == 'true-placeholder'
    )

    # Instance sorry count: sorry-db sorrys where kind=="instance" and status!="done"
    sorrys = sorry_db.get('sorrys', [])
    instance_sorry_count = sum(
        1 for s in sorrys
        if s.get('kind') == 'instance' and s.get('status') != 'done'
    )

    # Tainted done count: sorry-db entries with status=="done" that appear in audit-db findings
    # Cross-reference by declaration name
    audit_decl_names = set()
    for f in audit_db.get('findings', []):
        decl = f.get('declaration', '')
        if decl:
            audit_decl_names.add(decl)
    tainted_done_count = sum(
        1 for s in sorrys
        if s.get('status') == 'done' and s.get('decl_name', '') in audit_decl_names
    )

    # Milestones from contagion-db (verbatim)
    milestones = contagion_db.get('milestones', [])

    # Top 5 contagion sources by downstream_poisoned count
    chains = contagion_db.get('chains', [])
    top_sources = sorted(chains, key=lambda c: c.get('downstream_poisoned', 0), reverse=True)[:5]
    top_contagion_sources = [
        {
            "name": c.get('name', '?'),
            "file": c.get('file', '?'),
            "severity": c.get('severity', '?'),
            "downstream_poisoned": c.get('downstream_poisoned', 0),
            "direct_users": c.get('direct_users', 0),
        }
        for c in top_sources
    ]

    result = {
        "sorry_count": sorry_count,
        "done_count": done_count,
        "contagion_chains": contagion_chains,
        "contagion_by_severity": contagion_by_severity,
        "true_placeholder_count": true_placeholder_count,
        "instance_sorry_count": instance_sorry_count,
        "tainted_done_count": tainted_done_count,
        "milestones": milestones,
        "top_contagion_sources": top_contagion_sources,
    }

    if verbose:
        print(f"  sorry={sorry_count}, done={done_count}, contagion={contagion_chains}, "
              f"true_placeholders={true_placeholder_count}, instance_sorrys={instance_sorry_count}, "
              f"tainted_done={tainted_done_count}", file=sys.stderr)

    return result


# ============================================================
# Validation Results Extraction (Plan 02)
# ============================================================

def parse_experiment_blocks(filepath):
    """Parse @experiment YAML blocks from a Lean validation file.

    Returns list of experiment dicts. On parse error, prints warning
    and returns empty list (graceful degradation).
    """
    try:
        content = open(filepath).read()
    except OSError:
        return []

    experiments = []
    for m in re.finditer(r'/- @experiment\s*\n(.*?)-/', content, re.DOTALL):
        try:
            parsed = yaml.safe_load(m.group(1))
            if isinstance(parsed, list):
                experiments.extend(parsed)
        except yaml.YAMLError as e:
            print(f"WARNING: YAML parse error in {filepath}: {e}", file=sys.stderr)
    return experiments


def parse_dashboard_block(filepath):
    """Parse @dashboard YAML block from a Lean file. Returns dict or {}.

    Falls back to regex extraction for id/label if YAML parsing fails
    (common when desc/relevance fields contain unquoted colons).
    """
    try:
        content = open(filepath).read()
    except OSError:
        return {}

    # The @dashboard block is terminated by either "---" (separator) or "-/"
    m = re.search(r'/- @dashboard\s*\n(.*?)(?:\n---|\n-/)', content, re.DOTALL)
    if not m:
        return {}
    block = m.group(1)
    try:
        parsed = yaml.safe_load(block)
        if isinstance(parsed, dict):
            return parsed
    except yaml.YAMLError:
        pass
    # Fallback: extract key fields via regex (handles unquoted colons in long fields)
    result = {}
    for key in ('id', 'label', 'phase', 'difficulty'):
        km = re.search(r'^' + key + r':\s*(.+)$', block, re.MULTILINE)
        if km:
            val = km.group(1).strip()
            if key == 'phase':
                try:
                    val = int(val)
                except ValueError:
                    pass
            result[key] = val
    return result


def extract_validation(sources, verbose=False):
    """Extract validation results from Validation/*.lean files.

    Parses @experiment YAML blocks and @dashboard metadata from each file.
    Checks sorry-free status by looking up the file in sorry-db sorrys[].
    """
    if verbose:
        print("Extracting validation results...", file=sys.stderr)

    sorry_db = sources['sorry_db']
    sorrys = sorry_db.get('sorrys', [])

    # Build a set of files with open sorrys
    files_with_open_sorrys = set()
    for s in sorrys:
        if s.get('status') != 'done':
            f = s.get('file', '')
            files_with_open_sorrys.add(f)

    results = []
    for filepath in sources['validation_files']:
        experiments = parse_experiment_blocks(filepath)
        if not experiments:
            continue  # Skip files with no @experiment block

        dashboard = parse_dashboard_block(filepath)
        basename = os.path.basename(filepath)

        # Check sorry-free: no open sorrys referencing this file
        rel_path = os.path.relpath(filepath, PROJECT_DIR)
        sorry_free = rel_path not in files_with_open_sorrys
        # Also check by partial match (sorry-db may use different path format)
        if sorry_free:
            for f in files_with_open_sorrys:
                if basename in f:
                    sorry_free = False
                    break

        results.append({
            "file": basename,
            "file_path": rel_path,
            "dashboard_id": dashboard.get('id', ''),
            "label": dashboard.get('label', ''),
            "experiment_count": len(experiments),
            "sorry_free": sorry_free,
            "experiments": experiments,
        })

    if verbose:
        total_exp = sum(r['experiment_count'] for r in results)
        print(f"  {len(results)} validation files, {total_exp} total experiments",
              file=sys.stderr)

    return results


# ============================================================
# Empirical Coverage (Plan 02)
# ============================================================

def extract_coverage(sources, validation_results, verbose=False):
    """Compute empirical coverage via BFS on the dependency graph.

    Identifies directly_validated nodes (in Validation/ files with experiments),
    then traces backward through blocks/blockedBy edges to find transitively
    grounded nodes.
    """
    if verbose:
        print("Computing empirical coverage...", file=sys.stderr)

    sorry_db = sources['sorry_db']
    nodes = sorry_db.get('nodes', [])

    if not nodes:
        return {
            "coverage_pct": 0,
            "total_nodes": 0,
            "directly_validated": [],
            "directly_validated_count": 0,
            "transitively_grounded": [],
            "transitively_grounded_count": 0,
            "ungrounded": [],
            "ungrounded_count": 0,
            "edges": [],
        }

    # Build node ID set and adjacency
    node_ids = {n['id'] for n in nodes}
    # blocks[A] = [B, C] means A blocks B and C
    # For BFS backward from validated: if A blocks B, then B being validated
    # grounds A. So we need reverse edges: blocked_by[B] = [A] means B depends on A.
    # To find what a validated node grounds, we follow who depends ON the validated node.
    # blocks_adj: node_id -> list of nodes it blocks (forward)
    # blocked_by_adj: node_id -> list of nodes that block it (backward)
    blocks_adj = defaultdict(set)  # A -> set of nodes A blocks
    blocked_by_adj = defaultdict(set)  # A -> set of nodes that A is blocked by
    edges = []

    for n in nodes:
        nid = n['id']
        for b in n.get('blocks', []):
            if b in node_ids:
                blocks_adj[nid].add(b)
                blocked_by_adj[b].add(nid)
                edges.append({"from": nid, "to": b})
        for b in n.get('blockedBy', []):
            if b in node_ids:
                blocked_by_adj[nid].add(b)
                blocks_adj[b].add(nid)

    # Identify directly validated node IDs
    # A node is directly validated if its file contains "Validation/" AND
    # it appears in a validation_results file that has experiments
    validation_files_with_experiments = set()
    for vr in validation_results:
        dash_id = vr.get('dashboard_id', '')
        if dash_id:
            validation_files_with_experiments.add(dash_id)

    directly_validated = set()
    for n in nodes:
        nid = n['id']
        filepath = n.get('file', '')
        if 'Validation/' in filepath:
            # Check if this node's dashboard_id matches a validation result
            if nid in validation_files_with_experiments:
                directly_validated.add(nid)
            # Also include any Validation/ node that has experiments nearby
            elif any(vr.get('dashboard_id') == nid for vr in validation_results):
                directly_validated.add(nid)

    # BFS backward: from directly validated nodes, follow blockedBy edges
    # to find transitively grounded nodes
    # A node X is transitively grounded if there exists a path from X
    # through blocks edges to a directly validated node
    # i.e., X blocks Y blocks ... blocks V where V is directly validated
    # Equivalently: BFS from validated nodes following blocks_adj backward
    # (who does V depend on? those are grounded too)
    visited = set(directly_validated)
    queue = list(directly_validated)
    transitively_grounded = set()

    while queue:
        current = queue.pop(0)
        # Follow blocked_by edges: nodes that the current depends on
        for dep in blocked_by_adj.get(current, set()):
            if dep not in visited:
                visited.add(dep)
                transitively_grounded.add(dep)
                queue.append(dep)
        # Also follow blocks reverse: nodes that block the current node
        # (i.e., the current node depends on them)

    # Remove directly validated from transitively grounded (no double-counting)
    transitively_grounded -= directly_validated

    # Ungrounded = everything else
    all_ids = {n['id'] for n in nodes}
    ungrounded = all_ids - directly_validated - transitively_grounded

    total = len(all_ids)
    grounded_count = len(directly_validated) + len(transitively_grounded)
    coverage_pct = round(grounded_count / total * 100, 1) if total > 0 else 0

    if verbose:
        print(f"  Coverage: {coverage_pct}% ({grounded_count}/{total} grounded, "
              f"{len(directly_validated)} direct, {len(transitively_grounded)} transitive)",
              file=sys.stderr)

    return {
        "coverage_pct": coverage_pct,
        "total_nodes": total,
        "directly_validated": sorted(directly_validated),
        "directly_validated_count": len(directly_validated),
        "transitively_grounded": sorted(transitively_grounded),
        "transitively_grounded_count": len(transitively_grounded),
        "ungrounded": sorted(ungrounded),
        "ungrounded_count": len(ungrounded),
        "edges": edges,
    }


# ============================================================
# Sparkline Extraction (Plan 02)
# ============================================================

SCANNER_RE = re.compile(r'Scanner:\s*~?(\d+)\s*open.*?(\d+)\s*done')

def extract_sparkline(sources, verbose=False):
    """Extract sorry-count-over-time from session journals.

    Scans JOURNAL/session-*.md files for lines matching:
      Scanner: NNN open, NNN done
    Returns sorted list of {session, open, done} dicts.
    """
    if verbose:
        print("Extracting sparkline data...", file=sys.stderr)

    session_re = re.compile(r'session-(\d+)')
    data_points = []

    for filepath in sources['journal_files']:
        basename = os.path.basename(filepath)
        m = session_re.search(basename)
        if not m:
            continue
        session_num = int(m.group(1))

        try:
            content = open(filepath).read()
        except OSError:
            continue

        # Find Scanner line
        sm = SCANNER_RE.search(content)
        if sm:
            data_points.append({
                "session": session_num,
                "open": int(sm.group(1)),
                "done": int(sm.group(2)),
            })

    # Sort by session number
    data_points.sort(key=lambda x: x['session'])

    if verbose:
        print(f"  {len(data_points)} sparkline data points "
              f"(sessions {data_points[0]['session']}-{data_points[-1]['session']})"
              if data_points else "  0 sparkline data points",
              file=sys.stderr)

    return data_points


# ============================================================
# Nodes Array (Plan 02)
# ============================================================

def build_nodes_array(sources, verbose=False):
    """Build slim node array for coverage map and contagion explorer.

    Includes ALL nodes from sorry-db (dynamically). Excludes heavy fields:
    body, desc, diffRationale, relevance. Normalizes dependency field names
    to always use 'blocks' and 'blockedBy'.
    """
    if verbose:
        print("Building nodes array...", file=sys.stderr)

    sorry_db = sources['sorry_db']
    raw_nodes = sorry_db.get('nodes', [])

    # Only include essential fields for the coverage map + contagion explorer
    KEEP_FIELDS = {
        'id', 'label', 'phase', 'status', 'difficulty', 'file',
        'blocks', 'blockedBy', 'sorry_count', 'integrity', 'contagion',
    }

    slim_nodes = []
    for n in raw_nodes:
        slim = {}
        for k in KEEP_FIELDS:
            if k in n:
                slim[k] = n[k]
        # Also check for snake_case variant
        if 'blockedBy' not in slim and 'blocked_by' in n:
            slim['blockedBy'] = n['blocked_by']
        slim_nodes.append(slim)

    if verbose:
        print(f"  {len(slim_nodes)} nodes in array", file=sys.stderr)

    return slim_nodes


# ============================================================
# Metadata
# ============================================================

def add_metadata(sources, verbose=False):
    """Add generation metadata: timestamp, git hash, source timestamps."""
    if verbose:
        print("Adding metadata...", file=sys.stderr)

    # ISO 8601 timestamp with timezone
    generated_at = datetime.now().astimezone().isoformat()

    # Git hash
    git_hash = "unknown"
    try:
        result = subprocess.run(
            ['git', 'rev-parse', '--short', 'HEAD'],
            capture_output=True, text=True, cwd=PROJECT_DIR, timeout=10
        )
        if result.returncode == 0:
            git_hash = result.stdout.strip()
    except (subprocess.TimeoutExpired, FileNotFoundError):
        print("WARNING: Could not determine git hash.", file=sys.stderr)

    # Source database timestamps
    sorry_db_generated = sources['sorry_db'].get('generated', '')
    contagion_db_generated = sources['contagion_db'].get('generated', '')

    return {
        "generated_at": generated_at,
        "git_hash": git_hash,
        "sorry_db_generated": sorry_db_generated,
        "contagion_db_generated": contagion_db_generated,
    }


# ============================================================
# Code Snippet Extraction (Plan 03)
# ============================================================

# Lean keyword sets for syntax highlighting
LEAN_KEYWORDS = {
    'theorem', 'def', 'structure', 'where', 'by', 'import', 'noncomputable',
    'instance', 'class', 'variable', 'sorry', 'example', 'have', 'let',
    'show', 'calc', 'match', 'if', 'then', 'else', 'do', 'return', 'fun',
    'open', 'section', 'namespace', 'end', 'set_option', 'axiom', 'opaque',
    'private', 'protected', 'abbrev', 'inductive', 'with', 'deriving',
}

LEAN_TACTICS = {
    'constructor', 'rw', 'linarith', 'norm_num', 'exact', 'apply', 'simp',
    'ring', 'omega', 'intro', 'cases', 'induction', 'ext', 'refine',
    'sorry', 'push_cast', 'norm_cast', 'positivity', 'decide', 'trivial',
}

LEAN_TYPES = {
    'Type', 'Prop', 'Nat', 'Int', 'Real', 'Set', 'Measurement',
    'WightmanTheory', 'PoincareCover', 'CompleteSpace', 'InnerProductSpace',
    'SeparableSpace', 'Dense', 'Submodule', 'LocalHiddenVariableModel',
}


def _html_escape(text):
    """Escape HTML entities."""
    return text.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')


def lean_to_html(code):
    """Convert Lean code to HTML with syntax highlighting spans.

    Simple regex-based tokenizer. Handles the 5 specific snippets well enough.
    Processes line by line to handle comments correctly.
    """
    lines = code.split('\n')
    result_lines = []

    for line in lines:
        # Check for line comment
        comment_idx = line.find('--')
        if comment_idx >= 0:
            code_part = line[:comment_idx]
            comment_part = line[comment_idx:]
            highlighted = _highlight_code_part(_html_escape(code_part))
            highlighted += '<span class="lean-comment">' + _html_escape(comment_part) + '</span>'
        else:
            highlighted = _highlight_code_part(_html_escape(line))
        result_lines.append(highlighted)

    return '\n'.join(result_lines)


def _highlight_code_part(escaped_line):
    """Apply syntax highlighting to a code segment (no comments)."""
    # Track whether we just saw a declaration keyword (for naming next identifier)
    result = []
    i = 0
    chars = escaped_line
    saw_decl_keyword = False

    while i < len(chars):
        # String literals
        if chars[i] == '"':
            j = i + 1
            while j < len(chars) and chars[j] != '"':
                if chars[j] == '\\' and j + 1 < len(chars):
                    j += 1
                j += 1
            if j < len(chars):
                j += 1
            result.append('<span class="lean-string">' + chars[i:j] + '</span>')
            i = j
            saw_decl_keyword = False
            continue

        # Numbers (standalone digits, possibly with /)
        if chars[i].isdigit():
            j = i
            while j < len(chars) and (chars[j].isdigit() or chars[j] in '.'):
                j += 1
            result.append('<span class="lean-num">' + chars[i:j] + '</span>')
            i = j
            saw_decl_keyword = False
            continue

        # Identifiers and keywords
        if chars[i].isalpha() or chars[i] == '_' or chars[i] == '#':
            j = i
            while j < len(chars) and (chars[j].isalnum() or chars[j] in '_.' or chars[j] == '#'):
                j += 1
            word = chars[i:j]
            # Check the base word (before any dot-suffix) for keyword matching
            base = word.split('.')[0] if '.' in word else word

            if saw_decl_keyword and base not in LEAN_KEYWORDS:
                result.append('<span class="lean-name">' + word + '</span>')
                saw_decl_keyword = False
            elif base in ('theorem', 'def', 'structure', 'class', 'instance', 'abbrev'):
                result.append('<span class="lean-kw">' + word + '</span>')
                saw_decl_keyword = True
            elif base in LEAN_KEYWORDS:
                result.append('<span class="lean-kw">' + word + '</span>')
                saw_decl_keyword = False
            elif base in LEAN_TACTICS:
                result.append('<span class="lean-tactic">' + word + '</span>')
                saw_decl_keyword = False
            elif base in LEAN_TYPES:
                result.append('<span class="lean-type">' + word + '</span>')
                saw_decl_keyword = False
            else:
                result.append(word)
                saw_decl_keyword = False
            i = j
            continue

        # HTML entity (already escaped)
        if chars[i] == '&':
            j = chars.find(';', i)
            if j >= 0:
                result.append(chars[i:j+1])
                i = j + 1
                continue

        # Operators
        if chars[i] in '/\\|&lt;&gt;=+-*^':
            result.append('<span class="lean-op">' + chars[i] + '</span>')
            i += 1
            saw_decl_keyword = False
            continue

        # Everything else (whitespace, parens, etc.)
        result.append(chars[i])
        i += 1

    return ''.join(result)


def extract_code_snippets(verbose=False):
    """Extract 5 Lean code snippets, one per trust level, with syntax highlighting.

    Each snippet maps to a trust level from the pyramid (L0-L5):
    - L0 Kernel: conceptual #check snippet (hardcoded)
    - L1 Mathlib: Consistency.lean consistentWith_Icc_iff
    - L2-L3 Physics: WightmanAxioms.lean WightmanTheory structure
    - L3 Proved: BellTheorem.lean tsirelson_bound
    - L5 Validation: BellTest.lean hensen2015 + hensen_violates_lhv

    Syntax highlighting is applied at extraction time via lean_to_html().
    """
    if verbose:
        print("Extracting code snippets...", file=sys.stderr)

    SNIPPET_CONFIGS = [
        {
            "id": "kernel_check",
            "trust_level": 0,
            "trust_label": "Kernel Trust",
            "source_file": "conceptual",
            "hardcoded": (
                "-- The Lean kernel type-checks every declaration.\n"
                "-- No sorry. No escape. The proof is VERIFIED.\n"
                "#check @inner_self_nonneg\n"
                "-- : 0 \\u2264 inner x x"
            ),
            "annotations": [
                {"line": 1, "text": "The kernel verifies every type. This is not a runtime check "
                 "-- the compiler refuses to accept anything it cannot prove."}
            ],
        },
        {
            "id": "mathlib_consistency",
            "trust_level": 1,
            "trust_label": "Mathlib Foundation",
            "source_file": "PhysProof/Validation/Consistency.lean",
            "search": "theorem Measurement.consistentWith_Icc_iff",
            "num_lines": 4,
            "annotations": [
                {"line": 1, "text": "Mathlib provides 300,000+ proved theorems. We import "
                 "what we need and Lean type-checks the connection."}
            ],
        },
        {
            "id": "wightman_axioms",
            "trust_level": 2,
            "trust_label": "Physics Hypothesis",
            "source_file": "PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean",
            "search": "structure WightmanTheory",
            "num_lines": 10,
            "annotations": [
                {"line": 1, "text": "Every axiom has a precise type. sorry means "
                 "not yet proved -- the type checker tracks exactly what is missing."}
            ],
        },
        {
            "id": "tsirelson_bound",
            "trust_level": 3,
            "trust_label": "Proved Theorem",
            "source_file": "PhysProof/Physics/Quantum/BellTheorem.lean",
            "search": "theorem tsirelson_bound",
            "num_lines": 12,
            "annotations": [
                {"line": 1, "text": "{done_count} theorems like this. Each one type-checked "
                 "from axioms to conclusion. The kernel IS the reviewer."}
            ],
        },
        {
            "id": "bell_validation",
            "trust_level": 5,
            "trust_label": "Experimental Validation",
            "source_file": "PhysProof/Validation/ParticlePhysics/BellTest.lean",
            "search": "def hensen2015",
            "num_lines": 9,
            "extra_search": "theorem hensen_violates_lhv",
            "extra_lines": 2,
            "annotations": [
                {"line": 1, "text": "The measurement data IS Lean code. The proof that it "
                 "violates classical bounds IS type-checked. Every number traces to a DOI."}
            ],
        },
    ]

    snippets = []

    for config in SNIPPET_CONFIGS:
        snippet = {
            "id": config["id"],
            "trust_level": config["trust_level"],
            "trust_label": config["trust_label"],
            "source_file": config["source_file"],
        }

        if "hardcoded" in config:
            # L0: conceptual snippet
            raw_code = config["hardcoded"]
            snippet["code"] = lean_to_html(raw_code)
            snippet["annotations"] = config["annotations"]
            snippets.append(snippet)
            if verbose:
                print(f"  L{config['trust_level']}: {config['id']} (hardcoded)", file=sys.stderr)
            continue

        # Read source file and search for the pattern
        filepath = os.path.join(PROJECT_DIR, config["source_file"])
        try:
            with open(filepath) as f:
                lines = f.readlines()
        except OSError as e:
            if verbose:
                print(f"  WARNING: Could not read {filepath}: {e}", file=sys.stderr)
            continue

        # Find the search pattern
        start_line = None
        for idx, line in enumerate(lines):
            if config["search"] in line:
                start_line = idx
                break

        if start_line is None:
            if verbose:
                print(f"  WARNING: Pattern '{config['search']}' not found in {config['source_file']}",
                      file=sys.stderr)
            continue

        # Extract primary code block
        end_line = min(start_line + config["num_lines"], len(lines))
        code_lines = [l.rstrip('\n') for l in lines[start_line:end_line]]

        # Extract extra block if specified (for L5 which has def + theorem)
        if "extra_search" in config:
            extra_start = None
            for idx, line in enumerate(lines):
                if config["extra_search"] in line:
                    extra_start = idx
                    break
            if extra_start is not None:
                extra_end = min(extra_start + config.get("extra_lines", 3), len(lines))
                extra_code = [l.rstrip('\n') for l in lines[extra_start:extra_end]]
                code_lines.append('')  # blank separator
                code_lines.extend(extra_code)

        raw_code = '\n'.join(code_lines)
        snippet["code"] = lean_to_html(raw_code)
        snippet["line_start"] = start_line + 1  # 1-indexed
        snippet["annotations"] = config["annotations"]
        snippets.append(snippet)

        if verbose:
            print(f"  L{config['trust_level']}: {config['id']} "
                  f"(line {start_line + 1}, {len(code_lines)} lines)",
                  file=sys.stderr)

    if verbose:
        print(f"  {len(snippets)} code snippets extracted", file=sys.stderr)

    return snippets


# ============================================================
# Output
# ============================================================

def write_output(data, output_path=None):
    """Write paradigm data to .paradigm-data.json."""
    if output_path is None:
        output_path = os.path.join(PROJECT_DIR, '.paradigm-data.json')
    with open(output_path, 'w') as f:
        json.dump(data, f, indent=2)
    return output_path


# ============================================================
# Main
# ============================================================

def main():
    args = parse_args()

    if args.verbose:
        print("Loading data sources...", file=sys.stderr)

    sources = load_sources(verbose=args.verbose)

    # Extraction passes
    trust_hierarchy = extract_trust_hierarchy(sources, verbose=args.verbose)
    validation_results = extract_validation(sources, verbose=args.verbose)
    empirical_coverage = extract_coverage(sources, validation_results, verbose=args.verbose)
    axiom_health = extract_axiom_health(sources, verbose=args.verbose)
    sparkline = extract_sparkline(sources, verbose=args.verbose)
    nodes = build_nodes_array(sources, verbose=args.verbose)
    code_snippets = extract_code_snippets(verbose=args.verbose)
    meta = add_metadata(sources, verbose=args.verbose)

    # Stamp grounding status on each node from coverage data
    direct_set = set(empirical_coverage.get('directly_validated', []))
    transitive_set = set(empirical_coverage.get('transitively_grounded', []))
    for n in nodes:
        nid = n.get('id', '')
        if nid in direct_set:
            n['grounding'] = 'direct'
        elif nid in transitive_set:
            n['grounding'] = 'transitive'
        else:
            n['grounding'] = 'ungrounded'

    # Assemble output
    data = {
        "trust_hierarchy": trust_hierarchy,
        "validation_results": validation_results,
        "empirical_coverage": empirical_coverage,
        "axiom_health": axiom_health,
        "sparkline": sparkline,
        "nodes": nodes,
        "code_snippets": code_snippets,
        "meta": meta,
    }

    if args.summary:
        levels = trust_hierarchy['levels']
        lvl_str = ' '.join(f"L{l['level']}={l['count']}" for l in levels)
        sorry = axiom_health['sorry_count']
        done = axiom_health['done_count']
        contagion = axiom_health['contagion_chains']
        print(f"Trust: {lvl_str} | Sorry: {sorry} open, {done} done | "
              f"Contagion: {contagion} chains")
        return

    if args.json:
        json.dump(data, sys.stdout, indent=2)
        print()
        return

    # Default: write to file
    output_path = write_output(data)
    if args.verbose:
        print(f"Wrote {os.path.getsize(output_path)} bytes to {output_path}", file=sys.stderr)
    else:
        print(f"Wrote .paradigm-data.json ({os.path.getsize(output_path)} bytes)")


if __name__ == '__main__':
    main()
