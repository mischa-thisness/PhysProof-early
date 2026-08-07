#!/usr/bin/env python3
"""
axiom-contagion.py — Detect sorry'd definitions used as values downstream.

A sorry in a THEOREM proof is honest: it marks an unproved claim.
A sorry in a DEFINITION body is dangerous: downstream code that depends
on the *value* (not just the type) inherits a silent axiom.

This script:
  1. Finds all sorry'd definitions (def, instance, structure fields)
  2. Traces which other declarations USE these definitions as values (with cycle detection)
  3. Builds a "poison graph" showing contagion chains
  4. Flags milestone theorems that are transitively poisoned
  5. Warns on circular contagion chains (up to 5 reported)
  6. Outputs .contagion-db (JSON) for the session briefing
  7. Reads .kernel-sorry-db (if present) to surface the full collectAxioms
     transitive closure count alongside source-level contagion

Usage:
  python3 scripts/axiom-contagion.py               # full report
  python3 scripts/axiom-contagion.py --summary      # one-line summary
  python3 scripts/axiom-contagion.py --json          # machine-readable
"""

import json
import os
import re
import sys
import argparse
import glob
import tempfile
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
SORRY_DB = os.path.join(PROJECT_DIR, ".sorry-db")
CONTAGION_DB = os.path.join(PROJECT_DIR, ".contagion-db")
KERNEL_SORRY_DB = os.path.join(PROJECT_DIR, ".kernel-sorry-db")


def atomic_write_json(path, obj):
    """Atomic JSON write (tmp + os.replace). The briefing composer and the
    loop's target ranking read this file while daemons run concurrently —
    a mid-write interrupt must not leave truncated JSON. Same pattern as
    detect-vacuous.py's save_sorry_db."""
    with tempfile.NamedTemporaryFile('w', dir=os.path.dirname(path) or '.',
                                     suffix=os.path.basename(path) + '.tmp',
                                     delete=False) as tmp:
        json.dump(obj, tmp, indent=2)
        tmp_path = tmp.name
    os.replace(tmp_path, path)

# Milestone theorems we track contagion to
MILESTONES = [
    "yang_mills_existence_and_mass_gap",
    "free_scalar_has_mass_gap",
    # s797 (prop-2026-08-02-004): spectral_theorem deleted (superseded by the
    # proved spectral_theoremB, SpectralUniqueness.lean s781) — track the
    # successor.
    "spectral_theoremB",
    "stones_theorem",
    "it_from_bit",
    "lattice_to_wightman",
    "ym_wightman_from_os",
    "spectral_gap_hierarchy",
]

# ============================================================
# Step 1: Find sorry'd definitions
# ============================================================

def find_sorry_definitions(lean_dir):
    """Find all sorry'd def/instance/noncomputable def declarations."""
    sorry_defs = []  # list of {name, file, line, kind, context}

    # Match def/instance/structure that contain sorry in their body
    # We look for: `def NAME ... := by?\n  sorry` or `:= sorry`
    decl_re = re.compile(
        r'^\s*(?:private\s+|protected\s+)?(noncomputable\s+)?(def|instance|abbrev)\s+'
        r'([^\s:({]+)',
        re.MULTILINE
    )

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
                lines = content.split('\n')
        except OSError:
            continue

        for m in decl_re.finditer(content):
            name = m.group(3)
            kind = m.group(2)
            start_pos = m.start()
            line_num = content[:start_pos].count('\n') + 1

            # Extract the body (from := to next top-level declaration or blank line)
            body_start = content.find(':=', start_pos)
            if body_start == -1:
                body_start = content.find('where', start_pos)
            if body_start == -1:
                continue

            # Find the end of this declaration (next top-level def/theorem/etc.).
            # Search a docstring-blanked copy of the content so that text like
            # `\ntheorem proof is honest` inside a `/-- ... -/` doc comment
            # cannot terminate the body prematurely. Position-preserving via
            # space substitution so body_start indexing stays valid.
            content_blanked = re.sub(
                r'/-.*?-/',
                lambda m: ' ' * len(m.group(0)),
                content,
                flags=re.DOTALL,
            )
            next_decl = re.search(
                r'\n(?:@\[[^\]]*\]\s*)*'
                r'(?:(?:private|protected|public|noncomputable|partial|unsafe)\s+)*'
                r'(?:theorem|lemma|def|abbrev|structure|class|instance|axiom|opaque|section|namespace|end)\s',
                content_blanked[body_start + 2:]
            )
            body_end = body_start + 2 + next_decl.start() if next_decl else len(content)
            body = content[body_start:body_end]

            # Check if body contains sorry (outside comments AND outside string literals).
            # Strip block comments, line comments, and string literals — `sorry` inside
            # strings (e.g. `m!"... \`sorry\`. ..."` error messages in Linter.lean) is
            # error-message text, not a sorry term. Word-boundary match prevents
            # false-positives on identifiers like `sorryStepCount` or enum values like
            # `.sorryD` whose names contain the substring `sorry`.
            body_clean = re.sub(r'/-.*?-/', '', body, flags=re.DOTALL)
            body_clean = re.sub(r'--.*$', '', body_clean, flags=re.MULTILINE)
            # Strip string literals (covers "...", m!"...", s!"...", r"...").
            # Use DOTALL so backslash-newline continuations and embedded \n
            # inside the string are matched (Lean error messages routinely span
            # multiple source lines via "\" continuation).
            body_clean = re.sub(r'[a-zA-Z]?!?"(?:[^"\\]|\\.)*"', '', body_clean, flags=re.DOTALL)
            if re.search(r'\bsorry\b', body_clean):
                # Extract the type signature
                sig_end = body_start
                sig = content[start_pos:sig_end].strip()

                sorry_defs.append({
                    'name': name,
                    'file': rel,
                    'line': line_num,
                    'kind': kind,
                    'signature': sig[:200],  # truncate long sigs
                })

    return sorry_defs


