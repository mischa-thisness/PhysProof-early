"""Package exact author attempt evidence; no build or repository mutation outside owned META."""
from pathlib import Path
import gzip
import hashlib
import json
import re

root = Path.cwd()
task = 'codex-grid-three-box-cluster-region-recovery-2026-11-04'
meta = root / 'META' / task
source = root / 'PhysProof/Targets/GridThreeBoxClusterRegionRecovery.lean'
sha = lambda data: hashlib.sha256(data).hexdigest()
source_rel = str(source.relative_to(root))
source_bytes = source.read_bytes()
names = [
    'threeBoxClusterRegionErasure',
    'threeBoxClusterRegionDecoder_channel_identity',
    'threeBoxClusterRegionDecoder_reference_recovery',
    'threeBoxCluster_region_correction_iff_complement_private',
]
initial = (meta / 'source-initial.lean.txt').read_bytes()
added = b'open PhysProof.QuantumDarwinism.FiniteQuantumRecordDiscrimination\n'
assert source_bytes.count(added) == 1 and source_bytes.replace(added, b'') == initial
preservation = {
    'initial_sha256': sha(initial), 'final_sha256': sha(source_bytes),
    'exact_delta': 'One namespace opening for the existing binarySuccess name; no other byte changed.',
    'all_public_declarations_including_bodies_byte_identical': True,
    'all_four_complete_control_blocks_byte_identical': True,
    'public_exports': names, 'public_definition_count': 1, 'public_theorem_count': 3,
    'controls': 4,
}
(meta / 'statement-preservation.json').write_text(json.dumps(preservation, indent=2) + '\n')
rows = []
storage = []
for i in (1, 2):
    receipt = json.loads((meta / f'attempt-{i}.json').read_text())
    raw_path = meta / receipt['raw_log']
    raw = raw_path.read_bytes() if raw_path.exists() else gzip.decompress(raw_path.with_suffix('.log.gz').read_bytes())
    assert sha(raw) == receipt['raw_log_sha256'] and len(raw) == receipt['raw_log_bytes']
    snapshot = meta / receipt['sources']['target']['snapshot']
    assert sha(snapshot.read_bytes()) == receipt['sources']['target']['sha256']
    assert int((meta / f'build-attempt-{i}.exit').read_text()) == receipt['exit_code']
    assert int((meta / f'build-attempt-{i}.log.exit').read_text()) == receipt['exit_code']
    text = raw.decode()
    own = re.findall(r'^(error|warning): ' + re.escape(source_rel) + r':.*$', text, re.M)
    own_lines = re.findall(r'^(?:error|warning): ' + re.escape(source_rel) + r':.*$', text, re.M)
    axioms = {}
    checks = {}
    for name in names:
        pattern = (r"info: " + re.escape(source_rel) + r":\d+:\d+: 'PhysProof.GridAreaLaw\." +
                   re.escape(name) + r"' depends on axioms: \[([^]]*)\]")
        reports = re.findall(pattern, text)
        assert len(reports) == 1, (i, name, reports)
        deps = [x.strip() for x in reports[0].split(',')]
        assert set(deps) == {'propext', 'Classical.choice', 'Quot.sound'}
        axioms[name] = deps
        checks[name] = bool(re.search(r'info: ' + re.escape(source_rel) + r':\d+:\d+: PhysProof.GridAreaLaw\.' + re.escape(name) + r'(?:\s|\.)', text))
        assert checks[name]
        assert f'assert_pure_kernel {name}\n'.encode() in snapshot.read_bytes()
    own_invocation = any(str(source) in line and '/bin/lean ' in line for line in text.splitlines())
    assert own_invocation
    timing = re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionRecovery \(([^)]+)\)', text)
    status = 'PASS' if receipt['exit_code'] == 0 else 'FAILED'
    rows.append({
        'attempt': i, 'status': status, 'exit_code': receipt['exit_code'],
        'source_sha256': sha(snapshot.read_bytes()), 'raw_sha256': sha(raw), 'raw_bytes': len(raw),
        'own_compiler_invocation': own_invocation, 'own_leaf_time': timing.group(1),
        'own_error_count': own.count('error'), 'own_warning_count': own.count('warning'),
        'own_diagnostics': own_lines, 'checks': checks, 'axiom_reports': axioms,
        'guards': 'Four exact named guards in the attempted source; all four reports are standard trio.',
        'boundary': ('Whole package passed, including all four controls.' if status == 'PASS' else
                     'Whole package failed on unknown binarySuccess in a control despite passing public guards.'),
        'jobs': 18434,
    })
    for kind in ['build', 'wrapper']:
        path = meta / f'{kind}-attempt-{i}.log'
        data = path.read_bytes() if path.exists() else gzip.decompress(Path(str(path) + '.gz').read_bytes())
        zipped = gzip.compress(data, mtime=0)
        out = Path(str(path) + '.gz')
        out.write_bytes(zipped)
        assert gzip.decompress(zipped) == data
        storage.append({'original': path.name, 'compressed': out.name, 'raw_sha256': sha(data),
                        'raw_bytes': len(data), 'gzip_sha256': sha(zipped), 'gzip_bytes': len(zipped),
                        'roundtrip_exact': True,
                        'trailing_whitespace_lines_preserved': sum(bool(re.search(rb'[\t ]+$', l)) for l in data.splitlines())})
    lines = text.splitlines()
    start = next(j for j, line in enumerate(lines) if re.search(r'(?:Built|Building) PhysProof.Targets.GridThreeBoxClusterRegionRecovery ', line))
    excerpt = '\n'.join(line.rstrip() for line in lines[start:]) + '\n'
    (meta / f'build-attempt-{i}.excerpt.txt').write_text(excerpt)
