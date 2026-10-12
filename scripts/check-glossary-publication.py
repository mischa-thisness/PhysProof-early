#!/usr/bin/env python3
"""Optional exact-source glossary gate, after generation and before publication.

Set PHYSPROOF_GLOSSARY_STRATEGY_SHA256 to the reviewed lowercase SHA-256 of
docs/STRATEGY.md. An absent variable is a no-op; an empty/malformed value fails.
The existing strict coverage checker retains all whole-file review semantics.
PHYSPROOF_GLOSSARY_PUBLICATION_RECEIPT optionally names a NEW JSON file in an
existing private directory. It receives the exact coverage output (base64),
command, hashes and exit code, with no environment/credential dump. Receipt
creation failure is fatal. Earlier receipts are never overwritten.

This is a gate at invocation time, not a lock against concurrent writers or
evidence of deployment. The named integrator must keep publication inputs fixed
after it passes. No source files are repaired and no network calls are made.
"""
from __future__ import annotations

import argparse
import base64
import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import sys


EXPECTED_ENV = "PHYSPROOF_GLOSSARY_STRATEGY_SHA256"
RECEIPT_ENV = "PHYSPROOF_GLOSSARY_PUBLICATION_RECEIPT"


def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    root = parser.parse_args().root.resolve()
    if EXPECTED_ENV not in os.environ:
        print("Glossary publication gate disabled (no reviewed hash requested).")
        return 0

    expected = os.environ[EXPECTED_ENV]
    record = {
        "schema_version": 1,
        "started_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "cwd": str(root),
        "strategy_path": "docs/STRATEGY.md",
        "expected_sha256": None,
        "before_sha256": None,
        "after_sha256": None,
        "coverage_command": None,
        "coverage_exit": None,
        "coverage_output_base64": None,
        "coverage_output_sha256": None,
        "scope": "Local prepublication check; no deployment or writer exclusion established.",
    }
    failure = None
    output = b""
    try:
        if re.fullmatch(r"[0-9a-f]{64}", expected) is None:
            raise ValueError("Reviewed STRATEGY hash must be exactly 64 lowercase hexadecimal characters.")
        record["expected_sha256"] = expected
        strategy = root / "docs/STRATEGY.md"
        record["before_sha256"] = digest(strategy.read_bytes())
        if record["before_sha256"] != expected:
            raise ValueError("STRATEGY differs from the reviewed source; renew the review before publication.")
        command = [sys.executable, str(root / "scripts/check-glossary-coverage.py"),
                   "--gate", "--require-reviewed"]
        record["coverage_command"] = command
        result = subprocess.run(command, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        output = result.stdout
        record["coverage_exit"] = result.returncode
        record["coverage_output_base64"] = base64.b64encode(output).decode("ascii")
        record["coverage_output_sha256"] = digest(output)
        record["after_sha256"] = digest(strategy.read_bytes())
        if result.returncode != 0:
            raise ValueError("Strict glossary coverage failed; publication is refused.")
        if record["after_sha256"] != expected:
            raise ValueError("STRATEGY changed during strict coverage; publication is refused.")
    except (OSError, ValueError) as exc:
        failure = str(exc)

    if output:
        sys.stdout.flush()
        sys.stdout.buffer.write(output)
        sys.stdout.buffer.flush()
    record["finished_at"] = datetime.datetime.now(datetime.timezone.utc).isoformat()
    record["exit_code"] = 1 if failure else 0
    record["verdict"] = "FAIL" if failure else "PASS"
    record["failure"] = failure
    if RECEIPT_ENV in os.environ:
        try:
            # O_EXCL also refuses an existing symlink. Do not create directories,
            # truncate prior evidence, or record unrelated environment variables.
            fd = os.open(os.environ[RECEIPT_ENV], os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            with os.fdopen(fd, "wb") as receipt:
                receipt.write((json.dumps(record, indent=2) + "\n").encode())
        except OSError:
            print("Glossary publication gate FAILED: cannot create the requested new receipt.", file=sys.stderr)
            return 1
    if failure:
        print("Glossary publication gate FAILED: " + failure, file=sys.stderr)
        return 1
    print("Glossary publication gate PASS: reviewed STRATEGY and strict coverage agree.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
