"""Prepare a two-step native Harbor separate-verifier log-watcher regression."""

import argparse
import json
from pathlib import Path

IMAGE = "python:3.13-slim@sha256:70729b46c69b4f1e97c4822c1af3df53a1476cf5ddc6c087c0c10bc3a5678c2f"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["unguarded", "guarded"])
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    root = args.output.resolve()
    root.mkdir(parents=True, exist_ok=False)
    task = root / "synthetic-watcher"
    environment = task / "environment"
    environment.mkdir(parents=True)
    (environment / "Dockerfile").write_text(
        f"FROM {IMAGE}\nWORKDIR /workspace\nRUN mkdir -p /workspace /output\n"
    )
    (task / "task.toml").write_text('''schema_version = "1.4"
multi_step_reward_strategy = "mean"
artifacts = [{source="/output", destination="output"}]
[metadata]
category="synthetic-watcher"
[agent]
timeout_sec=30
[verifier]
timeout_sec=30
environment_mode="separate"
[environment]
build_timeout_sec=120
cpus=1
memory_mb=512
storage_mb=1024
network_mode="no-network"
[[steps]]
name="stage1"
[[steps]]
name="stage2"
''')
    for stage, instruction in [("stage1", "FIRST"), ("stage2", "SECOND")]:
        step = task / "steps" / stage
        tests = step / "tests"
        tests.mkdir(parents=True)
        (step / "instruction.md").write_text(instruction + " synthetic watcher probe.\n")
        (tests / "Dockerfile").write_text(
            f"FROM {IMAGE}\nWORKDIR /workspace\nRUN mkdir -p /output\nCOPY . /tests\n"
        )
        (tests / "test.sh").write_text('''#!/bin/bash
set -eu
mkdir -p /logs/verifier
printf 'SYNTHETIC_ONLY_LOG_MARKER\n' > /logs/verifier/synthetic-log-marker
sleep 2
printf '1\n' > /logs/verifier/reward.txt
''')
    cls = "GuardedWatcherProbe" if args.mode == "guarded" else "WatcherProbe"
    config = {
        "job_name": "synthetic-watcher-" + args.mode,
        "jobs_dir": str(root / "jobs"), "n_attempts": 1,
        "n_concurrent_trials": 1, "quiet": True, "retry": {"max_retries": 0},
        "environment": {"type": "docker", "delete": True, "mounts": []},
        "agents": [{"import_path": "watcher_probe:" + cls}],
        "tasks": [{"path": str(task)}],
    }
    (root / "job.json").write_text(json.dumps(config, indent=2) + "\n")
    print(root / "job.json")


if __name__ == "__main__":
    main()
