#!/usr/bin/env python3
"""Source-bound structural declaration review; never a semantic-equivalence proof.

export builds the selected modules through lake-build.sh, then imports their compiled
private environments. It does not independently recheck imported proofs or establish
cache-to-source derivation. Use verify-kernels.py for fresh strict closure acceptance.
compare retains raw type and data-definition deltas, including generated/private names.
No baseline or a changed contract surface requires an explicit separate review.
Exit: 0 policy satisfied, 1 contract violation, 2 incomplete/unknown, 3 review required.
"""
from __future__ import annotations
import argparse
import collections
import datetime
import fcntl
import hashlib
import json
import os
from pathlib import Path
import pathlib
import re
import signal
import subprocess
import sys
import time
from _lean_comments import strip_comments_and_strings
from _honesty_binding import head_matches_files

SCHEMA = 'physproof-declarations-v2'
STANDARD = {'propext', 'Classical.choice', 'Quot.sound'}
CHILDREN = {'app': (1, 2), 'lam': (2, 3), 'forall': (2, 3),
            'let': (1, 2, 3), 'proj': (3,)}

def axiom_category(name):
    if name in STANDARD:return 'standard_logic'
    if name=='sorryAx':return 'admission'
    if '._native.native_decide.' in name or name.startswith('_native.native_decide.'):
        return 'compiler_generated_native_evaluation'
    if name in {'Lean.trustCompiler','Lean.ofReduceBool','Lean.ofReduceNat'}:
        return 'compiler_runtime_trust'
    return 'other_declared_axiom'

def encoded(value):
    return json.dumps(value, ensure_ascii=False, sort_keys=True, allow_nan=False, separators=(',', ':')).encode()

def private_normalize(name):
    m = re.fullmatch(r'_private\.(.*?)\.(\d+)\.(.*)', name)
    return '@private:' + m[1] + ':' + m[3] if m else name

def natural(value):
    return type(value) is int and value >= 0


def validate_level(level):
    if not isinstance(level, list) or not level or not isinstance(level[0], str):
        raise ValueError('invalid universe expression')
    tag = level[0]
    arity = {'zero': 1, 'succ': 2, 'max': 3, 'imax': 3, 'param': 2,
             'freeParam': 2, 'levelMVar': 2}
    if tag not in arity or len(level) != arity[tag]:
        raise ValueError('unknown/malformed universe constructor')
    if tag in ('succ', 'max', 'imax'):
        for child in level[1:]:
            validate_level(child)
    elif tag == 'param' and not natural(level[1]):
        raise ValueError('invalid universe parameter index')
    elif tag in ('freeParam', 'levelMVar') and not isinstance(level[1], str):
        raise ValueError('invalid unresolved universe name')


def validate_node(node):
    arity = {'app': 3, 'lam': 4, 'forall': 4, 'let': 4, 'proj': 4,
             'const': 3, 'sort': 2, 'bvar': 2, 'fvar': 2, 'mvar': 2,
             'nat': 2, 'string': 2}
    if not isinstance(node, list) or not node or not isinstance(node[0], str):
        raise ValueError('malformed expression node')
    tag = node[0]
    if tag not in arity or len(node) != arity[tag]:
        raise ValueError('unknown expression constructor/fields: ' + tag)
    if tag in ('bvar', 'nat') and not natural(node[1]):
        raise ValueError('invalid natural/index')
    if tag in ('const', 'proj', 'fvar', 'mvar', 'string') and not isinstance(node[1], str):
        raise ValueError('invalid name/string')
    if tag == 'proj' and not natural(node[2]):
        raise ValueError('invalid projection index')
    if tag in ('lam', 'forall') and node[1] not in ('explicit', 'implicit', 'strictImplicit', 'instance'):
        raise ValueError('invalid binder info')
    if tag == 'sort':
        validate_level(node[1])
    if tag == 'const':
        if not isinstance(node[2], list):
            raise ValueError('invalid universe arguments')
        for level in node[2]:
            validate_level(level)


