#!/usr/bin/env python3
"""Read one existing artifact; no build, census generation or classification."""
import ast
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess

OUT = Path(__file__).resolve().parent
OWN = OUT.parents[3]
CLONE = Path('/home/mischa/.codex/verification-runs/a45df3cc18b8-2026-11-01-attempt-1/checkout')
REV = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
SOURCE = 'PhysProof/Algebra/LieGroup/MatrixLieGroup.lean'
ARTIFACT = '.lake/build/lib/lean/PhysProof/Algebra/LieGroup/MatrixLieGroup.ilean'
HELPER = 'scripts/_honesty_binding.py'
COMMENTS = 'scripts/_lean_comments.py'
NAME = 'PhysProof.SpecialUnitaryGroup.instCompactSpace'


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(root, *args):
    return subprocess.check_output(['git', *args], cwd=root)


def snapshot():
    return {'source': (CLONE / SOURCE).read_bytes(),
            'artifact': (CLONE / ARTIFACT).read_bytes(),
            'helper': (CLONE / HELPER).read_bytes(),
            'comments': (CLONE / COMMENTS).read_bytes(),
            'head': git(CLONE, 'rev-parse', 'HEAD').decode().strip(),
            'observed_at': datetime.datetime.now(datetime.timezone.utc).isoformat()}


def write(name, data):
    with (OUT / name).open('xb') as stream:
        stream.write(data)


def main():
    before = snapshot()
    assert before['head'] == REV
    committed = {kind: git(OWN, 'show', REV + ':' + path)
                 for kind, path in [('source', SOURCE), ('helper', HELPER), ('comments', COMMENTS)]}
    assert all(before[kind] == data for kind, data in committed.items())
    metadata = json.loads(before['artifact'])
    assert metadata['version'] == 5
    assert metadata['module'] == 'PhysProof.Algebra.LieGroup.MatrixLieGroup'
    span = metadata['decls'][NAME]
    assert span == [414, 0, 447, 48, 419, 0, 419, 8]
    assert span[0] <= 420 - 1 <= span[2]

    # Use the exact committed comment stripper without writing an import cache.
    namespace = {'__name__': 'read_only_comment_stripper'}
    exec(compile(before['comments'], str(CLONE / COMMENTS), 'exec'), namespace)
    stripped = namespace['strip_comments_and_strings'](before['source'].decode()).splitlines()
    prefix = stripped[span[4]][:span[5]]
    pattern = r'^\s*(?:(?:noncomputable|private|protected)\s+)*instance(?:\s|$)'
    current_accepts = bool(re.match(pattern, prefix))
    through_name = stripped[span[4]][:span[7]]
    assert prefix == '' and not current_accepts
    assert through_name == 'instance' and re.match(pattern, through_name)

    helper_lines = before['helper'].decode().splitlines()
    helper_ast = ast.parse(before['helper'])
    function = next(node for node in helper_ast.body
                    if isinstance(node, ast.FunctionDef) and node.name == 'resolve_entry')
    relevant = [{'line': index + 1, 'text': line}
                for index, line in enumerate(helper_lines)
                if function.lineno <= index + 1 <= function.end_lineno
                and ('header =' in line or 're.match' in line or 'span[0]' in line
                     or 'candidates.append' in line)]
    assert any('[:span[5]]' in row['text'] for row in relevant)

    after = snapshot()
    stable = before['head'] == after['head'] and all(before[k] == after[k]
             for k in ('source', 'artifact', 'helper', 'comments'))
    assert stable
    record = {
        'schema_version': 1, 'kind': 'provisional-compiled-declaration-identity',
        'source_commit': REV, 'clone': str(CLONE), 'own_worktree': str(OWN),
        'command': ['python3', str(OUT / 'capture.py')],
        'before': {'observed_at': before['observed_at'], 'head': before['head'],
                   'sha256': {k: sha(before[k]) for k in ('source', 'artifact', 'helper', 'comments')}},
        'after': {'observed_at': after['observed_at'], 'head': after['head'],
                  'sha256': {k: sha(after[k]) for k in ('source', 'artifact', 'helper', 'comments')}},
        'stable_reads': stable, 'source_and_instruments_match_committed_blobs': True,
        'artifact_path': ARTIFACT, 'artifact_bytes': len(before['artifact']),
        'metadata_version': metadata['version'], 'module': metadata['module'],
        'compiled_name_observed': NAME, 'span': span,
        'span_interpretation': 'Zero-based declaration [414,0]-[447,48]; name range [419,0]-[419,8] covers instance keyword.',
        'catalogue_name': 'instance inst_CompactSpace', 'catalogue_line': 420,
        'source_line': before['source'].decode().splitlines()[419],
        'exact_resolver_header_expression': 'strip_comments_and_strings(source.decode()).splitlines()[span[4]][:span[5]]',
        'computed_header': prefix, 'instance_regex': pattern,
        'current_header_check_accepts': current_accepts,
        'diagnostic_prefix_through_name_end': through_name,
        'diagnostic_prefix_through_name_end_accepts': True,
        'helper_source_lines': relevant,
        'finding': 'The anonymous name range starts at the instance keyword. The existing resolver inspects only the empty prefix before it and rejects this otherwise matching declaration range.',
        'future_fix_scope': 'Owner may review a range-aware anonymous-instance header check and regression using this real span. Preserve exact source/artifact hashes, same-module membership and uniqueness. Do not loosen to fuzzy or nearest-line identity.',
        'classification_changed': False, 'counts_changed': False, 'acceptance_criteria_changed': False,
        'new_gate': False, 'census_available_or_invoked': False, 'axiom_closure': None,
        'purity': 'not_assessed', 'full_build_receipt_reviewed': False,
        'build_or_replay_run_by_this_lane': False, 'execution_approved': False,
        'limits': ['Parent reported full build still running; this is a stable bounded observation of one existing metadata file.',
                   'No call to resolve_entry with invented census membership; only its exact source-header predicate was evaluated.',
                   'Metadata presence and hash matching do not independently establish full compiler derivation or completed build provenance.',
                   'The original report-producing artifact was not inspected; this fresh artifact reproduces the concrete source-level failure mechanism.'],
    }
    write('MatrixLieGroup.ilean', before['artifact'])
    write('finding.json', (json.dumps(record, indent=2, sort_keys=True) + '\n').encode())
    receipt = {'schema_version': 1, 'kind': 'read-only-provisional-identity-capture',
               'source_commit': REV, 'capture_completed': True,
               'stable_reads': stable, 'compiled_purity_assessed': False,
               'full_build_acceptance': False, 'release_admission': False,
               'artifacts': {name: {'sha256': sha((OUT / name).read_bytes()),
                                    'bytes': (OUT / name).stat().st_size}
                             for name in ['capture.py', 'README.md', 'finding.json', 'MatrixLieGroup.ilean']}}
    write('receipt.json', (json.dumps(receipt, indent=2, sort_keys=True) + '\n').encode())
    print(json.dumps({'receipt_sha256': sha((OUT / 'receipt.json').read_bytes()),
                      'artifacts': receipt['artifacts'], 'stable_reads': stable}, sort_keys=True))


if __name__ == '__main__':
    main()
