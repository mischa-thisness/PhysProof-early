"""Recheck and package exact author evidence without compiling or changing source."""
from pathlib import Path
import difflib
import gzip
import hashlib
import json
import re
import shutil
import subprocess

root = Path.cwd()
task = 'codex-grid-three-box-cluster-operator-access-2026-11-04'
meta = root / 'META' / task
scratch = Path('/home/mischa/.codex/tmp/codex-gemini-collab-2026-11-03')
source_path = 'PhysProof/Targets/GridThreeBoxClusterOperatorAccess.lean'
source = root / source_path
base = 'fad88645fce9975582692c5077587f84c3ff2274'
expected = '8f993a8fdd9a6ab9a82be0d8f22ebf1f0ba5166c7963b79c7ac3bdf2c3145e3a'
def sha(b):
    return hashlib.sha256(b).hexdigest()
def write(name, obj):
    (meta / name).write_text(json.dumps(obj, indent=2) + '\n')
def raw_bytes(path):
    return path.read_bytes() if path.exists() else gzip.decompress(Path(str(path) + '.gz').read_bytes())
current = source.read_bytes()
assert sha(current) == expected
assert current == (meta / 'source-attempt-2.target.lean.txt').read_bytes()
initial = (meta / 'source-initial.lean.txt').read_bytes()
assert initial == (meta / 'source-attempt-1.target.lean.txt').read_bytes()
text = current.decode()
pins = json.loads((meta / 'imports-and-reading.json').read_text())
for row in pins['manuals'] + pins['dependencies']:
    assert sha((root / row['path']).read_bytes()) == row['sha256'], row['path']
for row in json.loads((meta / 'protected-inputs.json').read_text()):
    b = subprocess.check_output(['git', 'show', base + ':' + row['path']], cwd=root)
    assert b == (root / row['path']).read_bytes()
    assert sha(b) == row['sha256']

# A named argument assignment within parentheses is not the declaration body.
def header(s, start):
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    for pos in range(start, len(s)):
        ch = s[pos]
        if ch in '([{':
            stack.append(ch)
        elif ch in ')]}':
            assert stack and stack.pop() == pairs[ch]
        elif s.startswith(':=', pos) and not stack:
            return s[start:pos].rstrip()
    raise AssertionError('No top-level assignment')
def declarations(s):
    starts = list(re.finditer(r'^(?:(private)\s+)?(def|abbrev|theorem|example)\b[^\n]*', s, re.M))
    result = []
    for idx, match in enumerate(starts):
        if match[1] or match[2] == 'abbrev':
            continue
        end = starts[idx + 1].start() if idx + 1 < len(starts) else s.index('\n#check', match.start())
        block = s[match.start():end].rstrip()
        h = header(s, match.start())
        name = re.match(r'(?:def|theorem)\s+(\w+)', h)
        result.append({'kind': match[2], 'name': name[1] if name else None,
                       'line': s[:match.start()].count('\n') + 1,
                       'header': h, 'block': block})
    return result
old, new = declarations(initial.decode()), declarations(text)
assert len(old) == len(new) == 7
public, controls = [], []
for a, b in zip(old, new):
    assert a['kind'] == b['kind'] and a['name'] == b['name']
    assert a['header'] == b['header']
    item = {k: b[k] for k in ['kind', 'name', 'line', 'header']}
    item.update({'initial_header_sha256': sha(a['header'].encode()),
                 'final_header_sha256': sha(b['header'].encode()),
                 'header_byte_identical': True,
                 'complete_block_byte_identical': a['block'] == b['block'],
                 'initial_complete_block_sha256': sha(a['block'].encode()),
                 'final_complete_block_sha256': sha(b['block'].encode())})
    (controls if b['kind'] == 'example' else public).append(item)
