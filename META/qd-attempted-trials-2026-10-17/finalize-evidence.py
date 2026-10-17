"""Package only this worker's frozen source-bound evidence after final review."""
from pathlib import Path
import datetime
import hashlib
import importlib.util
import json
import re
import subprocess
import tarfile

root = Path.cwd()
meta = Path(__file__).resolve().parent
assert root == meta.parents[1]
base = '71421ba110b188b795edb501827ab5ed47bee8de'
sha = lambda b: hashlib.sha256(b).hexdigest()
read = lambda n: json.loads((meta / n).read_text())


def write(name, data):
    (meta / name).write_text(json.dumps(data, indent=2) + '\n')


full = read('full-build-receipt.json')
sources = {p: sha(Path(p).read_bytes()) for p in full['source_sha256']}
assert full['exit'] == 0 and full['source_frozen']
assert full['source_sha256'] == sources
assert full['command'] == ['bash', 'scripts/lake-build.sh', 'PhysProof',
    'PhysProof.Physics.Quantum.AttemptedMeasurementTrials',
    'PhysProof.Validation.QuantumInfo.QDAttemptedTrialsBridge']
review = read('independent-review.json')
assert review['status'] == 'PASS' and review['source_sha256'] == sources
for p, expected in sources.items():
    assert sha((meta / (full['attempt'] + '-' + Path(p).name + '.txt')).read_bytes()) == expected
raw = (meta / full['log']).read_bytes()
assert sha(raw) == full['log_sha256']
assert raw == Path('.last-build-output').read_bytes()
assert (meta / (full['log'] + '.exit')).read_text().strip() == '0'
assert (meta / (full['log'] + '.target')).read_text().split() == full['command'][2:]
for suffix in ['.exit', '.target']:
    assert (meta / (full['log'] + suffix)).read_bytes() == Path('.last-build-output' + suffix).read_bytes()
text = raw.decode()
assert 'error: build failed' not in text and '-- All linting checks passed!' in text
owned_warnings = [line for line in text.splitlines() if any(line.startswith('warning: ' + p + ':') for p in sources)]
assert all('flexible tactic' in line for line in owned_warnings), owned_warnings
jobs = int(re.findall(r'Build completed successfully \((\d+) jobs\)', text)[-1])
lint = re.search(r'Found (\d+) errors in (\d+) declarations \(plus (\d+) automatically generated ones\).*?(\d+) linters', text)
assert lint and lint[1] == '0'

preservation = read('preservation.json')
for p, row in preservation['files'].items():
    data = Path(p).read_bytes()
    assert data == subprocess.check_output(['git', 'show', base + ':' + p])
    assert sha(data) == row['sha256']
assert not subprocess.check_output(['git', 'diff', '--name-only', base]).strip()
attempt_paths = sorted(p for p in meta.glob('*.json') if re.fullmatch(r'(target|full)\d+\.json', p.name))
attempts = [json.loads(p.read_text()) for p in attempt_paths]
assert all(a['source_frozen'] for a in attempts)
for attempt in attempts:
    assert sha((meta / attempt['log']).read_bytes()) == attempt['log_sha256']
    assert (meta / (attempt['log'] + '.exit')).read_text().strip() == str(attempt['exit'])
    assert (meta / (attempt['log'] + '.target')).read_text().split() == attempt['command'][2:]
    for p, expected in attempt['source_sha256'].items():
        assert sha((meta / (attempt['attempt'] + '-' + Path(p).name + '.txt')).read_bytes()) == expected
write('attempts.json', attempts)
target = [a for a in attempts if a['attempt'].startswith('target') and a['exit'] == 0][-1]
audits = read('scoped-audits.json')
assert all(not a['conditional_form_findings'] and not a['axiom_discharge_findings']
    and not a['exfalso_findings'] and a['plg'][0] and a['no_sorry_token']
    and a['source_sha256'] == sources[a['path']] for a in audits)
guards = sum(a['guard_count'] for a in audits)
assert read('untitled-audit-preservation.json')['default_report_unchanged']
assert 'ALL 6 TEST SUITES PASSED' in (meta / 'scholarly-self-test.log').read_text()
assert '20/20 OK' in (meta / 'references-self-test.log').read_text()
spec = importlib.util.spec_from_file_location('plg', root / 'scripts/plg_lib.py')
plg = importlib.util.module_from_spec(spec)
spec.loader.exec_module(plg)
reflection = (meta / 'reflection.md').read_text()
record_checks = {
    'journal_plain_language': plg.validate_plg(plg.parse_journal_plg((meta / 'journal.md').read_text())),
    'reflection_plain_language': plg.validate_plg(dict(plg.parse_marker_plg(reflection), text=reflection)),
}
assert all(x[0] for x in record_checks.values()), record_checks
write('authored-record-checks.json', record_checks)
status = json.loads(subprocess.check_output(['python3', 'scripts/coordination.py', 'status']))
claim = next(r for r in status['tasks'] if r['task'] == 'qd-attempted-trials-2026-10-17')
write('claim-snapshot.json', claim)
target_text = (meta / target['log']).read_text()
write('validation.json', {
    'task': claim['task'], 'base': base, 'dependency': 'qd-readout-channel-2026-10-17',
    'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'source_sha256': sources, 'source_frozen': True,
    'targeted_build': dict(target, jobs=int(re.findall(r'Build completed successfully \((\d+) jobs\)', target_text)[-1])),
    'full_build': dict(full, jobs=jobs, root_linter_errors=0,
        root_linter_declarations=int(lint[2]), root_linter_automatic_declarations=int(lint[3]),
        root_linters=int(lint[4]), new_module_warnings=len(owned_warnings), warning_details=owned_warnings),
    'strict_pure_kernel_guards': guards,
    'constructor_guards': ['attempts', 'halfEnsemble'],
    'no_new_sorry_tokens': True,
    'scoped_source_audits': 'PASS: scoped-audits.json',
    'preservation': {'named_files': len(preservation['files']), 'all_old_tracked_files_unchanged': True},
    'independent_review': {'status': 'PASS', 'receipt': 'independent-review.json'},
    'resource_note': 'Each compiler invocation separately granted by root; private cache and explicit slot release.',
    'evidence_grade': 'Local incremental wrapper compilation and strict axiom closure; not clean replay, hosted CI, integration, publication or calibration.',
})
names = {a['attempt'] + '.json' for a in attempts}
raw_paths = sorted(p for p in meta.iterdir() if p.name.endswith(
    ('.log', '.lean.txt', '.log.exit', '.log.target', '.diff')) or p.name in names)
archive = meta / 'logs.tar.gz'
with tarfile.open(archive, 'w:gz') as t:
    for p in raw_paths:
        t.add(p, arcname=p.name, recursive=False)
members = {p.name: sha(p.read_bytes()) for p in raw_paths}
with tarfile.open(archive, 'r:gz') as t:
    assert {x.name: sha(t.extractfile(x).read()) for x in t.getmembers()} == members
write('logs-manifest.json', {'archive_sha256': sha(archive.read_bytes()), 'members': members})
private = Path(subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir'], text=True).strip()) / 'qd-attempted-trials-raw-evidence'
private.mkdir(exist_ok=True)
for p in raw_paths:
    if p.suffix != '.json':
        dst = private / p.name
        assert not dst.exists()
        p.rename(dst)
print(json.dumps({'result': 'PASS', 'full_jobs': jobs, 'strict_guards': guards,
    'archive_members': len(members), 'source_sha256': sources}, indent=2))