def dag_hash(nodes, root, private=False, binder_info=True):
    if not nodes:
        return None
    if type(root) is not int or not 0 <= root < len(nodes):
        raise ValueError('invalid DAG root')
    hashes = []
    for idx, original in enumerate(nodes):
        validate_node(original)
        node = list(original)
        tag = node[0]
        for child in CHILDREN.get(tag, ()):
            j = node[child]
            if type(j) is not int or not 0 <= j < idx:
                raise ValueError(f'non-topological DAG edge {idx} -> {j}')
            node[child] = hashes[j]
        if tag in ('const', 'proj') and private:
            node[1] = private_normalize(node[1])
        if tag in ('lam', 'forall') and not binder_info:
            node[1] = 'binder'
        hashes.append(hashlib.sha256(encoded(node)).hexdigest())
    return hashes[root]

def summarize(row, offset):
    out = {k: v for k, v in row.items() if k not in ('typeNodes', 'valueNodes', 'dataNodes')}
    out.update(rawOffset=offset, typeNodeCount=len(row['typeNodes']), valueNodeCount=len(row['valueNodes']))
    out['typeHash'] = dag_hash(row['typeNodes'], row['typeRoot'])
    out['typePrivateNormalizedHash'] = dag_hash(row['typeNodes'], row['typeRoot'], private=True)
    out['typeBinderErasedHash'] = dag_hash(row['typeNodes'], row['typeRoot'], private=True, binder_info=False)
    out['valueHash'] = dag_hash(row['valueNodes'], row['valueRoot'])
    out['dataHash'] = dag_hash(row.get('dataNodes', []), row.get('dataRoot', 0))
    out['dataPrivateNormalizedHash'] = dag_hash(row.get('dataNodes', []), row.get('dataRoot', 0), private=True)
    meta=dict(row.get('declarationMetadata',{}))
    if 'rules' in meta:
        meta['rules']=[{'constructor':r['constructor'],'numFields':r['numFields'],'rhsHash':dag_hash(r['rhsNodes'],r['rhsRoot'])} for r in meta['rules']]
    out['declarationMetadata']=meta
    out['nonstandardAxioms'] = sorted(set(row['axioms']) - STANDARD)
    out['reachableSorry'] = 'sorryAx' in row['axioms']
    out['declaredAxiomCategory'] = axiom_category(row['name']) if row['kind']=='axiom' else None
    out['axiomsByCategory'] = {k:sorted(a for a in row['axioms'] if axiom_category(a)==k) for k in sorted({axiom_category(a) for a in row['axioms']})}
    out['unconditionalCompanion'] = '_unconditional' in row['userName']
    out['typeHasUnresolvedMeta'] = any(n[0] in ('mvar', 'fvar') for n in row['typeNodes'])
    out['typeHasUnboundUniverse'] = any('freeParam' in json.dumps(n) or 'levelMVar' in json.dumps(n) for n in row['typeNodes'] if n[0] in ('sort', 'const'))
    return out


def digest(path):
    with open(path, 'rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


def write_json(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2, sort_keys=True) + '\n')


def input_binding(root):
    """SHA256 of UTF-8 canonical sorted path->SHA256 JSON (compact, ensure_ascii=False).

    This production-source identity deliberately excludes generated reports and this
    instrument. Instruments/contracts have separate hashes, avoiding receipt cycles.
    Dependency source/build provenance is NOT established by hashing the lockfile.
    """
    root = Path(root)
    paths = list(root.glob('PhysProof/**/*.lean'))
    pins = ('PhysProof.lean', 'lean-toolchain', 'lakefile.toml', 'lakefile.lean', 'lake-manifest.json')
    paths += [root / n for n in pins]
    def git(*args):
        return subprocess.check_output(['git', *args], cwd=root, text=True).strip()
    commit = git('rev-parse', 'HEAD')
    files = {p.relative_to(root).as_posix(): digest(p) for p in sorted(paths) if p.is_file()}
    # Shared exact-byte check also protects against index shortcuts and symlinks.
    source_clean = head_matches_files(root, files, commit=commit)
    return {'commit': commit, 'tree': git('rev-parse', commit + '^{tree}'),
            'input_sha256': hashlib.sha256(encoded(dict(sorted(files.items())))).hexdigest(),
            'input_hash_algorithm': 'sha256(sorted-path-sha256-map; UTF8 compact JSON ensure_ascii=False)',
            'files': files, 'production_sources_match_commit': source_clean,
            'toolchain_sha256': files.get('lean-toolchain'),
            'manifest_sha256': files.get('lake-manifest.json')}


