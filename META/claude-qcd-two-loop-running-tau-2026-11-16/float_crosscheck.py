"""Floating-point cross-check of the numbers quoted in QCDTwoLoopRunning.lean docstrings
and in the receipt. Not kernel evidence: the Lean module proves its brackets with exact
rationals. Run: python3 -I float_crosscheck.py"""
from math import log, pi

def b0(nf): return 11 - 2 * nf / 3
def b1(nf): return 102 - 38 * nf / 3

def G(a, B0, B1):
    return 1 / (B0 * a) + (B1 / B0 ** 2) * log(a / (B0 + B1 * a)) if B1 else 1 / (B0 * a)

def solve(f, lo, hi):
    for _ in range(300):
        m = (lo + hi) / 2
        if f(lo) * f(m) <= 0: hi = m
        else: lo = m
    return (lo + hi) / 2

def run(alpha, mu0, mu, nf, two):
    B0, B1 = b0(nf), (b1(nf) if two else 0)
    t = G(alpha / (4 * pi), B0, B1) + log(mu ** 2 / mu0 ** 2)
    return 4 * pi * solve(lambda x: G(x, B0, B1) - t, 1e-6, 0.5)

MZ, MB, MC, MT = 91.1880, 4.183, 1.273, 1.77693
for two in (True, False):
    tag = "two-loop" if two else "one-loop"
    for a in (0.1171, 0.1180, 0.1189):
        ab = run(a, MZ, MB, 5, two)
        at4 = run(ab, MB, MT, 4, two)
        ac = run(ab, MB, MC, 4, two)
        at3 = run(ac, MC, MT, 3, two)
        print(f"{tag} alpha_s(MZ)={a:.4f}: alpha_s(mb)={ab:.5f} alpha4(mtau)={at4:.5f} "
              f"alpha_s(mc)={ac:.5f} alpha3(mtau)={at3:.5f}")
