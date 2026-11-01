#!/usr/bin/env python3
"""The pre-commit secret scan must have rules, and must not print what it finds.

Until 2026-10-11 `.gitleaks.toml` held only an allowlist. Gitleaks then
replaces its built-in rules with the file's rules, which were none, so
`gitleaks protect --staged` passed everything, including the plaintext API key
in the Codex app's untracked `.codex/config.toml`. These tests stage files in
a throwaway repository with the shipped config and run the scan the way
.githooks/pre-commit does. Every secret here is generated on the spot; nothing
reads a real one.
"""
from pathlib import Path
import re
import secrets
import shutil
import string
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
GITLEAKS = shutil.which("gitleaks")
HOOK = (ROOT / ".githooks/pre-commit").read_text()
# A workflow key of the shape that appears in META/ records. Assembled here
# so this file's own literal does not trip the scan it tests.
WORKFLOW_KEY = "m3_bayes" + "_mixture"
PUBLIC_ANALYTICS_TOKEN = "1bdcf9e4c8474019" + "a89b508e0f635c6d"


def hook_scan_command():
    """The gitleaks command line exactly as .githooks/pre-commit runs it."""
    match = re.search(r"gitleaks protect[^\n;|&]*", HOOK)
    assert match, ".githooks/pre-commit no longer runs gitleaks protect"
    return match.group(0).strip()


