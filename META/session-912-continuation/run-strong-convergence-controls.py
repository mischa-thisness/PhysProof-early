#!/usr/bin/env python3
"""Recompile the new proof body and reject a false, sign-flipped limit."""

import json
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "PhysProof/Analysis/UnboundedOperator/BorelGradeCalculus.lean"
OUT = Path(tempfile.mkdtemp(prefix="physproof-strong-convergence-"))


def run(label, path):
    result = subprocess.run(
        ["lake", "env", "lean", str(path)],
        cwd=ROOT,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        timeout=300,
    )
    (OUT / f"{label}.log").write_text(result.stdout)
    return result


source = SOURCE.read_text()
start = source.index("theorem offDiagOpB_tendsto_strong (")
end = source.index("#check @offDiagOpB_tendsto_strong", start)
body = source[start:end].replace(
    "theorem offDiagOpB_tendsto_strong (", "theorem strongConvergenceExtracted (")
header = """import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
open MeasureTheory Filter
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
"""
footer = """
end PhysProof.BorelPVM
assert_pure_kernel PhysProof.BorelPVM.strongConvergenceExtracted
"""
positive_path = OUT / "Positive.lean"
positive_path.write_text(header + body + footer)
positive = run("extracted-positive", positive_path)
needle = "atTop (nhds (offDiagOpB E G hmG hbG x)) := by"
assert body.count(needle) == 1, "Review the conclusion after signature changes"
mutant_path = OUT / "NegatedLimit.lean"
mutant_path.write_text(header + body.replace(
    needle, "atTop (nhds (-(offDiagOpB E G hmG hbG x))) := by") + footer)
mutant = run("negated-limit-mutant", mutant_path)
controls = run("concrete-controls", Path(__file__).with_name(
    "StrongBoundedConvergenceControls.lean"))
invalid = any(message in mutant.stdout for message in (
    "unknown module", "unknown identifier", "Unknown identifier",
    "unexpected token", "object file", "failed to synthesize",
    "maximum recursion depth", "maximum number of heartbeats",
    "out of memory", "stack overflow", "interrupted"))
final_step = "  simpa only [Function.comp_def, Real.sqrt_sq_eq_abs"
assert body.count(final_step) == 1, "Review the final norm-limit step"
expected_line = header.count("\n") + body[:body.index(final_step)].count("\n") + 1
expected_message = (
    f"{mutant_path}:{expected_line}:2: error: Type mismatch: After simplification, term\n"
    "  hnorm\n")
error_headers = re.findall(
    rf"^{re.escape(str(mutant_path))}:(\d+):\d+: error: (.*)$",
    mutant.stdout, flags=re.MULTILINE)
expected_failure = (
    expected_message in mutant.stdout
    and len(error_headers) == 2
    and error_headers[0][0] == str(expected_line)
    and error_headers[1][1].startswith("assert_pure_kernel failed:")
    and "[sorryAx]" in error_headers[1][1])
passed = (positive.returncode == 0 and controls.returncode == 0
          and mutant.returncode != 0 and expected_failure and not invalid)
report = {
    "positive_exit": positive.returncode,
    "concrete_controls_exit": controls.returncode,
    "mutant_exit": mutant.returncode,
    "mutant_invalid_environment_or_syntax": invalid,
    "mutant_failed_at_final_norm_limit": expected_failure,
    "passed": passed,
}
(OUT / "results.json").write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report), "logs:", OUT)
raise SystemExit(0 if passed else 1)
