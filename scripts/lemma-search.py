#!/usr/bin/env python3
"""lemma-search.py — Multi-source lemma discovery for PhysProof.

Three-tier search: Loogle (type-pattern) → LeanSearch (natural language) → dedup.

Usage:
  python3 scripts/lemma-search.py --loogle "IsSelfAdjoint, |- spectrum _ ⊆ _"
  python3 scripts/lemma-search.py --leansearch "spectrum of self-adjoint operator is real"
  python3 scripts/lemma-search.py --both --pattern "Continuous, |- Continuous (_ ∘ _)" --query "continuous function composition"
  python3 scripts/lemma-search.py --goal "⊢ ∀ (T : UnboundedOperator H), T.IsSelfAdjoint → spectrum T ⊆ Set.univ"
"""

import argparse
import json
import sys
import urllib.request
import urllib.parse
import re


LOOGLE_API = "https://loogle.lean-lang.org/json"
LEANSEARCH_API = "https://leansearch.net/search"


def search_loogle(pattern: str, max_results: int = 5) -> list[dict]:
    """Search Loogle by type pattern. Returns [{name, type, module, doc, source}]."""
    url = f"{LOOGLE_API}?q={urllib.parse.quote(pattern)}"
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "PhysProof/1.0"})
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read())
        hits = data.get("hits", [])[:max_results]
        return [
            {
                "name": h["name"],
                "type": h.get("type", ""),
                "module": h.get("module", ""),
                "doc": h.get("doc"),
                "source": "loogle",
                "query": pattern,
            }
            for h in hits
        ]
    except Exception as e:
        print(f"[loogle] Error: {e}", file=sys.stderr)
        return []


def search_leansearch(query: str, max_results: int = 5) -> list[dict]:
    """Search LeanSearch by natural language. Returns [{name, type, module, distance, source}]."""
    payload = json.dumps({"query": [query], "num_results": max_results}).encode()
    try:
        req = urllib.request.Request(
            LEANSEARCH_API,
            data=payload,
            headers={"Content-Type": "application/json", "User-Agent": "PhysProof/1.0"},
        )
        with urllib.request.urlopen(req, timeout=15) as resp:
            data = json.loads(resp.read())
        results = data[0][:max_results] if data else []
        return [
            {
                "name": ".".join(r["result"]["name"]),
                "type": r["result"].get("type", ""),
                "module": ".".join(r["result"].get("module_name", [])),
                "distance": r.get("distance"),
                "informal": r["result"].get("informal_description", ""),
                "source": "leansearch",
                "query": query,
            }
            for r in results
        ]
    except Exception as e:
        print(f"[leansearch] Error: {e}", file=sys.stderr)
        return []


def goal_to_pattern(goal: str) -> str:
    """Heuristic: extract type pattern from a Lean goal state for Loogle."""
    # Strip leading ⊢
    goal = re.sub(r"^⊢\s*", "", goal.strip())
    # Extract key type names (capitalized identifiers)
    types = re.findall(r"\b([A-Z][a-zA-Z0-9_.]*)\b", goal)
    # Take unique, preserve order
    seen = set()
    unique = []
    for t in types:
        if t not in seen:
            seen.add(t)
            unique.append(t)
    if not unique:
        return goal[:80]
    return ", ".join(unique[:4])


def goal_to_query(goal: str) -> str:
    """Heuristic: convert a Lean goal to natural language for LeanSearch."""
    # Strip ⊢ and quantifiers
    goal = re.sub(r"^⊢\s*", "", goal.strip())
    goal = re.sub(r"∀\s*\([^)]*\),?\s*", "", goal)
    goal = re.sub(r"∀\s*\{[^}]*\},?\s*", "", goal)
    # Replace common Lean syntax with words
    goal = goal.replace("→", " implies ")
    goal = goal.replace("⊆", " subset of ")
    goal = goal.replace("∈", " element of ")
    goal = goal.replace("≤", " less than or equal to ")
    goal = goal.replace("≥", " greater than or equal to ")
    goal = goal.replace("∧", " and ")
    goal = goal.replace("∨", " or ")
    goal = goal.replace("¬", "not ")
    # Remove type annotations
    goal = re.sub(r"\s*:\s*[A-Z][a-zA-Z0-9_.]*", "", goal)
    # Clean up
    goal = re.sub(r"\s+", " ", goal).strip()
    return goal[:200]


def discover(
    pattern: str | None = None,
    query: str | None = None,
    goal: str | None = None,
    max_per_source: int = 5,
) -> list[dict]:
    """Multi-source lemma discovery. Deduplicates by name."""
    candidates = []

    if goal and not pattern:
        pattern = goal_to_pattern(goal)
    if goal and not query:
        query = goal_to_query(goal)

    if pattern:
        candidates.extend(search_loogle(pattern, max_per_source))
    if query:
        candidates.extend(search_leansearch(query, max_per_source))

    # Deduplicate by name, prefer loogle (more precise)
    seen = set()
    deduped = []
    for c in candidates:
        if c["name"] not in seen:
            seen.add(c["name"])
            deduped.append(c)

    return deduped


def main():
    parser = argparse.ArgumentParser(description="Multi-source Lean lemma discovery")
    parser.add_argument("--loogle", metavar="PATTERN", help="Loogle type-pattern query")
    parser.add_argument("--leansearch", metavar="QUERY", help="LeanSearch natural language query")
    parser.add_argument("--goal", metavar="GOAL", help="Lean goal state (auto-generates both queries)")
    parser.add_argument("--both", action="store_true", help="Use both sources")
    parser.add_argument("--pattern", metavar="P", help="Loogle pattern (with --both)")
    parser.add_argument("--query", metavar="Q", help="LeanSearch query (with --both)")
    parser.add_argument("--max", type=int, default=5, help="Max results per source")
    parser.add_argument("--json", action="store_true", help="Output JSON")
    args = parser.parse_args()

    if args.goal:
        results = discover(goal=args.goal, max_per_source=args.max)
    elif args.both:
        results = discover(pattern=args.pattern, query=args.query, max_per_source=args.max)
    elif args.loogle:
        results = search_loogle(args.loogle, args.max)
    elif args.leansearch:
        results = search_leansearch(args.leansearch, args.max)
    else:
        parser.print_help()
        sys.exit(1)

    if args.json:
        json.dump(results, sys.stdout, indent=2)
        print()
    else:
        for r in results:
            src = r["source"]
            name = r["name"]
            dist = f" (dist: {r['distance']:.3f})" if r.get("distance") else ""
            mod = r.get("module", "")
            typ = r.get("type", "")[:100]
            print(f"[{src}] {name}{dist}")
            if mod:
                print(f"  module: {mod}")
            if typ:
                print(f"  type: {typ}")
            print()


if __name__ == "__main__":
    main()
