#!/usr/bin/env python3
import hashlib,json,os,shutil,subprocess,sys
from pathlib import Path
BASE=Path(__file__).resolve().parent
REPO=BASE/'PhysProof'
SOURCE=(REPO/'scripts/coordination.py').read_text()
LOGS=BASE/'c2-review-logs'; LOGS.mkdir(exist_ok=True)
WORK=BASE/'c2-review-mutants'; WORK.mkdir(exist_ok=True)
C2='tests/test-coordination.py'; C1='tests/test-coordination-dispositions.py'
cases=[
('integrate_requires_submitted',C1,'Dispositions.test_integrate_rejects_active_handoff_with_retained_landed_submission',
 '                if row["state"] != "submitted":\n                    raise CoordinationError("Integration requires a submitted claim")\n',''),
('audit_requires_previous_submitted',C1,'Dispositions.test_malformed_integrated_audit_and_terminal_mismatch_fail_closed',
 'if (event["previous_state"] != "submitted" or\n                not all(object_id(event.get(k)) for k in ("head", "tree", "origin_main"))):',
 'if not all(object_id(event.get(k)) for k in ("head", "tree", "origin_main")):'),
('disposition_requires_terminal_state',C1,'Dispositions.test_missing_or_misplaced_disposition_extensions_fail_closed',
 'if (row["state"] != "released" or\n                    row["disposition"] not in ("integrated", "recovered") or',
 'if (row["disposition"] not in ("integrated", "recovered") or'),
('submit_requires_committed_evidence',C2,'Ownership.test_submission_rejects_untracked_dirty_and_index_only_evidence',
 'receipts = [committed_evidence(self.root, head, raw) for raw in evidence]',
 'receipts = [dict(path=raw, sha256=hashlib.sha256((self.root / raw).read_bytes()).hexdigest()) for raw in evidence]'),
('git_environment_is_sanitized',C2,'Ownership.test_explicit_root_ignores_poisoned_git_environment',
 'env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}',
 'env = dict(os.environ)'),
('git_replacements_are_disabled',C2,'Ownership.test_replace_ref_cannot_forge_committed_evidence_bytes',
 '["git", "--no-replace-objects", "-C", str(cwd), *args]',
 '["git", "-C", str(cwd), *args]'),
('lock_timeout_is_finite',C2,'Ownership.test_lock_timeout_rejects_nonpositive_and_nonfinite_values',
 'not math.isfinite(lock_timeout) or lock_timeout <= 0',
 'lock_timeout <= 0'),
('lock_acquisition_is_nonblocking',C2,'Ownership.test_contended_read_and_write_have_bounded_lock_timeout',
 '(fcntl.LOCK_EX if write else fcntl.LOCK_SH) | fcntl.LOCK_NB',
 '(fcntl.LOCK_EX if write else fcntl.LOCK_SH)'),
('reissue_preserves_lease',C2,'Ownership.test_reissue_rotates_token_without_extending_lease_or_changing_owner',
 'row["token"] = str(uuid.uuid4())\n            return dict(row)',
 'row["token"] = str(uuid.uuid4())\n            row.update(expires_at=time.time()+1800, heartbeat_at=timestamp())\n            return dict(row)'),
('detached_integrator_identity',C1,'Dispositions.test_detached_integrator_can_audit_integration',
 'actor_branch=branch_identity(self.root, allow_detached=True)',
 'actor_branch=git(self.root, "symbolic-ref", "--short", "HEAD")'),
]
def run(name,script,test,source):
    directory=WORK/name; (directory/'scripts').mkdir(parents=True,exist_ok=True); (directory/'tests').mkdir(exist_ok=True); (directory/'tmp').mkdir(exist_ok=True)
    (directory/'scripts/coordination.py').write_text(source)
    shutil.copyfile(REPO/script,directory/script)
    env={k:v for k,v in os.environ.items() if not k.startswith('GIT_')}; env['TMPDIR']=str(directory/'tmp')
    command=[sys.executable,str(directory/script),test,'-v']
    if script==C1:
        # Only the historical source-blob lookup uses the real read-only Git history.
        # SCRIPT and the imported implementation still point at the isolated copy.
        loader='import importlib.util,sys,unittest; from pathlib import Path; s=importlib.util.spec_from_file_location(\"mutation_tests\",sys.argv[1]); m=importlib.util.module_from_spec(s); s.loader.exec_module(m); m.REPO=Path(sys.argv[2]); r=unittest.TextTestRunner(verbosity=2).run(unittest.defaultTestLoader.loadTestsFromName(sys.argv[3],m)); raise SystemExit(0 if r.wasSuccessful() else 1)'
        command=[sys.executable,'-c',loader,str(directory/script),str(REPO),test]
    result=subprocess.run(command,cwd=directory,env=env,text=True,capture_output=True,timeout=20)
    log=LOGS/(name+'.log'); log.write_text(result.stdout+result.stderr)
    return dict(command=command,exit_code=result.returncode,log=str(log.relative_to(BASE)),log_sha256=hashlib.sha256(log.read_bytes()).hexdigest(),source_sha256=hashlib.sha256(source.encode()).hexdigest(),test_sha256=hashlib.sha256((REPO/script).read_bytes()).hexdigest())
records=[]
prior_path=BASE/'c2-mutation-review.json'
prior=json.loads(prior_path.read_text()) if prior_path.exists() else {'cases':[]}
by_name={r['name']:r for r in prior['cases']}
for name,script,test,old,new in cases:
    if name in by_name and by_name[name]['killed']:
        records.append(by_name[name]); continue
    for suffix in ('baseline','mutant'):
        oldlog=LOGS/(name+'-'+suffix+'.log')
        if oldlog.exists(): oldlog.rename(LOGS/(name+'-'+suffix+'-initial-setup.log'))
    assert SOURCE.count(old)==1,(name,SOURCE.count(old))
    baseline=run(name+'-baseline',script,test,SOURCE)
    mutant=run(name+'-mutant',script,test,SOURCE.replace(old,new))
    records.append(dict(name=name,test=test,baseline=baseline,mutant=mutant,killed=baseline['exit_code']==0 and mutant['exit_code']==1))
    print(json.dumps({'mutation':name,'baseline_exit':baseline['exit_code'],'mutant_exit':mutant['exit_code'],'killed':records[-1]['killed']}),flush=True)
result={'source_sha256':hashlib.sha256(SOURCE.encode()).hexdigest(),'cases':records,'all_killed':all(x['killed'] for x in records)}
(BASE/'c2-mutation-review.json').write_text(json.dumps(result,indent=2)+'\n')
raise SystemExit(0 if result['all_killed'] else 1)
