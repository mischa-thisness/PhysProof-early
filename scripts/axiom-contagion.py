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
CONTAGION_ALLOWLIST = os.path.join(PROJECT_DIR, ".contagion-allowlist.json")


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

        # s853 BUG FIX #2 (found by the gate's first run, one layer under the
        # first). Declaration DETECTION ran over the raw source while only the
        # body CHECK stripped comments — so a sentence inside a module
        # docstring could be read as a declaration. `PhysProof/Linter.lean:92`
        # is the case that surfaced it, and it is the documentation OF the
        # sorryInDef linter:
        #
        #     ## `sorryInDef` ...
        #     Catches `sorry` in definition bodies (`def`, not `theorem`). A
        #     sorry in a def value creates silent axiom contagion: downstream
        #     code inherits an invisible sorry dependency.
        #
        # "def value creates ..." matched as a declaration named `value`, and
        # "sorry dependency" two lines later became its body. Blank comments
        # (position-preserving) BEFORE scanning for declarations.
        content_blanked = re.sub(
            r'/-.*?-/', lambda m: ' ' * len(m.group(0)), content, flags=re.DOTALL)
        content_blanked = re.sub(
            r'--[^\n]*', lambda m: ' ' * len(m.group(0)), content_blanked)

        for m in decl_re.finditer(content_blanked):
            name = m.group(3)
            kind = m.group(2)
            start_pos = m.start()
            line_num = content[:start_pos].count('\n') + 1

            # Find the end of this declaration (next top-level def/theorem/etc.)
            # FIRST, then look for the body inside that window. Search a
            # docstring-blanked copy so that text like `\ntheorem proof is
            # honest` inside a `/-- ... -/` doc comment cannot terminate the
            # body prematurely. Position-preserving via space substitution so
            # indexing into `content` stays valid.
            #
            # s853 BUG FIX (found by the gate's first run). The old order was
            # inverted: `body_start = content.find(':=', start_pos)` searched
            # the WHOLE FILE, so a pattern-matching definition — which has no
            # `:=` of its own —
            #
            #     def verdictByte : TypeCheckResult → UInt8
            #       | .accepted   => 1
            #       | .rejected _ => 0
            #
            # picked up the next `:=` appearing ANYWHERE later in the file and
            # then read a *following* declaration's body as its own. In
            # `Soundness.lean` that window slid into `self_verification_chain`'s
            # `sorry`, so `verdictByte` was reported as a sorry'd def for
            # sessions, `.contagion-db` read "1 sorry'd defs" against
            # PROTOCOLS.md's "0 sorry'd defs source-level", and the statement
            # triage propagated a POISONED verdict onto `self_verification_chain`
            # that decided its rank. Nobody reconciled it because `make
            # contagion` could not fail — the number was in a report, never in
            # a gate. The body now cannot escape the declaration.
            next_decl = re.search(
                r'\n(?:@\[[^\]]*\]\s*)*'
                r'(?:(?:private|protected|public|noncomputable|partial|unsafe)\s+)*'
                r'(?:theorem|lemma|def|abbrev|structure|class|instance|axiom|opaque|section|namespace|end)\s',
                content_blanked[start_pos + 1:]
            )
            body_end = start_pos + 1 + next_decl.start() if next_decl else len(content)

            # The body starts at the first `:=` / `where` INSIDE this
            # declaration; a pattern-matching def has neither, and then the
            # alternatives themselves are the body.
            window = content_blanked[start_pos:body_end]
            rel_assign = window.find(':=')
            if rel_assign == -1:
                rel_assign = window.find('where')
            body_start = start_pos + rel_assign if rel_assign != -1 else start_pos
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
    uses = defaultdict(list)  # sorry_name -> [{user_name, user_file, user_line, user_kind, context}]
    if not sorry_names:
        return uses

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

        content_blanked = re.sub(
            r'/-.*?-/', lambda m: ' ' * len(m.group(0)), content, flags=re.DOTALL)
        content_blanked = re.sub(
            r'--[^\n]*', lambda m: ' ' * len(m.group(0)), content_blanked)

        # Find all declarations and their bodies on comment-blanked source
        matches = list(decl_re.finditer(content_blanked))
        for i, m in enumerate(matches):
            user_name = m.group(3)
            user_kind = m.group(2)
            start_pos = m.start()
            user_line = content[:start_pos].count('\n') + 1

            # Body extends to next declaration
            if i + 1 < len(matches):
                body_clean = content_blanked[start_pos:matches[i + 1].start()]
            else:
                body_clean = content_blanked[start_pos:]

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

