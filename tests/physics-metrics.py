"""Independent small-graph oracles for the dashboard's structural measurements."""
import gzip
import importlib.util
import json
import math
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('universe', ROOT / 'scripts/compute-universe-metrics.py')
metrics = importlib.util.module_from_spec(spec)
spec.loader.exec_module(metrics)


class PhysicsMetrics(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.cache = patch.object(metrics, '_EIG_CACHE_PATH', str(self.root / 'eigenvalues.json'))
        self.cache.start()
        self.addCleanup(self.cache.stop)

    def graph(self, n, edges):
        nodes = [{'id': str(i), 'blockedBy': []} for i in range(n)]
        for a, b in edges:
            nodes[b]['blockedBy'].append(str(a))
        p = self.root / 'graph.json'
        p.write_text(json.dumps({'nodes': nodes}))
        return str(p)

    def test_two_triangles_keep_both_zero_modes(self):
        p = self.graph(6, [(0,1),(1,2),(2,0),(3,4),(4,5),(5,3)])
        r = metrics.compute_spectral(p)
        self.assertEqual(r['component_sizes'], [3,3])
        self.assertEqual(r['spectral_gap'], 0)
        self.assertEqual(r['first_positive_eigenvalue'], 3)
        self.assertEqual(r['largest_component_gap'], 3)
        self.assertEqual(r['von_neumann_entropy'], 2)
        self.assertEqual(r['von_neumann_max'], 2)
        self.assertEqual(r['effective_modes'], 4)
        self.assertEqual(r['spectral_rank'], 4)

    def test_adding_isolates_does_not_change_entropy_or_rank_bound(self):
        base = [(0,1),(1,2),(2,0)]
        a = metrics.compute_spectral(self.graph(3, base))
        b = metrics.compute_spectral(self.graph(7, base))
        for key in ['von_neumann_entropy','von_neumann_max','spectral_rank','effective_modes']:
            self.assertEqual(a[key], b[key])
        self.assertEqual(b['isolated_count'], 4)
        self.assertEqual(b['spectral_gap'], 0)

    def test_complete_graph_attains_log_n_minus_one(self):
        r = metrics.compute_spectral(self.graph(5, [(i,j) for i in range(5) for j in range(i)]))
        self.assertEqual(r['spectral_gap'], 5)
        self.assertEqual(r['von_neumann_entropy'], 2)
        self.assertEqual(r['articulation_count'], 0)
        self.assertAlmostEqual(sum(r['spectrum_probabilities']), 1)

    def test_star_and_ring_share_gap_but_not_single_vertex_fragility(self):
        star = metrics.compute_spectral(self.graph(6, [(0,i) for i in range(1,6)]))
        ring = metrics.compute_spectral(self.graph(6, [(i,(i+1)%6) for i in range(6)]))
        self.assertEqual(star['spectral_gap'], 1)
        self.assertEqual(ring['spectral_gap'], 1)
        self.assertEqual(star['articulation_count'], 1)
        self.assertEqual(star['articulation_points'][0]['extra_components'], 4)
        self.assertEqual(ring['articulation_count'], 0)

    def test_empty_singleton_and_single_edge(self):
        for n in [0,1,3]:
            r = metrics.compute_spectral(self.graph(n, []))
            self.assertIsNone(r['von_neumann_entropy'])
            self.assertIsNone(r['effective_modes'])
            self.assertIsNone(r['von_neumann_max'])
            self.assertEqual(r['component_count'], n)
            self.assertEqual(r['spectral_gap'], 0 if n > 1 else None)
        r = metrics.compute_spectral(self.graph(2, [(0,1)]))
        self.assertEqual(r['spectral_gap'], 2)
        self.assertEqual(r['von_neumann_entropy'], 0)
        self.assertEqual(r['effective_modes'], 1)

    def test_pure_python_solver_on_bridged_triangles(self):
        edges = [(0,1),(1,2),(2,0),(3,4),(4,5),(5,3),(2,3)]
        with patch.object(metrics, '_FORCE_PURE_PY', True):
            r = metrics.compute_spectral(self.graph(6, edges))
        self.assertAlmostEqual(r['spectral_gap'], (5-math.sqrt(17))/2, places=6)
        self.assertEqual(r['articulation_count'], 2)

    def test_edge_union_deduplicates_and_excludes_self_and_missing(self):
        p = self.root / 'graph.json'
        p.write_text(json.dumps({'nodes': [
            {'id':'a','blockedBy':['a','b','b','absent'],'blocks':['c']},
            {'id':'b','blocks':['a']}, {'id':'c'}]}))
        r = metrics.compute_spectral(str(p))
        self.assertEqual(r['edge_count'], 2)
        self.assertEqual(r['component_count'], 1)
        self.assertEqual(r['articulation_points'][0]['id'], 'a')

    def test_dependents_are_distinct_and_cycles_never_count_the_origin(self):
        p = self.graph(3, [(0,1),(0,1),(1,0),(0,0),(1,2)])
        r = metrics.compute_darwinism(p)
        self.assertEqual(r['node_count'], 3)
        self.assertEqual(r['per_node']['0']['direct'], 1)
        self.assertEqual(r['per_node']['0']['transitive'], 2)
        self.assertEqual(r['per_node']['1']['transitive'], 2)
        self.assertEqual(r['dependent_histogram'], {'0':1,'1':1,'2':1})

    def test_compression_is_bytes_and_weighting_is_explicit(self):
        lean = self.root / 'PhysProof'
        lean.mkdir()
        small = b'theorem one : True := by trivial\n' + b'-- explanation\n'*50
        large = b''.join(f'def x{i} := {i}\n'.encode() for i in range(20))
        (lean / 'Small.lean').write_bytes(small)
        (lean / 'Large.lean').write_bytes(large)
        (lean / 'Excluded.lean').write_text('private def hidden := 3\n')
        with patch.object(metrics,'LEAN_DIR',str(lean)), patch.object(metrics,'PROJECT_ROOT',str(self.root)):
            r = metrics.compute_kolmogorov()
            self.assertEqual(r, metrics.compute_kolmogorov())
        a,b = len(gzip.compress(small,compresslevel=9,mtime=0)),len(gzip.compress(large,compresslevel=9,mtime=0))
        self.assertEqual(r['total_raw'],len(small)+len(large))
        self.assertEqual(r['total_compressed'],a+b)
        self.assertEqual(r['weighted_density'],round((a+b)/21,1))
        self.assertEqual(r['avg_density'],round((a+b/20)/2,1))
        self.assertEqual(r['files_excluded'],1)

    def test_energy_scenario_has_no_invented_erasure_floor(self):
        with patch.object(metrics,'_read_session_count',return_value=10):
            r = metrics.compute_energy_estimate({'done':2})
            self.assertEqual(r['est_joules_per_proof'],45*3*3600*10/2)
            self.assertEqual(r['measurement_status'],'unmetered')
            self.assertIsNone(r['landauer_ratio'])
            self.assertIsNone(r['landauer_per_proof'])
            self.assertIsNone(metrics.compute_energy_estimate({'done':0})['est_joules_per_proof'])
            for value in [None,-1,True,2.5]:
                with self.assertRaises(ValueError): metrics.compute_energy_estimate({'done':value})
        with patch.object(metrics,'_read_session_count',return_value=0):
            self.assertIsNone(metrics.compute_energy_estimate({'done':2})['est_joules_per_proof'])


if __name__ == '__main__':
    unittest.main(verbosity=2)
