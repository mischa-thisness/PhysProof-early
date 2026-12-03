#!/usr/bin/env python3
"""The dashboard deploy asks the ordering guard before it uploads the Worker.

push-dashboard.sh's ordering guard (s920 P2) refuses to publish HEAD over a
live revision that is not HEAD or an ancestor of it. deploy-dashboard.sh used
to reach that guard only through the data sync, after it had already uploaded
the Worker, so a stale checkout replaced the live code before its data push
was refused (2026-10-11: a deploy from the stale main checkout would have
removed /math-2-0). Since c7120abe8 the Atlas KV writes came before the second
check, so a refusal there left the newer live Worker serving this checkout's
Atlas while saying nothing was uploaded (audit 2026-10-31); the guard now runs
again before the first KV write. These tests run the real push-dashboard.sh in
DASHBOARD_ORDER_CHECK_ONLY mode inside a throwaway repository, with curl
replaced by a stub that serves /api/history, and check where deploy-dashboard
calls it. No network, credentials or deploy are involved.
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
PUSH = ROOT / "scripts/push-dashboard.sh"
DEPLOY = ROOT / "scripts/deploy-dashboard.sh"

CURL_STUB = """#!/bin/bash
# Serves FAKE_HISTORY for GET /api/history with FAKE_HTTP_CODE, the way
# push-dashboard.sh calls curl (-w '\\n%{http_code}').
printf '%s\\n%s' "${FAKE_HISTORY:-[]}" "${FAKE_HTTP_CODE:-200}"
"""


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args], check=True,
                          capture_output=True, text=True).stdout.strip()


class OrderCheckOnly(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="physproof-order-check-")
        root = Path(self.tmp.name)
        self.repo = root / "repo"
        self.bin = root / "bin"
        self.bin.mkdir()
        (self.bin / "curl").write_text(CURL_STUB)
        (self.bin / "curl").chmod(0o755)
        subprocess.run(["git", "init", "-q", "-b", "main", str(self.repo)], check=True)
        git(self.repo, "config", "user.email", "test@example.invalid")
        git(self.repo, "config", "user.name", "test")
        git(self.repo, "config", "commit.gpgsign", "false")
        (self.repo / "scripts").mkdir()
        shutil.copy(PUSH, self.repo / "scripts/push-dashboard.sh")
        shutil.copy(ROOT / "scripts/_dotenv.sh", self.repo / "scripts/_dotenv.sh")
        # .env names the dashboard but carries no sync key: the check needs none.
        (self.repo / ".env").write_text("PHYSPROOF_DASH_URL=https://dashboard.invalid\n")
        self.sha = {}
        for name in ("A", "B", "C"):
            (self.repo / "f").write_text(name)
            git(self.repo, "add", "f")
            git(self.repo, "commit", "-q", "-m", name)
            self.sha[name] = git(self.repo, "rev-parse", "HEAD")
        git(self.repo, "checkout", "-q", "-b", "side", self.sha["A"])
        (self.repo / "g").write_text("D")
        git(self.repo, "add", "g")
        git(self.repo, "commit", "-q", "-m", "D")
        self.sha["D"] = git(self.repo, "rev-parse", "HEAD")
        git(self.repo, "checkout", "-q", "main")

    def tearDown(self):
        self.tmp.cleanup()

    def check(self, live, head="C", code="200", **env):
        git(self.repo, "checkout", "-q", "--detach", self.sha[head])
        history = "[]" if live is None else (
            '[{"git_hash": "%s", "timestamp": "2026-10-11T16:00:00Z"}]' % live)
        full_env = {**os.environ,
                    "PATH": f"{self.bin}{os.pathsep}{os.environ['PATH']}",
                    "FAKE_HISTORY": history, "FAKE_HTTP_CODE": code,
                    "DASHBOARD_ORDER_CHECK_ONLY": "1", "REQUIRE_DASHBOARD_SYNC": "1",
                    "GIT_TERMINAL_PROMPT": "0", **env}
        for key in ("ALLOW_REVISION_REGRESS", "PHYSPROOF_SYNC_KEY", "PHYSPROOF_DASH_URL",
                    "DASHBOARD_PAYLOAD_OUT"):
            if key not in env:
                full_env.pop(key, None)
        result = subprocess.run(["bash", "scripts/push-dashboard.sh"], cwd=self.repo,
                                env=full_env, capture_output=True, text=True, timeout=60)
        self.assertFalse((self.repo / ".dashboard-publish.lock").exists(),
                         "the check-only mode must not take the publish lock")
        return result.returncode, result.stdout + result.stderr

    def test_live_is_head(self):
        rc, out = self.check(self.sha["C"][:9])
        self.assertEqual(rc, 0, out)

    def test_live_is_an_ancestor(self):
        rc, out = self.check(self.sha["A"][:9])
        self.assertEqual(rc, 0, out)

    def test_stale_checkout_is_refused(self):
        rc, out = self.check(self.sha["C"][:9], head="B")
        self.assertEqual(rc, 1, out)
        self.assertIn("roll it back", out)

    def test_diverged_live_is_refused(self):
        rc, out = self.check(self.sha["D"][:9])
        self.assertEqual(rc, 1, out)
        self.assertIn("diverged", out)

    def test_unknown_live_commit_is_refused(self):
        rc, out = self.check("0123456789abcdef0123456789abcdef01234567")
        self.assertEqual(rc, 1, out)

    def test_empty_history_has_nothing_to_protect(self):
        rc, out = self.check(None)
        self.assertEqual(rc, 0, out)

    def test_unreadable_history_is_reported_apart_from_a_refusal(self):
        """3, not 1: a broken live Worker must not block the deploy that fixes it."""
        rc, out = self.check(self.sha["C"][:9], code="503")
        self.assertEqual(rc, 3, out)
        rc, out = self.check(self.sha["C"][:9], code="503", ALLOW_REVISION_REGRESS="1")
        self.assertEqual(rc, 0, out)

    def test_override_still_publishes_over_a_newer_live_revision(self):
        rc, out = self.check(self.sha["C"][:9], head="B", ALLOW_REVISION_REGRESS="1")
        self.assertEqual(rc, 0, out)

    def test_missing_dashboard_url_fails_when_sync_is_required(self):
        (self.repo / ".env").unlink()
        rc, out = self.check(self.sha["C"][:9])
        self.assertEqual(rc, 1, out)


class DeployCallsTheCheckBeforeUploading(unittest.TestCase):
    SOURCE = DEPLOY.read_text()

    def position(self, needle):
        index = self.SOURCE.find(needle)
        self.assertGreaterEqual(index, 0, f"{needle!r} not found in deploy-dashboard.sh")
        return index

    def test_call_sites_are_unconditional_statements(self):
        for label in ("before the build", "before the Atlas upload", "before the Worker upload"):
            with self.subTest(label=label):
                self.assertRegex(self.SOURCE, rf'(?m)^worker_ordering_check "{label}"(?: "[^"\n]*")?$')

    def test_autosync_never_inherits_check_only_mode(self):
        autosync = (ROOT / "scripts/dashboard-autosync.sh").read_text()
        self.assertIn("-u DASHBOARD_ORDER_CHECK_ONLY", autosync)

    def test_check_runs_before_the_store_refresh_and_before_the_upload(self):
        first_call = self.position('worker_ordering_check "before the build"')
        last_call = self.position('worker_ordering_check "before the Worker upload"')
        refresh = self.position('scripts/refresh-dashboard-metrics.sh"')
        upload = self.position("/workers/scripts/${WORKER_NAME}")
        self.assertLess(first_call, refresh)
        self.assertLess(last_call, upload)
        self.assertLess(self.SOURCE.rfind("worker_ordering_check", 0, upload), upload)

    def test_check_runs_after_the_slow_steps_and_before_the_first_kv_write(self):
        # Every KV write call site, the Atlas puts first. kv_put's own
        # forwarding call (kv_put_file "$1" ...) runs only when kv_put does.
        writes = [m.start() for m in re.finditer(r'(?m)^\s*kv_put(?:_file)? "(?!\$1")', self.SOURCE)]
        self.assertTrue(writes, "no kv_put call found")
        first_write = min(writes + [self.position("/workers/scripts/${WORKER_NAME}")])
        atlas_check = self.position('worker_ordering_check "before the Atlas upload"')
        self.assertEqual(self.SOURCE.rfind("\nworker_ordering_check ", 0, first_write) + 1, atlas_check,
                         "the last ordering check before the first KV write must be the Atlas one")
        self.assertLess(atlas_check, self.position("# BEGIN ATLAS V2 PUBLICATION GATE"))
        for slow in ('scripts/refresh-dashboard-metrics.sh"', "npm run build",
                     "npx wrangler dev", "credentials resolved via"):
            with self.subTest(after=slow):
                self.assertLess(self.position(slow), atlas_check)

    def test_a_refusal_before_the_atlas_upload_writes_nothing(self):
        start = self.SOURCE.index("# BEGIN WORKER ORDERING CHECK")
        end = self.SOURCE.index("# END WORKER ORDERING CHECK")
        upload = self.SOURCE[self.position('worker_ordering_check "before the Atlas upload"'):
                             self.position("# END ATLAS V2 PUBLICATION GATE")]
        with tempfile.TemporaryDirectory(prefix="physproof-order-atlas-") as tmp:
            project = Path(tmp)
            (project / "scripts").mkdir()
            (project / "scripts/push-dashboard.sh").write_text("exit \"$STUB_EXIT\"\n")
            atlas = project / ".proof-atlas"
            atlas.mkdir()
            (atlas / "manifest.json").write_text('{"hash": "0123456789ab"}')
            (atlas / "kv-manifest.txt").write_text(
                "atlas:bin:0123456789ab\tatlas.bin.gz\natlas:manifest:v2\tmanifest.json\n")
            script = ("set -euo pipefail\n" + self.SOURCE[start:end]
                      + 'KV_FAIL=0\nkv_put() { echo "PUT $1"; }\n' + upload + "\necho WORKER\n")
            for stub_exit, writes in (("1", []), ("0", ["PUT atlas:bin:0123456789ab", "PUT atlas:manifest:v2"])):
                result = subprocess.run(
                    ["bash", "-c", script],
                    env={**os.environ, "PROJECT_DIR": str(project), "ATLAS_DIR": str(atlas),
                         "DOMAIN": "dashboard.invalid", "STUB_EXIT": stub_exit},
                    capture_output=True, text=True, timeout=10)
                with self.subTest(stub_exit=stub_exit):
                    out = result.stdout + result.stderr
                    self.assertEqual([l for l in result.stdout.splitlines() if l.startswith("PUT ")], writes, out)
                    self.assertEqual(result.returncode, 1 if stub_exit == "1" else 0, out)
                    self.assertEqual("WORKER" in result.stdout, stub_exit == "0", out)
                    if stub_exit == "1":
                        self.assertIn("ABORT (before the Atlas upload)", out)
                        self.assertIn("Nothing was uploaded.", out)

    def test_a_refused_check_stops_the_deploy(self):
        start = self.SOURCE.index("# BEGIN WORKER ORDERING CHECK")
        end = self.SOURCE.index("# END WORKER ORDERING CHECK")
        block = self.SOURCE[start:end]
        with tempfile.TemporaryDirectory(prefix="physproof-order-gate-") as tmp:
            project = Path(tmp)
            (project / "scripts").mkdir()
            (project / "scripts/push-dashboard.sh").write_text("exit \"$STUB_EXIT\"\n")
            script = ("set -euo pipefail\n" + block
                      + '\nworker_ordering_check "test"\necho UPLOADED\n')
            for stub_exit, uploaded in (("1", False), ("0", True), ("3", True), ("2", False)):
                result = subprocess.run(
                    ["bash", "-c", script],
                    env={**os.environ, "PROJECT_DIR": str(project),
                         "DOMAIN": "dashboard.invalid", "STUB_EXIT": stub_exit},
                    capture_output=True, text=True, timeout=10)
                with self.subTest(stub_exit=stub_exit):
                    self.assertEqual("UPLOADED" in result.stdout, uploaded,
                                     result.stdout + result.stderr)
                    self.assertEqual(result.returncode, 0 if uploaded else 1)

    def test_a_refusal_after_an_upload_says_what_is_already_live(self):
        start = self.SOURCE.index("# BEGIN WORKER ORDERING CHECK")
        end = self.SOURCE.index("# END WORKER ORDERING CHECK")
        call = re.search(r'(?m)^worker_ordering_check "before the Worker upload" "([^"\n]+)"$', self.SOURCE)
        self.assertIsNotNone(call, "the check before the Worker upload must say the Atlas is already live")
        self.assertIn("Atlas", call.group(1))
        with tempfile.TemporaryDirectory(prefix="physproof-order-message-") as tmp:
            project = Path(tmp)
            (project / "scripts").mkdir()
            (project / "scripts/push-dashboard.sh").write_text("exit 1\n")
            result = subprocess.run(
                ["bash", "-c", "set -euo pipefail\n" + self.SOURCE[start:end] + call.group(0) + "\n"],
                env={**os.environ, "PROJECT_DIR": str(project), "DOMAIN": "dashboard.invalid",
                     "EXPECTED_ATLAS_HASH": "0123456789ab"},
                capture_output=True, text=True, timeout=10)
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn("ABORT (before the Worker upload)", result.stdout)
        self.assertIn("0123456789ab", result.stdout)
        self.assertNotIn("Nothing was uploaded.", result.stdout)


if __name__ == "__main__":
    unittest.main()
