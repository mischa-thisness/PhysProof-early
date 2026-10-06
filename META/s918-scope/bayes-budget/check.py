#!/usr/bin/env python3
"""s918 scout (Claude Opus): numeric check of the in-class expected Bayes budget.

Target (decision s917-inclass-expected-bayes-budget):
  E_{x ~ k_theta^n} [ totalProgress (codeLen (bayesLearner w k x hev) x) n ]
     <= log(1/w theta) + n log(1 + (A-1)/n) <= log(1/w theta) + (A-1).

Conventions, matching the Lean definitions (not chosen here):
  * natural logs (infoContent = -Real.log), real-valued code lengths;
  * plug-in reading: the model at step s is the Bayes posterior predictive after
    s symbols, used as a per-symbol code for the WHOLE history; the model is not
    charged; undiscounted sum;
  * stepReward t = C t (t+1) - C (t+1) (t+1),  C s t = sum_{i<t} -log q_s(x_i);
  * expectation = exact finite sum over strings of length n, weighted by
    prod_i k_theta(x_i).

Two independent computations of the total:
  (a) brute force: enumerate strings, sum the step rewards literally;
  (b) counts: total = -log seqEvidence(n) - codeLen(q_n, x, n) (the kernel-checked
      identity bayes_total_reward_eq), which depends only on the type at n, so the
      expectation is a multinomial sum. (a) and (b) are cross-checked for small n.
"""
import itertools
import math
import random
import sys


def logsumexp(xs):
    m = max(xs)
    if m == -math.inf:
        return -math.inf
    return m + math.log(sum(math.exp(x - m) for x in xs))


def predictive(w, K, counts):
    """Posterior predictive after data with symbol counts `counts` (log-space)."""
    A = len(K[0])
    logpost = []
    for wt, kt in zip(w, K):
        if wt == 0:
            logpost.append(-math.inf)
            continue
        s = math.log(wt)
        ok = True
        for a in range(A):
            if counts[a] > 0:
                if kt[a] == 0:
                    ok = False
                    break
                s += counts[a] * math.log(kt[a])
        logpost.append(s if ok else -math.inf)
    logZ = logsumexp(logpost)
    post = [math.exp(lp - logZ) for lp in logpost]
    q = [sum(post[j] * K[j][a] for j in range(len(K))) for a in range(A)]
    return q, logZ  # logZ = log seqEvidence


def total_bruteforce(w, K, x):
    """Literal sum of step rewards, eq.(5) plug-in reading."""
    A = len(K[0])
    n = len(x)
    qs = []
    counts = [0] * A
    for t in range(n + 1):
        q, _ = predictive(w, K, counts)
        qs.append(q)
        if t < n:
            counts[x[t]] += 1

    def C(s, t):
        return sum(-math.log(qs[s][x[i]]) for i in range(t))

    return sum(C(t, t + 1) - C(t + 1, t + 1) for t in range(n))


def total_counts(w, K, counts):
    q, logZ = predictive(w, K, counts)
    return -logZ + sum(c * math.log(q[a]) for a, c in enumerate(counts) if c > 0)


def compositions(n, A):
    if A == 1:
        yield (n,)
        return
    for c in range(n + 1):
        for rest in compositions(n - c, A - 1):
            yield (c,) + rest


def log_multinom(n, counts):
    return math.lgamma(n + 1) - sum(math.lgamma(c + 1) for c in counts)


def expected_total(w, K, p, n):
    """E over x ~ p^n of the total, exact multinomial sum; also max over strings."""
    A = len(p)
    E = 0.0
    mx = -math.inf
    for c in compositions(n, A):
        lp = log_multinom(n, c) + sum(ci * math.log(p[a]) for a, ci in enumerate(c) if ci > 0)
        tot = total_counts(w, K, list(c))
        E += math.exp(lp) * tot
        mx = max(mx, tot)
    return E, mx


def expected_kl_emp(p, n):
    """E[KL(emp_n || p)] exactly, and the Jensen bound log(1 + (A-1)/n)."""
    A = len(p)
    E = 0.0
    for c in compositions(n, A):
        lp = log_multinom(n, c) + sum(ci * math.log(p[a]) for a, ci in enumerate(c) if ci > 0)
        kl = sum((ci / n) * math.log((ci / n) / p[a]) for a, ci in enumerate(c) if ci > 0)
        E += math.exp(lp) * kl
    return E


def bound_mid(wth, A, n):
    return -math.log(wth) + (n * math.log(1 + (A - 1) / n) if n > 0 else 0.0)


def bound_top(wth, A):
    return -math.log(wth) + (A - 1)


def crosscheck(w, K, n_max, label):
    """(a) vs (b) on every string up to n_max, plus E[total] by enumeration vs multinomial."""
    A = len(K[0])
    worst = 0.0
    for n in range(1, n_max + 1):
        for x in itertools.product(range(A), repeat=n):
            counts = [x.count(a) for a in range(A)]
            d = abs(total_bruteforce(w, K, list(x)) - total_counts(w, K, counts))
            worst = max(worst, d)
    print(f"  [crosscheck {label}] max |bruteforce - counts identity| over all strings n<= {n_max}: {worst:.2e}")
    return worst


