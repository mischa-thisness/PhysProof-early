#!/usr/bin/env python3
"""Bounded Python controls for structural coverage and contract failures."""
import copy
import importlib.util
import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest import mock
import subprocess

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
spec = importlib.util.spec_from_file_location('declaration_audit', ROOT / 'scripts/proof-declaration-audit.py')
a = importlib.util.module_from_spec(spec)
spec.loader.exec_module(a)


def row(name='PhysProof.Fixture.root', kind='theorem', **kw):
    return dict(name=name, module='PhysProof.Fixture', kind=kind,
                typeHash='type', universeCount=0, reducibility='regular', declarationMetadata={},
                dataHash=None, unsafe=False, partial=False, axioms=[], typeConstants=[], valueConstants=[], **kw)


def snapshot(rows):
    return {'schema_version': 1, 'complete': True, 'source': {'input_sha256': 'source',
            'toolchain_sha256': 'lean', 'manifest_sha256': 'deps', 'fixture_only': True},
            'coverage': {'complete': True, 'declarations': len(rows)}, 'declarations': rows}


CONTRACT = {'name': 'PhysProof.Fixture.root', 'module': 'PhysProof.Fixture',
            'classification': 'mathematical_theorem', 'allowed_axioms': sorted(a.STANDARD),
            'companion_required': False, 'companion': None}


def raw_export_records():
    """Small valid compiler-format export; mutations below change one guard input."""
    declaration = dict(row(), record='declaration', userName=CONTRACT['name'],
                       private=False, internal=False, typeNodes=[['const', 'True', []]],
                       typeRoot=0, valueNodes=[['const', 'True.intro', []]], valueRoot=0,
                       dataNodes=[], dataRoot=0, dataError=None)
    return [{'record': 'header', 'schema': a.SCHEMA, 'leanVersion': 'fixture',
             'imports': ['PhysProof.Fixture'], 'projectModules': ['PhysProof.Fixture']},
            declaration, {'record': 'footer', 'declarations': 1}]


