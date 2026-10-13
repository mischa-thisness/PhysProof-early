"""SU(2) Wilson action exp(-beta * sum_p (1 - 1/2 tr U_p)) on the periodic 4^4 torus,
plaquettes = all (x, mu<nu) (same as torusPlaquettes 4 4).  Kennedy-Pendleton heat bath,
checkerboard, numpy.  Measures W(I,J) = <1/2 tr rectangleLoop(x,mu,nu,I,J)> averaged over
all x and the 6 planes mu<nu (the (nu,mu) loop is the reversed path: same SU(2) trace).
Usage: python3 heatbath.py beta ntherm nmeas seed out.npz"""
import sys, numpy as np
from lattice import qmul, qconj

L, D = 4, 4

def roll(a, k, mu):
    # a[x] -> a[x + k*mu]  (value at site x+k mu brought to x)
    return np.roll(a, -k, axis=mu)

def staple_sum(U, mu):
    S = np.zeros(U.shape[:4] + (4,))
    for nu in range(D):
        if nu == mu:
            continue
        Un, Um = U[..., nu, :], U[..., mu, :]
        up = qmul(qmul(roll(Un, 1, mu), qconj(roll(Um, 1, nu))), qconj(Un))
        Un_m = roll(Un, -1, nu)            # U(x-nu, nu)
        Um_m = roll(Um, -1, nu)            # U(x-nu, mu)
        Un_pm = roll(roll(Un, 1, mu), -1, nu)  # U(x+mu-nu, nu)
        lo = qmul(qmul(qconj(Un_pm), qconj(Um_m)), Un_m)
        S += up + lo
    return S

def kp_x0(rng, a):
    """sample x0 in [-1,1] with density ~ sqrt(1-x0^2) exp(a x0), a>0 (Kennedy-Pendleton)."""
    n = a.shape[0]
    out = np.empty(n); todo = np.arange(n)
    while todo.size:
        aa = a[todo]
        r1, r2, r3, r4 = (1 - rng.random((4, todo.size)))
        lam2 = -(np.log(r1) + np.cos(2 * np.pi * r2) ** 2 * np.log(r3)) / (2 * aa)
        ok = r4 ** 2 <= 1 - lam2
        out[todo[ok]] = 1 - 2 * lam2[ok]
        todo = todo[~ok]
    return out

def random_su2_with_x0(rng, x0):
    n = x0.shape[0]
    v = rng.standard_normal((n, 3)); v /= np.linalg.norm(v, axis=1, keepdims=True)
    r = np.sqrt(np.clip(1 - x0 ** 2, 0, None))
    return np.concatenate([x0[:, None], r[:, None] * v], axis=1)

parity = np.indices((L,) * D).sum(axis=0) % 2

def sweep(U, beta, rng):
    for mu in range(D):
        for par in (0, 1):
            S = staple_sum(U, mu)
            mask = parity == par
            V = S[mask]
            k = np.linalg.norm(V, axis=1)
            Vhat = V / k[:, None]
            x0 = kp_x0(rng, beta * k)
            X = random_su2_with_x0(rng, x0)
            Unew = qmul(X, qconj(Vhat))       # tr(U V) = k tr(X)
            sl = U[..., mu, :]
            sl[mask] = Unew

def line(U, mu, n):
    """P(x) = U(x,mu) U(x+mu,mu) ... (n factors)"""
    P = np.zeros(U.shape[:4] + (4,)); P[..., 0] = 1
    Um = U[..., mu, :]
    for k in range(n):
        P = qmul(P, roll(Um, k, mu))
    return P

def wilson(U, IJs):
    res = {}
    maxn = max(max(I, J) for I, J in IJs)
    lines = {(mu, n): line(U, mu, n) for mu in range(D) for n in sorted({x for p in IJs for x in p})}
    for (I, J) in IJs:
        acc = 0.0
        for mu in range(D):
            for nu in range(mu + 1, D):
                A = lines[(mu, I)]; B = roll(lines[(nu, J)], I, mu)
                C = roll(lines[(mu, I)], J, nu); Dd = lines[(nu, J)]
                H = qmul(qmul(qmul(A, B), qconj(C)), qconj(Dd))
                acc += H[..., 0].mean()
        res[(I, J)] = acc / 6
    return res

if __name__ == "__main__":
    beta = float(sys.argv[1]); ntherm = int(sys.argv[2]); nmeas = int(sys.argv[3])
    seed = int(sys.argv[4]); out = sys.argv[5]
    IJs = [(1, 1), (2, 2), (3, 3), (5, 5), (5, 1), (3, 5), (4, 4), (5, 13), (13, 13), (9, 9), (6, 6)]
    rng = np.random.default_rng(seed)
    U = np.zeros((L,) * D + (D, 4)); U[..., 0] = 1     # cold start
    for _ in range(ntherm):
        sweep(U, beta, rng)
    data = {p: [] for p in IJs}; plaq = []
    for it in range(nmeas):
        sweep(U, beta, rng)
        w = wilson(U, IJs)
        for p in IJs:
            data[p].append(w[p])
    np.savez(out, beta=beta, IJs=np.array(IJs), W=np.array([data[p] for p in IJs]))
