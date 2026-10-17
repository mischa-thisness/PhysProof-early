"""Freeze the owned evidence package after the final normal wrapper build."""
from pathlib import Path
import datetime, hashlib, importlib.util, json, re, subprocess, tarfile

root = Path.cwd()
meta = Path(__file__).resolve().parent
assert root == meta.parents[1]
base = '6d0d674d53bcc5f07a83af736a1411d8d5c7c5f0'
sha = lambda b: hashlib.sha256(b).hexdigest()
read = lambda n: json.loads((meta / n).read_text())
def write(n, data):
    (meta / n).write_text(json.dumps(data, indent=2) + '\n')

full = read('full-build-receipt.json')
sources = {p: sha(Path(p).read_bytes()) for p in full['source_sha256']}
assert full['attempt'] == 'full05' and full['exit'] == 0
assert full['source_frozen'] and full['source_sha256'] == sources
assert full['command'] == ['bash', 'scripts/lake-build.sh', 'PhysProof',
    'PhysProof.Physics.Quantum.BinaryReadoutChannel',
    'PhysProof.Validation.QuantumInfo.QDReadoutBridge']
review = read('independent-review.json')
assert review['result'] == 'PASS' and review['source_sha256'] == sources
for p, expected in sources.items():
    assert sha((meta / ('full05-' + Path(p).name + '.txt')).read_bytes()) == expected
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
    (meta / ('full05.log.' + suffix)).write_bytes(Path('.last-build-output.' + suffix).read_bytes())

preservation = read('preservation.json')
for p, row in preservation['files'].items():
    data = Path(p).read_bytes()
    assert data == subprocess.check_output(['git', 'show', base + ':' + p])
    assert sha(data) == row['sha256']
assert not subprocess.check_output(['git', 'diff', '--name-only', base]).strip()
attempts = [read(n + '.json') for n in ['target01', 'target02', 'target03', 'target04', 'full05']]
assert all(a['source_frozen'] for a in attempts)
assert [a['exit'] for a in attempts] == [1, 1, 1, 0, 0]
write('attempts.json', attempts)
audits = read('scoped-audits.json')
assert all(not a['conditional_form_findings'] and not a['axiom_discharge_findings']
    and not a['exfalso_findings'] and a['plg'][0] and a['no_sorry_token']
    and a['source_sha256'] == sources[a['path']] for a in audits)
guards = sum(a['guard_count'] for a in audits)
assert guards == 30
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
claim = next(r for r in status['tasks'] if r['task'] == 'qd-readout-channel-2026-10-17')
write('claim-snapshot.json', claim)
write('validation.json', {
    'task': claim['task'], 'base': base, 'dependency': 'qd-repeated-witness-2026-10-17',
    'recorded_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
    'source_sha256': sources, 'source_frozen': True,
    'targeted_build': {'attempt': 'target04', 'exit': 0, 'jobs': 8360,
        'source_sha256': attempts[3]['source_sha256'], 'new_module_warnings': 2,
        'final_delta': 'One whitespace edit and unnecessary tactic sequencing removed; final normal full validates current bytes.'},
    'preflight': None,
    'full_build': dict(full, jobs=jobs, root_linter_errors=0,
        root_linter_declarations=int(lint[2]), root_linter_automatic_declarations=int(lint[3]),
        root_linters=int(lint[4]), new_module_warnings=0),
    'strict_pure_kernel_guards': guards,
    'constructor_guards': ['reportGiven', 'confused', 'lossy', 'retained'],
    'no_new_sorry_tokens': True,
    'scoped_source_audits': 'PASS: scoped-audits.json',
    'preservation': {'named_files': len(preservation['files']), 'all_old_tracked_files_unchanged': True},
    'independent_review': {'status': 'PASS', 'receipt': 'independent-review.json'},
    'source_tools': {'scholarly_suites': 6, 'reference_checks': 20,
        'offline_audit_report': 'untitled-audit-output.json', 'default_report_unchanged': True},
    'resource_note': 'Full05 launched under root grant; crossed messages briefly overlapped Casimir target03. Independent caches; no source changes. Local journal retains observation.',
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
private = Path(subprocess.check_output(['git', 'rev-parse', '--absolute-git-dir'], text=True).strip()) / 'qd-readout-channel-raw-evidence'
private.mkdir(exist_ok=True)
for p in raw:
    if p.suffix != '.json':
        dst = private / p.name
        assert not dst.exists()
        p.rename(dst)
print(json.dumps({'result': 'PASS', 'full_jobs': jobs, 'strict_guards': guards,
    'archive_members': len(members), 'source_sha256': sources}, indent=2))
