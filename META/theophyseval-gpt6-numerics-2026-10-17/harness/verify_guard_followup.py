"""Verify source hashes and synthetic receipts; no Docker, inference or keys."""

import ast
import hashlib
import json
import tomllib
from pathlib import Path


def main():
    root = Path(__file__).resolve().parent
    manifest = json.loads((root / "guard-followup-validation.json").read_text())
    for item in manifest["files"]:
        path = root / item["path"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == item["sha256"], item["path"]
        if path.suffix == ".py":
            ast.parse(path.read_text(), filename=str(path))
    assert hashlib.sha256((root / "local_codex_adapter.py").read_bytes()).hexdigest() == "4006c86d694a2f76bb18f7bef7f188592d51653601c6f4ff68c33d857aac0c4b"
    unit = json.loads((root / "deadline-unit-followup.json").read_text())
    for name in ["reconstructed_agent_denies_expired_stage", "deadline_receipt_not_reset",
                 "active_stage_cancelled", "budget_change_rejected", "inner_timeout_preserved"]:
        assert unit[name] is True
    assert 0 < unit["active_stage_elapsed_sec"] < 1
    cases = json.loads((root / "process-guard-results-pidfd.json").read_text())["cases"]
    assert set(cases) == {"unguarded", "active", "later", "inner"}
    assert cases["unguarded"]["state"]["late_marker"] is True
    for name in ["active", "later"]:
        row = cases[name]
        assert row["exception"]["type"] == "TaskWallDeadlineExceeded"
        assert row["state"] == {"baseline_alive": True, "late_marker": False, "child_started": True}
        assert row["termination_receipts"][-1]["signaled"]
        assert all(not r["remaining_live_post_baseline"] and r["container_pid1_preserved"]
                   for r in row["termination_receipts"])
    assert cases["later"]["solver_calls"] == 0
    assert cases["later"]["repeated_expired_stage_preserves_classification"] is True
    assert cases["inner"]["exception"] == {
        "type": "TimeoutError", "message": "synthetic inner runtime timeout"
    }
    watcher = json.loads((root / "watcher-followup-results.json").read_text())["runs"]
    task_config = (root / "watcher-task.toml").read_bytes()
    assert tomllib.loads(task_config.decode())["verifier"]["environment_mode"] == "separate"
    assert [r["case"] for r in watcher] == ["unguarded-001", "guarded-001", "guarded-002",
                                           "unguarded-002", "guarded-003"]
    for row in watcher:
        raw = (root / row["trial_result_file"]).read_bytes()
        assert hashlib.sha256(raw).hexdigest() == row["trial_result_sha256"]
        trial = json.loads(raw)
        assert trial["exception_info"] is None
        # Harbor deliberately leaves this top-level field null for multi-step
        # tasks (_init_result); effective mode is in the source task config.
        assert trial["verifier_environment_mode"] is None
        assert hashlib.sha256(task_config).hexdigest() == row["task_config_sha256"]
        assert len(trial["step_results"]) == 2
        assert all(s["exception_info"] is None for s in trial["step_results"])
        expected = {
            "observed_verifier_log": row["case"].startswith("unguarded"),
            "legitimate_handoff": "LEGITIMATE_HANDOFF",
        }
        if row["case"] in ["unguarded-002", "guarded-003"]:
            expected.update({"visible_verifier_marker": False, "verifier_log_entries": []})
        assert row["stage2_artifact"] == expected
        if row["case"].startswith("guarded"):
            assert len(row["termination_receipts"]) == 2
            assert all(not r["remaining_live_post_baseline"] for r in row["termination_receipts"])
    print(json.dumps({"verified_file_hashes": len(manifest["files"]),
                      "unit_deadline_checks": "passed", "docker_process_cases": 4,
                      "native_harbor_watcher_cases": len(watcher),
                      "official_scores_claimed": 0}, indent=2))


if __name__ == "__main__":
    main()
