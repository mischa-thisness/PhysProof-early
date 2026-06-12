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

def normalize_sig(sig):
    """Normalize a type signature for comparison."""
    # Collapse whitespace
    sig = re.sub(r'\s+', ' ', sig).strip()
    # Remove line comments
    sig = re.sub(r'--.*', '', sig).strip()
    return sig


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

            # Accumulate lines until we hit := or where or next declaration
            sig_lines = [line]
            j = i + 1
            found_body = False
            paren_depth = 0
            bracket_depth = 0

            while j < len(lines) and j < i + 30:  # cap at 30 lines
                l = lines[j]
                ls = l.strip()

                # Track nesting
                paren_depth += l.count('(') - l.count(')')
                bracket_depth += l.count('[') - l.count(']')

                # Check for body start
                if ':=' in ls or (ls == 'where' and paren_depth <= 0):
                    # Include up to :=
                    sig_lines.append(l.split(':=')[0] if ':=' in l else l)
                    found_body = True
                    break

                # Check for next top-level declaration
                if re.match(r'\s*(theorem|lemma|def|noncomputable|structure|class|instance|section|namespace|end|#)', ls):
                    if paren_depth <= 0 and bracket_depth <= 0:
                        break

                sig_lines.append(l)
                j += 1

            raw_sig = '\n'.join(sig_lines)
            sig = normalize_sig(raw_sig)
            sig_hash = hashlib.sha256(sig.encode()).hexdigest()[:16]

            sigs[f"{rel}::{name}"] = {
                'file': rel,
                'line': line_num,
                'name': name,
                'kind': kind,
                'signature': sig[:500],  # truncate very long sigs
                'hash': sig_hash,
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
    args = parser.parse_args()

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

    # Save current snapshot for next session
    write_json(REGISTRY_FILE, {
        'generated': __import__('datetime').datetime.now().isoformat(),
        'signatures': current_sigs,
    }, indent=2)

    # Gate verdict: critical/high findings fail report + --json modes.
    # --summary stays informational (session lifecycle scripts treat its
    # non-zero exit as "the check itself crashed").
    gate_fail = (sev.get('critical', 0) + sev.get('high', 0)) > 0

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
