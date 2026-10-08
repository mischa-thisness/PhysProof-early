#!/usr/bin/env python3
"""
extract-experiment-benchmark.py -- Extract all @experiment metadata from PhysProof
validation files into a standalone, self-documenting JSON benchmark dataset.

This produces "PDG for proof assistants": a machine-readable dataset of 76+
formalized experimental physics measurements (Bell tests, glueball masses,
Higgs mass, muon g-2, etc.) with PDG/CODATA data, DOIs, and Lean definitions.

Usage:
  python3 scripts/extract-experiment-benchmark.py          # write data/experiment-benchmark.json
  python3 scripts/extract-experiment-benchmark.py --json   # JSON to stdout
  python3 scripts/extract-experiment-benchmark.py --stats  # summary stats only

Output: data/experiment-benchmark.json
"""

import json
import os
import re
import sys
import argparse
import glob
import yaml
from collections import defaultdict
from datetime import datetime, timezone

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ============================================================
# Domain classification
# ============================================================

DOMAIN_RULES = [
    # (file prefix patterns, domain label)
    (["Bell", "Teleportation"], "quantum_info"),
    (["Glueball", "QCD", "AsymptoticFreedom", "ConstructiveQFT"], "particle_physics"),
    (["Higgs", "WBoson", "TopQuark", "QuarkMass", "CPViolation",
      "MuonGMinus2", "ElectronGMinus2", "LambShift", "Neutrino",
      "GUT", "Spectral", "ParticleZoo", "FundamentalConstants"], "particle_physics"),
    (["CMB", "GravitationalWave", "BlackHole"], "cosmology_gravity"),
    (["Casimir", "Superconductor"], "condensed_matter"),
    (["Landauer", "Digital", "Awareness"], "information_theory"),
    (["Bekenstein", "BenincasaDowker", "SpinNetwork"], "quantum_gravity"),
]


VALID_DOMAINS = {
    "quantum_info", "particle_physics", "cosmology_gravity",
    "condensed_matter", "information_theory", "quantum_gravity", "other",
}


def _omnibus_stats():
    """Counts from data/validation-omnibus.json, under the single key "omnibus".

    The omnibus module is generated separately (it must be rebuilt by Lean to
    be true), so this only transcribes its sidecar; a missing or unreadable
    sidecar yields no key rather than zeros the dashboard would render as a
    measurement."""
    path = os.path.join(PROJECT_DIR, "data", "validation-omnibus.json")
    try:
        with open(path) as fh:
            d = json.load(fh)
    except (OSError, ValueError):
        return {}
    keys = ("registered_predictions", "registered_refutations", "experiments_total",
            "experiments_covered", "experiments_uncovered", "coverage_pct", "generated", "module")
    return {"omnibus": {k: d[k] for k in keys if k in d}}


def classify_domain(filename, dashboard_override=None):
    """Classify a validation file into a physics domain.

    If ``dashboard_override`` is a non-empty string in ``VALID_DOMAINS`` it
    takes precedence over the filename-prefix heuristic. This lets new
    ``Validation/*Test.lean`` files opt into an explicit domain via the
    ``domain:`` field in their ``@dashboard`` YAML block without having
    to edit ``DOMAIN_RULES``.

    Fixture / grep pattern (inside a Lean file's docstring):

        /- @dashboard
        id: chsh_loophole_free
        label: "CHSH (loophole-free)"
        phase: 3
        domain: quantum_info
        -/

    If ``dashboard_override`` is provided but not in ``VALID_DOMAINS``, a
    warning is printed to stderr and classification falls back to the
    filename-prefix heuristic (then to ``other``). This matches the
    script's general "warn-and-continue" style (cf. ``parse_experiment_blocks``).
    """
    if isinstance(dashboard_override, str):
        d = dashboard_override.strip()
        if d:
            if d in VALID_DOMAINS:
                return d
            print(
                f"WARNING: @dashboard domain override '{d}' not in valid domains "
                f"{sorted(VALID_DOMAINS)} (file: {filename}). Falling back to "
                f"filename-prefix classifier.",
                file=sys.stderr,
            )
    stem = filename.replace("Test.lean", "").replace(".lean", "")
    for prefixes, domain in DOMAIN_RULES:
        for prefix in prefixes:
            if stem.startswith(prefix):
                return domain
    return "other"


