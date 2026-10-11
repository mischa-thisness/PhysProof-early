#!/usr/bin/env python3
"""Count equational laws on magmas by order, as the Equational Theories Project does.

Companion to Papers/math-2-0/ ("Math 2.0, Compiled"), section "Two exact counts".
Exact enumeration in Python; NOT kernel-checked.

A law of order n is an equation w1 = w2 between magma words with n multiplications
in total. Laws are identified up to renaming variables and swapping the two sides.
Trivial laws w = w are excluded, except x = x (order 0), which the ETP keeps as its
equation 1. With these conventions the counts for orders 0..4 are 2, 5, 39, 364, 4284,
which sum to 4694, the ETP's number of laws (arXiv:2512.07087, abstract). The same
enumeration at order 5 lets one check Tao's estimates in his 2026-09-07 thread:
about 3 billion implications at order five, and about 40 billion for pairs of
order-four laws.

Usage: python3 Papers/math-2-0/etp-law-count.py      (takes a few seconds)
"""

from functools import lru_cache
from math import comb


@lru_cache(None)
def shapes(n):
    """Binary tree shapes with n internal nodes ('L' is a leaf)."""
    if n == 0:
        return ("L",)
    out = []
    for i in range(n):
        for a in shapes(i):
            for b in shapes(n - 1 - i):
                out.append(("N", a, b))
    return tuple(out)


def leaves(t):
    return 1 if t == "L" else leaves(t[1]) + leaves(t[2])


def set_partitions(m):
    """Restricted growth strings of length m: variable assignments up to renaming."""
    res = []

    def rec(prefix, top):
        if len(prefix) == m:
            res.append(tuple(prefix))
            return
        for v in range(top + 2):
            rec(prefix + [v], max(top, v))

    rec([], -1)
    return res


def fill(t, labels, i=0):
    if t == "L":
        return labels[i], i + 1
    a, i = fill(t[1], labels, i)
    b, i = fill(t[2], labels, i)
    return ("*", a, b), i


def canonical(w1, w2):
    """Rename variables by first occurrence, reading w1 then w2."""
    m = {}

    def rl(t):
        if isinstance(t, int):
            m.setdefault(t, len(m))
            return m[t]
        return ("*", rl(t[1]), rl(t[2]))

    return rl(w1), rl(w2)


def laws_of_order(order):
    seen = set()
    for n1 in range(order + 1):
        for s1 in shapes(n1):
            for s2 in shapes(order - n1):
                for lab in set_partitions(leaves(s1) + leaves(s2)):
                    w1, i = fill(s1, lab)
                    w2, _ = fill(s2, lab, i)
                    if w1 == w2 and not (order == 0 and w1 == 0):
                        continue  # trivial law, except x = x
                    a, b = repr(canonical(w1, w2)), repr(canonical(w2, w1))
                    seen.add(min(a, b))  # identify w1 = w2 with w2 = w1
    return len(seen)


def main():
    counts = [laws_of_order(k) for k in range(6)]
    upto4 = sum(counts[:5])
    print("laws of order 0..5:", counts)
    print("laws of order <= 4:", upto4, "(ETP: 4694)")
    print("implications (ordered pairs of distinct laws), order <= 4:", upto4 * (upto4 - 1),
          "(ETP: 22028942)")
    c5 = counts[5]
    print(f"order exactly 5: {c5} laws, {c5 * (c5 - 1):,} ordered pairs (~{c5 * (c5 - 1) / 1e9:.2f} billion)")
    u5 = sum(counts)
    print(f"order <= 5: {u5} laws, {u5 * (u5 - 1):,} ordered pairs (~{u5 * (u5 - 1) / 1e9:.2f} billion)")
    c4 = counts[4]
    print(f"pairs of order-4 laws x order-4 laws: {comb(c4, 2) * c4:,} (~{comb(c4, 2) * c4 / 1e9:.1f} billion)")
    print(f"pairs of laws of order <= 4 x laws of order <= 4: {comb(upto4, 2) * upto4:,} "
          f"(~{comb(upto4, 2) * upto4 / 1e9:.1f} billion)")
    assert upto4 == 4694 and upto4 * (upto4 - 1) == 22028942


if __name__ == "__main__":
    main()
