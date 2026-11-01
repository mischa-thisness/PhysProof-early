#!/usr/bin/env python3
"""Run the deploy script's final verdict and newest-journal lookup under bash.

The extra Workers and the search-index rebuild only warn, so a deploy where one
of them failed still printed a clean "✅ Dashboard verified and live" line
(integration review 2026-10-31). The verdict now names each warn-only failure.
Separately, the newest-journal lookup ran `ls JOURNAL/session-*.md` inside a
pipeline: with no journal on disk, pipefail turned ls's exit into a silent exit
of the whole deploy, so the "skip" branch after it was dead code.

Both blocks are cut from scripts/deploy-dashboard.sh and run under
`set -euo pipefail`, as the deploy runs them. Offline: no network, server or
credentials.
"""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/deploy-dashboard.sh").read_text()

VERDICT = SOURCE[SOURCE.index('DEPLOY_WARNINGS=""'):
                 SOURCE.index("exit 2\nfi", SOURCE.index('DEPLOY_WARNINGS=""')) + len("exit 2\nfi")]
LOOKUP = SOURCE[SOURCE.index("LATEST_SESSION=$("):
                SOURCE.index("sort -n | tail -1)", SOURCE.index("LATEST_SESSION=$(")) + len("sort -n | tail -1)")]


def run(script, env=None):
    return subprocess.run(["bash", "-c", "set -euo pipefail\n" + script],
                          capture_output=True, text=True, env=env or {"PATH": "/usr/bin:/bin"}, timeout=30)


class FinalVerdict(unittest.TestCase):
    def verdict(self, prod_ok="true", extra_failed="", probes_failed="", search_ok="true"):
        return run("DOMAIN=example.test\n"
                   f"PROD_OK={prod_ok}\n"
                   f"EXTRA_WORKERS_FAILED='{extra_failed}'\n"
                   f"EXTRA_PROBES_FAILED='{probes_failed}'\n"
                   f"SEARCH_INDEX_OK={search_ok}\n" + VERDICT)

    def test_clean_deploy_prints_the_plain_verdict(self):
        r = self.verdict()
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Dashboard verified and live at https://example.test/", r.stdout)
        self.assertNotIn("warning", r.stdout)

    def test_each_warn_only_failure_is_named_and_the_exit_stays_zero(self):
        cases = {
            "extra_failed": (" physproof-argon", "extra Worker upload failed: physproof-argon"),
            "probes_failed": (" physproof-argon", "extra Worker shell missing: physproof-argon"),
            "search_ok": ("false", "search index not rebuilt"),
        }
        for field, (value, phrase) in cases.items():
            with self.subTest(field=field):
                r = self.verdict(**{field: value})
                self.assertEqual(r.returncode, 0, r.stderr)
                self.assertIn("⚠ Dashboard verified and live at https://example.test/, with warnings: ", r.stdout)
                self.assertIn(phrase, r.stdout)
                self.assertNotIn("✅", r.stdout)

    def test_all_warnings_are_listed_together(self):
        r = self.verdict(extra_failed=" a", probes_failed=" b", search_ok="false")
        self.assertEqual(r.returncode, 0, r.stderr)
        line = [l for l in r.stdout.splitlines() if "with warnings" in l][0]
        self.assertIn("with warnings: extra Worker upload failed: a; extra Worker shell missing: b; "
                      "search index not rebuilt", line)

    def test_a_failed_verification_still_exits_2(self):
        r = self.verdict(prod_ok="false", search_ok="false")
        self.assertEqual(r.returncode, 2)
        self.assertIn("POST-DEPLOY VERIFICATION FAILED", r.stdout)
        self.assertNotIn("verified and live", r.stdout)

    def test_unset_stage_variables_do_not_trip_set_u(self):
        r = run("DOMAIN=example.test\nPROD_OK=true\n" + VERDICT)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Dashboard verified and live", r.stdout)


class NewestJournalLookup(unittest.TestCase):
    def lookup(self, names):
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / "JOURNAL").mkdir()
            for n in names:
                (Path(d) / "JOURNAL" / n).write_text("")
            return run(f"PROJECT_DIR='{d}'\n" + LOOKUP + '\necho "latest=[$LATEST_SESSION]"')

    def test_no_journal_leaves_it_empty_instead_of_killing_the_deploy(self):
        r = self.lookup([])
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("latest=[]", r.stdout)

    def test_picks_the_highest_number_not_the_last_name(self):
        r = self.lookup(["session-99.md", "session-1025.md", "session-0100.md", "session-1025.mobile.svg"])
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("latest=[1025]", r.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
