"""Bind public appendix identities to released solver inputs, never grader data."""

import argparse
import hashlib
import json
import re
import tomllib
import unicodedata
from pathlib import Path

PIN = "6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d"
DATASET = "https://huggingface.co/datasets/RameshChandra1/TheoPhysEval"

# Reviewed identity matches, supported by scientific prompt cues below. A6 is
# the sole grouped task; its declared ordered stage names are checked verbatim.
MATCHES = [
    ("A1a", "boundary-layer-perturbations", None, "free stream velocity"),
    ("A1b", "autonomous-de", None, "autonomous differential equation"),
    ("A1c", "inertial-particle-attractors", None, "co-rotating vortices"),
    ("A1d", "radiation-damping", None, "ordinary Maxwell electrodynamics"),
    ("A1e", "electrodynamics-modified-propagator", None, "two moving charges"),
    ("A2a", "theta-logistics", None, "environmental noise"),
    ("A2b", "cross-feeding", None, "microbial species"),
    ("A2c", "random-excursion-minimum", None, "simple random walk"),
    ("A2d", "three-hole-minimax", None, "3 labelled holes"),
    ("A2e", "bacteriophage-competition", None, "two types of bacteriophage"),
    ("A3a", "sllod-thermostat", None, "Gaussian thermostatted SLLOD"),
    ("A3b", "glass-strain-freezing-threshold", None, "energy basins in a glass"),
    ("A3c", "cyclic-shear-steady-state", None, "stochastic mesostate model"),
    ("A4a", "chiral-susceptibilities", None, "Grassmann-valued fermion fields"),
    ("A4b", "three-state-correlations", None, "quantum many-body system"),
    ("A4c", "hubbard-imaginary-time", None, "repulsive Hubbard model"),
    ("A5a", "fermion-parity-pump", None, "class D fermionic systems"),
    ("A5b", "partial-symmetry-breaking", None, "three-dimensional lattice"),
    ("A5c", "maple-leaf-dirac-nodes", None, "spinon ansatz"),
    ("A5d", "maple-leaf-chern-number", None, "Chern number"),
    ("A5e", "maple-leaf-exact-diagonalization", None, "Heisenberg Hamiltonian"),
    ("A6a", "all-electron-to-crystal", "all-electron-atomic-solver", "all-electron atomic structure solver"),
    ("A6b", "all-electron-to-crystal", "norm-conserving-pseudopotentials", "pseudopotentials for boron and magnesium"),
    ("A6c", "all-electron-to-crystal", "separable-pseudopotential-ghosts", "ghost state"),
    ("A6d", "all-electron-to-crystal", "plane-wave-crystal-scf", "crystal supplied as"),
    ("A7a", "chern-simons-beta-function", None, "matter theory with gauge group"),
    ("A7b", "dynamical-soft-vacuum", None, "massless scalar QED"),
    ("A7c", "simultaneous-triple-soft-photons", None, "componentwise conjugate"),
    ("A7d", "schur-index-mlde", None, "accessory"),
    ("A7e", "seiberg-duality-13-node", None, "quiver gauge theory"),
    ("A7f", "seiberg-duality-14-node", None, "quiver gauge theory"),
    ("A7g", "seiberg-duality-12-node", None, "quiver gauge theory"),
    ("A8a", "axion-dielectric-conversion", None, "dielectric medium"),
    ("A8b", "tetraquark-lorentz-structures", None, "axial-vector"),
    ("A9a", "dispersion-pi-series", None, "Euler beta function"),
    ("A9b", "hidden-zero-constraints", None, "Gegenbauer partial-wave"),
    ("A9c", "double-trace-tropical-uv", None, "Tropicalization"),
    ("A9d", "overlapping-two-loop-subdivergences", None, "two-loop two-point"),
    ("A9e", "nested-consecutive-triple-soft", None, "iterated Laurent coefficient"),
    ("A10a", "interface-transmission", None, "holographic conformal interface"),
    ("A10b", "radion-effective-action", None, "Randall"),
    ("A10c", "interface-entanglement", None, "conformal vacuum"),
    ("A10d", "black-string-page-time", None, "black-string background"),
    ("A10e", "geometric-entropy-flow", None, "four spacetime dimensions"),
    ("A11a", "topological-near-horizons", None, "Bertotti"),
    ("A11b", "iib-flux-scale-separation", None, "homogeneous internal"),
    ("A11c", "hyperbolic-compactification", None, "Einstein Hilbert gravity"),
    ("A11d", "iib-euclidean-wormholes", None, "Euclidean type IIB"),
    ("A11e", "bondi-mass-fluctuations", None, "vacuum fluctuations"),
    ("A11f", "microstate-scalar-spectrum", None, "microstate solution"),
]


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def normalize(text):
    return " ".join(re.findall(r"[a-z0-9]+", unicodedata.normalize("NFKC", text).lower()))