@unittest.skipUnless(GITLEAKS, "gitleaks is not installed")
class GitleaksConfigTests(unittest.TestCase):
    def protect(self, files, config=ROOT / ".gitleaks.toml", output=False):
        """Stage FILES (path -> text) in a new repo and run the hook's scan.

        Returns the exit code, or (exit code, combined output) with output=True.
        """
        with tempfile.TemporaryDirectory(prefix="physproof-gitleaks-") as tmp:
            repo = Path(tmp)
            subprocess.run(["git", "init", "-q", str(repo)], check=True)
            shutil.copy(config, repo / ".gitleaks.toml")
            for rel, text in files.items():
                path = repo / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text)
                subprocess.run(["git", "-C", str(repo), "add", "-f", rel], check=True)
            result = subprocess.run(["bash", "-c", hook_scan_command() + " --no-banner"],
                                    cwd=repo, capture_output=True, text=True, timeout=60)
            if output:
                return result.returncode, result.stdout + result.stderr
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
        """The generic rule's false positives in 1,500 commits: hashes and ids in META/."""
        sha256, sha1 = secrets.token_hex(32), secrets.token_hex(20)
        receipt = (f'{{"evidence_key": "{sha256}",\n'
                   f' "journal-push-perkey-refactor-spec.md": "{sha256}",\n'
                   f' "scripts/session_helpers.py": "{sha1}",\n'
                   f' "key": "{WORKFLOW_KEY}"}}\n')
        self.assertEqual(self.protect({"META/run/receipt.json": receipt}), 0)
        self.assertEqual(self.protect({".validation-axiom-evidence.json":
                                       f'{{"evidence_key": "{sha256}"}}\n'}), 0)
        self.assertEqual(self.protect({"META/run/NOTES.md":
                                       "measured by the library's own API:\n"
                                       "  `chain2_causalVolume : causalVolume 0 1 = 2`\n"}), 0)
        self.assertEqual(self.protect({"META/run/source-commit.log":
                                       f"source_commit={sha1}\nsource_sha256={sha256}\n"}), 0)
        self.assertEqual(self.protect({"META/run/receipt.min.json":
                                       f'{{"evidence_key":"{sha256}","source_commit":"{sha1}",'
                                       f'"scripts/api-key.py":"{sha256}"}}\n'}), 0)
        self.assertEqual(self.protect({"dashboard/analytics.toml":
                                       f'token = "{PUBLIC_ANALYTICS_TOKEN}"\n'}), 0)

    def test_hex_shaped_secrets_are_refused(self):
        """Explicit credential fields fail even below the generic entropy floor."""
        # Keep the random case and add deterministic coverage of the inherited
        # generic rule's <3.5-bit blind spot. Assemble fixtures so the tests'
        # own source does not contain a literal credential; labels expose none.
        keys = {
            "random-64": secrets.token_hex(32),
            "balanced-64": "".join(format(i, "x") for i in range(16)) * 4,
            "low-entropy-64": "".join(format(i, "x") for i in range(8)) * 8,
            "low-entropy-40": "".join(format(i, "x") for i in range(8)) * 5,
            "low-entropy-32": "".join(format(i, "x") for i in range(8)) * 4,
            "public-prefix-64": PUBLIC_ANALYTICS_TOKEN + secrets.token_hex(16),
        }
        for label, key in keys.items():
            cases = {
                "config/settings.toml": f'api_key = "{key}"\n',
                "scripts/sync.sh": f"export PHYSPROOF_SYNC_KEY={key}\n",
                "scripts/curl.sh": f"curl -H 'X-Sync-Key: {key}' https://example.invalid\n",
                "META/run/source-commit.log": f"PHYSPROOF_SYNC_KEY={key}\n",
                "META/run/receipt.min.json":
                    f'{{"evidence_key": "{secrets.token_hex(32)}", "sync_key": "{key}"}}\n',
            }
            for rel, text in cases.items():
                with self.subTest(profile=label, path=rel):
                    self.assertEqual(self.protect({rel: text}), 1)

    def test_format_specific_rules_still_scan_research_records(self):
        self.assertEqual(self.protect({"META/run/transcript.md": f'token = "{self.fake_token()}"\n'}), 1)

    def test_hook_does_not_print_the_secret(self):
        """A refused commit's output is often saved (META/*/source-commit.log)."""
        token = self.fake_token()
        rc, out = self.protect({"notes.toml": f'token = "{token}"\n'}, output=True)
        self.assertEqual(rc, 1)
        self.assertFalse(token in out, "scan output exposed the fixture token")
        self.assertFalse(token[4:] in out, "scan output exposed the fixture token body")

    def public_fingerprint_fixture(self):
        digest = "d2e0bf78c1ccc09d" + "421ab6543b772f2a" + "a3f2f61687e25898" + "03885009f880ba46"
        name = "PhysProof/Foundations/QuantumDarwinism/FiniteQuantumProjective" + "Discord.lean"
        line = '      "' + name + '": "' + digest + '",\n'
        prefix = "META/honesty-evidence-2026-10-31/"
        paths = [prefix + item for item in (
            "declarations/selected-attempt-1/report.json",
            "declarations/full-production-attempt-1/report.json",
            "portfolio-18-audit/report.json")]
        return paths, line

    def test_exact_historical_source_fingerprints_are_allowed(self):
        paths, line = self.public_fingerprint_fixture()
        self.assertEqual(self.protect(dict.fromkeys(paths, line)), 0)

    def test_source_fingerprint_exception_is_path_and_content_bound(self):
        paths, line = self.public_fingerprint_fixture()
        self.assertEqual(self.protect({"META/other/report.json": line}), 1)
        self.assertEqual(self.protect({paths[0]: line.replace("d2e0bf78", "d3e0bf78")}), 1)
        self.assertEqual(self.protect({paths[0]: line.rstrip("\n") + " \n"}), 1)

    def test_real_credentials_still_fail_at_exception_paths(self):
        paths, _ = self.public_fingerprint_fixture()
        self.assertEqual(self.protect({paths[0]: 'token = "' + self.fake_token() + '"\n'}), 1)
        self.assertEqual(self.protect({paths[0]: 'sync_key = "' + secrets.token_hex(32) + '"\n'}), 1)

    def test_allowlist_only_config_was_blind(self):
        """Control: the pre-2026-10-11 config (allowlist only) passed a token."""
        with tempfile.TemporaryDirectory(prefix="physproof-gitleaks-old-") as tmp:
            old = Path(tmp) / "old.toml"
            old.write_text("[allowlist]\n  regexes = ['''1bdcf9e4c8474019a89b508e0f635c6d''']\n")
            self.assertEqual(self.protect({"notes.toml": f'token = "{self.fake_token()}"\n'},
                                          config=old), 0)


if __name__ == "__main__":
    unittest.main()