# ============================================================
# Step 2: Find uses of sorry'd definitions in other declarations
# ============================================================

def find_uses(sorry_defs, lean_dir):
    """For each sorry'd def, find declarations that reference it."""
    # Build set of sorry'd names
    sorry_names = {d['name'] for d in sorry_defs}

    # For each lean file, find references to sorry'd names
    uses = defaultdict(list)  # sorry_name -> [{user_name, user_file, user_line, user_kind, context}]

    decl_re = re.compile(
        r'^\s*(noncomputable\s+)?(theorem|lemma|def|instance|structure|class|abbrev)\s+'
        r'([^\s:({]+)',
        re.MULTILINE
    )

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        # Find all declarations and their bodies
        matches = list(decl_re.finditer(content))
        for i, m in enumerate(matches):
            user_name = m.group(3)
            user_kind = m.group(2)
            start_pos = m.start()
            user_line = content[:start_pos].count('\n') + 1

            # Body extends to next declaration
            if i + 1 < len(matches):
                body = content[start_pos:matches[i + 1].start()]
            else:
                body = content[start_pos:]

            # Strip comments from body
            body_clean = re.sub(r'/-.*?-/', '', body, flags=re.DOTALL)
            body_clean = re.sub(r'--.*$', '', body_clean, flags=re.MULTILINE)

            # Check which sorry'd names appear in this body
            for sname in sorry_names:
                if sname == user_name:
                    continue  # self-reference
                # Word boundary check to avoid substring matches
                if re.search(r'\b' + re.escape(sname) + r'\b', body_clean):
                    uses[sname].append({
                        'user_name': user_name,
                        'user_file': rel,
                        'user_line': user_line,
                        'user_kind': user_kind,
                    })

    return uses


# ============================================================
# Step 3: Build poison graph and compute transitive closure
# ============================================================

def build_poison_graph(sorry_defs, uses):
    """Build directed graph: sorry'd def -> users -> users' users -> ..."""

    # Direct edges: sorry_def_name -> set of user names
    graph = defaultdict(set)
    all_names = set()
    for sd in sorry_defs:
        all_names.add(sd['name'])
    for sname, user_list in uses.items():
        for u in user_list:
            graph[sname].add(u['user_name'])
            all_names.add(u['user_name'])

    # Transitive closure via BFS (with cycle detection)
    poisoned_by = defaultdict(set)  # declaration -> set of sorry'd defs that poison it
    cycles_detected = []
    for sd in sorry_defs:
        # BFS from this sorry'd def
        visited = set()
        queue = [sd['name']]
        while queue:
            current = queue.pop(0)
            if current in visited:
                # Cycle detected — skip to prevent infinite traversal
                if current != sd['name']:
                    cycles_detected.append((sd['name'], current))
                continue
            visited.add(current)
            for neighbor in graph.get(current, set()):
                if neighbor not in visited:
                    poisoned_by[neighbor].add(sd['name'])
                    queue.append(neighbor)

    if cycles_detected:
        print(f"  WARNING: {len(cycles_detected)} circular dependency(ies) detected in contagion graph:",
              file=sys.stderr)
        for src, node in cycles_detected[:5]:
            print(f"    {src} -> ... -> {node} (cycle)", file=sys.stderr)

    return graph, poisoned_by


# ============================================================
# Step 4: Check milestone theorems
# ============================================================

def check_milestones(poisoned_by, sorry_defs):
    """Check which milestone theorems are poisoned by sorry'd definitions."""
    sorry_names = {d['name'] for d in sorry_defs}
    results = []
    for ms in MILESTONES:
        poisons = poisoned_by.get(ms, set())
        if poisons:
            results.append({
                'milestone': ms,
                'poisoned_by': sorted(poisons),
                'severity': 'critical' if len(poisons) > 2 else 'high',
            })
        elif ms in sorry_names:
            results.append({
                'milestone': ms,
                'poisoned_by': ['(self — sorry in own body)'],
                'severity': 'expected',
            })
        else:
            results.append({
                'milestone': ms,
                'poisoned_by': [],
                'severity': 'clean',
            })
    return results


# ============================================================
# Step 5: Classify contagion severity
# ============================================================

