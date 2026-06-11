#!/usr/bin/env python3
"""Validation tests for .paradigm-data.json schema and data integrity.

Run:
  python3 tests/test_paradigm_data.py -v

Requires: .paradigm-data.json must exist. Generate it first:
  python3 scripts/extract-paradigm-data.py
"""
import json
import os
import re
import unittest
from datetime import datetime

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PARADIGM_DATA_PATH = os.path.join(PROJECT_DIR, '.paradigm-data.json')


def _load_paradigm_data():
    """Load .paradigm-data.json or raise a helpful error."""
    if not os.path.isfile(PARADIGM_DATA_PATH):
        raise FileNotFoundError(
            f"File not found: {PARADIGM_DATA_PATH}\n"
            "Run 'python3 scripts/extract-paradigm-data.py' first to generate .paradigm-data.json"
        )
    with open(PARADIGM_DATA_PATH) as f:
        return json.load(f)


class TestParadigmDataSchema(unittest.TestCase):
    """Tests that .paradigm-data.json has the correct schema."""

    @classmethod
    def setUpClass(cls):
        cls.data = _load_paradigm_data()

    # Test 1: File exists and is valid JSON (implicit in setUpClass)

    def test_required_top_level_keys(self):
        """Test 2: All required top-level keys present."""
        required = ['trust_hierarchy', 'validation_results', 'empirical_coverage',
                     'axiom_health', 'sparkline', 'nodes', 'meta']
        for key in required:
            self.assertIn(key, self.data, f"Missing top-level key: {key}")

    def test_trust_hierarchy_structure(self):
        """Test 3: trust_hierarchy.levels has exactly 6 entries."""
        th = self.data['trust_hierarchy']
        self.assertIn('levels', th)
        self.assertEqual(len(th['levels']), 6,
                         f"Expected 6 trust levels, got {len(th['levels'])}")

    def test_trust_level_fields(self):
        """Test 4: Each trust level has keys: level, name, count."""
        for lvl in self.data['trust_hierarchy']['levels']:
            self.assertIn('level', lvl, f"Missing 'level' in: {lvl.get('name', '?')}")
            self.assertIn('name', lvl, f"Missing 'name' in level {lvl.get('level', '?')}")
            self.assertIn('count', lvl, f"Missing 'count' in: {lvl.get('name', '?')}")
            self.assertIsInstance(lvl['count'], int,
                                 f"count should be int for {lvl['name']}, got {type(lvl['count'])}")

    def test_l0_kernel_count(self):
        """Test 5: L0 count >= 3 (dynamically computed kernel axioms)."""
        l0 = self.data['trust_hierarchy']['levels'][0]
        self.assertEqual(l0['name'], 'Lean Kernel')
        self.assertGreaterEqual(l0['count'], 3,
                                f"L0 should have >= 3 kernel axioms (dynamically computed), "
                                f"got {l0['count']}")

    def test_l1_mathlib_count(self):
        """Test 6: L1 count > 200 (Mathlib imports)."""
        l1 = self.data['trust_hierarchy']['levels'][1]
        self.assertEqual(l1['name'], 'Mathlib')
        self.assertGreater(l1['count'], 200,
                           f"L1 should have > 200 Mathlib imports, got {l1['count']}")

    def test_axiom_health_fields(self):
        """Test 8: axiom_health has all required counters."""
        ah = self.data['axiom_health']
        required = ['sorry_count', 'done_count', 'contagion_chains',
                     'true_placeholder_count', 'instance_sorry_count', 'tainted_done_count']
        for key in required:
            self.assertIn(key, ah, f"Missing axiom_health key: {key}")
            self.assertIsInstance(ah[key], int,
                                 f"axiom_health.{key} should be int, got {type(ah[key])}")

    def test_axiom_health_contagion_severity(self):
        """axiom_health has contagion_by_severity breakdown."""
        ah = self.data['axiom_health']
        self.assertIn('contagion_by_severity', ah)
        sev = ah['contagion_by_severity']
        for level in ['critical', 'high', 'medium', 'low']:
            self.assertIn(level, sev, f"Missing severity level: {level}")

    def test_axiom_health_milestones(self):
        """axiom_health has milestones array."""
        ah = self.data['axiom_health']
        self.assertIn('milestones', ah)
        self.assertIsInstance(ah['milestones'], list)

    def test_axiom_health_top_contagion(self):
        """axiom_health has top_contagion_sources array."""
        ah = self.data['axiom_health']
        self.assertIn('top_contagion_sources', ah)
        self.assertIsInstance(ah['top_contagion_sources'], list)
        self.assertLessEqual(len(ah['top_contagion_sources']), 5)

    def test_meta_generated_at(self):
        """Test 9: meta.generated_at is a valid ISO 8601 timestamp."""
        meta = self.data['meta']
        self.assertIn('generated_at', meta)
        ts = meta['generated_at']
        self.assertIsInstance(ts, str)
        # Must match ISO 8601 pattern: YYYY-MM-DDTHH:MM:SS
        self.assertRegex(ts, r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}',
                         f"generated_at does not look like ISO 8601: {ts}")

    def test_meta_git_hash(self):
        """Test 10: meta.git_hash is a 7+ character hex string."""
        meta = self.data['meta']
        self.assertIn('git_hash', meta)
        h = meta['git_hash']
        self.assertGreaterEqual(len(h), 7, f"git_hash too short: {h}")
        self.assertRegex(h, r'^[0-9a-f]+$', f"git_hash is not hex: {h}")

    def test_meta_source_timestamps(self):
        """meta includes sorry_db_generated and contagion_db_generated timestamps."""
        meta = self.data['meta']
        self.assertIn('sorry_db_generated', meta)
        self.assertIn('contagion_db_generated', meta)


