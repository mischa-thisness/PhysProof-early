#!/usr/bin/env python3
"""
sorry-doc-audit.py — Audit sorry documentation completeness and noncomputable creep.

Two checks in one:

1. SORRY DOCUMENTATION: Every sorry should have a SORRY STATUS block with:
   - SORRY STATUS: (required)
   - DIFFICULTY: (required)
   - STRATEGY: (recommended)
   - REFERENCE: (recommended)
   Sorrys without documentation slow down future sessions.

2. NONCOMPUTABLE CREEP: ItFromBit files MUST be computable (the whole point).
   Analysis/QFT files are expected to be noncomputable. This checks boundaries.

Usage:
  python3 scripts/sorry-doc-audit.py               # full report
  python3 scripts/sorry-doc-audit.py --summary      # one-line summary
  python3 scripts/sorry-doc-audit.py --json          # machine-readable
"""

import json
import os
import re
import sys
import argparse
import glob
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")

sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
# strip_comments_and_strings (not strip_block_comments): also blanks `--` line
# comments AND string literals, so a `sorry`/`admit` token inside a string
# literal or display label is not mis-counted as an undocumented sorry — the
# divergence audit 2026-06-16 #13 flagged between this scanner and the
# string-aware sorry-scan.sh. Both are length-preserving, so line numbers hold.
from _lean_comments import strip_comments_and_strings as strip_block_comments  # noqa: E402

# ItFromBit files MUST be computable
COMPUTABLE_REQUIRED = [
    'Foundations/ItFromBit/',
]

# These files are expected to be noncomputable
NONCOMPUTABLE_EXPECTED = [
    'Analysis/',
    'Physics/',
    'Geometry/',
    'Targets/',
]


# ============================================================
# Sorry documentation audit
# ============================================================

REQUIRED_FIELDS = ['SORRY STATUS']
RECOMMENDED_FIELDS = ['DIFFICULTY', 'STRATEGY', 'REFERENCE']

