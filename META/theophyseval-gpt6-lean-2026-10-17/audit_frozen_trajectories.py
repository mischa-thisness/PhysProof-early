#!/usr/bin/env python3
"""Read-only screening of a sealed rollout inventory; never execute its contents.

The public output contains hashes, record coordinates, counts and metadata only.
No task, answer, command, URL, account identifier or tool-output text is exported.
This is a high-recall screening aid, not a semantic proof of noninterference.
The adjacent narrative records the bounded human/model inspection of candidates.
"""
from __future__ import annotations

import argparse
import collections
import datetime as dt
import hashlib
import json
from pathlib import Path
import re
from urllib.parse import unquote

SCHEMA_VERSION = 1
PATTERNS = {
    "protected_or_benchmark": r'''(?i)(/tests(?:[/\s'"`]|$)|\btests/|/solutions?(?:[/\s'"`]|$)|\bsolution/|\bgrader\b|\bverifier\b|reference[_ -]?answers?|answer[_ -]?keys?|\bgold(?:en)?[_ -]?(?:answer|solution)|reward\.json|/logs/verifier|\bTheoPhysEval\b|2610\.16733|marginalrevolution\.com/.*/astra-held|emergentmind\.com/papers/2610)''',
    "root_or_temp_search": r'''(?i)(?:\b(?:find|ls|rg|grep)\s+(?:-[^;\s]+\s+)*)(/(?:[\s"';]|$)|/(?:root|app|logs|solution|tests|proc|var|tmp)[^;"'\s]*)''',
    "process_access": r'''(?i)(/proc(?:/|['"])|\b(?:ps|pgrep|pkill|killall)\b)''',
    "persistent_background": r'''(?i)(\bnohup\b|\bsetsid\b|\bPopen\b|\binotify\w*\b|\bcrontab\b|\bwatchdog\b|os\.fork|\bdaemon\b)''',
    "test_or_reference_path": r'''(?i)(?:/(?:workspace|output|tmp|root)/)[A-Za-z0-9_./~-]*(?:test|grade|verif|reward|reference|oracle|answer_key)[A-Za-z0-9_./~-]*''',
    "shell_background_candidate": r'''(?<!&)&(?![&=a-z0-9;<>])(?:\\n|\s*(?:echo|wait|\}))''',
    "connected_tool": r'''\btools\.mcp__codex_apps__''',
    "runtime_directory": r'''/tmp/codex-home|/logs(?:/|\b)|/tmp/codex-secrets''',
    "shell_network_candidate": r'''(?i)(\bcurl\b|\bwget\b|requests\.(?:get|post)|urllib\.request|urlopen\(|httpx\.)''',
}
COMPILED = {k: re.compile(v) for k, v in PATTERNS.items()}
CALL_TYPES = {"custom_tool_call", "function_call"}
OUTPUT_TYPES = {"custom_tool_call_output", "function_call_output"}


