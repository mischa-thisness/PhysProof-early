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

Declaration pass (--decl, 2026-11-09, from the Stacks review's A7):
an import path says a module COULD use another; the `.ilean` files say
which declarations actually name which constants. `--decl` builds the
module "uses" graph from those references (a usage counts only when
the ilean records its enclosing declaration) and splits the curated
edges that have an import path into:

  used                      a declaration-use path exists from the
                            dependent module to the dependency module.
  command-only              no declaration-use path, but the dependent
                            names the dependency's constants outside any
                            declaration: in assert_* guards and
                            #print axioms (no enclosing entry), or in
                            #check, example and #eval, which Lean 4.36
                            ileans file under the pseudo-declarations
                            _check, _example and _eval. An audit or check
                            dependency, not a mathematical one.
  import-without-use        an import path exists but the dependent never
                            names a constant of the dependency at all,
                            directly or through other named uses.

The use graph aggregates declarations by module, so "used" can be an
over-approximation. "import-without-use" can also be a false finding:
ileans record identifiers written in source, not instances found by
typeclass resolution, `simp` lemmas applied unnamed, or notation, so a
dependency carried only by those is invisible here. Audit before
gating, as above. Nothing is written unless --out is given.

Usage:
    python3 scripts/edge-provenance-diff.py [--json] [--self-test]
    python3 scripts/edge-provenance-diff.py --decl [--ilean-root DIR]
        [--lean-root DIR] [--out FILE] [--json]
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Enclosing names Lean gives to commands rather than declarations.
COMMAND_PSEUDO_DECLS = {"_check", "_example", "_eval", "_synth_cmd"}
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


def load_uses(mods, ilean_root: Path, lean_root: Path):
    """Two module graphs over named-constant references into PhysProof modules.

    `uses`: references inside a declaration (the ilean records the enclosing
    declaration), excluding the command pseudo-declarations in
    COMMAND_PSEUDO_DECLS (`#check`, `example`, `#eval`, `#synth`). `names`: every
    reference, including those commands and guards such as `assert_pure_kernel`
    that have no enclosing entry at all.
    Returns (uses, names, missing, stale). A module whose ilean is missing or
    older than its source is left out of both graphs and listed instead.
    """
    uses, names, missing, stale = {}, {}, [], []
    for m in sorted(mods):
        rel = m.replace(".", "/")
        ilean = ilean_root / (rel + ".ilean")
        src = lean_root / (rel + ".lean")
        if not ilean.is_file():
            missing.append(m)
            continue
        if src.is_file() and src.stat().st_mtime > ilean.stat().st_mtime:
            stale.append(m)
            continue
        d = json.load(open(ilean, encoding="utf-8"))
        targets, named = set(), set()
        for key, ref in d.get("references", {}).items():
            try:
                c = json.loads(key)["c"]
            except (KeyError, ValueError, TypeError):
                continue  # non-constant identifiers
            rm = c.get("m", "")
            if rm == m or rm not in mods:
                continue
            usages = ref.get("usages", [])
            if usages:
                named.add(rm)
            if any(len(u) >= 5 and u[4]
                   and u[4].split(".")[-1] not in COMMAND_PSEUDO_DECLS for u in usages):
                targets.add(rm)
        uses[m] = targets
        names[m] = named
    return uses, names, missing, stale


def run_decl(sorry_db_path: Path, import_graph_path: Path,
             ilean_root: Path, lean_root: Path):
    """Split import-backed curated edges by whether a declaration use path exists."""
    by_id, curated = load_curated(sorry_db_path)
    mods, direct = load_imports(import_graph_path)
    uses, names, missing, stale = load_uses(mods, ilean_root, lean_root)
    unread = set(missing) | set(stale)

    tcache, ucache, ncache = {}, {}, {}

    def timports(m):
        if m not in tcache:
            tcache[m] = transitive(direct, m)
        return tcache[m]

    def tuses(m):
        if m not in ucache:
            ucache[m] = transitive(uses, m)
        return ucache[m]

    def tnames(m):
        if m not in ncache:
            ncache[m] = transitive(names, m)
        return ncache[m]

    used, command_only, import_without_use, skipped = [], [], [], []
    for dependent, dependency, src in curated:
        nd, nb = by_id.get(dependent), by_id.get(dependency)
        if nd is None or nb is None:
            continue
        md = file_to_module(nd.get("file", ""))
        mb = file_to_module(nb.get("file", ""))
        if md not in mods or mb not in mods or md == mb:
            continue
        if mb not in timports(md):
            continue  # story-without-structure; reported by run()
        row = {"dependent": dependent, "dependency": dependency, "declared_in": src,
               "dependent_module": md, "dependency_module": mb}
        if md in unread:
            row["why"] = "dependent module's ilean missing or stale"
            skipped.append(row)
        elif mb in tuses(md):
            used.append(row)
        elif mb in tnames(md):
            command_only.append(row)
        else:
            import_without_use.append(row)

    # structure-without-story at use level: a direct USE between node-bearing
    # modules with no curated edge either way (tighter than direct imports).
    nodes_by_module = defaultdict(list)
    for n in by_id.values():
        m = file_to_module(n.get("file", ""))
        if m in mods:
            nodes_by_module[m].append(n["id"])
    curated_pairs = set()
    for a, b, _ in curated:
        na, nb2 = by_id.get(a), by_id.get(b)
        if na and nb2:
            ma, mb2 = file_to_module(na.get("file", "")), file_to_module(nb2.get("file", ""))
            curated_pairs.update({(ma, mb2), (mb2, ma)})
    use_without_story = sum(
        1 for m, ts in uses.items() if m in nodes_by_module
        for t in ts if t in nodes_by_module and (m, t) not in curated_pairs)

    return {
        "ilean_root": str(ilean_root),
        "modules_with_uses": len(uses),
        "ilean_missing_count": len(missing),
        "ilean_stale_count": len(stale),
        "ilean_missing": missing[:50],
        "ilean_stale": stale[:50],
        "import_backed_edges_classified": len(used) + len(command_only) + len(import_without_use),
        "used_count": len(used),
        "command_only_count": len(command_only),
        "command_only": command_only,
        "import_without_use_count": len(import_without_use),
        "import_without_use": import_without_use,
        "skipped_count": len(skipped),
        "skipped": skipped,
        "use_without_story_count": use_without_story,
        "note": ("REPORT-FORM. 'import-without-use' means no NAMED-constant path; "
                 "instance-, simp- and notation-only dependencies are invisible to "
                 "ileans, so audit each finding before acting."),
    }


def _write_ilean(path: Path, module: str, refs):
    """Fixture helper: refs = [(target_module, enclosing_decl_or_None)]."""
    path.parent.mkdir(parents=True, exist_ok=True)
    references = {}
    for i, (tm, enc) in enumerate(refs):
        usage = [1, 0, 1, 5, enc] if enc else [1, 0, 1, 5]
        references[json.dumps({"c": {"m": tm, "n": "c%d" % i}})] = {
            "definition": None, "usages": [usage]}
    json.dump({"version": 2, "module": module, "decls": {}, "directImports": [],
               "references": references}, open(path, "w"))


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

        # --decl: A->B, A->D, A->F and A->G are import-backed curated edges. A
        # names a constant of B inside a declaration (used); its only reference
        # into D has no enclosing declaration (an assert_* guard) and its only
        # reference into G sits in a #check (pseudo-declaration _check), so
        # A->D and A->G are command-only; it never names F
        # (import-without-use). E's ilean is missing, so E->B is skipped.
        json.dump({"nodes": [
            {"id": "a", "file": "PhysProof/A.lean", "blockedBy": ["b", "d", "f", "g"], "blocks": []},
            {"id": "f", "file": "PhysProof/F.lean", "blockedBy": [], "blocks": []},
            {"id": "g", "file": "PhysProof/G.lean", "blockedBy": [], "blocks": []},
            {"id": "b", "file": "PhysProof/B.lean", "blockedBy": [], "blocks": []},
            {"id": "d", "file": "PhysProof/D.lean", "blockedBy": [], "blocks": []},
            {"id": "e", "file": "PhysProof/E.lean", "blockedBy": ["b"], "blocks": []},
        ]}, open(sdb, "w"))
        json.dump({"modules": ["PhysProof.A", "PhysProof.B", "PhysProof.D", "PhysProof.E",
                               "PhysProof.F", "PhysProof.G"],
                   "edges": [{"from": "PhysProof.A", "to": "PhysProof.B"},
                             {"from": "PhysProof.A", "to": "PhysProof.D"},
                             {"from": "PhysProof.A", "to": "PhysProof.F"},
                             {"from": "PhysProof.A", "to": "PhysProof.G"},
                             {"from": "PhysProof.E", "to": "PhysProof.B"}]},
                  open(img, "w"))
        il = tmp / "ilean"
        _write_ilean(il / "PhysProof/A.ilean", "PhysProof.A",
                     [("PhysProof.B", "PhysProof.a1"), ("PhysProof.D", None),
                      ("PhysProof.G", "_check"), ("Mathlib.X", "PhysProof.a1")])
        _write_ilean(il / "PhysProof/B.ilean", "PhysProof.B", [])
        _write_ilean(il / "PhysProof/D.ilean", "PhysProof.D", [])
        _write_ilean(il / "PhysProof/F.ilean", "PhysProof.F", [])
        _write_ilean(il / "PhysProof/G.ilean", "PhysProof.G", [])
        dres = run_decl(sdb, img, il, tmp / "no-sources")
        dchecks = [
            ("decl: used edge a->b classified used", dres["used_count"] == 1),
            ("decl: a->d (no enclosing entry) and a->g (#check pseudo-declaration) are command-only",
             sorted(f["dependency"] for f in dres["command_only"]) == ["d", "g"]),
            ("decl: a->f (never named) is import-without-use",
             [f["dependency"] for f in dres["import_without_use"]] == ["f"]),
            ("decl: missing ilean skips e->b, never counts it",
             [f["dependent"] for f in dres["skipped"]] == ["e"]),
            ("decl: non-PhysProof targets ignored", dres["modules_with_uses"] == 5),
        ]
        # Negated control: give A a declaration-enclosed use of D and the
        # finding must disappear (the fixture is load-bearing).
        _write_ilean(il / "PhysProof/A.ilean", "PhysProof.A",
                     [("PhysProof.B", "PhysProof.a1"), ("PhysProof.D", "PhysProof.a2"),
                      ("PhysProof.G", "PhysProof.a3")])
        dres2 = run_decl(sdb, img, il, tmp / "no-sources")
        dchecks.append(("decl control: declaration uses of D and G move both to used",
                        dres2["command_only_count"] == 0 and dres2["used_count"] == 3
                        and dres2["import_without_use_count"] == 1))
        for name, okc in dchecks:
            print("  %s  %s" % ("PASS" if okc else "FAIL", name))
            failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--decl", action="store_true",
                    help="declaration-use pass over .ilean references; writes only with --out")
    ap.add_argument("--ilean-root", type=Path,
                    default=ROOT / ".lake" / "build" / "lib" / "lean",
                    help="directory holding PhysProof/**/*.ilean (default: this checkout's build)")
    ap.add_argument("--lean-root", type=Path, default=ROOT,
                    help="source root used for the ilean staleness check")
    ap.add_argument("--out", type=Path, default=None,
                    help="with --decl: write the declaration report here")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if args.decl:
        res = run_decl(SORRY_DB, IMPORT_GRAPH, args.ilean_root, args.lean_root)
        if args.out:
            json.dump(res, open(args.out, "w"), indent=1)
        if args.json:
            print(json.dumps(res, indent=1))
            return 0
        print("edge-provenance-diff --decl  (import-backed curated edges vs declaration uses)")
        print("  ileans read:              %d (missing %d, stale %d)"
              % (res["modules_with_uses"], res["ilean_missing_count"], res["ilean_stale_count"]))
        print("  import-backed edges:      %d" % res["import_backed_edges_classified"])
        print("  used (declaration path):  %d" % res["used_count"])
        print("  command-only (guards/#check, no declaration path): %d" % res["command_only_count"])
        print("  IMPORT without use:       %d" % res["import_without_use_count"])
        for f in res["import_without_use"][:12]:
            print("    - %s blockedBy %s  (%s -> %s: imported, never named)"
                  % (f["dependent"], f["dependency"],
                     f["dependent_module"].split(".")[-1],
                     f["dependency_module"].split(".")[-1]))
        if res["import_without_use_count"] > 12:
            print("    ... and %d more" % (res["import_without_use_count"] - 12))
        print("  skipped (stale/missing dependent ilean): %d" % res["skipped_count"])
        print("  use without story:        %d (direct uses between node files, no curated edge)"
              % res["use_without_story_count"])
        print("  [report-form; instance/simp/notation dependencies are invisible; audit first]")
        return 0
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
