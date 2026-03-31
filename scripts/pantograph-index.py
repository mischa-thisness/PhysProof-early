#!/usr/bin/env python3
"""
pantograph-index.py — Tactic Recommendation Index.

Reads .tactic-invocations.json (produced by pantograph-scan.py) and builds:
  1. .tactic-index.json — goal_pattern -> [tactic, frequency, file, usedConstants]
  2. .proof-patterns.json — clustered tactic sequences that appear repeatedly

The tactic index helps suggest which tactics to try for a given goal type.
The proof patterns identify reusable proof strategies across the codebase.

Usage:
  python3 scripts/pantograph-index.py
  python3 scripts/pantograph-index.py --min-freq 2    # minimum frequency threshold
  python3 scripts/pantograph-index.py --verbose        # detailed output
"""

import argparse
import json
import os
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TACTIC_INVOCATIONS_FILE = os.path.join(PROJECT_DIR, ".tactic-invocations.json")
TACTIC_INDEX_FILE = os.path.join(PROJECT_DIR, ".tactic-index.json")
PROOF_PATTERNS_FILE = os.path.join(PROJECT_DIR, ".proof-patterns.json")


def normalize_type(type_pp: str) -> str:
    """Normalize a type pretty-print to a pattern for indexing.

    Strips universe variables, specific names, and normalizes whitespace
    to produce a "shape" that can be matched across different declarations.
    """
    s = type_pp

    # Remove universe annotations
    s = re.sub(r'\bu_\d+\b', 'u', s)

    # Normalize specific variable names to generic placeholders
    # Keep type constructor names but replace bound variable names
    s = re.sub(r'\binst(?:_\d+)?\b', 'inst', s)

    # Collapse whitespace
    s = re.sub(r'\s+', ' ', s).strip()

    return s


def extract_type_head(type_pp: str) -> str:
    """Extract the "head" of a type — the outermost constructor.

    For `∀ (x : X), P x` -> "forall"
    For `∃ (x : X), P x` -> "exists"
    For `A → B` -> "arrow"
    For `A ∧ B` -> "and"
    For `A = B` -> "eq"
    etc.
    """
    s = type_pp.strip()

    if s.startswith("∀") or s.startswith("∀"):
        return "forall"
    if s.startswith("∃") or s.startswith("∃"):
        return "exists"
    if " = " in s and not s.startswith("∀") and not s.startswith("∃"):
        return "eq"
    if " ∧ " in s:
        return "and"
    if " ∨ " in s:
        return "or"
    if " ↔ " in s:
        return "iff"
    if " → " in s:
        return "arrow"
    if s.startswith("¬"):
        return "not"
    if "≤" in s or "≥" in s or "<" in s or ">" in s:
        return "order"
    if "∈" in s:
        return "mem"
    if "Continuous" in s:
        return "continuous"
    if "Measurable" in s:
        return "measurable"
    if "IsOpen" in s or "IsClosed" in s:
        return "topology"
    if "norm" in s.lower() or "‖" in s:
        return "norm"
    if "inner" in s.lower() or "⟪" in s:
        return "inner_product"

    return "other"


def extract_key_constants(type_pp: str) -> list[str]:
    """Extract key mathematical constants/type names from a type string.

    Looks for capitalized identifiers that are likely type constructors,
    theorems, or mathematical objects.
    """
    # Match capitalized words that look like Lean identifiers
    candidates = re.findall(r'\b([A-Z][A-Za-z0-9_]+(?:\.[A-Za-z0-9_]+)*)\b', type_pp)

    # Filter out common noise
    noise = {
        "Type", "Prop", "Sort", "True", "False", "Set", "Fin", "Nat", "Int",
        "Real", "Complex", "Bool", "List", "Option", "Sum", "Prod",
    }

    return [c for c in candidates if c not in noise]


def build_tactic_index(invocations: list[dict], min_freq: int = 1) -> list[dict]:
    """Build an index mapping goal patterns to effective tactics.

    Returns a list of index entries, each with:
      - pattern: normalized type pattern
      - head: type head category
      - tactics: list of (tactic, count) pairs
      - key_constants: frequently co-occurring constants
      - examples: sample declaration names
    """
    # Group by type head + normalized pattern
    pattern_data = defaultdict(lambda: {
        "tactics": Counter(),
        "constants": Counter(),
        "examples": [],
        "files": set(),
    })

    for inv in invocations:
        type_pp = inv.get("type", "")
        if not type_pp:
            continue

        head = extract_type_head(type_pp)
        pattern = normalize_type(type_pp)
        key = f"{head}:{pattern[:200]}"  # Cap pattern length

        data = pattern_data[key]
        for tactic in inv.get("tactics", []):
            data["tactics"][tactic] += 1
        for const in extract_key_constants(type_pp):
            data["constants"][const] += 1
        data["examples"].append(inv["name"])
        data["files"].add(inv.get("module", ""))

    # Convert to index entries
    index = []
    for key, data in pattern_data.items():
        head, pattern = key.split(":", 1)

        # Filter by minimum frequency
        total_uses = sum(data["tactics"].values())
        if total_uses < min_freq and len(data["examples"]) < min_freq:
            continue

        entry = {
            "pattern": pattern,
            "head": head,
            "tactics": [
                {"name": t, "count": c}
                for t, c in data["tactics"].most_common(10)
            ],
            "key_constants": [
                {"name": c, "count": n}
                for c, n in data["constants"].most_common(10)
            ],
            "example_count": len(data["examples"]),
            "examples": data["examples"][:5],  # Keep top 5 examples
            "files": sorted(data["files"]),
        }
        index.append(entry)

    # Sort by number of examples (most common patterns first)
    index.sort(key=lambda e: e["example_count"], reverse=True)

    return index


