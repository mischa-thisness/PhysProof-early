#!/usr/bin/env python3
"""Bind a completed wrapper run to its fixed candidate source manifest."""
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

out = Path(__file__).resolve().parent
root = out.parent.parent
number = int(sys.argv[1])
start = out / ('full-build-start.json' if number == 1 else f'full-build{number:02d}-start.json')
x = json.loads(start.read_text())
log = out / f'full-build{number:02d}.log'
code = int(log.with_suffix(log.suffix + '.exit').read_text())
text = log.read_text()
changed = [p for p, digest in x['inputs'].items()
           if hashlib.sha256((root / p).read_bytes()).hexdigest() != digest]
assert not changed, changed
head = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=root, text=True).strip()
assert head == x['source_commit'], (head, x['source_commit'])
job = re.search(r'Build completed successfully \((\d+) jobs\)', text)
lint = re.search(r'Found (\d+) errors in (\d+) declarations \(plus (\d+) automatically generated ones\).*?with (\d+) linters', text)
x.update({'completed_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
          'exit_code': code, 'jobs': int(job[1]) if job else None,
          'log': str(log.relative_to(root)),
          'log_sha256': hashlib.sha256(log.read_bytes()).hexdigest(),
          'all_input_hashes_preserved': True,
          'root_lint': dict(zip(['errors', 'declarations', 'generated_declarations', 'linters'], map(int, lint.groups()))) if lint else None,
          'all_linting_checks_passed': 'All linting checks passed!' in text,
          'independent_clean_kernel_replay': False,
          'canonical_integration_or_publication': False})
(out / f'full-build{number:02d}-result.json').write_text(json.dumps(x, indent=2) + '\n')
print(json.dumps({k: x[k] for k in ['source_commit', 'exit_code', 'jobs', 'all_input_hashes_preserved', 'root_lint']}))
