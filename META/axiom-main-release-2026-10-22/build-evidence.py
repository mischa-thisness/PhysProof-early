"""Record genuine incremental-build lineage for the isolated axiom release."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import re
import shutil
import subprocess

META = Path(__file__).resolve().parent
ROOT = META.parent.parent
PRIOR = Path('/home/mischa/.codex/worktrees/axiom-six-constructions-validation/PhysProof/META/axiom-six-constructions-validation-2026-10-21/twelve')
SEED = PRIOR / 'scratch/source'

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def git(*args):
    return subprocess.check_output(['git', *args], cwd=ROOT)

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

def inputs(root):
    paths = [root / 'PhysProof.lean', *(root / 'PhysProof').rglob('*.lean'),
             root / 'lakefile.toml', root / 'lake-manifest.json', root / 'lean-toolchain']
    return {str(p.relative_to(root)): {'sha256': sha(p), 'mtime_ns': p.stat().st_mtime_ns}
            for p in sorted(paths)}

parser = argparse.ArgumentParser()
parser.add_argument('operation', choices=['seed', 'capture', 'finish'])
parser.add_argument('--run', default='01')
parser.add_argument('--retirements', type=int, default=12)
args = parser.parse_args()
assert args.run.isdigit() and len(args.run) == 2
snapshot_name = 'snapshot-before.json' if args.run == '01' else f'snapshot-before{args.run}.json'
build_name = f'full-build{args.run}'
lineage_name = 'build-lineage.json' if args.run == '01' else f'build-lineage{args.run}.json'
if args.operation == 'seed':
    assert not (ROOT / '.lake').exists()
    assert not (SEED / '.lake').is_symlink()
    receipt = json.loads((PRIOR / 'full-build01-result.json').read_text())
    lineage = json.loads((PRIOR / 'build-lineage.json').read_text())
    assert receipt['exit_code'] == 0 and lineage['passed']
    assert sha(PRIOR / 'full-build01.log') == receipt['log_sha256']
    actual_seed = inputs(SEED)
    assert {k: v['sha256'] for k, v in actual_seed.items()} == receipt['inputs']
    subprocess.run(['cp', '-a', '--reflink=always', str(SEED / '.lake'), str(ROOT / '.lake')], check=True)
    preserved = []
    for rel, value in inputs(ROOT).items():
        if rel in actual_seed and value['sha256'] == actual_seed[rel]['sha256']:
            shutil.copy2(SEED / rel, ROOT / rel)
            preserved.append(rel)
    actual = inputs(ROOT)
    revision = git('rev-parse', 'HEAD').decode().strip()
    for rel, value in actual.items():
        assert value['sha256'] == hashlib.sha256(git('show', revision + ':' + rel)).hexdigest(), rel
    assert all(actual[rel] == actual_seed[rel] for rel in preserved)
    record = dict(recorded_utc=now(), source_commit=revision,
                  predecessor_source=receipt['revision'], predecessor_snapshot=str(SEED),
                  predecessor_log_sha256=receipt['log_sha256'], snapshot=str(ROOT),
                  inputs_before=actual, unchanged_inputs_preserved_count=len(preserved),
                  cache_copy='cp -a --reflink=always', source_copy='shutil.copy2 only for identical source bytes',
                  timestamp_normalization=False, artifact_cache=False)
    (META / 'snapshot-before.json').write_text(json.dumps(record, indent=2) + '\n')
    print('Frozen', revision, len(actual), 'inputs;', len(preserved), 'genuine source mtimes preserved')
elif args.operation == 'capture':
    assert args.run != '01' and not (META / snapshot_name).exists()
    actual = inputs(ROOT)
    revision = git('rev-parse', 'HEAD').decode().strip()
    previous_run = f'{int(args.run) - 1:02d}'
    previous_snapshot = 'snapshot-before.json' if previous_run == '01' else f'snapshot-before{previous_run}.json'
    prior = json.loads((META / previous_snapshot).read_text())
    for rel, value in actual.items():
        assert value['sha256'] == hashlib.sha256(git('show', revision + ':' + rel)).hexdigest(), rel
    preserved = [rel for rel, value in actual.items() if value == prior['inputs_before'].get(rel)]
    record = dict(recorded_utc=now(), source_commit=revision, predecessor_source=prior['source_commit'],
                  predecessor_receipt=f'full-build{previous_run}-result.json', snapshot=str(ROOT), inputs_before=actual,
                  unchanged_inputs_preserved_count=len(preserved), timestamp_normalization=False,
                  artifact_cache=False, scope='Retain actual completed release build artifacts; rebuild newly integrated main source')
    (META / snapshot_name).write_text(json.dumps(record, indent=2) + '\n')
    print('Frozen', revision, len(actual), 'inputs;', len(preserved), 'actual input hashes/mtimes unchanged')
else:
    before = json.loads((META / snapshot_name).read_text())
    for suffix in ['', '.exit', '.target']:
        shutil.copy2(ROOT / ('.last-build-output' + suffix), META / (build_name + '.log' + suffix))
    log = META / (build_name + '.log')
    text = log.read_text(errors='replace')
    code = int((META / (build_name + '.log.exit')).read_text())
    matches = re.findall(r'Build completed successfully \((\d+) jobs\)\.', text)
    changes = [rel for rel, value in before['inputs_before'].items()
               if sha(ROOT / rel) != value['sha256'] or (ROOT / rel).stat().st_mtime_ns != value['mtime_ns']]
    stale, missing, artifacts = [], [], {}
    for source in [ROOT / 'PhysProof.lean', *(ROOT / 'PhysProof').rglob('*.lean')]:
        rel = source.relative_to(ROOT).with_suffix('')
        ilean = ROOT / '.lake/build/lib/lean' / rel.with_suffix('.ilean')
        if not ilean.exists():
            missing.append(str(source.relative_to(ROOT)))
        elif ilean.stat().st_mtime_ns < source.stat().st_mtime_ns:
            stale.append(str(source.relative_to(ROOT)))
        for base in ['.lake/build/lib/lean', '.lake/build/ir']:
            stem = ROOT / base / rel
            for artifact in sorted(stem.parent.glob(stem.name + '.*')):
                if artifact.is_file():
                    artifacts[str(artifact.relative_to(ROOT))] = {
                        'sha256': sha(artifact), 'mtime_ns': artifact.stat().st_mtime_ns,
                        'bytes': artifact.stat().st_size}
    passed = code == 0 and bool(matches) and not changes and not stale and not missing
    receipt = dict(schema_version=1, revision=before['source_commit'], checked_at=now(), exit_code=code,
                   scope=f'Local full wrapper build of {args.retirements} axiom retirements integrated with latest fetched Gemini validation work; genuine incremental artifacts, not independent clean kernel replay',
                   inputs={rel: value['sha256'] for rel, value in before['inputs_before'].items()},
                   log='META/axiom-main-release-2026-10-22/' + build_name + '.log', log_sha256=sha(log),
                   jobs=int(matches[-1]) if matches else None)
    (META / (build_name + '-result.json')).write_text(json.dumps(receipt, indent=2) + '\n')
    lineage = dict(source_commit=before['source_commit'], passed=passed,
                   source_input_count=len(before['inputs_before']), source_hash_or_mtime_changes=changes,
                   stale_ileans=stale, missing_ileans=missing,
                   genuinely_built_modules=re.findall(r'\[\d+/\d+\] Built ([^\n]+)', text),
                   project_artifacts_after=artifacts, timestamp_normalization=False,
                   snapshot=str(ROOT), receipt=build_name + '-result.json',
                   scope='Incremental local build with hashes and actual mtimes retained; no independent kernel replay')
    (META / lineage_name).write_text(json.dumps(lineage, indent=2) + '\n')
    print(json.dumps({k: v for k, v in lineage.items() if k not in ['project_artifacts_after', 'genuinely_built_modules']}, indent=2))
    print('Jobs:', receipt['jobs'], 'newly built:', len(lineage['genuinely_built_modules']))
    raise SystemExit(0 if passed else 1)
