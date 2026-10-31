#!/usr/bin/env python3
"""Read-only comparison; writes one NEW receipt only at the explicit --output path.

The original certificate stays bound to e403. A later commit receives source
correspondence only, never a claim of a new build or whole-project verification.
"""
import argparse
import datetime
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys

sys.dont_write_bytecode = True
CERT_COMMIT = 'e4036e68416bb19ebc35301af2ab526afba8c4c0'
MODULES = [
    'PhysProof.Validation.TheoPhysEvalGPT6Test',
    'PhysProof.Physics.Quantum.MargolusLevitinFinite',
    'PhysProof.Physics.Quantum.IdentityChannelCapacity',
    'PhysProof.Algebra.LieGroup.UnitarySphereSection',
]
THEOREMS = [
    'PhysProof.TheoPhysEvalGPT6.a3a_exact_answer',
    'PhysProof.Quantum.MargolusLevitinFinite.action_bound',
    'PhysProof.Quantum.IdentityChannel.capacity_eq_one',
    'PhysProof.SpecialUnitarySphere.firstColumn_surjective',
]
PROJECT_FILES = sorted([m.replace('.', '/') + '.lean' for m in MODULES]
                       + ['PhysProof/Util/AssertPureKernel.lean'])
CONFIG_FILES = ['verification/selected-theorems.json', 'lean-toolchain', 'lakefile.toml',
                'lake-manifest.json', 'scripts/verify-kernels.py', 'scripts/verify-checkout.py',
                'scripts/lake-build.sh', 'scripts/build-status.py', 'Makefile']
CHECKERS = {'Lean paranoid', 'lean4lean', 'nanoda', 'con-leche', 'con-ron', 'Lean default'}


def git(root, *args, raw=False):
    result = subprocess.check_output(['git', *args], cwd=root,
                                    env=dict(os.environ, GIT_OPTIONAL_LOCKS='0'))
    return result if raw else result.decode().strip()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def need(condition, message):
    if not condition:
        raise ValueError(message)


