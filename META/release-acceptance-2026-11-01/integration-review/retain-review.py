#!/usr/bin/env python3
"""Reproduce bounded Git-object checks; write only this review's new JSON artifacts.

No Lean, test suite, registry, mailbox, remote, or production-source operations.
The independent audit's original findings are retained separately in README.md.
"""
import ast
import gzip
import hashlib
import json
import re
import subprocess
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SHA = "4f5c5ada31397ffb2759011d7d7f790deed67be8"
BASE = "META/gemini-codex-port-2026-11-01"
COMMANDS = []


def digest(data):
    return hashlib.sha256(data).hexdigest()


def git(*args, allow_failure=False):
    argv = ["git", *args]
    p = subprocess.run(argv, cwd=ROOT, capture_output=True)
    COMMANDS.append({"argv": argv, "cwd": str(ROOT), "exit_code": p.returncode,
                     "stdout_bytes": len(p.stdout), "stdout_sha256": digest(p.stdout),
                     "stderr_bytes": len(p.stderr), "stderr_sha256": digest(p.stderr)})
    if p.returncode and not allow_failure:
        raise RuntimeError(f"Git read failed: {argv}: {p.stderr.decode(errors='replace')}")
    return p


def blob(commit, path):
    data = git("show", f"{commit}:{path}").stdout
    return data, {"git_object": f"{commit}:{path}", "bytes": len(data), "sha256": digest(data)}


def obj(commit, path):
    data, descriptor = blob(commit, path)
    return json.loads(data), descriptor


def ancestor(head):
    code = git("merge-base", "--is-ancestor", head, SHA, allow_failure=True).returncode
    if code not in (0, 1):
        raise RuntimeError("Ancestry command failed")
    return code == 0


def write_new(name, value):
    with (HERE / name).open("x") as handle:
        json.dump(value, handle, indent=2, ensure_ascii=False)
        handle.write("\n")


