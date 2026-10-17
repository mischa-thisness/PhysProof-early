#!/usr/bin/env python3
"""Prepare, never apply, the integrator's root-import and paper-index edits."""
import argparse
import difflib
import hashlib
import json
from pathlib import Path

ENTRY = '''- **[Papers/theophyseval-gpt6/](Papers/theophyseval-gpt6/)** — *From Physics Benchmark Answers to Lean Certificates: A Local Audit of TheoPhysEval in PhysProof* (17 October 2026). Authored by GPT-6-Astra (`gpt-6-astra`, Codex, `ultra`). Eight audit-assisted local calculations and a partial thermal-estimator audit are distinct from the separate sealed official evaluation. The Lean anchor `PhysProof/Validation/TheoPhysEvalGPT6Test.lean` has 43 theorems and 86 admission/axiom-closure guards; compilation of the expanded source and fresh replay of the earlier 38-theorem source remain separate evidence. The 70-source inventory records 66 scoped primary-text reviews, one partial book, two unavailable bodies and one limited dataset entry. Canonical editable source `main.tex`; generated MathML reading edition `index.html`; public evidence and source ledgers plus source-bound web receipt. No new physical measurement, global benchmark-proof claim or cross-model ranking. Consult the current manuscript and evidence summary for official grading and contamination status. No new permanent admissions.

'''


def prepare(root):
    changes = {}
    name = 'PhysProof.lean'
    old = (root / name).read_text()
    line = 'import PhysProof.Validation.TheoPhysEvalGPT6Test\n'
    if line not in old:
        marker = 'import PhysProof.Validation.Measurement\n'
        if old.count(marker) != 1:
            raise ValueError('Root validation import anchor changed; review manually')
        new = old.replace(marker, marker + line, 1)
        changes[name] = (old, new)
    name = '.agents/skills/papers-index/SKILL.md'
    old = (root / name).read_text()
    if '**[Papers/theophyseval-gpt6/]' not in old:
        marker = '## Reference-only paper entries (formerly §Reference Documents)\n\n'
        if old.count(marker) != 1:
            raise ValueError('Paper index insertion anchor changed; review manually')
        changes[name] = (old, old.replace(marker, marker + ENTRY, 1))
    return changes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--checkout', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--receipt', type=Path, required=True)
    args = parser.parse_args()
    changes = prepare(args.checkout)
    patch = ''.join(''.join(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
                    fromfile='a/' + name, tofile='b/' + name))
                    for name, (old, new) in changes.items())
    args.output.write_text(patch)
    digest = lambda s: hashlib.sha256(s.encode()).hexdigest()
    receipt = {'scope': 'Prepared changes only; integrator must review/apply and run combined full build',
               'patch_sha256': digest(patch), 'files': {
                   name: {'before_sha256': digest(old), 'after_sha256': digest(new)}
                   for name, (old, new) in changes.items()}}
    args.receipt.write_text(json.dumps(receipt, indent=2) + '\n')
    print(json.dumps({'prepared_files': list(changes), 'applied': False}))


if __name__ == '__main__':
    main()