def project_modules(root, imports):
    """Source import census, checked against the compiler's owning-module census."""
    seen, todo = set(), list(imports)
    while todo:
        name = todo.pop()
        if name in seen:
            continue
        if not re.fullmatch(r'PhysProof(?:\.[A-Za-z_][A-Za-z_0-9]*)*', name):
            raise ValueError('unsupported project module: ' + name)
        source = Path(root) / (name.replace('.', '/') + '.lean')
        text = strip_comments_and_strings(source.read_text())
        seen.add(name)
        for line in text.splitlines():
            m = re.match(r'^\s*(?:(?:public|private|meta)\s+)*import\s+(.*)$', line)
            if m:
                todo.extend(n for n in m[1].split() if n == 'PhysProof' or n.startswith('PhysProof.'))
    return sorted(seen)


def read_export(path, expected_modules, imports):
    rows, header, footer = {}, None, None
    with open(path, 'rb') as stream:
        while True:
            offset = stream.tell()
            line = stream.readline()
            if not line:
                break
            row = json.loads(line)
            kind = row.get('record')
            if kind == 'header':
                if header is not None or rows or footer:
                    raise ValueError('duplicate or misplaced export header')
                header = row
                if row.get('schema') != SCHEMA or sorted(row.get('imports', [])) != sorted(imports):
                    raise ValueError('schema/import mismatch')
            elif kind == 'declaration':
                if not header or footer or row['name'] in rows:
                    raise ValueError('misplaced or duplicate declaration')
                if row['module'] not in expected_modules:
                    raise ValueError('unexpected owning module')
                summary = summarize(row, offset)
                if not summary['typeHash'] or summary['dataError'] or summary['typeHasUnresolvedMeta'] or summary['typeHasUnboundUniverse']:
                    raise ValueError('unresolved/failed declaration export: ' + row['name'])
                rows[row['name']] = summary
            elif kind == 'footer':
                if not header or footer:
                    raise ValueError('misplaced/duplicate footer')
                footer = row
            else:
                raise ValueError('unknown export record')
    if not header or not footer or not rows or footer['declarations'] != len(rows):
        raise ValueError('empty or incomplete export')
    if sorted(header['projectModules']) != sorted(expected_modules):
        raise ValueError('source/compiler module coverage mismatch')
    return header, rows


def load_contracts(path):
    data = json.loads(Path(path).read_text())
    contracts = data.get('contracts', [])
    if data.get('schema_version') != 1 or not contracts:
        raise ValueError('empty/unsupported contracts')
    names = [c['name'] for c in contracts]
    if len(names) != len(set(names)):
        raise ValueError('duplicate contract names')
    for c in contracts:
        for field in ('name', 'module', 'classification', 'mathematical_scope', 'physical_scope', 'companion_reason'):
            if not isinstance(c.get(field), str) or not c[field].strip():
                raise ValueError('missing contract field: ' + field)
        if type(c.get('companion_required')) is not bool or not isinstance(c.get('allowed_axioms'), list):
            raise ValueError('explicit companion and axiom policies required')
        if c['companion_required'] and not c.get('companion'):
            raise ValueError('required companion needs an exact declaration name')
    return contracts


SEMANTIC_FIELDS = ('typeHash', 'universeCount', 'kind', 'reducibility',
                   'declarationMetadata', 'dataHash', 'unsafe', 'partial')