def run_class(label, w, K, th, ns):
    A = len(K[0])
    p = K[th]
    print(f"\n== {label}: A={A}, |Theta|={len(K)}, w(theta)={w[th]}, truth={p}")
    print(f"   {'n':>4} {'E[total]':>10} {'mid bound':>10} {'top bound':>10} {'slack_mid':>10} {'max_x total':>11} {'nE[KL(emp||p)]':>15} {'n log(1+(A-1)/n)':>17}")
    rows = []
    for n in ns:
        E, mx = expected_total(w, K, p, n)
        bm, bt = bound_mid(w[th], A, n), bound_top(w[th], A)
        ekl = n * expected_kl_emp(p, n) if (n <= 400 or A == 2) else float("nan")
        rows.append((n, E, bm, bt, mx))
        print(f"   {n:>4} {E:>10.4f} {bm:>10.4f} {bt:>10.4f} {bm - E:>10.4f} {mx:>11.4f} {ekl:>15.4f} {n * math.log(1 + (A - 1) / n):>17.4f}")
        assert E <= bm + 1e-9, ("VIOLATION mid", label, n, E, bm)
        assert bm <= bt + 1e-12
    return rows


def main():
    random.seed(918)
    # --- critic class 1: two coins {1/4, 3/4}, uniform prior, truth the first.
    # Symbol 0 has prob P(0). Truth k(0) = 1/4.
    K1 = [[0.25, 0.75], [0.75, 0.25]]
    w1 = [0.5, 0.5]
    crosscheck(w1, K1, 10, "two coins")
    run_class("critic class 1 (two coins 1/4,3/4)", w1, K1, 0, list(range(1, 15)) + [20, 30, 50, 100, 200, 400, 1000])

    # --- critic class 2: three coins {0.1,0.5,0.9}, prior (0.2,0.3,0.5), truth the middle.
    K2 = [[0.1, 0.9], [0.5, 0.5], [0.9, 0.1]]
    w2 = [0.2, 0.3, 0.5]
    crosscheck(w2, K2, 9, "three coins")
    run_class("critic class 2 (three coins 0.1,0.5,0.9)", w2, K2, 1, list(range(1, 13)) + [20, 50, 100, 400, 1000])

    # --- class 3: a ternary 3-hypothesis class with w(theta)=0.3 (critic's ternary class was
    # not recorded; this one matches its bound column 2.303 at n=1 and 2.989 at n=8).
    K3 = [[0.2, 0.3, 0.5], [0.6, 0.2, 0.2], [1 / 3, 1 / 3, 1 / 3]]
    w3 = [0.3, 0.4, 0.3]
    crosscheck(w3, K3, 6, "ternary")
    run_class("class 3 (ternary, own choice)", w3, K3, 0, list(range(1, 9)) + [20, 50, 100, 200])

    # --- dense grid class: truth = 1/2 inside a grid of m coins (learner ~ continuous Bayes).
    m = 41
    K4 = [[j / (m + 1), 1 - j / (m + 1)] for j in range(1, m + 1)]
    w4 = [1 / m] * m
    th4 = m // 2
    run_class(f"dense grid of {m} coins, truth 1/2, uniform prior", w4, K4, th4, [1, 2, 5, 10, 20, 50, 100, 200, 400, 1000, 3000])

    # --- truth with a near-duplicate neighbour (posterior cannot separate them for a long time).
    K5 = [[0.5, 0.5], [0.52, 0.48], [0.9, 0.1]]
    w5 = [0.05, 0.05, 0.9]
    run_class("truth 0.5, near-duplicate 0.52, heavy wrong 0.9 (w theta=0.05)", w5, K5, 0, [1, 2, 5, 10, 20, 50, 100, 200, 400, 1000, 3000])

    # --- random search for violations and for the tightest case (smallest relative slack).
    print("\n== random search: exact E[total] vs bounds (A in {2,3}, |Theta| in 2..5, n in 1..12)")
    best_ratio = (-1, None)
    best_excess_over_A1 = (-1, None)
    min_slack = (math.inf, None)
    trials = 0
    for _ in range(int(sys.argv[1]) if len(sys.argv) > 1 else 400):
        A = random.choice([2, 3])
        T = random.randint(2, 5)
        K = []
        for _j in range(T):
            v = [random.random() ** 3 + 1e-3 for _a in range(A)]
            s = sum(v)
            K.append([vi / s for vi in v])
        wv = [random.random() ** 2 + 1e-3 for _j in range(T)]
        s = sum(wv)
        wv = [x / s for x in wv]
        th = random.randrange(T)
        for n in [1, 2, 3, 5, 8, 12]:
            E, _ = expected_total(wv, K, K[th], n)
            bm = bound_mid(wv[th], A, n)
            trials += 1
            assert E <= bm + 1e-9, ("VIOLATION", A, T, K, wv, th, n, E, bm)
            excess = E + math.log(wv[th])  # E - log(1/w)
            ratio = excess / (n * math.log(1 + (A - 1) / n))
            if ratio > best_ratio[0]:
                best_ratio = (ratio, (A, T, [[round(a, 4) for a in k] for k in K], [round(x, 4) for x in wv], th, n, E, bm))
            if excess / (A - 1) > best_excess_over_A1[0]:
                best_excess_over_A1 = (excess / (A - 1), (A, T, n, E, -math.log(wv[th])))
            if bm - E < min_slack[0]:
                min_slack = (bm - E, (A, T, n, E, bm))
    print(f"   trials (class, n) pairs: {trials}; violations: 0 (asserted)")
    print(f"   max (E - log 1/w)/(n log(1+(A-1)/n)) = {best_ratio[0]:.4f} at {best_ratio[1]}")
    print(f"   max (E - log 1/w)/(A-1)              = {best_excess_over_A1[0]:.4f} at {best_excess_over_A1[1]}")
    print(f"   min absolute slack (mid bound - E)    = {min_slack[0]:.4f} at {min_slack[1]}")


if __name__ == "__main__":
    main()
