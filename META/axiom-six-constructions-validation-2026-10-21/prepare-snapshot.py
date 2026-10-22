"""Retain genuine previous build metadata, then restore the exact reviewed source."""
from pathlib import Path
import argparse
import datetime
import hashlib
import json
import subprocess

META = Path(__file__).resolve().parent
PRIOR = Path('/home/mischa/.codex/worktrees/axiom-seven-retirement-validation/PhysProof/META/axiom-seven-retirement-validation-2026-10-18')
ROOT = META / 'scratch/source'
GIT = META / 'scratch/git'
OLD = '4ba5ed428b22c2570d84ee1f84efde495860d77a'

def run(args, cwd):
    return subprocess.check_output(args, cwd=cwd)

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def inputs(root):
    paths = [root / 'PhysProof.lean', *(root / 'PhysProof').rglob('*.lean'),
             root / 'lakefile.toml', root / 'lake-manifest.json', root / 'lean-toolchain']
    return {str(p.relative_to(root)): {'sha256': sha(p), 'mtime_ns': p.stat().st_mtime_ns}
            for p in sorted(paths)}

def now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat()

parser = argparse.ArgumentParser()
parser.add_argument('--seed', action='store_true')
parser.add_argument('--freeze')
args = parser.parse_args()
if args.seed:
    predecessor = PRIOR / 'scratch/seven-retirement-source'
    receipt = json.loads((PRIOR / 'full-build01-result.json').read_text())
    lineage = json.loads((PRIOR / 'build-lineage.json').read_text())
    assert receipt['revision'] == OLD and receipt['exit_code'] == 0 and receipt['jobs'] == 9190
    assert lineage['passed'] and sha(PRIOR / 'full-build01.log') == receipt['log_sha256']
    assert not (predecessor / '.env').exists() and not (predecessor / '.lake').is_symlink()
    actual = inputs(predecessor)
    assert {k: v['sha256'] for k, v in actual.items()} == receipt['inputs']
    assert not ROOT.exists() and not GIT.exists()
    ROOT.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(['cp', '-a', '--reflink=always', str(predecessor), str(ROOT)], check=True)
    subprocess.run(['cp', '-a', '--reflink=always', str(PRIOR / 'scratch/seven-retirement-git'),
                    str(GIT)], check=True)
    (ROOT / '.git').write_text('gitdir: ' + str(GIT) + '\n')
    run(['git', 'config', 'core.worktree', str(ROOT)], ROOT)
    assert inputs(ROOT) == actual
    record = {'recorded_utc': now(), 'predecessor_source': OLD,
              'predecessor_snapshot': str(predecessor), 'snapshot': str(ROOT),
              'private_git': str(GIT), 'predecessor_build_log_sha256': receipt['log_sha256'],
              'inputs': actual, 'copy_method': 'cp -a --reflink=always',
              'timestamp_normalization': False}
    (META / 'seed-lineage.json').write_text(json.dumps(record, indent=2) + '\n')
    print('Seeded genuine completed source and artifacts:', len(actual), 'inputs')
if args.freeze:
    new = args.freeze
    assert len(new) == 40 and not (META / 'snapshot-before.json').exists()
    run(['git', 'fetch', '--quiet', '/home/mischa/projects/PhysProof', new], ROOT)
    assert run(['git', 'rev-parse', new], ROOT).decode().strip() == new
    seed = json.loads((META / 'seed-lineage.json').read_text())
    changed = run(['git', 'diff', '--name-only', '-z', OLD, new], ROOT).decode().split('\0')
    deleted = run(['git', 'diff', '--diff-filter=D', '--name-only', '-z', OLD, new], ROOT).decode().split('\0')
    run(['git', 'update-ref', 'HEAD', new], ROOT)
    run(['git', 'read-tree', new], ROOT)
    for rel in filter(None, deleted):
        p = ROOT / rel
        assert p.is_relative_to(ROOT)
        if p.is_file():
            p.unlink()
    restore = list(filter(None, run(['git', 'diff', '--name-only', '-z'], ROOT).decode().split('\0')))
    if restore:
        run(['git', 'restore', '--worktree', '--source=' + new, '--', *restore], ROOT)
    actual = inputs(ROOT)
    for rel, value in actual.items():
        assert value['sha256'] == hashlib.sha256(run(['git', 'show', new + ':' + rel], ROOT)).hexdigest(), rel
    preserved = [rel for rel, value in actual.items()
                 if rel in seed['inputs'] and value['sha256'] == seed['inputs'][rel]['sha256']]
    assert all(actual[rel] == seed['inputs'][rel] for rel in preserved)
    record = {'recorded_utc': now(), 'source_commit': new, 'predecessor_source': OLD,
              'snapshot': str(ROOT), 'private_git': str(GIT), 'inputs_before': actual,
              'input_count': len(actual), 'unchanged_inputs_preserved_count': len(preserved),
              'changed_tracked_paths': list(filter(None, changed)), 'restored_paths': restore,
              'timestamp_normalization': False, 'artifact_cache': False}
    (META / 'snapshot-before.json').write_text(json.dumps(record, indent=2) + '\n')
    print('Frozen', new, len(actual), 'inputs;', len(preserved), 'actual mtimes preserved')
