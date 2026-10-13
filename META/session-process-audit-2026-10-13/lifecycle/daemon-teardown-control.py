"""Reject the reviewed old teardown implementation in disposable fixtures."""
import importlib.util
import io
from pathlib import Path
import subprocess
import unittest

ROOT = Path(__file__).resolve().parents[3]
BASE = "9d9369955f1a719f9567c08eaa758aaa9373d4b7"
spec = importlib.util.spec_from_file_location("lifecycle", ROOT / "scripts/tests/test-session-lifecycle.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
old = subprocess.check_output(["git", "show", BASE + ":scripts/_session-lib.sh"], cwd=ROOT, text=True)
setup = module.LifecycleTests.setUp


def old_setup(self):
    setup(self)
    (self.repo / "scripts/_session-lib.sh").write_text(old)


module.LifecycleTests.setUp = old_setup
names = [
    "test_refused_term_preserves_record_and_returns_failure",
    "test_refused_kill_and_survivor_are_not_success",
    "test_identity_change_during_wait_does_not_receive_kill",
    "test_replacement_pid_in_later_alias_is_not_signalled_or_deleted",
]
result = unittest.TextTestRunner(stream=io.StringIO()).run(
    unittest.TestSuite(module.LifecycleTests(name) for name in names))
assert not result.wasSuccessful() and not result.errors, "Old code must fail assertions, not harness setup"
print(f"Old-code control: {len(names)} tests; {len(result.failures)} assertion failures; "
      f"{len(result.errors)} harness errors (expected rejection)")

# Extract each revision's actual cleanup function and installed EXIT traps.
# The old second trap overwrites $? with rm's success before the callback.
module.LifecycleTests.setUp = setup
fixture = module.LifecycleTests()
fixture.setUp()
try:
    sources = {
        "old": subprocess.check_output(
            ["git", "show", BASE + ":scripts/end-session.sh"], cwd=ROOT, text=True),
        "fixed": (ROOT / "scripts/end-session.sh").read_text(),
    }
    for version, source in sources.items():
        start = source.index("# A failed closeout is a lifecycle diagnostic")
        block = source[start:source.index('\necho "+', start)]
        calls = fixture.repo / "calls"
        calls.unlink(missing_ok=True)
        run = subprocess.run(
            ["bash", "-c", 'set -euo pipefail\nMSG=fixture; CURRENT_SID=916\n'
             + block + '\nprintf "%s" "$TMPDIR_END" > cleanup-path\nexit 7'],
            cwd=fixture.repo, env=fixture.env, text=True, capture_output=True)
        emitted = "closeout incomplete (exit 7)" in fixture.calls()
        assert run.returncode == 7, (version, run)
        assert emitted == (version == "fixed"), (version, fixture.calls())
        assert not Path((fixture.repo / "cleanup-path").read_text()).exists()
        print(f"Actual EXIT-trap control ({version}): status 7 retained; "
              f"incomplete event {'present' if emitted else 'missing'}; temporary directory removed")
finally:
    fixture.doCleanups()