# ============================================================
# The gate (session 853)
# ============================================================
#
# `make contagion` could not fail. It was one of six checks the s852
# audit-the-audits run found unguarded in the Makefile with no nonzero-exit
# path in any script they run — reading as gates and incapable of saying no,
# while every close-out counted them as evidence.
#
# This is the one of the six that matters most. CLAUDE.md § Contagion
# Awareness: "A sorry in a definition body is far more dangerous than a sorry
# in a theorem proof. A sorry'd `def` silently poisons every downstream
# declaration that uses its value — no `sorry` token visible at use sites."
# A theorem sorry is honest and tracked; a def sorry is invisible at every
# call site. The gate fires on the second and never on the first.
#
# Two clauses, both green at wiring (0 sorry'd defs source-level since s439):
#   1. any sorry'd def/instance/abbrev not covered by a reason-required
#      entry in `.contagion-allowlist.json`
#   2. any MILESTONE theorem poisoned with severity != 'expected'
#      ('expected' is a milestone whose own body carries the sorry — that is
#      a declared open gap, not silent contagion)
#
# It ships with `--self-test`, which is the whole point: the s852 finding was
# not "these checks are wrong" but "nobody had ever made them fail", so a new
# gate that arrives without a positive control is the seventh instance of the
# problem rather than a fix for the first.


def load_allowlist():
    """Reason-required allowlist. An entry without a non-empty `reason` is
    ignored, so silencing a finding costs a sentence."""
    if not os.path.exists(CONTAGION_ALLOWLIST):
        return {}
    try:
        with open(CONTAGION_ALLOWLIST, encoding='utf-8') as f:
            data = json.load(f)
    except (json.JSONDecodeError, OSError):
        return {}
    out = {}
    for e in data.get('allow', []):
        name = e.get('name')
        reason = (e.get('reason') or '').strip()
        if name and reason:
            out[name] = e
    return out


def gate_findings(sorry_defs, milestone_results, allow):
    """Return the list of gating findings (empty == green)."""
    findings = []
    for sd in sorry_defs:
        if sd['name'] in allow:
            continue
        findings.append({
            'kind': 'sorry-def',
            'name': sd['name'],
            'file': sd.get('file'),
            'line': sd.get('line'),
            'detail': f"sorry'd {sd.get('kind', 'def')} — poisons every downstream "
                      f"use with no sorry token at the use site",
        })
    for m in milestone_results:
        if m['poisoned_by'] and m['severity'] != 'expected':
            culprits = [c for c in m['poisoned_by'] if c not in allow]
            if culprits:
                findings.append({
                    'kind': 'milestone-poisoned',
                    'name': m['milestone'],
                    'file': None,
                    'line': None,
                    'detail': f"poisoned by {', '.join(culprits[:4])} (severity {m['severity']})",
                })
    return findings


def _fixture_corpus(root):
    """Plant the fraud AND the decoys. The decoys are the load-bearing half:
    a gate that fires on a theorem sorry, or on the word `sorry` in prose,
    would be worse than no gate."""
    os.makedirs(root, exist_ok=True)
    # (1) FRAUD: a sorry'd def, used downstream — must be flagged.
    with open(os.path.join(root, 'Fraud.lean'), 'w', encoding='utf-8') as f:
        f.write("namespace Fixture\n\n"
                "def poisonedValue : Nat := sorry\n\n"
                "theorem usesPoison : poisonedValue = poisonedValue := rfl\n\n"
                "end Fixture\n")
    # (2) DECOY: an honest theorem sorry — must NOT be flagged.
    with open(os.path.join(root, 'CleanTheorem.lean'), 'w', encoding='utf-8') as f:
        f.write("namespace Fixture\n\n"
                "theorem honestlyOpen : 1 = 1 := by\n  sorry\n\n"
                "end Fixture\n")
    # (3) DECOY: the word `sorry` in prose only — must NOT be flagged.
    with open(os.path.join(root, 'CleanProse.lean'), 'w', encoding='utf-8') as f:
        f.write("namespace Fixture\n\n"
                "/-- We are sorry to report that this docstring mentions sorry. -/\n"
                "def cleanValue : Nat := 3\n\n"
                "end Fixture\n")
    # (5) DECOY: a module docstring that TALKS about sorry'd defs — must NOT
    #     be flagged. Verbatim shape of the s853 false positive in
    #     PhysProof/Linter.lean:92, which is the documentation of the
    #     sorryInDef linter describing this very contagion class.
    with open(os.path.join(root, 'CleanDocstring.lean'), 'w', encoding='utf-8') as f:
        f.write("/-!\n"
                "## sorryInDef\n"
                "Catches sorry in definition bodies. A sorry in a\n"
                "def value creates silent axiom contagion: downstream code inherits\n"
                "an invisible sorry dependency.\n"
                "-/\n\n"
                "namespace Fixture\n\n"
                "def documented : Nat := 7\n\n"
                "end Fixture\n")
    # (4) DECOY: a PATTERN-MATCHING def (no `:=` of its own) immediately
    #     followed by an honest theorem sorry — must NOT be flagged. This is
    #     the exact shape of the s853 false positive (`verdictByte` in
    #     Soundness.lean): before the fix the scanner walked past the end of
    #     the def, found the next `:=` in the file, and read the theorem's
    #     `sorry` as the def's body.
    with open(os.path.join(root, 'CleanPatternMatch.lean'), 'w', encoding='utf-8') as f:
        f.write("namespace Fixture\n\n"
                "def matchOnly : Bool -> Nat\n"
                "  | true  => 1\n"
                "  | false => 0\n\n"
                "theorem afterTheMatch : matchOnly true = 1 := by\n  sorry\n\n"
                "end Fixture\n")


