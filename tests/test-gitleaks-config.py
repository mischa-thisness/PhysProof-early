#!/usr/bin/env python3
"""The pre-commit secret scan must have rules.

Until 2026-10-11 `.gitleaks.toml` held only an allowlist. Gitleaks then
replaces its built-in rules with the file's rules, which were none, so
`gitleaks protect --staged` passed everything, including the plaintext API key
in the Codex app's untracked `.codex/config.toml`. These tests stage files in
a throwaway repository with the shipped config and check what the hook's
command does with them. Nothing here reads a real secret.
"""
from pathlib import Path
import secrets
import shutil
import string
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
GITLEAKS = shutil.which("gitleaks")


@unittest.skipUnless(GITLEAKS, "gitleaks is not installed")
class GitleaksConfigTests(unittest.TestCase):
    def protect(self, files, config=ROOT / ".gitleaks.toml"):
        """Stage FILES (path -> text) in a new repo; return protect's exit code."""
        with tempfile.TemporaryDirectory(prefix="physproof-gitleaks-") as tmp:
            repo = Path(tmp)
            subprocess.run(["git", "init", "-q", str(repo)], check=True)
            shutil.copy(config, repo / ".gitleaks.toml")
            for rel, text in files.items():
                path = repo / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text)
                subprocess.run(["git", "-C", str(repo), "add", "-f", rel], check=True)
            result = subprocess.run(
                [GITLEAKS, "protect", "--staged", "--redact", "--no-banner"],
                cwd=repo, capture_output=True, text=True, timeout=60)
            return result.returncode

    def fake_token(self):
        alphabet = string.ascii_letters + string.digits
        return "ghp_" + "".join(secrets.choice(alphabet) for _ in range(36))

    def test_builtin_rules_are_active(self):
        self.assertEqual(self.protect({"notes.toml": f'token = "{self.fake_token()}"\n'}), 1)

    def test_codex_private_config_is_refused_whatever_it_holds(self):
        self.assertEqual(self.protect({".codex/config.toml": 'model = "example"\n'}), 1)
        self.assertEqual(self.protect({".codex/auth.json": "{}\n"}), 1)

    def test_codex_tracked_hooks_still_commit(self):
        self.assertEqual(self.protect({".codex/hooks.json": '{"hooks": {}}\n'}), 0)

    def test_research_records_still_commit(self):
        """The false positives seen in 1,500 commits: hashes and key-like ids in META/."""
        digest = secrets.token_hex(32)
        receipt = (f'{{"evidence_key": "{digest}",\n'
                   f' "journal-push-perkey-refactor-spec.md": "{digest}",\n'
                   f' "key": "layer2-scope-review1",\n'
                   f' "commit": "{"cd" * 20}"}}\n')
        self.assertEqual(self.protect({"META/run/receipt.json": receipt}), 0)
        self.assertEqual(self.protect({".validation-axiom-evidence.json": receipt}), 0)

    def test_generic_rule_still_applies_outside_research_records(self):
        digest = secrets.token_hex(32)
        self.assertEqual(self.protect({"config/settings.toml": f'api_key = "{digest}"\n'}), 1)

    def test_format_specific_rules_still_scan_research_records(self):
        self.assertEqual(self.protect({"META/run/transcript.md": f'token = "{self.fake_token()}"\n'}), 1)

    def test_allowlist_only_config_was_blind(self):
        """Control: the pre-2026-10-11 config (allowlist only) passed a token."""
        with tempfile.TemporaryDirectory(prefix="physproof-gitleaks-old-") as tmp:
            old = Path(tmp) / "old.toml"
            old.write_text("[allowlist]\n  regexes = ['''1bdcf9e4c8474019a89b508e0f635c6d''']\n")
            self.assertEqual(self.protect({"notes.toml": f'token = "{self.fake_token()}"\n'},
                                          config=old), 0)


if __name__ == "__main__":
    unittest.main()
