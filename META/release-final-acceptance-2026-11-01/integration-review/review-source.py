#!/usr/bin/env python3
"""Retain a bounded exact-object integration review; no build or live-state mutation."""
import datetime
import hashlib
import json
from pathlib import Path
import subprocess

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[2]
HEAD = "a45df3cc18b83246bf5fa7a4647ba3ddd7583acd"
ACCEPTANCE = "9ab92ddc5895c5df0318234e5b35d7b73053e023"
FOLLOWUP = "136b37043da6e410ef2df063d516de05a8e79488"
MASSGAP = "a7b6eda4ee82568936877b68f6275f2bf624a10e"
commands = []


def digest(data):
    return hashlib.sha256(data).hexdigest()


def run(args, allow=(0,), retain_text=False):
    argv = ["git", *args]
    result = subprocess.run(argv, cwd=ROOT, capture_output=True)
    row = {"argv": argv, "cwd": str(ROOT), "exit_code": result.returncode,
           "stdout_bytes": len(result.stdout), "stdout_sha256": digest(result.stdout),
           "stderr": result.stderr.decode()}
    if retain_text:
        row["stdout"] = result.stdout.decode()
    commands.append(row)
    if result.returncode not in allow:
        raise RuntimeError(f"Git read failed: {argv!r} -> {result.returncode}")
    return result


def blob(rev, path):
    return run(["show", rev + ":" + path]).stdout


def save(name, data):
    with (OUT / name).open("x") as stream:
        json.dump(data, stream, indent=2)
        stream.write("\n")


expected = {
    "scripts/build-proof-atlas.py": (FOLLOWUP, "a44e5687e9e1e273b9f6b8451c83a1e98a612af6e83c46e36108c1c780419587"),
    "scripts/detect-warrant-empty.py": (FOLLOWUP, "5f576d548e1c68b24f60746638da34873fff4ec46fa20abd08acc498ce64b54f"),
    "tests/test-atlas-freshness.py": (FOLLOWUP, "3bd4786866bf1bd762d9917be8c3bcafda1df83f41d720fd5c0b0f403073be02"),
    "scripts/build-progress-observatory.py": (ACCEPTANCE, "a94314767d971adf86b2343a737781ad568821f5603d361d7f84bdb8eb46f560"),
    "scripts/check-dashboard-freshness.py": (ACCEPTANCE, "f39f038c6dcdfdc81d6c954be967908b03e7d05920e157b773fa694a9e3bf3d3"),
    "tests/test-census-contract-root-module.py": (ACCEPTANCE, "d6f3728746162e074e3b65b8152125f4f5f5235460c300e0d48126a4d9376d2c"),
    "tests/test-dashboard-freshness.py": (ACCEPTANCE, "dc970f21d847980fbec5ef2253e54da2305bbcd9cdc70c50b4cb13c053c08165"),
    "tests/test-progress-observatory.py": (ACCEPTANCE, "1e1888a95f7e92f8cdfb71e5ae9a124a27bf00be530543159227a0f0d426d2b3"),
}
report = {"schema_version": 1, "kind": "exact-object-landed-source-review",
          "recorded_at": datetime.datetime.now(datetime.timezone.utc).isoformat(),
          "task": "release-final-acceptance-2026-11-01", "commit": HEAD,
          "instrument_sha256": digest(Path(__file__).read_bytes()),
          "scope": "Consumer source preservation, ancestry, pin identity, and integration-receipt scope; not mass-gap semantics or runtime acceptance"}
report["tree"] = run(["rev-parse", HEAD + "^{tree}"], retain_text=True).stdout.decode().strip()
report["parents"] = run(["show", "--no-patch", "--format=%H %P", HEAD, ACCEPTANCE, FOLLOWUP, MASSGAP], retain_text=True).stdout.decode().splitlines()
report["ancestry"] = [{"submission": rev, "is_ancestor": run(["merge-base", "--is-ancestor", rev, HEAD], allow=(0, 1)).returncode == 0}
                      for rev in (ACCEPTANCE, FOLLOWUP, MASSGAP)]
report["consumer_files"] = []
for path, (origin, reviewed_hash) in expected.items():
    current, previous = blob(HEAD, path), blob(origin, path)
    report["consumer_files"].append({"path": path, "submission": origin,
        "landed_sha256": digest(current), "submission_sha256": digest(previous),
        "reviewed_sha256": reviewed_hash, "identical_bytes": current == previous,
        "matches_reviewed_hash": digest(current) == reviewed_hash})
report["pins"] = []
for path in ("lean-toolchain", "lakefile.toml", "lake-manifest.json"):
    current, previous = blob(HEAD, path), blob(FOLLOWUP, path)
    report["pins"].append({"path": path, "landed_sha256": digest(current),
                           "unchanged_from_followup": current == previous})
report["report_commit_source_changes"] = run(["diff", "--name-only", HEAD + "^", HEAD, "--",
    "PhysProof", "PhysProof.lean", "scripts", "tests", "lean-toolchain", "lakefile.toml", "lake-manifest.json"], retain_text=True).stdout.decode().splitlines()

receipt_path = "META/gemini-integrate-followup-2026-11-01/receipt.json"
receipt_bytes = blob(HEAD, receipt_path)
with (OUT / "integration-receipt.captured.json").open("xb") as stream:
    stream.write(receipt_bytes)
