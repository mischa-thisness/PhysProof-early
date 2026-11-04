"""Recheck and package retained proof evidence; never invokes a compiler."""
from pathlib import Path
import difflib
import gzip
import hashlib
import json
import re
import shutil
import subprocess

root = Path.cwd()
task = 'codex-grid-diagonal-ground-2026-11-04'
meta = root / 'META' / task
scratch = Path('/home/mischa/.codex/tmp/codex-gemini-collab-2026-11-03')
source_path = 'PhysProof/Physics/Quantum/GridDiagonalGround.lean'
base = '2614e5ec7139938e097fb4c25d3ace7cb33a07f7'
expected = 'ac7e0b4b85f07a5164ad389ee91afecada0d26d7d46ffe3ffa61fc1967ce6f29'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def write(name, value):
    (meta / name).write_text(json.dumps(value, indent=2) + '\n')


def retained(name):
    path = meta / name
    return path.read_bytes() if path.exists() else gzip.decompress(
        (meta / (name + '.gz')).read_bytes())


current = (root / source_path).read_bytes()
initial = (meta / 'source-initial.lean.txt').read_bytes()
assert sha(current) == expected
assert current == (meta / 'source-attempt-2.target.lean.txt').read_bytes()
assert initial == (meta / 'source-attempt-1.target.lean.txt').read_bytes()
text = current.decode()
pins = json.loads((meta / 'imports-and-reading.json').read_text())
for row in pins['manuals'] + pins['dependencies']:
    assert sha((root / row['path']).read_bytes()) == row['sha256'], row['path']
for row in json.loads((meta / 'protected-inputs.json').read_text()):
    content = (root / row['path']).read_bytes()
    assert sha(content) == row['sha256']
    assert content == subprocess.check_output(['git', 'show', base + ':' + row['path']], cwd=root)


def header_at(source, start):
    """Named arguments inside balanced delimiters do not terminate a header."""
    stack = []
    pairs = {')': '(', ']': '[', '}': '{'}
    pos = start
    while pos < len(source):
        char = source[pos]
        if char in '([{':
            stack.append(char)
        elif char in ')]}':
            assert stack and stack.pop() == pairs[char]
        elif source.startswith(':=', pos) and not stack:
            return source[start:pos].rstrip()
        pos += 1
    raise AssertionError('Missing top-level declaration assignment')


def declarations(source, pattern):
    result = []
    for match in re.finditer(pattern, source, re.M):
        tail = source[match.end():]
        end = re.search(r'\n(?=(?:private |theorem |def |example\b|#|assert_|end|/--|--))', tail)
        stop = match.end() + end.start() if end else len(source)
        result.append({'name': match[1] if match.lastindex else None,
                       'line': source[:match.start()].count('\n') + 1,
                       'header': header_at(source, match.start()),
                       'declaration': source[match.start():stop].rstrip()})
    return result


public = declarations(text, r'^theorem (\w+)')
old_public = declarations(initial.decode(), r'^theorem (\w+)')
controls = declarations(text, r'^example\b')
old_controls = declarations(initial.decode(), r'^example\b')
assert len(public) == len(old_public) == 2
assert len(controls) == len(old_controls) == 4
for new, old in zip(public + controls, old_public + old_controls):
    new['header_sha256'] = sha(new['header'].encode())
    new['header_byte_identical'] = new['header'] == old['header']
    new['complete_declaration_byte_identical'] = new['declaration'] == old['declaration']
    assert new['header_byte_identical']
assert all(x['complete_declaration_byte_identical'] for x in public)
assert [x['complete_declaration_byte_identical'] for x in controls] == [False, True, True, False]
write('statement-preservation.json', {
    'initial_sha256': sha(initial), 'final_sha256': expected,
    'source_lines_initial_final': [len(initial.decode().splitlines()), len(text.splitlines())],
    'public_declarations': public, 'controls': controls,
    'delta': 'Only first/fourth control tactic sequencing changed; both complete public declarations and all control headers exact.',
    'header_parser': 'Balanced parentheses/brackets/braces; top-level := terminates the header.',
})
delta = ''.join(difflib.unified_diff(initial.decode().splitlines(keepends=True),
                                  text.splitlines(keepends=True),
                                  fromfile='attempt-1', tofile='attempt-2')).encode()
assert retained('source-delta-1-to-2.diff') == delta

