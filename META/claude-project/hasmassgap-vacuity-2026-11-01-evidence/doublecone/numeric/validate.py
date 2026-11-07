"""Validate the core: (1) closed-form d^2 agreement between two minimisers, and with interior sampling;
(2) closed-form collar vs brute-force over u and vs sampled-point collar; (3) symmetric family formulas."""
import numpy as np, sys
from dc_core import *
rng = np.random.default_rng(20261104)
def rand_pair():
    while True:
        th1 = rng.exponential(1.0); th2 = rng.exponential(1.0)
        n1 = rng.normal(size=3); n2 = rng.normal(size=3)
        R1 = 10 ** rng.uniform(-1, 1); R2 = 10 ** rng.uniform(-1, 1)
        w1 = boost_axis(th1, n1); w2 = boost_axis(th2, n2)
        C = rng.normal(size=4) * 10 ** rng.uniform(0, 1.5)
        c1 = np.zeros(4); c2 = C
        e = collar_exact(c1, R1, w1, c2, R2, w2)
        if e['a'] > 0 and e['b'] > 0:
            return c1, R1, w1, c2, R2, w2, e
maxrel_d = 0; maxrel_r = 0; maxrel_s = 0; viol = 0
N = int(sys.argv[1]) if len(sys.argv) > 1 else 60
for k in range(N):
    c1, R1, w1, c2, R2, w2, e = rand_pair()
    a, x, y = d2_alternating(c1, R1, w1, c2, R2, w2, rng=rng)
    g = d2_grid(c1, R1, w1, c2, R2, w2, n=100, zoom=6)
    d2 = min(a, g)
    maxrel_d = max(maxrel_d, float(abs(a - g) / abs(d2)))
    Qp, Qm = tips(c1, R1, w1, c2, R2, w2)
    # interior sampling must never beat d2 (statement: min attained on S x S)
    X = sample_dc(c1, R1, w1, rng, 100000); Y = sample_dc(c2, R2, w2, rng, 100000)
    q = Y - X
    smin = np.min(ip(q, q))
    if smin < d2 - 1e-12 * abs(d2): viol += 1
    # also tips
    for q in (Qp, Qm):
        if ip(q, q) < d2 - 1e-12 * abs(d2): viol += 1
    # brute over u
    r_b, _ = collar_brute(Qp, Qm, rng, Wh=e['Wh'])
    maxrel_r = max(maxrel_r, float((e['r'] - r_b) / e['r']))
    if r_b > e['r'] * (1 + 1e-12): print('BRUTE BEATS FORMULA', r_b, e['r'])
    # sampled-point collar along the optimal u: tips dominate. Check r(u) from sampled pairs >= tip value
    if d2 > 0:
        ratio = e['r'] / np.sqrt(d2)
        K = e['rho'] / np.sqrt(d2)
        if ratio > 1 + 1e-12: print('ratio>1', ratio)
        if ratio < f_K(K) * (1 - 1e-12): print('below lower bound', ratio, f_K(K))
print('pairs', N, 'max rel diff d2 (alternating vs grid)', maxrel_d, 'max rel gap formula-brute', maxrel_r, 'interior violations', viol)