def _scan(root):
    sorry_defs = find_sorry_definitions(root)
    uses = find_uses(sorry_defs, root)
    _graph, poisoned_by = build_poison_graph(sorry_defs, uses)
    return sorry_defs, check_milestones(poisoned_by, sorry_defs)


def self_test():
    """Two-sided positive control: the gate must FIRE on the planted sorry'd
    def and must STAY SILENT on the honest-theorem-sorry and prose decoys.
    Both directions are asserted; a control that cannot distinguish them is
    the failure mode this whole exercise exists to catch (see hb 574)."""
    import shutil
    fails = []
    tmp = tempfile.mkdtemp(prefix='contagion-selftest-')
    try:
        # arm A — full corpus (fraud + decoys): gate must FIRE
        full = os.path.join(tmp, 'full')
        _fixture_corpus(full)
        defs_a, ms_a = _scan(full)
        find_a = gate_findings(defs_a, ms_a, {})
        if not any(f['name'] == 'poisonedValue' for f in find_a):
            fails.append("POSITIVE CONTROL DID NOT FIRE: planted sorry'd def "
                         "`poisonedValue` was not flagged")

        # arm B — decoys only: gate must STAY SILENT
        clean = os.path.join(tmp, 'clean')
        _fixture_corpus(clean)
        os.remove(os.path.join(clean, 'Fraud.lean'))
        defs_b, ms_b = _scan(clean)
        find_b = gate_findings(defs_b, ms_b, {})
        if find_b:
            fails.append("NEGATIVE CONTROL FIRED: honest theorem-sorry / prose / "
                         "pattern-match decoys were flagged: "
                         f"{[f['name'] for f in find_b]}")
        if any(f['name'] == 'matchOnly' for f in find_a):
            fails.append("s853 REGRESSION: a pattern-matching def followed by a "
                         "theorem sorry was flagged (the verdictByte bug)")
        if any(f['name'] == 'value' for f in find_a):
            fails.append("s853 REGRESSION: prose inside a module docstring was "
                         "read as a declaration (the Linter.lean:92 bug)")

        # the two arms must DIFFER — a gate that returns the same verdict for
        # both is indistinguishable from one that never ran (hb 574)
        if bool(find_a) == bool(find_b):
            fails.append("ARMS DID NOT SEPARATE: fraud and clean corpora "
                         "produced the same verdict")

        # arm C — the allowlist must actually silence, and only with a reason
        find_c = gate_findings(defs_a, ms_a, {'poisonedValue': {'reason': 'fixture'}})
        if find_c:
            fails.append("ALLOWLIST DID NOT SILENCE a reason-carrying entry")
        if bool(find_a) == bool(find_c):
            fails.append("ALLOWLIST MADE NO DIFFERENCE")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    if fails:
        print("contagion self-test FAILED:")
        for f in fails:
            print(f"  \u2717 {f}")
        return 1
    print("contagion self-test PASSED (7 assertions: 1 positive control, "
          "1 negative control, 2 s853-regression pins, 2 separation checks, "
          "1 allowlist check)")
    return 0


def main():
    parser = argparse.ArgumentParser(description='Detect axiom contagion from sorry\'d definitions')
    parser.add_argument('--summary', action='store_true', help='One-line summary')
    parser.add_argument('--json', action='store_true', help='Machine-readable output')
    parser.add_argument('--gate', action='store_true',
                        help='Exit 1 on a non-allowlisted sorry\'d def or a poisoned milestone')
    parser.add_argument('--self-test', action='store_true',
                        help='Two-sided positive control on the gate (planted fraud + decoys)')
    parser.add_argument('--root', default=None,
                        help='Scan this directory instead of PhysProof/ (self-test / fixtures)')
    args = parser.parse_args()

    if args.self_test:
        return self_test()

    scan_root = args.root or LEAN_DIR
    sorry_defs = find_sorry_definitions(scan_root)
    uses = find_uses(sorry_defs, scan_root)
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
    # truncated file). Never clobber the real DB from a fixture scan.
    if args.root is None:
        atomic_write_json(CONTAGION_DB, result)

    if args.gate:
        allow = load_allowlist()
        findings = gate_findings(sorry_defs, milestone_results, allow)
        if not findings:
            print(f"contagion-gate: clean ({len(sorry_defs)} sorry'd defs, "
                  f"{len(allow)} allowlisted)")
            return 0
        print("contagion-gate: FAILED")
        for f in findings:
            loc = f" ({f['file']}:{f['line']})" if f['file'] else ""
            print(f"  \u2717 [{f['kind']}] {f['name']}{loc}")
            print(f"      {f['detail']}")
        print("\n  A sorry'd DEFINITION is invisible at every use site — that is why")
        print("  this gates and a theorem sorry does not. Fix the def, or add a")
        print("  reason-carrying entry to .contagion-allowlist.json.")
        return 1

    if args.json:
        json.dump(result, sys.stdout, indent=2)
        return 0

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
        return 0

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
    return 0


if __name__ == '__main__':
    sys.exit(main() or 0)