class TestParadigmDataIntegrity(unittest.TestCase):
    """Tests that data values are internally consistent."""

    @classmethod
    def setUpClass(cls):
        cls.data = _load_paradigm_data()

    def test_sorry_count_positive(self):
        """Test 11: axiom_health.sorry_count > 0."""
        self.assertGreater(self.data['axiom_health']['sorry_count'], 0)

    def test_done_exceeds_open(self):
        """Test 12: axiom_health.done_count > axiom_health.sorry_count (more proved than open)."""
        ah = self.data['axiom_health']
        self.assertGreater(ah['done_count'], ah['sorry_count'],
                           f"done ({ah['done_count']}) should exceed open ({ah['sorry_count']})")

    def test_trust_level_counts_plausible(self):
        """Test 7: Sum of L2-L5 counts is within range of sorry-db sorrys[] size.

        The corpus grows monotonically (done entries stay listed): 831 as of
        2026-06-10. Lower bound catches truncation/corruption of .sorry-db;
        upper bound catches runaway duplication. Re-baseline when it drifts.
        """
        levels = self.data['trust_hierarchy']['levels']
        total_l2_l5 = sum(lvl['count'] for lvl in levels[2:])
        self.assertGreater(total_l2_l5, 700,
                           f"L2-L5 sum {total_l2_l5} too low (expected ~831; "
                           f"possible .sorry-db truncation)")
        self.assertLess(total_l2_l5, 1200,
                        f"L2-L5 sum {total_l2_l5} too high (expected ~831; "
                        f"possible entry duplication)")

    def test_validation_results_is_list(self):
        """Test 13: validation_results is a list (empty OK for now, Plan 02 fills it)."""
        self.assertIsInstance(self.data['validation_results'], list)

    def test_sparkline_is_list(self):
        """Test 14: sparkline is a list (empty OK for now)."""
        self.assertIsInstance(self.data['sparkline'], list)

    def test_nodes_is_list(self):
        """Test 15: nodes is a list (empty OK for now)."""
        self.assertIsInstance(self.data['nodes'], list)

    def test_empirical_coverage_has_coverage_pct(self):
        """Test 16: empirical_coverage has coverage_pct key."""
        ec = self.data['empirical_coverage']
        self.assertIn('coverage_pct', ec)

    def test_contagion_chains_non_negative(self):
        """contagion_chains is a non-negative int. Zero is the current healthy
        state (.contagion-db reports 0 sorry_definitions as of 2026-06-10);
        the schema invariant is field presence + type, not positivity."""
        cc = self.data['axiom_health']['contagion_chains']
        self.assertIsInstance(cc, int)
        self.assertGreaterEqual(cc, 0)

    def test_l0_has_axioms_list(self):
        """L0 level includes an axioms list."""
        l0 = self.data['trust_hierarchy']['levels'][0]
        self.assertIn('axioms', l0)
        self.assertIsInstance(l0['axioms'], list)
        self.assertGreaterEqual(len(l0['axioms']), 3)

    def test_l0_axioms_are_strings(self):
        """L0 axioms are all strings."""
        l0 = self.data['trust_hierarchy']['levels'][0]
        for ax in l0['axioms']:
            self.assertIsInstance(ax, str, f"Axiom should be string: {ax}")

    def test_trust_levels_ordered(self):
        """Trust levels are numbered 0-5 in order."""
        levels = self.data['trust_hierarchy']['levels']
        for i, lvl in enumerate(levels):
            self.assertEqual(lvl['level'], i,
                             f"Level at index {i} has level={lvl['level']}")

    def test_total_declarations_present(self):
        """trust_hierarchy includes total_declarations."""
        th = self.data['trust_hierarchy']
        self.assertIn('total_declarations', th)
        self.assertIsInstance(th['total_declarations'], int)
        self.assertGreater(th['total_declarations'], 0)


