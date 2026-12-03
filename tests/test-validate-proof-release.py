#!/usr/bin/env python3
"""Offline admission controls. Synthetic records are NOT execution certificates.

The positive fixture deliberately fabricates a fully self-consistent evidence
bundle, exercising the real export parser, census inventory and contract reader.
Its acceptance demonstrates the declared provenance boundary, not a proof run.
No Lean compiler, kernel, network request or project build is executed.
"""
import argparse
import copy
import importlib.util
import json
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
spec = importlib.util.spec_from_file_location('release_admission', ROOT / 'scripts/validate-proof-release.py')
v = importlib.util.module_from_spec(spec); spec.loader.exec_module(v)
a = v.local_module('proof-declaration-audit.py')
c = v.local_module('axiom-closure-census.py')
b = v.local_module('_honesty_binding.py')
k = v.local_module('verify-kernels.py')
NAME = 'PhysProof.Fixture.root'
MODULE = 'PhysProof.Fixture'
PIN = 'leanprover/lean4:v4.36.0-rc2'
GITHASH = '1' * 40
INSTRUMENTS = ('scripts/ExportProofDeclarations.lean', 'scripts/proof-declaration-audit.py',
               'scripts/lake-build.sh', 'scripts/build-status.py', 'scripts/_honesty_binding.py', 'scripts/_lean_comments.py')


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(value if isinstance(value, str) else json.dumps(value, sort_keys=True, indent=2) + '\n')
    return path


def command(cwd, *args):
    return subprocess.check_output(args, cwd=cwd, stderr=subprocess.PIPE, text=True).strip()


def records():
    # The real 3.1.0 exporter encodes natural literals as decimal STRINGS.
    return [
        {'meta': {'format': {'version': '3.1.0'}, 'exporter': {'name': 'lean4export', 'version': '3.1.0'},
                  'lean': {'version': '4.36.0-rc2', 'githash': GITHASH}}},
        {'in': 1, 'str': {'pre': 0, 'str': 'True'}},
        {'in': 2, 'str': {'pre': 1, 'str': 'intro'}},
        {'in': 3, 'str': {'pre': 0, 'str': 'PhysProof'}},
        {'in': 4, 'str': {'pre': 3, 'str': 'Fixture'}},
        {'in': 5, 'str': {'pre': 4, 'str': 'root'}},
        {'ie': 0, 'sort': 0},
        {'ie': 1, 'const': {'name': 1, 'us': []}},
        {'ie': 2, 'const': {'name': 2, 'us': []}},
        {'ie': 3, 'natVal': '12345678901234567890'},
        {'inductive': {'types': [{'name': 1, 'type': 0, 'levelParams': []}],
                       'ctors': [{'name': 2, 'type': 1, 'levelParams': []}], 'recs': []}},
        {'thm': {'name': 5, 'type': 1, 'value': 2, 'levelParams': [], 'all': [5]}},
    ]


