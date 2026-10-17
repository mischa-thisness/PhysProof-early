#!/usr/bin/env python3
"""Read-only preservation and owned-source fingerprint checks."""
import hashlib
import json
import pathlib
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[2]
BASE = "75afc2f4b4f125f24a91e1e3decd0d0d66684e9d"
OLD = [
    "PhysProof/Physics/CondensedMatter/PartitionNoise.lean",
    "PhysProof/Validation/CondensedMatter/FQHEFractionalChargeTest.lean",
    "PhysProof.lean",
    "lean-toolchain",
    "lake-manifest.json",
]
NEW = [
    "PhysProof/Physics/CondensedMatter/ThermalPartitionNoise.lean",
    "PhysProof/Validation/CondensedMatter/ThermalPartitionBridge.lean",
]
def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)
def sha(raw):
    return hashlib.sha256(raw).hexdigest()

old_rows = []
for path in OLD:
    base = git("show", f"{BASE}:{path}")
    current = (ROOT / path).read_bytes()
    assert current == base, f"Preserved source changed: {path}"
    old_rows.append({"path": path, "bytes": len(base), "sha256": sha(base)})
rows = []
for line in git("diff", "--name-status", BASE, "--").decode().splitlines():
    status, path = line.split("\t", 1)
    assert status == "A", f"Existing tracked file changed: {line}"
    assert path in NEW or path.startswith("META/thermal-partition-noise-2026-10-17/"), line
    rows.append({"status": status, "path": path})
result = {
    "base": BASE,
    "old_sources_bytewise_unchanged": True,
    "old_sources": old_rows,
    "owned_sources": [{"path": p, "sha256": sha((ROOT / p).read_bytes())} for p in NEW],
    "tracked_changes_additions_only": True,
    "tracked_changes": rows,
}
print(json.dumps(result, indent=2))
