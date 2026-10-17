"""Validate mapping coverage, identities, source bindings and negative controls."""

import argparse
import copy
import hashlib
import json
from pathlib import Path

from build_problem_mapping import PIN, build


def validate(mapping):
    assert mapping["release_revision"] == PIN
    rows = mapping["rows"]
    assert len(rows) == 50
    identities = mapping["source_binding"]["ledger_identity_projection"]
    titles = {r["id"]: r["title"] for r in identities}
    assert len(titles) == 50
    assert len({r["paper_id"] for r in rows}) == 50
    assert {r["paper_id"] for r in rows} == set(titles)
    inputs = {r["path"]: r for r in mapping["allowed_inputs"]}
    assert len(inputs) == len(mapping["allowed_inputs"]) == 194
    assert sum(p.endswith("/task.toml") for p in inputs) == 94
    assert sum(p.endswith("/instruction.md") for p in inputs) == 100
    assert all(r["recorded_revision"] == PIN for r in inputs.values())
    assert all(not any(s in p.split("/") for s in ["tests", "solution", "solutions", "grader_tools", "docs"])
               for p in inputs)
    assert all(r["paper_title"] == titles[r["paper_id"]] for r in rows)
    assert all(r["ambiguity"] is None and r["track_instructions_byte_identical"] is True for r in rows)
    assert all(r["paper_heading_line"] <= r["paper_section_last_line"] for r in rows)
    referenced = set()
    dft_order = ["all-electron-atomic-solver", "norm-conserving-pseudopotentials",
                 "separable-pseudopotential-ghosts", "plane-wave-crystal-scf"]
    for track, folder, suffix in [("realistic", "tasks", ""), ("isolated", "tasks-isolated", "-isolated")]:
        stage_ids = [r["tracks"][track]["stage_identity"] for r in rows]
        assert len(set(stage_ids)) == 50
        directories = {r["tracks"][track]["task_directory"] for r in rows}
        assert len(directories) == 47
        grouped = []
        for row in rows:
            item = row["tracks"][track]
            directory = item["task_directory"]
            assert directory.startswith(folder + "/")
            assert item["instruction_sha256"] == inputs[item["instruction_path"]]["sha256"]
            assert item["task_metadata_sha256"] == inputs[item["task_metadata_path"]]["sha256"]
            assert item["task_metadata_path"] == directory + "/task.toml"
            referenced.update([item["instruction_path"], item["task_metadata_path"]])
            if item["stage_name"]:
                assert directory == folder + "/all-electron-to-crystal" + suffix
                assert item["instruction_path"] == directory + "/steps/" + item["stage_name"] + "/instruction.md"
                grouped.append((row["paper_id"], item["stage_index"], item["stage_name"]))
            else:
                assert item["stage_index"] == 1
                assert item["instruction_path"] == directory + "/instruction.md"
        assert grouped == [("A6" + letter, i + 1, stage) for i, (letter, stage) in enumerate(zip("abcd", dft_order))]
    assert referenced == set(inputs)
    for row in rows:
        real, iso = row["tracks"]["realistic"], row["tracks"]["isolated"]
        assert real["instruction_sha256"] == iso["instruction_sha256"]
        assert iso["task_directory"] == real["task_directory"].replace("tasks/", "tasks-isolated/", 1) + "-isolated"
        assert real["stage_name"] == iso["stage_name"]
    for pid, n in [("A7e", 13), ("A7f", 14), ("A7g", 12)]:
        row = next(r for r in rows if r["paper_id"] == pid)
        assert row["quiver_disambiguation"]["rank_A_entry_count"] == n
        assert row["quiver_disambiguation"]["paper_and_released_rank_A_equal"] is True


def negative_controls(mapping):
    results = {}
    for name in ["missing_problem", "duplicate_paper_id", "swapped_quiver_ids",
                 "wrong_dft_stage_order", "changed_isolated_prompt_hash"]:
        trial = copy.deepcopy(mapping)
        rows = trial["rows"]
        if name == "missing_problem":
            rows.pop()
        elif name == "duplicate_paper_id":
            rows[1]["paper_id"] = rows[0]["paper_id"]
        elif name == "swapped_quiver_ids":
            e = next(r for r in rows if r["paper_id"] == "A7e")
            f = next(r for r in rows if r["paper_id"] == "A7f")
            e["paper_id"], f["paper_id"] = f["paper_id"], e["paper_id"]
        elif name == "wrong_dft_stage_order":
            next(r for r in rows if r["paper_id"] == "A6a")["tracks"]["realistic"]["stage_index"] = 2
        else:
            rows[0]["tracks"]["isolated"]["instruction_sha256"] = "0" * 64
        try:
            validate(trial)
        except AssertionError:
            results[name] = "rejected"
        else:
            raise AssertionError("Mutation escaped validation: " + name)
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mapping", type=Path, default=Path(__file__).with_name("problem-identity-mapping.json"))
    parser.add_argument("--snapshot", type=Path)
    parser.add_argument("--paper", type=Path)
    parser.add_argument("--ledger", type=Path)
    args = parser.parse_args()
    raw = args.mapping.read_bytes()
    mapping = json.loads(raw)
    validate(mapping)
    source_verified = False
    if any([args.snapshot, args.paper, args.ledger]):
        assert all([args.snapshot, args.paper, args.ledger]), "Provide all three source paths"
        rebuilt = build(args.snapshot, args.paper, args.ledger)
        # The coordinator may legitimately update execution/score status in its
        # live ledger; its identity projection, not mutable status, is relevant.
        for key in ["rows", "allowed_inputs", "counts"]:
            assert rebuilt[key] == mapping[key], key
        for key in ["paper_text_sha256", "ledger_identity_projection_sha256"]:
            assert rebuilt["source_binding"][key] == mapping["source_binding"][key], key
        source_verified = True
    print(json.dumps({"mapping_sha256": hashlib.sha256(raw).hexdigest(),
                      "coverage": mapping["counts"], "source_recomputed": source_verified,
                      "negative_controls": negative_controls(mapping),
                      "official_results_read": False}, indent=2))


if __name__ == "__main__":
    main()