def public_sections(text):
    # Restrict identity matching to Appendix A, explicitly excluding Appendix B.
    lines = text.split("\n")
    start = next(i for i, line in enumerate(lines) if "Appendix A: Problem collection" in line)
    end = next(i for i, line in enumerate(lines[start:], start) if "Appendix B: Solutions" in line)
    found, boundaries, section = [], [end], None
    for i in range(start + 1, end):
        s = re.match(r"^\s{10,}(\d{1,2})\.\s{2,}(.+?)\s*$", lines[i])
        if s:
            section = s[1]
            boundaries.append(i)
        m = re.match(r"^\s{10,}([a-g])\.\s{2,}(.+?)\s*$", lines[i])
        if m:
            found.append(("A" + section + m[1], i, m[2]))
            boundaries.append(i)
    assert len(found) == 50
    result = {}
    for pid, i, title in found:
        j = min(k for k in boundaries if k > i)
        section_text = "\n".join(lines[i:j]) + "\n"
        result[pid] = {"title": title, "heading_line": i + 1, "last_line": j,
                       "section_sha256": digest(section_text.encode()), "text": section_text}
    return result


def build(snapshot, paper_path, ledger_path):
    paper_raw = paper_path.read_bytes()
    paper = public_sections(paper_raw.decode())
    ledger_raw = ledger_path.read_bytes()
    ledger = json.loads(ledger_raw)
    identities = [{k: r[k] for k in ["id", "title", "theme"]} for r in ledger["rows"]]
    assert len(identities) == 50 and {r["id"] for r in identities} == set(paper)
    for row in identities:
        assert normalize(row["title"]) == normalize(paper[row["id"]]["title"])
    sources = {}

    def read_allowed(relative):
        # This helper accepts only metadata and solver instruction paths.
        relative = Path(relative)
        assert relative.parts[0] in ["tasks", "tasks-isolated"]
        assert relative.name in ["task.toml", "instruction.md"]
        assert not any(p in ["tests", "solution", "solutions", "grader_tools", "docs"] for p in relative.parts)
        raw = (snapshot / relative).read_bytes()
        metadata = snapshot / ".cache/huggingface/download" / (str(relative) + ".metadata")
        meta_raw = metadata.read_bytes()
        revision, etag, *_ = meta_raw.decode().splitlines()
        assert revision == PIN, relative
        git_blob = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
        assert etag == git_blob, relative
        sources[str(relative)] = {
            "path": str(relative), "bytes": len(raw), "sha256": digest(raw),
            "hf_download_metadata_sha256": digest(meta_raw),
            "recorded_revision": revision, "git_blob_sha1": git_blob,
        }
        return raw

    configurations = {}
    for track in ["tasks", "tasks-isolated"]:
        tasks = [p for p in sorted((snapshot / track).iterdir())
                 if p.is_dir() and (p / "task.toml").is_file()]
        assert len(tasks) == 47
        for task in tasks:
            rel = task.relative_to(snapshot) / "task.toml"
            configurations[(track, task.name)] = tomllib.loads(read_allowed(rel).decode())
    rows = []
    for pid, task_name, step_name, cue in MATCHES:
        section = paper[pid]
        assert normalize(cue) in normalize(section["text"]), (pid, "paper cue", cue)
        row = {"paper_id": pid, "paper_title": section["title"],
               "paper_heading_line": section["heading_line"], "paper_section_last_line": section["last_line"],
               "paper_section_sha256": section["section_sha256"],
               "matching_cue": cue, "ambiguity": None, "tracks": {}}
        raw_prompts = []
        for folder, label, suffix in [("tasks", "realistic", ""), ("tasks-isolated", "isolated", "-isolated")]:
            directory = task_name + suffix
            cfg = configurations[(folder, directory)]
            steps = [s["name"] for s in cfg.get("steps", [])]
            assert (step_name in steps) if step_name else not steps
            number = steps.index(step_name) + 1 if step_name else 1
            rel = Path(folder) / directory
            instruction = rel / "steps" / step_name / "instruction.md" if step_name else rel / "instruction.md"
            raw = read_allowed(instruction)
            raw_prompts.append(raw)
            assert normalize(cue) in normalize(raw.decode()), (pid, label, "released cue", cue)
            row["tracks"][label] = {
                "task_directory": str(rel), "stage_name": step_name, "stage_index": number,
                "stage_identity": directory + ("/" + step_name if step_name else ""),
                "instruction_path": str(instruction), "instruction_sha256": digest(raw),
                "task_metadata_path": str(rel / "task.toml"),
                "task_metadata_sha256": sources[str(rel / "task.toml")]["sha256"],
                "source_url": DATASET + "/blob/" + PIN + "/" + str(instruction),
            }
        assert raw_prompts[0] == raw_prompts[1], pid
        row["track_instructions_byte_identical"] = True
        if pid in ["A7e", "A7f", "A7g"]:
            ranks = re.search(r"R_1\s*=\s*\\begin\{pmatrix\}(.*?)\\end\{pmatrix\}", raw_prompts[0].decode(), re.S)
            assert ranks
            released_ranks = re.findall(r"\d+", ranks[1])
            public_ranks = re.search(r"Ranks A:\s*R1\s*=\s*([^\n]+)", section["text"])
            assert public_ranks
            public_ranks = re.findall(r"\d+", public_ranks[1])
            expected_n = {"A7e": 13, "A7f": 14, "A7g": 12}[pid]
            assert released_ranks == public_ranks and len(released_ranks) == expected_n
            row["quiver_disambiguation"] = {"rank_A_entry_count": expected_n,
                "paper_and_released_rank_A_equal": True,
                "canonical_rank_A_sha256": digest(json.dumps(released_ranks).encode())}
        rows.append(row)
    assert len(sources) == 194  # 94 task.toml plus 100 instruction.md files.
    expected_order = [m[2] for m in MATCHES if m[2]]
    for folder, label, suffix in [("tasks", "realistic", ""), ("tasks-isolated", "isolated", "-isolated")]:
        actual = set()
        for (track, directory), cfg in configurations.items():
            if track != folder:
                continue
            steps = [s["name"] for s in cfg.get("steps", [])]
            actual.update((directory, step) for step in steps or [None])
        mapped = {(Path(r["tracks"][label]["task_directory"]).name, r["tracks"][label]["stage_name"]) for r in rows}
        assert actual == mapped and len(actual) == 50
        assert [s["name"] for s in configurations[(folder, "all-electron-to-crystal" + suffix)]["steps"]] == expected_order
    return {
        "schema_version": 1, "author": "GPT-6-Astra through Codex", "release_revision": PIN,
        "dataset_url": DATASET, "paper_url": "https://arxiv.org/pdf/2610.16733v1",
        "source_binding": {"paper_text_sha256": digest(paper_raw),
            "ledger_sha256_at_mapping_time": digest(ledger_raw),
            "ledger_identity_projection_sha256": digest(json.dumps(identities, ensure_ascii=False, sort_keys=True).encode()),
            "ledger_identity_projection": identities,
            "release_evidence": "Every allowed file's HF download metadata records the pin and its Git blob matches the recorded etag"},
        "counts": {"tasks_per_track": 47, "stages_per_track": 50, "paper_problems": 50,
                   "allowed_release_inputs_hashed": 194, "byte_identical_track_prompt_pairs": 50,
                   "ambiguous_matches": 0},
        "scope": "Identity mapping only; paper summaries are not asserted byte-equivalent to released prompts. No grading or success claim.",
        "allowed_inputs": list(sources.values()), "rows": rows,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--snapshot", type=Path, required=True)
    parser.add_argument("--paper", type=Path, required=True)
    parser.add_argument("--ledger", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    mapping = build(args.snapshot, args.paper, args.ledger)
    with args.output.open("x") as stream:
        json.dump(mapping, stream, indent=2, ensure_ascii=False)
        stream.write("\n")
    print(json.dumps(mapping["counts"], indent=2))


if __name__ == "__main__":
    main()
