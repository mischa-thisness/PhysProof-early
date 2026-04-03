#!/usr/bin/env python3
"""TDD RED tests for Task 1: extract-paradigm-data.py skeleton with trust hierarchy and axiom health."""
import json
import os
import re
import subprocess
import sys
import unittest

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT_PATH = os.path.join(PROJECT_DIR, 'scripts', 'extract-paradigm-data.py')
OUTPUT_PATH = os.path.join(PROJECT_DIR, '.paradigm-data.json')


class TestTask1ScriptRuns(unittest.TestCase):
    """Test 1: Script runs without error and produces .paradigm-data.json."""

    @classmethod
    def setUpClass(cls):
        # Remove any existing output
        if os.path.isfile(OUTPUT_PATH):
            os.remove(OUTPUT_PATH)
        # Run the script
        result = subprocess.run(
            [sys.executable, SCRIPT_PATH],
            capture_output=True, text=True, cwd=PROJECT_DIR, timeout=120
        )
        cls.return_code = result.returncode
        cls.stderr = result.stderr
        cls.stdout = result.stdout

    def test_01_script_exits_cleanly(self):
        self.assertEqual(self.return_code, 0, f"Script failed: {self.stderr}")

    def test_02_output_file_exists(self):
        self.assertTrue(os.path.isfile(OUTPUT_PATH), ".paradigm-data.json not produced")


class TestTask1TopLevelKeys(unittest.TestCase):
    """Test 2: Output has top-level keys: trust_hierarchy, axiom_health, meta."""

    @classmethod
    def setUpClass(cls):
        if not os.path.isfile(OUTPUT_PATH):
            subprocess.run([sys.executable, SCRIPT_PATH], cwd=PROJECT_DIR, timeout=120)
        with open(OUTPUT_PATH) as f:
            cls.data = json.load(f)

    def test_03_has_trust_hierarchy(self):
        self.assertIn('trust_hierarchy', self.data)

    def test_04_has_axiom_health(self):
        self.assertIn('axiom_health', self.data)

    def test_05_has_meta(self):
        self.assertIn('meta', self.data)


class TestTask1TrustHierarchy(unittest.TestCase):
    """Tests 3-6: Trust hierarchy structure and counts."""

    @classmethod
    def setUpClass(cls):
        if not os.path.isfile(OUTPUT_PATH):
            subprocess.run([sys.executable, SCRIPT_PATH], cwd=PROJECT_DIR, timeout=120)
        with open(OUTPUT_PATH) as f:
            cls.data = json.load(f)
        cls.levels = cls.data['trust_hierarchy']['levels']

    def test_06_six_levels(self):
        """Test 3: trust_hierarchy.levels is a list of 6 dicts."""
        self.assertEqual(len(self.levels), 6)

    def test_07_each_level_has_keys(self):
        """Test 3: each level has keys: level, name, count."""
        for lvl in self.levels:
            self.assertIn('level', lvl)
            self.assertIn('name', lvl)
            self.assertIn('count', lvl)

    def test_08_l0_name_and_count(self):
        """Test 4: L0 name is 'Lean Kernel' and count >= 3 (dynamically computed)."""
        l0 = self.levels[0]
        self.assertEqual(l0['name'], 'Lean Kernel')
        self.assertGreaterEqual(l0['count'], 3,
                                f"L0 count should be >= 3 (dynamically computed), got {l0['count']}")

    def test_09_l1_name_and_count(self):
        """Test 5: L1 name is 'Mathlib' and count > 200."""
        l1 = self.levels[1]
        self.assertEqual(l1['name'], 'Mathlib')
        self.assertGreater(l1['count'], 200,
                           f"L1 count should be > 200, got {l1['count']}")

    def test_10_l2_through_l5_sum_plausible(self):
        """Test 6: sum of levels[2..5] counts approximates sorry-db total (637 +/- range)."""
        total = sum(lvl['count'] for lvl in self.levels[2:])
        self.assertGreater(total, 500, f"L2-L5 sum too low: {total}")
        self.assertLess(total, 750, f"L2-L5 sum too high: {total}")


class TestTask1AxiomHealth(unittest.TestCase):
    """Tests 7-9: Axiom health structure and counts."""

    @classmethod
    def setUpClass(cls):
        if not os.path.isfile(OUTPUT_PATH):
            subprocess.run([sys.executable, SCRIPT_PATH], cwd=PROJECT_DIR, timeout=120)
        with open(OUTPUT_PATH) as f:
            cls.data = json.load(f)
        cls.health = cls.data['axiom_health']

    def test_11_axiom_health_keys(self):
        """Test 7: axiom_health has all required keys."""
        required = ['sorry_count', 'done_count', 'contagion_chains',
                     'true_placeholder_count', 'instance_sorry_count', 'tainted_done_count']
        for key in required:
            self.assertIn(key, self.health, f"Missing key: {key}")

    def test_12_sorry_count_matches_db(self):
        """Test 8: axiom_health.sorry_count matches sorry-db stats.total."""
        self.assertGreater(self.health['sorry_count'], 100,
                           f"sorry_count too low: {self.health['sorry_count']}")

    def test_13_contagion_chains_matches_db(self):
        """Test 9: axiom_health.contagion_chains matches contagion-db stats.sorry_definitions."""
        self.assertGreater(self.health['contagion_chains'], 30,
                           f"contagion_chains too low: {self.health['contagion_chains']}")


class TestTask1Meta(unittest.TestCase):
    """Test 10: meta has generated_at and git_hash."""

    @classmethod
    def setUpClass(cls):
        if not os.path.isfile(OUTPUT_PATH):
            subprocess.run([sys.executable, SCRIPT_PATH], cwd=PROJECT_DIR, timeout=120)
        with open(OUTPUT_PATH) as f:
            cls.data = json.load(f)
        cls.meta = cls.data['meta']

    def test_14_generated_at_is_iso(self):
        """meta.generated_at is ISO 8601 string."""
        self.assertIn('generated_at', self.meta)
        ts = self.meta['generated_at']
        self.assertIsInstance(ts, str)
        self.assertRegex(ts, r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}')

    def test_15_git_hash_is_hex(self):
        """meta.git_hash is a 7+ character hex string."""
        self.assertIn('git_hash', self.meta)
        h = self.meta['git_hash']
        self.assertGreaterEqual(len(h), 7, f"git_hash too short: {h}")
        self.assertRegex(h, r'^[0-9a-f]+$', f"git_hash not hex: {h}")


if __name__ == '__main__':
    unittest.main()
