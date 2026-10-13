#!/usr/bin/env python3
"""Check the ML receipt against its exact committed sources and saved build log.

Run from any checkout containing the submitted source commit. This does not
recompile or claim independent kernel replay; use the recorded wrapper command
for that checkout's full local build.
"""
from pathlib import Path
import gzip
import hashlib
import json
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
receipt = json.loads((HERE / "ml-validation.json").read_text())
sha = lambda b: hashlib.sha256(b).hexdigest()
for name, expected in receipt["source_sha256"].items():
    committed = subprocess.check_output(["git", "show", receipt["source_commit"] + ":" + name], cwd=ROOT)
    assert sha(committed) == expected, name
    assert sha((ROOT / name).read_bytes()) == expected, "Working source differs: " + name
assert (ROOT / "lean-toolchain").read_text().strip() == receipt["toolchain"]
assert sha((ROOT / "lake-manifest.json").read_bytes()) == receipt["lake_manifest_sha256"]
compressed = (HERE / receipt["build"]["compressed_log"]).read_bytes()
assert sha(compressed) == receipt["build"]["compressed_log_sha256"]
log = gzip.decompress(compressed)
assert sha(log) == receipt["build"]["log_sha256"]
assert receipt["build"]["result"].encode() in log
assert b"\nerror:" not in log
subprocess.run(["git", "verify-commit", receipt["source_commit"]], cwd=ROOT, capture_output=True, text=True, check=True)
print("PASS: signed source, current source bytes, toolchain, manifest and full build log match the ML receipt.")
print("Local cached build evidence only; this script does not perform an independent compiler replay.")
