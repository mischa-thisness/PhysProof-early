#!/usr/bin/env python3
"""A Layer 2 node checker that dies is a failed check, not the end of the deploy.

Post-deploy Layer 2 in scripts/deploy-dashboard.sh pipes the live page's
client JS through a node script. Until 2026-11-19 it ran

    JS_CHECK=$(node - "$JS_TMP_DIR" <<'LAYER2_NODE_JS' 2>&1 ... )

with no exit capture under `set -euo pipefail`. The Worker is already live at
that point, so a node that was missing (127), SIGKILLed (137, the OOM killer)
or that printed PASS and then exited nonzero ended the whole deploy on the
spot: Layer 3, the data sync and Layer 4 never ran, the Layer 2 temp files
stayed in /tmp, and the exit status was 127, 137 or 1 instead of the
documented 2 for "deployed but verification failed". Layer 3 already captures
Puppeteer's status with `|| PUPPETEER_EXIT=$?`; Layer 2 now does the same with
`|| JS_NODE_RC=$?`, and any nonzero status fails Layer 2 (LAYER2_OK=false,
PROD_OK=false), even after a PASS line, because the checker exits 0 on every
path it means to reach.

What runs here, all offline under `set -euo pipefail` as the deploy runs it:

* the Layer 2 block alone (cut between the same markers that
  tests/deploy-verdict.py and tests/test-infra-audit-fixes.py use), against a
  node that is absent from PATH (bash's own 127), a stub that SIGKILLs itself
  (137) and a stub that prints PASS and exits 1;
* the Layer 2 block through Layer 3 and the data sync up to the first line of
  Layer 4, then the final verdict, against a stub node whose Layer 3 smoke
  output passes, so Layer 2 is the only failing check: the run must reach
  Layer 4, run the sync and end with exit 2;
* controls: a stub that exits 0 with PASS (verified and live, exit 0), a stub
  that exits 0 with a FAIL line (the old failure path, unchanged), and a real
  node when one works on this host (DEPLOY_TEST_NODE, else `node` on PATH);
* two mutants: the block without the capture (it must abort with node's
  status, which is the pre-fix behaviour), and the block with the capture but
  without the status check (it must report PASS-then-exit-1 as a pass).

Layer 4 itself is not run: the test shows control reaches its first line with
PROD_OK=false, not that its probes pass. The temp paths in the cut blocks are
moved from /tmp into the test's sandbox (the replacement count is asserted),
so a mutant that aborts leaves nothing in the shared /tmp.
"""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
DEPLOY = ROOT / "scripts/deploy-dashboard.sh"
SOURCE = DEPLOY.read_text(encoding="utf-8")

CAPTURE = ") || JS_NODE_RC=$?"
RC_CHECK = 'if [ "$JS_NODE_RC" -ne 0 ]; then'
BASH = shutil.which("bash") or "/bin/bash"  # absolute: one test's PATH has no bash


def cut(start, end, include_end=True):
    """SOURCE from the first `start` to the first `end` after it."""
    i = SOURCE.index(start)
    j = SOURCE.index(end, i)
    return SOURCE[i:j + len(end) if include_end else j]


def sandboxed(block, expected):
    """Point the block's mktemp calls at $SANDBOX_TMP instead of /tmp."""
    n = block.count("mktemp /tmp/") + block.count("mktemp -d /tmp/")
    assert n == expected, f"expected {expected} mktemp calls under /tmp, found {n}"
    return (block.replace("mktemp -d /tmp/", 'mktemp -d "$SANDBOX_TMP"/')
                 .replace("mktemp /tmp/", 'mktemp "$SANDBOX_TMP"/'))


LAYER2_RAW = cut("LAYER2_OK=true", 'rm -f "$JS_TMP"')
THROUGH_SYNC_RAW = cut("LAYER2_OK=true", "# Layer 4: API route probes.", include_end=False)
LAYER2 = sandboxed(LAYER2_RAW, 2)
THROUGH_SYNC = sandboxed(THROUGH_SYNC_RAW, 3)
VERDICT = cut('DEPLOY_WARNINGS=""', "exit 2\nfi")

