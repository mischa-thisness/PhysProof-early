#!/usr/bin/env python3
"""
signature-registry.py — Track type signature drift across sessions.

The #1 integrity risk: weakening a type signature to make a sorry disappear.
  Before: `theorem spectral_theorem : ∃! E : PVM, ∀ f, T.apply f = ∫ λ dE(λ) f`
  After:  `theorem spectral_theorem : ∃ E, True`

This script:
  1. Extracts type signatures of all theorems/defs from .lean files
  2. Compares against previous session's snapshot (.signature-registry)
  3. Detects WEAKENING patterns:
     - True injection (new sig contains True where old didn't)
     - Condition removal (fewer quantifiers/conditions)
     - Type simplification (complex type → simple type)
     - Status flip (sorry'd → "done" with simpler signature)
  4. Reports diffs for review

Registry keys are `file::name` compounds: the codebase has real cross-file
duplicate declaration names (canonicalTetrahedron_toTriangle ×3 across the
Triangle-family files, instance names, ...), so a bare-name key would let
later files silently clobber earlier entries and mask drift in the shadowed
declaration. A same-name declaration moving files is treated as a move, not
as a removal.

Findings are persisted to `.signature-drift.json` BEFORE the snapshot is
refreshed, so a drift report survives the baseline overwrite (it used to be
visible exactly once in terminal scrollback). Exit code is 1 when critical/
high findings exist in report or --json mode (`make sig-drift` inside `make
integrity` is therefore a real gate); --summary stays informational (exit 0 —
start/end/superend-session call it with their own fallbacks).

Usage:
  python3 scripts/signature-registry.py               # compare + report
  python3 scripts/signature-registry.py --snapshot     # save current state (no compare)
  python3 scripts/signature-registry.py --summary      # one-line summary
  python3 scripts/signature-registry.py --json          # machine-readable
"""

import json
import os
import re
import sys
import argparse
import glob
import hashlib
from collections import defaultdict

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REGISTRY_FILE = os.path.join(PROJECT_DIR, ".signature-registry")
DRIFT_FILE = os.path.join(PROJECT_DIR, ".signature-drift.json")

sys.path.insert(0, os.path.join(PROJECT_DIR, "scripts"))
from _atomic_json import write_json  # noqa: E402

# ============================================================
# Signature extraction
# ============================================================

SIG_STORE_LIMIT = 500


def normalize_sig(sig):
    """Normalize a type signature for comparison.

    Line comments are stripped PER LINE, before whitespace is collapsed. Until
    s911 the two steps ran the other way round: collapsing first turned the
    whole multi-line signature into one line, so `--.*` then deleted every
    binder AND the conclusion after the first inline comment. 1,879 of 10,500
    tracked signatures (18%) were stored cut short that way, and the drift
    gate could not see a weakened conclusion in any of them. Found because the
    Proof Atlas excerpt of `objectivity_geometrically_bounded` ended at
    `(R E : ℝ)`, silently dropping its confinement premise `hBek` (s910)."""
    sig = '\n'.join(re.sub(r'--.*', '', line) for line in sig.split('\n'))
    sig = re.sub(r'\s+', ' ', sig).strip()
    return sig


SELF_TEST_SIG = """theorem demo_bound
    (R E : ℝ)
    -- Confinement: a comment between binders.
    (hBek : N * L ≤ 2 * R * E) :
    redundancy ≤ 2 * R * E := by"""


def _legacy_normalize_sig(sig):
    """The pre-s911 order (collapse, THEN strip comments). Kept only as the
    self-test's mutant: it must lose `hBek` and the conclusion."""
    sig = re.sub(r'\s+', ' ', sig).strip()
    return re.sub(r'--.*', '', sig).strip()


