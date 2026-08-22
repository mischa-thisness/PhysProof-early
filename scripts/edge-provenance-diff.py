#!/usr/bin/env python3
"""Diff the story against the structure (s879, graph-data arc).

The proof graph carries two independent edge sets:

  * CURATED edges — `blocks:` / `blockedBy:` lists in `@dashboard` headers,
    surfaced via `.sorry-db` nodes. These are the STORY: what the headers
    claim depends on what.
  * REAL edges — the module import DAG (`.module-import-graph.json`,
    regenerated from the source by export-module-import-graph.py). This is
    the STRUCTURE: what actually imports what.

Nobody diffed the sets before. Two finding classes:

  story-without-structure   a curated edge A blockedBy B where A's module
                            has NO transitive import path to B's module.
                            The graph-level twin of template_is_not_a_
                            dependency (s828): a claimed dependency the
                            code does not have.
  structure-without-story   a DIRECT import edge between two node-bearing
                            files with no curated edge in either direction
                            between any of their nodes: undocumented
                            coupling. Reported as counts + top offenders,
                            not per-edge findings (many are legitimately
                            below narrative granularity).

REPORT-FORM, NOT A GATE. Per new_detector_first_run (s751/s851) the first
run measures the detector: findings must be audited against source before
any gate keys on this output. Writes .edge-provenance-diff.json.

Usage:
    python3 scripts/edge-provenance-diff.py [--json] [--self-test]
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
IMPORT_GRAPH = ROOT / ".module-import-graph.json"
OUT = ROOT / ".edge-provenance-diff.json"


def file_to_module(rel: str) -> str:
    """'PhysProof/A/B.lean' -> 'PhysProof.A.B'."""
    if rel.endswith(".lean"):
        rel = rel[: -len(".lean")]
    return rel.replace("/", ".")


def load_curated(sorry_db_path: Path):
    db = json.load(open(sorry_db_path))
    nodes = db.get("nodes", [])
    by_id = {n["id"]: n for n in nodes}
    edges = []  # (dependent_id, dependency_id, source_field)
    for n in nodes:
        for dep in n.get("blockedBy") or []:
            edges.append((n["id"], dep, "blockedBy"))
        for blocked in n.get("blocks") or []:
            if blocked in by_id:
                edges.append((blocked, n["id"], "blocks"))
    # Dedupe (a pair can be declared from both sides).
    seen, uniq = set(), []
    for a, b, src in edges:
        if (a, b) not in seen:
            seen.add((a, b))
            uniq.append((a, b, src))
    return by_id, uniq


def load_imports(import_graph_path: Path):
    g = json.load(open(import_graph_path))
    mods = set(g["modules"])
    direct = defaultdict(set)  # module -> set of modules it imports directly
    for e in g["edges"]:
        direct[e["from"]].add(e["to"])
    return mods, direct


def transitive(direct, start):
    seen, stack = set(), [start]
    while stack:
        cur = stack.pop()
        for nxt in direct.get(cur, ()):  # noqa: B905
            if nxt not in seen:
                seen.add(nxt)
                stack.append(nxt)
    return seen


def run(sorry_db_path: Path, import_graph_path: Path):
    by_id, curated = load_curated(sorry_db_path)
    mods, direct = load_imports(import_graph_path)

    # Transitive-import cache per module actually needed.
    tcache = {}

    def timports(m):
        if m not in tcache:
            tcache[m] = transitive(direct, m)
        return tcache[m]

    story_without_structure = []
    unmappable = []
    ok = 0
    for dependent, dependency, src in curated:
        nd, nb = by_id.get(dependent), by_id.get(dependency)
        if nd is None or nb is None:
            unmappable.append({"edge": [dependent, dependency],
                               "why": "node id not in .sorry-db"})
            continue
        md = file_to_module(nd.get("file", ""))
        mb = file_to_module(nb.get("file", ""))
        if md not in mods or mb not in mods:
            unmappable.append({"edge": [dependent, dependency],
                               "why": "file not in live import graph",
                               "files": [nd.get("file"), nb.get("file")]})
            continue
        if md == mb or mb in timports(md):
            ok += 1
        else:
            story_without_structure.append({
                "dependent": dependent, "dependency": dependency,
                "declared_in": src,
                "dependent_module": md, "dependency_module": mb,
            })

    # structure-without-story: direct import edges between node-bearing
    # files lacking any curated edge either way.
    nodes_by_module = defaultdict(list)
    for n in by_id.values():
        m = file_to_module(n.get("file", ""))
        if m in mods:
            nodes_by_module[m].append(n["id"])
    curated_pairs = set()
    for a, b, _ in curated:
        na, nb2 = by_id.get(a), by_id.get(b)
        if na and nb2:
            curated_pairs.add((file_to_module(na.get("file", "")),
                               file_to_module(nb2.get("file", ""))))
            curated_pairs.add((file_to_module(nb2.get("file", "")),
                               file_to_module(na.get("file", ""))))
    structure_without_story = []
    for m, targets in direct.items():
        if m not in nodes_by_module:
            continue
        for t in targets:
            if t in nodes_by_module and m != t and (m, t) not in curated_pairs:
                structure_without_story.append({"from_module": m, "to_module": t,
                                                "from_nodes": nodes_by_module[m][:4],
                                                "to_nodes": nodes_by_module[t][:4]})

    return {
        "curated_edges": len(curated),
        "curated_with_import_path": ok,
        "story_without_structure": story_without_structure,
        "story_without_structure_count": len(story_without_structure),
        "structure_without_story_count": len(structure_without_story),
        "structure_without_story": structure_without_story,
        "unmappable_count": len(unmappable),
        "unmappable": unmappable,
        "note": ("REPORT-FORM. First-run findings measure the detector "
                 "(new_detector_first_run); audit before gating."),
    }


def self_test() -> int:
    """Both directions (validate_the_control_negated, s852)."""
    import tempfile
    failures = 0
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        sdb = tmp / "sorry-db"
        img = tmp / "imports.json"
        json.dump({"nodes": [
            {"id": "a", "file": "PhysProof/A.lean", "blockedBy": ["b"], "blocks": []},
            {"id": "b", "file": "PhysProof/B.lean", "blockedBy": ["c"], "blocks": []},
            {"id": "c", "file": "PhysProof/C.lean", "blockedBy": [], "blocks": []},
        ]}, open(sdb, "w"))
        # A imports B (real); B does NOT import C (story-only edge b->c).
        # C imports A directly with no curated edge (structure-only).
        json.dump({"modules": ["PhysProof.A", "PhysProof.B", "PhysProof.C"],
                   "edges": [{"from": "PhysProof.A", "to": "PhysProof.B"},
                             {"from": "PhysProof.C", "to": "PhysProof.A"}]},
                  open(img, "w"))
        res = run(sdb, img)
        checks = [
            ("backed edge a->b passes", res["curated_with_import_path"] == 1),
            ("story-only edge b->c flagged",
             [f["dependent"] for f in res["story_without_structure"]] == ["b"]),
            ("structure-only C->A flagged",
             res["structure_without_story_count"] == 1),
            ("nothing unmappable", res["unmappable_count"] == 0),
        ]
        for name, okc in checks:
            print("  %s  %s" % ("PASS" if okc else "FAIL", name))
            failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    res = run(SORRY_DB, IMPORT_GRAPH)
    json.dump(res, open(OUT, "w"), indent=1)
    if args.json:
        print(json.dumps(res, indent=1))
        return 0
    print("edge-provenance-diff  (curated story vs import structure)")
    print("  curated edges:            %d" % res["curated_edges"])
    print("  backed by an import path: %d" % res["curated_with_import_path"])
    print("  STORY without structure:  %d" % res["story_without_structure_count"])
    for f in res["story_without_structure"][:12]:
        print("    - %s blockedBy %s  (%s -> %s: no import path)"
              % (f["dependent"], f["dependency"],
                 f["dependent_module"].split(".")[-1],
                 f["dependency_module"].split(".")[-1]))
    if res["story_without_structure_count"] > 12:
        print("    ... and %d more (see %s)"
              % (res["story_without_structure_count"] - 12, OUT.name))
    print("  structure without story:  %d (undocumented coupling; counts only)"
          % res["structure_without_story_count"])
    print("  unmappable (planned/off-graph nodes): %d" % res["unmappable_count"])
    print("  report: %s  [report-form; audit before gating]" % OUT.name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