STATE = 'echo "STATE:LAYER2_OK=${LAYER2_OK}:PROD_OK=${PROD_OK}"\n'

# One stub for every node call between Layer 2 and Layer 4.
#   node - DIR           the Layer 2 checker: behaves per STUB_NODE_MODE
#   node -e "require..." Layer 3's puppeteer probe: available
#   node .../dashboard-smoke.js ...   Layer 3's smoke run: passes
STUB_NODE = r'''#!/bin/bash
if [ "${1:-}" = "-" ]; then
    cat > /dev/null
    case "${STUB_NODE_MODE:-pass}" in
        pass) printf 'PASS\t2400\t0\t1\n'; exit 0 ;;
        fail-line) printf 'FAIL:inline[0]:3:SyntaxError: Unexpected token\n'; exit 0 ;;
        exit127) echo "node: error while loading shared libraries: libstub.so" >&2; exit 127 ;;
        sigkill) echo "checking inline[0]"; kill -9 $$ ;;
        pass-then-1) printf 'PASS\t2400\t0\t1\n'; exit 1 ;;
    esac
    exit 99
fi
if [ "${1:-}" = "-e" ]; then exit 0; fi
case "${1:-}" in
    */dashboard-smoke.js)
        echo "  ✓ PASS: #app-shell exists and is visible (stub)"
        echo "  ✓ PASS: #header exists and is visible (stub)"
        echo "  ✓ PASS: #content exists and is visible (stub)"
        echo "All assertions passed."
        exit 0 ;;
esac
exit 98
'''

STUB_PUSH = '''#!/bin/bash
echo ran > "$SYNC_SENTINEL"
exit 0
'''

PAGE = "<html><script>" + "var a = 1;\n" * 200 + "</script></html>"
BROKEN_PAGE = "<html><script>" + "var a = 1;\n" * 200 + "function broken( { return ;\n</script></html>"


def working_node():
    """A node binary that runs on this host, or None."""
    for cand in (os.environ.get("DEPLOY_TEST_NODE"), shutil.which("node")):
        if not cand:
            continue
        try:
            ok = subprocess.run([cand, "-e", "process.exit(0)"], capture_output=True,
                                timeout=30).returncode == 0
        except (OSError, subprocess.TimeoutExpired):
            ok = False
        if ok:
            return cand
    return None


class Sandbox(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="deploy-layer2-node-"))
        self.addCleanup(shutil.rmtree, self.tmp, True)
        for d in ("bin", "tmp", "scripts", "tests"):
            (self.tmp / d).mkdir()
        (self.tmp / "tests/dashboard-smoke.js").write_text("// stub path; node is stubbed\n")
        self.stub("scripts/push-dashboard.sh", STUB_PUSH)

    def stub(self, rel, text):
        path = self.tmp / rel
        path.write_text(text, encoding="utf-8")
        path.chmod(0o755)

    def leftovers(self):
        return sorted(p.name for p in (self.tmp / "tmp").glob("deploy-*"))

    def run_block(self, block, mode="pass", path=None, page=PAGE):
        env = {
            "PATH": path or f"{self.tmp}/bin:/usr/bin:/bin",
            "TMPDIR": str(self.tmp / "tmp"),
            "SANDBOX_TMP": str(self.tmp / "tmp"),
            "SYNC_SENTINEL": str(self.tmp / "sync-ran"),
            "STUB_NODE_MODE": mode,
            "PAGE": page,
            "LANG": os.environ.get("LANG", "C.UTF-8"),
        }
        script = ("set -euo pipefail\n"
                  f"PROJECT_DIR='{self.tmp}'\nDOMAIN=example.test\nKV_FAIL=0\n"
                  'PROD_OK=true\nPROD_HTML="$PAGE"\n' + block)
        return subprocess.run([BASH, "-c", script], capture_output=True, text=True,
                              env=env, cwd=self.tmp, timeout=60)

    def layer2(self, mode="pass", path=None, block=LAYER2, page=PAGE):
        return self.run_block(block + "\n" + STATE + 'echo "AFTER:LAYER2"\n',
                              mode=mode, path=path, page=page)

    def through_verdict(self, mode, block=THROUGH_SYNC):
        return self.run_block(block + "\n" + STATE + 'echo "REACHED:LAYER4"\n' + VERDICT,
                              mode=mode)


