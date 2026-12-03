#!/usr/bin/env python3
"""Regress journals disappearing from narrative inputs after format changes."""
import importlib.util
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "narrative", ROOT / "scripts/llm-narrative-synthesis.py")
NARRATIVE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(NARRATIVE)


class JournalProse(unittest.TestCase):
    def test_authored_accounts_and_publication_followup_survive(self):
        for session in (927, 928, 929):
            with self.subTest(session=session):
                body = (ROOT / f"JOURNAL/session-{session}.md").read_text()
                excerpt = NARRATIVE.trim_journal(body)
                self.assertIn(body.splitlines()[0], excerpt)
                self.assertIn("Author: Codex", excerpt)
                self.assertIn("followup", excerpt.lower())
                self.assertLessEqual(len(excerpt), 9000)
        self.assertIn("af4ff3335d0ac66bb66008b86dd20cb8d166d496", excerpt)

    def test_plain_prose_and_unfamiliar_headings(self):
        body = "A checked outcome.\n\n## New evidence\nAn explicit limitation."
        self.assertEqual(NARRATIVE.trim_journal(body), body)

    def test_fenced_code_cannot_consume_or_forge_prose(self):
        body = ("Opening.\n```lean\n## What we proved\nFAKE CLAIM\n```\n"
                "## Later evidence\nVerified publication.\n~~~~\nMORE CODE\n"
                "~~~\nSTILL CODE\n~~~~\nClosing.")
        excerpt = NARRATIVE.trim_journal(body)
        self.assertIn("Verified publication.", excerpt)
        self.assertIn("Closing.", excerpt)
        for omitted in ("FAKE CLAIM", "MORE CODE", "STILL CODE"):
            self.assertNotIn(omitted, excerpt)

    def test_bounded_excerpt_retains_later_correction(self):
        body = "Opening outcome.\n" + "Detail.\n" * 4000 + "Publication correction."
        excerpt = NARRATIVE.trim_journal(body, max_chars=300)
        self.assertTrue(excerpt.startswith("Opening outcome."))
        self.assertTrue(excerpt.endswith("Publication correction."))
        self.assertIn("Middle omitted", excerpt)
        self.assertLessEqual(len(excerpt), 300)


class SynthesisTrustBoundary(unittest.TestCase):
    """The synthesis call reads agent-written text; it must have no tools."""

    def test_argv_disables_tools_without_permission_bypass(self):
        argv = NARRATIVE._claude_argv("claude", "opus")
        self.assertNotIn("--dangerously-skip-permissions", argv)
        i = argv.index("--tools")
        self.assertEqual(argv[i + 1], "")
        self.assertIn("--max-turns", argv)

    def test_env_drops_project_and_deploy_variables(self):
        base = {"PATH": "/usr/bin", "HOME": "/home/user",
                "PHYSPROOF_SYNC_KEY": "placeholder", "CF_API_TOKEN": "placeholder",
                "CLOUDFLARE_API_KEY": "placeholder", "CLAUDECODE": "1",
                "CLAUDE_CODE_ENTRYPOINT": "cli", "PROJECT_DIR": "/repo",
                "CLAUDE_CONFIG_DIR": "/home/user/.claude",
                "ANTHROPIC_API_KEY": "placeholder"}
        env = NARRATIVE._synthesis_env(base)
        for gone in ("PHYSPROOF_SYNC_KEY", "CF_API_TOKEN", "CLOUDFLARE_API_KEY",
                     "CLAUDECODE", "CLAUDE_CODE_ENTRYPOINT", "PROJECT_DIR"):
            self.assertNotIn(gone, env)
        for kept in ("PATH", "HOME", "CLAUDE_CONFIG_DIR", "ANTHROPIC_API_KEY"):
            self.assertIn(kept, env)



if __name__ == "__main__":
    unittest.main()
