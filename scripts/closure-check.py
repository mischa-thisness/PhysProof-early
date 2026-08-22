#!/usr/bin/env python3
"""Blast-radius check for deletion lists (s879, graph-data arc).

Twice (s828 EmergenceChain list, s839 spectral-Laplace list) an approved
deletion list got its closure boundary wrong, and both times the repair
was the same manual question: WHICH MEMBERS HAVE CONSUMERS OUTSIDE THE
SET (narrative_unit_is_not_closure_unit). This tool answers it
mechanically from the build's own `.ilean` reference data — the same
source the proof atlas draws its 28k declaration edges from. Each usage
entry already names its enclosing declaration, so consumer edges are
exact, not heuristic.

Usage:
    python3 scripts/closure-check.py declA declB ...
    python3 scripts/closure-check.py --file PhysProof/Foundations/X.lean
    python3 scripts/closure-check.py --self-test

Names may be full (`PhysProof.Foundations.QuantumDarwinism.mixedQubit`)
or suffixes (`mixedQubit`); ambiguous suffixes are reported, not guessed.

Output: per-member outside consumers; the closure fixpoint (what a safe
deletion would ACTUALLY have to include); verdict CLOSED / NOT CLOSED.
Reads only build artifacts — run after a build for current data.
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ILEAN_ROOT = ROOT / ".lake/build/lib/lean/PhysProof"


def load_consumers(ilean_root: Path):
    """decl -> set(consumer decls); also decl -> defining module, and
    module-file -> decls (for --file)."""
    consumers = defaultdict(set)
    decl_module = {}
    module_decls = defaultdict(set)
    for p in sorted(ilean_root.rglob("*.ilean")):
        try:
            d = json.load(open(p, encoding="utf-8"))
        except (OSError, json.JSONDecodeError):
            continue
        mod = d.get("module", "")
        for name in d.get("decls", {}):
            decl_module[name] = mod
            module_decls[mod].add(name)
        for key, ref in d.get("references", {}).items():
            try:
                k = json.loads(key)
                target = k.get("c", {}).get("n", "")
                tmod = k.get("c", {}).get("m", "")
            except (json.JSONDecodeError, AttributeError):
                continue
            if not tmod.startswith("PhysProof"):
                continue
            for u in ref.get("usages", []) or []:
                if len(u) >= 5 and isinstance(u[4], str) and u[4]:
                    if u[4] != target:
                        consumers[target].add(u[4])
    return consumers, decl_module, module_decls


def resolve(names, decl_module, module_decls, file_arg):
    full = set()
    problems = []
    if file_arg:
        rel = file_arg
        if rel.endswith(".lean"):
            rel = rel[: -len(".lean")]
        mod = rel.replace("/", ".")
        if not mod.startswith("PhysProof"):
            mod = "PhysProof." + mod
        if mod not in module_decls:
            problems.append("file/module not found in build: %s" % mod)
        else:
            full |= module_decls[mod]
    for n in names:
        if n in decl_module:
            full.add(n)
            continue
        cands = [d for d in decl_module if d.endswith("." + n) or d == n]
        if len(cands) == 1:
            full.add(cands[0])
        elif not cands:
            problems.append("not found: %s" % n)
        else:
            problems.append("ambiguous: %s -> %s" % (n, ", ".join(sorted(cands)[:5])))
    return full, problems


def closure_report(target_set, consumers):
    outside = {}
    for m in sorted(target_set):
        out = sorted(c for c in consumers.get(m, ()) if c not in target_set)
        if out:
            outside[m] = out
    # fixpoint: the true deletion closure
    closure = set(target_set)
    frontier = True
    while frontier:
        add = set()
        for m in closure:
            for c in consumers.get(m, ()):  # noqa: B905
                if c not in closure:
                    add.add(c)
        frontier = bool(add)
        closure |= add
    return outside, closure


def self_test() -> int:
    """Both directions on a synthetic consumer map."""
    consumers = {"A": {"B", "X"}, "B": {"C"}, "C": set(), "X": set()}
    failures = 0
    # {A,B,C} is NOT closed: A has outside consumer X.
    out, clo = closure_report({"A", "B", "C"}, consumers)
    checks = [
        ("outside consumer X found on A", out == {"A": ["X"]}),
        ("closure fixpoint adds X", clo == {"A", "B", "C", "X"}),
    ]
    # {A,B,C,X} IS closed (negative control must pass, not just not-fail).
    out2, clo2 = closure_report({"A", "B", "C", "X"}, consumers)
    checks.append(("closed set reports no outside consumers", out2 == {}))
    checks.append(("closed set is its own fixpoint", clo2 == {"A", "B", "C", "X"}))
    for name, okc in checks:
        print("  %s  %s" % ("PASS" if okc else "FAIL", name))
        failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("decls", nargs="*")
    ap.add_argument("--file", help="all decls of one module file")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if not args.decls and not args.file:
        ap.error("give decl names and/or --file")
    consumers, decl_module, module_decls = load_consumers(ILEAN_ROOT)
    if not decl_module:
        print("no .ilean data under %s — run a build first" % ILEAN_ROOT)
        return 2
    target, problems = resolve(args.decls, decl_module, module_decls, args.file)
    for p in problems:
        print("  !! %s" % p)
    if not target:
        return 1
    outside, closure = closure_report(target, consumers)
    res = {
        "set_size": len(target),
        "closed": not outside,
        "members_with_outside_consumers": outside,
        "closure_size": len(closure),
        "closure_extension": sorted(closure - target),
    }
    if args.json:
        print(json.dumps(res, indent=1))
        return 0 if res["closed"] else 1
    print("closure-check  (%d decl(s))" % len(target))
    if res["closed"]:
        print("  CLOSED: no member has a consumer outside the set.")
    else:
        print("  NOT CLOSED — outside consumers:")
        for m, outs in outside.items():
            print("    %s" % m)
            for o in outs[:6]:
                print("      <- %s" % o)
            if len(outs) > 6:
                print("      ... and %d more" % (len(outs) - 6))
        print("  true deletion closure: %d decls (%d beyond the given set)"
              % (res["closure_size"], len(res["closure_extension"])))
        for e in res["closure_extension"][:10]:
            print("    + %s" % e)
    return 0 if res["closed"] else 1


if __name__ == "__main__":
    sys.exit(main())
