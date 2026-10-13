"""Exact model of PhysProof.LatticeRectangle.rectangleLoop on Site d L = (Z/L)^d,
plus SU(2)-as-unit-quaternion utilities.  Read-only study helper."""
import numpy as np

d, L = 4, 4

def shiftBy(x, mu, k):
    y = list(x); y[mu] = (y[mu] + k) % L; return tuple(y)

def forwardLeg(x, mu, n):
    return [((shiftBy(x, mu, k), mu), True) for k in range(n)]

def reverseWalk(l):
    return [(e, not b) for (e, b) in l][::-1]

def rectangleLoop(x, mu, nu, I, J):
    return (forwardLeg(x, mu, I) + forwardLeg(shiftBy(x, mu, I), nu, J)
            + reverseWalk(forwardLeg(shiftBy(x, nu, J), mu, I))
            + reverseWalk(forwardLeg(x, nu, J)))

def hits(l):
    c = {}
    for e, b in l:
        c[e] = c.get(e, 0) + 1
    return c

def plaq(xs, mu, nu):
    """plaqTuple convention: ((x,mu),+),((x+mu,nu),+),((x+nu,mu),-),((x,nu),-)"""
    return [((xs, mu), True), ((shiftBy(xs, mu, 1), nu), True),
            ((shiftBy(xs, nu, 1), mu), False), ((xs, nu), False)]

# ---------------- quaternions (SU(2)); half-trace = real part -------------
def qmul(p, q):
    a1, b1, c1, d1 = p[..., 0], p[..., 1], p[..., 2], p[..., 3]
    a2, b2, c2, d2 = q[..., 0], q[..., 1], q[..., 2], q[..., 3]
    return np.stack([a1*a2 - b1*b2 - c1*c2 - d1*d2,
                     a1*b2 + b1*a2 + c1*d2 - d1*c2,
                     a1*c2 - b1*d2 + c1*a2 + d1*b2,
                     a1*d2 + b1*c2 - c1*b2 + d1*a2], axis=-1)

def qconj(q):
    r = q.copy(); r[..., 1:] *= -1; return r

def haar(rng, shape):
    g = rng.standard_normal(shape + (4,))
    return g / np.linalg.norm(g, axis=-1, keepdims=True)

def holonomy(l, U, idx):
    """U: array (..., nlinks, 4); idx: dict edge -> column."""
    H = None
    for e, b in l:
        f = U[..., idx[e], :]
        if not b:
            f = qconj(f)
        H = f if H is None else qmul(H, f)
    if H is None:
        H = np.zeros(U.shape[:-2] + (4,)); H[..., 0] = 1
    return H
