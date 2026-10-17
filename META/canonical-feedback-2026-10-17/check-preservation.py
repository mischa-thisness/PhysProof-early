#!/usr/bin/env python3
"""Check the entire previous validation source survives byte-for-byte."""
import hashlib
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
BASE = "5dd1fec875bca46e4a78c1936f4999d69168072e"
VALIDATION = "PhysProof/Validation/InformationEngineTest.lean"
MODEL = "PhysProof/Foundations/InformationThermodynamics/CanonicalFeedback.lean"
IMPORT = b"import PhysProof.Foundations.InformationThermodynamics.CanonicalFeedback\n"
MARKER = b"\n/-! ## Additive finite canonical feedback bridge (2026-10-17)\n"

def sha(data):
    return hashlib.sha256(data).hexdigest()

old = subprocess.check_output(["git", "show", f"{BASE}:{VALIDATION}"], cwd=ROOT)
current = (ROOT / VALIDATION).read_bytes()
assert current.count(IMPORT) == 1, "new import must occur exactly once"
without_import = current.replace(IMPORT, b"", 1)
assert without_import.startswith(old), "previous source bytes changed"
assert without_import[len(old):].startswith(MARKER), "unexpected addition boundary"
assert len(without_import[len(old):]) > len(MARKER), "missing bridge"

result = {
    "base": BASE,
    "scope": "All original bytes, including declarations, bodies, data and admissions",
    "preserved": True,
    "base_validation_sha256": sha(old),
    "base_validation_bytes": len(old),
    "source_sha256": {path: sha((ROOT / path).read_bytes()) for path in (MODEL, VALIDATION)},
}
print(json.dumps(result, indent=2))
