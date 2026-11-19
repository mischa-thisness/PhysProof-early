#!/usr/bin/env python3
"""Independent float/rational recheck of MagicStateDistillationThreshold.lean.

Not kernel evidence. It enumerates the 15-bit Hamming code (positions labelled
1..15, codeword iff the labels of the set bits XOR to zero), compares the
odd-weight / total codeword mass with Bravyi-Kitaev eq. (36) at exact rational
points, bisects the threshold sextic, and evaluates the Cardano closed form.
Run: python3 -I crosscheck.py
"""
from fractions import Fraction as F
import math

counts = [0] * 16
for m in range(1 << 15):
    s = 0
    for i in range(15):
        if m >> i & 1:
            s ^= i + 1
    if s == 0:
        counts[bin(m).count("1")] += 1
print("Hamming weight distribution", counts, "total", sum(counts))
assert counts == [1, 0, 0, 35, 105, 168, 280, 435, 435, 280, 168, 105, 35, 0, 0, 1]


def eps_out(e):
    y = 1 - 2 * e
    return (1 - 15 * y**7 + 15 * y**8 - y**15) / (2 * (1 + 15 * y**8))


def eps_out_code(e):
    tot = sum(counts[w] * e**w * (1 - e) ** (15 - w) for w in range(16))
    odd = sum(counts[w] * e**w * (1 - e) ** (15 - w) for w in range(16) if w % 2)
    return odd / tot


for e in [F(1, 100), F(1, 20), F(1, 7), F(3, 10), F(1415, 10000)]:
    assert eps_out(e) == eps_out_code(e)
print("eq. (36) == odd/total codeword mass at 5 rational points")


def q(z):
    return 1 + z + z**2 - 14 * z**3 + z**4 + z**5 + z**6


lo, hi = 0.0, 1.0
for _ in range(200):
    mid = (lo + hi) / 2
    lo, hi = (mid, hi) if q(mid) > 0 else (lo, mid)
eps_star = (1 - math.sqrt(lo)) / 2
print("z* =", lo, " eps* =", eps_star, " F* = 1 - eps* =", 1 - eps_star)
w = ((206 + 3 * math.sqrt(4677)) ** (1 / 3) + (206 - 3 * math.sqrt(4677)) ** (1 / 3) - 1) / 3
z = (w - math.sqrt(w * w - 4)) / 2
print("Cardano: w* =", w, " z* =", z, " eps* =", (1 - math.sqrt(z)) / 2)
print("0.1415 - eps* =", 0.1415 - eps_star)
print("eps_out(0.1415) - 0.1415 =", float(eps_out(F(1415, 10000)) - F(1415, 10000)))
print("eps_out(0.15) =", float(eps_out(F(15, 100))), " vs 35*0.15^3 =", 35 * 0.15**3)
print("1/sqrt(35) =", 1 / math.sqrt(35))
# Repair round: Ye et al., PRL 131, 210603 (2023), arXiv:2305.15972 (abstract v2) values.
print("0.859 - (1 - eps*) =", 0.859 - (1 - eps_star), "(< 5e-4: three digits; >= 4.8e-4: not four)")
for label, f, s in [("|A^pi/4>_L", 0.8771, 0.0009), ("|H>_L", 0.9090, 0.0009), ("|T>_L", 0.8890, 0.0010)]:
    lo_e = 1 - (f - s)
    print(label, "interval", (f - s, f + s), "1-sigma lower edge minus (1 - eps*) =", (f - s) - (1 - eps_star),
          " eps_out(1-(F-s)) < 1-(F-s):", float(eps_out(F(round(lo_e * 10000), 10000))) < lo_e,
          " upper edge reaches the node record lower edge 0.94:", f + s >= 0.94)
