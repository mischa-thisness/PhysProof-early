#!/usr/bin/env python3
"""Apply the review patch only to a temporary fixture and reproduce lock failure."""
import fcntl
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

BASE = "997b0f9474a35740f668f8aca18fc7b0122f742c"
EVIDENCE = Path(__file__).resolve().parent
ROOT = EVIDENCE.parents[2]
PATHS = ["scripts/start-daemons.sh", "tests/test-session-daemons.py",
         "scripts/_daemon_identity.py", "scripts/daemon-supervisor.py", "scripts/emit-sysmetrics.py"]


def run(command, cwd, **kwargs):
    result = subprocess.run(command, cwd=cwd, text=True, capture_output=True, **kwargs)
    print("$", "bash -c <extracted launcher functions> fixture <temporary source>"
          if command[:2] == ["bash", "-c"] else " ".join(str(x) for x in command))
    print(result.stdout, end="")
    print(result.stderr, end="")
    print("exit:", result.returncode)
    return result


def main():
    with tempfile.TemporaryDirectory(prefix="physproof-daemon-fixture-") as name:
        fixture = Path(name)
        for path in PATHS:
            destination = fixture / path
            destination.parent.mkdir(parents=True, exist_ok=True)
            destination.write_bytes(subprocess.check_output(["git", "show", f"{BASE}:{path}"], cwd=ROOT))
        baseline = run([sys.executable, str(EVIDENCE / "daemon-followup-fixtures.py")], fixture,
                       env=dict(os.environ, PHYSPROOF_DAEMON_FIXTURE_ROOT=str(fixture)), timeout=20)
        if baseline.returncode == 0:
            raise RuntimeError("regressions unexpectedly passed on baseline")
        for args in (["git", "apply", "--check", str(EVIDENCE / "daemon-followup.patch")],
                     ["git", "apply", str(EVIDENCE / "daemon-followup.patch")],
                     ["bash", "-n", "scripts/start-daemons.sh"],
                     [sys.executable, "tests/test-session-daemons.py"]):
            result = run(args, fixture, timeout=20)
            if result.returncode:
                raise RuntimeError("candidate validation failed")
        # Actual copied producer, actual singleton lock. No credentials are
        # copied; the held flock prevents its collection/emission loop entirely.
        source = (fixture / "scripts/start-daemons.sh").read_text()
        functions = source[source.index("pid_matches() {"):source.index("interval_for()")]
        functions += source[source.index("start_sysmetrics() {"):source.index("start_inverter() {")]
        command = ('set -uo pipefail; PROJECT_DIR="$1"; SCRIPT_DIR="$1/scripts";\n' + functions +
                   '\nupdate_registry() { echo "$2" > "$PROJECT_DIR/registered.pid"; }\nstart_sysmetrics')
        with (fixture / ".sysmetrics.lock").open("w") as held:
            fcntl.flock(held, fcntl.LOCK_EX | fcntl.LOCK_NB)
            started = time.monotonic()
            result = run(["bash", "-c", command, "fixture", str(fixture)], fixture, timeout=20,
                         env=dict(os.environ, LAKE_NO_EMIT="1"))
            elapsed = time.monotonic() - started
        print(f"actual producer held-lock elapsed: {elapsed:.3f}s")
        assert result.returncode != 0, "held-lock producer was reported ready"
        assert "exited before readiness" in result.stderr
        assert not (fixture / "registered.pid").exists(), "false registry receipt"
        assert not (fixture / ".sysmetrics.pid").exists(), "premature PID receipt"
        print("Actual producer lock timeout rejected without PID/registry publication.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
