#!/usr/bin/env python3
"""Read-only source review of the frozen build52 inputs; writes only sibling evidence."""
import difflib
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

sys.dont_write_bytecode = True
OWN = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
ROOT = Path('/home/mischa/.codex/worktrees/lean436-combined/PhysProof')
BASE = '5799b84ecbffd37de88574e42b9813aa874ae759'
sys.path.insert(0, str(OWN / 'scripts'))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re


def sha(data):
    return hashlib.sha256(data).hexdigest()


def census(text):
    code = strip_comments_and_strings(text)
    matches = list(decl_re(multiline=True).finditer(code))
    headers, definitions = [], {}
    for i, match in enumerate(matches):
        stop = matches[i + 1].start() if i + 1 < len(matches) else len(code)
        segment = code[match.start():stop]
        header = segment.split(':=', 1)[0].split('\n  |', 1)[0].split(' where', 1)[0]
        headers.append((match['kind'], match['name'], ' '.join(header.split())))
        if match['kind'] not in ('theorem', 'lemma'):
            definitions[match['name']] = ' '.join(segment.split())
    return {
        'headers': headers,
        'definitions': definitions,
        'guards': re.findall(r'^\s*(assert_(?:pure_kernel|no_sorry)[^\n]*)', code, re.M),
        'options': re.findall(r'^\s*(set_option[^\n]*)', code, re.M),
        'tokens': {t: len(re.findall(r'\b' + t + r'\b', code))
                   for t in ('sorry', 'admit', 'axiom', 'native_decide', 'unsafe')},
    }


build_path = ROOT / 'META/lean436-combined-2026-10-23/build52-geometry-spectral-followers-command.json'
log_path = build_path.with_name('build52-geometry-spectral-followers.log')
build = json.loads(build_path.read_text())
log = log_path.read_text()
assert build['exit_code'] == 0 and build['inputs_unchanged']
assert build['head_before'] == build['head_after'] == BASE
assert build['source_sha256_before'] == build['source_sha256_after']
assert 'Build completed successfully (18331 jobs).' in log
assert not re.search(r'^error:', log, re.M)
targets = build['command'][2:]
records, diffs = [], []
for target in targets:
    path = target.replace('.', '/') + '.lean'
    old = subprocess.check_output(['git', 'show', BASE + ':' + path], cwd=ROOT).decode()
    new = (ROOT / path).read_text()
    digest = sha(new.encode())
    assert build['source_sha256_before'][path] == build['source_sha256_after'][path] == digest
    expected = old
    if target.endswith('PlanarAtlasExamples'):
        changes = [
            ('(Icc (-1) 1)).pow 3).add_const 1).div_const 2 using 1\n',
             '(Icc (-1) 1)).pow 3).add_const 1).div_const 2 using 1 <;> try rfl\n'),
            ('(Icc 0 1)).const_mul 4).sub_const 3).pow 2) using 1\n',
             '(Icc 0 1)).const_mul 4).sub_const 3).pow 2) using 1 <;> try rfl\n'),
            ('((Real.hasDerivAt_sin 0).smul_const quatI) using 1\n',
             '((Real.hasDerivAt_sin 0).smul_const quatI) using 1 <;> try rfl\n'),
        ]
        allowed_definition_changes = ['cubicClock', 'backtrackingClock']
    elif target.endswith('NormedBaseGeometry'):
        changes = [('simpa [comp, add_comm] using h', 'simpa [comp, Pi.mul_def, add_comm] using h')]
        allowed_definition_changes = []
    else:
        changes = [(
            '  simp [pvm, diagProj_repr_apply, indSymbol_apply_notMem (h i), OrthogonalProjection.zero]\n  rfl\n',
            '  simp [pvm, diagProj_repr_apply, indSymbol_apply_notMem (h i), OrthogonalProjection.zero]\n')]
        allowed_definition_changes = []
    for before, after in changes:
        assert expected.count(before) == 1
        expected = expected.replace(before, after)
    assert expected == new, path
    a, b = census(old), census(new)
    for key in ('headers', 'guards', 'options', 'tokens'):
        assert a[key] == b[key], (path, key)
    assert a['definitions'].keys() == b['definitions'].keys()
    changed = [k for k in a['definitions'] if a['definitions'][k] != b['definitions'][k]]
    assert changed == allowed_definition_changes, (path, changed)
    built = [line for line in log.splitlines() if ' Built ' + target + ' (' in line]
    assert len(built) == 1
    records.append({
        'path': path, 'baseline_sha256': sha(old.encode()), 'reviewed_sha256': digest,
        'exact_whole_file_transform_verified': True,
        'declaration_headers_preserved': len(a['headers']),
        'non_theorem_declaration_segments': len(a['definitions']),
        'proof_only_changes_within_definitions': changed,
        'other_non_theorem_segments_unchanged': len(a['definitions']) - len(changed),
        'guards_preserved': len(a['guards']), 'options_preserved': a['options'],
        'code_tokens_baseline_and_reviewed': a['tokens'], 'build52_log_line': built[0],
    })
    diffs.extend(difflib.unified_diff(old.splitlines(True), new.splitlines(True),
                                    fromfile=BASE + ':' + path, tofile='reviewed:' + path))

