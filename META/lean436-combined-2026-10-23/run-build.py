#!/usr/bin/env python3
"""Record an isolated local wrapper build; this is not clean-source certification."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import time

EVIDENCE = Path(__file__).resolve().parent
ROOT = EVIDENCE.parents[1]
name = sys.argv[1]
targets = json.loads((EVIDENCE / sys.argv[2]).read_text()) if len(sys.argv) > 2 else []


def fingerprint():
    paths = list((ROOT / "PhysProof").rglob("*.lean"))
    paths += [ROOT / p for p in ("PhysProof.lean", "lean-toolchain", "lakefile.toml",
                                "lake-manifest.json", "scripts/lake-build.sh")]
    return {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(paths)}


def head():
    return subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()


command = ["bash", "scripts/lake-build.sh", *targets]
env = os.environ | {"LAKE_NO_EMIT": "1", "LEAN_NUM_THREADS": "3",
                   "PHYSPROOF_AGENT": "Codex Lean 4.36 combined upgrade worker",
                   "PHYSPROOF_INVESTIGATION_ID": "lean436-combined-2026-10-23"}
env.pop("PHYSPROOF_SESSION_ID", None)
before, before_head, started = fingerprint(), head(), time.time()
with (EVIDENCE / (name + ".log")).open("w") as log:
    result = subprocess.run(command, cwd=ROOT, env=env, stdout=log, stderr=subprocess.STDOUT)
after, after_head = fingerprint(), head()
receipt = {"scope": "cached local wrapper build", "cwd": str(ROOT), "command": command,
           "head_before": before_head, "head_after": after_head,
           "source_sha256_before": before, "source_sha256_after": after,
           "inputs_unchanged": before == after and before_head == after_head,
           "exit_code": result.returncode, "elapsed_seconds": round(time.time() - started, 3)}
(EVIDENCE / (name + "-command.json")).write_text(json.dumps(receipt, indent=2) + "\n")
print(name, "exit", result.returncode, "unchanged", receipt["inputs_unchanged"])
raise SystemExit(result.returncode if receipt["inputs_unchanged"] else 99)
