#!/usr/bin/env python3
"""Run the four honesty detectors on two exported source roots and diff the findings.

usage: detector-diff.py <worktree> <base-root> <candidate-root> <out.json> [file-of-batch-paths]

Each root is a directory holding a PhysProof/ tree (git archive export). The
detectors run with --root (no production report is written). Findings are
keyed by detector, category, repository-relative file, declaration name and
classification; line numbers are reported but excluded from the key so line
shifts do not count as new findings.
"""
import json, os, subprocess, sys

W, base_root, cand_root, out = sys.argv[1:5]
batch = set(open(sys.argv[5]).read().split()) if len(sys.argv) > 5 else set()
DET = {'conditional-form': 'detect-conditional-form.py', 'unused-hyp': 'detect-unused-hypothesis.py',
       'axiom-discharge': 'detect-axiom-discharge.py', 'exfalso': 'detect-exfalso-vacuous.py'}


def rel(path, root):
    p = os.path.normpath(path)
    for r in (os.path.normpath(os.path.join(root, 'PhysProof')), os.path.normpath(root)):
        if p.startswith(r + os.sep):
            q = p[len(r) + 1:]
            return q if q.startswith('PhysProof/') else 'PhysProof/' + q if r.endswith('PhysProof') else q
    i = p.find('PhysProof/')
    return p[i:] if i >= 0 else p


def run(root):
    res = {}
    for k, script in DET.items():
        r = subprocess.run(['python3', os.path.join(W, 'scripts', script), '--root', os.path.join(root, 'PhysProof'), '--json'],
                           cwd=W, capture_output=True, text=True)
        if r.returncode not in (0, 1):
            sys.exit(f'{k} failed rc={r.returncode}: {r.stderr[-800:]}')
        d = json.loads(r.stdout)
        items = []
        for cat, v in d.items():
            if isinstance(v, list):
                for f in v:
                    if isinstance(f, dict) and 'file' in f:
                        name = f.get('name') or f.get('theorem') or ''
                        cls = f.get('classification') or f.get('severity') or f.get('axiom') or f.get('confidence') or ''
                        items.append(dict(key=f'{k}|{cat}|{rel(f["file"], root)}|{name}|{cls}', detector=k, category=cat,
                                          file=rel(f['file'], root), line=f.get('line'), name=name, cls=cls))
        res[k] = dict(rc=r.returncode, stats=d.get('stats') or {kk: d[kk] for kk in d if kk.startswith('total')}, items=items)
    return res


B, C = run(base_root), run(cand_root)
rep = dict(base_root=base_root, candidate_root=cand_root, detectors={})
for k in DET:
    bk = {i['key']: i for i in B[k]['items']}
    ck = {i['key']: i for i in C[k]['items']}
    added = [ck[x] for x in sorted(set(ck) - set(bk))]
    removed = [bk[x] for x in sorted(set(bk) - set(ck))]
    rep['detectors'][k] = dict(base_count=len(bk), candidate_count=len(ck), added=added, removed=removed,
                               added_in_batch_files=[a for a in added if a['file'] in batch],
                               base_rc=B[k]['rc'], candidate_rc=C[k]['rc'])
json.dump(rep, open(out, 'w'), indent=1, ensure_ascii=False)
print(json.dumps({k: dict(base=v['base_count'], cand=v['candidate_count'], added=len(v['added']), removed=len(v['removed']))
                  for k, v in rep['detectors'].items()}))
