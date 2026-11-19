#!/usr/bin/env python3
"""Controls for the /tmp marker handling in tests/test-emit-stderr-robustness.py.

1. base-defect: reproduces the reviewer's finding on the test at the base
   revision. The base wrapper string and the base cleanup rule (a marker
   whose mtime is not older than the run's start minus one second is the
   run's, and is unlinked) are read from `git show BASE:<test>`, not retyped.
   The wrapper is held at a gate while a stand-in stale marker (mtime one day
   old, this script's own bytes) is created for its PID with O_EXCL; then the
   gate opens and the base rule runs. Expected: with the planting wrapper the
   stand-in is deleted; with a wrapper that does not touch it, the base rule
   keeps it (so the defect needs a touch: the planted marker, or the
   tmp_marker_restored mutant).

2. retry: exercises Run's fresh-PID loop, which a real collision with one of
   the stale markers in /tmp would trigger but an ordinary run never does.
   The module's PID_CHECK is prefixed with a check that reports the first PID
   as taken (a sandbox counter, no /tmp file; the real check still runs on
   the second PID): the case must still pass `check` with exactly one
   skipped PID. A PID_CHECK that always reports taken must
   raise RuntimeError after PID_ATTEMPTS tries.

A PID that already has a real marker is never used: that process is killed at
the gate and another is started. Every stand-in is removed afterwards if it
still holds this script's bytes.

Usage (from the repository root):
    python3 META/claude-tooling-review-minors-2026-11-19/emit-marker-control.py --base 2bba46ffd
Exit 0 when every control behaves as expected.
"""

from __future__ import annotations

import argparse
import importlib.util
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time

REPO = Path(__file__).resolve().parents[2]
TEST = REPO / "tests" / "test-emit-stderr-robustness.py"
MARKER = "/tmp/physproof-emit-offline-warned.{pid}"
ATTEMPTS = 20


def load_test_module():
    spec = importlib.util.spec_from_file_location("emit_stderr_test", TEST)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def base_pieces(base: str):
    src = subprocess.run(["git", "show", f"{base}:tests/test-emit-stderr-robustness.py"],
                         cwd=REPO, capture_output=True, text=True, check=True).stdout
    m = re.search(r"argv = \['bash', '-c', '([^']*)',", src)
    if not m:
        raise SystemExit("base wrapper string not found")
    rule = "if marker.stat().st_mtime >= start - 1.0:"
    if src.count(rule) != 1:
        raise SystemExit("base cleanup rule not found exactly once")
    return m.group(1), rule


def fingerprint(path: Path):
    try:
        st = os.lstat(path)
    except FileNotFoundError:
        return None
    return [st.st_ino, st.st_size, st.st_mtime_ns]


def gated(wrapper: str, apply_rule):
    """Run `wrapper` on a PID holding a stand-in stale marker; apply_rule(marker, start)."""
    with tempfile.TemporaryDirectory(prefix="emit-marker-control-") as tmp:
        script = Path(tmp) / "stand-in-emit.sh"
        script.write_text("exit 0\n", encoding="utf-8")
        env = dict(os.environ, EMIT_TEST_PID_TAKEN=str(Path(tmp) / "pid-taken"))
        for _ in range(ATTEMPTS):
            start = time.time()
            proc = subprocess.Popen(["bash", "-c", "read -r _ || exit 3; " + wrapper, str(script)],
                                    env=env, stdin=subprocess.PIPE,
                                    stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            marker = Path(MARKER.format(pid=proc.pid))
            own = f"emit-marker-control stand-in, pid {os.getpid()}/{proc.pid}\n".encode()
            try:
                fd = os.open(marker, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
            except FileExistsError:
                proc.kill()
                proc.communicate()
                continue
            try:
                with os.fdopen(fd, "wb") as f:
                    f.write(own)
                day_ago = time.time_ns() - 86_400 * 10**9
                os.utime(marker, ns=(day_ago, day_ago))
                before = fingerprint(marker)
                proc.communicate(b"\n", timeout=30)
                touched = fingerprint(marker)
                removed = apply_rule(marker, start)
                return {"pid": proc.pid, "returncode": proc.returncode, "before": before,
                        "after_run": touched, "removed_by_cleanup": removed,
                        "exists_after_cleanup": marker.exists()}
            finally:
                try:
                    if marker.read_bytes() == own:
                        marker.unlink()
                except FileNotFoundError:
                    pass
        raise SystemExit("no PID without a marker in /tmp")


def base_rule(marker: Path, start: float) -> bool:
    # Verbatim logic of the base cleanup (checked present in base by base_pieces).
    try:
        if marker.stat().st_mtime >= start - 1.0:
            marker.unlink()
            return True
    except FileNotFoundError:
        pass
    return False


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--base", required=True)
    args = ap.parse_args()
    results, ok = [], True

    base_wrapper, _rule = base_pieces(args.base)
    r = gated(base_wrapper, base_rule)
    good = r["returncode"] == 0 and r["removed_by_cleanup"] and not r["exists_after_cleanup"]
    results.append({"control": "base-defect: base planting wrapper + base cleanup rule",
                    "base_wrapper": base_wrapper, "expected": "stand-in deleted",
                    "observed": r, "as_expected": good})
    ok &= good

    r = gated('exec bash "$0" "$@"', base_rule)
    good = r["returncode"] == 0 and not r["removed_by_cleanup"] and r["exists_after_cleanup"]
    results.append({"control": "base rule, wrapper that does not touch the marker",
                    "expected": "stand-in kept", "observed": r, "as_expected": good})
    ok &= good

    mod = load_test_module()
    real_check = mod.PID_CHECK
    try:
        mod.PID_CHECK = ('if [ ! -e "$EMIT_TEST_PID_TAKEN.seen" ]; then : > "$EMIT_TEST_PID_TAKEN.seen"; '
                         ': > "$EMIT_TEST_PID_TAKEN"; exit 0; fi; ' + real_check)
        src = mod.EMIT.read_text(encoding="utf-8")
        for case in ("offline_unset_both", "stale_marker_ignored", "quiet_online"):
            a, opts, exp = mod.CASES[case]()
            run = mod.Run(src, a, **opts)
            fails = mod.check(run, args=a, **exp)
            good = fails == [] and len(run.skipped_pids) == 1 and run.skipped_pids[0] != run.pid
            results.append({"control": f"retry: first PID reported taken, case {case}",
                            "expected": "check passes, one PID skipped",
                            "observed": {"fails": fails, "skipped_pids": run.skipped_pids,
                                         "pid": run.pid}, "as_expected": good})
            ok &= good
        mod.PID_CHECK = ': > "$EMIT_TEST_PID_TAKEN"; exit 0; '
        a, opts, exp = mod.CASES["offline_unset_both"]()
        try:
            mod.Run(src, a, **opts)
            observed, good = "no exception", False
        except RuntimeError as exc:
            observed = str(exc)[:160]
            good = str(mod.PID_ATTEMPTS) in observed
        results.append({"control": "retry: every PID reported taken",
                        "expected": "RuntimeError after PID_ATTEMPTS tries",
                        "observed": observed, "as_expected": good})
        ok &= good
    finally:
        mod.PID_CHECK = real_check

    print(json.dumps(results, indent=2))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