def self_test():
    ok = True
    head = SELF_TEST_SIG.split(':= by')[0]
    got = normalize_sig(head)
    for needle in ('(hBek : N * L ≤ 2 * R * E)', 'redundancy ≤ 2 * R * E'):
        if needle not in got:
            ok = False
            print(f"  FAIL  normalize_sig dropped {needle!r}: {got!r}")
    if 'Confinement' in got:
        ok = False
        print(f"  FAIL  normalize_sig kept the comment text: {got!r}")
    legacy = _legacy_normalize_sig(head)
    if 'hBek' in legacy:
        ok = False
        print("  FAIL  mutant control: the legacy order no longer loses hBek, so this fixture proves nothing")

    # Header accumulation (bug 2, s911): the declaration line itself must be
    # scanned for `:=`, a theorem's proof must never enter its signature, a
    # structure keeps its fields past a field docstring, `where` inside an
    # identifier does not cut, and a declaration right after a one-line proof
    # is still found (the old scanner jumped over it).
    import tempfile
    src = """theorem one_liner : 0 < (1 : Nat) := by simp
theorem next_one (n : Nat) : n = n := rfl
theorem multi (x : Nat)
    -- a comment
    (h : x = x) :
    x = x := by
  exact h
def arms : Nat → Nat
  | 0 => 1
  | n + 1 => n
theorem uses_somewhere_lemma (h : somewhere_x = 1) : True := trivial
structure Pt where
  /-- the first coordinate -/
  x : Nat
  /-- the second coordinate -/
  y : Nat

theorem after_structure : True := trivial
"""
    with tempfile.TemporaryDirectory() as td:
        with open(os.path.join(td, 'T.lean'), 'w') as fh:
            fh.write(src)
        got_sigs = extract_signatures(td)
    by_name = {v['name']: v for v in got_sigs.values()}
    expect = {
        'one_liner': 'theorem one_liner : 0 < (1 : Nat)',
        'next_one': 'theorem next_one (n : Nat) : n = n',
        'multi': 'theorem multi (x : Nat) (h : x = x) : x = x',
        'arms': 'def arms : Nat → Nat',
        'uses_somewhere_lemma': 'theorem uses_somewhere_lemma (h : somewhere_x = 1) : True',
        'after_structure': 'theorem after_structure : True',
    }
    for n, want in expect.items():
        have = by_name.get(n, {}).get('signature')
        if have != want or not by_name.get(n, {}).get('reached_body'):
            ok = False
            print(f"  FAIL  header {n}: want {want!r}, got {have!r} (reached_body={by_name.get(n, {}).get('reached_body')})")
    pt = by_name.get('Pt', {}).get('signature', '')
    if not ('x : Nat' in pt and 'y : Nat' in pt and 'coordinate' not in pt):
        ok = False
        print(f"  FAIL  structure fields lost or docstrings kept: {pt!r}")
    print("  signature-registry self-test: " + ("PASS" if ok else "FAIL"))
    return 0 if ok else 1


NEXT_DECL_RE = re.compile(
    r'\s*(?:@\[|theorem\b|lemma\b|def\b|noncomputable\b|private\b|protected\b|'
    r'structure\b|class\b|instance\b|abbrev\b|axiom\b|opaque\b|section\b|'
    r'namespace\b|end\b|open\b|variable\b|#)')
HEADER_LINE_CAP = 60


def strip_comments(line, in_block):
    """(code, in_block): the line with `/- ... -/` block comments (possibly
    opened on an earlier line) and `--` line comments removed."""
    out = []
    k = 0
    while k < len(line):
        if in_block:
            e = line.find('-/', k)
            if e < 0:
                return ''.join(out), True
            k = e + 2
            in_block = False
            continue
        if line.startswith('/-', k):
            in_block = True
            k += 2
            continue
        if line.startswith('--', k):
            break
        out.append(line[k])
        k += 1
    return ''.join(out), in_block


def _is_word_at(code, k, word):
    if not code.startswith(word, k):
        return False
    before = code[k - 1] if k > 0 else ' '
    after = code[k + len(word)] if k + len(word) < len(code) else ' '
    return not (before.isalnum() or before in "_.'") and not (after.isalnum() or after in "_'")