def load_module(path, name):
    spec = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def compare(args):
    cert, current, verification = args.certificate_root.resolve(), args.comparison_root.resolve(), args.certificate_output.resolve()
    commit = args.comparison_commit or git(current, 'rev-parse', 'HEAD')
    need(git(cert, 'rev-parse', 'HEAD') == CERT_COMMIT, 'Certificate checkout HEAD changed')
    need(git(current, 'rev-parse', 'HEAD') == commit, 'Comparison checkout is not the requested commit')
    manifest = {'schema_version': 1, 'modules': MODULES, 'theorems': THEOREMS}
    need(json.loads((cert / CONFIG_FILES[0]).read_text()) == manifest, 'Selected manifest changed')
    stripper = load_module(cert / 'scripts/_lean_comments.py', 'selected_correspondence_comments')
    seen, todo, imports = set(), list(MODULES), {}
    while todo:
        module = todo.pop()
        if module in seen:
            continue
        seen.add(module)
        rel = module.replace('.', '/') + '.lean'
        code = stripper.strip_comments_and_strings(git(cert, 'show', CERT_COMMIT + ':' + rel, raw=True).decode())
        imports[module] = [word for line in re.findall(r'^\s*(?:public\s+)?import\s+([^\n]+)', code, re.M)
                           for word in line.split()]
        todo.extend(x for x in imports[module] if x.startswith('PhysProof.'))
    need(sorted(m.replace('.', '/') + '.lean' for m in seen) == PROJECT_FILES,
         'Project import closure changed; review the selection again')
    rows = []
    for rel in PROJECT_FILES + CONFIG_FILES:
        original = git(cert, 'show', CERT_COMMIT + ':' + rel, raw=True)
        need(original == git(current, 'show', commit + ':' + rel, raw=True), 'Committed input mismatch: ' + rel)
        for root in (cert, current, verification / 'rebuild'):
            path = root / rel
            need(path.is_file() and not path.is_symlink() and path.read_bytes() == original,
                 'Working/private input mismatch: ' + str(path))
        row = {'path': rel, 'sha256': sha(original)}
        if rel in PROJECT_FILES:
            row['imports'] = imports[rel[:-5].replace('/', '.')]
        rows.append(row)
    package_rows = []
    package_pins = json.loads((cert / 'lake-manifest.json').read_text())['packages']
    need(len(package_pins) == 10, 'Dependency count changed; review again')
    for pin in package_pins:
        rel = '.lake/packages/' + pin['name']
        states = []
        for root in (cert, current):
            package = root / rel
            state = {'revision': git(package, 'rev-parse', 'HEAD'),
                     'tree': git(package, 'rev-parse', 'HEAD^{tree}'),
                     'status': git(package, 'status', '--porcelain')}
            need(state['revision'] == pin['rev'] and not state['status'], 'Dirty/mismatched dependency: ' + rel)
            states.append(state)
        need(states[0] == states[1], 'Dependency source trees differ: ' + rel)
        package_rows.append({'name': pin['name'], **states[0], 'both_sources_clean': True})
    source_types = []
    for module, theorem in zip(MODULES, THEOREMS):
        rel = module.replace('.', '/') + '.lean'
        code = stripper.strip_comments_and_strings((cert / rel).read_text())
        match = re.search(r'^theorem\s+' + re.escape(theorem.rsplit('.', 1)[1]) + r'\b[\s\S]*?:=', code, re.M)
        need(match is not None, 'Selected theorem header missing: ' + theorem)
        source_types.append({'theorem': theorem, 'source': rel,
                             'source_header': match.group(0)[:-2].strip(),
                             'meaning': 'Source declaration header only; not an exported type-DAG identity'})
    binaries = []
    prefixes = []
    for root in (cert, current):
        lean = Path(subprocess.check_output(['elan', 'which', 'lean'], cwd=root, text=True).strip()).resolve()
        prefixes.append(lean.parent.parent)
    need(prefixes[0] == prefixes[1], 'Installed toolchain prefixes differ')
    for name in ['lean', 'lake', 'leanexport', 'leanchecker-paranoid', 'lean4lean', 'nanoda_bin',
                 'con-leche', 'con-ron', 'leanchecker']:
        path = prefixes[0] / 'bin' / name
        binaries.append({'name': name, 'path': str(path), 'sha256': sha(path.read_bytes())})
    certificate = {'original_commit': CERT_COMMIT, 'output': str(verification), 'passed': False,
                   'status': 'pending: no completed receipt', 'type_export_identity': None}
    receipt_path = verification / 'receipt.json'
    if receipt_path.exists():
        raw = receipt_path.read_bytes()
        receipt = json.loads(raw)
        need(receipt['source_before']['commit'] == CERT_COMMIT, 'Certificate original commit differs')
        need(receipt['manifest'] == manifest, 'Certificate manifest differs')
        need(receipt['manifest_sha256'] == rows[len(PROJECT_FILES)]['sha256'], 'Certificate manifest hash differs')
        need(receipt['runner']['sha256'] == sha((cert / 'scripts/verify-kernels.py').read_bytes()), 'Certificate runner hash differs')
        for row in rows:
            need(receipt['source_before']['files'][row['path']] == row['sha256'], 'Certificate source mismatch: ' + row['path'])
        for package in package_rows:
            recorded = receipt['dependency_sources']['.lake/packages/' + package['name']]
            need(recorded['commit'] == package['revision'] and recorded['tree'] == package['tree'],
                 'Certificate dependency mismatch: ' + package['name'])
        for binary in binaries:
            need(receipt['toolchain']['binaries'][binary['name']]['sha256'] == binary['sha256'],
                 'Certificate binary mismatch: ' + binary['name'])
        accepted = receipt.get('checker_acceptance', {})
        steps = receipt.get('steps', [])
        for step in steps:
            need(sha((verification / step['log']).read_bytes()) == step['log_sha256'],
                 'Certificate stage log changed: ' + step['name'])
        stages_passed = ([step['name'] for step in steps] == ['rebuild', 'export', 'paranoid']
                         and all(step['exit_code'] == 0 and not step['timed_out'] for step in steps))
        passed = bool(receipt.get('passed') and receipt.get('inputs_unchanged')
                      and receipt.get('commit_bound') and not receipt.get('errors')
                      and stages_passed and set(accepted) == CHECKERS and all(accepted.values()))
        certificate.update(receipt_sha256=sha(raw), passed=passed,
                           status='passed' if passed else 'completed without acceptance',
                           checker_acceptance=accepted)
        if 'export' in receipt:
            runner = load_module(cert / 'scripts/verify-kernels.py', 'selected_correspondence_export')
            identity = runner.export_identity(verification / 'selected.ndjson', THEOREMS)
            need(identity == receipt['export'], 'Retained export/type identities differ from certificate')
            need(identity['metadata'].get('lean') == receipt['toolchain']['lean'], 'Export Lean identity differs')
            certificate['type_export_identity'] = identity
            if passed:
                need(runner.checker_verdict(verification / 'paranoid.log') == accepted,
                     'Retained checker log differs from recorded acceptance')
    if args.require_certificate_pass:
        need(certificate['passed'], 'Selected certificate has not passed')
    for row in rows:
        for root in (cert, current, verification / 'rebuild'):
            need(sha((root / row['path']).read_bytes()) == row['sha256'], 'Input changed while comparing')
    need(git(current, 'rev-parse', 'HEAD') == commit, 'Comparison HEAD changed while comparing')
    need(git(cert, 'rev-parse', 'HEAD') == CERT_COMMIT, 'Certificate HEAD changed while comparing')
    return {'schema_version': 1, 'created_at': datetime.datetime.now(datetime.timezone.utc).isoformat(),
            'claim': 'Source correspondence for four selected exports only; no new certification run and no whole-project claim.',
            'correspondence_script_sha256': sha(Path(__file__).read_bytes()),
            'certificate': certificate, 'comparison_commit': commit, 'comparison_tree': git(current, 'rev-parse', commit + '^{tree}'),
            'comparison_status': git(current, 'status', '--porcelain'), 'manifest': manifest,
            'project_import_closure': rows[:len(PROJECT_FILES)], 'configuration': rows[len(PROJECT_FILES):],
            'dependencies': package_rows, 'installed_binaries': binaries, 'selected_source_headers': source_types,
            'all_relevant_inputs_identical': True,
            'limitations': ['Original certificate remains bound to e403; this receipt only relates unchanged selected inputs to the comparison commit.',
                           'Source headers are not type-DAG identities. Exact declaration/type-DAG records are included only when the retained certificate export exists.',
                           'The full installed runtime/library trust snapshot remains in the original certificate; this comparison additionally checks installed checker/compiler binaries.',
                           'Unrelated project sources and environment-reporting scripts may differ. No whole-project acceptance or build is inferred.']}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--certificate-root', type=Path, required=True)
    p.add_argument('--certificate-output', type=Path, required=True)
    p.add_argument('--comparison-root', type=Path, required=True)
    p.add_argument('--comparison-commit')
    p.add_argument('--output', type=Path, required=True)
    p.add_argument('--require-certificate-pass', action='store_true')
    args = p.parse_args()
    result = compare(args)
    with args.output.open('x') as stream:
        json.dump(result, stream, indent=2); stream.write('\n')
    print(json.dumps({'output': str(args.output), 'comparison_commit': result['comparison_commit'],
                      'source_correspondence': True, 'certificate_passed': result['certificate']['passed'],
                      'receipt_sha256': sha(args.output.read_bytes())}))


if __name__ == '__main__':
    main()