class SourceShape(unittest.TestCase):
    def test_the_script_parses(self):
        r = subprocess.run(["bash", "-n", str(DEPLOY)], capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)

    def test_the_node_call_is_captured_once_and_checked(self):
        self.assertEqual(LAYER2_RAW.count("node - \"$JS_TMP_DIR\""), 1)
        self.assertEqual(LAYER2_RAW.count(CAPTURE), 1)
        self.assertEqual(LAYER2_RAW.count(RC_CHECK), 1)
        self.assertIn("JS_NODE_RC=0\n", LAYER2_RAW)


class NodeDiesInLayer2(Sandbox):
    """Each way node can die fails Layer 2 and lets the deploy go on."""

    def setUp(self):
        super().setUp()
        self.stub("bin/node", STUB_NODE)

    def assert_recorded(self, r, rc):
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn(f"❌ Layer 2 (JS syntax): node checker exited {rc} ", r.stdout)
        self.assertIn("STATE:LAYER2_OK=false:PROD_OK=false", r.stdout)
        self.assertIn("AFTER:LAYER2", r.stdout)
        self.assertNotIn("✅ Layer 2", r.stdout)
        self.assertEqual(self.leftovers(), [], "Layer 2 must remove its temp files")

    def test_node_missing_from_path_is_127_and_recorded(self):
        # A PATH with only what the block needs besides node, so bash itself
        # answers "node: command not found" with 127.
        only = self.tmp / "only"
        only.mkdir()
        for tool in ("python3", "mktemp", "rm", "tail", "sed", "cat"):
            found = shutil.which(tool, path="/usr/bin:/bin")
            self.assertIsNotNone(found, tool)
            (only / tool).symlink_to(found)
        r = self.layer2(path=str(only))
        self.assert_recorded(r, 127)
        # bash's own diagnostic, shown under the failure line
        self.assertIn("command not found", r.stdout)

    def test_sigkilled_node_is_137_and_recorded(self):
        r = self.layer2(mode="sigkill")
        self.assert_recorded(r, 137)
        self.assertIn("     node: checking inline[0]", r.stdout)

    def test_pass_then_exit_1_is_not_a_pass(self):
        r = self.layer2(mode="pass-then-1")
        self.assert_recorded(r, 1)

    def test_control_clean_pass_still_passes(self):
        r = self.layer2(mode="pass")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Layer 2 (JS syntax): 2400 bytes, no errors", r.stdout)
        self.assertIn("STATE:LAYER2_OK=true:PROD_OK=true", r.stdout)
        self.assertEqual(self.leftovers(), [])

    def test_control_fail_line_takes_the_old_failure_path(self):
        r = self.layer2(mode="fail-line")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("❌ Layer 2 (JS syntax): FAIL:inline[0]:3:SyntaxError", r.stdout)
        self.assertNotIn("node checker exited", r.stdout)
        self.assertIn("STATE:LAYER2_OK=false:PROD_OK=false", r.stdout)


