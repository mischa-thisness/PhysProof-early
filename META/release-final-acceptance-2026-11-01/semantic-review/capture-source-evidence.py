#!/usr/bin/env python3
"""Capture fixed-Git source evidence only; never invoke Lean or modify sources.

Outputs are create-only under this script's directory. A new attempt requires a
new directory. The import inventory is lexical, not compiled dependency evidence.
"""
import datetime
import hashlib
import json
from pathlib import Path
import re
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
BASE = "4f5c5ada31397ffb2759011d7d7f790deed67be8"
FIX = "a7b6eda4ee82568936877b68f6275f2bf624a10e"
FINAL = "a45df3cc18b83246bf5fa7a4647ba3ddd7583acd"
HK = "PhysProof/Physics/QFT/Axioms/HaagKastler.lean"
TRANSFER = "PhysProof/Physics/QFT/FreeField/FreeScalarUniformCovarianceTransfer.lean"
MANIFEST = "verification/selected-theorems.json"
CONTRACTS = "verification/proof-contracts.json"
COMMANDS = []


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(*args):
    argv = ["git", *args]
    result = subprocess.run(argv, cwd=ROOT, capture_output=True, check=False)
    COMMANDS.append({"argv": argv, "cwd": str(ROOT), "exit_code": result.returncode,
                     "stdout_sha256": sha(result.stdout), "stdout_bytes": len(result.stdout),
                     "stderr_sha256": sha(result.stderr), "stderr_bytes": len(result.stderr)})
    if result.returncode:
        raise RuntimeError(f"Git command failed: {argv!r}")
    return result.stdout


def blob(revision, path):
    return git("show", f"{revision}:{path}")


def write(name, data):
    with (HERE / name).open("xb") as output:
        output.write(data)


def json_bytes(value):
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()


def block(data, start, end):
    # Preserve all body bytes; remove only trailing ASCII whitespace at the
    # extraction boundary where new declarations were inserted.
    assert data.count(start.encode()) == 1
    tail = data.split(start.encode(), 1)[1]
    assert tail.count(end.encode()) == 1
    return (start.encode() + tail.split(end.encode(), 1)[0]).rstrip(b" \t\r\n")


