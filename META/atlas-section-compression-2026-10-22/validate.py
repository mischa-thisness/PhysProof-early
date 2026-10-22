#!/usr/bin/env python3
"""Run strict producer against completed, kernel-enforced read-only release inputs.

Only this task's META directory is writable inside the subprocess sandbox.
No canonical reports, sources, build products, or deployment files can change.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import subprocess
import time

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("release", type=Path)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    release = args.release.resolve()
    mode = "self-test" if args.self_test else "strict-producer"
    output = HERE / "scratch" / mode
    env = dict(os.environ)
    env.pop("PHYSPROOF_SESSION_ID", None)
    env.update(PHYSPROOF_AGENT="Codex Atlas section compression worker",
               PHYSPROOF_INVESTIGATION_ID="atlas-section-compression-2026-10-22",
               LAKE_NO_EMIT="1", PYTHONDONTWRITEBYTECODE="1", PHYSPROOF_ROOT=str(release))
    cmd = ["bwrap", "--ro-bind", "/", "/", "--bind", str(HERE), str(HERE),
           "--dev", "/dev", "--proc", "/proc", "python3",
           str(ROOT / "scripts/build-proof-atlas.py"), "--force", "--out", str(output)]
    cmd.append("--self-test" if args.self_test else "--summary")
    source_paths = [ROOT / "scripts/build-proof-atlas.py",
                    ROOT / "scripts/tests/test_atlas_compression.py"]
    sources = {str(p.relative_to(ROOT)): digest(p) for p in source_paths}
    start = time.time()
    with (HERE / (mode + ".log")).open("w") as log:
        result = subprocess.run(cmd, cwd=release, env=env, stdout=log, stderr=subprocess.STDOUT)
    receipt = {"command": cmd, "release_input_root": str(release),
               "read_only_input_mount": True, "output": str(output),
               "exit_code": result.returncode, "elapsed_seconds": time.time() - start,
               "source_hashes": sources,
               "changed_sources": [str(p) for p in source_paths
                                   if sources[str(p.relative_to(ROOT))] != digest(p)],
               "log_sha256": digest(HERE / (mode + ".log"))}
    (HERE / (mode + ".json")).write_text(json.dumps(receipt, indent=2) + "\n")
    print(json.dumps(receipt, indent=2))
    return result.returncode


if __name__ == "__main__":
    raise SystemExit(main())
