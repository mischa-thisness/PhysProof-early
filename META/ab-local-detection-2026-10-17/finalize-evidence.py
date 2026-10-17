"""Freeze the owned evidence package after the final normal wrapper build."""
from pathlib import Path
import datetime, hashlib, importlib.util, json, re, subprocess, tarfile

root = Path.cwd()
meta = Path(__file__).resolve().parent
assert root == meta.parents[1]
base = '88695b37ac2cb99bcad4af8fefca83b9eda3fb00'
sha = lambda b: hashlib.sha256(b).hexdigest()
read = lambda n: json.loads((meta / n).read_text())
def write(n, data):
    (meta / n).write_text(json.dumps(data, indent=2) + '\n')

full = read('full-build-receipt.json')
sources = {p: sha(Path(p).read_bytes()) for p in full['source_sha256']}
assert full['exit'] == 0
full_attempt = full['attempt']
assert full['source_frozen'] and full['source_sha256'] == sources
assert full['command'] == ['bash', 'scripts/lake-build.sh', 'PhysProof',
    'PhysProof.Physics.Quantum.AharonovBohmLocalMeasurement',
    'PhysProof.Validation.QuantumInfo.AharonovBohmLocalDetectionBridge']
review = read('independent-review.json')
assert review['result'] == 'PASS' and review['source_sha256'] == sources
for p, expected in sources.items():
    assert sha((meta / (full_attempt + '-' + Path(p).name + '.txt')).read_bytes()) == expected
log = (meta / full['log']).read_bytes()
assert sha(log) == full['log_sha256']
text = log.decode()
assert 'error: build failed' not in text and '-- All linting checks passed!' in text
assert all('warning: ' + p + ':' not in text for p in sources)
jobs = int(re.findall(r'Build completed successfully \((\d+) jobs\)', text)[-1])
lint = re.search(r'Found (\d+) errors in (\d+) declarations \(plus (\d+) automatically generated ones\).*?(\d+) linters', text)
assert lint and lint[1] == '0'
assert sha(Path('.last-build-output').read_bytes()) == sha(log)
assert Path('.last-build-output.exit').read_text().strip() == '0'
assert Path('.last-build-output.target').read_text().split() == full['command'][2:]
for suffix in ['exit', 'target']:
    (meta / (full_attempt + '.log.' + suffix)).write_bytes(Path('.last-build-output.' + suffix).read_bytes())

preservation = read('preservation.json')
for p, row in preservation['files'].items():
    data = Path(p).read_bytes()
    assert data == subprocess.check_output(['git', 'show', base + ':' + p])
    assert sha(data) == row['sha256']
assert not subprocess.check_output(['git', 'diff', '--name-only', base]).strip()
attempts = [json.loads(p.read_text()) for p in sorted(meta.iterdir()) if re.fullmatch(r'(target|full)\d+\.json', p.name)]
attempts.sort(key=lambda a: a['time'])
targets = [a for a in attempts if a['attempt'].startswith('target')]
target = targets[-1]
assert target['exit'] == 0
target_log = (meta / target['log']).read_text()
target_jobs = int(re.findall(r'Build completed successfully \((\d+) jobs\)', target_log)[-1])
assert all(a['source_frozen'] for a in attempts)
assert any(a['exit'] != 0 for a in attempts)
write('attempts.json', attempts)
audits = read('scoped-audits.json')
assert all(not a['conditional_form_findings'] and not a['axiom_discharge_findings']
    and not a['exfalso_findings'] and a['plg'][0] and a['no_sorry_token']
    and a['source_sha256'] == sources[a['path']] for a in audits)
guards = sum(a['guard_count'] for a in audits)
assert guards == 27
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
claim = next(r for r in status['tasks'] if r['task'] == 'ab-local-detection-2026-10-17')
write('claim-snapshot.json', claim)
write('validation.json', {
    'task': claim['task'], 'base': base, 'dependency': 'ab-phase-channel-2026-10-17',
    'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'source_sha256': sources, 'source_frozen': True,
    'targeted_build': dict(target, jobs=target_jobs),
    'preflight': None,
    'failed_attempt_evidence_limits': 'failed-attempt-evidence-limits.json',
    'full_build': dict(full, jobs=jobs, root_linter_errors=0,
        root_linter_declarations=int(lint[2]), root_linter_automatic_declarations=int(lint[3]),
        root_linters=int(lint[4]), new_module_warnings=0),
    'strict_pure_kernel_guards': guards,
    'constructor_guards': ['pathChannel', 'recordChannel', 'jointChannel', 'localReadout', 'agreement', 'fiveCopies', 'decisionLaw', 'recordZReadout'],
    'no_new_sorry_tokens': True,
    'scoped_source_audits': 'PASS: scoped-audits.json',
    'preservation': {'named_files': len(preservation['files']), 'all_old_tracked_files_unchanged': True},
    'independent_review': {'status': 'PASS', 'receipt': 'independent-review.json'},
    'source_tools': {'scholarly_suites': 6, 'reference_checks': 20,
        'offline_audit_report': 'untitled-audit-output.json', 'default_report_unchanged': True},
    'resource_note': 'Every wrapper invocation received a separate root grant; explicit slot release followed each exit. Private writable cache; local receipts record starts and finishes.',
    'evidence_grade': 'Local incremental wrapper compilation and strict axiom closure; not clean replay, hosted CI, integration, publication or calibration.',
})

names = {a['attempt'] + '.json' for a in attempts}
raw = sorted(p for p in meta.iterdir() if p.name.endswith(
    ('.log', '.lean.txt', '.log.exit', '.log.target', '.diff')) or p.name in names)
archive = meta / 'logs.tar.gz'
with tarfile.open(archive, 'w:gz') as t:
    for p in raw:
        t.add(p, arcname=p.name, recursive=False)
members = {p.name: sha(p.read_bytes()) for p in raw}
with tarfile.open(archive, 'r:gz') as t:
    assert {x.name: sha(t.extractfile(x).read()) for x in t.getmembers()} == members
write('logs-manifest.json', {'archive_sha256': sha(archive.read_bytes()), 'members': members})
private = Path(subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir'], text=True).strip()) / 'ab-local-detection-raw-evidence'
private.mkdir(exist_ok=True)
for p in raw:
    if p.suffix != '.json':
        dst = private / p.name
        assert not dst.exists()
        p.rename(dst)
print(json.dumps({'result': 'PASS', 'full_jobs': jobs, 'strict_guards': guards,
    'archive_members': len(members), 'source_sha256': sources}, indent=2))