# ============================================================
# YAML block parsing
# ============================================================

def parse_experiment_blocks(filepath):
    """Parse @experiment YAML blocks from a Lean validation file.

    Returns list of experiment dicts. On parse error, prints warning
    and returns empty list.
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
            elif isinstance(parsed, dict):
                experiments.append(parsed)
        except yaml.YAMLError as e:
            print(f"WARNING: YAML parse error in {filepath}: {e}", file=sys.stderr)
    return experiments


def parse_dashboard_block(filepath):
    """Parse @dashboard YAML block from a Lean file. Returns dict or {}.

    Falls back to regex extraction for id/label/phase if YAML parsing fails.
    """
    try:
        content = open(filepath).read()
    except OSError:
        return {}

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
    # Fallback: extract key fields via regex
    result = {}
    for key in ('id', 'label', 'phase', 'domain'):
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


# ============================================================
# Sorry-free check
# ============================================================

def load_sorry_free_set():
    """Load .sorry-db and return a set of Validation/ files with open sorrys."""
    sorry_db_path = os.path.join(PROJECT_DIR, '.sorry-db')
    files_with_open_sorrys = set()

    if not os.path.isfile(sorry_db_path):
        print("WARNING: .sorry-db not found. sorry_free will default to True.",
              file=sys.stderr)
        return files_with_open_sorrys

    with open(sorry_db_path) as f:
        db = json.load(f)

    for s in db.get('sorrys', []):
        if s.get('status') != 'done':
            filepath = s.get('file', '')
            if 'Validation/' in filepath:
                files_with_open_sorrys.add(filepath)
                # Also add just the basename for flexible matching
                files_with_open_sorrys.add(os.path.basename(filepath))

    return files_with_open_sorrys


def is_sorry_free(filepath, open_sorry_files):
    """Check whether a validation file has no open sorrys."""
    rel_path = os.path.relpath(filepath, PROJECT_DIR)
    basename = os.path.basename(filepath)
    if rel_path in open_sorry_files:
        return False
    if basename in open_sorry_files:
        return False
    # Also check partial match
    for f in open_sorry_files:
        if basename in f:
            return False
    return True


# ============================================================
# Experiment field normalization
# ============================================================

# All fields we extract from @experiment blocks
EXPERIMENT_FIELDS = [
    'name', 'display_name', 'lean_def', 'value', 'uncertainty', 'unit',
    'theory_bound', 'theory_bound_name', 'pass',
    'reference', 'doi', 'year', 'lab',
]


def normalize_experiment(exp, source_file, domain, sorry_free):
    """Normalize an experiment dict, filling missing fields with null."""
    result = {}
    for field in EXPERIMENT_FIELDS:
        val = exp.get(field)
        # Coerce types
        if field == 'value' and val is not None:
            try:
                val = float(val)
            except (ValueError, TypeError):
                pass
        elif field == 'uncertainty' and val is not None:
            try:
                val = float(val)
            except (ValueError, TypeError):
                pass
        elif field == 'year' and val is not None:
            try:
                val = int(val)
            except (ValueError, TypeError):
                pass
        elif field == 'pass' and val is not None:
            val = bool(val)
        result[field] = val

    # Add enrichment fields
    result['source_file'] = source_file
    result['domain'] = domain
    result['sorry_free'] = sorry_free
    return result


# ============================================================
# Main extraction
# ============================================================

def extract_benchmark():
    """Extract the full experiment benchmark dataset."""
    validation_dir = os.path.join(PROJECT_DIR, 'PhysProof', 'Validation')
    # Recursive — commit e328d871 subdivided Validation/ into per-domain
    # subdirectories (ParticlePhysics/, CondensedMatter/, etc). A flat glob
    # only catches the 10 top-level files; the real count is ~56 across the
    # subtree. Scan both top-level and subdirectories.
    lean_files = sorted(glob.glob(os.path.join(validation_dir, '**', '*.lean'),
                                  recursive=True))

    open_sorry_files = load_sorry_free_set()

    experiments = []
    file_count = 0
    domain_counts = defaultdict(int)
    pass_count = 0
    fail_count = 0
    sorry_free_exp_count = 0
    with_doi_count = 0
    lab_counts = defaultdict(int)
    year_counts = defaultdict(int)
    phase_counts = defaultdict(int)
    file_exp_counts = defaultdict(int)

    for filepath in lean_files:
        exps = parse_experiment_blocks(filepath)
        if not exps:
            continue

        file_count += 1
        basename = os.path.basename(filepath)
        dashboard = parse_dashboard_block(filepath)
        domain = classify_domain(basename, dashboard.get('domain'))
        sorry_free = is_sorry_free(filepath, open_sorry_files)

        for exp in exps:
            normalized = normalize_experiment(exp, basename, domain, sorry_free)

            # Add dashboard-level metadata if available
            if dashboard.get('id'):
                normalized['dashboard_id'] = dashboard['id']
            if dashboard.get('phase') is not None:
                normalized['phase'] = dashboard['phase']
            # Witness-depth flag (session 612): 'stub' = proved on placeholder
            # witnesses, 'intended' = proved on the real operating artefact.
            # Defaults to 'stub' when absent so legacy nodes read honestly.
            # Session 647: a per-row `witness_level:` in the @experiment YAML
            # (value 'definitional' marks theory-constant identity rows whose
            # bound equals the measurement interval by construction, so their
            # consistency theorems are true by construction) overrides the
            # file-level dashboard value — this lets the dashboard separate
            # definitional identities from empirical validations.
            normalized['witness_level'] = exp.get('witness_level') or \
                dashboard.get('witness_level', 'stub')

            # Repo-relative path (e.g. PhysProof/Validation/ParticlePhysics/BellTest.lean)
            # so the dashboard can deep-link each experiment into the Lean source
            # viewer via openLeanFile(). `source_file` stays the basename for display.
            normalized['source_path'] = os.path.relpath(filepath, PROJECT_DIR).replace(os.sep, '/')

            experiments.append(normalized)
            domain_counts[domain] += 1
            file_exp_counts[basename] += 1

            if normalized.get('pass') is True:
                pass_count += 1
            elif normalized.get('pass') is False:
                fail_count += 1

            if normalized.get('sorry_free'):
                sorry_free_exp_count += 1
            if normalized.get('doi'):
                with_doi_count += 1
            lab = (normalized.get('lab') or '').strip()
            if lab:
                lab_counts[lab] += 1
            yr = normalized.get('year')
            if isinstance(yr, int) and yr > 0:
                year_counts[yr] += 1
            ph = normalized.get('phase')
            if ph is not None:
                phase_counts[str(ph)] += 1

    # Derived rollups
    years_seen = sorted(year_counts.keys()) if year_counts else []
    year_min = years_seen[0] if years_seen else None
    year_max = years_seen[-1] if years_seen else None
    decade_counts = defaultdict(int)
    for y, n in year_counts.items():
        decade_counts[(y // 10) * 10] += n

    top_labs = sorted(lab_counts.items(), key=lambda kv: (-kv[1], kv[0]))[:5]
    top_files = sorted(file_exp_counts.items(),
                       key=lambda kv: (-kv[1], kv[0]))[:5]

    total_exp = len(experiments)
    pass_rate = (pass_count / total_exp) if total_exp else 0.0
    sorry_free_rate = (sorry_free_exp_count / total_exp) if total_exp else 0.0
    doi_rate = (with_doi_count / total_exp) if total_exp else 0.0
    avg_per_file = (total_exp / file_count) if file_count else 0.0

    # Build the output
    now = datetime.now(timezone.utc).isoformat()

    benchmark = {
        "$schema": "PhysProof Experiment Benchmark v1.0",
        "description": (
            "Formalized experimental physics measurements for proof assistant "
            "validation. Each experiment is encoded as a Lean 4 definition with "
            "full citation metadata (DOI, reference, lab). Extracted from "
            "PhysProof's Validation/ directory."
        ),
        "project": "PhysProof (https://git.sr.ht/~thisness/PhysProof)",
        "generated": now,
        "stats": {
            # Validation omnibus (session 921): the single generated theorem that
            # registers every closed isConsistent theorem in Validation/. Read
            # from data/validation-omnibus.json (scripts/generate-validation-omnibus.py);
            # absent file -> absent key, never a fabricated zero.
            **_omnibus_stats(),
            "total_experiments": total_exp,
            "total_files": file_count,
            "domains": dict(sorted(domain_counts.items())),
            "pass_count": pass_count,
            "fail_count": fail_count,
            "pass_rate": round(pass_rate, 4),
            "sorry_free_files": sum(
                1 for f in lean_files
                if parse_experiment_blocks(f) and is_sorry_free(f, open_sorry_files)
            ),
            "sorry_free_experiments": sorry_free_exp_count,
            "sorry_free_rate": round(sorry_free_rate, 4),
            "with_doi": with_doi_count,
            "doi_rate": round(doi_rate, 4),
            "unique_labs": len(lab_counts),
            "top_labs": [{"lab": k, "count": v} for k, v in top_labs],
            "top_files": [{"file": k, "count": v} for k, v in top_files],
            "avg_per_file": round(avg_per_file, 2),
            "year_min": year_min,
            "year_max": year_max,
            "year_span": (year_max - year_min) if (year_min and year_max) else 0,
            "decades": dict(sorted(decade_counts.items())),
            "phases": dict(sorted(phase_counts.items())),
        },
        "experiments": experiments,
    }

    return benchmark


# ============================================================
# CLI and output
# ============================================================

def parse_args():
    parser = argparse.ArgumentParser(
        description="Extract experiment benchmark from PhysProof validation files."
    )
    parser.add_argument("--json", action="store_true",
                        help="Print JSON to stdout instead of writing file")
    parser.add_argument("--stats", action="store_true",
                        help="Print summary stats only")
    return parser.parse_args()


def main():
    args = parse_args()
    benchmark = extract_benchmark()
    stats = benchmark['stats']

    if args.stats:
        print(f"Experiments: {stats['total_experiments']} across "
              f"{stats['total_files']} files")
        print(f"Pass: {stats['pass_count']}, Fail: {stats['fail_count']}")
        print(f"Sorry-free files: {stats['sorry_free_files']}/{stats['total_files']}")
        print(f"Domains: {json.dumps(stats['domains'])}")
        return

    if args.json:
        json.dump(benchmark, sys.stdout, indent=2)
        print()
    else:
        # Write to data/experiment-benchmark.json
        data_dir = os.path.join(PROJECT_DIR, 'data')
        os.makedirs(data_dir, exist_ok=True)
        output_path = os.path.join(data_dir, 'experiment-benchmark.json')
        with open(output_path, 'w') as f:
            json.dump(benchmark, f, indent=2)
            f.write('\n')
        size = os.path.getsize(output_path)
        print(f"Wrote {output_path} ({size:,} bytes)", file=sys.stdout)

    # Summary to stderr
    domains_str = ", ".join(f"{k}: {v}" for k, v in sorted(stats['domains'].items()))
    print(
        f"Benchmark: {stats['total_experiments']} experiments, "
        f"{stats['total_files']} files, "
        f"{stats['pass_count']} pass / {stats['fail_count']} fail, "
        f"{stats['sorry_free_files']} sorry-free | {domains_str}",
        file=sys.stderr
    )


if __name__ == '__main__':
    main()
