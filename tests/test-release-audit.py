#!/usr/bin/env python3
"""Exercise release planning against live and retired refutations.

Regression for the s908 incident: a retired, kernel-refuted axiom was still
recommended for an upstream PR. A filed PR or a proved replacement must not
silently authorize a construction task whose own statement is refuted.

Run: python3 tests/test-release-audit.py
"""
from __future__ import annotations

import contextlib
import importlib.util
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

PROJECT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PROJECT / "scripts"))
spec = importlib.util.spec_from_file_location("release_audit", PROJECT / "scripts/release-audit.py")
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)


class RefutedPlanningTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="physproof-release-audit-")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root / "docs").mkdir()
        for constant, relative in {
            "PROJECT_DIR": ".",
            "CRITERIA_PATH": "docs/pillar-criteria.json",
            "SORRY_DB_PATH": ".sorry-db",
            "AXIOM_STRAT_PATH": ".axiom-stratification.json",
            "MATHLIB_CONTRIB_PATH": ".mathlib-contributions.json",
            "REFUTED_AXIOMS_PATH": ".refuted-axioms.json",
        }.items():
            p = patch.object(audit, constant, self.root / relative, create=True)
            p.start()
            self.addCleanup(p.stop)
        self.write(".sorry-db", {"sorrys": []})
        self.write(".axiom-stratification.json", {"axioms": []})
        self.write(".mathlib-contributions.json", {"entries": []})
        self.write(".refuted-axioms.json", {
            "axioms": [{"name": "live_bad_axiom", "refuted_session": 800}],
            "retired": [{"name": "gone_axiom", "refuted_session": 803, "deleted_session": 905}],
        })

    def write(self, relative, data):
        (self.root / relative).write_text(json.dumps(data), encoding="utf-8")

    def run_report(self, kind="mathlib_pr", name="gone_axiom", **extra):
        self.write("docs/pillar-criteria.json", {"pillars": {"test": {
            "name": "Test pillar",
            "blockers": [{"kind": kind, "name": name,
                          "action": "submit this claim upstream", **extra}],
        }}})
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            code = audit.cmd_what_blocks("test", True)
        return code, json.loads(output.getvalue())["blockers"]

    def assert_invalid(self, code, blockers):
        self.assertEqual(code, 1)
        self.assertEqual([b["kind"] for b in blockers], ["invalid_criterion"])
        self.assertNotIn("submit this claim upstream", json.dumps(blockers))

    def test_live_and_retired_refutations_are_not_construction_tasks(self):
        for kind in ("mathlib_pr", "mathlib_pr_series", "infrastructure"):
            for name in ("live_bad_axiom", "gone_axiom"):
                with self.subTest(kind=kind, name=name):
                    self.assert_invalid(*self.run_report(kind, name))

    def test_filed_ledger_entry_does_not_clear_a_refuted_task(self):
        self.write(".mathlib-contributions.json", {"entries": [{
            "name": "old_pr", "linked_axioms": ["gone_axiom"], "status": "filed",
        }]})
        self.assert_invalid(*self.run_report())

    def test_replacement_does_not_excuse_refuted_task_name(self):
        (self.root / "Replacement.lean").write_text("theorem replacement : 1 = 1 := rfl\n")
        self.assert_invalid(*self.run_report(
            "infrastructure", referent_theorems=["replacement"], referent_file="Replacement.lean"))

    def test_qualified_names_match_but_similar_identifiers_do_not(self):
        self.assert_invalid(*self.run_report(name="Spectral.gone_axiom"))
        for name in ("gone_axiom_fixed", "not_gone_axiom", "gone_axiom'"):
            with self.subTest(name=name):
                code, blockers = self.run_report(name=name)
                self.assertEqual(code, 1)
                self.assertEqual(blockers[0]["kind"], "mathlib_pr")

    def test_retired_record_is_passive_even_with_historical_action_text(self):
        self.assertEqual(self.run_report("retired_blocker"), (0, []))

    def test_valid_filed_work_still_clears(self):
        self.write(".mathlib-contributions.json", {"entries": [{
            "name": "honest_lemma", "status": "filed",
        }]})
        self.assertEqual(self.run_report(name="honest_lemma"), (0, []))

    def test_unavailable_registry_is_not_a_clean_planning_verdict(self):
        registry = self.root / ".refuted-axioms.json"
        for contents in (None, "{broken", "[]", '{"axioms": "bad", "retired": []}',
                         '{"axioms": [], "retired": [{}]}'):
            with self.subTest(contents=contents):
                if contents is None:
                    registry.unlink(missing_ok=True)
                else:
                    registry.write_text(contents)
                code, blockers = self.run_report(name="honest_lemma")
                self.assertEqual(code, 1)
                self.assertEqual([b["kind"] for b in blockers], ["audit_input"])
                self.assertNotIn("submit this claim upstream", json.dumps(blockers))

    def test_empty_valid_registry_allows_ordinary_planning(self):
        self.write(".refuted-axioms.json", {"axioms": [], "retired": []})
        code, blockers = self.run_report(name="honest_lemma")
        self.assertEqual(code, 1)
        self.assertEqual(blockers[0]["kind"], "mathlib_pr")


if __name__ == "__main__":
    unittest.main(verbosity=2)
