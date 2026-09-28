#!/usr/bin/env python3
"""Compile concrete controls, then reject a false half-radius estimate."""
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean"
OUT = Path(tempfile.mkdtemp(prefix="physproof-support-controls-"))


def run(label, path):
    result = subprocess.run(
        ["lake", "env", "lean", str(path)], cwd=ROOT,
        text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=300)
    (OUT / f"{label}.log").write_text(result.stdout)
    return result


positive = run("positive", Path(__file__).with_name("Controls.lean"))
source = SOURCE.read_text()
needle = "≤ ε * ‖y‖"
assert source.count(needle) == 3, "Review mutation locations after source changes"
mutant_path = OUT / "HalfRadius.lean"
mutant_path.write_text(source.replace(needle, "≤ (ε / 2) * ‖y‖"))
mutant = run("half-radius-mutant", mutant_path)
invalid = any(message in mutant.stdout for message in (
    "unknown module", "unknown identifier", "Unknown identifier",
    "unexpected token", "object file"))
passed = (positive.returncode == 0 and mutant.returncode != 0
          and "error:" in mutant.stdout and not invalid)
report = {"positive_exit": positive.returncode, "mutant_exit": mutant.returncode,
          "mutant_invalid_environment_or_syntax": invalid, "passed": passed}
(OUT / "results.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report), "logs:", OUT)
raise SystemExit(0 if passed else 1)