def audit_sorry_docs(lean_dir):
    """Check sorry documentation completeness.

    Sorrys carrying a `HONEST_OPEN_GAP` marker comment within ±20 lines are
    counted as `permanent_admission` and exempted from the SORRY STATUS field
    requirement: paper-§8 admissions document themselves via full-paragraph
    docstrings + an inline DO-NOT-DISCHARGE marker, not via the structured
    block. See heartbeat 90 + session 308 single-source-of-truth note.
    """
    findings = []
    stats = {
        'total_sorrys': 0,
        'documented': 0,
        'fully_documented': 0,
        'undocumented': 0,
        'partial': 0,
        'permanent_admission': 0,
        # s854: the project's WRITTEN standard (CLAUDE.md § Sorry
        # Documentation) is "Add a brief `-- NOTE:` comment with the sorry".
        # The field this scanner ENFORCES is `-- SORRY STATUS:`. Those are
        # different conventions and they have drifted apart: counted
        # separately so the drift is visible instead of showing up as a
        # coverage number that means neither thing.
        'note_style': 0,
    }

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        # Find all sorry occurrences (outside comments — simplified check).
        # strip_block_comments is nested-aware AND shape-preserving (stripped
        # content becomes same-shape whitespace, newlines kept), so clean-line
        # index i+1 IS the original line number — no fragile re-matching of
        # textually-identical bare `sorry` lines back into the original file
        # (that loop mapped every duplicate to the FIRST occurrence).
        clean = strip_block_comments(content)
        clean_lines = clean.split('\n')
        # Documentation lives IN comments (`-- HONEST_OPEN_GAP`, `-- STATUS:`,
        # docstrings), which strip_comments_and_strings blanks — so context
        # searches must run on the ORIGINAL lines (shape-preserving strip:
        # indices align). Searching clean_lines made every sorry read as
        # undocumented and zeroed the permanent-admission bucket (s722 catch).
        orig_lines = content.split('\n')

        for i, line in enumerate(clean_lines):
            # Skip line comments
            code_part = line.split('--')[0] if '--' in line else line
            # `admit` macro-expands to sorry (sorryAx) in this toolchain, so it is
            # an (undocumented) sorry — count it too, keeping this scanner's notion
            # of "a sorry" identical to sorry-scan.sh. (audit 2026-06-16, #8)
            if 'sorry' not in code_part and 'admit' not in code_part:
                continue

            # Check for sorry/admit keyword (not inside a string or name)
            if not re.search(r'\b(?:sorry|admit)\b', code_part):
                continue

            stats['total_sorrys'] += 1
            line_num = i + 1  # shape-preserving strip: indices align

            # Look for SORRY STATUS comment within 15 lines after sorry.
            # Indices come from clean_lines; the TEXT comes from orig_lines
            # (same shape) because the documentation IS comments.
            context_start = max(0, i - 2)
            context_end = min(len(orig_lines), i + 16)
            context = '\n'.join(orig_lines[context_start:context_end])

            # Permanent-admission exemption: HONEST_OPEN_GAP markers are
            # the project-policy idiom for paper-§8 sorrys (HonestGaps.lean
            # + any future permanent admissions). They document themselves
            # via the docstring + DO NOT DISCHARGE marker, not via the
            # structured SORRY STATUS block. Count separately and skip the
            # field check.
            permanent_context_start = max(0, i - 20)
            permanent_context_end = min(len(orig_lines), i + 20)
            permanent_context = '\n'.join(orig_lines[permanent_context_start:permanent_context_end])
            if re.search(r'HONEST_OPEN_GAP', permanent_context):
                stats['permanent_admission'] += 1
                stats['documented'] += 1
                continue

            has_required = all(
                re.search(rf'--\s*{field}:', context, re.IGNORECASE)
                for field in REQUIRED_FIELDS
            )
            has_recommended = [
                field for field in RECOMMENDED_FIELDS
                if re.search(rf'--\s*{field}:', context, re.IGNORECASE)
            ]

            # `NOTE\b[^:\n]*:` not `NOTE:` — the live convention writes
            # `-- NOTE (s840): ...` with a session parenthetical before the
            # colon, and the narrow pattern missed exactly one of seven on
            # its first run (Connection.lean:1617). Checked against source
            # rather than believed.
            has_note = bool(re.search(r'--\s*NOTE\b[^:\n]*:', context, re.IGNORECASE))
            if has_note:
                stats['note_style'] += 1

            if has_required and len(has_recommended) >= 2:
                stats['fully_documented'] += 1
                stats['documented'] += 1
            elif has_required:
                stats['partial'] += 1
                stats['documented'] += 1
                missing = [f for f in RECOMMENDED_FIELDS if f not in has_recommended]
                findings.append({
                    'type': 'partial_sorry_doc',
                    'severity': 'low',
                    'file': rel,
                    'line': line_num,
                    'missing': missing,
                })
            else:
                stats['undocumented'] += 1
                findings.append({
                    'type': 'undocumented_sorry',
                    'severity': 'medium',
                    'file': rel,
                    'line': line_num,
                })

            # GATE bucket (s856, prop-2026-08-19-004): a sorry is
            # gate-compliant iff it is exempt (handled above), carries the
            # structured SORRY STATUS block, OR carries the `-- NOTE:`
            # standard CLAUDE.md § Core Principles actually prescribes.
            # The decision that NOTE is the enforced standard (and SORRY
            # STATUS a historical alternative that still counts) was taken
            # in resolving prop-2026-08-19-004; before that decision this
            # scanner correctly refused to gate (s854 counter-rule).
            if not has_required and not has_note:
                stats['bare'] = stats.get('bare', 0) + 1
                findings.append({
                    'type': 'bare_sorry',
                    'severity': 'high',
                    'file': rel,
                    'line': line_num,
                })

    stats.setdefault('bare', 0)
    return findings, stats


# ============================================================
# Noncomputable creep audit
# ============================================================

def audit_noncomputable(lean_dir):
    """Check for noncomputable creep in files that should be computable."""
    findings = []
    stats = {
        'computable_files_checked': 0,
        'computable_violations': 0,
    }

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, os.path.join(PROJECT_DIR, 'PhysProof'))

        # Check if this file is in a computable-required directory
        is_computable_required = any(rel.startswith(prefix) for prefix in COMPUTABLE_REQUIRED)
        if not is_computable_required:
            continue

        stats['computable_files_checked'] += 1

        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
                lines = content.split('\n')
        except OSError:
            continue

        for i, line in enumerate(lines):
            stripped = line.strip()
            # Check for noncomputable markers
            if 'noncomputable' in stripped and not stripped.startswith('--'):
                # Check if it's noncomputable section or noncomputable def
                if 'noncomputable section' in stripped:
                    findings.append({
                        'type': 'noncomputable_section_in_computable',
                        'severity': 'critical',
                        'file': os.path.relpath(filepath, PROJECT_DIR),
                        'line': i + 1,
                        'message': f'noncomputable section in computable-required file',
                    })
                    stats['computable_violations'] += 1
                elif re.match(r'\s*noncomputable\s+(def|instance|abbrev)', stripped):
                    findings.append({
                        'type': 'noncomputable_def_in_computable',
                        'severity': 'high',
                        'file': os.path.relpath(filepath, PROJECT_DIR),
                        'line': i + 1,
                        'message': f'noncomputable declaration in computable-required file',
                    })
                    stats['computable_violations'] += 1

    return findings, stats