def accumulate_header(lines, i, kind):
    """(header lines, next index, reached_body) for the declaration starting
    on line i. Comments are stripped first (`--` and `/- -/`, which may span
    lines); then a depth-aware scan over ([{⟨ / )]}⟩ stops at the first
    depth-0 `:=`, at a depth-0 `where`, or before a pattern-matching arm (a
    line whose code starts with `|` at depth 0) — ON THE DECLARATION LINE TOO.
    Until s911 the declaration line itself was never scanned, so `theorem foo
    : P := by simp` stored its proof as its "signature" (~2,400 entries) and a
    proof edit read as signature drift. Structures and classes keep their
    fields, so the drift gate sees a field change: they run to a truly blank
    line or the next top-level declaration (field docstrings do not stop them)."""
    keep_fields = kind in ('structure', 'class')
    out = []
    depth = 0
    in_block = False
    j = i
    while j < len(lines) and j < i + HEADER_LINE_CAP:
        raw = lines[j]
        code, in_block_next = strip_comments(raw, in_block)
        if j > i and not in_block:
            if keep_fields and not raw.strip():
                return out, j, True
            if depth <= 0 and code.strip() and NEXT_DECL_RE.match(code):
                return out, j, keep_fields
            if depth <= 0 and not keep_fields and code.lstrip().startswith('|'):
                return out, j, True
        in_block = in_block_next
        k = 0
        while k < len(code):
            ch = code[k]
            if ch in '([{⟨':
                depth += 1
            elif ch in ')]}⟩':
                depth = max(0, depth - 1)
            elif depth == 0 and not keep_fields:
                if code.startswith(':=', k) or _is_word_at(code, k, 'where'):
                    out.append(code[:k])
                    return out, j + 1, True
            k += 1
        out.append(code)
        j += 1
    return out, j, False


def extract_signatures(lean_dir):
    """Extract type signatures from all .lean files.

    Keyed by `file::name` (NOT bare name): cross-file duplicate names are
    real in this codebase, and a bare-name key lets later files overwrite
    earlier entries — drift in the shadowed declaration becomes invisible
    and old-file-A-vs-new-file-B comparisons produce phantom drift."""
    sigs = {}  # "file::name" -> {file, line, name, signature, kind, hash}

    # Match theorem/lemma/def declarations
    decl_re = re.compile(
        r'^\s*(noncomputable\s+)?(theorem|lemma|def|instance|abbrev|structure|class)\s+'
        r'([^\s:({]+)\s*'
        r'(.*?)(?::=|where|:= by|$)',
        re.MULTILINE | re.DOTALL
    )

    for filepath in sorted(glob.glob(os.path.join(lean_dir, '**/*.lean'), recursive=True)):
        rel = os.path.relpath(filepath, PROJECT_DIR)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                content = f.read()
        except OSError:
            continue

        # Use a simpler line-by-line approach for reliability
        lines = content.split('\n')
        i = 0
        in_block_comment = False
        while i < len(lines):
            line = lines[i]
            stripped = line.strip()

            # Track block comments (/-...-/) across lines
            if in_block_comment:
                if '-/' in line:
                    in_block_comment = False
                i += 1
                continue
            if '/-' in stripped:
                # Check if comment closes on same line
                if '-/' not in stripped[stripped.index('/-') + 2:]:
                    in_block_comment = True
                i += 1
                continue

            # Skip line comments and empty lines
            if stripped.startswith('--') or not stripped:
                i += 1
                continue

            # Match declaration start
            m = re.match(
                r'\s*(?:@\[.*?\]\s*)*(noncomputable\s+)?(protected\s+)?(private\s+)?'
                r'(theorem|lemma|def|instance|abbrev|structure|class)\s+'
                r'([^\s:({]+)',
                line
            )
            if not m:
                i += 1
                continue

            kind = m.group(4)
            name = m.group(5)
            line_num = i + 1

            sig_lines, j, found_body = accumulate_header(lines, i, kind)
            raw_sig = '\n'.join(sig_lines)
            sig = normalize_sig(raw_sig)
            sig_hash = hashlib.sha256(sig.encode()).hexdigest()[:16]

            sigs[f"{rel}::{name}"] = {
                'file': rel,
                'line': line_num,
                'name': name,
                'kind': kind,
                'signature': sig[:SIG_STORE_LIMIT],  # truncate very long sigs
                'hash': sig_hash,  # over the FULL normalized signature
                # Explicit completeness metadata (s911, carry-forward from s910):
                # readers such as the Proof Atlas used to infer truncation from
                # `len(signature) >= 500`, which cannot see a signature that was
                # cut short for any other reason.
                'length': len(sig),
                'truncated': len(sig) > SIG_STORE_LIMIT,
                # False when accumulation stopped at the 30-line cap or at the
                # next declaration rather than at `:=` / `where`: the stored
                # text may then end before the conclusion.
                'reached_body': found_body,
            }

            i = j if found_body else i + 1

    return sigs