def compare_rows(old, new):
    """Conservative syntactic influence, not logical weakening or equivalence.

    Exact names are paired; private renumbering stays visible as add/remove.
    Constructors/recursors seed their parent inductives, so unchanged statements
    mentioning a structure cannot hide changed fields. Theorem proof-body changes
    are handled by axiom closures; proof terms are not semantic data definitions.
    """
    changes = []
    seeds = set(old) ^ set(new)
    for name in sorted(set(old) & set(new)):
        a, b = old[name], new[name]
        fields = {f: {'old': a.get(f), 'new': b.get(f)} for f in
                  (*SEMANTIC_FIELDS, 'valueHash', 'axioms', 'typeHasSorry', 'valueHasSorry',
                   'typeConstants', 'valueConstants', 'isInstance', 'instancePriority')
                  if a.get(f) != b.get(f)}
        if fields:
            changes.append({'name': name, 'changes': fields})
        if b['kind'] != 'theorem' and any(f in fields for f in SEMANTIC_FIELDS):
            seeds.add(name)
    for rows in (old, new):
        for name in list(seeds):
            row = rows.get(name, {})
            meta = row.get('declarationMetadata', {})
            if row.get('kind') == 'constructor' and meta.get('inductive'):
                seeds.add(meta['inductive'])
            elif row.get('kind') == 'recursor':
                seeds.update(meta.get('mutual', []))
    reverse = collections.defaultdict(set)
    # Union both graphs: removing a dependency also requires review.
    for rows in (old, new):
        for name, row in rows.items():
            deps = set(row.get('typeConstants', []))
            if row['kind'] in ('definition', 'opaque'):
                deps.update(row.get('valueConstants', []))
            for dep in deps:
                reverse[dep].add(name)
    impacts = collections.defaultdict(set)
    for seed in sorted(seeds):
        seen, todo = {seed}, [seed]
        while todo:
            for user in reverse[todo.pop()]:
                if user not in seen:
                    seen.add(user)
                    todo.append(user)
        for name in seen:
            if new.get(name, {}).get('kind') == 'theorem':
                impacts[name].add(seed)
    public_candidates = set()
    for name in seeds | {r['name'] for r in changes} | set(impacts):
        row = new.get(name, old.get(name, {}))
        if not row.get('private') and not row.get('internal'):
            public_candidates.add(name)
    return {'old_count': len(old), 'new_count': len(new),
            'paired': len(set(old) & set(new)), 'added': sorted(set(new) - set(old)),
            'removed': sorted(set(old) - set(new)), 'changes': changes,
            'raw_type_deltas': [r['name'] for r in changes if 'typeHash' in r['changes']],
            'definition_influence': {n: sorted(s) for n, s in sorted(impacts.items())},
            'public_review_candidates': sorted(public_candidates),
            'public_review_scope': 'Includes unrecognized generated public helpers; no heuristic exemption or claim of logical weakening.',
            'ledger_rows': len(set(old) | set(new)),
            'ledger_complete': len(set(old) & set(new)) + len(set(old) ^ set(new)) == len(set(old) | set(new)),
            'external_definition_boundary': 'Upstream definitions are not expanded; changed toolchain/dependency pins require review.'}


def valid_snapshot(snapshot):
    if snapshot.get('schema_version') != 1 or not snapshot.get('complete'):
        raise ValueError('incomplete snapshot')
    rows = snapshot.get('declarations', [])
    result = {r['name']: r for r in rows}
    if not rows or len(result) != len(rows) or snapshot['coverage']['declarations'] != len(rows):
        raise ValueError('invalid declaration census')
    if not snapshot.get('source', {}).get('input_sha256') or not snapshot['coverage'].get('complete'):
        raise ValueError('missing snapshot source/coverage binding')
    return result


def definition_closure(name, rows, source):
    """Fingerprint the statement's project definition cone and explicit boundary.

    Imported external definitions are NOT unfolded. Their identities plus pinned
    dependency source identity are recorded, so the boundary is visible.
    """
    seen, external, todo = set(), set(), [name]
    while todo:
        current = todo.pop()
        if current in seen:
            continue
        if current not in rows:
            external.add(current)
            continue
        seen.add(current)
        row = rows[current]
        todo.extend(row.get('typeConstants', []))
        if row['kind'] in ('definition', 'opaque'):
            todo.extend(row.get('valueConstants', []))
        if row['kind'] == 'inductive':
            todo.extend(row.get('declarationMetadata', {}).get('constructors', []))
    facts = {n: {k: rows[n].get(k) for k in SEMANTIC_FIELDS} for n in sorted(seen)}
    value = {'declarations': facts, 'external_constants': sorted(external),
             'toolchain_sha256': source.get('toolchain_sha256'),
             'dependency_source_sha256': source.get('dependency_source_sha256'),
             'manifest_sha256': source.get('manifest_sha256')}
    return {'sha256': hashlib.sha256(encoded(value)).hexdigest(),
            'project_declarations': sorted(seen), 'external_constants': sorted(external)}