class TestParadigmDataDeclarations(unittest.TestCase):
    """Tests for trust hierarchy declarations (Plan 04-01)."""

    @classmethod
    def setUpClass(cls):
        cls.data = _load_paradigm_data()

    def test_l0_has_declarations(self):
        """L0 has declarations key (normalized from axioms)."""
        l0 = self.data['trust_hierarchy']['levels'][0]
        self.assertIn('declarations', l0)
        self.assertIsInstance(l0['declarations'], list)
        self.assertGreaterEqual(len(l0['declarations']), 3,
                                f"L0 should have >= 3 declarations, got {len(l0['declarations'])}")

    def test_l0_declarations_schema(self):
        """L0 declarations have name, status, description."""
        l0 = self.data['trust_hierarchy']['levels'][0]
        for d in l0['declarations']:
            self.assertIn('name', d, f"L0 declaration missing 'name'")
            self.assertIn('status', d, f"L0 declaration missing 'status'")
            self.assertIn('description', d, f"L0 declaration missing 'description'")
            self.assertEqual(d['status'], 'kernel',
                             f"L0 declaration status should be 'kernel', got {d['status']}")

    def test_l2_has_declarations(self):
        """L2 has declarations array matching its count."""
        l2 = self.data['trust_hierarchy']['levels'][2]
        self.assertIn('declarations', l2)
        self.assertIsInstance(l2['declarations'], list)
        self.assertEqual(len(l2['declarations']), l2['count'],
                         f"L2 declarations length {len(l2['declarations'])} != count {l2['count']}")

    def test_l2_declarations_have_difficulty_and_phase(self):
        """L2 declarations include difficulty and phase fields."""
        l2 = self.data['trust_hierarchy']['levels'][2]
        for d in l2['declarations'][:10]:  # Check first 10
            self.assertIn('difficulty', d, f"L2 declaration missing 'difficulty': {d.get('name', '?')}")
            self.assertIn('phase', d, f"L2 declaration missing 'phase': {d.get('name', '?')}")

    def test_l4_has_declarations(self):
        """L4 has declarations key (may be empty if count is 0)."""
        l4 = self.data['trust_hierarchy']['levels'][4]
        self.assertIn('declarations', l4)
        self.assertIsInstance(l4['declarations'], list)
        self.assertEqual(len(l4['declarations']), l4['count'])

    def test_l5_has_declarations(self):
        """L5 has declarations key."""
        l5 = self.data['trust_hierarchy']['levels'][5]
        self.assertIn('declarations', l5)
        self.assertIsInstance(l5['declarations'], list)
        self.assertEqual(len(l5['declarations']), l5['count'])

    def test_declaration_schema_all_levels(self):
        """Every declaration across all levels has name, status, description."""
        levels = self.data['trust_hierarchy']['levels']
        for lvl in levels:
            decls = lvl.get('declarations', [])
            for d in decls:
                self.assertIn('name', d,
                              f"L{lvl['level']} declaration missing 'name'")
                self.assertIsInstance(d['name'], str,
                                     f"L{lvl['level']} name should be str")
                self.assertIn('status', d,
                              f"L{lvl['level']} declaration missing 'status'")
                self.assertIsInstance(d['status'], str,
                                     f"L{lvl['level']} status should be str")
                self.assertIn('description', d,
                              f"L{lvl['level']} declaration missing 'description'")
                self.assertIsInstance(d['description'], str,
                                     f"L{lvl['level']} description should be str")