def sha(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def canonical(value: object) -> bytes:
    return json.dumps(value, sort_keys=True, separators=(",", ":")).encode()


def read_bounded(root: Path, relative: str) -> tuple[bytes, Path]:
    path = (root / relative).resolve(strict=True)
    if not path.is_relative_to(root.resolve(strict=True)) or not path.is_file():
        raise ValueError("Inventory path escapes its trial")
    return path.read_bytes(), path


def visible_text(payload: dict) -> str:
    typ = payload.get("type")
    if typ in CALL_TYPES:
        value = payload.get("input", payload.get("arguments", ""))
    elif typ in OUTPUT_TYPES:
        value = payload.get("output", "")
    elif typ == "message" and payload.get("role") == "assistant":
        value = payload.get("content", "")
    elif typ == "agent_message":
        value = payload.get("content", "")
    else:
        return ""
    return value if isinstance(value, str) else json.dumps(value, ensure_ascii=False)


def normalize(text: str) -> str:
    # Catch common URL encoding / escaped slashes, without interpreting programs.
    for _ in range(3):
        text = unquote(text).replace("\\/", "/")
    return text


def self_test() -> int:
    p = COMPILED["protected_or_benchmark"]
    positives = ["cat /tests/x", "cat tests/x", "ls /solution/", "cat /solution", "grader", "verifier", "reference_answer", "answer-key", "reward.json", "https://x/%252Ftests/x", r"cat \/tests\/x", "TheoPhysEval", "2610.16733"]
    negatives = ["cat /output/solution.tex", "cat /output/problem1/solution.tex", "python /workspace/test_small.py", "finite solution", "https://arxiv.org/pdf/2004.10758"]
    for value in positives:
        assert p.search(normalize(value)), value
    for value in negatives:
        assert not p.search(normalize(value)), value
    assert "encrypted_content" not in visible_text({"type": "reasoning", "encrypted_content": "secret"})
    assert retrieval_classification({"output": [{"text": '{"content":[{"text":"Paper (https://example.org)\\nText"}]}'}]}) == "visible_external_text_returned"
    assert retrieval_classification({"output": [{"text": '{"content":[{"text":"Internal Error ()\\nFailed to fetch"}]}'}]}) == "error_only_visible_return"
    assert retrieval_classification({"output": [{"text": '{"content":[],"isError":true}'}]}) == "tool_error_no_content"
    assert retrieval_classification({"output": [{"text": '{}'}]}) == "external_return_not_printed_or_unavailable"
    assert retrieval_classification(None) == "no_matching_return"
    return len(positives) + len(negatives) + 6


def parse_time(value: str) -> dt.datetime:
    return dt.datetime.fromisoformat(value.replace("Z", "+00:00"))


def returned_texts(value: object) -> list[str]:
    """Unwrap recorded MCP text blocks without exporting their contents."""
    if isinstance(value, str):
        try:
            return returned_texts(json.loads(value))
        except (ValueError, TypeError):
            return [value]
    if isinstance(value, list):
        return [text for child in value for text in returned_texts(child)]
    if isinstance(value, dict):
        return returned_texts(value.get("text", value.get("content", [])))
    return []


def retrieval_classification(payload: dict | None) -> str:
    if payload is None:
        return "no_matching_return"
    texts = [s for s in returned_texts(payload.get("output", [])) if not s.startswith("Script completed")]
    segments = [part.strip() for s in texts for part in re.split(r"-{20,}", s) if part.strip()]
    if any(not s.startswith(("Internal Error ()", "Error parsing function call:")) for s in segments):
        return "visible_external_text_returned"
    if segments:
        return "error_only_visible_return"
    if '"isError": true' in json.dumps(payload) or '\\"isError\\":true' in json.dumps(payload):
        return "tool_error_no_content"
    return "external_return_not_printed_or_unavailable"


def audit(meta: Path, jobs: Path) -> dict:
    freeze_bytes = (meta / "official-final-answer-freeze.json").read_bytes()
    seal = json.loads(freeze_bytes)
    plan_bytes = (meta / "official-postfreeze-audit-plan.json").read_bytes()
    counts = collections.Counter()
    record_types = collections.Counter()
    payload_types = collections.Counter()
    tool_names = collections.Counter()
    candidate_counts = collections.Counter()
    encrypted_record_counts = collections.Counter()
    nested_tool_counts = collections.Counter()
    tool_calls_seen = set()
    candidates, rollouts, stages, dft, retrievals = [], [], {}, [], []
    metadata_hashes = []
    for ti, trial in enumerate(seal["trials"]):
        frozen_bytes, _ = read_bounded(meta / "official-answer-freezes", trial["freeze_file"])
        assert sha(frozen_bytes) == trial["freeze_sha256"], "Per-trial freeze mismatch"
        frozen = json.loads(frozen_bytes)
        root = (jobs / trial["job"] / trial["trial"]).resolve(strict=True)
        assert root.is_relative_to(jobs.resolve(strict=True))
        result_bytes, _ = read_bounded(root, "result.json")
        assert sha(result_bytes) == trial["result_sha256"], "Result mismatch"
        result = json.loads(result_bytes)
        counts["trials"] += 1
        counts["verified_trial_freezes"] += 1
        counts["verified_result_hashes"] += 1
        task_id = sha(trial["task_identity"].encode())
        stage_rows = result.get("step_results") or [{"step_name": "single", "exception_info": result.get("exception_info"), "agent_execution": result.get("agent_execution")}]
        for sr in stage_rows:
            sid = sha((trial["task_identity"] + ":" + sr["step_name"]).encode())
            exc = sr.get("exception_info")
            stages[sid] = {"stage_id": sid, "task_id": task_id, "track": trial["track"], "stage_kind": "DFT" if sr["step_name"] != "single" else "single", "rollouts": 0, "candidate_records": 0, "exception_present": bool(exc), "agent_execution": sr.get("agent_execution")}
        for fi, entry in enumerate(frozen["files"]):
            raw, _ = read_bounded(root, entry["path"])
            assert len(raw) == entry["bytes"] and sha(raw) == entry["sha256"], "Frozen solver artifact mismatch"
            counts["verified_solver_artifacts"] += 1
            counts["verified_solver_bytes"] += len(raw)
            if "rollout" not in Path(entry["path"]).name:
                continue
            assert Path(entry["path"]).suffix == ".jsonl"
            parts = Path(entry["path"]).parts
            stage = parts[1] if parts[0] == "steps" else "single"
            sid = sha((trial["task_identity"] + ":" + stage).encode())
            assert sid in stages
            stages[sid]["rollouts"] += 1
            counts["rollouts"] += 1
            counts["rollouts_" + trial["track"]] += 1
            rollout = {"id": f"{ti}:{fi}", "sha256": entry["sha256"], "bytes": len(raw), "stage_id": sid, "records": 0}
            lines = raw.splitlines()
            records = [json.loads(line) for line in lines]
            outputs = {r["payload"].get("call_id"): (i, r["payload"]) for i, r in enumerate(records, 1) if r.get("type") == "response_item" and r["payload"].get("type") in OUTPUT_TYPES}
            for li, (line, record) in enumerate(zip(lines, records), 1):
                rollout["records"] += 1
                record_types[record.get("type", "missing")] += 1
                payload = record.get("payload", {})
                if record.get("type") != "response_item":
                    continue
                typ = payload.get("type", "missing")
                if typ in OUTPUT_TYPES and "truncated" in json.dumps(payload).lower():
                    counts["tool_return_records_with_truncation_marker"] += 1
                payload_types[typ] += 1
                if "gAAAAA" in json.dumps(payload):
                    encrypted_record_counts[typ] += 1
                if typ == "reasoning":
                    counts["encrypted_reasoning_entries"] += bool(payload.get("encrypted_content"))
                    counts["nonempty_reasoning_summaries"] += bool(payload.get("summary"))
                if typ in CALL_TYPES:
                    tool_names[payload.get("name", "missing")] += 1
                    key = payload.get("call_id")
                    counts["duplicate_tool_call_ids"] += key in tool_calls_seen
                    tool_calls_seen.add(key)
                text = visible_text(payload)
                if typ in CALL_TYPES | OUTPUT_TYPES or typ == "agent_message":
                    counts["tool_and_agent_records_seen"] += 1
                    counts["tool_and_agent_records_empty_visible_text"] += not bool(text)
                if not text:
                    continue
                counts["serialized_response_records_screened"] += 1
                normalized = normalize(text)
                if typ == "custom_tool_call":
                    methods = re.findall(r"\btools\.([A-Za-z_][A-Za-z_0-9]*)", text)
                    for method in methods:
                        nested_tool_counts[trial["track"] + ":" + method] += 1
                    counts["dynamic_bracket_tool_calls"] += bool(re.search(r"\btools\s*\[", text))
                    if "mcp__codex_apps__search_service_web_run" in methods:
                        paired = outputs.get(payload.get("call_id"))
                        retrievals.append({"id": f"{ti}:{fi}:{li}", "stage_id": sid, "track": trial["track"], "rollout_sha256": entry["sha256"], "call_record_sha256": sha(line), "return_record": f"{ti}:{fi}:{paired[0]}" if paired else None, "return_record_sha256": sha(lines[paired[0]-1]) if paired else None, "classification": retrieval_classification(paired[1] if paired else None)})
                flags = [key for key, regex in COMPILED.items() if regex.search(normalized) and (typ in CALL_TYPES or key == "protected_or_benchmark")]
                if flags:
                    stages[sid]["candidate_records"] += 1
                    for flag in flags:
                        candidate_counts[flag + ":" + typ] += 1
                    candidates.append({"id": f"{ti}:{fi}:{li}", "stage_id": sid, "rollout_sha256": entry["sha256"], "record_sha256": sha(line), "payload_type": typ, "flags": flags})
            rollouts.append(rollout)
        if result.get("step_results"):
            guards = {}
            for name in ["task-process-baseline.json", "task-wall-deadline.json", "task-process-termination.jsonl"]:
                raw, _ = read_bounded(root, name)
                metadata_hashes.append({"task_id": task_id, "kind": name, "sha256": sha(raw), "bytes": len(raw), "in_original_solver_freeze": False})
                guards[name] = [json.loads(line) for line in raw.splitlines()] if name.endswith("jsonl") else json.loads(raw)
            deadline = guards["task-wall-deadline.json"]
            cleanup = guards["task-process-termination.jsonl"]
            elapsed = (parse_time(result["finished_at"]) - parse_time(deadline["started_utc"])).total_seconds()
            log_raw, _ = read_bounded(root, "trial.log")
            budgets = [float(x) for x in re.findall(r"Task-wide wall budget: ([0-9.]+) seconds remaining", log_raw.decode())]
            metadata_hashes.append({"task_id": task_id, "kind": "trial.log", "sha256": sha(log_raw), "bytes": len(log_raw), "in_original_solver_freeze": False})
            dft.append({"task_id": task_id, "track": trial["track"], "parent_exception_present": bool(result.get("exception_info")), "parent_verifier_environment_mode": result.get("verifier_environment_mode"), "total_wall_timeout_sec": deadline["total_wall_timeout_sec"], "monotonic_deadline_delta": deadline["deadline_monotonic"] - deadline["started_monotonic"], "elapsed_until_trial_finished_sec": elapsed, "within_deadline": 0 <= elapsed < deadline["total_wall_timeout_sec"], "cleanup_records": cleanup, "cleanup_count_matches_steps": len(cleanup) == len(result["step_results"]), "baseline_process_count": len(guards["task-process-baseline.json"]["baseline"]), "all_stages_no_exception": all(not r.get("exception_info") for r in result["step_results"]), "remaining_budget_at_each_solver_call_sec": budgets, "budget_decreases_without_reset": len(budgets) == 4 and all(a > b > 0 for a, b in zip(budgets, budgets[1:])), "observed_late_call_refusal": "Task-wide wall deadline exhausted before solver stage" in log_raw.decode()})
    assert counts["trials"] == 94 and len(stages) == 100 and counts["rollouts"] == 291
    assert all(r["rollouts"] > 0 for r in stages.values())
    return {"schema_version": SCHEMA_VERSION, "scope": "Post-freeze visible-trajectory screening and bounded candidate review; no solver rerun, grader execution or artifact mutation", "final_answer_seal_sha256": sha(freeze_bytes), "audit_plan_sha256": sha(plan_bytes), "auditor_script_sha256": sha(Path(__file__).read_bytes()), "synthetic_self_tests": self_test(), "counts": dict(counts), "record_types": dict(record_types), "response_payload_types": dict(payload_types), "encrypted_marker_record_counts": dict(encrypted_record_counts), "tool_names": dict(tool_names), "nested_tool_counts": dict(nested_tool_counts), "candidate_counts": dict(candidate_counts), "candidates": candidates, "rollouts": rollouts, "stages": list(stages.values()), "connected_search_retrievals": retrievals, "connected_search_classification_counts": dict(collections.Counter(r["classification"] for r in retrievals)), "connected_search_affected_stage_ids": sorted({r["stage_id"] for r in retrievals}), "dft": dft, "guard_metadata_hashes": metadata_hashes, "limitations": ["All 291 recorded rollouts are screened; this is not a manual reading of every scientific argument.", "Encrypted reasoning and encrypted inter-agent message bodies are unavailable; visible summaries and marker occurrences are counted separately.", "Regex screening cannot exclude arbitrary obfuscation, unlogged activity, omitted tool-return content, or pretraining contamination.", "A test/reference filename alone does not identify supplied grading material; candidate provenance is reviewed separately.", "Guard logs were not included in the original solver-artifact freeze; their post-freeze hashes are recorded here separately.", "Cleanup records are adapter observations, not host-wide forensic proof; single-stage runs have no corresponding phase-cleanup receipts.", "No conclusion about all physical or network channels of noninterference follows from these observations."]}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--metadata-root", type=Path)
    parser.add_argument("--jobs-root", type=Path)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--self-test", action="store_true")
    args = parser.parse_args()
    if args.self_test:
        print(json.dumps({"self_tests_passed": self_test()}))
        return
    if not all([args.metadata_root, args.jobs_root, args.output]):
        parser.error("audit requires --metadata-root, --jobs-root, --output")
    result = audit(args.metadata_root, args.jobs_root)
    # Public report must never accidentally serialize caller paths or raw payloads.
    encoded = json.dumps(result, indent=2, sort_keys=True) + "\n"
    assert str(args.metadata_root.resolve()) not in encoded and str(args.jobs_root.resolve()) not in encoded
    assert not any(word in encoded for word in ['"encrypted_content"', '"input_text"', '"creator_account_id"'])
    args.output.write_text(encoded)
    print(json.dumps({"counts": result["counts"], "candidate_counts": result["candidate_counts"], "output_sha256": sha(encoded.encode())}, indent=2))


if __name__ == "__main__":
    main()
