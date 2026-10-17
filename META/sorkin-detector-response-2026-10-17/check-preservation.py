#!/usr/bin/env python3
"""Check that the existing Sorkin source is preserved byte for byte."""
import hashlib
import json
from pathlib import Path
import subprocess

BASE = "5dd1fec875bca46e4a78c1936f4999d69168072e"
FILE = "PhysProof/Validation/QuantumInfo/SorkinThreeSlitTest.lean"
original = subprocess.check_output(["git", "show", f"{BASE}:{FILE}"])
current = Path(FILE).read_bytes()
added_import = b"import PhysProof.Physics.Quantum.SorkinDetectorResponse\n"
assert current.count(added_import) == 1
restored = current.replace(added_import, b"", 1)
marker = b"/-! ## Detector-level prediction and independently calibrated error budget\n"
assert restored.count(marker) == 1
restored = restored.split(marker)[0] + b"end PhysProof\n"
assert restored == original, "Pre-existing source differs from the pinned base"
print(json.dumps({
    "base": BASE,
    "file": FILE,
    "result": "PASS",
    "preserved": "All original bytes, including metadata, numbers, signatures, proof bodies and prose",
    "base_sha256": hashlib.sha256(original).hexdigest(),
    "restored_sha256": hashlib.sha256(restored).hexdigest(),
    "current_sha256": hashlib.sha256(current).hexdigest(),
}, indent=2))