def main():
    assert git("rev-parse", "HEAD").decode().strip() == FINAL
    sources = {}
    raw = {}
    for path in (HK, TRANSFER):
        sources[path] = {}
        for label, revision in (("original", BASE), ("correction", FIX), ("final", FINAL)):
            data = blob(revision, path)
            raw[label, path] = data
            sources[path][label] = {
                "commit": revision, "git_blob": git("rev-parse", f"{revision}:{path}").decode().strip(),
                "sha256": sha(data), "bytes": len(data),
            }
        sources[path]["correction_equals_final"] = raw["correction", path] == raw["final", path]
        assert sources[path]["correction_equals_final"]

    originals = {
        "HKTheory.hasMassGap": block(raw["original", HK], "def HKTheory.hasMassGap ", "#check @HKTheory.hasMassGap"),
        "hasMassGap_of_bounded_estimate": block(raw["original", TRANSFER], "theorem hasMassGap_of_bounded_estimate ", "/-- Zero operands"),
    }
    finals = {
        "HKTheory.hasMassGap": block(raw["final", HK], "def HKTheory.hasMassGap ", "/-- Causally-completed mass-gap clustering predicate"),
        "hasMassGap_of_bounded_estimate": block(raw["final", TRANSFER], "theorem hasMassGap_of_bounded_estimate ", "/-- Completed-region bounded covariance estimate"),
    }
    extraction = {}
    for name, old in originals.items():
        new = finals[name]
        assert old == new
        extraction[name] = {
            "original_sha256": sha(old), "final_sha256": sha(new), "equal": old == new,
            "bytes": len(old), "normalization": "Only trailing ASCII whitespace removed at extraction boundary; docstrings before declaration excluded.",
            "original_text": old.decode(), "final_text": new.decode(),
        }

    selected = json.loads(blob(FINAL, MANIFEST))
    contracts = json.loads(blob(FINAL, CONTRACTS))
    inputs = {}
    for path in (MANIFEST, CONTRACTS):
        old, new = blob(BASE, path), blob(FINAL, path)
        inputs[path] = {"original_sha256": sha(old), "final_sha256": sha(new), "unchanged": old == new}
        assert old == new
    assert len(selected["theorems"]) == len(contracts["contracts"]) == 18

    imports = git("grep", "-n", "-E", "^(public |private |meta )?import ", FINAL,
                  "--", "PhysProof/**/*.lean").decode()
    adjacency = {}
    for line in imports.splitlines():
        _, path, _, text = line.split(":", 3)
        module = path[:-5].replace("/", ".")
        words = re.sub(r"^(public |private |meta )?import\s+", "", text).split("--", 1)[0].split()
        adjacency.setdefault(module, set()).update(word for word in words if word.startswith("PhysProof."))

    def closure(module):
        todo, seen = [module], set()
        while todo:
            current = todo.pop()
            if current not in seen:
                seen.add(current)
                todo.extend(adjacency.get(current, ()))
        return seen

    scope = set().union(*(closure(module) for module in selected["modules"]))
    exclusions = {path[:-5].replace("/", "."): path[:-5].replace("/", ".") not in scope
                  for path in (HK, TRANSFER)}
    assert len(scope) == 179 and all(exclusions.values())
    diff = git("diff", "--unified=3", BASE, FINAL, "--", HK, TRANSFER)
    additions = [line[1:] for line in diff.decode().splitlines()
                 if line.startswith("+") and not line.startswith("+++")]
    admissions = [line for line in additions
                  if re.search(r"\b(sorry|axiom|admit|unsafe|native_decide|trustLean|addDecl)\b", line)]
    assert not admissions
    guards = {kind: sum(line.startswith(kind + " ") for line in additions)
              for kind in ("assert_no_sorry", "assert_pure_kernel")}
    assert guards == {"assert_no_sorry": 33, "assert_pure_kernel": 4}

    evidence = {
        "schema_version": 1, "kind": "fixed-git-semantic-source-review-evidence",
        "base_commit": BASE, "correction_commit": FIX, "final_commit": FINAL,
        "final_tree": git("rev-parse", FINAL + "^{tree}").decode().strip(),
        "sources": sources, "preserved_extractions": extraction, "selected_inputs": inputs,
        "selected_scope": {"theorems": selected["theorems"], "root_modules": selected["modules"],
            "lexical_project_module_count": len(scope), "lexical_project_modules": sorted(scope),
            "changed_module_excluded": exclusions,
            "method_limit": "Leading import-line scan, not a Lean parser or compiled declaration/definition-cone census."},
        "added_guards": guards, "added_admission_token_lines": admissions,
        "token_scan_limit": "Literal added-line scan plus manual source review; no fresh compiled axiom-closure claim.",
        "commands": COMMANDS,
    }
    evidence_bytes = json_bytes(evidence)
    write("source-evidence.json", evidence_bytes)
    write("source-diff.patch", diff)
    receipt = {
        "schema_version": 1, "kind": "semantic-source-review-receipt",
        "author": "Codex subagent /root/review_e8_b3_final_receipts",
        "investigation_id": "release-final-acceptance-2026-11-01",
        "recorded_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "command": ["python3", str(HERE / "capture-source-evidence.py")], "cwd": str(ROOT),
        "source_checks_passed": True, "source_review_disposition": "no source-level blocker to a separately recorded acceptance run",
        "compiled_evidence_reviewed": False, "build_run": False, "kernel_replay_run": False,
        "execution_approved": False, "release_admission": False, "scientific_truth_established": False,
        "findings": {
            "P1": "Resolved: original predicate and original transfer declaration/proof preserved; completed predicate is separately named.",
            "P2": "Substantive overclaims corrected: timelike envelope distinguished; tube approximation remains conditional; no spectral converse/equality asserted.",
            "nonblocking_prose": [
                {"path": HK, "line": 283, "issue": "Incorrect title for arXiv:2303.16380; correct title is The Timelike Tube Theorem in Curved Spacetime."},
                {"path": HK, "line": 838, "issue": "Qualify 'avoids' finite-tube growth as motivation until the actual tube-completion containment/separation bridge is retained.",
                 "handoff": "Requested through parent; subagent did not send seat mailbox messages."},
            ],
            "open_obligations": [
                "Both bounded covariance estimates remain unproved hypotheses.",
                "No unconditional mass gap, actual nonzero covariance witness for the new geometric controls, or spectral equivalence established.",
                "No new compiled source correspondence, six-checker acceptance, or release review attestation established by this receipt.",
                "The 18-root selected portfolio does not include these HK declarations; full-project comparison or separate reviewed scope is needed.",
            ],
        },
        "artifacts": {
            "capture-source-evidence.py": {"sha256": sha(Path(__file__).read_bytes())},
            "report.md": {"sha256": sha((HERE / "report.md").read_bytes())},
            "source-evidence.json": {"sha256": sha(evidence_bytes), "bytes": len(evidence_bytes)},
            "source-diff.patch": {"sha256": sha(diff), "bytes": len(diff)},
        },
    }
    output = json_bytes(receipt)
    write("receipt.json", output)
    print(json.dumps({"source_checks_passed": True, "receipt_sha256": sha(output),
                      "artifacts": receipt["artifacts"]}, sort_keys=True))


if __name__ == "__main__":
    main()
