#!/usr/bin/env python3
"""Retain bounded offline checks; never run Lean, deploy, or overwrite attempts."""
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def inputs():
    paths = [ROOT / n for n in ("Makefile", ".build.yml", ".gitleaks.toml")]
    for directory in ("scripts", "tests", "verification", "dashboard/src"):
        paths += [p for p in (ROOT / directory).rglob("*")
                  if p.is_file() and "__pycache__" not in p.parts]
    return {str(p.relative_to(ROOT)): digest(p) for p in sorted(set(paths))}


def main():
    label = sys.argv[1]
    if not re.fullmatch(r"[a-z0-9-]+", label):
        raise SystemExit("Use a simple new attempt label")
    out = HERE / label
    out.mkdir(exist_ok=False)
    before = inputs()
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1", LAKE_NO_EMIT="1",
               PHYSPROOF_AGENT="Codex release consumer worker",
               PHYSPROOF_INVESTIGATION_ID="release-consumer-followup-2026-11-01",
               PHYSPROOF_COORDINATION_ROLE="worker")
    for key in ("PHYSPROOF_SESSION_ID", "MAKEFLAGS", "MFLAGS", "GNUMAKEFLAGS",
                "MAKELEVEL", "MAKEFILES"):
        env.pop(key, None)
    commands = [
        ["make", "test-proof-evidence"],
        ["python3", "-B", "tests/test-atlas-freshness.py"],
        ["python3", "-B", "tests/test-atlas-bundle-identity.py"],
        ["python3", "-B", "tests/test-atlas-publication.py"],
        ["make", "warrant-empty-selftest"],
        ["bash", "tests/deploy-atlas-freshness.sh"],
        ["make", "test-dashboard"],
        ["git", "diff", "--check"],
    ]
    rows = []
    for number, command in enumerate(commands, 1):
        log = out / f"{number:02d}.log"
        started = datetime.datetime.now(datetime.timezone.utc).isoformat()
        with log.open("wb") as stream:
            result = subprocess.run(command, cwd=ROOT, env=env, stdout=stream,
                                    stderr=subprocess.STDOUT, timeout=300)
        row = dict(command=command, cwd=str(ROOT), started_at=started,
                   finished_at=datetime.datetime.now(datetime.timezone.utc).isoformat(),
                   exit_code=result.returncode, log=log.name, log_sha256=digest(log))
        rows.append(row)
        print(json.dumps(row), flush=True)
    after = inputs()
    receipt = dict(schema_version=1, task="release-consumer-followup-2026-11-01",
                   base_commit=subprocess.check_output(["git", "rev-parse", "HEAD"],
                                                       cwd=ROOT, text=True).strip(),
                   commit_bound=False, scope="Offline controls of recorded working-tree bytes; no Lean build, replay, or release admission",
                   inputs_before=before, inputs_after=after,
                   inputs_stable=before == after, commands=rows,
                   passed=before == after and all(row["exit_code"] == 0 for row in rows))
    (out / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
    return 0 if receipt["passed"] else 1


if __name__ == "__main__":
    raise SystemExit(main())
