"""Optional post-publication read-only glossary browser checks; explicit root launch only."""
from pathlib import Path
import datetime, hashlib, importlib.util, json, os, signal, subprocess
R = Path('/home/mischa/projects/PhysProof/.git/loop-start-receipts/20261012T060018Z')
ROOT = Path('/home/mischa/projects/PhysProof')
BASE = 'https://physproof.thisness.us'
OUT = R / 'public-glossary-951-checks-v6'

def sha(raw): return hashlib.sha256(raw).hexdigest()
def now(): return datetime.datetime.now(datetime.timezone.utc).isoformat()
def require(ok, message):
    if not ok: raise RuntimeError(message)
def write(path, data):
    with path.open('x') as f: json.dump(data, f, indent=2); f.write('\n')

def main():
    spec = importlib.util.spec_from_file_location('glossary_publication_gate', R / 'watch-publication-951.py')
    gate = importlib.util.module_from_spec(spec); spec.loader.exec_module(gate)
    gate.check_identity()
    prior_raw = (R / 's951-public-byte-readback-v2.json').read_bytes(); prior = json.loads(prior_raw)
    require(prior['session_id'] == 951 and prior['integration_tip'] == gate.TIP
            and prior['schema_version'] == 2 and prior['all_verified'] is True,
            'Actual951 verified public receipt v2 required')
    rows = prior['rows']; git_rows = [r for r in rows if r['kind']=='git_source']
    http_rows = {r['route']:r for r in rows if r['kind']=='compiled_worker_response'}
    require(len(rows)==5 and len(git_rows)==3 and all(r['verified'] is True for r in rows)
            and all(r['raw_equal'] is True and r['public_sha256']==r['git_sha256'] for r in git_rows)
            and {r['path'] for r in git_rows}=={'JOURNAL/session-951.md','JOURNAL/session-951.svg','JOURNAL/session-951.mobile.svg'}
            and set(http_rows)=={'/glossary','/glossary-tooltips.js'}, 'Exact five artifact scopes required')
    js = http_rows['/glossary-tooltips.js']; html = http_rows['/glossary']
    require(js['raw_equal'] is True and js['public_sha256']==js['compiled_response_sha256'], 'JavaScript must match raw bytes')
    require(html['comparison']['underlying_worker_body_equal'] is True
            and html['comparison']['normalized_sha256']==html['compiled_response_sha256']
            and html['raw_equal']==html['comparison']['raw_equal']
            and prior['all_raw_equal']==all(r['raw_equal'] for r in rows), 'HTML raw/normalized distinction invalid')
    transport_path = R/'verify-glossary-html-transport-951.py'
    require(sha(transport_path.read_bytes())==prior['transport_verifier_sha256'], 'Transport verifier changed')
    artifacts = Path(prior['artifacts_directory'])
    require(artifacts == R/'s951-public-byte-readback-v2-artifacts', 'Unexpected artifact directory')
    require(all('/' not in name and name not in {'.','..'} and sha((artifacts/name).read_bytes())==digest
                for name,digest in prior['artifacts'].items()), 'Readback artifact bytes changed')
    require(sha((R/'s951-publication-capture.json').read_bytes()) == prior['publication_capture_sha256'], 'Publication capture changed')
    started, _ = gate.resume_start()
    fresh_raw = (R/'s951-deploy-full-freshness.json').read_bytes()
    fresh = gate.validate_freshness(fresh_raw, started)
    require(fresh['head'] == prior['source_commit'] and sha(fresh_raw) == prior['freshness_sha256'], 'Public source/freshness differs')
    require(gate.prepublication_gate(started,fresh['generated']) == prior['prepublication_gate_sha256'], 'Publication guard differs')
    require(gate.check_shipped_source(prior['source_commit']) == prior['canonical_receipt_sha256'], 'Canonical receipt differs')
    require(gate.bundle_binding() == prior['compiled_bundle'], 'Local fixture bundle changed since public byte check')
    source = ROOT/'tests/glossary-tooltips-pages.mjs'
    require(source.read_bytes() == gate.git('show', prior['source_commit']+':tests/glossary-tooltips-pages.mjs'), 'Existing browser suite differs from shipped source')
    suite = R/'glossary-tooltips-pages-public-951-v3.mjs'
    require(sha(suite.read_bytes())=='ae954544582fc689177be752f480e87181ac7280738efdadc22f417549e1f240', 'Private reviewed fixture-routing suite changed')
    browser_transport = R/'verify-glossary-browser-transport-951-v3.py'
    browser_transport_sha = '977c39ecae713c7a46d1a828ba755708dd9c7946ee54474553a96a85a69d3fb8'
    require(sha(browser_transport.read_bytes())==browser_transport_sha, 'Browser-only verifier changed')
    harness = R/'browser-new-terms-public-951-v6.mjs'
    require(sha(harness.read_bytes())=='607e7174533f1bf99947d3d1ada2ffbab61ddab16f67bfb5b75e5f4b1eb48b11', 'Reviewed new-terms harness changed')
    diagnostic_path=R/'glossary-nonread-951-diagnostic/diagnostic.json'
    diagnostic_sha='da92a2314150b0afcafe3d4451b239bf388d5982e83b586d347854144dde2c20'
    diagnostic_script=R/'diagnose-glossary-nonread-951.mjs'
    diagnostic_script_sha='dd746aa9c4057e47436542d809ae4a86c847d3ea266c8bb197266d6a35d8e9bc'
    failed_v5=R/'public-glossary-951-checks-v5/summary.json'
    failed_v5_sha='5660004f961dbf7383daf6117d6382da30827a4876be67d64e695a64564a04ab'
    require(sha(diagnostic_path.read_bytes())==diagnostic_sha and sha(diagnostic_script.read_bytes())==diagnostic_script_sha
            and sha(failed_v5.read_bytes())==failed_v5_sha, 'Diagnostic or preserved v5 failure changed')
    previous = R/'public-glossary-951-checks-v3'
    previous_raw = (previous/'summary.json').read_bytes()
    require(sha(previous_raw)=='0f0b7d44b63859d3ffb3a000200463119f2aa8a37b834ce249e79c99e1d68c3f', 'Reviewed prior browser summary changed')
    previous_summary = json.loads(previous_raw)
    require(previous_summary['verdict']=='FAIL' and previous_summary['publication_session']==951
            and previous_summary['public_source_commit']==prior['source_commit']
            and previous_summary['byte_readback_sha256']==sha(prior_raw)
            and previous_summary['compiled_bundle']==prior['compiled_bundle']
            and previous_summary['source_evidence_unchanged'] is True, 'Prior attempt identity changed')
    require(len(previous_summary['checks'])==2 and previous_summary['checks'][0]['exit_code']==0
            and previous_summary['checks'][1]['exit_code']==1, 'Only successful broad-suite result may be reused')
    for name,digest in previous_summary['artifacts'].items():
        part=Path(name)
        require(not part.is_absolute() and '..' not in part.parts and (previous/part).is_file()
                and not (previous/part).is_symlink() and (previous/part).resolve().is_relative_to(previous)
                and sha((previous/part).read_bytes())==digest, 'Prior attempt artifact changed: '+name)
    broad_raw=(previous/'existing-suite.json').read_bytes(); broad=json.loads(broad_raw)
    require(broad==previous_summary['checks'][0] and broad['test_source_sha256']==sha(suite.read_bytes())
            and broad['repository_suite_sha256']==sha(source.read_bytes())
            and sha((previous/'existing-suite.log').read_bytes())==broad['log_sha256'], 'Successful broad suite binding changed')
    for name in ['dashboard/src/lib/glossary-tooltips.js','dashboard/src/lib/site-registry.js']:
        require((ROOT/name).read_bytes()==gate.git('show',prior['source_commit']+':'+name), 'Canonical imported module differs from shipped source')
    OUT.mkdir(exist_ok=False)
    # Preserve original broad-suite logs/screenshots/receipt byte-for-byte; never rewrite prior failure.
    for name in previous_summary['artifacts']:
        if name in {'existing-suite.json','existing-suite.log'} or name.startswith('existing-suite-screenshots/'):
            dest=OUT/'reused-existing-suite'/name; dest.parent.mkdir(parents=True,exist_ok=True)
            with dest.open('xb') as f:f.write((previous/name).read_bytes())
    reuse={'previous_summary_path':str(previous/'summary.json'),'previous_summary_sha256':sha(previous_raw),
           'previous_overall_verdict':'FAIL','reused_check':'existing-suite','reused_check_exit_code':0,
           'reused_receipt_sha256':sha(broad_raw),'all_previous_artifact_hashes_verified':True,
           'previous_failed_new_terms_retained':True,'scope':'Reuse only the already successful broad suite; no repeat of48 live routes/interactions. Prior new-term failure remains unchanged.'}
    write(OUT/'reuse-provenance.json',reuse)
    reused={**broad,'reused':True,'reuse_provenance':reuse}

    env = os.environ.copy()
    env.pop('SESSION_ID',None); env.pop('PHYSPROOF_SESSION_ID',None)
    env.update(LAKE_NO_EMIT='1', PHYSPROOF_AGENT='Codex public glossary reviewer', PHYSPROOF_INVESTIGATION_ID='glossary-public-readback-951')
    checks = [reused]
    commands = [
        ('new-terms', ['node',str(R/'browser-new-terms-public-951-v6.mjs'),'--output-dir',str(OUT/'new-terms')],
         'Actual public glossary HTML with raw equality or exact browser-only JSD and/or literal beacon, each at most once in either order (JSD0..2-second Date lag), and raw-exact runtime; browser-only prose triggers for conditional expectation, heat-bath and covariances; no same-origin response or KV fixtures.')]
    for name, command, scope in commands:
        localenv = env.copy(); localenv['GLOSSARY_SCREENSHOT_DIR'] = str(OUT/'existing-suite-screenshots')
        receipt = {'started_at':now(),'command':command,'cwd':str(ROOT),'publication_session':951,
            'actual_session_observed':(ROOT/'.session-number').read_text().strip(),
            'source_commit_observed':gate.git('rev-parse','HEAD').decode().strip(), 'public_source_commit':prior['source_commit'],
            'environment':{key:localenv.get(key) for key in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','PHYSPROOF_SESSION_ID','SESSION_ID','LAKE_NO_EMIT','GLOSSARY_SCREENSHOT_DIR']},
            'repository_suite_sha256':sha(source.read_bytes()),
            'private_suite_changes':'Atlas bin/detail fixtures restricted to atlasManifest.hash; imports/root resolved to exact canonical files; every existing assertion preserved',
            'test_source_sha256':sha((suite if name=='existing-suite' else R/'browser-new-terms-public-951-v6.mjs').read_bytes()), 'scope':scope}
        log = OUT/(name+'.log')
        with log.open('xb') as f:
            proc = subprocess.Popen(command,cwd=ROOT,env=localenv,stdout=f,stderr=subprocess.STDOUT,start_new_session=True)
            try:
                code = proc.wait(timeout=600)
            except subprocess.TimeoutExpired:
                # Only stop this runner's own fresh process group, including its browser.
                os.killpg(proc.pid, signal.SIGTERM)
                try: proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    os.killpg(proc.pid, signal.SIGKILL); proc.wait()
                code=124
        receipt.update(finished_at=now(),exit_code=code,log_sha256=sha(log.read_bytes()))
        write(OUT/(name+'.json'),receipt); checks.append(receipt)
        if code != 0: break
    unchanged = ((R/'s951-public-byte-readback-v2.json').read_bytes() == prior_raw and gate.bundle_binding() == prior['compiled_bundle']
                 and (previous/'summary.json').read_bytes()==previous_raw
                 and sha(browser_transport.read_bytes())==browser_transport_sha
                 and sha(transport_path.read_bytes())==prior['transport_verifier_sha256']
                 and sha(diagnostic_path.read_bytes())==diagnostic_sha and sha(diagnostic_script.read_bytes())==diagnostic_script_sha
                 and sha(failed_v5.read_bytes())==failed_v5_sha)
    success = len(checks)==2 and all(c['exit_code']==0 for c in checks) and unchanged
    artifacts = {str(p.relative_to(OUT)):sha(p.read_bytes()) for p in OUT.rglob('*') if p.is_file()}
    write(OUT/'summary.json',{'recorded_at':now(),'verdict':'PASS' if success else 'FAIL','publication_session':951,
        'public_source_commit':prior['source_commit'],'byte_readback_sha256':sha(prior_raw),'compiled_bundle':prior['compiled_bundle'],
        'checks':checks,'reused_broad_suite':reuse,'new_executions':['new-terms'],
        'curl_transport_verifier_sha256':prior['transport_verifier_sha256'], 'browser_transport_verifier_sha256':browser_transport_sha,
        'artifacts':artifacts,'source_evidence_unchanged':unchanged,
        'non_read_diagnostic_sha256':diagnostic_sha,'non_read_diagnostic_script_sha256':diagnostic_script_sha,
        'preserved_v5_failure_sha256':failed_v5_sha,
        'scope':'Read-only post-publication review: broad suite reused byte-for-byte from its successful v3 check; only new-terms executes now. Browser HTML permits only exact observed JSD and/or literal Cloudflare beacon, each at most once in either order, with raw mismatch reported; completed curl readback policy is unchanged. Every non-read request remains aborted; only the exact diagnostic-confirmed JSD request class may appear as expected blocked provider traffic. Unknown non-read requests fail. External Cloudflare scripts are not audited. Disclosed scoped fixtures; no publication, Lean replay or external-source review.'})
    require(success,'Public glossary interaction check failed; preserve logs and inspect before retry')
    print('PASS: one reused successful broad check and one new-term execution; receipts retain raw/transport and actual/fixture distinctions.')

if __name__ == '__main__': main()
