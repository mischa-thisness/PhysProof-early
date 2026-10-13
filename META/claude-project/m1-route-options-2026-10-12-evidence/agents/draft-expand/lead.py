# Leading strong-coupling coefficient of W(I,J) for SU(2) on the side-4 torus.
# Loop word follows LatticeRectangle.rectangleLoop exactly (x = 0, mu = 0, nu = 1).
# Minimal Z2 fillings live in the (mu,nu) plane (projection argument); in 2D there are
# exactly two fillings F and F + T^2. Leading term: W ~ (beta/2)^k * K,
# K = E_Haar[ (1/2)tr U_C * prod_{p in F_min} tr U_p ]  (summed over minimal fillings).
import numpy as np, itertools, sys
L = 4
def lid(x, y, d): return ((x % L) * L + (y % L)) * 2 + d   # link id
NL = 2 * L * L
def loop(I, J):
    w = []
    for k in range(I): w.append((lid(k, 0, 0), True))
    for k in range(J): w.append((lid(I, k, 1), True))
    for k in reversed(range(I)): w.append((lid(k, J, 0), False))
    for k in reversed(range(J)): w.append((lid(0, k, 1), False))
    return w
def plaq(x, y): return [(lid(x, y, 0), True), (lid(x + 1, y, 1), True), (lid(x, y + 1, 0), False), (lid(x, y, 1), False)]
PL = [(x, y) for x in range(L) for y in range(L)]
def bdry(F):
    c = np.zeros(NL, int)
    for (x, y) in F:
        for (e, s) in plaq(x, y): c[e] ^= 1
    return c
def fillings(I, J):
    c = np.zeros(NL, int)
    for (e, s) in loop(I, J): c[e] ^= 1
    # solve over Z2 by brute force on 2^16 (fine)
    sols = []
    for m in range(1 << 16):
        F = [PL[i] for i in range(16) if m >> i & 1]
        if (bdry(F) == c).all(): sols.append(F)
        if len(sols) == 2: break
    return sols
def qmul(a, b):
    w1, x1, y1, z1 = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    w2, x2, y2, z2 = b[..., 0], b[..., 1], b[..., 2], b[..., 3]
    return np.stack([w1*w2 - x1*x2 - y1*y2 - z1*z2, w1*x2 + x1*w2 + y1*z2 - z1*y2,
                     w1*y2 - x1*z2 + y1*w2 + z1*x2, w1*z2 + x1*y2 - y1*x2 + z1*w2], -1)
def conj(a): return a * np.array([1, -1, -1, -1])
def hol(U, word):
    h = None
    for (e, s) in word:
        u = U[:, e] if s else conj(U[:, e])
        h = u if h is None else qmul(h, u)
    return h
def est(I, J, n=400000, batches=10, seed=1):
    sols = fillings(I, J)
    k = min(len(F) for F in sols)
    mins = [F for F in sols if len(F) == k]
    rng = np.random.default_rng(seed)
    vals = []
    for b in range(batches):
        U = rng.normal(size=(n, NL, 4)); U /= np.linalg.norm(U, axis=-1, keepdims=True)
        wC = hol(U, loop(I, J))[:, 0]
        tot = np.zeros(n)
        for F in mins:
            pr = np.ones(n)
            for (x, y) in F: pr *= 2 * hol(U, plaq(x, y))[:, 0]
            tot += pr
        vals.append(wC * tot)
    v = np.concatenate(vals)
    return k, len(mins), v.mean(), v.std() / np.sqrt(len(v))
if __name__ == "__main__":
    pairs = [tuple(map(int, s.split(','))) for s in sys.argv[1:]]
    for (I, J) in pairs:
        k, m, mu, se = est(I, J)
        print(f"I={I} J={J}  k={k} nmin={m}  K={mu:+.5f} +- {se:.5f}  z={mu/se:+.1f}  2^-k={2.0**-k:.5f}", flush=True)