assert rows[-1]['own_error_count'] == 0 and rows[-1]['own_warning_count'] == 0
assert source_bytes == (meta / 'source-attempt-2.target.lean.txt').read_bytes()
path = meta / 'source-attempt-1-to-2.diff'
data = path.read_bytes() if path.exists() else gzip.decompress(Path(str(path) + '.gz').read_bytes())
zipped = gzip.compress(data, mtime=0)
Path(str(path) + '.gz').write_bytes(zipped)
assert gzip.decompress(zipped) == data
storage.append({'original': path.name, 'compressed': path.name + '.gz', 'raw_sha256': sha(data),
                'raw_bytes': len(data), 'gzip_sha256': sha(zipped), 'gzip_bytes': len(zipped),
                'roundtrip_exact': True,
                'trailing_whitespace_lines_preserved': sum(bool(re.search(rb'[\t ]+$', l)) for l in data.splitlines())})
(meta / 'storage.json').write_text(json.dumps({'lossless_artifacts': storage,
    'readable_excerpt_grade': 'Own target output with trailing whitespace removed for review; full raw byte stream is retained losslessly in gzip.'}, indent=2) + '\n')
(meta / 'validation.json').write_text(json.dumps({
    'source': source_rel, 'final_source_sha256': sha(source_bytes),
    'final_line_count': len(source_bytes.splitlines()), 'attempts': rows,
    'exit_sequence': [x['exit_code'] for x in rows],
    'command': ['bash', 'scripts/lake-build.sh', 'PhysProof.Targets.GridThreeBoxClusterRegionRecovery'],
    'limits': 'Author targeted seeded incremental compilation only. Cached dependency diagnostics/traces remain verbatim. No independent clean replay, external-kernel replay, canonical integration or publication claim.',
    'budget_overrides': False, 'new_admissions_or_axioms': False,
}, indent=2) + '\n')
print(json.dumps({'attempts': [(x['attempt'], x['status']) for x in rows], 'lossless_artifacts': len(storage), 'final_sha256': sha(source_bytes)}))