def audit(snapshot, contracts, baseline=None):
    new = valid_snapshot(snapshot)
    old = valid_snapshot(baseline) if baseline is not None else None
    if baseline is not None:
        old_coverage, new_coverage = baseline['coverage'], snapshot['coverage']
        if old_coverage.get('mode') != new_coverage.get('mode'):
            raise ValueError('baseline/candidate scope modes differ')
        if new_coverage.get('mode') == 'selected' and old_coverage.get('requested_modules') != new_coverage.get('requested_modules'):
            raise ValueError('selected baseline/candidate import roots differ')
    comparison = compare_rows(old, new) if old is not None else None
    changed = {r['name'] for r in comparison['changes']} if comparison else set()
    context_changed = baseline is not None and any(
        baseline['source'].get(k) != snapshot['source'].get(k)
        for k in ('toolchain_sha256', 'manifest_sha256', 'dependency_source_sha256'))
    results, violations = [], []
    for contract in contracts:
        name = contract['name']
        row = new.get(name)
        problems = []
        if row is None:
            problems.append('required declaration missing')
        elif row['kind'] != 'theorem' or row['module'] != contract['module']:
            problems.append('required theorem kind/owning module changed')
        else:
            extras = sorted(set(row['axioms']) - set(contract['allowed_axioms']))
            if extras:
                problems.append('axiom policy exceeded: ' + ', '.join(extras))
            if row['unsafe'] or row['partial']:
                problems.append('unsafe/partial root')
        companion = contract.get('companion')
        if contract['companion_required'] and (companion not in new or new[companion]['kind'] != 'theorem'):
            problems.append('required exact-name theorem companion missing')
        # A companion is not discharged merely by existing: preserve and expose its
        # type/axiom status; changed companions require the same semantic review.
        review = (baseline is None or context_changed or name in changed or
                  bool(comparison and name in comparison['definition_influence']) or
                  bool(companion and (companion in changed or old is not None and companion not in old)))
        if companion and comparison and companion in comparison['definition_influence']:
            review = True
        closure = definition_closure(name, new, snapshot['source']) if row else None
        results.append({'name': name, 'classification': contract['classification'],
                        'companion_required': contract['companion_required'], 'companion': companion,
                        'status': 'fail' if problems else 'review_required' if review else 'pass',
                        'semantic_review_needed': review, 'violations': problems,
                        'type_sha256': row.get('typeHash') if row else None,
                        'axioms': row.get('axioms') if row else None,
                        'definition_closure_sha256': closure['sha256'] if closure else None,
                        'definition_closure': closure,
                        'companion_type_sha256': new.get(companion, {}).get('typeHash'),
                        'companion_axioms': new.get(companion, {}).get('axioms')})
        violations.extend({'name': name, 'reason': reason} for reason in problems)
    review_needed = any(r['semantic_review_needed'] for r in results) or bool(
        comparison and comparison['public_review_candidates'])
    status = 'fail' if violations else 'review_required' if review_needed else 'pass'
    unknown = []
    if not snapshot['source'].get('fixture_only') and snapshot['source'].get('production_sources_match_commit') is not True:
        unknown.append('production source does not match the recorded commit')
        status = 'unknown'
    return {'schema_version': 1, 'kind': 'proof-declaration-audit', 'status': status,
            'passed': status == 'pass', 'semantic_review_needed': review_needed,
            'human_approval': False, 'scientific_truth_established': False,
            'source': snapshot['source'], 'coverage': snapshot['coverage'],
            'selected_theorems': [c['name'] for c in contracts], 'contracts': results,
            'violations': violations, 'unknown_reasons': unknown, 'comparison': comparison,
            'baseline_required': baseline is None,
            'trust_boundary': 'Compiler-imported metadata, not kernel replay. Structural deltas require interpretation; scientific truth is not established.'}


