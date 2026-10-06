#!/usr/bin/env python3
"""s918 scout (Claude Opus): where is the in-class expected budget tightest, and is the
(A-1) term necessary?  Reuses check.py's exact multinomial expectation.

1. n = 1 closed-form necessity witness: truth theta = coin with P(1) = eta, w(theta) = 1 - eps,
   one other hypothesis = the point mass on symbol 1 (only theta needs full support).
   For a != 1, total_1(a) = log(1/(1-eps)) exactly; so
     E[total_1] - log(1/w theta) = eta * log( (eps + (1-eps) eta^2) (1-eps) / ((1-eps) eta + eps)^2 ),
   positive iff the rational argument exceeds 1.
2. Adversarial scan: theta plus point masses / grids, maximise (E - log 1/w)/(A-1) over n <= 40.
"""
import importlib.util
import math
import os
import random

spec = importlib.util.spec_from_file_location(
    "chk", os.path.join(os.path.dirname(os.path.abspath(__file__)), "check.py"))
chk = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chk)


def witness_n1(eta, eps):
    K = [[1 - eta, eta], [0.0, 1.0]]
    w = [1 - eps, eps]
    E, _ = chk.expected_total(w, K, K[0], 1)
    closed = eta * math.log((eps + (1 - eps) * eta ** 2) * (1 - eps) / ((1 - eps) * eta + eps) ** 2)
    R_num = (eps + (1 - eps) * eta ** 2) * (1 - eps)
    R_den = ((1 - eps) * eta + eps) ** 2
    return E, E + math.log(1 - eps), closed, R_num / R_den


def main():
    print("== n=1 necessity witness (truth P(1)=eta, w=1-eps; other = point mass on 1)")
    for eta, eps in [(0.01, 0.01), (0.1, 0.1), (0.05, 0.02), (0.25, 0.25), (0.5, 0.5)]:
        E, ex, closed, R = witness_n1(eta, eps)
        print(f"   eta={eta:<5} eps={eps:<5} E[total_1]={E:.6f}  E - log(1/w)={ex:+.6f}  closed form={closed:+.6f}  R={R:.4f}")
    # Exact rationals for the cleanest witness eta = eps = 1/10.
    from fractions import Fraction as F
    eta = eps = F(1, 10)
    R = (eps + (1 - eps) * eta ** 2) * (1 - eps) / ((1 - eps) * eta + eps) ** 2
    print(f"   exact R at eta=eps=1/10: {R} = {float(R):.6f} (>1 => E[total_1] > log(1/w theta))")

    print("\n== adversarial scan, A = 2: theta = coin P(0)=p, plus m alternatives; max (E - log1/w)/(A-1)")
    best = (-1.0, None)
    for p0 in [0.5, 0.3, 0.1, 0.03]:
        for wth in [0.98, 0.9, 0.7, 0.5, 0.3, 0.1]:
            for alts in ["pm0", "pm1", "pm01", "grid5", "grid21"]:
                if alts == "pm0":
                    K = [[p0, 1 - p0], [1.0, 0.0]]
                elif alts == "pm1":
                    K = [[p0, 1 - p0], [0.0, 1.0]]
                elif alts == "pm01":
                    K = [[p0, 1 - p0], [1.0, 0.0], [0.0, 1.0]]
                else:
                    m = int(alts[4:])
                    K = [[p0, 1 - p0]] + [[j / (m + 1), 1 - j / (m + 1)] for j in range(1, m + 1)]
                T = len(K)
                w = [wth] + [(1 - wth) / (T - 1)] * (T - 1)
                for n in [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 40]:
                    E, _ = chk.expected_total(w, K, K[0], n)
                    assert E <= chk.bound_mid(wth, 2, n) + 1e-9
                    ex = E + math.log(wth)
                    if ex > best[0]:
                        best = (ex, (p0, wth, alts, n, E, -math.log(wth), chk.bound_mid(wth, 2, n)))
    print(f"   max E - log(1/w theta) = {best[0]:.4f}  (A-1 = 1)  at p0, w, alts, n, E, log1/w, mid = {best[1]}")

    print("\n== adversarial scan, A = 3: theta + the 3 point masses / random alternatives")
    random.seed(9183)
    best3 = (-1.0, None)
    for trial in range(300):
        v = [random.random() ** 2 + 0.02 for _ in range(3)]
        s = sum(v)
        p = [x / s for x in v]
        wth = random.choice([0.95, 0.8, 0.6, 0.4, 0.2])
        K = [p, [1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, 0.0, 1.0]]
        extra = random.randint(0, 3)
        for _ in range(extra):
            u = [random.random() ** 3 + 1e-3 for _ in range(3)]
            su = sum(u)
            K.append([x / su for x in u])
        T = len(K)
        w = [wth] + [(1 - wth) / (T - 1)] * (T - 1)
        for n in [1, 2, 3, 5, 8, 12]:
            E, _ = chk.expected_total(w, K, p, n)
            assert E <= chk.bound_mid(wth, 3, n) + 1e-9
            ex = E + math.log(wth)
            if ex > best3[0]:
                best3 = (ex, ([round(x, 3) for x in p], wth, T, n, E, chk.bound_mid(wth, 3, n)))
    print(f"   max E - log(1/w theta) = {best3[0]:.4f}  (A-1 = 2)  at {best3[1]}")


if __name__ == "__main__":
    main()