receipt = json.loads(receipt_bytes)
report["integration_receipt"] = {"path": receipt_path, "sha256": digest(receipt_bytes),
    "files_in_receipt_directory": run(["ls-tree", "-r", "--name-only", HEAD, "META/gemini-integrate-followup-2026-11-01"], retain_text=True).stdout.decode().splitlines(),
    "validation_claims": receipt["validation"],
    "qualification": "Textual integrator claims; this receipt has no build/test log hashes, exact tested commit/tree, commands/timestamps, or selected-kernel acceptance bundle."}
report["retained_artifact_hashes"] = {}
for path in ("META/release-acceptance-2026-11-01/consumer-regression/final-receipt.json",
             "META/release-consumer-followup-2026-11-01/atlas/final-receipt.json",
             "META/release-consumer-followup-2026-11-01/preflight/prepare-public-attempt.py"):
    report["retained_artifact_hashes"][path] = digest(blob(HEAD, path))

census = json.loads(blob(HEAD, ".axiom-closure-census.json"))
genuine = json.loads(blob(HEAD, ".genuine-closure-report.json"))
proof_kind = json.loads(blob(HEAD, ".proof-kind-summary.json"))
progress = json.loads(blob(HEAD, ".progress-observatory.json"))
sorry = json.loads(blob(HEAD, ".sorry-db"))
paths = run(["ls-tree", "-r", "--name-only", HEAD, "--", "PhysProof", "PhysProof.lean"]).stdout.decode().splitlines()
modules = sorted(p[:-5].replace("/", ".") for p in paths if p.endswith(".lean"))
coverage = census["coverage"]["modules"]
report["census_static_consistency"] = {"query_scope": census["query_scope"],
    "source_modules_including_root": len(modules), "source_submodules": len(modules) - 1,
    "coverage_modules": len(coverage), "coverage_exactly_matches_source": set(modules) == set(coverage),
    "missing_modules": sorted(set(modules) - set(coverage)), "extra_modules": sorted(set(coverage) - set(modules)),
    "source_module_list_sha256": digest(json.dumps(modules, separators=(",", ":")).encode()),
    "module_totals_nonempty_modules": len(census["module_totals"]),
    "scanned": census["scanned"], "pure": census["pure"], "impure": census["impure_count"],
    "distinct_carrier_axioms": len(census["carriers"]),
    "arithmetic_consistent": census["scanned"] == census["pure"] + census["impure_count"]
        and len(census["impure"]) == census["impure_count"]
        and sum(r["pure"] + r["impure"] for r in census["module_totals"].values()) == census["scanned"],
    "binding_storage": census["binding_storage"], "binding_sha256": census["binding_sha256"],
    "pure_sibling_tracked": bool(run(["ls-tree", "--name-only", HEAD, "--", ".axiom-closure-pure.json"]).stdout),
    "qualification": "Source-list and recorded arithmetic consistency only; frozen Git objects do not contain the pure sibling or compiled artifact inventory needed to replay current census validation."}
report["genuine_report"] = {k: genuine[k] for k in ("genuine_done_total", "pure", "impure", "unresolved", "unknown",
    "evidence_status", "counts_complete", "confirmed_pure_count", "confirmed_impure_count", "source_to_artifact_correspondence")}
report["proof_kind_report"] = {k: proof_kind[k] for k in ("headline_done", "honest_genuine_count", "evidence_status",
    "counts_complete", "confirmed_headline_done", "confirmed_genuine_count")}
report["progress_report"] = {"source_revision": progress["source_revision"],
    "census_status": progress["methodology"]["census_status"],
    "annotation_status": progress["methodology"]["annotation_status"],
    "qualification": "Generated at the parent source commit; final commit changes reports only. Recorded available census is not independently rerun here; historical annotations remain stale."}
report["metadata_followup"] = {"receipt_open_sorries": receipt["canonical_refresh"]["sorry_db_and_proof_kind"]["open_sorries"],
    "landed_sorry_db_stats_open": sorry["stats"]["open"],
    "landed_sorry_db_total_sorry_tokens": sorry["stats"]["total_sorry_tokens"],
    "action": "Correct open_sorries=26 or name its different counting scope; it is not the landed .sorry-db open count of 8 or token count of 9."}
report["source_preservation_passed"] = (all(r["is_ancestor"] for r in report["ancestry"])
    and all(r["identical_bytes"] and r["matches_reviewed_hash"] for r in report["consumer_files"])
    and all(r["unchanged_from_followup"] for r in report["pins"])
    and not report["report_commit_source_changes"])
report["verdict"] = "Consumer integration preserved; eligible to begin exact-commit acceptance preparation subject to other semantic/ownership checks. Release acceptance not established."
report["not_established"] = ["Live remote, signatures and registry landing (parent-owned checks)",
    "Mass-gap or companion-paper semantic review (separate lane)",
    "Exact new-commit full build, clean public bootstrap, ordinary replay, selected-kernel acceptance, release admission, or publication",
    "A complete certified genuine total: five unresolved entries keep the confirmed totals null"]
save("review.json", report)
save("commands.json", commands)
save("artifact-index.json", {p.name: digest(p.read_bytes()) for p in sorted(OUT.iterdir()) if p.is_file()})
print(json.dumps({"source_preservation_passed": report["source_preservation_passed"],
                  "review_sha256": digest((OUT / "review.json").read_bytes()),
                  "commands_sha256": digest((OUT / "commands.json").read_bytes()),
                  "artifact_index_sha256": digest((OUT / "artifact-index.json").read_bytes())}, indent=2))
