"""Package and recheck the exact first-attempt proof evidence without compiling."""
from pathlib import Path
import gzip
import hashlib
import json
import re
import shutil
import subprocess

root = Path.cwd()
task = 'codex-grid-three-box-cluster-logical-z-support-2026-11-04'
meta = root / 'META' / task
scratch = Path('/home/mischa/.codex/tmp/codex-gemini-collab-2026-11-03')
source_path = 'PhysProof/Targets/GridThreeBoxClusterLogicalZSupport.lean'
source = root / source_path
expected_source = '1761cdb023fc5a2db41340bf06b55f4b29ed7800e7330331b257bd58c3f8f98f'
base = '094a695cf55c48b0b5a582d1a1460cef85bc9189'
def sha(data):
    return hashlib.sha256(data).hexdigest()
def write(name, obj):
    (meta / name).write_text(json.dumps(obj, indent=2) + '\n')
data = source.read_bytes()
assert sha(data) == expected_source
assert data == (meta / 'source-initial.lean.txt').read_bytes()
assert data == (meta / 'source-attempt-1.target.lean.txt').read_bytes()
text = data.decode()
pins = json.loads((meta / 'imports-and-reading.json').read_text())
for row in pins['manuals'] + pins['dependencies']:
    assert sha((root / row['path']).read_bytes()) == row['sha256'], row['path']
for row in pins['external_patterns']:
    assert sha(Path(row['absolute_external_path']).read_bytes()) == row['sha256']
for row in json.loads((meta / 'protected-inputs.json').read_text()):
    old = subprocess.check_output(['git', 'show', base + ':' + row['path']], cwd=root)
    assert old == (root / row['path']).read_bytes()
    assert sha(old) == row['sha256']

# Stop at the declaration body's top-level assignment, not named arguments.
def full_header(start):
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    pos = start
    while pos < len(text):
        ch = text[pos]
        if ch in '([{':
            stack.append(ch)
        elif ch in ')]}':
            assert stack and stack.pop() == pairs[ch]
        elif text.startswith(':=', pos) and not stack:
            return text[start:pos].rstrip()
        pos += 1
    raise AssertionError('No top-level body assignment')
public = []
for match in re.finditer(r'^theorem (\w+)', text, re.M):
    header = full_header(match.start())
    public.append({'name': match[1], 'line': text[:match.start()].count('\n') + 1,
                   'header': header, 'header_sha256': sha(header.encode()),
                   'initial_final_byte_identical': True})
controls = []
for match in re.finditer(r'^example\b', text, re.M):
    header = full_header(match.start())
    controls.append({'line': text[:match.start()].count('\n') + 1,
                     'header': header, 'header_sha256': sha(header.encode()),
                     'initial_final_byte_identical': True})
assert len(public) == 2 and len(controls) == 4
write('statement-preservation.json', {
    'initial_sha256': expected_source, 'final_sha256': expected_source,
    'initial_equals_current_equals_attempt1': True, 'whole_source_byte_identical': True,
    'source_lines': len(text.splitlines()), 'attempts': [1],
    'source_delta': 'None; sole first attempt passed unchanged.',
    'public_declarations': public, 'controls': controls,
    'header_parser': 'Balanced parentheses/brackets/braces; top-level := terminates header.',
})
receipt = json.loads((meta / 'attempt-1.json').read_text())
raw_file = meta / receipt['raw_log']
raw = raw_file.read_bytes() if raw_file.exists() else gzip.decompress(Path(str(raw_file) + '.gz').read_bytes())
assert sha(raw) == receipt['raw_log_sha256']
assert len(raw) == receipt['raw_log_bytes']
assert receipt['exit_code'] == 0
assert (meta / 'build-attempt-1.exit').read_text().strip() == '0'
assert (meta / 'build-attempt-1.log.exit').read_text().strip() == '0'
log = raw.decode()
assert f'/bin/lean {source}' in log
assert 'Build completed successfully (18418 jobs).' in log
assert 'Built PhysProof.Targets.GridThreeBoxClusterLogicalZSupport (13s)' in log
own_diagnostics = re.findall(r'^(?:error|warning): ' + re.escape(source_path) + r':.*', log, re.M)
assert not own_diagnostics
axioms = []
for item in public:
    name = item['name']
    report = re.search("'PhysProof.GridAreaLaw." + re.escape(name) + r"' depends on axioms: \[([^]]*)\]", log)
    assert report
    observed = [x.strip() for x in report[1].split(',')]
    assert observed == ['propext', 'Classical.choice', 'Quot.sound']
    assert f'#check {name}' in text and f'assert_pure_kernel {name}' in text
    assert f'#print axioms {name}' in text
    axioms.append({'name': name, 'axioms': observed, 'complete_report': report[0]})
