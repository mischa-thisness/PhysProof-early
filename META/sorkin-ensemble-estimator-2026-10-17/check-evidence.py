#!/usr/bin/env python3
"""Read-only source/dependency/preservation checks for this worker submission."""
import hashlib
import json
from pathlib import Path
import re
import runpy
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
BASE = "1009a061d85b7de9e0a2eba192d5f32652cf825c"
OWNED = [
    "PhysProof/Physics/Quantum/SorkinEnsembleEstimator.lean",
    "PhysProof/Validation/QuantumInfo/SorkinEnsembleBridge.lean",
]
PRESERVED = [
    "PhysProof/Physics/Quantum/SorkinDetectorResponse.lean",
    "PhysProof/Validation/QuantumInfo/SorkinThreeSlitTest.lean",
    "PhysProof.lean", "lake-manifest.json", "lean-toolchain",
]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


checks = {}
for filename in PRESERVED:
    before = git("show", f"{BASE}:{filename}")
    current = (ROOT / filename).read_bytes()
    assert before == current, filename
    checks[filename] = {"sha256": sha(current), "byte_preserved": True}

source = {}
guard_count = 0
sys.path.insert(0, str(ROOT / "scripts"))
from plg_lib import parse_lean_plg, validate_plg
scanner = runpy.run_path(str(ROOT / "scripts/detect-conditional-form.py"),
                         run_name="scoped_read_only_audit")
for filename in OWNED:
    raw = (ROOT / filename).read_bytes()
    txt = raw.decode()
    snapshot = ROOT / "META/sorkin-ensemble-estimator-2026-10-17" / (
        "attempt-04-" + Path(filename).name + ".txt")
    assert snapshot.read_bytes() == raw, "Source changed since final build snapshot"
    match = re.search(r"/- PLAIN\n(.*?)-/", txt, re.S)
    assert match, filename
    ok, reasons = validate_plg(parse_lean_plg(match.group(1)))
    assert ok, reasons
    findings = []
    theorems = scanner["extract_theorems"](str(ROOT / filename))
    for theorem in theorems:
        classification, reason = scanner["classify_theorem"](theorem)
        if classification:
            findings.append({"name": theorem["name"], "class": classification,
                             "reason": reason})
    guards = re.findall(r"^assert_pure_kernel (.+)$", txt, re.M)
    guard_count += len(guards)
    source[filename] = {"sha256": sha(raw), "build_snapshot_matches": True,
                        "plain_language_valid": ok, "pure_kernel_guards": guards,
                        "theorems_scanned": len(theorems), "conditional_findings": findings}

manifest = json.loads((ROOT / "lake-manifest.json").read_text())
dependencies = []
for package in manifest["packages"]:
    path = ROOT / ".lake/packages" / package["name"]
    actual = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=path).decode().strip()
    assert actual == package["rev"], package["name"]
    dependencies.append({"name": package["name"], "expected": package["rev"], "actual": actual})
assert not (ROOT / ".lake").is_symlink()
print(json.dumps({"result": "PASS", "base": BASE, "source": source,
                  "preserved": checks, "dependencies": dependencies,
                  "pure_kernel_guard_count": guard_count,
                  "cache_is_private_directory": True}, indent=2))
