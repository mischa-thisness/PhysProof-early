#!/usr/bin/env python3
"""Empirical statement audit only; not a substitute for the Lean proof."""
import json
from itertools import combinations_with_replacement
from random import Random


def check(L, a):
    S = sum(a)
    mixed = sum(0 < x < L for x in a)
    spread = max(a) - min(a) if a else 0
    lhs = min(S, L * L - S)
    rhs = (L // 2) * (mixed + spread)
    assert lhs <= rhs, (L, a, lhs, rhs)


counts = {}
for L in range(11):
    count = 0
    for a in combinations_with_replacement(range(L + 1), L):
        check(L, a)
        count += 1
    counts[L] = count
rng = Random(20261103)
for _ in range(25000):
    L = rng.randrange(1, 201)
    check(L, [rng.randrange(L + 1) for _ in range(L)])
print(json.dumps({"evidence": "empirical statement audit, not formal proof",
    "exhaustive_multisets_by_L": counts,
    "exhaustive_total": sum(counts.values()), "random_ordered_profiles": 25000,
    "random_side_range": [1, 200], "seed": 20261103,
    "counterexamples": 0}, indent=2))
