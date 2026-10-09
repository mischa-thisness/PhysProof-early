#!/usr/bin/env python3
"""Run the shipped artifact-selection/SVG gate blocks in an offline fixture."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = (ROOT / "scripts/end-session.sh").read_text()


def block(name):
    return SOURCE.split(f"# BEGIN {name}", 1)[1].split(f"# END {name}", 1)[0]


class AssignedArtifactsTests(unittest.TestCase):
    def run_case(self, newer, current_svg=True, other_svg=False, mutation=False):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            journals = root / "JOURNAL"
            journals.mkdir()
            current = journals / "session-929.md"
            current.write_text("# Session 929 — Verified return transport\n")
            os.utime(current, (100, 100))
            other = journals / newer
            other.write_text("# Another authored account\n")
            os.utime(other, (200, 200))
            if current_svg:
                current.with_suffix(".svg").write_text('<svg viewBox="0 0 900 300"/>')
            if other_svg:
                other.with_suffix(".svg").write_text('<svg viewBox="0 0 900 300"/>')
            (root / "scripts").mkdir()
            # Rendering validity is tested by the real SVG suite; this fixture
            # isolates which artifact the unchanged missing-file gate inspects.
            (root / "scripts/smoke-session-svg.py").write_text(
                'print("overlaps=0 font=0 twin=0 sketch=0 caption=0 dup=0 anim_unsafe=0")\n')
            (root / "scripts/emit.sh").write_text('printf "%s\\n" "$*" >> events.log\n')
            svg = block("assigned-session SVG gate")
            if mutation:
                svg = svg.replace('LATEST_J="$EXPECTED_JOURNAL"',
                    'LATEST_J=$(ls -t JOURNAL/session-*.md | head -1)')
            missing_gate = SOURCE.split("SVG_MISSING_BLOCK=0", 1)[1].split(
                "# ── Integrity-regression guard", 1)[0]
            harness = (
                "set -euo pipefail\nCURRENT_SID=929\n" +
                block("assigned-session journal") + svg +
                block("assigned-session stub selection") +
                block("assigned-session recap identity") +
                "\nSVG_MISSING_BLOCK=0\n" + missing_gate +
                '\nprintf "RESULT:%s|%s|%s|%s\\n" "$LATEST_J" "$LATEST_JOURNAL" '
                '"$SID" "$SVG_MISSING_BLOCK"\n')
            result = subprocess.run(["bash", "-c", harness], cwd=root,
                capture_output=True, text=True,
                env={k: v for k, v in os.environ.items() if not k.startswith("ALLOW_")})
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(sorted(p.name for p in journals.glob("*.md")),
                sorted(["session-929.md", newer]))
            return next(line.removeprefix("RESULT:") for line in result.stdout.splitlines()
                if line.startswith("RESULT:"))

    def test_newer_auxiliary_journal_does_not_change_session_artifacts(self):
        self.assertEqual(self.run_case("session-928-physics-stats-audit.md"),
            "JOURNAL/session-929.md|JOURNAL/session-929.md|929|0")

    def test_missing_current_svg_still_blocks_despite_other_artwork(self):
        self.assertEqual(self.run_case("session-928-physics-stats-audit.md", False, True),
            "JOURNAL/session-929.md|JOURNAL/session-929.md|929|1")

    def test_newer_future_session_does_not_change_recap_identity(self):
        self.assertEqual(self.run_case("session-930.md", True, True),
            "JOURNAL/session-929.md|JOURNAL/session-929.md|929|0")

    def test_old_mtime_selector_triggers_the_regression(self):
        self.assertTrue(self.run_case("session-928-physics-stats-audit.md",
            mutation=True).endswith("|1"))


if __name__ == "__main__":
    unittest.main()
