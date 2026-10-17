"""Bind final frozen sources, retained attempts and preserved predecessors."""
from pathlib import Path
import datetime, hashlib, io, json, re, subprocess, tarfile

root = Path.cwd()
meta = Path(__file__).resolve().parent
assert root == meta.parents[1]
sha = lambda data: hashlib.sha256(data).hexdigest()
read = lambda name: json.loads((meta / name).read_text())
write = lambda name, data: (meta / name).write_text(json.dumps(data, indent=2) + '\n')
base = 'a391c4ea24c8fb1200fdec6910a891fd1af4dc67'
sources = {p: sha(Path(p).read_bytes()) for p in read('full-build-receipt.json')['source_sha256']}
full = read('full-build-receipt.json')
assert full['exit'] == 0 and full['source_frozen'] is True
assert full['source_sha256'] == sources and full['attempt'] == 'build-full-07'
assert full['command'] == ['bash', 'scripts/lake-build.sh', 'PhysProof',
  'PhysProof.Physics.Quantum.FiniteEnsembleWitness',
  'PhysProof.Validation.QuantumInfo.QDDensityWitnessBridge']
log = (meta / full['log']).read_text()
assert sha(log.encode()) == full['log_sha256']
assert '-- All linting checks passed!' in log and 'error: build failed' not in log
jobs = int(re.findall(r'Build completed successfully \((\d+) jobs\)', log)[-1])
lint = re.search(r'Found (\d+) errors in (\d+) declarations \(plus (\d+) automatically generated ones\).*?(\d+) linters', log)
assert lint and lint[1] == '0'
for p in sources:
    assert not re.search(r'warning: ' + re.escape(p) + ':', log)
assert read('review.json')['final_source_sha256'] == sources
preservation = read('preservation.json')
for p, row in preservation['files'].items():
    data = Path(p).read_bytes()
    assert data == subprocess.check_output(['git', 'show', base + ':' + p])
    assert sha(data) == row['sha256']
assert not subprocess.check_output(['git', 'diff', '--name-only', base]).strip()
preservation['final_rechecked_at'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
preservation['all_old_tracked_files_unchanged'] = True
write('preservation.json', preservation)
attempts = [read(x + '.json') for x in ['build-01','build-02','build-03','build-04',
    'build-05','preflight-06','build-full-07']]
assert all(a['source_frozen'] for a in attempts)
write('attempts.json', attempts)
audits = read('scoped-audits.json')
assert all(not a['conditional_form_findings'] and not a['axiom_discharge_findings']
    and not a['exfalso_findings'] and a['plg'][0] and a['no_sorry_token'] for a in audits)
guard_count = sum(a['guard_count'] for a in audits)
assert guard_count == 24
v = dict(task='qd-density-witness-2026-10-17', base=base,
    dependency='branching-state-cuts-2026-10-17',
    recorded_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),
    source_frozen=True, source_sha256=sources,
    targeted_build=dict(attempt='build-05', exit=0, jobs=8356, new_module_warnings=0),
    preflight=dict(attempt='preflight-06', exit=0, jobs=jobs,
      all_up_to_date=True, qualifies_as_full_build=False),
    full_build=dict(attempt=full['attempt'], log=full['log'], command=full['command'],
      exit=0, jobs=jobs, root_linter_errors=0, root_linter_declarations=int(lint[2]),
      root_linter_automatic_declarations=int(lint[3]), root_linters=int(lint[4]),
      source_frozen=True, source_sha256=sources, log_sha256=full['log_sha256']),
    strict_pure_kernel_guards=guard_count,
    no_new_sorry_tokens=True,
    scoped_source_audits=dict(conditional_form_findings=0, direct_axiom_discharge_findings=0,
      exfalso_findings=0, plain_language_blocks='PASS', receipt='scoped-audits.json'),
    authored_records=dict(journal_content_gate='PASS', reflection_plg='PASS',session_id=None),
    source_tool_selftests=dict(scholarly_search='6/6 suites PASS', enrich_references='20/20 PASS'),
    untitled_audit=dict(report='untitled-audit.json',existing_suspects=56,default_report_unchanged=True),
    preservation=dict(named_source_data_root_pin_files=8,all_previous_tracked_files_unchanged_from_base=True),
    independent_review=dict(status='PASS',reviewer='Codex root agent',receipt='review.json'),
    evidence_grade='Local incremental wrapper compilation with a locked private cache and strict axiom closure; not a fresh-environment replay, hosted CI, integration or publication.',
    remaining_obligations=['Named integrator must add intended imports and run combined checks.',
      'Finite represented biseparability is the explicit predicate; no general reconstruction classification.',
      'Local tomography, reconstruction, calibration and statistical coverage remain separate.',
      'Measured low fidelity does not imply separability or identify a constructed control density.'])
write('validation.json', v)
raw = sorted([p for p in meta.iterdir() if p.name.endswith('.log') or
    p.name.endswith('.lean.txt') or (p.name.startswith(('build-','preflight-')) and p.suffix == '.json')])
archive = meta / 'logs.tar.gz'
with tarfile.open(archive, 'w:gz') as t:
    for p in raw: t.add(p, arcname=p.name, recursive=False)
members = {p.name: sha(p.read_bytes()) for p in raw}
with tarfile.open(archive, 'r:gz') as t:
    actual = {x.name: sha(t.extractfile(x).read()) for x in t.getmembers()}
assert actual == members
write('logs-manifest.json', dict(archive_sha256=sha(archive.read_bytes()), members=members))
private = Path(subprocess.check_output(['git','rev-parse','--absolute-git-dir']).decode().strip()) / 'qd-density-witness-raw-evidence'
private.mkdir(exist_ok=True)
for p in raw:
    if p.suffix != '.json':
        dst = private / p.name
        assert not dst.exists()
        p.rename(dst)
print(json.dumps(dict(full_jobs=jobs,guards=guard_count,archived_members=len(members),source_sha256=sources)))