class DeployContinuesToTheVerdict(Sandbox):
    """Layer 3 and the sync run, Layer 4 is reached, and the exit is 2."""

    def setUp(self):
        super().setUp()
        self.stub("bin/node", STUB_NODE)

    def test_each_node_death_reaches_layer4_and_exits_2(self):
        for mode, rc in (("exit127", 127), ("sigkill", 137), ("pass-then-1", 1)):
            with self.subTest(mode=mode):
                sentinel = self.tmp / "sync-ran"
                if sentinel.exists():
                    sentinel.unlink()
                r = self.through_verdict(mode)
                self.assertEqual(r.returncode, 2, r.stdout + r.stderr)
                self.assertIn(f"node checker exited {rc} ", r.stdout)
                self.assertIn("✅ Layer 3 (Puppeteer): 3 passed, 0 failed", r.stdout)
                self.assertTrue(sentinel.exists(), "the data sync must run")
                self.assertIn("REACHED:LAYER4", r.stdout)
                self.assertIn("STATE:LAYER2_OK=false:PROD_OK=false", r.stdout)
                self.assertIn("POST-DEPLOY VERIFICATION FAILED", r.stdout)
                self.assertNotIn("verified and live", r.stdout)
                self.assertEqual(self.leftovers(), [])

    def test_control_clean_run_is_verified_and_live(self):
        r = self.through_verdict("pass")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("✅ Layer 2 (JS syntax)", r.stdout)
        self.assertIn("✅ Layer 3 (Puppeteer)", r.stdout)
        self.assertTrue((self.tmp / "sync-ran").exists())
        self.assertIn("✅ Dashboard verified and live at https://example.test/", r.stdout)


class Mutants(Sandbox):
    """Each half of the fix is load-bearing."""

    def setUp(self):
        super().setUp()
        self.stub("bin/node", STUB_NODE)

    def test_without_the_capture_the_deploy_aborts_with_node_status(self):
        layer2 = LAYER2.replace(CAPTURE, ")", 1)
        through = THROUGH_SYNC.replace(CAPTURE, ")", 1)
        self.assertFalse(CAPTURE in layer2 or CAPTURE in through, "mutation did not apply")
        # The mutant is a working script: it parses and passes a clean node.
        self.assertEqual(subprocess.run(["bash", "-n", "-c", layer2]).returncode, 0)
        r = self.layer2(mode="pass", block=layer2)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("STATE:LAYER2_OK=true:PROD_OK=true", r.stdout)
        # And it is the pre-fix failure: node's status ends the run.
        for mode, rc in (("exit127", 127), ("sigkill", 137), ("pass-then-1", 1)):
            with self.subTest(mode=mode):
                r = self.layer2(mode=mode, block=layer2)
                self.assertEqual(r.returncode, rc, r.stdout + r.stderr)
                self.assertNotIn("AFTER:LAYER2", r.stdout)
                self.assertNotIn("STATE:", r.stdout)
        sentinel = self.tmp / "sync-ran"
        r = self.through_verdict("sigkill", block=through)
        self.assertEqual(r.returncode, 137, r.stdout + r.stderr)
        self.assertFalse(sentinel.exists(), "the mutant must never reach the sync")
        self.assertNotIn("REACHED:LAYER4", r.stdout)
        self.assertNotIn("Layer 3", r.stdout)

    def test_without_the_status_check_pass_then_exit_1_passes(self):
        layer2 = LAYER2.replace(RC_CHECK, "if false; then", 1)
        self.assertFalse(RC_CHECK in layer2, "mutation did not apply")
        r = self.layer2(mode="pass-then-1", block=layer2)
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertIn("✅ Layer 2 (JS syntax)", r.stdout)
        self.assertIn("STATE:LAYER2_OK=true:PROD_OK=true", r.stdout)


NODE = working_node()


@unittest.skipUnless(NODE, "no working node on this host (set DEPLOY_TEST_NODE to one)")
class RealNode(Sandbox):
    """The real checker still passes good JS and fails bad JS."""

    def setUp(self):
        super().setUp()
        (self.tmp / "bin/node").symlink_to(NODE)

    def test_valid_inline_js_passes(self):
        r = self.layer2(page=PAGE)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("✅ Layer 2 (JS syntax):", r.stdout)
        self.assertIn("STATE:LAYER2_OK=true:PROD_OK=true", r.stdout)
        self.assertEqual(self.leftovers(), [])

    def test_broken_inline_js_fails_by_its_own_verdict(self):
        r = self.layer2(page=BROKEN_PAGE)
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("❌ Layer 2 (JS syntax): FAIL:inline[0]:", r.stdout)
        self.assertNotIn("node checker exited", r.stdout)
        self.assertIn("STATE:LAYER2_OK=false:PROD_OK=false", r.stdout)


if __name__ == "__main__":
    unittest.main(verbosity=2)
