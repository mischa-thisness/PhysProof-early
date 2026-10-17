"""Copy a public synthetic fixture and write a local Harbor job; does not run it."""

import argparse
import json
import shutil
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", choices=["smoke", "shared", "separate", "deadline"])
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    root = Path(__file__).resolve().parent
    target = args.output.resolve()
    target.mkdir(parents=True, exist_ok=True)
    task = target / ("synthetic-" + args.mode)
    shutil.copytree(root / "fixtures" / args.mode, task)
    if args.mode == "smoke":
        agent = {
            "import_path": "local_codex_adapter:LocalPinnedCodex",
            "model_name": "openai/gpt-6-astra",
            "kwargs": {
                "version": "0.162.0-alpha.2",
                "reasoning_effort": "ultra",
                "web_search": "disabled",
            },
            "env": {"CODEX_AUTH_JSON_PATH": str(Path.home() / ".codex" / "auth.json")},
        }
    elif args.mode == "deadline":
        agent = {
            "import_path": "deadline_probe:DeadlineProbe",
            "kwargs": {"total_wall_timeout_sec": 0.25},
        }
    else:
        agent = {"import_path": "synthetic_probe:IsolationProbe"}
    config = {
        "job_name": "synthetic-" + args.mode,
        "jobs_dir": str(target / "jobs"),
        "n_attempts": 1,
        "n_concurrent_trials": 1,
        "quiet": True,
        "retry": {"max_retries": 0},
        "environment": {"type": "docker", "delete": True, "mounts": []},
        "agents": [agent],
        "tasks": [{"path": str(task)}],
    }
    if args.mode == "smoke":
        config["artifacts"] = ["/app/smoke.txt"]
    (target / "job.json").write_text(json.dumps(config, indent=2) + "\n")
    print(target / "job.json")


if __name__ == "__main__":
    main()