class DeclarationTests(unittest.TestCase):
    def test_binder_universe_and_bound_variables_preserved(self):
        nodes = [['sort', ['param', 0]], ['bvar', 0], ['forall', 'explicit', 0, 1]]
        baseline = a.dag_hash(nodes, 2)
        for edit in ([['sort', ['param', 1]], *nodes[1:]],
                     [nodes[0], ['bvar', 1], nodes[2]],
                     [*nodes[:2], ['forall', 'implicit', 0, 1]]):
            self.assertNotEqual(baseline, a.dag_hash(edit, 2))
        with self.assertRaises(ValueError):
            a.dag_hash([['app', 0, 0]], 0)
        with self.assertRaises(ValueError):
            a.dag_hash([['unknown']], 0)

    def test_malformed_dag_fields_and_bool_indices_rejected(self):
        malformed = [([['nat', 1], ['app', False, 0]], 1),
                     ([['nat', 1]], True), ([['nat', True]], 0),
                     ([['const', 'Nat', [], 'extra']], 0),
                     ([['sort', ['param', False]]], 0),
                     ([['sort', ['unknown']]], 0),
                     ([['bvar', 0], ['forall', 'invented', 0, 0]], 1)]
        for nodes, root in malformed:
            with self.subTest(nodes=nodes), self.assertRaises(ValueError):
                a.dag_hash(nodes, root)

    def test_initial_requires_review_then_identical_snapshot_passes(self):
        s = snapshot([row()])
        self.assertEqual(a.audit(s, [CONTRACT])['status'], 'review_required')
        self.assertEqual(a.audit(s, [CONTRACT], s)['status'], 'pass')

    def test_raw_type_delta_never_dropped(self):
        old = snapshot([row()]); new = copy.deepcopy(old)
        new['declarations'][0]['typeHash'] = 'changed'
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['status'], 'review_required')
        self.assertEqual(result['comparison']['raw_type_deltas'], [CONTRACT['name']])

    def test_definition_semantics_with_unchanged_theorem_type(self):
        r, d = row(), row('PhysProof.Fixture.bound', 'definition')
        r['typeConstants'] = [d['name']]; d['dataHash'] = 'one'
        old = snapshot([r, d]); new = copy.deepcopy(old)
        new['declarations'][1]['dataHash'] = 'two'
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['status'], 'review_required')
        self.assertEqual(result['comparison']['raw_type_deltas'], [])
        self.assertEqual(result['comparison']['definition_influence'][r['name']], [d['name']])

    def test_private_helper_body_change_propagates_through_public_definition(self):
        theorem = row()
        surface = row('PhysProof.Fixture.surface', 'definition')
        leaf = row('_private.PhysProof.Fixture.0.helper', 'definition', private=True, internal=True)
        theorem['typeConstants'] = [surface['name']]
        surface['valueConstants'] = [leaf['name']]
        surface['dataHash'], leaf['dataHash'] = 'reference-to-private-helper', 'one'
        old = snapshot([theorem, surface, leaf]); new = copy.deepcopy(old)
        new['declarations'][2]['dataHash'] = 'two'
        self.assertEqual(a.audit(old, [CONTRACT], old)['status'], 'pass')
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['status'], 'review_required')
        self.assertEqual(result['contracts'][0]['status'], 'review_required')
        self.assertEqual(result['comparison']['raw_type_deltas'], [])
        self.assertEqual(result['comparison']['definition_influence'][theorem['name']], [leaf['name']])

    def test_missing_contract_root_fails_even_with_a_complete_nonempty_snapshot(self):
        old = snapshot([row(), row('PhysProof.Fixture.other')])
        new = snapshot([row('PhysProof.Fixture.other')])
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['status'], 'fail')
        self.assertEqual(result['contracts'][0]['status'], 'fail')
        self.assertIn({'name': CONTRACT['name'], 'reason': 'required declaration missing'}, result['violations'])

    def test_constructor_change_seeds_parent_structure(self):
        root, parent, ctor = row(), row('PhysProof.Fixture.Model', 'inductive'), row('PhysProof.Fixture.Model.mk', 'constructor')
        root['typeConstants'] = [parent['name']]
        ctor['declarationMetadata'] = {'inductive': parent['name']}
        old = snapshot([root, parent, ctor]); new = copy.deepcopy(old)
        new['declarations'][2]['typeHash'] = 'changed_field'
        self.assertTrue(a.audit(new, [CONTRACT], old)['semantic_review_needed'])

    def test_companion_only_when_explicitly_required(self):
        s = snapshot([row()])
        self.assertEqual(a.audit(s, [CONTRACT], s)['status'], 'pass')
        contract = dict(CONTRACT, companion_required=True, companion=CONTRACT['name'] + '_unconditional')
        self.assertEqual(a.audit(s, [contract], s)['status'], 'fail')

    def test_axiom_violation_cannot_be_overridden_by_matching_baseline(self):
        r = row(); r['axioms'] = ['sorryAx']
        s = snapshot([r])
        self.assertEqual(a.audit(s, [CONTRACT], s)['status'], 'fail')

    def test_duplicate_incomplete_and_missing_binding_rejected(self):
        for s in (snapshot([row(), row()]), dict(snapshot([row()]), complete=False),
                  dict(snapshot([row()]), source={})):
            with self.assertRaises(ValueError):
                a.valid_snapshot(s)

    def test_partial_export_missing_footer_is_unknown(self):
        with tempfile.TemporaryDirectory() as d:
            p = Path(d) / 'raw.jsonl'
            p.write_text(json.dumps({'record':'header', 'schema':a.SCHEMA,
                                    'imports':['PhysProof.Fixture'], 'projectModules':['PhysProof.Fixture']}) + '\n')
            with self.assertRaises(ValueError):
                a.read_export(p, ['PhysProof.Fixture'], ['PhysProof.Fixture'])

    def test_read_export_rejects_each_incomplete_or_foreign_coverage(self):
        cases = [('missing_module', ['PhysProof.Fixture', 'PhysProof.Other'],
                  lambda records: None, 'source/compiler module coverage mismatch'),
                 ('footer_count', ['PhysProof.Fixture'],
                  lambda records: records[-1].update(declarations=2), 'empty or incomplete export'),
                 ('foreign_owner', ['PhysProof.Fixture'],
                  lambda records: records[1].update(module='Mathlib.Foo'), 'unexpected owning module')]
        with tempfile.TemporaryDirectory() as directory:
            p = Path(directory) / 'raw.jsonl'
            def write(records):
                p.write_text(''.join(json.dumps(r) + '\n' for r in records))
            write(raw_export_records())
            _, rows = a.read_export(p, ['PhysProof.Fixture'], ['PhysProof.Fixture'])
            self.assertEqual(list(rows), [CONTRACT['name']])
            for label, expected, mutate, error in cases:
                records = raw_export_records(); mutate(records); write(records)
                with self.subTest(case=label), self.assertRaisesRegex(ValueError, error):
                    a.read_export(p, expected, ['PhysProof.Fixture'])

    def test_private_generated_names_and_removed_rows_conserved(self):
        old = {n: row(n) for n in ('_private.PhysProof.Fixture.0.helper', 'PhysProof.Fixture.root')}
        new = {n: row(n) for n in ('_private.PhysProof.Fixture.1.helper', 'PhysProof.Fixture.root', 'PhysProof.Fixture.Model.ctorIdx._impl')}
        result = a.compare_rows(old, new)
        self.assertEqual((result['paired'], len(result['removed']), len(result['added']), result['ledger_rows']), (1, 1, 2, 4))
        self.assertTrue(result['ledger_complete'])

    def test_upstream_pin_change_needs_review(self):
        old = snapshot([row()]); new = copy.deepcopy(old)
        new['source']['manifest_sha256'] = 'new-mathlib'
        self.assertEqual(a.audit(new, [CONTRACT], old)['status'], 'review_required')

    def test_dependency_source_change_needs_review_with_identical_pins_and_rows(self):
        old = snapshot([row()]); old['source']['dependency_source_sha256'] = 'old-source'
        new = copy.deepcopy(old); new['source']['dependency_source_sha256'] = 'patched-source'
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['status'], 'review_required')
        self.assertEqual(result['contracts'][0]['status'], 'review_required')
        self.assertEqual(result['comparison']['changes'], [])
        self.assertEqual(result['violations'], [])

    def test_export_snapshot_binds_exact_export_command_record_without_running_lean(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory) / 'root'; output = Path(directory) / 'output'
            root.mkdir(); output.mkdir()
            for name in ('ExportProofDeclarations.lean', 'proof-declaration-audit.py', 'lake-build.sh',
                         'build-status.py', '_honesty_binding.py', '_lean_comments.py'):
                path = root / 'scripts' / name; path.parent.mkdir(exist_ok=True)
                path.write_text('fixture instrument\n')
            commands = {}
            def command(argv, cwd, out, label, timeout, env=None):
                (out / (label + '.log')).write_text(label + ' fixture log\n')
                if label == 'export':
                    (out / 'declarations.raw.jsonl').write_text('fixture raw export\n')
                result = {'command': argv, 'cwd': str(cwd), 'exit_code': 0,
                          'timeout_seconds': timeout, 'elapsed_seconds': 0.125,
                          'log_sha256': a.digest(out / (label + '.log')), 'fixture_marker': label}
                commands[label] = result
                return result
            source = {'input_sha256': 'source', 'production_sources_match_commit': True}
            artifacts = {'complete': True, 'dependencies': {}}
            with mock.patch.object(a, 'project_modules', return_value=['PhysProof.Fixture']), \
                 mock.patch.object(a, 'input_binding', return_value=source), \
                 mock.patch.object(a, 'run_command', side_effect=command), \
                 mock.patch.object(a, 'read_export', return_value=({'leanVersion': 'fixture'}, {CONTRACT['name']: row()})), \
                 mock.patch('_honesty_binding.capture_binding', return_value=artifacts):
                result = a.export_snapshot(root, output, [CONTRACT], 5)
            self.assertEqual(result['build'], commands['build'])
            self.assertEqual(result['export'], commands['export'])
            self.assertEqual(result['export']['log_sha256'], a.digest(output / 'export.log'))

    def test_outside_contract_public_change_still_requires_review(self):
        old = snapshot([row(), row('PhysProof.Fixture.other')]); new = copy.deepcopy(old)
        new['declarations'][1]['typeHash'] = 'changed'
        result = a.audit(new, [CONTRACT], old)
        self.assertEqual(result['contracts'][0]['status'], 'pass')
        self.assertEqual(result['status'], 'review_required')
        self.assertIn('PhysProof.Fixture.other', result['comparison']['public_review_candidates'])

    def test_full_and_selected_scopes_cannot_be_confused(self):
        old = snapshot([row()]); new = copy.deepcopy(old)
        old['coverage']['mode'] = 'selected'; new['coverage']['mode'] = 'all_project_modules'
        with self.assertRaises(ValueError):
            a.audit(new, [CONTRACT], old)

    def test_definition_closure_hash_changes_without_type_change(self):
        r, d = row(), row('PhysProof.Fixture.bound', 'definition')
        r['typeConstants'] = [d['name']]; d['dataHash'] = 'one'
        rows = {r['name']: r, d['name']: d}
        old = a.definition_closure(r['name'], rows, {})
        d['dataHash'] = 'two'
        self.assertNotEqual(old['sha256'], a.definition_closure(r['name'], rows, {})['sha256'])

    def test_dirty_production_source_cannot_pass(self):
        s = snapshot([row()]); s['source'].pop('fixture_only')
        s['source']['production_sources_match_commit'] = False
        report = a.audit(s, [CONTRACT], s)
        self.assertEqual(report['status'], 'unknown')
        self.assertFalse(report['passed'])

    def test_commit_match_uses_bytes_not_index_status(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory); source = root / 'PhysProof.lean'
            original = b'theorem test : True := True.intro\n'
            source.write_bytes(original)
            blob = hashlib.sha1(b'blob ' + str(len(original)).encode() + b'\0' + original).hexdigest()
            def git(command, **kwargs):
                if 'ls-tree' in command:
                    return f'100644 blob {blob}\tPhysProof.lean\0'
                if '--show-object-format' in command:
                    return 'sha1\n'
                return '0' * 40 + '\n'
            with mock.patch.object(a.subprocess, 'check_output', side_effect=git), \
                 mock.patch('_honesty_binding._command', side_effect=lambda root, *cmd, **kw: git(list(cmd)).strip()):
                self.assertTrue(a.input_binding(root)['production_sources_match_commit'])
                source.write_bytes(b'theorem test : False := sorry\n')
                self.assertFalse(a.input_binding(root)['production_sources_match_commit'])

    def test_cli_partial_snapshot_writes_unknown_and_exits_two(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory); (root / 'partial.json').write_text('{"complete":false}')
            command = [sys.executable, str(ROOT / 'scripts/proof-declaration-audit.py'), 'compare',
                       '--snapshot', str(root / 'partial.json'), '--contracts', str(ROOT / 'verification/proof-contracts.json'),
                       '--output', str(root / 'result')]
            result = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(result.returncode, 2, result.stderr)
            self.assertEqual(json.loads((root / 'result/report.json').read_text())['status'], 'unknown')


if __name__ == '__main__':
    unittest.main()