clock_path = 'PhysProof/Geometry/FiberBundle/PathReparameterization.lean'
clock = (ROOT / clock_path).read_bytes()
assert clock == subprocess.check_output(['git', 'show', BASE + ':' + clock_path], cwd=ROOT)
receipt = {
    'status': 'Independent source review complete; exact bytes match the passing cached local build52.',
    'reviewer': 'Codex upgrade_surface worker, independent of root patch author',
    'baseline_commit': BASE,
    'observed_root_head': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
    'reviewed_worktree': str(ROOT), 'files': records, 'findings': [],
    'conclusion': 'No statement, computational data, physical/model scope, guard, option, or trust weakening found.',
    'clock_field_review': {
        'interface_path': clock_path, 'interface_sha256': sha(clock), 'interface_unchanged_from_base': True,
        'deriv_type': 'forall t in Icc a b, HasDerivWithinAt time (speed t) (Icc a b) t',
        'deriv_is_proposition_valued': True,
        'changed_fields': ['cubicClock.deriv', 'backtrackingClock.deriv'],
        'unchanged': ['time', 'speed', 'interval endpoints', 'maps proof', 'cont_speed proof',
                      'all authored examples', 'all theorem statements', 'all other model definitions'],
        'cubic_time': '(t ^ 3 + 1) / 2', 'cubic_speed': '3 * t ^ 2 / 2',
        'backtracking_time': 't * (4 * t - 3) ^ 2', 'backtracking_speed': '48 * t ^ 2 - 48 * t + 9',
    },
    'manual_review': [
        'PlanarAtlasExamples: three convert proofs now try reflexivity on every generated goal, then retain the original norm_num or simp/ring. Two changes are proof-valued clock deriv fields; the third is overlap_derivative. Nonlinear/backtracking clocks, noncommutative model, inhabited examples and endpoint assertions remain unchanged.',
        'NormedBaseGeometry.comp_fderiv: Pi.mul_def unfolds pointwise function multiplication in the existing derivative proof. The multiplication order, frame data, connection and theorem type remain unchanged.',
        'SpectralCorrelationDecay.TwoLevel.proj_eq_zero: remove rfl after simp now closes the goal. PVM data, spectral hypotheses, explicit two-level model and all stated physical limitations remain unchanged.',
    ],
    'build_binding': {
        'scope': build['scope'], 'receipt': str(build_path), 'receipt_sha256': sha(build_path.read_bytes()),
        'log': str(log_path), 'log_sha256': sha(log_path.read_bytes()), 'command': build['command'],
        'head_before_and_after': BASE, 'all_recorded_inputs_unchanged': True,
        'all_three_hashes_match_before_and_after': True, 'exit_code': 0,
        'elapsed_seconds': build['elapsed_seconds'], 'jobs': 18331,
    },
    'limitations': [
        'Source audit combines exact whole-file edit reconstruction, named-declaration/header/guard/option census and manual semantic review. It is not itself a proof checker.',
        'Reviewer did not edit root files or execute a build; build evidence is the existing root-owned cached local wrapper run.',
        'This receipt binds the uncommitted passing source bytes at baseline HEAD; integration must compare these hashes to its eventual signed source commit.',
        'No clean full-project build, independent kernel replay, canonical integration, deployment or public verification is asserted.',
    ],
}
for name, data in [('root-three-source-review.json', json.dumps(receipt, indent=2) + '\n'),
                   ('root-three-review.diff', ''.join(diffs))]:
    with (META / name).open('x') as handle:
        handle.write(data)
print(json.dumps({'declarations': sum(r['declaration_headers_preserved'] for r in records),
                  'guards': sum(r['guards_preserved'] for r in records),
                  'definition_segments': sum(r['non_theorem_declaration_segments'] for r in records),
                  'receipt_sha256': sha((META / 'root-three-source-review.json').read_bytes())}))
