#!/usr/bin/env python3
"""Exact finite computations only; this is not a Lean proof or general theorem.

Row-mask dynamic programming minimizes the open-grid edge boundary at every
volume. A transition adds within-row edges and XOR edges to the preceding row.
For L <= 4 a separate whole-grid bitmask enumeration checks every DP minimum.
"""
from fractions import Fraction
import json


def profile_by_rows(side):
    if side == 0:
        return [0]
    count = 1 << side
    total = side * side
    inf = 10**6
    pop = [mask.bit_count() for mask in range(count)]
    horizontal = [
        ((mask ^ (mask >> 1)) & ((1 << (side - 1)) - 1)).bit_count()
        for mask in range(count)
    ]
    dp = [[inf] * (total + 1) for _ in range(count)]
    for mask in range(count):
        dp[mask][pop[mask]] = horizontal[mask]
    for row in range(1, side):
        nxt = [[inf] * (total + 1) for _ in range(count)]
        for mask in range(count):
            dest = nxt[mask]
            area = pop[mask]
            for previous in range(count):
                cost = (mask ^ previous).bit_count() + horizontal[mask]
                source = dp[previous]
                for volume in range(row * side + 1):
                    candidate = source[volume] + cost
                    if candidate < dest[volume + area]:
                        dest[volume + area] = candidate
        dp = nxt
    return [min(dp[mask][volume] for mask in range(count)) for volume in range(total + 1)]


def profile_by_all_subsets(side):
    total = side * side
    result = [10**6] * (total + 1)
    horizontal_mask = sum(1 << (i * side + j) for i in range(side) for j in range(side - 1))
    vertical_mask = (1 << max(0, total - side)) - 1
    for region in range(1 << total):
        boundary = ((region ^ (region >> 1)) & horizontal_mask).bit_count()
        boundary += ((region ^ (region >> side)) & vertical_mask).bit_count()
        volume = region.bit_count()
        result[volume] = min(result[volume], boundary)
    return result


def main():
    results = []
    for side in range(8):
        profile = profile_by_rows(side)
        if side <= 4:
            assert profile == profile_by_all_subsets(side)
        total = side * side
        coefficient = side // 2
        failures = [
            {"volume": volume, "minimum_boundary": boundary}
            for volume, boundary in enumerate(profile)
            if min(volume, total - volume) > coefficient * boundary
        ]
        assert not failures
        ratios = [Fraction(min(volume, total - volume), boundary)
                  for volume, boundary in enumerate(profile) if boundary > 0]
        maximum = max(ratios, default=Fraction(0))
        assert maximum == coefficient
        results.append({
            "L": side,
            "tested_all_volumes_and_all_row_masks": True,
            "independent_all_subset_crosscheck": side <= 4,
            "minimum_boundary_by_volume": profile,
            "floor_coefficient": coefficient,
            "max_volume_to_boundary_ratio": str(maximum),
            "counterexamples": failures,
        })
    print(json.dumps({
        "evidence_grade": "Exact finite computation; not a formal proof or general-L certification",
        "claim_tested": "min(card A,card complement A) <= floor(L/2) * boundary A",
        "results": results,
    }, indent=2))


if __name__ == "__main__":
    main()
