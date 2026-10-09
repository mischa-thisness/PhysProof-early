#!/usr/bin/env python3
"""Controls for the coverage join and the newly promoted omnibus gate."""
import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'scripts'))
import validation_axiom_evidence as v

class EvidenceTests(unittest.TestCase):
    def test_dependencies_are_exact_and_rows_without_witness_are_unknown(self):
        axioms = [{'name': 'PhysProof.ax'}, {'name': 'PhysProof.graphOnly'}]
        experiments = [dict(name=n, file=f, lean_def='m') for n,f in
                       [('positive','nested/A.lean'), ('pure','B.lean'), ('missing','C.lean')]]
        witnesses = [dict(file=f, measurement='m', theorem=n) for f,n in
                     [('nested/A.lean','Nested.positive'), ('B.lean','pure')]]
        evidence = {'PhysProof.Nested.positive': ['PhysProof.ax'], 'PhysProof.pure': ['propext']}
        matrix, links = v.join(axioms, experiments, witnesses, evidence)
        self.assertEqual(matrix, {'PhysProof.ax': ['positive'], 'PhysProof.graphOnly': []})
        self.assertEqual(links['missing']['nonkernel_axiom_closure'], None)
        self.assertEqual(links['pure']['status'], 'measured')
        # A missing closure must not silently turn the positive case pure.
        matrix, links = v.join(axioms, experiments, witnesses, {})
        self.assertIsNone(links['positive']['nonkernel_axiom_closure'])
        self.assertFalse(matrix['PhysProof.ax'])

    def test_omnibus_gate_detects_drift_and_missing_file(self):
        g = v.module('omnibus_gate_test', 'generate-validation-omnibus.py')
        with tempfile.TemporaryDirectory() as d:
            root = Path(d); out = root/'Omnibus.lean'
            with patch.multiple(g, ROOT=root, OUT_LEAN=out), \
                 patch.object(g, 'scan', return_value={}), \
                 patch.object(g, 'coverage', return_value={}), \
                 patch.object(g, 'render_lean', return_value='expected\n'), \
                 patch.object(g, 'build_stats', return_value=dict(registered_predictions=1,
                    registered_refutations=0, experiments_covered=1, experiments_total=1)), \
                 patch.object(sys, 'argv', ['generator', '--check']), \
                 contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(g.main(), 1)
                out.write_text('drifted\n'); self.assertEqual(g.main(), 1)
                out.write_text('expected\n'); self.assertEqual(g.main(), 0)

    def test_gate_is_mandatory(self):
        makefile = (v.ROOT/'Makefile').read_text()
        line = next(l for l in makefile.splitlines() if l.startswith('INTEGRITY_CHECKS :='))
        self.assertIn('omnibus-check', line.split())
        recipe = makefile.split('omnibus-check:\n', 1)[1].split('\n\n')[0]
        self.assertNotIn('||', recipe)
        self.assertIn('--check', recipe)

if __name__ == '__main__': unittest.main()