def main():
    for name in ("review.json", "commands.json"):
        if (HERE / name).exists():
            raise SystemExit(f"Refusing to overwrite retained evidence: {name}")
    receipt, receipt_desc = obj(SHA, "META/gemini-integrate-2026-11-01/receipt.json")
    manifest, manifest_desc = obj(SHA, BASE + "/batches-manifest.json")
    dispositions, dispositions_desc = obj(SHA, BASE + "/codex-50-port-dispositions.json")
    final_delta = git("diff", "--name-status", SHA + "^", SHA).stdout.decode()
    ancestry_delta = git("diff", "--name-status", SHA + "^^1", SHA + "^1").stdout.decode()
    report = {
        "schema_version": 1, "kind": "bounded-independent-integration-evidence-review",
        "source_commit": SHA, "observed_at": datetime.now(timezone.utc).isoformat(),
        "scope": "Read-only Git-object, hash, ancestry, static-test-count and retained-receipt checks. No build, new proof-semantic review, signature/remote verification or release admission.",
        "instrument_sha256": digest(Path(__file__).read_bytes()),
        "integration_receipt": receipt_desc,
        "integration_receipt_fields": sorted(receipt),
        "integration_receipt_validation_assertions": receipt["validation"],
        "final_commit_changed_paths": final_delta.splitlines(),
        "ancestry_binding_commit_has_no_tree_delta": not ancestry_delta,
        "port_manifest": manifest_desc, "port_dispositions": dispositions_desc,
        "named_submission_ancestry": [{"task": row["task"], "head": row["head"], "ancestor_of_candidate": ancestor(row["head"])} for row in receipt["merged_submissions"]],
    }
    port_rows = dispositions["edited"] + dispositions["untouched"]
    report["original_task_ancestry"] = [{"batch": row[0], "task": row[1], "head": row[2], "ancestor_of_candidate": ancestor(row[2])} for row in port_rows]
    tests = []
    for filename in ("test-honesty-evidence.py", "test-axiom-census-cache.py", "test-census-contract-root-module.py", "test-proof-declaration-audit.py", "test-compiled-honesty.py", "test-validate-proof-release.py", "test-proof-evidence-wiring.py"):
        data, desc = blob(SHA, "tests/" + filename)
        tree = ast.parse(data)
        tests.append({**desc, "static_test_methods": sum(isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name.startswith("test_") for node in ast.walk(tree)),
                      "skip_decorators": [ast.unparse(dec) for node in ast.walk(tree) if isinstance(node, (ast.FunctionDef, ast.ClassDef)) for dec in node.decorator_list if "skip" in ast.unparse(dec)],
                      "custom_load_tests": any(isinstance(node, ast.FunctionDef) and node.name == "load_tests" for node in ast.walk(tree))})
    make_data, make_desc = blob(SHA, "Makefile")
    make_lines = make_data.decode().splitlines()
    start = next(i for i, line in enumerate(make_lines) if line == "test-proof-evidence:")
    report["static_tests"] = {"suites": tests, "expected_total": sum(row["static_test_methods"] for row in tests), "makefile": make_desc, "target": make_lines[start:start + 8], "execution_performed_by_this_review": False}
    batches = []
    modules = {}
    for batch in manifest["batches"]:
        head, directory = batch["head_sha"], batch["evidence_dir"]
        paths = git("ls-tree", "-r", "--name-only", head, directory).stdout.decode().splitlines()
        final_paths = git("ls-tree", "-r", "--name-only", SHA, directory).stdout.decode().splitlines()
        preservation, preservation_desc = obj(head, directory + "/preservation-receipt.json")
        build, build_desc = obj(head, directory + "/build-receipt.json")
        findings, findings_desc = obj(head, directory + "/review-findings.json")
        log_data, log_desc = blob(head, directory + "/build.log.gz")
        expanded = gzip.decompress(log_data)
        row = {"batch": batch["batch"], "head": head, "predecessor": batch["predecessor_sha"],
               "head_is_ancestor": ancestor(head), "predecessor_is_ancestor": ancestor(batch["predecessor_sha"]),
               "evidence_present_at_batch_head": paths, "evidence_present_in_candidate_tree": final_paths,
               "preservation": preservation_desc, "all_preserved_automatic": preservation["all_preserved"],
               "build": build_desc, "build_command": build["command"], "build_head": build["head"], "build_tree": build["tree"], "build_exit_recorded": build["exit"],
               "build_head_equals_predecessor": build["head"] == batch["predecessor_sha"],
               "build_tree_matches_git": git("rev-parse", build["head"] + "^{tree}").stdout.decode().strip() == build["tree"],
               "log": {**log_desc, "expanded_sha256": digest(expanded), "expanded_lines": len(expanded.splitlines()),
                       "full_log_sha256_recorded": build["full_log_sha256"], "full_log_lines_recorded": build["full_log_lines"],
                       "expanded_hash_matches_full_log": digest(expanded) == build["full_log_sha256"], "committed_log_disclosure": build["committed_log"]},
               "review_findings": findings_desc, "modules": []}
        manual_path = directory + "/manual-review.json"
        if manual_path in paths:
            manual, manual_desc = obj(head, manual_path)
            row["manual_exception"] = {**manual_desc, "cause": manual["cause"], "reviewer": manual["reviewer"],
                                       "module_verdicts": {name: {key: value for key, value in value.items() if key != "declarations"} for name, value in manual["modules"].items()}}
        row["critical_findings_recorded"] = [{"category": category, **finding} for category, rows in findings.items() if category != "port_edits" for finding in rows if finding.get("severity") == "critical"]
        for name, values in preservation["modules"].items():
            path = name.replace(".", "/") + ".lean"
            data, desc = blob(SHA, path)
            module = {"module": name, "source": desc, "recorded_source_sha256": values["source_sha256"],
                      "source_matches_candidate": digest(data) == values["source_sha256"], "ported_declarations_recorded": values["declarations"]["ported"],
                      "automatic_preserved": values["preserved"], "guards": values["guards"],
                      "ported_value_has_sorry": values["ported_value_has_sorry"], "ported_type_has_sorry": values["ported_type_has_sorry"]}
            row["modules"].append(module)
            modules[name] = module
        batches.append(row)
    report["batches"] = batches
    report["port_summary"] = {"task_count": len(port_rows), "unique_tasks": len({row[1] for row in port_rows}), "batch_count": len(batches), "unique_modules": len(modules), "ported_declarations_recorded": sum(row["ported_declarations_recorded"] for row in modules.values()), "all_module_sources_match_candidate": all(row["source_matches_candidate"] for row in modules.values()), "automatic_preservation_false_batches": [row["batch"] for row in batches if not row["all_preserved_automatic"]]}
    massgap, massgap_desc = obj(SHA, BASE + "/masgap-verify.json")
    report["retained_semantic_concern"] = {**massgap_desc, "lens_verdicts": [{key: row.get(key) for key in ("lens", "refuted", "verdict", "broken_step")} for row in massgap], "scope": "Inherited reviewer concern, not independently re-proved or resolved by this evidence audit; not established as a port regression."}
    prior_receipt_path = HERE.parent / "offline-controls-attempt-1/receipt.json"
    prior_log_path = prior_receipt_path.with_name("output.log")
    prior_receipt_bytes = prior_receipt_path.read_bytes()
    prior_receipt = json.loads(prior_receipt_bytes)
    prior_log = prior_log_path.read_bytes()
    counts = [int(number) for number in re.findall(rb"Ran (\d+) tests? in", prior_log)]
    tested_source_matches = {path: digest(blob(SHA, path)[0]) == sha for path, sha in prior_receipt["source_hashes_before"].items()}
    report["subsequent_parent_offline_run"] = {
        "receipt_path": str(prior_receipt_path.relative_to(ROOT)), "receipt_sha256": digest(prior_receipt_bytes),
        "log_path": str(prior_log_path.relative_to(ROOT)), "log_sha256": digest(prior_log),
        "log_matches_receipt_hash": digest(prior_log) == prior_receipt["output_sha256"],
        "source_commit": prior_receipt["source_commit"], "command": prior_receipt["command"], "exit_code": prior_receipt["exit_code"],
        "reported_suite_counts_in_log": counts, "total_tests_reported_in_log": sum(counts),
        "before_after_source_hashes_match": prior_receipt["source_hashes_before"] == prior_receipt["source_hashes_after"],
        "source_hashes_match_candidate_git_objects": tested_source_matches,
        "scope": prior_receipt["scope"], "distinction": "Parent executed this later run; this reviewer read and hash-checked its retained records, without rerunning tests. It does not retroactively repair the original integration receipt."
    }
    write_new("commands.json", {"schema_version": 1, "reproduction_command": ["python3", str(Path(__file__).relative_to(ROOT))], "cwd": str(ROOT), "instrument_sha256": report["instrument_sha256"], "operations": COMMANDS})
    report["command_log_sha256"] = digest((HERE / "commands.json").read_bytes())
    write_new("review.json", report)
    print(json.dumps({"review_sha256": digest((HERE / "review.json").read_bytes()), "commands_sha256": report["command_log_sha256"], "port_summary": report["port_summary"], "parent_offline_tests": report["subsequent_parent_offline_run"]["total_tests_reported_in_log"]}, indent=2))


if __name__ == "__main__":
    main()