class Fixture:
    def __init__(self, directory):
        self.base = Path(directory); self.root = self.base / 'checkout'; self.root.mkdir()
        self.bundle = self.base / 'bundle'; self.bundle.mkdir()
        self.prefix = self.base / 'toolchain'; self.prefix.mkdir()
        self.bin = self.base / 'fake-path'; self.bin.mkdir()
        self.bwrap = write(self.base / 'bwrap', 'synthetic bwrap; never executed\n')
        for filename in ('validate-proof-release.py', 'axiom-closure-census.py', '_honesty_binding.py',
                         'proof-declaration-audit.py', '_lean_comments.py', '_lean_sources.py', 'ExportProofDeclarations.lean', 'verify-kernels.py'):
            target = self.root / 'scripts' / filename; target.parent.mkdir(exist_ok=True)
            shutil.copyfile(ROOT / 'scripts' / filename, target)
        for filename in ('lake-build.sh', 'build-status.py', 'EnvcheckCoverage.lean'):
            write(self.root / 'scripts' / filename, '# synthetic test instrument; never executed\n')
        write(self.root / '.gitignore', '.lake/\n.lake-build.lock\n__pycache__/\n')
        write(self.root / 'PhysProof.lean', 'import PhysProof.Fixture\n')
        write(self.root / 'PhysProof/Fixture.lean', 'namespace PhysProof.Fixture\ntheorem root : True := True.intro\nend PhysProof.Fixture\n')
        write(self.root / 'lean-toolchain', PIN + '\n')
        write(self.root / 'lakefile.toml', 'name = "PhysProof"\n')
        write(self.root / 'lake-manifest.json', {'packagesDir': '.lake/packages', 'packages': []})
        self.manifest = {'schema_version': 1, 'modules': [MODULE], 'theorems': [NAME]}
        write(self.root / 'verification/selected-theorems.json', self.manifest)
        contract = {'name': NAME, 'module': MODULE, 'classification': 'mathematical_theorem',
                    'mathematical_scope': 'Synthetic True proof.', 'physical_scope': 'No physical claim.',
                    'companion_reason': 'No conditional reduction.', 'companion_required': False,
                    'companion': None, 'allowed_axioms': sorted(v.STANDARD_AXIOMS)}
        write(self.root / 'verification/proof-contracts.json', {'schema_version': 1, 'contracts': [contract]})
        self.api = {'schema_version': 1, 'fingerprint_algorithm': 'envcheck-fingerprint-v5-bundled-complete-parts',
                    'fingerprint': '2' * 64, 'checker_mode': 'bundled', 'checker_revision': 'bundled:' + PIN,
                    'toolchain': PIN, 'workers': 2, 'timeout_seconds': 3600,
                    'scope': {'project_artifacts': {'root': '.lake/build/lib/lean', 'hash_mode': 'content_sha256',
                                                   'parts': ['.olean', '.olean.server', '.olean.private']},
                              'dependency_artifacts': {'root': '.lake/packages', 'hash_mode': 'metadata_size_mtime_ctime',
                                                      'parts': ['.olean', '.olean.server', '.olean.private']},
                              'source_and_config_inputs': ['lean-toolchain', 'lakefile.toml', 'lake-manifest.json',
                                  'scripts/envcheck.sh', 'scripts/EnvcheckCoverage.lean', 'scripts/_lean_sources.py', 'PhysProof.lean',
                                  'PhysProof/**/*.lean', 'vendor/lean-quantuminfo/ClassicalInfo/**/*.lean',
                                  'vendor/lean-quantuminfo/QuantumInfo/**/*.lean'],
                              'read_only': True, 'strict_multi_kernel_certification': False}}
        write(self.root / 'scripts/envcheck.sh', '#!/bin/sh\n[ "$1" = --fingerprint-json ] || exit 90\n'
              + 'printf %s ' + shlex.quote(json.dumps(self.api)) + '\n')
        version = f'Lean (version 4.36.0-rc2, x86_64-unknown-linux-gnu, commit {GITHASH}, Release)'
        for name in {'lean', 'lake', 'leanexport', *v.CHECKERS.values()}:
            p = write(self.prefix / 'bin' / name, '#!/bin/sh\n[ "$1" = --version ] || exit 91\nprintf "%s\\n" ' + shlex.quote(version) + '\n')
            p.chmod(0o755)
        write(self.prefix / 'lib/lean/Init.olean', 'synthetic stdlib artifact\n')
        write(self.prefix / 'lib/lean/LeanChecker.olean', 'synthetic checker artifact\n')
        write(self.prefix / 'lib/lean/Lean/Replay.olean', 'synthetic replay artifact\n')
        elan = write(self.bin / 'elan', '#!/bin/sh\n[ "$1 $2" = "which lean" ] || exit 92\nprintf "%s\\n" ' + shlex.quote(str(self.prefix / 'bin/lean')) + '\n'); elan.chmod(0o755)
        command(self.root, 'git', 'init', '-q')
        command(self.root, 'git', 'add', '.')
        command(self.root, 'git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
                '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null', 'commit', '-qm', 'Synthetic fixture')
        for name in ('PhysProof', MODULE):
            for suffix in ('.olean', '.ilean'):
                write(self.root / '.lake/build/lib/lean' / (name.replace('.', '/') + suffix), 'synthetic ' + name + suffix)
        self.args = argparse.Namespace(root=self.root, bundle=self.bundle, toolchain_root=self.prefix,
            bubblewrap=self.bwrap, output=self.base / 'admission.json', kernel_receipt='receipt.json',
            manifest='verification/selected-theorems.json', census='census.json', pure_census='pure.json',
            contracts='contracts/report.json', review='review.json', claim='selected',
            checkout_receipt=None, envcheck_receipt=None, envcheck_result=None, envcheck_log=None, public_provenance=None, public_url=None)

    def initialize_evidence(self):
        self.current = v.snapshot(self.root, v.Reads())
        self.binding = b.capture_binding(self.root, toolchain_prefix=self.prefix, command_env=v.execution_environment())
        if not self.binding['complete']: raise AssertionError(self.binding['errors'])
        self.write_export(records())
        self.kernel = {'schema_version': 2, 'passed': True, 'commit_bound': True, 'inputs_unchanged': True,
            'sandbox': True, 'errors': [], 'initial_status': '', 'source_before': self.current,
            'manifest': self.manifest, 'manifest_sha256': v.sha(self.root / self.args.manifest),
            'required_checkers': v.CHECKERS, 'checker_acceptance': {n: True for n in v.CHECKERS},
            'resources': {'network': False, 'artifact_cache': False, 'lean_num_threads': 2},
            'runner': {'sha256': v.sha(self.root / 'scripts/verify-kernels.py')},
            'dependencies': [], 'dependency_sources': {},
            'toolchain': {'pin': PIN, 'lean': {'version': '4.36.0-rc2', 'githash': GITHASH},
                'binaries': {n: {'path': str(self.bwrap if n == 'bwrap' else self.prefix / 'bin' / n),
                                 'sha256': v.sha(self.bwrap if n == 'bwrap' else self.prefix / 'bin' / n)}
                             for n in {'lean', 'lake', 'leanexport', 'bwrap', *v.CHECKERS.values()}}},
            'trusted_toolchain_files': {p.relative_to(self.prefix).as_posix(): v.sha(p)
                                       for p in self.prefix.rglob('*') if p.is_file()},
            'artifacts_before': {'.lake/build/lib/lean/PhysProof/Fixture.olean': v.sha(self.root / '.lake/build/lib/lean/PhysProof/Fixture.olean')},
            'generated_source_hashes': [], 'generated_source_hashes_after_rebuild': {},
            'package_overrides': {'file': 'packages.json', 'sha256': v.sha(write(self.bundle / 'packages.json', {'version': '1.3.0', 'packages': []}))},
            'steps': [], 'export': {}}
        private = self.bundle / 'rebuild'
        rebuild = k.sandbox(private, self.prefix, self.bwrap, ['/bin/bash', 'scripts/lake-build.sh', '--offline', '--no-cache', '--packages=.kernel-packages.json', MODULE], True)
        export = k.sandbox(private, self.prefix, self.bwrap, [str(self.prefix / 'bin/lake'), '--offline', '--packages=.kernel-packages.json', 'env', str(self.prefix / 'bin/leanexport'), MODULE, '--', NAME])
        for name, argv, log in [('rebuild', rebuild, 'synthetic rebuild record\n'),
                                ('export', export, 'synthetic export record\n'),
                                ('paranoid', [str(self.prefix / 'bin/lake'), 'check', '--paranoid', '--from-export=' + str(self.bundle / 'selected.ndjson')],
                                 ''.join(n + ' kernel accepts the solution\n' for n in v.CHECKERS) + 'Uses no axioms\n')]:
            path = write(self.bundle / (name + '.log'), log)
            self.kernel['steps'].append({'name': name, 'command': argv, 'exit_code': 0, 'log': path.name, 'log_sha256': v.sha(path)})
        self.refresh_kernel()
        self.census = {'query_scope': c.QUERY_SCOPE, 'lean_max_mtime': 0, 'olean_max_mtime': 0,
            'scanned': 1, 'pure': 1, 'impure_count': 0, 'impure': {}, 'carriers': {},
            'module_totals': {MODULE: {'pure': 1, 'impure': 0}}, 'binding_storage': 'pure-sibling-v1',
            'binding_sha256': b.binding_digest(self.binding),
            'coverage': {'complete': True, 'query_scope': c.QUERY_SCOPE, 'modules': ['PhysProof', MODULE], 'declarations': 1}}
        self.pure = {'query_scope': c.QUERY_SCOPE, 'lean_max_mtime': 0, 'pure_names': [NAME],
                     'pure_modules': {NAME: MODULE}, 'binding': b.binding_content(self.binding),
                     'binding_sha256': b.binding_digest(self.binding)}
        self.refresh_census()
        self.contracts()
        self.refresh_review()

    def write_export(self, rows):
        write(self.bundle / 'selected.ndjson', ''.join(json.dumps(row, separators=(',', ':')) + '\n' for row in rows))

    def refresh_kernel(self):
        ex = v.exported(self.bundle / 'selected.ndjson', [NAME])
        self.kernel['export'] = {'file': 'selected.ndjson', 'sha256': v.sha(self.bundle / 'selected.ndjson'),
                                 'metadata': ex['metadata'], 'selected_theorems': ex['selected_theorems']}
        self.save_kernel()

    def save_kernel(self):
        write(self.bundle / 'receipt.json', self.kernel)
        write(self.bundle / 'receipt.sha256', v.sha(self.bundle / 'receipt.json') + '  receipt.json\n')

    def refresh_census(self):
        self.census['census_id'] = self.pure['census_id'] = b.pair_id(self.census, self.pure)
        write(self.bundle / 'census.json', self.census); write(self.bundle / 'pure.json', self.pure)

    def contracts(self):
        folder = self.bundle / 'contracts'
        row = {'record': 'declaration', 'name': NAME, 'userName': NAME, 'module': MODULE,
            'kind': 'theorem', 'private': False, 'internal': False, 'isProp': True,
            'universeCount': 0, 'universeNames': [], 'reducibility': 'regular', 'declarationMetadata': {'mutual': [NAME]},
            'unsafe': False, 'partial': False, 'typeRoot': 0, 'typeNodes': [['const', 'True', []]],
            'valueRoot': 0, 'valueNodes': [['const', 'True.intro', []]], 'dataRoot': 0, 'dataNodes': [], 'dataError': None,
            'axioms': [], 'typeConstants': ['True'], 'valueConstants': ['True.intro'],
            'typeHasSorry': False, 'valueHasSorry': False, 'isInstance': False, 'instancePriority': None}
        self.raw_row = row
        raw = write(folder / 'declarations.raw.jsonl', ''.join(json.dumps(x) + '\n' for x in [
            {'record': 'header', 'schema': a.SCHEMA, 'imports': [MODULE], 'projectModules': [MODULE], 'leanVersion': '4.36.0-rc2'},
            row, {'record': 'footer', 'declarations': 1}]))
        _, rows = a.read_export(raw, [MODULE], [MODULE])
        source = a.input_binding(self.root)
        source['dependency_source_sha256'] = b.digest_json({})
        command_rows = {}
        for label, argv in [('build', ['bash', 'scripts/lake-build.sh', MODULE]),
                            ('export', ['lake', 'env', 'lean', '--run', 'scripts/ExportProofDeclarations.lean', str(raw), MODULE])]:
            log = write(folder / (label + '.log'), 'synthetic retained command\n')
            command_rows[label] = {'command': argv, 'cwd': str(self.root), 'exit_code': 0, 'log_sha256': v.sha(log)}
            write(folder / (label + '.command.json'), command_rows[label])
        binding = write(folder / 'source-artifact-binding.json', self.binding)
        descriptor = {'path': str(binding), 'sha256': v.sha(binding), 'content_sha256': b.digest_json(self.binding),
                      'source_to_artifact_correspondence': 'not-established-by-census'}
        self.snap = {'schema_version': 1, 'complete': True, 'source': source,
            'coverage': {'complete': True, 'mode': 'selected', 'requested_modules': [MODULE], 'exported_modules': [MODULE], 'declarations': 1},
            'raw_export': {'path': str(raw), 'sha256': v.sha(raw)}, 'declarations': [rows[NAME]],
            'source_artifact_binding': descriptor, 'build': command_rows['build'], 'export': command_rows['export'],
            'instrument_sha256': {p: v.sha(self.root / p) for p in INSTRUMENTS},
            'exporter_sha256': v.sha(self.root / 'scripts/ExportProofDeclarations.lean'),
            'audit_script_sha256': v.sha(self.root / 'scripts/proof-declaration-audit.py')}
        snapshot_path = write(folder / 'snapshot.json', self.snap)
        self.report = a.audit(self.snap, a.load_contracts(self.root / 'verification/proof-contracts.json'))
        self.report.update(snapshot={'path': str(snapshot_path), 'sha256': v.sha(snapshot_path)}, baseline=None,
                           source_artifact_binding=descriptor, instrument_sha256=self.snap['instrument_sha256'],
                           contracts_sha256=v.sha(self.root / 'verification/proof-contracts.json'))
        write(folder / 'report.json', self.report)

    def refresh_review(self):
        evidence = {'kernel_receipt': v.sha(self.bundle / 'receipt.json'), 'export': v.sha(self.bundle / 'selected.ndjson'),
                    'census': v.sha(self.bundle / 'census.json'), 'pure_census': v.sha(self.bundle / 'pure.json')}
        if self.args.claim == 'release':
            for key in ('checkout_receipt', 'envcheck_receipt', 'envcheck_result', 'envcheck_log', 'public_provenance'):
                value = getattr(self.args, key)
                if value: evidence[key] = v.sha(self.bundle / value)
        self.review = {'schema_version': 1, 'kind': 'proof-release-review',
            'source_commit': self.current['commit'], 'source_tree': self.current['tree'],
            'contract_report_sha256': v.sha(self.bundle / 'contracts/report.json'),
            'selected_manifest_sha256': v.sha(self.root / self.args.manifest), 'evidence_sha256': evidence,
            'execution_review': {'decision': 'accepted', 'reviewer': 'SYNTHETIC FIXTURE', 'reason': 'Not a real execution certificate.'},
            'decisions': [{'name': NAME, 'decision': 'approved', 'reviewer': 'SYNTHETIC FIXTURE', 'reason': 'No real semantic approval.'}],
            'empirical_review': {'status': 'not_applicable'}}
        write(self.bundle / 'review.json', self.review)

    def replace_raw_contract_rows(self, rows):
        folder = self.bundle / 'contracts'; raw = folder / 'declarations.raw.jsonl'
        write(raw, ''.join(json.dumps(x) + '\n' for x in [
            {'record': 'header', 'schema': a.SCHEMA, 'imports': [MODULE], 'projectModules': [MODULE], 'leanVersion': '4.36.0-rc2'},
            *rows, {'record': 'footer', 'declarations': len(rows)}]))
        _, summaries = a.read_export(raw, [MODULE], [MODULE])
        self.snap['raw_export']['sha256'] = v.sha(raw)
        self.snap['coverage']['declarations'] = len(rows)
        self.snap['declarations'] = [summaries[n] for n in sorted(summaries)]
        write(folder / 'snapshot.json', self.snap)
        report = a.audit(self.snap, a.load_contracts(self.root / 'verification/proof-contracts.json'))
        for key in ('snapshot', 'baseline', 'source_artifact_binding', 'instrument_sha256', 'contracts_sha256'):
            report[key] = self.report[key]
        report['snapshot']['sha256'] = v.sha(folder / 'snapshot.json')
        self.report = report; write(folder / 'report.json', self.report)

    def definition_case(self):
        bound = 'PhysProof.Fixture.bound'
        write(self.root / 'PhysProof/Fixture.lean', 'namespace PhysProof.Fixture\ndef bound : Prop := True\n'
              'theorem root : bound := True.intro\nend PhysProof.Fixture\n')
        command(self.root, 'git', 'add', 'PhysProof/Fixture.lean')
        command(self.root, 'git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
                '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null', 'commit', '-qm', 'Synthetic definition case')
        for name in ('PhysProof', MODULE):
            for suffix in ('.olean', '.ilean'):
                p = self.root / '.lake/build/lib/lean' / (name.replace('.', '/') + suffix); p.touch()
        self.initialize_evidence()
        ex = records()
        ex.insert(-1, {'in': 6, 'str': {'pre': 4, 'str': 'bound'}})
        ex.insert(-1, {'ie': 4, 'const': {'name': 6, 'us': []}})
        ex.insert(-1, {'def': {'name': 6, 'type': 0, 'value': 1, 'levelParams': [], 'all': [6],
                             'hints': {'regular': 1}, 'safety': 'safe'}})
        ex[-1]['thm']['type'] = 4
        self.write_export(ex); self.refresh_kernel()
        root = copy.deepcopy(self.raw_row); root['typeNodes'] = [['const', bound, []]]; root['typeConstants'] = [bound]
        definition = copy.deepcopy(self.raw_row)
        definition.update(name=bound, userName=bound, kind='definition', isProp=False,
            typeNodes=[['sort', ['zero']]], valueNodes=[['const', 'True', []]], dataNodes=[['const', 'True', []]],
            typeConstants=[], valueConstants=['True'], declarationMetadata={'hints': ['regular', 1],
                'mutual': [bound], 'safety': 'Lean.DefinitionSafety.safe'})
        self.replace_raw_contract_rows([root, definition])
        self.census.update(scanned=2, pure=2, module_totals={MODULE: {'pure': 2, 'impure': 0}})
        self.census['coverage']['declarations'] = 2
        self.pure['pure_names'].append(bound); self.pure['pure_modules'][bound] = MODULE
        self.refresh_census(); self.refresh_review()
        return root, definition

    def release(self):
        self.args.claim = 'release'; self.args.checkout_receipt = 'checkout.json'
        self.args.envcheck_receipt = 'envcheck.json'; self.args.envcheck_result = 'envcheck-result'; self.args.envcheck_log = 'envcheck.log'
        self.args.public_provenance = 'public.json'; self.args.public_url = 'https://example.invalid/public'
        labels = ['lean-version', 'node-version', 'npm-version', 'python-version', 'mathlib-cache',
            'dashboard-install', 'tests-install', 'build', 'selected-kernels', 'statement-regressions',
            'catalogue-scan', 'catalogue-classification', 'integrity', 'tooling-tests', 'replay-wrapper-tests',
            'bundled-replay-wrapper-tests', 'native-trust-scanner-tests', 'kernel-wrapper-tests', 'docs-verifier',
            'state-policy', 'dashboard-build', 'dashboard-syntax', 'glossary-readers', 'dashboard-smoke']
        log = write(self.bundle / 'checkout.log', 'synthetic full verification\n')
        self.checkout = {'schema_version': 1, 'passed': True, 'errors': [], 'initial_status': '', 'source_changed': False,
            'commit': self.current['commit'], 'tree': self.current['tree'], 'input_sha256': self.current['files'],
            'bootstrap': True, 'preexisting_lake': False, 'dependencies': [],
            'selected_kernel_verification': {'requested': True, 'result': self.kernel, 'receipt': 'receipt.json', 'sha256': v.sha(self.bundle / 'receipt.json')},
            'steps': [{'name': n, 'command': ['bash', 'scripts/lake-build.sh'] if n == 'build' else ['synthetic', n],
                       'exit_code': 0, 'log': log.name, 'log_sha256': v.sha(log)} for n in labels]}
        write(self.bundle / 'checkout.json', self.checkout)
        modules = ['PhysProof', MODULE]
        self.env = {'schema_version': 1, 'mode': 'bundled-project-module-replay', 'completed': True, 'modules': modules,
            'actions': ['headers', 'replay'],
            'fingerprint_algorithm': self.api['fingerprint_algorithm'],
            'completed_modules': modules, 'covered_module_count': 2, 'workers': 2, 'timeout_seconds': 3600,
            'module_list_sha256': __import__('hashlib').sha256(('\n'.join(modules) + '\n').encode()).hexdigest(),
            'module_parts': {n: {'is_module': False, 'parts': [str(self.root / '.lake/build/lib/lean' / (n.replace('.', '/') + '.olean'))]} for n in modules},
            'compiled_imports': {n: [] for n in modules}, 'adapter_sha256': v.sha(self.root / 'scripts/EnvcheckCoverage.lean'),
            'checker_sha256': v.sha(self.prefix / 'bin/leanchecker'), 'checker_entrypoint': 'LeanChecker.replayFromImports',
            'checker_libraries': {n: {'sha256': v.sha(self.prefix / 'lib/lean' / (n + '.olean'))} for n in ('LeanChecker', 'Lean/Replay')},
            'input_fingerprint': self.api['fingerprint']}
        write(self.bundle / 'envcheck.json', self.env)
        write(self.bundle / 'envcheck-result', self.api['fingerprint'] + '\n2026-10-31T00:00:00Z\n'
              + 'Environment replay: CLEAN (2 modules covered; selected safe non-partial project declarations replayed; imports trusted; project/native axioms permitted)\n')
        write(self.bundle / 'envcheck.log', '  CLEAN — selected safe non-partial project declarations accepted by Lean\'s kernel.\n'
              + '  2 modules\n  Imported environments remain trusted; project/native axioms are permitted.\n'
              + '  Upstream replay skips unsafe and partial constants.\n')
        log = write(self.bundle / 'clone.log', 'synthetic public clone, no network execution\n')
        self.provenance = {'schema_version': 1, 'kind': 'public-clone-provenance', 'source_url': self.args.public_url,
            'source_commit': self.current['commit'], 'source_tree': self.current['tree'], 'checkout_receipt_sha256': v.sha(self.bundle / 'checkout.json'),
            'public_only': True, 'git_config_isolated': True, 'private_fetch_used': False,
            'clone_log': {'path': log.name, 'sha256': v.sha(log)}, 'reviewer': 'SYNTHETIC FIXTURE'}
        write(self.bundle / 'public.json', self.provenance); self.refresh_review()


class AdmissionTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(); self.addCleanup(self.tmp.cleanup)
        self.f = Fixture(self.tmp.name)
        self.environment = patch.dict(os.environ, {'PATH': str(self.f.bin) + ':' + os.environ['PATH'], 'LEAN_PATH': ''})
        self.environment.start(); self.addCleanup(self.environment.stop)
        self.f.initialize_evidence()

    def accepted(self):
        result = v.validate(self.f.args)
        self.assertTrue(result['passed'], result['errors'])
        return result

    def rejected(self, phrase=None):
        result = v.validate(self.f.args)
        self.assertFalse(result['passed'])
        if phrase: self.assertIn(phrase, '\n'.join(result['errors']))
        return result

    def test_fully_self_consistent_fabrication_is_not_authenticated_execution(self):
        result = self.accepted()
        self.assertFalse(result['selected_certification']['authenticated_execution'])
        self.assertFalse(result['selected_certification']['fresh_kernel_execution'])
        self.assertFalse(result['semantic_review']['reviewer_identity_authenticated'])
        for key in ('full_build', 'ordinary_envcheck', 'public_clone'):
            self.assertEqual(result[key]['status'], 'not_established')
        self.assertEqual(command(self.f.root, 'git', 'status', '--porcelain'), '')
        self.assertFalse((self.f.root / '.lake-build.lock').exists())
        self.assertFalse(list(self.f.root.rglob('__pycache__')))

    def test_synthetic_release_requires_separate_evidence(self):
        self.f.release(); result = self.accepted()
        self.assertEqual(result['ordinary_envcheck']['modules'], 2)
        self.assertFalse(result['public_clone']['off_lan_or_remote_ci_established'])

    def test_missing_release_receipts_fails(self):
        self.f.args.claim = 'release'; self.rejected('requires --checkout-receipt')

    def test_dirty_source_fails(self):
        write(self.f.root / 'PhysProof/Fixture.lean', 'changed\n'); self.rejected('Dirty checkout')

    def test_assume_unchanged_cannot_hide_source_drift(self):
        command(self.f.root, 'git', 'update-index', '--assume-unchanged', 'PhysProof/Fixture.lean')
        write(self.f.root / 'PhysProof/Fixture.lean', 'changed\n')
        self.assertEqual(command(self.f.root, 'git', 'status', '--porcelain'), '')
        self.rejected('exact HEAD blob')

    def test_skip_worktree_cannot_hide_source_drift(self):
        command(self.f.root, 'git', 'update-index', '--skip-worktree', 'PhysProof/Fixture.lean')
        write(self.f.root / 'PhysProof/Fixture.lean', 'changed\n')
        self.assertEqual(command(self.f.root, 'git', 'status', '--porcelain'), '')
        self.rejected('exact HEAD blob')

    def test_ignored_orphan_source_is_rejected(self):
        write(self.f.root / '.git/info/exclude', 'PhysProof/Orphan.lean\n')
        write(self.f.root / 'PhysProof/Orphan.lean', 'theorem orphan : True := True.intro\n')
        self.rejected('Untracked/ignored production Lean input')

    def test_ignored_uncommitted_selected_manifest_is_rejected(self):
        write(self.f.root / '.lake/alt-manifest.json', self.f.manifest)
        self.f.args.manifest = '.lake/alt-manifest.json'
        self.assertEqual(command(self.f.root, 'git', 'status', '--porcelain'), '')
        self.rejected('manifest must be a committed regular file')

    def test_bundle_cannot_contain_release_checkout(self):
        self.f.args.bundle = self.f.base
        for key in ('kernel_receipt', 'census', 'pure_census', 'contracts', 'review'):
            setattr(self.f.args, key, 'bundle/' + getattr(self.f.args, key))
        self.rejected('must be disjoint')

    def test_bundle_cannot_equal_or_live_inside_checkout(self):
        for folder in (self.f.root, self.f.root / '.lake'):
            with self.subTest(folder=folder):
                self.f.args.bundle = folder
                self.rejected('must be disjoint')

    def test_unreviewed_contract_export_command_and_log_are_rejected(self):
        folder = self.f.bundle / 'contracts'
        write(folder / 'export.log', 'Replaced after review.\n')
        record = json.loads((folder / 'export.command.json').read_text())
        record.update(log_sha256=v.sha(folder / 'export.log'), cwd='/different/unreviewed/root', extra='new')
        write(folder / 'export.command.json', record)
        self.rejected('export command differs from reviewed snapshot')

    def test_unreviewed_export_log_cannot_rebind_its_own_hash(self):
        folder = self.f.bundle / 'contracts'
        write(folder / 'export.log', 'Warnings removed after review.\n')
        record = json.loads((folder / 'export.command.json').read_text())
        record['log_sha256'] = v.sha(folder / 'export.log')
        write(folder / 'export.command.json', record)
        self.rejected('export command differs from reviewed snapshot')

    def test_historical_snapshot_without_export_command_binding_is_rejected(self):
        del self.f.snap['export']
        write(self.f.bundle / 'contracts/snapshot.json', self.f.snap)
        self.f.report['snapshot']['sha256'] = v.sha(self.f.bundle / 'contracts/snapshot.json')
        write(self.f.bundle / 'contracts/report.json', self.f.report)
        self.f.refresh_review()
        self.rejected('export command differs from reviewed snapshot')

    def test_release_does_not_execute_ambient_hooks_or_path_programs(self):
        self.f.release()
        marker = self.f.base / 'ambient-execution'
        hook = write(self.f.base / 'ambient.sh', 'printf bad >> ' + shlex.quote(str(marker)) + '\n')
        for name in ('git', 'bash', 'elan', 'lean', 'python3'):
            p = write(self.f.bin / name, '#!/bin/sh\nprintf bad >> ' + shlex.quote(str(marker)) + '\nexit 93\n')
            p.chmod(0o755)
        with patch.dict(os.environ, {'BASH_ENV': str(hook), 'ENV': str(hook),
                                     'ELAN_TOOLCHAIN': 'unexpected', 'ELAN_HOME': str(self.f.base / 'unknown-elan'),
                                     'LEAN_SYSROOT': str(self.f.base / 'unknown-prefix'),
                                     'PYTHONPATH': str(self.f.base / 'unknown-python')}):
            result = self.accepted()
        self.assertFalse(marker.exists())
        self.assertFalse(result['execution_environment']['elan_lookup'])
        self.assertFalse(result['execution_environment']['ambient_environment_inherited'])

    def test_unverified_explicit_toolchain_is_rejected_before_execution(self):
        alternative = self.f.base / 'unverified-toolchain'
        shutil.copytree(self.f.prefix, alternative)
        marker = self.f.base / 'unverified-lean-executed'
        write(alternative / 'bin/lean', '#!/bin/sh\nprintf bad > ' + shlex.quote(str(marker)) + '\nexit 96\n')
        self.f.args.toolchain_root = alternative
        self.rejected('Hash mismatch')
        self.assertFalse(marker.exists())

    def test_portable_census_does_not_authorize_a_later_commit(self):
        write(self.f.root / 'release-note.txt', 'Metadata-only commit; production inputs unchanged.\n')
        command(self.f.root, '/usr/bin/git', 'add', 'release-note.txt')
        command(self.f.root, '/usr/bin/git', '-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.invalid',
                '-c', 'commit.gpgsign=false', '-c', 'core.hooksPath=/dev/null', 'commit', '-qm', 'Later metadata')
        status = c.census_status(self.f.census, self.f.pure, root=self.f.root,
                                toolchain_prefix=self.f.prefix, command_env=v.execution_environment())
        self.assertTrue(status['current'], status['reasons'])
        self.rejected('Kernel source snapshot does not match clean release commit')

    def test_fingerprint_selector_rejects_every_other_elan_request(self):
        wrapper = self.f.root / 'scripts/envcheck.sh'
        for request in ('which lake', 'which lean extra', 'install forbidden', 'which'):
            with self.subTest(request=request):
                write(wrapper, '#!/bin/bash\nelan ' + request + '\n')
                with self.assertRaisesRegex(v.Invalid, 'fingerprint API failed'):
                    v.envcheck_fingerprint(self.f.root, self.f.prefix, v.Reads(), {'workers': 2, 'timeout_seconds': 3600})

    def test_stale_kernel_source_commit_fails(self):
        self.f.kernel['source_before']['commit'] = '0' * 40; self.f.save_kernel(); self.rejected('source snapshot')

    def test_kernel_booleans_are_not_truthiness(self):
        for field in ('passed', 'commit_bound', 'inputs_unchanged', 'sandbox'):
            for value in (False, 1, 'true', None):
                with self.subTest(field=field, value=value):
                    self.f.kernel[field] = value; self.f.save_kernel(); self.rejected(field)
            self.f.kernel[field] = True

    def test_bool_checker_mapping_fails(self):
        self.f.kernel['checker_acceptance']['Lean paranoid'] = 'true'; self.f.save_kernel(); self.rejected('six-checker')

    def test_missing_checker_fails(self):
        del self.f.kernel['checker_acceptance']['nanoda']; self.f.save_kernel(); self.rejected('six-checker')

    def test_forged_acceptance_strings_do_not_replace_export(self):
        (self.f.bundle / 'selected.ndjson').unlink(); self.rejected('Missing regular evidence')

    def test_duplicate_selected_theorem_fails_even_if_receipt_hash_updated(self):
        rows = records(); rows.append(rows[-1]); self.f.write_export(rows)
        self.f.kernel['export']['sha256'] = v.sha(self.f.bundle / 'selected.ndjson'); self.f.save_kernel()
        self.rejected('Duplicate/empty exported declaration')

    def test_missing_selected_theorem_fails(self):
        self.f.write_export(records()[:-1]); self.f.kernel['export']['sha256'] = v.sha(self.f.bundle / 'selected.ndjson'); self.f.save_kernel()
        self.rejected('Selected theorem missing')

    def test_undeclared_reference_fails(self):
        rows = records(); rows[-2]['inductive']['ctors'] = []; self.f.write_export(rows)
        self.f.kernel['export']['sha256'] = v.sha(self.f.bundle / 'selected.ndjson'); self.f.save_kernel()
        self.rejected('undeclared constants')

    def test_nonstandard_axiom_hidden_by_no_axioms_log_fails(self):
        rows = records(); rows[-2] = {'axiom': {'name': 1, 'type': 0, 'levelParams': [], 'isUnsafe': False}}
        rows.insert(-1, {'axiom': {'name': 2, 'type': 1, 'levelParams': [], 'isUnsafe': False}})
        self.f.write_export(rows); self.f.kernel['export']['sha256'] = v.sha(self.f.bundle / 'selected.ndjson'); self.f.save_kernel()
        self.rejected('Nonstandard export axioms')

    def test_counterfeit_axiom_log_fails(self):
        p = self.f.bundle / 'paranoid.log'; p.write_text(p.read_text().replace('Uses no axioms', 'Uses axioms: propext'))
        self.f.kernel['steps'][-1]['log_sha256'] = v.sha(p); self.f.save_kernel(); self.rejected('disagrees with actual export')

    def test_duplicate_checker_acceptance_fails(self):
        p = self.f.bundle / 'paranoid.log'; p.write_text(p.read_text() + 'nanoda kernel accepts the solution\n')
        self.f.kernel['steps'][-1]['log_sha256'] = v.sha(p); self.f.save_kernel(); self.rejected('duplicate checker acceptance')

    def test_boolean_step_exit_code_rejected(self):
        self.f.kernel['steps'][0]['exit_code'] = False; self.f.save_kernel(); self.rejected('Unsuccessful step')

    def test_recorded_kernel_command_attacks_rejected(self):
        original = copy.deepcopy(self.f.kernel['steps'])
        mutations = [
            (2, [str(self.f.prefix / 'bin/lake'), 'check', '--paranoid', '--from-export=' + str(self.f.bundle / 'different.ndjson')]),
            (2, ['/bin/echo', 'check', '--paranoid', '--from-export=' + str(self.f.bundle / 'selected.ndjson')]),
            (0, ['echo', '--offline', '--no-cache', '--unshare-all']),
            (1, ['echo', 'not-an-export']),
            (1, original[1]['command'][:-1] + ['PhysProof.Fixture.other']),
        ]
        for index, argv in mutations:
            with self.subTest(index=index, argv=argv[-2:]):
                self.f.kernel['steps'] = copy.deepcopy(original)
                self.f.kernel['steps'][index]['command'] = argv
                self.f.save_kernel(); self.f.refresh_review(); self.rejected()

    def test_missing_log_hash_fails(self):
        del self.f.kernel['steps'][0]['log_sha256']; self.f.save_kernel(); self.rejected('Hash mismatch')

    def test_changed_runtime_fails(self):
        write(self.f.prefix / 'lib/lean/Init.olean', 'tampered'); self.rejected('content inventory mismatch')

    def test_stale_current_compiled_artifact_fails(self):
        write(self.f.root / '.lake/build/lib/lean/PhysProof/Fixture.olean', 'tampered'); self.rejected('Census incomplete/stale')

    def test_retained_partial_rebuild_fails(self):
        (self.f.bundle / 'rebuild').mkdir(); self.rejected('Retained rebuild artifacts incomplete')

    def test_retained_rebuild_hashes_pass_then_detect_tampering(self):
        target = self.f.bundle / 'rebuild/.lake/build/lib/lean/PhysProof/Fixture.olean'
        write(target, (self.f.root / '.lake/build/lib/lean/PhysProof/Fixture.olean').read_text())
        self.assertTrue(self.accepted()['selected_certification']['rebuild_artifacts_retained'])
        write(target, 'tampered'); self.rejected('Retained rebuild artifacts incomplete')

    def test_incomplete_census_fails(self):
        self.f.census['coverage']['complete'] = False; self.f.refresh_census(); self.rejected('Census incomplete/stale')

    def test_missing_census_fails(self):
        (self.f.bundle / 'census.json').unlink(); self.rejected('Missing regular evidence')

    def test_contract_unknown_cannot_be_reviewed_away(self):
        self.f.report['status'] = 'unknown'; write(self.f.bundle / 'contracts/report.json', self.f.report)
        self.f.refresh_review(); self.rejected('extraction/policy failed')

    def test_contract_type_must_match_actual_kernel_export(self):
        self.f.report['contracts'][0]['type_sha256'] = '0' * 64
        write(self.f.bundle / 'contracts/report.json', self.f.report); self.f.refresh_review(); self.rejected('type differs')

    def test_contract_report_is_recomputed_from_raw_rows(self):
        self.f.report['contracts'][0]['definition_closure_sha256'] = '0' * 64
        write(self.f.bundle / 'contracts/report.json', self.f.report); self.f.refresh_review(); self.rejected('disagrees with retained extraction')

    def test_unchanged_root_type_does_not_hide_changed_definition(self):
        root, definition = self.f.definition_case()
        self.assertEqual(self.accepted()['semantic_review']['selected_definition_correspondence']['declarations'], 2)
        original_type = self.f.report['contracts'][0]['type_sha256']
        definition['valueNodes'] = [['const', 'False', []]]
        definition['dataNodes'] = [['const', 'False', []]]
        definition['valueConstants'] = ['False']
        self.f.replace_raw_contract_rows([root, definition]); self.f.refresh_review()
        self.assertEqual(original_type, self.f.report['contracts'][0]['type_sha256'])
        self.rejected('bound.valueHash')

    def test_changed_definition_computation_metadata_fails(self):
        root, definition = self.f.definition_case()
        definition['declarationMetadata']['hints'] = 'opaque'
        self.f.replace_raw_contract_rows([root, definition]); self.f.refresh_review()
        self.rejected('bound.declarationMetadata')

    def test_contract_raw_export_tamper_fails(self):
        p = self.f.bundle / 'contracts/declarations.raw.jsonl'; p.write_text(p.read_text().replace('True.intro', 'False.elim'))
        self.rejected('Hash mismatch')

    def rebound_raw_export(self, change):
        raw = self.f.bundle / 'contracts/declarations.raw.jsonl'
        rows = [json.loads(line) for line in raw.read_text().splitlines()]
        change(rows)
        write(raw, ''.join(json.dumps(row) + '\n' for row in rows))
        # Rebind descriptors and review to reach the parser's coverage guard,
        # rather than merely failing the outer file-hash check.
        self.f.snap['raw_export']['sha256'] = v.sha(raw)
        write(self.f.bundle / 'contracts/snapshot.json', self.f.snap)
        self.f.report['snapshot']['sha256'] = v.sha(self.f.bundle / 'contracts/snapshot.json')
        write(self.f.bundle / 'contracts/report.json', self.f.report)
        self.f.refresh_review()

    def test_release_rejects_export_header_module_omission(self):
        self.f.release()
        self.rebound_raw_export(lambda rows: rows[0].update(projectModules=[]))
        self.rejected('source/compiler module coverage mismatch')

    def test_release_rejects_export_footer_count_mismatch(self):
        self.f.release()
        self.rebound_raw_export(lambda rows: rows[-1].update(declarations=2))
        self.rejected('empty or incomplete export')

    def test_release_rejects_export_foreign_owning_module(self):
        self.f.release()
        self.rebound_raw_export(lambda rows: rows[1].update(module='Mathlib.Foo'))
        self.rejected('unexpected owning module')

    def test_explicit_baseline_snapshot_avoids_common_basename_collision(self):
        old = copy.deepcopy(self.f.snap)
        old['source']['commit'] = '0' * 40
        path = write(self.f.bundle / 'baseline/snapshot.json', old)
        report = a.audit(self.f.snap, a.load_contracts(self.f.root / 'verification/proof-contracts.json'), old)
        for key in ('snapshot', 'source_artifact_binding', 'instrument_sha256', 'contracts_sha256'):
            report[key] = self.f.report[key]
        report['baseline'] = {'path': '/historical/baseline/snapshot.json', 'sha256': v.sha(path)}
        self.f.report = report; write(self.f.bundle / 'contracts/report.json', report); self.f.refresh_review()
        self.rejected('Hash mismatch')
        self.f.args.baseline_snapshot = 'baseline/snapshot.json'
        self.assertEqual(self.accepted()['semantic_review']['report_status'], 'pass')
        write(path, 'tampered baseline\n'); self.rejected('Hash mismatch')

    def test_unreviewed_report_fails(self):
        self.f.review['decisions'] = []; write(self.f.bundle / 'review.json', self.f.review); self.rejected('per-declaration review')

    def test_execution_review_required(self):
        del self.f.review['execution_review']; write(self.f.bundle / 'review.json', self.f.review); self.rejected('explicit integrator/CI review')

    def test_review_must_endorse_exact_bundle(self):
        self.f.review['evidence_sha256']['export'] = '0' * 64; write(self.f.bundle / 'review.json', self.f.review)
        self.rejected('exact evidence bundle')

    def test_duplicate_json_key_rejected(self):
        p = self.f.bundle / 'review.json'; p.write_text(p.read_text().replace('"schema_version": 1', '"schema_version": 1, "schema_version": 1'))
        self.rejected('Duplicate JSON key')

    def test_traversal_absolute_and_symlink_paths_fail(self):
        for path in ('../bundle/census.json', str(self.f.bundle / 'census.json'), 'contracts/../census.json'):
            self.f.args.census = path; self.rejected('normalized and relative')
        self.f.args.census = 'linked.json'; (self.f.bundle / 'linked.json').symlink_to(self.f.bundle / 'census.json')
        self.rejected('Symlink evidence')

    def test_release_missing_build_step_fails(self):
        self.f.release(); self.f.checkout['steps'] = [r for r in self.f.checkout['steps'] if r['name'] != 'build']
        write(self.f.bundle / 'checkout.json', self.f.checkout); self.f.refresh_review(); self.rejected('omits required verification')

    def test_release_missing_timeout_fails(self):
        self.f.release(); del self.f.env['timeout_seconds']; write(self.f.bundle / 'envcheck.json', self.f.env)
        self.f.refresh_review(); self.rejected('resource configuration')

    def test_release_requires_retained_replay_log(self):
        self.f.release(); write(self.f.bundle / 'envcheck.log', 'counterfeit CLEAN\n')
        self.f.refresh_review(); self.rejected('Retained replay log lacks')

    def test_release_incomplete_private_parts_fails(self):
        self.f.release(); self.f.env['module_parts'][MODULE]['is_module'] = True
        write(self.f.bundle / 'envcheck.json', self.f.env); self.f.refresh_review(); self.rejected('module parts mismatch')

    def test_release_stale_replay_fingerprint_fails(self):
        self.f.release(); self.f.env['input_fingerprint'] = '3' * 64
        write(self.f.bundle / 'envcheck.json', self.f.env); self.f.refresh_review(); self.rejected('fingerprint stale')

    def test_public_clone_contamination_fails(self):
        self.f.release(); self.f.provenance['private_fetch_used'] = True
        write(self.f.bundle / 'public.json', self.f.provenance); self.f.refresh_review(); self.rejected('Private fetch contamination')

    def test_cli_rejects_output_inside_checkout(self):
        args = self.cli_args(); args += ['--output', str(self.f.root / 'new-report.json')]
        process = subprocess.run(args, capture_output=True, text=True)
        self.assertEqual(process.returncode, 2, process.stderr)
        self.assertFalse((self.f.root / 'new-report.json').exists())

    def cli_args(self):
        return [sys.executable, '-B', str(ROOT / 'scripts/validate-proof-release.py'),
                '--root', str(self.f.root), '--bundle', str(self.f.bundle), '--toolchain-root', str(self.f.prefix),
                '--bubblewrap', str(self.f.bwrap), '--manifest', self.f.args.manifest,
                '--census', 'census.json', '--pure-census', 'pure.json', '--contracts', 'contracts/report.json', '--review', 'review.json']

    def test_cli_output_is_new_external_and_immutable(self):
        args = self.cli_args() + ['--output', str(self.f.args.output)]
        process = subprocess.run(args, capture_output=True, text=True)
        self.assertEqual(process.returncode, 0, process.stdout + process.stderr)
        before = self.f.args.output.read_bytes()
        process = subprocess.run(args, capture_output=True, text=True)
        self.assertEqual(process.returncode, 2)
        self.assertEqual(before, self.f.args.output.read_bytes())