assert not re.search(r'\b(sorry|axiom|native_decide)\b', text)
assert not re.search(r'set_option\s+(maxHeartbeats|maxRecDepth)', text)
start = log.rfind('ℹ [18417/18418] Built PhysProof.Targets.GridThreeBoxClusterLogicalZSupport')
assert start >= 0
(meta / 'validation-output.txt').write_text(log[start:])
write('validation.json', {
    'source_sha256': expected_source, 'source_lines': 264, 'attempts': [
        {'number': 1, 'result': 'PASS', 'exit_code': 0, 'log_exit_code': 0,
         'raw_sha256': sha(raw), 'raw_bytes': len(raw), 'jobs': 18418,
         'own_leaf_seconds': 13, 'wrapper_elapsed_seconds': receipt['elapsed_seconds'],
         'own_warnings': 0, 'own_errors': 0, 'public_checks': 2, 'pure_guards': 2,
         'inline_controls': 4, 'axiom_reports': axioms}],
    'prior_failures': [], 'source_delta': None,
    'budgets': 'Default runner/source limits; no overrides.',
    'inherited_messages': 'Full raw stream retains dependency diagnostics and replayed seed-path traces; zero own diagnostics does not mean zero dependency warnings.',
    'grade': 'Author targeted incremental wrapper compilation using private seeded cache; independent source/evidence review, not reviewer compilation, clean replay, external kernel, canonical integration or publication.',
    'pin_counts': {'manuals': 12, 'local_dependencies_and_toolchain': 16, 'external_pattern': 1, 'protected_base_inputs': 6},
})
compression = []
for name in ['build-attempt-1.log', 'wrapper-attempt-1.log']:
    path = meta / name
    zipped = meta / (name + '.gz')
    original = path.read_bytes() if path.exists() else gzip.decompress(zipped.read_bytes())
    compressed = gzip.compress(original, mtime=0)
    zipped.write_bytes(compressed)
    assert gzip.decompress(zipped.read_bytes()) == original
    compression.append({'raw_path': name, 'gzip_path': zipped.name,
                        'raw_sha256': sha(original), 'raw_bytes': len(original),
                        'gzip_sha256': sha(compressed), 'gzip_bytes': len(compressed),
                        'roundtrip_exact': True})
write('compression.json', compression)
reviews = {
    'logical-z-support-parent-initial-review.json': 'review-parent-initial.json',
    'logical-z-support-parent-final-review.json': 'review-parent.json',
    'maximal-logical-z-support-final-review.json': 'review-maximal.json',
    'loop-logical-z-support-final-review.json': 'review-loop.json',
}
for src, dest in reviews.items():
    if (scratch / src).exists():
        shutil.copyfile(scratch / src, meta / dest)
print(json.dumps({'source': expected_source, 'public_theorems': len(public),
                  'control_lines': [c['line'] for c in controls],
                  'pins_checked': 29, 'protected_checked': 6,
                  'reviews_present': sorted(p.name for p in meta.glob('review-*.json')),
                  'compression_roundtrips': len(compression)}))