# ============================================================
# Drift detection
# ============================================================

WEAKENING_PATTERNS = [
    {
        'name': 'true_injection',
        'description': 'True appeared in signature (was not present before)',
        'severity': 'critical',
        'check': lambda old, new: 'True' not in old and 'True' in new,
    },
    {
        'name': 'trivial_injection',
        'description': 'trivial appeared in signature',
        'severity': 'high',
        'check': lambda old, new: 'trivial' not in old and 'trivial' in new,
    },
    {
        'name': 'exists_weakened',
        'description': 'Existential body may have been weakened',
        'severity': 'high',
        'check': lambda old, new: (
            old.count('∃') > 0 and new.count('∃') > 0 and
            len(new) < len(old) * 0.7  # signature got significantly shorter
        ),
    },
    {
        'name': 'condition_removed',
        'description': 'Signature got significantly shorter (conditions likely removed)',
        'severity': 'medium',
        'check': lambda old, new: len(new) < len(old) * 0.5 and len(old) > 50,
    },
    {
        'name': 'forall_removed',
        'description': 'Universal quantifier removed',
        'severity': 'medium',
        'check': lambda old, new: old.count('∀') > new.count('∀'),
    },
    {
        'name': 'hypothesis_removed',
        'description': 'Hypothesis count decreased',
        'severity': 'low',
        'check': lambda old, new: (
            old.count('(h') > new.count('(h') and
            old.count('(h') - new.count('(h') >= 2
        ),
    },
]


def _bare_name(key, entry):
    """Declaration name for a registry entry (compound or legacy bare key)."""
    return entry.get('name') or key.rsplit('::', 1)[-1]


def upgrade_legacy_keys(sigs):
    """Migrate a pre-compound-key registry (bare-name keys) to `file::name`.

    Old snapshots were keyed by bare declaration name; without migration the
    first comparison after the key change would report every old entry as
    removed. Entries already in compound form pass through unchanged."""
    out = {}
    for key, entry in sigs.items():
        if '::' in key:
            out[key] = entry
        else:
            out[f"{entry.get('file', '?')}::{key}"] = {**entry, 'name': key}
    return out


def detect_drift(old_sigs, new_sigs):
    """Compare old and new signatures, detect weakening."""
    findings = []

    # bare name -> present anywhere in the new snapshot (for move detection)
    new_names = set()
    for key, entry in new_sigs.items():
        new_names.add(_bare_name(key, entry))

    for key, new in new_sigs.items():
        if key not in old_sigs:
            continue  # new declaration (or moved file) — not drift

        old = old_sigs[key]

        # Skip if signature unchanged
        if old['hash'] == new['hash']:
            continue

        old_sig = old['signature']
        new_sig = new['signature']

        # Check each weakening pattern
        for pattern in WEAKENING_PATTERNS:
            try:
                if pattern['check'](old_sig, new_sig):
                    findings.append({
                        'type': 'signature_drift',
                        'pattern': pattern['name'],
                        'severity': pattern['severity'],
                        'description': pattern['description'],
                        'name': _bare_name(key, new),
                        'file': new['file'],
                        'line': new['line'],
                        'old_sig': old_sig[:200],
                        'new_sig': new_sig[:200],
                    })
            except Exception:
                continue

    # Also detect removed declarations. A same-name declaration that still
    # exists in another file is a move/rename, not a removal.
    for key, old in old_sigs.items():
        if key in new_sigs:
            continue
        name = _bare_name(key, old)
        if name in new_names:
            continue  # moved to another file — not drift
        findings.append({
            'type': 'declaration_removed',
            'pattern': 'removed',
            'severity': 'medium',
            'description': f'Declaration {name} was removed',
            'name': name,
            'file': old['file'],
            'line': old['line'],
            'old_sig': old['signature'][:200],
            'new_sig': '(removed)',
        })

    return findings


# ============================================================
# Main
# ============================================================