assert len(public) == 3 and len(controls) == 4
assert all(x['complete_block_byte_identical'] for x in public)
write('statement-preservation.json', {
    'initial_source_sha256': sha(initial), 'final_source_sha256': expected,
    'initial_lines': len(initial.decode().splitlines()), 'final_lines': len(text.splitlines()),
    'public_declarations': public, 'controls': controls,
    'header_parser': 'Balanced parentheses, brackets and braces; only top-level := ends header.',
    'delta': 'Private compression normalization uses actual norm-one facts; leakage helper uses explicit public-configuration H-bit rfl values; unused simp removal and final control proof normalization. All complete public declarations and all four control headers are byte-identical.',
})
rows = []
for i in [1, 2]:
    receipt = json.loads((meta / f'attempt-{i}.json').read_text())
    data = raw_bytes(meta / receipt['raw_log'])
    assert sha(data) == receipt['raw_log_sha256'] and len(data) == receipt['raw_log_bytes']
    snap = (meta / receipt['sources']['target']['snapshot']).read_bytes()
    assert sha(snap) == receipt['sources']['target']['sha256']
    assert receipt['exit_code'] == int((meta / f'build-attempt-{i}.exit').read_text())
    assert receipt['exit_code'] == int((meta / f'build-attempt-{i}.log.exit').read_text())
    log = data.decode()
    assert f'/bin/lean {source}' in log
    errors = re.findall(r'^error: ' + re.escape(source_path) + r':.*', log, re.M)
    warnings = re.findall(r'^warning: ' + re.escape(source_path) + r':.*', log, re.M)
    reports = []
    for entry in public:
        name = entry['name']
        report = re.search("'PhysProof.GridAreaLaw." + re.escape(name) + r"' depends on axioms: \[([^]]*)\]", log)
        assert report
        axioms = [v.strip() for v in report[1].split(',')]
        reports.append({'name': name, 'axioms': axioms, 'complete_report': report[0]})
        assert f'#check {name}' in text and f'assert_pure_kernel {name}' in text
        assert f'#print axioms {name}' in text
        if i == 2:
            assert set(axioms) <= {'propext', 'Classical.choice', 'Quot.sound'}
    built = re.search(r'Built PhysProof.Targets.GridThreeBoxClusterOperatorAccess \(([^)]+)\)', log)
    rows.append({'attempt': i, 'result': 'FAILED' if receipt['exit_code'] else 'PASS',
                 'source_sha256': sha(snap), 'exit_code': receipt['exit_code'],
                 'raw_sha256': sha(data), 'raw_bytes': len(data),
                 'own_errors': len(errors), 'own_warnings': len(warnings),
                 'error_lines': errors, 'warning_lines': warnings,
                 'own_target_elapsed': built[1] if built else None,
                 'wrapper_elapsed_seconds': receipt['elapsed_seconds'],
                 'axiom_reports': reports})
    if i == 2:
        assert not errors and not warnings
        assert 'Build completed successfully (18434 jobs).' in log
        assert built[1] == '4.1s'
        start = log.rfind('ℹ [18433/18434] Built PhysProof.Targets.GridThreeBoxClusterOperatorAccess')
        assert start >= 0
        (meta / 'validation-output.txt').write_text(log[start:])
assert [x['exit_code'] for x in rows] == [1, 0]
assert rows[0]['own_errors'] == 4 and rows[0]['own_warnings'] == 8
assert not re.search(r'\b(sorry|axiom|native_decide)\b', text)
assert not re.search(r'set_option\s+(maxHeartbeats|maxRecDepth)', text)
write('validation.json', {
    'final_source_sha256': expected, 'attempts': rows,
    'final_jobs': 18434, 'public_exports': 3, 'definitions': 1, 'theorems': 2,
    'checks': 3, 'pure_guards': 3, 'inline_controls': 4,
    'attempt1_boundary': 'Whole package FAILED: three root helper/control goals and one propagated action-theorem sorryAx guard. Definition and compression-constraint guards passing do not validate the package.',
    'budgets': 'Default wrapper/source limits; no overrides.',
    'inherited_messages': 'Full raw stream retains dependency diagnostics and replayed seed-path traces. Zero own diagnostics is not zero dependency diagnostics.',
    'grade': 'Author targeted incremental wrapper compilation with private seeded cache, plus independent source/evidence review. Not independent clean replay, external kernel, canonical integration or publication.',
    'pin_counts': {'manuals': len(pins['manuals']), 'dependencies_and_toolchain': len(pins['dependencies']), 'protected_base_inputs': 6},
})
compression = []
for name in ['build-attempt-1.log', 'wrapper-attempt-1.log', 'build-attempt-2.log',
             'wrapper-attempt-2.log', 'source-attempt-1-to-2.diff']:
    path = meta / name
    b = raw_bytes(path)
    packed = gzip.compress(b, mtime=0)
    zipped = meta / (name + '.gz')
    zipped.write_bytes(packed)
    assert gzip.decompress(zipped.read_bytes()) == b
    compression.append({'raw_path': name, 'gzip_path': zipped.name,
                        'raw_sha256': sha(b), 'raw_bytes': len(b),
                        'gzip_sha256': sha(packed), 'gzip_bytes': len(packed),
                        'roundtrip_exact': True})
write('compression.json', compression)
reviews = {
    'operator-access-parent-initial-review.json': 'review-parent-initial.json',
    'operator-access-parent-final-source-review.json': 'review-parent.json',
    'maximal-operator-access-initial-review.json': 'review-maximal-initial.json',
    'maximal-operator-access-final-review.json': 'review-maximal.json',
    'loop-operator-access-initial-review.json': 'review-loop-initial.json',
    'loop-operator-access-final-review.json': 'review-loop.json',
}
for src, dest in reviews.items():
    if (scratch / src).exists():
        shutil.copyfile(scratch / src, meta / dest)
print(json.dumps({'source': expected, 'exits': [x['exit_code'] for x in rows],
                  'errors_warnings': [[x['own_errors'], x['own_warnings']] for x in rows],
                  'public_declarations_byte_identical': True, 'control_headers_byte_identical': True,
                  'roundtrips': len(compression),
                  'reviews_present': sorted(p.name for p in meta.glob('review-*.json'))}))
