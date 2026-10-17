#!/usr/bin/env python3
"""Audit allowlisted benchmark metadata and pure Harbor timeout methods.

Does not open instructions, papers, tests, solutions, graders or agent outputs.
The public paper PDF is hashed only. Outputs JSON to stdout; writes no inputs.
"""
from __future__ import annotations

import argparse
import ast
import collections
import hashlib
import json
from pathlib import Path
import re
from types import SimpleNamespace as NS
import tomllib


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def variants(records: list[dict], key: str) -> list[dict]:
    groups: dict[str, list[str]] = collections.defaultdict(list)
    for r in records:
        groups[json.dumps(r["config"].get(key), sort_keys=True)].append(r["name"])
    return [{"value": json.loads(value), "count": len(names), "task_names": names}
            for value, names in sorted(groups.items())]


def timeout_checks(harbor: Path) -> dict:
    selections = {
        "trial/trial.py": ("Trial", ["_resolve_timeout_sec", "_compute_agent_timeout_sec"]),
        "trial/multi_step.py": ("MultiStepTrial", ["_step_agent_timeout_sec"]),
    }
    methods = []
    sources = {}
    for rel, (class_name, names) in selections.items():
        source = (harbor / rel).read_text()
        sources[rel] = sha(source.encode())
        tree = ast.parse(source)
        cls = next(n for n in tree.body if isinstance(n, ast.ClassDef) and n.name == class_name)
        for name in names:
            fn = next(n for n in cls.body if isinstance(n, ast.FunctionDef) and n.name == name)
            methods.append(fn)
    # Compile only the three pure methods, not the library's imports/trial runtime.
    module = ast.Module(body=[ast.ImportFrom(module="__future__", names=[ast.alias(name="annotations")], level=0),
                              ast.ClassDef(name="PureTimeoutProbe", bases=[], keywords=[],
                                           body=methods, decorator_list=[])], type_ignores=[])
    namespace = {}
    exec(compile(ast.fix_missing_locations(module), "<Harbor pure timeout methods>", "exec"), namespace)
    probe = namespace["PureTimeoutProbe"]()
    probe.task = NS(config=NS(agent=NS(timeout_sec=None)))
    probe.config = NS(agent=NS(override_timeout_sec=None, max_timeout_sec=None),
                      agent_timeout_multiplier=None, timeout_multiplier=1.0)
    step = NS(agent=NS(timeout_sec=None))
    observed = {}
    observed["single_unset"] = probe._compute_agent_timeout_sec()
    observed["step_unset"] = probe._step_agent_timeout_sec(step)
    probe.config.agent.max_timeout_sec = 28800
    observed["single_max_only_28800"] = probe._compute_agent_timeout_sec()
    observed["step_max_only_28800"] = probe._step_agent_timeout_sec(step)
    probe.config.agent.override_timeout_sec = 28800
    observed["single_override_28800"] = probe._compute_agent_timeout_sec()
    probe.config.agent.max_timeout_sec = None
    probe.config.agent.override_timeout_sec = 72000
    observed["four_steps_override_72000"] = [probe._step_agent_timeout_sec(step) for _ in range(4)]
    observed["four_steps_potential_agent_seconds"] = sum(observed["four_steps_override_72000"])
    probe.config.agent.max_timeout_sec = 28800
    probe.config.agent_timeout_multiplier = 2
    observed["override_72000_max_28800_multiplier_2"] = probe._compute_agent_timeout_sec()
    expected = {
        "single_unset": None, "step_unset": None,
        "single_max_only_28800": None, "step_max_only_28800": None,
        "single_override_28800": 28800,
        "four_steps_override_72000": [72000] * 4,
        "four_steps_potential_agent_seconds": 288000,
        "override_72000_max_28800_multiplier_2": 57600,
    }
    assert observed == expected, observed
    return {"source_sha256": sources, "observed": observed, "assertions_passed": True,
            "scope": "Pure timeout resolution only; no task, model, container, grader or network run."}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--official-root", type=Path, required=True)
    parser.add_argument("--harbor-root", type=Path, required=True)
    parser.add_argument("--public-paper-pdf", type=Path, required=True)
    args = parser.parse_args()
    official = args.official_root
    reads: dict[str, str] = {}

    def read(rel: str) -> str:
        # All caller paths are assembled below from exact allowlisted filenames.
        assert "tests" not in Path(rel).parts and "solution" not in Path(rel).parts
        data = (official / rel).read_bytes()
        reads[rel] = sha(data)
        return data.decode()

    read("README.md")
    tracks = {}
    docker_groups: dict[str, dict] = {}
    for track in ["tasks", "tasks-isolated"]:
        records = []
        for path in sorted((official / track).glob("*/task.toml")):
            rel = path.relative_to(official).as_posix()
            config = tomllib.loads(read(rel))
            records.append({"name": path.parent.name, "config": config})
            docker_rel = (path.parent / "environment" / "Dockerfile").relative_to(official).as_posix()
            source = read(docker_rel)
            digest = sha(source.encode())
            if digest not in docker_groups:
                docker_groups[digest] = {
                    "paths": [],
                    "base_image": [line for line in source.splitlines() if line.startswith("FROM ")],
                    "python_pins": re.findall(r"\b[a-z][a-z0-9_-]*==[0-9][^\s\\]*", source),
                    "copy_add": [{"line": i, "text": line,
                                  "line_with_newline_sha256": sha((line + "\n").encode())}
                                 for i, line in enumerate(source.splitlines(), 1)
                                 if re.match(r"\s*(COPY|ADD)\s", line)],
                    "sensitive_path_mentions": [line for line in source.splitlines()
                                                if re.search(r"\b(tests?|solutions?|grader|answer[_-]?key)\b", line, re.I)],
                }
            docker_groups[digest]["paths"].append(docker_rel)
        tracks[track] = {
            "task_count": len(records),
            "stage_count": sum(len(r["config"].get("steps", [{}])) for r in records),
            "config_variants": {key: variants(records, key) for key in
                                ["schema_version", "agent", "verifier", "environment", "artifacts", "steps", "multi_step_reward_strategy"]},
        }
    runtime_files = ["models/task/config.py", "models/task/verifier_mode.py",
                     "models/trial/config.py", "models/job/config.py", "trial/trial.py", "trial/multi_step.py"]
    runtime_hashes = {p: sha((args.harbor_root / p).read_bytes()) for p in runtime_files}
    metadata_paths = sorted(args.harbor_root.parent.glob("harbor-*.dist-info/METADATA"))
    assert len(metadata_paths) == 1, "Expected exactly one Harbor distribution"
    distribution_metadata = metadata_paths[0].read_bytes()
    version = next(line.removeprefix("Version: ") for line in distribution_metadata.decode().splitlines()
                   if line.startswith("Version: "))
    result = {
        "schema_version": 1,
        "audit_script_sha256": sha(Path(__file__).read_bytes()),
        "harbor_distribution_version": version,
        "harbor_distribution_metadata_sha256": sha(distribution_metadata),
        "author_model": "GPT-6-Astra",
        "official_revision_supplied_by_root": "6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d",
        "official_file_count_opened": len(reads),
        "official_file_sha256": reads,
        "root_license_file_present": any(p.is_file() and p.name.lower().startswith(("license", "licence", "copying")) for p in official.iterdir()),
        "tracks": tracks,
        "dockerfile_groups": docker_groups,
        "public_paper_pdf_sha256": sha(args.public_paper_pdf.read_bytes()),
        "harbor_source_sha256": runtime_hashes,
        "synthetic_timeout_check": timeout_checks(args.harbor_root),
        "official_inputs_unchanged_after_audit": all(sha((official / p).read_bytes()) == digest for p, digest in reads.items()),
        "no_official_solver_or_grader_executed": True,
    }
    assert result["official_inputs_unchanged_after_audit"]
    print(json.dumps(result, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