attempts = []
for number in [1, 2]:
    receipt = json.loads((meta / f'attempt-{number}.json').read_text())
    raw = retained(receipt['raw_log'])
    log = raw.decode()
    assert sha(raw) == receipt['raw_log_sha256']
    assert len(raw) == receipt['raw_log_bytes']
    snapshot = (meta / receipt['sources']['target']['snapshot']).read_bytes()
    assert sha(snapshot) == receipt['sources']['target']['sha256']
    sidecars = [int((meta / f'build-attempt-{number}{suffix}').read_text())
                for suffix in ['.exit', '.log.exit']]
    assert receipt['exit_code'] == 0 and sidecars == [0, 0]
    assert f'/bin/lean {root / source_path}' in log
    assert 'Build completed successfully (18306 jobs).' in log
    duration = re.search(r'Built PhysProof.Physics.Quantum.GridDiagonalGround \(([^)]+)\)', log)[1]
    diagnostics = re.findall(r'^(?:warning|error): ' + re.escape(source_path) + r':.*', log, re.M)
    assert not any(x.startswith('error:') for x in diagnostics)
    assert len(diagnostics) == (2 if number == 1 else 0)
    axioms = []
    for item in public:
        name = item['name']
        match = re.search("'PhysProof.GridQuantumState." + re.escape(name)
                          + r"' depends on axioms: \[([^]]*)\]", log)
        assert match
        values = [value.strip() for value in match[1].split(',')]
        assert values == ['propext', 'Classical.choice', 'Quot.sound']
        axioms.append({'name': name, 'axioms': values, 'complete_report': match[0]})
    attempts.append({'number': number, 'result': 'PASS with two style warnings' if number == 1 else 'PASS clean own leaf',
                     'source_sha256': sha(snapshot), 'raw_log_sha256': sha(raw), 'raw_bytes': len(raw),
                     'receipt_exit': 0, 'dual_exit_sidecars': sidecars, 'jobs': 18306,
                     'own_leaf_duration': duration, 'wrapper_elapsed_seconds': receipt['elapsed_seconds'],
                     'owned_diagnostics': diagnostics, 'checks': 2, 'guards': 2,
                     'controls': 4, 'axiom_reports': axioms})
    if number == 2:
        start = log.rfind('ℹ [18305/18306] Built PhysProof.Physics.Quantum.GridDiagonalGround')
        assert start >= 0
        (meta / 'validation-output.txt').write_text(log[start:])

exports = []
for item in public:
    name = item['name']
    flags = {label: bool(re.search(r'^' + re.escape(command + ' ' + name) + r'\s*$', text, re.M))
             for label, command in [('check_present', '#check'), ('guard_present', 'assert_pure_kernel'),
                                    ('explicit_axiom_report_present', '#print axioms')]}
    assert all(flags.values())
    exports.append({'name': name, 'kind': 'theorem', 'line': item['line'], **flags})
assert not re.search(r'\b(sorry|axiom|native_decide)\b', text)
assert not re.search(r'set_option\s+(maxHeartbeats|maxRecDepth)', text)
write('validation.json', {
    'source_sha256': expected, 'source_lines': len(text.splitlines()), 'exports': exports,
    'attempts': attempts, 'attempt_exits': [0, 0], 'failed_attempts': [],
    'final': {'jobs': 18306, 'own_leaf_seconds': 5.2, 'checks': 2, 'guards': 2,
              'explicit_axiom_reports': 2, 'controls': 4, 'owned_errors': 0, 'owned_warnings': 0},
    'budgets': 'Default lakefile maxHeartbeats500000; no own source/runner override.',
    'pins': {'manuals': 12, 'source_api_toolchain': 17, 'protected_exact_base': 6},
    'inherited_messages': 'Full logs retain inherited warnings and replayed seed-path traces; zero own diagnostics is not a dependency-wide clean-warning claim.',
    'grade': 'Author targeted incremental compilation with private seeded cache plus independent source/log review; not independent clean replay, external kernel, canonical integration or publication.',
})

compression = []
for name in ['build-attempt-1.log', 'wrapper-attempt-1.log', 'build-attempt-2.log',
             'wrapper-attempt-2.log', 'source-delta-1-to-2.diff']:
    raw = retained(name)
    zipped = meta / (name + '.gz')
    compressed = gzip.compress(raw, mtime=0)
    zipped.write_bytes(compressed)
    assert gzip.decompress(zipped.read_bytes()) == raw
    compression.append({'raw_path': name, 'gzip_path': zipped.name, 'raw_sha256': sha(raw),
                        'raw_bytes': len(raw), 'gzip_sha256': sha(compressed),
                        'gzip_bytes': len(compressed), 'roundtrip_exact': True,
                        'raw_trailing_whitespace_lines': sum(line.rstrip(b'\r\n').endswith((b' ', b'\t'))
                                                             for line in raw.splitlines(keepends=True))})
write('compression.json', compression)
for src, dst in {
    'diagonal-ground-parent-preflight-review.json': 'review-parent-preflight.json',
    'diagonal-ground-parent-initial-source-review.json': 'review-parent-initial.json',
    'diagonal-ground-parent-final-review.json': 'review-parent.json',
    'half-cut-grid-diagonal-ground-initial-review.json': 'review-half-initial.json',
    'half-cut-grid-diagonal-ground-final-review.json': 'review-half.json',
    'loop-diagonal-ground-final-review.json': 'review-loop.json',
}.items():
    if (scratch / src).exists():
        shutil.copyfile(scratch / src, meta / dst)
print(json.dumps({'source': expected, 'attempts': [0, 0], 'pins_verified': 29,
                  'protected_verified': 6, 'gzip_roundtrips': len(compression),
                  'public_lines': [x['line'] for x in public],
                  'control_lines': [x['line'] for x in controls],
                  'reviews': sorted(x.name for x in meta.glob('review-*.json'))}))
