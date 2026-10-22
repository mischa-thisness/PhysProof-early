"""Bind the unchanged candidate inputs to the completed full wrapper build."""
from pathlib import Path
import datetime
import hashlib
import json
import re
import shutil

meta = Path(__file__).resolve().parent
root = meta / 'scratch/source'
before = json.loads((meta / 'snapshot-before.json').read_text())
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
for suffix in ['', '.exit', '.target']:
    shutil.copy2(root / ('.last-build-output' + suffix), meta / ('full-build01.log' + suffix))
log = meta / 'full-build01.log'
text = log.read_text(errors='replace')
code = int((meta / 'full-build01.log.exit').read_text())
matches = re.findall(r'Build completed successfully \((\d+) jobs\)\.', text)
changes = [rel for rel, value in before['inputs_before'].items()
           if sha(root / rel) != value['sha256']
           or (root / rel).stat().st_mtime_ns != value['mtime_ns']]
stale, missing, artifacts = [], [], {}
for source in [root / 'PhysProof.lean', *(root / 'PhysProof').rglob('*.lean')]:
    rel = source.relative_to(root).with_suffix('')
    ilean = root / '.lake/build/lib/lean' / rel.with_suffix('.ilean')
    if not ilean.exists():
        missing.append(str(source.relative_to(root)))
    elif ilean.stat().st_mtime_ns < source.stat().st_mtime_ns:
        stale.append(str(source.relative_to(root)))
    for base in ['.lake/build/lib/lean', '.lake/build/ir']:
        stem = root / base / rel
        for artifact in sorted(stem.parent.glob(stem.name + '.*')):
            if artifact.is_file():
                artifacts[str(artifact.relative_to(root))] = {
                    'sha256': sha(artifact), 'mtime_ns': artifact.stat().st_mtime_ns,
                    'bytes': artifact.stat().st_size}
leaf = meta.parent / 'standalone-unitary-build01.log'
shutil.copy2(leaf, meta / 'standalone-unitary-build01.log')
leaf_ok = 'Build completed successfully (2977 jobs).' in leaf.read_text()
passed = code == 0 and bool(matches) and not changes and not stale and not missing and leaf_ok
receipt = dict(
    schema_version=1, revision=before['source_commit'],
    checked_at=datetime.datetime.now(datetime.timezone.utc).isoformat(), exit_code=code,
    scope='Local full wrapper build of twelve axiom retirements, six Lie-group data constructions, three covariance consequences and two constructed translation-generator declarations and derived vacuum uniqueness; '
          'changed closure regenerated from genuinely retained prior project and Mathlib artifacts; '
          'not independent clean kernel replay',
    inputs={rel: value['sha256'] for rel, value in before['inputs_before'].items()},
    log='META/axiom-six-constructions-validation-2026-10-21/twelve/full-build01.log',
    log_sha256=sha(log), jobs=int(matches[-1]) if matches else None)
(meta / 'full-build01-result.json').write_text(json.dumps(receipt, indent=2) + '\n')
lineage = dict(
    source_commit=before['source_commit'], passed=passed,
    source_input_count=len(before['inputs_before']), source_hash_or_mtime_changes=changes,
    stale_ileans=stale, missing_ileans=missing,
    genuinely_built_modules=re.findall(r'\[\d+/\d+\] Built ([^\n]+)', text),
    standalone_unitary_leaf_passed=leaf_ok,
    standalone_unitary_leaf_note='Identical source and genuine completed artifact inherited from six-candidate explicit leaf check',
    standalone_unitary_leaf_log_sha256=sha(leaf), project_artifacts_after=artifacts,
    timestamp_normalization=False, snapshot=str(root), receipt='full-build01-result.json',
    scope='Incremental local build with source hashes and actual mtimes preserved; no independent kernel replay')
(meta / 'build-lineage.json').write_text(json.dumps(lineage, indent=2) + '\n')
dest = root / 'META/axiom-six-constructions-validation-2026-10-21/twelve'
dest.mkdir(parents=True, exist_ok=True)
for name in ['full-build01-result.json', 'full-build01.log']:
    shutil.copy2(meta / name, dest / name)
print(json.dumps({k: v for k, v in lineage.items()
                  if k not in ['project_artifacts_after', 'genuinely_built_modules']}, indent=2))
print('Jobs:', receipt['jobs'], 'newly compiled modules:', len(lineage['genuinely_built_modules']))
raise SystemExit(0 if passed else 1)