# ============================================================
# Main
# ============================================================

def _self_test() -> int:
    """Pin the two conventions and the exempt/documented split.

    s854: this scanner's headline said "26/33 sorrys documented (79%)" while
    ZERO sorrys carried the field it enforces — the numerator was the EXEMPT
    bucket. And the first fix here counted 6 of 7 `-- NOTE:` because the live
    convention writes `-- NOTE (s840):` with a parenthetical before the colon.
    Both shapes are pinned below so neither can come back silently."""
    import shutil
    import tempfile
    fails = []
    tmp = tempfile.mkdtemp(prefix='sorry-doc-selftest-')
    try:
        root = os.path.join(tmp, 'src')
        os.makedirs(root)
        # One case per FILE. The permanent-admission check scans +-20 lines
        # around each sorry, so a single HONEST_OPEN_GAP marker in a shared
        # file marks every sorry in it exempt — which is exactly what the
        # first version of this fixture did, reporting 5 exempt of 5. The
        # window's reach is real behaviour; the fixture must not trip it.
        cases = {
            'PlainNote.lean':
                "theorem plainNote : True := by\n  sorry\n"
                "  -- NOTE: a bare NOTE, the CLAUDE.md standard\n",
            'ParenNote.lean':
                "theorem parenNote : True := by\n  sorry\n"
                "  -- NOTE (s840): a NOTE with a session parenthetical\n",
            'StatusField.lean':
                "theorem statusField : True := by\n  sorry\n"
                "  -- SORRY STATUS: open\n  -- DIFFICULTY: hard\n"
                "  -- STRATEGY: none\n",
            'Bare.lean':
                "theorem bare : True := by\n  sorry\n",
            'Exempt.lean':
                "theorem exempt : True := by\n  sorry\n"
                "  -- HONEST_OPEN_GAP: paper admission\n",
        }
        for name, body in cases.items():
            with open(os.path.join(root, name), 'w', encoding='utf-8') as f:
                f.write(body)
        _f, st = audit_sorry_docs(root)
        # SUBJECT EXISTS. Every pin below is a count, and a scanner that
        # walked an empty tree satisfies any pin whose expectation happens
        # to be zero. Assert the denominator first (s851b house rule:
        # subject-exists / axis-varied / negation-took).
        if st['total_sorrys'] != 5:
            fails.append(f"SUBJECT DID NOT EXIST: fixture has 5 sorrys, "
                         f"scanner saw {st['total_sorrys']}")
        if st.get('note_style', 0) != 2:
            fails.append(f"NOTE convention: expected 2 (bare + parenthetical), "
                         f"got {st.get('note_style', 0)} — the s854 narrow-pattern bug")
        if st['fully_documented'] != 1:
            fails.append(f"SORRY STATUS convention: expected 1, got {st['fully_documented']}")
        if st.get('permanent_admission', 0) != 1:
            fails.append(f"exempt: expected 1, got {st.get('permanent_admission', 0)}")
        if st['undocumented'] != 3:
            fails.append(f"undocumented: expected 3 (two NOTE-only + one bare), "
                         f"got {st['undocumented']}")
        # the exempt bucket must NOT be the documented numerator
        non_ex = st['total_sorrys'] - st.get('permanent_admission', 0)
        real = st['fully_documented'] + st['partial']
        if real >= non_ex:
            fails.append("coverage numerator still absorbs the exempt bucket (s854)")
        # NEGATION TOOK. Strip every documentation comment and the verdict
        # must MOVE. Five exact-count pins on ONE corpus cannot distinguish
        # a working classifier from one that is reading something else and
        # coincidentally agreeing; a second arm can (hb 574 / pexp-852-01).
        bare_root = os.path.join(tmp, 'bare')
        os.makedirs(bare_root)
        for name, body in cases.items():
            stripped = "\n".join(ln for ln in body.splitlines()
                                  if not ln.strip().startswith('--')) + "\n"
            with open(os.path.join(bare_root, name), 'w', encoding='utf-8') as f:
                f.write(stripped)
        _f2, st2 = audit_sorry_docs(bare_root)
        if st2['total_sorrys'] != st['total_sorrys']:
            fails.append("ARMS NOT COMPARABLE: stripping comments changed the "
                         f"sorry count ({st['total_sorrys']} -> "
                         f"{st2['total_sorrys']})")
        if st2['undocumented'] == st['undocumented']:
            fails.append("ARMS DID NOT SEPARATE: removing every documentation "
                         "comment left undocumented at "
                         f"{st['undocumented']}")
        # GATE arms (s856): with Bare.lean present the gate bucket must be
        # nonempty; on the corpus WITHOUT Bare.lean it must be empty — a
        # NOTE-only sorry is gate-compliant even though the legacy
        # `undocumented` counter counts it.
        if st.get('bare', 0) != 1:
            fails.append(f"GATE bucket: expected exactly 1 bare sorry "
                         f"(Bare.lean), got {st.get('bare', 0)}")
        import os as _os
        _os.remove(_os.path.join(root, 'Bare.lean'))
        _f3, st3 = audit_sorry_docs(root)
        if st3.get('bare', 0) != 0:
            fails.append(f"GATE NEGATIVE ARM: with Bare.lean removed the "
                         f"bare bucket should be 0, got {st3.get('bare', 0)} "
                         f"— a NOTE-only sorry is being gated")
        if st3['total_sorrys'] != 4:
            fails.append("GATE NEGATIVE ARM lost its subject: expected 4 "
                         f"sorrys after removing Bare.lean, got {st3['total_sorrys']}")
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    if fails:
        print("sorry-doc self-test FAILED:")
        for f_ in fails:
            print(f"  \u2717 {f_}")
        return 1
    print("sorry-doc self-test PASSED (11 assertions: subject-exists, both "
          "documentation conventions, the exempt bucket, the undocumented "
          "count, that exempt is not counted as documented, a two-arm "
          "separation check that the verdict moves when the docs are "
          "stripped, and both gate arms: bare fires, NOTE-only does not)")
    return 0


