"""Re-run the replay-acknowledgement mutant matrix for the evidence record.
Mutant: the replay loop skips the last module. Old adapter acknowledged the
input list; new adapter acknowledges only modules whose replay returned."""
import subprocess, pathlib, json, os, re
here = pathlib.Path(__file__).resolve().parent
pkg = here / 'clean'
target = pkg / 'scripts' / 'EnvcheckCoverage.lean'
backup = target.read_text()
def mutate(src, old):
    lines = src.split('\n')
    out = []; first_for_done = False
    for ln in lines:
        if 'for arg in arr do' in ln and not first_for_done:
            ln = ln.replace('for arg in arr do', 'for arg in arr.pop do'); first_for_done = True
        ln = ln.replace('while h : idx < arr.size do', 'while h : idx + 1 < arr.size do')
        out.append(ln)
    return '\n'.join(out)
rows = []
try:
    for label, src in (('old', (here/'EnvOld.lean').read_text()), ('new', (here/'EnvNew.lean').read_text())):
        for mutant in (False, True):
            for workers in ('1', '2'):
                target.write_text(mutate(src, label == 'old') if mutant else src)
                # ENVCHECK_WORKERS is what envcheck.sh reads; it sets the adapter's
                # PHYSPROOF_ENVCHECK_WORKERS itself, overwriting a caller's value.
                env = dict(os.environ, ENVCHECK_WORKERS=workers)
                receipt = pkg / '.lake' / 'envcheck-coverage.json'
                receipt.unlink(missing_ok=True)
                p = subprocess.run(['bash', 'scripts/envcheck.sh', '--force'], cwd=pkg, env=env,
                                   capture_output=True, text=True, timeout=600)
                text = p.stdout + p.stderr
                verdict = 'CLEAN' if 'CLEAN' in text and p.returncode == 0 else 'FAILED'
                why = re.search(r'error: (.*)', text)
                try:
                    effective = json.loads(receipt.read_text()).get('workers')
                except (OSError, ValueError):
                    effective = None
                rows.append({'adapter': label, 'mutant_skips_last_module': mutant, 'workers': workers,
                             'effective_workers': effective,
                             'exit': p.returncode, 'verdict': verdict, 'error': why.group(1) if why else None})
                print(json.dumps(rows[-1]))
finally:
    target.write_text(backup)
(here / 'ack-mutants-v3.json').write_text(json.dumps(rows, indent=1) + '\n')
