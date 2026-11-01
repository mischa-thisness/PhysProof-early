#!/usr/bin/env python3
"""Create-only source review; does not compile, run checkers, or approve release."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
CURRENT = 'a45df3cc18b83246bf5fa7a4647ba3ddd7583acd'
BASE = '4f5c5ada31397ffb2759011d7d7f790deed67be8'
OLD = '8662eb646037bcf304b973d225dbe65f7fb7b19a'
COMMANDS = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    argv = ['git', *args]
    result = subprocess.run(argv, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    COMMANDS.append({'argv': argv, 'exit_code': result.returncode,
                     'stdout_sha256': sha(result.stdout), 'stdout_bytes': len(result.stdout),
                     'stderr': result.stderr.decode(errors='replace')})
    if result.returncode:
        raise RuntimeError(str(argv) + ': ' + result.stderr.decode(errors='replace'))
    return result.stdout


CACHE = {}


def blob(revision, path):
    key = (revision, path)
    if key not in CACHE:
        CACHE[key] = git('show', revision + ':' + path)
    return CACHE[key]


def read_json(path):
    return json.loads(blob(CURRENT, path))


helper_path = 'scripts/_lean_comments.py'
helper_namespace = {'__name__': 'source_review_comment_helper'}
exec(compile(blob(CURRENT, helper_path), CURRENT + ':' + helper_path, 'exec'), helper_namespace)
strip_comments_and_strings = helper_namespace['strip_comments_and_strings']


def strip_comments_preserve_strings(text):
    """Nested comments only; strings and code characters remain literal.

    This is a bounded lexical comparison, not a Lean parser/type-equivalence test.
    Refuse raw-string forms rather than make an unreviewed tokenization claim.
    """
    out = []
    i, depth = 0, 0
    line, string = False, False
    while i < len(text):
        c, pair = text[i], text[i:i+2]
        if line:
            out.append('\n' if c == '\n' else ' ')
            line = c != '\n'
        elif depth:
            if pair == '/-':
                depth += 1
                out.append('  ')
                i += 2
                continue
            if pair == '-/':
                depth -= 1
                out.append('  ')
                i += 2
                continue
            out.append('\n' if c == '\n' else ' ')
        elif string:
            out.append(c)
            if c == '\\' and i + 1 < len(text):
                out.append(text[i + 1])
                i += 2
                continue
            if c == '"':
                string = False
        elif pair == '/-':
            depth = 1
            out.append('  ')
            i += 2
            continue
        elif pair == '--':
            line = True
            out.append('  ')
            i += 2
            continue
        else:
            if c == 'r' and re.match(r'r#+"', text[i:]):
                raise ValueError('unsupported raw string in lexical comparison')
            out.append(c)
            if c == '"':
                string = True
        i += 1
    if depth or string:
        raise ValueError('unclosed comment/string in lexical comparison')
    return '\n'.join(line.rstrip() for line in ''.join(out).splitlines() if line.strip())


def path_for(module):
    if not re.fullmatch(r'PhysProof(?:\.[A-Za-z_][A-Za-z_0-9]*)*', module):
        raise ValueError('unsupported project module: ' + module)
    return module.replace('.', '/') + '.lean'


IMPORTS = {}


def imports(module):
    if module not in IMPORTS:
        text = strip_comments_and_strings(blob(CURRENT, path_for(module)).decode())
        parsed = []
        for line in text.splitlines():
            match = re.match(r'^\s*(?:(?:public|private|meta)\s+)*import\s+(.*)$', line)
            if match:
                parsed.extend(match[1].split())
        IMPORTS[module] = sorted(set(parsed))
    return IMPORTS[module]


def closure(start):
    todo, seen = list(start), set()
    while todo:
        module = todo.pop()
        if module in seen:
            continue
        seen.add(module)
        todo.extend(x for x in imports(module) if x == 'PhysProof' or x.startswith('PhysProof.'))
    return sorted(seen)


def write_json(name, value):
    path = OUT / name
    with path.open('x') as stream:
        json.dump(value, stream, indent=2, ensure_ascii=False)
        stream.write('\n')
    return {'path': str(path.relative_to(ROOT)), 'sha256': sha(path.read_bytes())}


manifest_path = 'verification/selected-theorems.json'
contracts_path = 'verification/proof-contracts.json'
manifest, contract_document = read_json(manifest_path), read_json(contracts_path)
contracts = contract_document['contracts']
assert len(contracts) == len(manifest['theorems']) == len(manifest['modules']) == 18
assert [x['name'] for x in contracts] == manifest['theorems']
assert [x['module'] for x in contracts] == manifest['modules']

modules = closure(manifest['modules'])
changed_lean = git('diff', '--name-only', BASE, CURRENT, '--', '*.lean').decode().splitlines()
module_rows, old_changed = [], []
for module in modules:
    path = path_for(module)
    now, base, old = (blob(revision, path) for revision in (CURRENT, BASE, OLD))
    row = {'module': module, 'path': path, 'sha256': sha(now), 'baseline_4f_sha256': sha(base),
           'equal_4f_bytes': now == base, 'prior_8662_sha256': sha(old), 'equal_8662_bytes': now == old,
           'direct_imports': imports(module)}
    if now != old:
        old_code = strip_comments_preserve_strings(old.decode())
        now_code = strip_comments_preserve_strings(now.decode())
        row['comment_removed_nonblank_lines_equal_8662'] = old_code == now_code
        row['prior_8662_comment_removed_sha256'] = sha(old_code.encode())
        row['current_comment_removed_sha256'] = sha(now_code.encode())
        old_changed.append(row)
    module_rows.append(row)

input_paths = [manifest_path, contracts_path, 'lean-toolchain', 'lakefile.toml', 'lake-manifest.json']
inputs = {path: {'sha256': sha(blob(CURRENT, path)),
                 'equal_4f_bytes': blob(CURRENT, path) == blob(BASE, path),
                 'equal_8662_bytes': blob(CURRENT, path) == blob(OLD, path)
                    if path not in (manifest_path, contracts_path) else None}
          for path in input_paths}
prior_paths = [
    'META/honesty-evidence-2026-10-31/contract-scope-review.json',
    'META/honesty-evidence-2026-10-31/wilson-contract-review.json',
    'META/honesty-evidence-2026-10-31/declarations/e8-contract-review.json',
    'META/honesty-evidence-2026-10-31/census/portfolio-contract-review.json',
]
prior_docs = {path: read_json(path) for path in prior_paths}
prior_review = prior_docs[prior_paths[0]]
prior_decisions = {entry['name']: entry for entry in prior_review['decisions']}
assert prior_review['contracts_sha256'] == inputs[contracts_path]['sha256']
assert prior_review['selected_manifest_sha256'] == inputs[manifest_path]['sha256']

notes = json.loads((OUT / 'root-notes.json').read_text())
assert set(notes) == set(manifest['theorems'])
root_rows, excerpts = [], []
for contract in contracts:
    name, module = contract['name'], contract['module']
    path = path_for(module)
    source = blob(CURRENT, path).decode()
    clean_lines = strip_comments_and_strings(source).splitlines()
    leaf = name.split('.')[-1]
    declaration_pattern = re.compile(r'^\s*(?:(?:private|protected|noncomputable)\s+)*(?:theorem|lemma|def)\s+(?:[A-Za-z_][A-Za-z_0-9]*\.)*' + re.escape(leaf) + r'\b')
    positions = [i for i, line in enumerate(clean_lines) if declaration_pattern.match(line)]
    assert len(positions) == 1, (name, positions)
    start = positions[0]
    end = start
    while ':=' not in clean_lines[end]:
        end += 1
        if end >= min(len(clean_lines), start + 40):
            raise ValueError('cannot bound source statement: ' + name)
    statement = '\n'.join(source.splitlines()[start:end + 1]).split(':=', 1)[0].rstrip()
    root_modules = closure([module])
    row = {'name': name, 'module': module, 'source_path': path, 'source_line': start + 1,
           'source_sha256': sha(blob(CURRENT, path)), 'source_statement': statement,
           'source_statement_sha256': sha(statement.encode()), 'contract': contract,
           'source_review_status': 'scope_accurate_for_stated_source_proposition',
           'review_reason': notes[name]['reason'], 'limitations': notes[name]['limitations'],
           'source_refs': notes[name].get('refs', []), 'project_import_closure_modules': root_modules,
           'project_import_closure_count': len(root_modules),
           'changed_4f_lean_files_in_import_closure': sorted(set(changed_lean) & {path_for(m) for m in root_modules}),
           'prior_scope_review_name_matches': name in prior_decisions,
           'historical_type_sha256_not_current_attestation': prior_decisions[name]['type_sha256'],
           'historical_definition_closure_sha256_not_current_attestation': prior_decisions[name]['definition_closure_sha256'],
           'fresh_compiled_type_and_closure_review': 'pending actual execution report; no acceptance is issued here'}
    for ref in row['source_refs']:
        ref['source_sha256'] = sha(blob(CURRENT, ref['path']))
    root_rows.append(row)
    excerpts.append('## ' + name + '\n\n' + path + ':' + str(start + 1) + '\n\n```lean\n' + statement + '\n```\n\n'
                    + notes[name]['reason'] + '\n\nScope limit: ' + notes[name]['limitations'] + '\n')

missing_prior = ROOT / 'META/release-acceptance-2026-11-01/admission-review/contract-scope-review.json'
old_worktree_prior = Path('/home/mischa/.codex/worktrees/release-acceptance-2026-11-01/PhysProof/META/release-acceptance-2026-11-01/admission-review/contract-scope-review.json')
scope = {
    'schema_version': 1, 'kind': 'selected-source-scope-refresh-not-release-attestation',
    'source_commit': CURRENT, 'source_tree': git('rev-parse', CURRENT + '^{tree}').decode().strip(),
    'compared_baseline_commit': BASE, 'historical_scope_source_commit': OLD,
    'source_only': True, 'execution_performed': False, 'release_admission': False,
    'semantic_scope_blockers_found': [], 'selected_count': len(root_rows),
    'input_files': inputs,
    'changed_lean_files_4f_to_a45': changed_lean,
    'project_source_import_closure_count': len(modules),
    'project_source_import_closure_identical_to_4f': all(x['equal_4f_bytes'] for x in module_rows),
    'changed_lean_files_in_selected_project_import_closure': sorted(set(changed_lean) & {x['path'] for x in module_rows}),
    'prior_8662_closure_byte_changed_files': [x['path'] for x in old_changed],
    'prior_8662_changed_files_lexically_equal_after_comment_removal': all(x['comment_removed_nonblank_lines_equal_8662'] for x in old_changed),
    'prior_review_artifacts': [{'path': p, 'captured_from_commit': CURRENT, 'sha256': sha(blob(CURRENT, p))} for p in prior_paths],
    'requested_prior_admission_review_availability': [
        {'path': str(p), 'exists': p.exists()} for p in [missing_prior, old_worktree_prior]],
    'method': 'Fixed Git objects only. Project import BFS uses the same line grammar as proof-declaration-audit.project_modules with the nested-comment/string-aware helper from a45. Every closure file is byte-compared at 4f and a45. Historical source drift is separately compared after removing comments while preserving strings and nonblank code-line indentation.',
    'limits': [
        'Project source import closure is a conservative file-level scope, not a compiled declaration dependency graph.',
        'Dependency pins are compared; dependency checkouts, executable identities and generated artifacts are not validated here.',
        'Historical type/definition-closure hashes are lookup expectations only. They are not freshly recomputed, reapproved or relabeled as current.',
        'This file cannot stand in for a validator execution_review, proof-release-review attestation, source-to-artifact provenance, a clean build or any checker acceptance.',
        'The 18 scopes deliberately exclude empirical validation and broad claims about physical mass gaps, continuum Yang-Mills, information ontology or physical E8.',
        'The two changed out-of-closure Lean files still require their own semantic and whole-project checks; exclusion is not approval of those changes.',
    ],
    'roots': root_rows,
}
assert len(modules) == 179
assert all(x['equal_4f_bytes'] for x in module_rows)
assert scope['changed_lean_files_in_selected_project_import_closure'] == []
assert scope['prior_8662_changed_files_lexically_equal_after_comment_removal']
artifacts = [write_json('source-import-closure.json', {'source_commit': CURRENT, 'modules': module_rows}),
             write_json('source-scope-refresh.json', scope), write_json('commands.json', COMMANDS)]
with (OUT / 'source-statements.md').open('x') as stream:
    stream.write('# Source-only review of 18 selected statements\n\nNo execution acceptance or release approval is issued by this document.\n\n' + '\n'.join(excerpts))
for name in ['refresh-source-scope.py', 'root-notes.json', 'source-statements.md']:
    p = OUT / name
    artifacts.append({'path': str(p.relative_to(ROOT)), 'sha256': sha(p.read_bytes())})
write_json('artifact-index.json', {'source_commit': CURRENT, 'artifacts': artifacts})
print(json.dumps({'source_commit': CURRENT, 'source_modules': len(modules), 'roots': len(root_rows),
                  'unchanged_4f_closure': scope['project_source_import_closure_identical_to_4f'],
                  'older_comment_only_files': len(old_changed), 'artifacts': artifacts}, indent=2))