def classify_chains(sorry_defs, uses, poisoned_by):
    """Classify each sorry'd def by its contagion severity."""
    chains = []
    for sd in sorry_defs:
        direct_users = uses.get(sd['name'], [])
        # Count total downstream poisoned declarations
        downstream_count = sum(
            1 for decl, poisons in poisoned_by.items()
            if sd['name'] in poisons
        )

        severity = 'low'
        if downstream_count > 10:
            severity = 'critical'
        elif downstream_count > 5:
            severity = 'high'
        elif downstream_count > 0:
            severity = 'medium'

        chains.append({
            'name': sd['name'],
            'file': sd['file'],
            'line': sd['line'],
            'kind': sd['kind'],
            'direct_users': len(direct_users),
            'downstream_poisoned': downstream_count,
            'severity': severity,
            'direct_user_names': [u['user_name'] for u in direct_users[:10]],
        })

    chains.sort(key=lambda c: c['downstream_poisoned'], reverse=True)
    return chains


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(description='Detect axiom contagion from sorry\'d definitions')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='Machine-readable output')
    args = parser.parse_args()

    sorry_defs = find_sorry_definitions(LEAN_DIR)
    uses = find_uses(sorry_defs, LEAN_DIR)
    graph, poisoned_by = build_poison_graph(sorry_defs, uses)
    milestone_results = check_milestones(poisoned_by, sorry_defs)
    chains = classify_chains(sorry_defs, uses, poisoned_by)

    # Count severities
    sev_counts = defaultdict(int)
    for c in chains:
        sev_counts[c['severity']] += 1

    total_poisoned = len({d for poisons in poisoned_by.values() for d in poisons})
    total_downstream = len(poisoned_by)

    result = {
        'generated': __import__('datetime').datetime.now().isoformat(),
        'stats': {
            'sorry_definitions': len(sorry_defs),
            'total_downstream_poisoned': total_downstream,
            'critical': sev_counts.get('critical', 0),
            'high': sev_counts.get('high', 0),
            'medium': sev_counts.get('medium', 0),
            'low': sev_counts.get('low', 0),
        },
        'chains': chains,
        'milestones': milestone_results,
    }

    # Write .contagion-db (atomically — concurrent readers must never see a
    # truncated file)
    atomic_write_json(CONTAGION_DB, result)

    if args.json:
        json.dump(result, sys.stdout, indent=2)
        return

    # Read kernel-sorry-db for transitive closure count
    kernel_poisoned = 0
    if os.path.exists(KERNEL_SORRY_DB):
        try:
            with open(KERNEL_SORRY_DB) as f:
                kernel_data = json.load(f)
            kernel_poisoned = len(kernel_data.get('poisoned_full', []))
        except (json.JSONDecodeError, OSError):
            pass

    if args.summary:
        ms_poisoned = sum(1 for m in milestone_results if m['poisoned_by'] and m['severity'] != 'expected')
        kernel_part = f", {kernel_poisoned} kernel-poisoned" if kernel_poisoned else ""
        print(f"Contagion: {len(sorry_defs)} sorry'd defs, "
              f"{total_downstream} downstream poisoned{kernel_part}, "
              f"{sev_counts.get('critical', 0)} critical, "
              f"{sev_counts.get('high', 0)} high | "
              f"{ms_poisoned}/{len(MILESTONES)} milestones affected")
        return

    # Full report
    print(f"{'=' * 60}")
    print(f"  Axiom Contagion Report")
    print(f"  {len(sorry_defs)} sorry'd definitions, {total_downstream} downstream poisoned")
    if kernel_poisoned:
        print(f"  Kernel transitive closure: {kernel_poisoned} declarations depend on sorryAx")
    print(f"{'=' * 60}\n")

    if chains:
        # Show chains with users
        print("Sorry'd definitions by downstream impact:\n")
        for c in chains:
            if c['downstream_poisoned'] == 0 and c['direct_users'] == 0:
                continue  # skip isolated sorry'd defs
            sev_marker = {'critical': '!!!', 'high': '!!', 'medium': '!', 'low': ''}
            marker = sev_marker.get(c['severity'], '')
            print(f"  {marker} {c['name']} ({c['file']}:{c['line']})")
            print(f"     Kind: {c['kind']} | Direct users: {c['direct_users']} | "
                  f"Downstream: {c['downstream_poisoned']} | Severity: {c['severity']}")
            if c['direct_user_names']:
                print(f"     Used by: {', '.join(c['direct_user_names'][:5])}"
                      f"{'...' if len(c['direct_user_names']) > 5 else ''}")
            print()

    print("\nMilestone theorem status:\n")
    for m in milestone_results:
        status = 'CLEAN' if not m['poisoned_by'] else (
            'EXPECTED (self-sorry)' if m['severity'] == 'expected' else
            f"POISONED by {', '.join(m['poisoned_by'][:3])}"
        )
        marker = '  ' if m['severity'] in ('clean', 'expected') else '>>'
        print(f"  {marker} {m['milestone']}: {status}")

    print()


if __name__ == '__main__':
    main()
