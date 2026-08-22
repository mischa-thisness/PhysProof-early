#!/usr/bin/env python3
"""The proof-economy capacity analysis, run on the real DAG (s879).

`Foundations/ProofEconomy/Pipeline.lean` (the Proof Indigestion paper)
proved the capacity algebra of series-parallel pipelines in the abstract.
This script instantiates the QUESTION on the project's own curated proof
DAG: what still stands between here and `ym_mass_gap`, along which chain,
and through which nodes does the most remaining road pass?

Honesty of "remaining": the pushed `.sorry-db` grades 391/397 nodes done,
but done-at-axiom-grade is not done in the honest-count culture, and the
curated DAG's planned nodes live only in the SPA's FALLBACK_NODES literal.
So a node is REMAINING iff any of:
    * status != done            (ready/open)
    * sorry_count > 0           (open admissions)
    * axiom_count > 0           (done-at-axiom-grade: rests on axioms)
    * status == planned         (FALLBACK_NODES, parsed from client-app.js)

Outputs (.graph-capacity.json):
    * remaining ancestors of the target, by class
    * the CRITICAL PATH: the dependency chain to the target maximizing the
      number of remaining nodes on it (DP over the DAG)
    * through-weights: per remaining node, how many remaining nodes of the
      road pass through it (its transitive remaining descendants toward
      the target) — the "unblocking weight"
    * the frontier: remaining nodes whose curated dependencies are all
      non-remaining (workable now)

The curated edges are CONCEPTUAL adjacencies (see graph-audit): this is
an analysis of the curated road, not of the import DAG — the two are
diffed separately by edge-provenance-diff.py.

Usage:
    python3 scripts/graph-capacity.py [--target ym_mass_gap] [--json] [--self-test]
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SORRY_DB = ROOT / ".sorry-db"
CLIENT_APP = ROOT / "dashboard/src/html/client-app.js"
OUT = ROOT / ".graph-capacity.json"

_FALLBACK_HEAD = re.compile(r"var\s+FALLBACK_NODES\s*=\s*\[")
_OBJ_ID = re.compile(r'id:"([a-z0-9_]+)"')
_OBJ_STATUS = re.compile(r'status:"([a-z]+)"')
_OBJ_LIST = {
    "blocks": re.compile(r'blocks:\[([^\]]*)\]'),
    "blockedBy": re.compile(r'blockedBy:\[([^\]]*)\]'),
}


def parse_fallback_nodes(src: str):
    """Parse the SPA's FALLBACK_NODES literal (same source the atlas
    pathway extractor reads). One object per `{ id:"..." ... }` entry."""
    m = _FALLBACK_HEAD.search(src)
    if not m:
        return []
    depth, i, start = 0, m.end() - 1, m.end() - 1
    # bracket-match the array
    while i < len(src):
        if src[i] == "[":
            depth += 1
        elif src[i] == "]":
            depth -= 1
            if depth == 0:
                break
        i += 1
    body = src[start:i + 1]
    nodes = []
    for objm in re.finditer(r"\{.*?\}(?=,?\s*(?:\{|\]))", body, re.DOTALL):
        obj = objm.group(0)
        idm = _OBJ_ID.search(obj)
        if not idm:
            continue
        node = {"id": idm.group(1), "fallback": True}
        sm = _OBJ_STATUS.search(obj)
        node["status"] = sm.group(1) if sm else "planned"
        for field, rx in _OBJ_LIST.items():
            lm = rx.search(obj)
            node[field] = re.findall(r'"([a-z0-9_]+)"', lm.group(1)) if lm else []
        nodes.append(node)
    return nodes


def is_remaining(n):
    return (n.get("status") != "done"
            or (n.get("sorry_count") or 0) > 0
            or (n.get("axiom_count") or 0) > 0)


def remaining_class(n):
    cls = []
    if n.get("status") == "planned":
        cls.append("planned")
    elif n.get("status") != "done":
        cls.append(n.get("status") or "open")
    if (n.get("sorry_count") or 0) > 0:
        cls.append("sorry")
    if (n.get("axiom_count") or 0) > 0:
        cls.append("axiom-grade")
    return cls or ["done"]


def analyze(nodes, target):
    by_id = {n["id"]: n for n in nodes}
    if target not in by_id:
        raise SystemExit("target %r not in graph" % target)
    deps = {n["id"]: [d for d in (n.get("blockedBy") or []) if d in by_id]
            for n in nodes}
    # also honor forward `blocks` declarations
    for n in nodes:
        for b in n.get("blocks") or []:
            if b in by_id and n["id"] not in deps[b]:
                deps[b].append(n["id"])

    # ancestors of target = transitive dependencies
    anc, stack = set(), [target]
    while stack:
        for d in deps.get(stack.pop(), ()):  # noqa: B905
            if d not in anc:
                anc.add(d)
                stack.append(d)
    road = anc | {target}
    remaining = {i for i in road if is_remaining(by_id[i])}

    # longest remaining-weighted chain ending at target (DP; graph is a DAG
    # by curation — guard against accidental cycles by visited-state DFS).
    memo = {}
    state = {}

    def best(i):
        if i in memo:
            return memo[i]
        if state.get(i) == 1:      # cycle guard: treat back-edge as leaf
            return (0, [])
        state[i] = 1
        w = 1 if i in remaining else 0
        bl, bp = 0, []
        for d in deps.get(i, ()):  # noqa: B905
            l, p = best(d)
            if l > bl:
                bl, bp = l, p
        memo[i] = (bl + w, bp + [i])
        state[i] = 2
        return memo[i]

    plen, path = best(target)
    critical = [{"id": i, "classes": remaining_class(by_id[i])}
                for i in path if i in remaining or i == target]

    # through-weights: for each remaining node, # remaining road nodes that
    # transitively depend on it (its remaining "descendants toward target").
    rdeps = defaultdict(set)
    for i in road:
        for d in deps.get(i, ()):  # noqa: B905
            if d in road:
                rdeps[d].add(i)
    weights = {}
    for n in remaining:
        seen, stack2 = set(), [n]
        while stack2:
            for up in rdeps.get(stack2.pop(), ()):  # noqa: B905
                if up not in seen:
                    seen.add(up)
                    stack2.append(up)
        weights[n] = len(seen & remaining)

    frontier = sorted(i for i in remaining
                      if all(d not in remaining for d in deps.get(i, ())))

    return {
        "target": target,
        "road_size": len(road),
        "remaining_count": len(remaining),
        "remaining_by_class": _class_counts(by_id, remaining),
        "critical_path_remaining_length": plen,
        "critical_path": critical,
        "top_through_weights": sorted(
            ({"id": i, "weight": w, "classes": remaining_class(by_id[i])}
             for i, w in weights.items()), key=lambda x: -x["weight"])[:20],
        "frontier": [{"id": i, "classes": remaining_class(by_id[i])}
                     for i in frontier],
    }


def _class_counts(by_id, remaining):
    counts = defaultdict(int)
    for i in remaining:
        for c in remaining_class(by_id[i]):
            counts[c] += 1
    return dict(counts)


def load_all_nodes():
    db = json.load(open(SORRY_DB))
    nodes = list(db.get("nodes", []))
    have = {n["id"] for n in nodes}
    for fb in parse_fallback_nodes(open(CLIENT_APP).read()):
        if fb["id"] not in have:
            nodes.append(fb)
    return nodes


def self_test() -> int:
    """Both directions: an all-done chain yields an empty road; a chain
    with remaining nodes yields exactly that chain."""
    failures = 0
    chain = [
        {"id": "t", "blockedBy": ["m"], "status": "done", "axiom_count": 1},
        {"id": "m", "blockedBy": ["b"], "status": "done", "sorry_count": 2},
        {"id": "b", "blockedBy": [], "status": "done"},
        {"id": "iso", "blockedBy": [], "status": "ready"},  # off-road
    ]
    res = analyze(chain, "t")
    checks = [
        ("road excludes off-road node", res["road_size"] == 3),
        ("remaining counts axiom-grade + sorry", res["remaining_count"] == 2),
        ("critical path is t<-m", [c["id"] for c in res["critical_path"]] == ["m", "t"]),
        ("frontier is m (b is done-clean)", [f["id"] for f in res["frontier"]] == ["m"]),
    ]
    alldone = [{"id": "t", "blockedBy": ["b"], "status": "done"},
               {"id": "b", "blockedBy": [], "status": "done"}]
    res2 = analyze(alldone, "t")
    checks.append(("all-done road has zero remaining (negative control)",
                   res2["remaining_count"] == 0
                   and res2["critical_path_remaining_length"] == 0))
    fb = parse_fallback_nodes(
        'var FALLBACK_NODES = [\n'
        '  { id:"planned_x", status:"planned", blocks:["t"], blockedBy:["b"] },\n'
        '];\n')
    checks.append(("fallback parser extracts planned node",
                   fb == [{"id": "planned_x", "fallback": True,
                           "status": "planned", "blocks": ["t"],
                           "blockedBy": ["b"]}]))
    for name, okc in checks:
        print("  %s  %s" % ("PASS" if okc else "FAIL", name))
        failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--target", default="ym_mass_gap")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    res = analyze(load_all_nodes(), args.target)
    json.dump(res, open(OUT, "w"), indent=1)
    if args.json:
        print(json.dumps(res, indent=1))
        return 0
    print("graph-capacity  (the remaining road to %s)" % res["target"])
    print("  road size (transitive deps + target): %d nodes" % res["road_size"])
    print("  REMAINING: %d   by class: %s"
          % (res["remaining_count"], res["remaining_by_class"]))
    print("  critical path (%d remaining nodes):"
          % res["critical_path_remaining_length"])
    for c in res["critical_path"]:
        print("    - %-28s %s" % (c["id"], "+".join(c["classes"])))
    print("  top through-weights (most road passes through):")
    for w in res["top_through_weights"][:10]:
        print("    - %-28s weight %-3d %s"
              % (w["id"], w["weight"], "+".join(w["classes"])))
    print("  frontier (workable now): %d nodes" % len(res["frontier"]))
    for f in res["frontier"][:10]:
        print("    - %-28s %s" % (f["id"], "+".join(f["classes"])))
    print("  report: %s" % OUT.name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
