import argparse
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
def module(name):
    spec = importlib.util.spec_from_file_location(name.replace('-', '_'), ROOT / 'scripts' / (name + '.py'))
    loaded = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(loaded)
    return loaded

class HeaderProducers(unittest.TestCase):
    def test_energy_uses_published_closures_and_zero_is_undefined(self):
        energy = module('compute-universe-metrics')
        with patch.object(energy, '_read_session_count', return_value=10):
            result = energy.compute_energy_estimate({'done': 2})
            self.assertEqual(result['total_proofs'], 2)
            self.assertEqual(result['est_joules_per_proof'], 2430000)
            self.assertIsNone(energy.compute_energy_estimate({'done': 0})['est_joules_per_proof'])
            with self.assertRaises(ValueError):
                energy.compute_energy_estimate({})

    def test_trust_weights_exact_classified_cohort_including_missing_findings(self):
        trust = module('compute-trust-weighted')
        with tempfile.TemporaryDirectory() as tmp:
            temp = Path(tmp)
            files = {
                'PROOF_KIND_SUMMARY': {'counts': {'genuine': 1, 'axiom_discharged': 5}, 'headline_done': 6},
                'SORRY_DB': {'sorrys': [
                    {'file': 'A.lean', 'decl_name': 'same', 'line': 10, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                    {'file': 'A.lean', 'decl_name': 'same', 'line': 10, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                    {'file': 'B.lean', 'decl_name': 'same', 'line': 20, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                    {'file': 'C.lean', 'decl_name': 'unmatched', 'line': 30, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                    {'file': 'D.lean', 'decl_name': 'stale', 'line': 40, 'status': 'done', 'proof_kind': 'stale'},
                    {'file': 'E.lean', 'decl_name': 'mixed_refuted', 'line': 50, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                    {'file': 'F.lean', 'decl_name': 'mixed_placeholder', 'line': 60, 'status': 'done', 'proof_kind': 'axiom_discharged'},
                ]},
                'AXIOM_DISCHARGE_REPORT': {'findings': [
                    {'file': 'A.lean', 'theorem': 'same', 'line': 10, 'axiom': 'debt'},
                    {'file': 'D.lean', 'theorem': 'stale', 'line': 40, 'axiom': 'debt'},
                ]},
                'CONCLUSION_DEFEQ_REPORT': {'findings': [
                    {'file': 'B.lean', 'theorem': 'same', 'line': 20, 'axiom': 'physics', 'severity': 'high'},
                    {'file': 'E.lean', 'theorem': 'mixed_refuted', 'line': 50, 'axiom': 'refuted+unknown', 'severity': 'high'},
                    {'file': 'F.lean', 'theorem': 'mixed_placeholder', 'line': 60, 'axiom': 'placeholder+unknown', 'severity': 'high'},
                ]},
                'AXIOM_STRATIFICATION': {'axioms': [{'name': 'debt', 'level': 2}, {'name': 'physics', 'level': 4},
                                                  {'name': 'refuted', 'level': 7}, {'name': 'placeholder', 'level': 5}]},
            }
            patches = {}
            for attr, value in files.items():
                p = temp / (attr + '.json'); p.write_text(json.dumps(value)); patches[attr] = str(p)
            patches['REPORT_PATH'] = str(temp / 'output.json')
            with contextlib.ExitStack() as stack:
                for attr, value in patches.items(): stack.enter_context(patch.object(trust, attr, value, create=True))
                stack.enter_context(patch('sys.argv', ['compute-trust-weighted.py', '--summary']))
                with contextlib.redirect_stdout(io.StringIO()): self.assertEqual(trust.main(), 0)
                report = json.loads(Path(trust.REPORT_PATH).read_text())
                self.assertEqual(report['trust_weighted_done'], 2.8)
                levels = report['per_bucket']['axiom_discharged']['by_level']
                self.assertEqual(sum(x['count'] for x in levels.values()), 5)
                self.assertEqual(levels['7']['contribution'], 0)
                self.assertEqual(levels['5']['contribution'], 0.15)
                self.assertEqual(report['unknown_axioms_count'], 3)
                # A stale cohort/summary pair must never overwrite the last report.
                before = Path(trust.REPORT_PATH).read_bytes()
                p = Path(trust.PROOF_KIND_SUMMARY); value = json.loads(p.read_text()); value['counts']['axiom_discharged'] = 6; p.write_text(json.dumps(value))
                with self.assertRaises(ValueError), contextlib.redirect_stdout(io.StringIO()): trust.main()
                self.assertEqual(Path(trust.REPORT_PATH).read_bytes(), before)

    def test_effort_total_excludes_orphans_without_deleting_their_records(self):
        effort = module('effort-check')
        rows = [
            {'name': 'work', 'file': 'A.lean', 'status': 'open'},
            {'name': 'orphan', 'file': '', 'status': 'orphaned'},
            {'name': 'admission', 'file': 'B.lean', 'status': 'permanent', 'tags': ['permanent-by-design']},
        ]
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            out = Path(tmp) / 'effort.json'
            effort.cmd_write_json(argparse.Namespace(write_json=str(out)), {'sorrys': rows})
            result = json.loads(out.read_text())
            self.assertEqual(result['counts']['total_open'], 1)
            self.assertEqual(result['counts']['total_permanent'], 1)
            self.assertEqual(len(result['targets']), 3)

if __name__ == '__main__': unittest.main()