def main():
    parser = argparse.ArgumentParser(description='Audit sorry docs and noncomputable creep')
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--self-test', action='store_true',
                        help='pin both documentation conventions (s854)')
    parser.add_argument('--gate', action='store_true',
                        help='exit 1 on a BARE sorry: one that is neither '
                             'exempt (HONEST_OPEN_GAP) nor documented by '
                             'either convention (-- NOTE: per CLAUDE.md, or '
                             'the historical SORRY STATUS block). Decided in '
                             'prop-2026-08-19-004 (s856); exit 2 fail-closed '
                             'when the scan sees zero sorrys.')
    args = parser.parse_args()

    if args.self_test:
        sys.exit(_self_test())

    doc_findings, doc_stats = audit_sorry_docs(LEAN_DIR)

    if args.gate:
        if doc_stats['total_sorrys'] == 0:
            print('sorry-docs GATE: FAIL-CLOSED — the scan saw zero sorrys, '
                  'which means the scanner is broken, not that the tree is '
                  'clean (33 sorry tokens are permanent fixtures).')
            sys.exit(2)
        bare = [f for f in doc_findings if f['type'] == 'bare_sorry']
        if bare:
            print(f'sorry-docs GATE: RED — {len(bare)} bare sorry(s): '
                  'no -- NOTE:, no SORRY STATUS block, no HONEST_OPEN_GAP '
                  'exemption. Document each with a -- NOTE: comment '
                  '(CLAUDE.md § Core Principles #4).')
            for f_ in bare:
                print(f"  {f_['file']}:{f_['line']}")
            sys.exit(1)
        print(f"sorry-docs GATE: green — {doc_stats['total_sorrys']} sorrys, "
              f"{doc_stats.get('permanent_admission', 0)} exempt, "
              f"{doc_stats['note_style']} NOTE-documented, "
              f"{doc_stats['fully_documented'] + doc_stats['partial']} "
              f"STATUS-documented, 0 bare.")
        sys.exit(0)
    nc_findings, nc_stats = audit_noncomputable(LEAN_DIR)

    all_findings = doc_findings + nc_findings

    result = {
        'sorry_documentation': doc_stats,
        'noncomputable_creep': nc_stats,
        'total_findings': len(all_findings),
        'findings': all_findings,
    }

    if args.json:
        json.dump(result, sys.stdout, indent=2)
        return

    # s854 reconciliation. The old summary printed
    #   "Docs: 26/33 sorrys documented (79%), 7 missing"
    # and that numerator was `documented`, which is
    #   permanent_admission (26) + fully_documented (0) + partial (0).
    # So NO sorry in the tree carried the enforced field, and the 79% was the
    # EXEMPT fraction wearing the word "documented". The number a reader
    # wants is coverage over the sorrys that are actually required to carry
    # documentation, which was 0 of 7. Report the parts, not a ratio whose
    # numerator means something else.
    non_exempt = doc_stats['total_sorrys'] - doc_stats.get('permanent_admission', 0)
    real_documented = doc_stats['fully_documented'] + doc_stats['partial']
    real_pct = (real_documented / max(non_exempt, 1)) * 100

    if args.summary:
        nc_status = 'clean' if nc_stats['computable_violations'] == 0 else f"{nc_stats['computable_violations']} violations"
        print(f"Sorry docs: {real_documented}/{non_exempt} non-exempt carry "
              f"`SORRY STATUS` ({real_pct:.0f}%), "
              f"{doc_stats.get('note_style', 0)}/{non_exempt} carry `-- NOTE:` "
              f"(CLAUDE.md's stated standard), "
              f"{doc_stats.get('permanent_admission', 0)} exempt | "
              f"Noncomputable: {nc_status}")
        return

    # Full report
    print(f"{'=' * 60}")
    print(f"  Sorry Documentation & Noncomputable Audit")
    print(f"{'=' * 60}\n")

    print(f"### Sorry Documentation\n")
    print(f"  Total sorrys:       {doc_stats['total_sorrys']}")
    print(f"  Exempt (paper-\u00a78):  {doc_stats.get('permanent_admission', 0)}  "
          f"(self-documenting by design; not a coverage numerator)")
    print(f"  Non-exempt:         {non_exempt}")
    print()
    print(f"  ENFORCED convention  `-- SORRY STATUS:`")
    print(f"    fully documented: {doc_stats['fully_documented']}")
    print(f"    partially doc'd:  {doc_stats['partial']}")
    print(f"    undocumented:     {doc_stats['undocumented']}")
    print(f"    coverage:         {real_pct:.0f}% of non-exempt")
    print()
    print(f"  STATED convention    `-- NOTE:`  (CLAUDE.md \u00a7 Sorry Documentation)")
    note_pct = (doc_stats.get('note_style', 0) / max(non_exempt, 1)) * 100
    print(f"    carry a NOTE:     {doc_stats.get('note_style', 0)}  "
          f"({note_pct:.0f}% of non-exempt)")
    if doc_stats.get('note_style', 0) > real_documented:
        print()
        print(f"  \u26a0 CONVENTION DRIFT: {doc_stats.get('note_style', 0)} sorrys carry the")
        print(f"    standard CLAUDE.md asks for and {real_documented} carry the field this")
        print(f"    scanner enforces. The old summary line reported the EXEMPT")
        print(f"    fraction as \"documented\" and hid both numbers (s854).")

    if doc_stats['undocumented'] > 0:
        print(f"\n  Undocumented sorrys (top 15):\n")
        undoc = [f for f in doc_findings if f['type'] == 'undocumented_sorry']
        for f in undoc[:15]:
            print(f"    {f['file']}:{f['line']}")
        if len(undoc) > 15:
            print(f"    ... and {len(undoc) - 15} more")

    print(f"\n### Noncomputable Creep\n")
    print(f"  Computable-required files checked: {nc_stats['computable_files_checked']}")
    print(f"  Violations:                        {nc_stats['computable_violations']}")

    if nc_findings:
        print(f"\n  Violations:\n")
        for f in nc_findings:
            markers = {'critical': '!!!', 'high': '!!', 'medium': '!', 'low': ''}
            m = markers.get(f.get('severity', ''), '')
            print(f"    {m} {f['file']}:{f['line']} — {f['message']}")

    print()


if __name__ == '__main__':
    main()
