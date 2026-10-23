"""Source-bound full wrapper build with genuine incremental cache lineage."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess

META = Path(__file__).resolve().parent
ROOT = META.parents[1]

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def inputs(root):
    files = [root / 'PhysProof.lean', *root.glob('PhysProof/**/*.lean'),
             root / 'lakefile.toml', root / 'lake-manifest.json', root / 'lean-toolchain']
    return {str(p.relative_to(root)): {'sha256': sha(p), 'mtime_ns': p.stat().st_mtime_ns}
            for p in sorted(files)}

def save(name, value):
    (META / name).write_text(json.dumps(value, indent=2) + '\n')

parser = argparse.ArgumentParser()
parser.add_argument('operation', choices=['seed', 'run'])
parser.add_argument('--seed')
parser.add_argument('--run', default='01')
args = parser.parse_args()
assert re.fullmatch(r'\d{2}', args.run)
if args.operation == 'seed':
    seed = Path(args.seed).resolve()
    assert not (ROOT / '.lake').exists() and not (seed / '.lake').is_symlink()
    before = inputs(seed)
    subprocess.run(['cp', '-a', '--reflink=always', str(seed / '.lake'), str(ROOT / '.lake')], check=True)
    preserved = []
    for rel, value in inputs(ROOT).items():
        if value['sha256'] == before.get(rel, {}).get('sha256'):
            shutil.copy2(seed / rel, ROOT / rel)
            preserved.append(rel)
    assert before == inputs(seed), 'Seed sources changed during private cache copy'
    save('cache-lineage.json', dict(recorded_utc=now(), seed=str(seed),
         source_inputs=before, genuine_source_mtimes_preserved=preserved,
         cache_copy='cp -a --reflink=always', timestamp_normalization=False,
         scope='Private copy from a stopped reviewed worker cache; local incremental build, not clean replay'))
    print('Copied private incremental cache; preserved genuine metadata for', len(preserved), 'identical inputs')
else:
    prefix = 'full-build' + args.run
    assert not (META / (prefix + '-result.json')).exists()
    revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    before = inputs(ROOT)
    for rel, value in before.items():
        committed = subprocess.check_output(['git', 'show', revision + ':' + rel], cwd=ROOT)
        assert hashlib.sha256(committed).hexdigest() == value['sha256'], 'Uncommitted proof input: ' + rel
    save(prefix + '-inputs.json', before)
    env = os.environ.copy()
    env.pop('PHYSPROOF_SESSION_ID', None)
    env.update(PHYSPROOF_AGENT='Codex user-authorized axiom release integrator',
               PHYSPROOF_INVESTIGATION_ID=META.name, PHYSPROOF_COORDINATION_ROLE='integrator', LAKE_NO_EMIT='1')
    start = now()
    log = META / (prefix + '.log')
    with log.open('w') as stream:
        result = subprocess.run(['bash', 'scripts/lake-build.sh'], cwd=ROOT, env=env,
                                stdout=stream, stderr=subprocess.STDOUT)
    after = inputs(ROOT)
    text = log.read_text(errors='replace')
    matches = re.findall(r'Build completed successfully \((\d+) jobs\)', text)
    changed = [p for p in before if before[p] != after.get(p)]
    added = sorted(set(after) - set(before))
    missing, stale, artifacts = [], [], {}
    for source in [ROOT / 'PhysProof.lean', *ROOT.glob('PhysProof/**/*.lean')]:
        rel = source.relative_to(ROOT).with_suffix('')
        ilean = ROOT / '.lake/build/lib/lean' / rel.with_suffix('.ilean')
        if not ilean.is_file():
            missing.append(str(source.relative_to(ROOT)))
        elif ilean.stat().st_mtime_ns < source.stat().st_mtime_ns:
            stale.append(str(source.relative_to(ROOT)))
        for base in ['.lake/build/lib/lean', '.lake/build/ir']:
            stem = ROOT / base / rel
            for artifact in sorted(stem.parent.glob(stem.name + '.*')):
                if artifact.is_file():
                    artifacts[str(artifact.relative_to(ROOT))] = dict(sha256=sha(artifact),
                        mtime_ns=artifact.stat().st_mtime_ns, bytes=artifact.stat().st_size)
    passed = result.returncode == 0 and bool(matches) and not changed and not added and not missing and not stale
    receipt = dict(schema_version=1, revision=revision, started_at=start, checked_at=now(),
                   exit_code=result.returncode, scope='Local full wrapper build of scalar joint spectral construction and axiom retirement with landed Gemini validation sources; genuine incremental artifacts, not independent clean kernel replay',
                   inputs={p: v['sha256'] for p, v in before.items()}, log=str(log.relative_to(ROOT)),
                   log_sha256=sha(log), jobs=int(matches[-1]) if matches else None)
    save(prefix + '-result.json', receipt)
    lineage = dict(passed=passed, source_commit=revision, source_input_count=len(before),
                   changed_inputs=changed, added_inputs=added, missing_ileans=missing,
                   stale_ileans=stale, project_artifacts_after=artifacts, timestamp_normalization=False,
                   genuinely_built_modules=re.findall(r'\[\d+/\d+\] Built ([^\n]+)', text))
    save('build-lineage' + args.run + '.json', lineage)
    print(json.dumps({k: (len(v) if isinstance(v, list) else v) for k, v in lineage.items() if k != 'project_artifacts_after'}))
    print('Jobs:', receipt['jobs'], 'exit:', result.returncode)
    print('\n'.join(line for line in text.splitlines() if 'error:' in line))
    raise SystemExit(0 if passed else 1)
