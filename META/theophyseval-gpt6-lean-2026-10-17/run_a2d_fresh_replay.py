#!/usr/bin/env python3
"""Bounded, one-thread replay of the frozen TheoPhysEval module.

Run from the worker checkout root after taking its input snapshot. This does
not build or alter Lean inputs. Process observations never read command args.
"""
from __future__ import annotations

import datetime
import json
import os
from pathlib import Path
import resource
import subprocess
import time


OUT = Path("META/theophyseval-gpt6-lean-2026-10-17")


def now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat()


def lean_process_metadata() -> list[dict[str, str]]:
    output = subprocess.check_output(
        ["ps", "-eo", "pid=,ppid=,comm=,etimes=,rss="], text=True
    )
    result = []
    for line in output.splitlines():
        parts = line.split()
        if len(parts) == 5 and parts[2] in {"lean", "leanchecker", "lake"}:
            result.append(dict(zip(
                ["pid", "ppid", "executable_name", "elapsed_seconds", "rss_kib"], parts
            )))
    return result


def main() -> int:
    run_path = OUT / "a2d-fresh-kernel-replay-run.json"
    if run_path.exists():
        raise RuntimeError("Existing run record must not be overwritten")
    observations = []
    deadline = time.monotonic() + 300
    while True:
        others = lean_process_metadata()
        observations.append({"observed_utc": now(), "process_metadata": others})
        (OUT / "a2d-replay-launch-wait.json").write_text(
            json.dumps(observations, indent=2) + "\n"
        )
        if not others:
            break
        if time.monotonic() >= deadline:
            print("Replay deferred: other Lean processes remain after bounded wait.")
            return 75
        time.sleep(10)
    command = [
        "flock", "-n", ".lake-build.lock", "flock", "-n", ".envcheck.lock",
        "timeout", "-k", "30", "900", "lake", "env", "leanchecker",
        "--fresh", "--verbose", "PhysProof.Validation.TheoPhysEvalGPT6Test",
    ]
    record = {
        "command": command,
        "environment": {"LAKE_NO_EMIT": "1", "LEAN_NUM_THREADS": "1"},
        "started_utc": now(),
        "source_commit": subprocess.check_output(
            ["git", "rev-parse", "HEAD"], text=True
        ).strip(),
        "other_Lean_process_metadata_observed_at_start": others,
        "process_metadata_policy": "PID, PPID, executable name, elapsed seconds and RSS only; no command arguments.",
    }
    run_path.write_text(json.dumps(record, indent=2) + "\n")
    env = os.environ.copy()
    env.update(record["environment"])
    started = time.monotonic()
    with (OUT / "a2d-fresh-kernel-replay.log").open("w") as log:
        result = subprocess.run(command, env=env, stdout=log, stderr=subprocess.STDOUT)
    usage = resource.getrusage(resource.RUSAGE_CHILDREN)
    record.update(
        finished_utc=now(), elapsed_seconds=time.monotonic() - started,
        exit_code=result.returncode, children_max_rss_kib=usage.ru_maxrss,
        children_user_seconds=usage.ru_utime, children_system_seconds=usage.ru_stime,
        resource_measurement="Python resource.getrusage(RUSAGE_CHILDREN); high-water max across exited child process tree, not sum of simultaneous resident sets.",
    )
    run_path.write_text(json.dumps(record, indent=2) + "\n")
    print(json.dumps(record, indent=2))
    print((OUT / "a2d-fresh-kernel-replay.log").read_text())
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