class PresentationControls(unittest.TestCase):
    def test_binder_only_exception_is_narrow_and_reported(self):
        explicit = [['const', 'Nat', []], ['bvar', 0], ['forall', 'explicit', 0, 1]]
        implicit = copy.deepcopy(explicit); implicit[-1][1] = 'implicit'
        row = {'kind': 'theorem', 'typeHash': a.dag_hash(explicit, 2), 'universeCount': 0,
               'declarationMetadata': {}, 'unsafe': False, 'partial': False}
        fresh = dict(row, typeHash=a.dag_hash(implicit, 2),
                     typeExactNamesBinderErasedHash=a.dag_hash(implicit, 2, private=False, binder_info=False))
        erased = {'helper': a.dag_hash(explicit, 2, private=False, binder_info=False)}
        result = v.definition_correspondence({'helper': fresh}, {'helper': row}, {'helper'}, [], erased)
        self.assertEqual(len(result), 1)
        self.assertNotEqual(result[0]['snapshot_type_sha256'], result[0]['export_type_sha256'])
        with self.assertRaises(v.Invalid):
            v.definition_correspondence({'helper': fresh}, {'helper': row}, {'helper'}, ['helper'], erased)
        for field, value in (('kind', 'definition'), ('universeCount', 1), ('unsafe', True)):
            with self.subTest(field=field), self.assertRaises(v.Invalid):
                v.definition_correspondence({'helper': dict(fresh, **{field: value})}, {'helper': row}, {'helper'}, [], erased)

    def test_erasing_binders_does_not_normalize_private_names(self):
        left = [['const', '_private.PhysProof.M.0.bound', []]]
        right = [['const', '_private.PhysProof.M.1.bound', []]]
        self.assertNotEqual(a.dag_hash(left, 0, private=False, binder_info=False),
                            a.dag_hash(right, 0, private=False, binder_info=False))


if __name__ == '__main__':
    unittest.main()
