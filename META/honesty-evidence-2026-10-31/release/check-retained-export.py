#!/usr/bin/env python3
"""Read-only integration control for a real retained export; not release admission."""
import argparse
import datetime
import hashlib
import importlib.util
import json
from pathlib import Path
import sys
import time

sys.dont_write_bytecode = True
root = Path(__file__).resolve().parents[3]
instrument_paths = [root / 'scripts/validate-proof-release.py', root / 'scripts/proof-declaration-audit.py', Path(__file__).resolve()]
instrument_before = {path: hashlib.sha256(path.read_bytes()).hexdigest() for path in instrument_paths}
spec = importlib.util.spec_from_file_location('release_control', root / 'scripts/validate-proof-release.py')
v = importlib.util.module_from_spec(spec); spec.loader.exec_module(v)
a = v.local_module('proof-declaration-audit.py')
p = argparse.ArgumentParser(description=__doc__)
p.add_argument('--kernel-bundle', type=Path, required=True)
p.add_argument('--snapshot', type=Path, required=True)
p.add_argument('--contracts', type=Path, required=True)
p.add_argument('--output', type=Path, required=True)
args = p.parse_args()
assert not args.output.exists(), 'control output is immutable'
start = time.monotonic()
reads = v.Reads()
snap = reads.json(args.snapshot)
raw = args.snapshot.parent / Path(snap['raw_export']['path']).name
reads.hash(raw, snap['raw_export']['sha256'])
header, rows = a.read_export(raw, snap['coverage']['exported_modules'], snap['coverage']['requested_modules'])
current_rows = [rows[n] for n in sorted(rows)]
without_offset = lambda row: {k: value for k, value in row.items() if k != 'rawOffset'}
assert [without_offset(r) for r in snap['declarations']] == [without_offset(r) for r in current_rows]
offset_format_migration = snap['declarations'] != current_rows
# This control is explicitly not admission. The older exploratory producer
# used rawOffset=0; current admission requires actual offsets. Recompute them
# without rewriting the preserved old snapshot or waiving any semantic field.
snap['declarations'] = current_rows
report = a.audit(snap, a.load_contracts(args.contracts))
cone = set().union(*(set(r['definition_closure']['project_declarations']) for r in report['contracts']))
kernel = reads.json(args.kernel_bundle / 'receipt.json')
ex = args.kernel_bundle / kernel['export']['file']
reads.hash(ex, kernel['export']['sha256'])
steps = {r['name']: r for r in kernel['steps']}
v.kernel_commands_check(kernel, steps, kernel['manifest'], kernel['export']['file'])
found = v.exported(ex, report['selected_theorems'], cone)
assert found['metadata'] == kernel['export']['metadata']
assert found['selected_theorems'] == kernel['export']['selected_theorems']
for row in report['contracts']:
    assert row['type_sha256'] == found['type_sha256'][row['name']]
binders = {}
with raw.open() as stream:
    for line in stream:
        row = v.decode(line)
        if row.get('record') == 'declaration' and row['kind'] == 'theorem':
            binders[row['name']] = a.dag_hash(row['typeNodes'], row['typeRoot'], private=False, binder_info=False)
differences = v.definition_correspondence(found['declaration_identities'], rows, cone, report['selected_theorems'], binders)
for step in kernel['steps']:
    reads.hash(args.kernel_bundle / step['log'], step['log_sha256'])
v.checker_log(args.kernel_bundle / 'paranoid.log', found['axioms'])
instruments = {str(path.relative_to(root)): reads.hash(path, instrument_before[path]) for path in instrument_paths}
reads.stable()
result = {'schema_version': 1, 'kind': 'retained-export-parser-and-binding-control', 'passed': True,
    'kernel_source_commit': kernel['source_before']['commit'], 'snapshot_source_commit': snap['source']['commit'],
    'fresh_kernel_execution': False, 'production_release_admitted': False, 'authenticated_execution': False,
    'scope': 'Parse existing six-checker export/logs and compare selected contract project definition cones against an existing compiler metadata export.',
    'selected_theorems': report['selected_theorems'], 'type_sha256': found['type_sha256'],
    'project_definition_declarations': len(cone), 'binder_presentation_differences': differences,
    'exploratory_snapshot_offset_format_migration': offset_format_migration,
    'axioms': found['axioms'], 'command_binding': 'exact schema-2 producer argv matched',
    'declaration_identities': found['declaration_identities'], 'instrument_sha256': instruments,
    'input_sha256': {str(p): h for p, h in reads.files.items()},
    'elapsed_seconds': round(time.monotonic() - start, 3),
    'finished_at': datetime.datetime.now(datetime.timezone.utc).isoformat()}
with args.output.open('x') as stream: json.dump(result, stream, indent=2); stream.write('\n')
print(json.dumps({'passed': True, 'declarations': len(cone), 'binder_presentation_differences': len(differences),
                  'output': str(args.output), 'elapsed_seconds': result['elapsed_seconds']}))