def detect_proof_patterns(invocations: list[dict], min_cluster: int = 2) -> list[dict]:
    """Detect recurring proof patterns — clusters of declarations sharing
    similar tactic sequences and type structure.

    A "pattern" is a reusable proof strategy: a combination of tactics that
    works for a class of goals.
    """
    patterns = []

    # Group by tactic set (frozen set of tactics used)
    tactic_groups = defaultdict(list)
    for inv in invocations:
        tactics = tuple(sorted(set(inv.get("tactics", []))))
        if tactics:  # Skip empty tactic sets
            tactic_groups[tactics].append(inv)

    for tactics, members in tactic_groups.items():
        if len(members) < min_cluster:
            continue

        # Analyze what types these tactics are used on
        type_heads = Counter()
        all_constants = Counter()
        for m in members:
            type_heads[extract_type_head(m.get("type", ""))] += 1
            for c in extract_key_constants(m.get("type", "")):
                all_constants[c] += 1

        pattern = {
            "name": _generate_pattern_name(list(tactics), type_heads),
            "tactics": list(tactics),
            "frequency": len(members),
            "type_heads": dict(type_heads.most_common(5)),
            "key_constants": [c for c, _ in all_constants.most_common(5)],
            "examples": [m["name"] for m in members[:5]],
            "modules": sorted(set(m.get("module", "") for m in members)),
            "description": _describe_pattern(list(tactics), type_heads),
        }
        patterns.append(pattern)

    # Sort by frequency
    patterns.sort(key=lambda p: p["frequency"], reverse=True)

    return patterns


def _generate_pattern_name(tactics: list[str], type_heads: Counter) -> str:
    """Generate a human-readable name for a proof pattern."""
    top_head = type_heads.most_common(1)[0][0] if type_heads else "unknown"
    tactic_summary = "+".join(tactics[:3])
    return f"{top_head}_{tactic_summary}"


def _describe_pattern(tactics: list[str], type_heads: Counter) -> str:
    """Generate a description of when to apply this pattern."""
    heads = [h for h, _ in type_heads.most_common(3)]
    head_str = ", ".join(heads)
    tactic_str = ", ".join(tactics)
    return f"Use [{tactic_str}] for goals of type [{head_str}]"


def main():
    parser = argparse.ArgumentParser(
        description="Build tactic recommendation index from Pantograph invocations"
    )
    parser.add_argument(
        "--min-freq", type=int, default=1,
        help="Minimum frequency for index entries (default: 1)",
    )
    parser.add_argument(
        "--min-cluster", type=int, default=2,
        help="Minimum cluster size for proof patterns (default: 2)",
    )
    parser.add_argument(
        "--verbose", action="store_true",
        help="Detailed output",
    )
    args = parser.parse_args()

    # Load invocations
    if not os.path.isfile(TACTIC_INVOCATIONS_FILE):
        print(f"ERROR: {TACTIC_INVOCATIONS_FILE} not found", file=sys.stderr)
        print("Run `python3 scripts/pantograph-scan.py` first.", file=sys.stderr)
        sys.exit(1)

    with open(TACTIC_INVOCATIONS_FILE) as f:
        invocations = json.load(f)

    print(f"Loaded {len(invocations)} tactic invocations")

    if not invocations:
        print("No invocations to index. Exiting.")
        return

    # Build tactic index
    index = build_tactic_index(invocations, min_freq=args.min_freq)
    print(f"Built tactic index: {len(index)} pattern entries")

    if args.verbose:
        print("\nTop patterns:")
        for entry in index[:10]:
            print(f"  [{entry['head']}] {entry['pattern'][:60]}...")
            for t in entry["tactics"][:3]:
                print(f"    {t['name']}: {t['count']}x")

    # Detect proof patterns
    patterns = detect_proof_patterns(invocations, min_cluster=args.min_cluster)
    print(f"Detected {len(patterns)} proof patterns")

    if args.verbose and patterns:
        print("\nTop proof patterns:")
        for p in patterns[:10]:
            print(f"  {p['name']} ({p['frequency']}x)")
            print(f"    {p['description']}")

    # Write outputs
    with open(TACTIC_INDEX_FILE, "w") as f:
        json.dump({
            "generated": __import__("datetime").datetime.now().isoformat(),
            "invocation_count": len(invocations),
            "pattern_count": len(index),
            "entries": index,
        }, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"\nWrote {TACTIC_INDEX_FILE}")

    with open(PROOF_PATTERNS_FILE, "w") as f:
        json.dump({
            "generated": __import__("datetime").datetime.now().isoformat(),
            "pattern_count": len(patterns),
            "patterns": patterns,
        }, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print(f"Wrote {PROOF_PATTERNS_FILE}")

    # Summary stats
    all_tactics = Counter()
    for inv in invocations:
        for t in inv.get("tactics", []):
            all_tactics[t] += 1

    if all_tactics:
        print("\nTactic frequency across all proved declarations:")
        for tactic, count in all_tactics.most_common(15):
            print(f"  {tactic}: {count}")


if __name__ == "__main__":
    main()