class TestParadigmDataPlan02(unittest.TestCase):
    """Tests for Plan 02 data: validation, sparkline, nodes, coverage."""

    @classmethod
    def setUpClass(cls):
        cls.data = _load_paradigm_data()

    def test_validation_results_non_empty(self):
        """validation_results has >= 40 file entries.

        62 actual as of 2026-06-10. A flat (non-recursive) Validation/ glob
        regresses to 13 — the bound must exceed the 18 top-level files so a
        recurrence of the subdirectory drop fails here.
        """
        vr = self.data['validation_results']
        self.assertGreaterEqual(len(vr), 40,
                                f"Expected >= 40 validation file entries, got {len(vr)} "
                                f"(13-18 means Validation/ subdirectories were dropped)")

    def test_validation_results_have_experiments(self):
        """Each validation result has experiments list with required keys."""
        for v in self.data['validation_results']:
            self.assertIn('experiments', v, f"Missing 'experiments' in {v.get('file', '?')}")
            self.assertIn('file', v)
            self.assertIn('experiment_count', v)
            self.assertIn('sorry_free', v)
            for exp in v['experiments']:
                self.assertIn('name', exp, f"Missing 'name' in experiment")
                self.assertIn('value', exp, f"Missing 'value' in experiment {exp.get('name', '?')}")
                self.assertIn('reference', exp, f"Missing 'reference' in {exp.get('name', '?')}")
                self.assertIn('pass', exp, f"Missing 'pass' in {exp.get('name', '?')}")

    def test_validation_total_experiments(self):
        """Total experiments across all files >= 120 (213 actual as of 2026-06-10;
        the flat-glob regressed state was 54, so the bound must sit above it)."""
        total = sum(len(v['experiments']) for v in self.data['validation_results'])
        self.assertGreaterEqual(total, 120,
                                f"Expected >= 120 total experiments, got {total}")

    def test_bell_test_has_4_experiments(self):
        """BellTest.lean result has 4 experiments."""
        bell = [v for v in self.data['validation_results']
                if 'BellTest' in v.get('file', '')]
        self.assertEqual(len(bell), 1, "BellTest.lean not found in validation_results")
        self.assertEqual(bell[0]['experiment_count'], 4,
                         f"BellTest should have 4 experiments, got {bell[0]['experiment_count']}")

    def test_sparkline_data_points(self):
        """sparkline has >= 60 data points sorted by session."""
        sp = self.data['sparkline']
        self.assertGreaterEqual(len(sp), 60,
                                f"Expected >= 60 sparkline points, got {len(sp)}")
        # Sorted by session
        sessions = [p['session'] for p in sp]
        self.assertEqual(sessions, sorted(sessions), "Sparkline not sorted by session")
        # Each entry has session, open, done
        for p in sp:
            self.assertIn('session', p)
            self.assertIn('open', p)
            self.assertIn('done', p)
            self.assertIsInstance(p['session'], int)
            self.assertIsInstance(p['open'], int)
            self.assertIsInstance(p['done'], int)

    def test_sparkline_last_entry(self):
        """Last sparkline entry has done > open."""
        sp = self.data['sparkline']
        if sp:
            self.assertGreater(sp[-1]['done'], sp[-1]['open'],
                               f"Last entry: done={sp[-1]['done']} should exceed open={sp[-1]['open']}")

    def test_nodes_array_non_empty(self):
        """nodes has >= 100 entries with required fields."""
        nodes = self.data['nodes']
        self.assertGreaterEqual(len(nodes), 100,
                                f"Expected >= 100 nodes, got {len(nodes)}")
        for n in nodes:
            self.assertIn('id', n, f"Missing 'id' in node")
            self.assertIn('label', n, f"Missing 'label' in node {n.get('id', '?')}")
            self.assertIn('phase', n, f"Missing 'phase' in node {n.get('id', '?')}")
            self.assertIn('status', n, f"Missing 'status' in node {n.get('id', '?')}")

    def test_coverage_percentage_range(self):
        """coverage_pct is between 0 and 100."""
        cov = self.data['empirical_coverage']
        pct = cov['coverage_pct']
        self.assertGreaterEqual(pct, 0, f"coverage_pct {pct} < 0")
        self.assertLessEqual(pct, 100, f"coverage_pct {pct} > 100")

    def test_coverage_has_node_lists(self):
        """empirical_coverage has directly_validated and other fields."""
        cov = self.data['empirical_coverage']
        self.assertIn('total_nodes', cov)
        self.assertIn('directly_validated', cov)
        self.assertIn('directly_validated_count', cov)
        self.assertIsInstance(cov['directly_validated'], list)

    def test_total_json_size(self):
        """JSON file size < 800KB (~541KB actual after the recursive Validation
        glob recovered 49 subdirectory files, 2026-06-10; cap leaves ~48% headroom
        to keep the /api/paradigm payload sane)."""
        size = os.path.getsize(PARADIGM_DATA_PATH)
        self.assertLess(size, 800_000,
                        f"JSON too large: {size} bytes (limit 800KB)")


if __name__ == '__main__':
    unittest.main()
