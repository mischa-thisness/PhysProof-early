#!/usr/bin/env python3
"""Deploy identifiers come from one place; scripts carry no vault ids (SEC-21).

- deploy-dashboard.sh reads the account and KV namespace ids from
  dashboard/wrangler.toml (CF_ACCOUNT_ID / CF_KV_NAMESPACE_ID override) and
  no longer hard-codes them.
- No tracked script defaults a 1Password item id or an op:// reference.

Offline: runs the id lookup under bash against the tracked wrangler.toml.
Run: python3 tests/test-deploy-ids-from-wrangler.py
"""
import re
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEPLOY = ROOT / "scripts/deploy-dashboard.sh"
BASH = shutil.which("bash") or "/bin/bash"


def toml_value(key, text):
    m = re.search(r'^\s*%s\s*=\s*"([^"]*)"' % re.escape(key), text, re.M)
    return m.group(1) if m else ""


class DeployIds(unittest.TestCase):
    def lookup(self, project, **env):
        source = DEPLOY.read_text()
        start = source.index("wrangler_toml_value() {")
        end = source.index("\nfi\n", source.index("ACCOUNT_ID=", start)) + 4
        block = source[start:end]
        script = "set -euo pipefail\n" + block + 'printf "%s %s\\n" "$ACCOUNT_ID" "$KV_NAMESPACE_ID"\n'
        return subprocess.run([BASH, "-c", script], capture_output=True, text=True, timeout=30,
                              env={"PATH": subprocess.os.environ["PATH"], "PROJECT_DIR": project, **env})

    def test_ids_match_wrangler_toml(self):
        toml = (ROOT / "dashboard/wrangler.toml").read_text()
        out = self.lookup(ROOT.as_posix())
        self.assertEqual(out.returncode, 0, out.stdout + out.stderr)
        self.assertEqual(out.stdout.split(), [toml_value("account_id", toml), toml_value("id", toml)])

    def test_override_and_missing_config(self):
        a, k = "a" * 32, "b" * 32
        out = self.lookup(ROOT.as_posix(), CF_ACCOUNT_ID=a, CF_KV_NAMESPACE_ID=k)
        self.assertEqual(out.stdout.split(), [a, k])
        with tempfile.TemporaryDirectory() as tmp:
            out = self.lookup(Path(tmp).as_posix())
            self.assertEqual(out.returncode, 1, out.stdout)
            self.assertIn("ABORT", out.stdout)

    def test_no_hard_coded_ids_in_scripts(self):
        toml = (ROOT / "dashboard/wrangler.toml").read_text()
        ids = [toml_value("account_id", toml), toml_value("id", toml)]
        files = subprocess.run(["git", "ls-files", "--", "scripts"], cwd=ROOT, capture_output=True,
                               text=True, check=True).stdout.split()
        offenders = []
        for rel in files:
            path = ROOT / rel
            if not path.is_file():
                continue
            text = path.read_text(errors="replace")
            if any(i and i in text for i in ids):
                offenders.append(rel + ": Cloudflare id")
            if re.search(r"OP_CF_ITEM:-[a-z0-9]{20,}", text) or re.search(r"""['"]op://[^'"<]+['"]""", text):
                offenders.append(rel + ": 1Password item")
        self.assertEqual(offenders, [])


if __name__ == "__main__":
    unittest.main(verbosity=1)
