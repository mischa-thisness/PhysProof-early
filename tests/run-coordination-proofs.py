#!/usr/bin/env python3
"""Build the separate coordination package and reject false source variants.

This repeats kernel/source checks, not the original two-model authoring run.
Receipts live outside the package by default. No sessions or dashboard emits.
"""
import argparse
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "tests/coordination/lean"


def now():
    return datetime.now(timezone.utc).isoformat()


def git(*args):
    return subprocess.check_output(["git", "-C", str(ROOT), *args], text=True).strip()


def sources():
    return {str(p.relative_to(ROOT)): {
        "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
        "git_blob": git("hash-object", str(p)),
    } for p in sorted(PACKAGE.rglob("*.lean")) if ".lake" not in p.parts}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    output = args.output.resolve() if args.output else Path(tempfile.mkdtemp(prefix="coordination-proof-receipt-"))
    output.mkdir(parents=True, exist_ok=True)
    receipt = {"started_at": now(), "head": git("rev-parse", "HEAD"),
               "tree": git("rev-parse", "HEAD^{tree}"), "sources": sources(),
               "toolchain": (PACKAGE / "lean-toolchain").read_text().strip(),
               "lean_version": subprocess.check_output(["lean", "--version"], cwd=PACKAGE, text=True).strip(),
               "scope": "Kernel/source replay only; not a repeat of independent model authoring", "checks": []}

    def build(target, label, expected, theorem_lines=None):
        log = output / (label + ".log")
        command = ["bash", str(ROOT / "scripts/lake-build.sh"), target]
        start = now()
        result = subprocess.run(command, cwd=PACKAGE,
                                env={**os.environ, "LAKE_NO_EMIT": "1", "LAKE_BUILD_LOG": str(log)},
                                text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=180)
        # Include wrapper diagnostics as well as Lake output.
        log.write_text(result.stdout)
        record = {"label": label, "command": command, "cwd": str(PACKAGE),
                  "started_at": start, "finished_at": now(), "exit_code": result.returncode,
                  "expected": expected, "log": log.name,
                  "log_sha256": hashlib.sha256(log.read_bytes()).hexdigest(), "sources": sources()}
        receipt["checks"].append(record)
        print(f"{label}: exit {result.returncode} ({expected})", flush=True)
        if expected == "pass":
            assert result.returncode == 0, result.stdout
        else:
            assert result.returncode == 1, result.stdout
            module_path = target.replace(".", "/") + ".lean:"
            assert "error: " + module_path in result.stdout, result.stdout
            error_lines = [int(n) for n in re.findall(
                r"error: " + re.escape(module_path) + r"(\d+):", result.stdout)]
            assert theorem_lines and any(theorem_lines[0] <= n <= theorem_lines[1]
                                         for n in error_lines), result.stdout
            record["mutated_theorem_lines"] = theorem_lines
            record["error_lines"] = error_lines
            assert any(s in result.stdout.lower() for s in ("unsolved goals", "type mismatch", "tactic", "failed")), result.stdout
        return result.stdout

    try:
        log = build("CoordinationProofs.Audit", "positive-integration", "pass")
        for name in ("totalCost_append", "totalCost_replicate", "totalCost_map_double",
                     "totalCost_map_add", "totalCost_two_batches"):
            assert "KERNEL_OK CoordinationProofs." + name in log, log
        variants = (
            ("CoordinationProofs/Codex.lean", "totalCost xs + totalCost ys", "(totalCost xs + totalCost ys) + 1", "NegativeCodex"),
            ("CoordinationProofs/Claude.lean", "n * c := by", "n * c + 1 := by", "NegativeClaude"),
            ("CoordinationProofs/CodexDouble.lean", "2 * totalCost xs := by", "2 * totalCost xs + 1 := by", "NegativeCodexDouble"),
            ("CoordinationProofs/ClaudeMapAdd.lean", "totalCost xs + xs.length * c := by", "totalCost xs + xs.length * c + 1 := by", "NegativeClaudeMapAdd"),
            ("CoordinationProofs.lean", "(n + m) * c := by", "(n + m) * c + 1 := by", "NegativeIntegration"),
        )
        for original, old, new, module in variants:
            source = (PACKAGE / original).read_text()
            assert source.count(old) == 1, (original, old)
            mutant = source.replace(old, new, 1)
            destination = PACKAGE / "CoordinationProofs" / (module + ".lean")
            if destination.exists():
                raise RuntimeError(f"Refusing to overwrite existing {destination}")
            archived = output / (module + ".lean.txt")
            archived.write_text(mutant)
            destination.write_text(mutant)
            try:
                first_line = mutant[:mutant.index("theorem ")].count("\n") + 1
                last_line = mutant[:mutant.index("#check")].count("\n") + 1
                build("CoordinationProofs." + module, module, "reject", [first_line, last_line])
            finally:
                destination.unlink()
        build("CoordinationProofs.Audit", "positive-after-negative-controls", "pass")
        assert receipt["sources"] == sources(), "Original source changed during checks"
        receipt["passed"] = True
    except Exception as exc:
        receipt["passed"] = False
        receipt["error"] = str(exc)
        raise
    finally:
        receipt["finished_at"] = now()
        (output / "receipt.json").write_text(json.dumps(receipt, indent=2) + "\n")
        print(f"Receipt: {output / 'receipt.json'}", flush=True)


if __name__ == "__main__":
    main()