def main():
    parser = argparse.ArgumentParser(description='Track type signature drift')
    parser.add_argument('--snapshot', action='store_true', help='Save current state only')
    parser.add_argument('--summary', action='store_true')
    parser.add_argument('--json', action='store_true')
    parser.add_argument('--self-test', action='store_true')
    args = parser.parse_args()
    if args.self_test:
        return self_test()

    current_sigs = extract_signatures(LEAN_DIR)

    if args.snapshot:
        write_json(REGISTRY_FILE, {
            'generated': __import__('datetime').datetime.now().isoformat(),
            'signatures': current_sigs,
        }, indent=2)
        print(f"Saved {len(current_sigs)} signatures to {REGISTRY_FILE}")
        return 0

    # Load previous snapshot
    findings = []
    has_previous = os.path.exists(REGISTRY_FILE)

    if has_previous:
        with open(REGISTRY_FILE) as f:
            prev_data = json.load(f)
        prev_sigs = upgrade_legacy_keys(prev_data.get('signatures', {}))
        prev_time = prev_data.get('generated', '?')
        findings = detect_drift(prev_sigs, current_sigs)
    else:
        prev_sigs = {}
        prev_time = '(no previous snapshot)'

    # Count by severity
    sev = defaultdict(int)
    for f in findings:
        sev[f.get('severity', 'unknown')] += 1

    # Gate verdict: critical/high findings fail report + --json modes.
    # --summary stays informational (session lifecycle scripts treat its
    # non-zero exit as "the check itself crashed").
    gate_fail = (sev.get('critical', 0) + sev.get('high', 0)) > 0

    # Persist findings BEFORE the snapshot overwrite, so a drift report
    # survives the baseline refresh instead of being visible exactly once
    # in terminal scrollback (it used to self-erase its own evidence).
    if has_previous:
        write_json(DRIFT_FILE, {
            'generated': __import__('datetime').datetime.now().isoformat(),
            'previous_snapshot': prev_time,
            'total_findings': len(findings),
            'by_severity': dict(sev),
            'findings': findings,
        }, indent=2)

    # Save current snapshot for next session only when the gate passes;
    # overwriting the baseline on a critical/high finding would cause the
    # very next invocation to see 0 findings against the weakened signature.
    if not gate_fail:
        write_json(REGISTRY_FILE, {
            'generated': __import__('datetime').datetime.now().isoformat(),
            'signatures': current_sigs,
        }, indent=2)

    if args.json:
        json.dump({
            'total_signatures': len(current_sigs),
            'previous_snapshot': prev_time,
            'has_previous': has_previous,
            'total_findings': len(findings),
            'by_severity': dict(sev),
            'findings': findings,
        }, sys.stdout, indent=2)
        return 1 if gate_fail else 0

    if args.summary:
        if not has_previous:
            print(f"Signatures: {len(current_sigs)} captured (first snapshot, no comparison)")
        elif not findings:
            print(f"Signatures: {len(current_sigs)} tracked, no drift detected since {prev_time}")
        else:
            critical = sev.get('critical', 0)
            high = sev.get('high', 0)
            alert = " ALERT:" if critical > 0 else ""
            print(f"Signatures:{alert} {len(findings)} drifted ({critical} critical, {high} high) "
                  f"since {prev_time} — details in {os.path.basename(DRIFT_FILE)}")
        return 0

    # Full report
    print(f"{'=' * 60}")
    print(f"  Type Signature Drift Report")
    print(f"  {len(current_sigs)} signatures tracked")
    print(f"  Previous snapshot: {prev_time}")
    print(f"{'=' * 60}\n")

    if not has_previous:
        print("  First snapshot saved. Run again after changes to detect drift.\n")
        return 0

    if not findings:
        print("  No signature drift detected. All signatures stable.\n")
        return 0

    # Critical findings first
    for severity in ['critical', 'high', 'medium', 'low']:
        sf = [f for f in findings if f.get('severity') == severity]
        if not sf:
            continue
        markers = {'critical': '!!!', 'high': '!!', 'medium': '!', 'low': ''}
        print(f"\n### {severity.upper()} ({len(sf)})\n")
        for f in sf[:10]:
            m = markers.get(severity, '')
            print(f"  {m} {f['name']} ({f['file']}:{f['line']})")
            print(f"     Pattern: {f['description']}")
            if f.get('old_sig') and f.get('new_sig'):
                print(f"     Old: {f['old_sig'][:100]}")
                print(f"     New: {f['new_sig'][:100]}")
            print()

    print(f"  Findings persisted to {os.path.basename(DRIFT_FILE)}")
    print()
    if gate_fail:
        print("  GATE FAIL: critical/high signature drift above — review before proceeding.")
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
