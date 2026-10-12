"""Validate proposals without modifying any canonical data or generated artifacts."""
import importlib.util,json,subprocess
from pathlib import Path
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[3]
spec=importlib.util.spec_from_file_location('guard',ROOT/'scripts/check-glossary-coverage.py');guard=importlib.util.module_from_spec(spec);spec.loader.exec_module(guard)
baseline=json.loads(subprocess.check_output(['git','show','4aa3d046db74ae1f0c6d377a11b331bb6dac66e4:dashboard/src/data/glossary-entries.json'],cwd=ROOT))
proposals={}
for p in (HERE/'entries').glob('*.json'):
    x=json.loads(p.read_text());assert x['id']==x['entry']['id'];assert x['evidence']['sources'];assert x['evidence']['findings'];proposals[x['id']]=x['entry']
r=guard.audit_entries([proposals.get(e['id'],e) for e in baseline],root=Path('/home/mischa/.codex/worktrees/glossary-final-review/PhysProof'))
assert not r['errors'],r['errors']
print(f'{len(proposals)} per-entry receipts; full 624-entry frozen-baseline overlay: zero structural errors')
