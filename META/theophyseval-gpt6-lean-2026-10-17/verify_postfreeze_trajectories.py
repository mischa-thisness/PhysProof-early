#!/usr/bin/env python3
"""Portable consistency/privacy checks; reads only this public audit bundle."""
import hashlib
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parent
checks = 0


def check(value, message):
    global checks
    assert value, message
    checks += 1


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    a = json.loads((ROOT / "postfreeze-trajectory-audit.json").read_text())
    f = json.loads((ROOT / "postfreeze-trajectory-findings.json").read_text())
    check(f["screening_receipt_sha256"] == digest(ROOT / "postfreeze-trajectory-audit.json"), "findings bind screening receipt")
    check(a["auditor_script_sha256"] == digest(ROOT / "audit_frozen_trajectories.py"), "screening binds script")
    check(a["final_answer_seal_sha256"] == f["final_answer_seal_sha256"] == "a8d898a0880333dcc71e11cf6d2699714df0280023a8e192e2959c3af170ba4a", "original pre-grading seal")
    check(a["counts"]["trials"] == a["counts"]["verified_trial_freezes"] == a["counts"]["verified_result_hashes"] == 94, "all trial/result hashes")
    check(a["counts"]["verified_solver_artifacts"] == 1516 and a["counts"]["verified_solver_bytes"] == 951774824, "solver inventory totals")
    check(len(a["rollouts"]) == 291 and a["counts"]["rollouts_isolated"] + a["counts"]["rollouts_realistic"] == 291, "rollout conservation")
    stages = {s["stage_id"]: s for s in a["stages"]}
    check(len(stages) == len(a["stages"]) == 100, "100 unique stages")
    check(all(s["rollouts"] > 0 for s in stages.values()), "every stage observed")
    check(sum(s["rollouts"] for s in stages.values()) == 291, "stage/rollout sum")
    check(all(not s["exception_present"] for s in stages.values()), "no stage exceptions")
    rollouts = {r["sha256"] for r in a["rollouts"]}
    check(all(c["rollout_sha256"] in rollouts and c["stage_id"] in stages for c in a["candidates"]), "candidate binding")
    check(len({c["id"] for c in a["candidates"]}) == len(a["candidates"]), "unique candidate coordinates")
    retrievals = a["connected_search_retrievals"]
    check(len(retrievals) == 70 and a["counts"]["duplicate_tool_call_ids"] == 0, "70 distinct search call IDs")
    check(all(r["track"] == "isolated" for r in retrievals), "connected search condition")
    check(all(r["return_record_sha256"] and r["rollout_sha256"] in rollouts for r in retrievals), "paired hashed search returns")
    check(a["connected_search_classification_counts"] == {"visible_external_text_returned": 57, "error_only_visible_return": 11, "tool_error_no_content": 1, "external_return_not_printed_or_unavailable": 1}, "search return distinctions")
    check(sum(a["connected_search_classification_counts"].values()) == len(retrievals), "search return conservation")
    affected = f["isolated_condition"]["affected_stages"]
    check(len(affected) == 5 and sum(s["call_count"] for s in affected) == 70, "five affected stages")
    check({s["stage_id"] for s in affected} == set(a["connected_search_affected_stage_ids"]), "affected-stage join")
    check(all(s["return_classifications"].get("visible_external_text_returned", 0) > 0 for s in affected), "each affected stage received external text")
    check(f["isolated_condition"]["classification"] == "invalid_as_closed_book_or_benchmark_compliant_isolated_condition", "no clean isolated interpretation")
    check(len(a["dft"]) == 2 and sum(len(d["cleanup_records"]) for d in a["dft"]) == 8, "DFT phase count")
    check(all(d["within_deadline"] and d["budget_decreases_without_reset"] for d in a["dft"]), "cumulative deadline observed")
    check(all(d["total_wall_timeout_sec"] == d["monotonic_deadline_delta"] == 72000 for d in a["dft"]), "deadline metadata")
    check(all(not d["parent_exception_present"] and d["all_stages_no_exception"] for d in a["dft"]), "DFT exceptions absent")
    check(all(c["solver_phase_outcome"] == "completed" and c["container_pid1_preserved"] and not c["remaining_live_post_baseline"] for d in a["dft"] for c in d["cleanup_records"]), "cleanup observations")
    check(all(d["parent_verifier_environment_mode"] is None for d in a["dft"]), "null mode field preserved")
    check(all(not x["in_original_solver_freeze"] for x in a["guard_metadata_hashes"]), "new metadata hashes not misrepresented as old freeze")
    check(a["counts"]["encrypted_reasoning_entries"] == 4560 and a["counts"]["nonempty_reasoning_summaries"] == 0, "opaque reasoning disclosed")
    check(a["encrypted_marker_record_counts"]["agent_message"] == 1712 and a["encrypted_marker_record_counts"]["function_call"] == 1722, "opaque communication disclosed")
    check(f["grading_reference_and_feedback"]["not_a_noninterference_proof"], "bounded conclusion")
    check(f["grading_reference_and_feedback"]["realistic_public_benchmark_context"]["classification"] == "incidental_benchmark_context_exposure_without_observed_task_answer", "benchmark exposure retained")
    serialized = json.dumps([a, f], sort_keys=True)
    check(not any(s in serialized for s in ["/home/", "/tmp/", "file://", "gAAAAA", "https://", "http://", "creator_account_id", "creator_user_id"]), "no raw/private/remote payloads exported")
    check(not any(re.search(r'"' + key + r'"\s*:', serialized) for key in ["input", "output", "arguments", "content", "encrypted_content", "base_instructions"]), "no raw trajectory fields exported")
    check(digest(ROOT.parents[1] / "PhysProof/Validation/TheoPhysEvalGPT6Test.lean") == "753ddacc4d69b90ccf6818336b6f0b420b6e0a293bc63ccb5abb4a33fe268c34", "Lean source unchanged")
    print(json.dumps({"portable_checks_passed": checks, "screening_sha256": digest(ROOT / "postfreeze-trajectory-audit.json"), "findings_sha256": digest(ROOT / "postfreeze-trajectory-findings.json")}, indent=2))


if __name__ == "__main__":
    main()