def run_command(command, root, output, label, timeout, env=None):
    start = time.monotonic()
    log = output / (label + '.log')
    result = {'command': command, 'cwd': str(root), 'timeout_seconds': timeout}
    with log.open('w') as stream:
        try:
            proc = subprocess.Popen(command, cwd=root, stdout=stream, stderr=subprocess.STDOUT,
                                    env=env, start_new_session=True)
            result['exit_code'] = proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGKILL)
            proc.wait()
            result.update(exit_code=None, timed_out=True)
    result.update(elapsed_seconds=round(time.monotonic() - start, 3), log_sha256=digest(log))
    write_json(output / (label + '.command.json'), result)
    if result['exit_code'] != 0:
        raise ValueError(label + ' failed or timed out; see retained command/log')
    return result


def export_snapshot(root, output, contracts, timeout, all_modules=False):
    root, output = Path(root).resolve(), Path(output).resolve()
    imports = sorted({c['module'] for c in contracts})
    if all_modules:
        # Include source orphans explicitly; importing only PhysProof.lean would
        # silently omit them. No all-project claim is inferred from four roots.
        all_sources = {'PhysProof'} | {p.relative_to(root).with_suffix('').as_posix().replace('/', '.')
                                      for p in (root / 'PhysProof').rglob('*.lean')}
        reachable = set(project_modules(root, ['PhysProof']))
        imports = ['PhysProof', *sorted(all_sources - reachable)]
    expected = project_modules(root, imports)
    if all_modules and set(expected) != all_sources:
        raise ValueError('full source module census mismatch')
    before = input_binding(root)
    instruments = {n: digest(root / n) for n in ('scripts/ExportProofDeclarations.lean',
                    'scripts/proof-declaration-audit.py', 'scripts/lake-build.sh',
                    'scripts/build-status.py', 'scripts/_honesty_binding.py',
                    'scripts/_lean_comments.py')}
    # Hold the same lock through both the wrapper and export; never import a
    # half-updated project cache. Wrapper knows the caller already holds it.
    with (root / '.lake-build.lock').open('a') as lock:
        deadline = time.monotonic() + min(timeout, 600)
        while True:
            try:
                fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except BlockingIOError:
                if time.monotonic() >= deadline:
                    raise ValueError('build lock timeout; no export attempted')
                time.sleep(0.2)
        env = dict(os.environ, LAKE_NO_EMIT='1', LAKE_NO_LOCK='1',
                   LAKE_BUILD_LOG=str(output / 'build.log'))
        build = run_command(['bash', 'scripts/lake-build.sh', *imports], root, output, 'build', timeout, env)
        from _honesty_binding import capture_binding, digest_json
        artifact_before = capture_binding(root)
        if not artifact_before.get('complete'):
            raise ValueError('incomplete source/artifact binding: ' + str(artifact_before.get('errors')))
        raw = output / 'declarations.raw.jsonl'
        exported = run_command(['lake', 'env', 'lean', '--run', 'scripts/ExportProofDeclarations.lean',
                                str(raw), *imports], root, output, 'export', timeout)
        after = input_binding(root)
        artifact_after = capture_binding(root)
        write_json(output / 'source-artifact-binding.json', artifact_after)
        if digest_json(artifact_before) != digest_json(artifact_after):
            raise ValueError('source/artifact/runtime inputs changed during export')
    if before != after:
        raise ValueError('source inputs changed during build/export')
    if instruments != {n: digest(root / n) for n in instruments}:
        raise ValueError('audit/build instruments changed during execution')
    header, rows = read_export(raw, expected, imports)
    coverage = {'complete': True, 'mode': 'all_project_modules' if all_modules else 'selected',
                'scope': ('all production source modules' if all_modules else 'selected import closure') + ', all owning-module declarations including private/generated',
                'requested_modules': imports, 'exported_modules': expected, 'declarations': len(rows)}
    after['dependency_source_sha256'] = digest_json({n: {'revision': d.get('revision'), 'pin': d.get('pin'),
                                                       'source_files': d.get('source_files')}
                                                    for n, d in artifact_after.get('dependencies', {}).items()})
    return {'schema_version': 1, 'complete': True, 'source': after,
            'coverage': coverage, 'lean_version': header['leanVersion'],
            'raw_export': {'path': str(raw), 'sha256': digest(raw)},
            'exporter_sha256': digest(root / 'scripts/ExportProofDeclarations.lean'),
            'audit_script_sha256': digest(Path(__file__)), 'build': build, 'export': exported,
            'instrument_sha256': instruments,
            'phases': {'wrapper_build': {'passed': True, 'scope': imports},
                       'compiler_metadata_export': {'passed': True, 'rechecks_imported_proofs': False},
                       'source_module_coverage': {'passed': True, 'mode': coverage['mode'],
                                                  'modules': len(expected), 'declarations': len(rows)},
                       'source_and_artifact_stability': {'passed': True},
                       'source_commit_correspondence': {'passed': after['production_sources_match_commit']},
                       'contract_review': 'separate report; initial snapshot requires explicit review'},
            'source_artifact_binding': {'path': str(output / 'source-artifact-binding.json'),
                                        'sha256': digest(output / 'source-artifact-binding.json'),
                                        'content_sha256': digest_json(artifact_after),
                                        'source_to_artifact_correspondence': 'not-established-by-census'},
            'cache_boundary': 'incremental wrapper build; imported artifacts/runtime trusted, not a cache-cold or external-kernel proof',
            'declarations': [rows[n] for n in sorted(rows)]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='action', required=True)
    p = sub.add_parser('export')
    p.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[1])
    p.add_argument('--timeout', type=int, default=1800)
    p.add_argument('--all-modules', action='store_true',
                   help='Export every production source module, including source orphans; selected closure is the default.')
    p = sub.add_parser('compare')
    p.add_argument('--snapshot', type=Path, required=True)
    for p in sub.choices.values():
        p.add_argument('--contracts', type=Path, required=True)
        p.add_argument('--baseline', type=Path)
        p.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    if args.output.exists() and any(args.output.iterdir()):
        parser.error('--output must be new/empty; prior attempts are immutable')
    args.output.mkdir(parents=True, exist_ok=True)
    report = {'schema_version': 1, 'kind': 'proof-declaration-audit', 'status': 'unknown',
              'passed': False, 'semantic_review_needed': True, 'violations': [], 'unknown_reasons': []}
    try:
        contract_sha = digest(args.contracts)
        contracts = load_contracts(args.contracts)
        snapshot = export_snapshot(args.root, args.output, contracts, args.timeout, args.all_modules) if args.action == 'export' else json.loads(args.snapshot.read_text())
        snapshot_path = args.output / 'snapshot.json' if args.action == 'export' else args.snapshot
        if args.action == 'export':
            write_json(snapshot_path, snapshot)
        baseline_sha = digest(args.baseline) if args.baseline else None
        baseline = json.loads(args.baseline.read_text()) if args.baseline else None
        report = audit(snapshot, contracts, baseline)
        report['snapshot'] = {'path': str(snapshot_path.resolve()), 'sha256': digest(snapshot_path)}
        report['source_artifact_binding'] = snapshot.get('source_artifact_binding')
        report['instrument_sha256'] = snapshot.get('instrument_sha256')
        report['phases'] = snapshot.get('phases')
        report['baseline'] = {'path': str(args.baseline.resolve()), 'sha256': digest(args.baseline)} if args.baseline else None
        if contract_sha != digest(args.contracts) or args.baseline and baseline_sha != digest(args.baseline):
            raise ValueError('contract/baseline input changed during audit')
        report['contracts_sha256'] = contract_sha
        report['contracts_path'] = str(args.contracts.resolve())
    except (ValueError, KeyError, TypeError, OSError, subprocess.SubprocessError) as error:
        report.update(status='unknown', passed=False, semantic_review_needed=True)
        report['unknown_reasons'].append(str(error))
    report['generated_at'] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    write_json(args.output / 'report.json', report)
    print(json.dumps({k: report[k] for k in ('status', 'passed', 'semantic_review_needed', 'unknown_reasons')}))
    return {'pass': 0, 'fail': 1, 'unknown': 2, 'review_required': 3}[report['status']]


if __name__ == '__main__':
    sys.exit(main())
