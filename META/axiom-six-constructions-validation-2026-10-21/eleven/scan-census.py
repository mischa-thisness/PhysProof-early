#!/usr/bin/env python3
"""Read-only declaration census using the repository scanner, output scoped to this META lane."""
import datetime
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
import sys

OUT = Path(__file__).resolve().parent
ROOT = OUT.parent.parent.parent
sys.path.insert(0, str(ROOT / 'scripts'))
spec = importlib.util.spec_from_file_location('cohort_axiom_scanner', ROOT / 'scripts/axiom-stratification.py')
scanner = importlib.util.module_from_spec(spec)
spec.loader.exec_module(scanner)

def scan(root):
    scanner.PROJECT_DIR = str(root)
    scanner.LEAN_DIR = str(root / 'PhysProof')
    return [{key: row[key] for key in ('name', 'file', 'line', 'decl_text')}
            for row in scanner.find_all_axioms()]

base = scan(OUT.parent / 'scratch/baseline')
candidate = scan(ROOT)
key = lambda row: (row['file'], row['name'])
basemap = {key(row): row for row in base}
candmap = {key(row): row for row in candidate}
removed = [basemap[k] for k in sorted(basemap.keys() - candmap.keys())]
added = [candmap[k] for k in sorted(candmap.keys() - basemap.keys())]
result = {
    'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'method': 'Read-only axiom-stratification.find_all_axioms, using its code/comment/string stripping and declaration regex; main() not called, canonical reports not written',
    'grade': 'source declaration census, not transitive kernel closure or semantic independence',
    'base_commit': '85c4d81a79765e098c7f06a4ebec0b32e4982553',
    'candidate_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
    'baseline_count': len(base), 'candidate_count': len(candidate),
    'removed': removed, 'added': added,
    'scanner_sha256': hashlib.sha256((ROOT / 'scripts/axiom-stratification.py').read_bytes()).hexdigest(),
    'canonical_reports_unchanged': subprocess.check_output(
        ['git', 'diff', '--name-only', 'HEAD', '--', '.axiom-stratification.json', '.axiom-debt.json', '.sorry-db'],
        cwd=ROOT, text=True).strip() == '',
}
(OUT / 'axiom-census.json').write_text(json.dumps(result, indent=2) + '\n')
(OUT / 'axiom-census-remaining.json').write_text(json.dumps(candidate, indent=2) + '\n')
print(json.dumps({k: result[k] for k in ('base_commit', 'candidate_commit', 'baseline_count', 'candidate_count')}))
print('Removed:', ', '.join(row['name'] for row in removed))
print('Added:', ', '.join(row['name'] for row in added))
