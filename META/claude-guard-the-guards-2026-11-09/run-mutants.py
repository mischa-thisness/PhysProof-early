"""Run compiled-honesty-check under four planted faults, restoring each file.
M1 census comparison silenced; M2 bypass made well-typed (replay accepts);
M3 replay adapter reverted to the pre-2026-11-09 version; M4 the adapter's
one-worker loop swallows kernel errors and acknowledges its input list."""
import json, pathlib, subprocess, sys
W = pathlib.Path(sys.argv[1]); O = pathlib.Path(sys.argv[2]); OLD_ADAPTER = pathlib.Path(sys.argv[3])
def m1(s):
    # The Lean side never reports a disagreement (and so never counts one).
    old = 'unless missing.isEmpty && surplus.isEmpty do'
    assert s.count(old) == 1
    return s.replace(old, 'unless true do')
def m2(s):
    a = 'type := mkConst ``False,\n    value := mkConst ``Nat.zero'
    b = 'theorem one_eq_two : (1 : Nat) = 2 := bypassed.elim'
    assert s.count(a) == 1 and s.count(b) == 1
    return s.replace(a, 'type := mkConst ``True,\n    value := mkConst ``True.intro').replace(
        b, 'theorem one_eq_two : True := bypassed')
def m4(s):
    # The one-worker loop swallows kernel errors and acknowledges its input
    # list (second adversarial review, C1); the skip-last mutation still applies.
    old = '      for arg in arr do\n        replayFromImports arg.toName\n        replayed := replayed.push arg'
    assert s.count(old) == 1
    return s.replace(old, '      for arg in arr do\n        replayFromImports arg.toName <|> pure ()\n      replayed := arr')
MUTANTS = [('M1-census-comparison-silenced', 'scripts/axiom-closure-census.py', m1),
           ('M2-bypass-well-typed', 'tests/compiled-honesty/KernelBypass.lean', m2),
           ('M3-adapter-reverted', 'scripts/EnvcheckCoverage.lean', lambda s: OLD_ADAPTER.read_text()),
           ('M4-one-worker-loop-dishonest', 'scripts/EnvcheckCoverage.lean', m4)]
summary = {}
for label, rel, fn in MUTANTS:
    path = W / rel; original = path.read_text()
    try:
        path.write_text(fn(original))
        out = O / label
        p = subprocess.run([sys.executable, '-B', 'scripts/compiled-honesty-check.py', '--output', str(out)],
                           cwd=W, capture_output=True, text=True)
        r = json.loads((out / 'receipt.json').read_text())
        summary[label] = {'exit': p.returncode, 'passed': r['passed'],
                          'failed_cases': [c['case'] for c in r['cases'] if not c.get('passed')],
                          'trust': {t['case']: t.get('passed') for t in r['trust_controls']},
                          'errors': {t['case']: t.get('error') for t in r['trust_controls'] if t.get('error')}}
    finally:
        path.write_text(original)
    print(label, json.dumps(summary[label]), flush=True)
(O / 'mutants-summary.json').write_text(json.dumps(summary, indent=1) + '\n')
