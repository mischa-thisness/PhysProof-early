"""Core numerics for two double cones in 3+1. Signature (-,+,+,+).
A double cone is (c, R, w): centre c, radius R>0, unit future timelike axis w.
Tips: c -+ R w. Equatorial sphere S: c + R n, n unit spacelike, n.w = 0.
All arithmetic in numpy.longdouble (64-bit mantissa) unless stated.
"""
import numpy as np
LD = np.longdouble
ETA = np.array([-1, 1, 1, 1], dtype=LD)

def ip(a, b):
    return np.sum(ETA * a * b, axis=-1)

def boost_axis(theta, nvec=(1, 0, 0)):
    n = np.array(nvec, dtype=LD)
    n = n / np.sqrt(np.sum(n * n))
    w = np.zeros(4, dtype=LD)
    w[0] = np.cosh(LD(theta))
    w[1:] = np.sinh(LD(theta)) * n
    return w

def frame(w):
    """Orthonormal spatial triad orthogonal to the unit timelike w."""
    w = np.asarray(w, dtype=LD)
    es = []
    for k in range(1, 4):
        b = np.zeros(4, dtype=LD)
        b[k] = 1
        b = b + ip(b, w) * w  # remove the w component: w.w = -1
        for f in es:
            b = b - ip(b, f) * f
        nb = np.sqrt(ip(b, b))
        es.append(b / nb)
    return np.array(es)

def sphere_points(c, R, w, n3):
    """n3: (...,3) unit vectors in the rest frame of w."""
    F = frame(w)
    return np.asarray(c, dtype=LD) + R * np.einsum('...i,ij->...j', n3, F)

def sph(theta, phi):
    return np.stack([np.sin(theta) * np.cos(phi), np.sin(theta) * np.sin(phi), np.cos(theta)], axis=-1)

def inner_min(x, c2, R2, w2):
    """min_{y in S2} (y-x)^2, closed form, with the minimiser. x: (...,4)."""
    z = np.asarray(c2, dtype=LD) - x
    zw = ip(z, w2)
    # perp part
    zp = z + zw[..., None] * w2
    pn = np.sqrt(np.maximum(ip(zp, zp), LD(0)))
    val = (pn - R2) ** 2 - zw ** 2
    return val, zp, pn

def d2_alternating(c1, R1, w1, c2, R2, w2, starts=64, iters=200, rng=None):
    """Alternating closed-form minimisation of (y-x)^2 on S1 x S2."""
    rng = rng or np.random.default_rng(0)
    best = LD(np.inf)
    bestxy = None
    v = rng.normal(size=(starts, 3)).astype(LD)
    v /= np.sqrt(np.sum(v * v, axis=1, keepdims=True))
    x = sphere_points(c1, R1, w1, v)
    for _ in range(iters):
        # best y for x
        z = np.asarray(c2, dtype=LD) - x
        zw = ip(z, w2)
        zp = z + zw[:, None] * w2
        pn = np.sqrt(np.maximum(ip(zp, zp), LD(1e-300)))
        y = np.asarray(c2, dtype=LD) - R2 * (zp / pn[:, None])
        # best x for y
        z = np.asarray(c1, dtype=LD) - y
        zw = ip(z, w1)
        zp = z + zw[:, None] * w1
        pn = np.sqrt(np.maximum(ip(zp, zp), LD(1e-300)))
        x = np.asarray(c1, dtype=LD) - R1 * (zp / pn[:, None])
    q = y - x
    vals = ip(q, q)
    i = int(np.argmin(vals))
    return vals[i], x[i], y[i]

def d2_grid(c1, R1, w1, c2, R2, w2, n=200, zoom=7):
    """Grid over S1 with closed-form inner min, then zooming refinement around the best 8."""
    th = (np.arange(n, dtype=LD) + LD(0.5)) * np.pi / n
    ph = (np.arange(2 * n, dtype=LD) + LD(0.5)) * np.pi / n
    T, P = np.meshgrid(th, ph, indexing='ij')
    x = sphere_points(c1, R1, w1, sph(T, P))
    val, _, _ = inner_min(x, c2, R2, w2)
    idx = np.argsort(val, axis=None)[:8]
    best = val.ravel()[idx[0]]
    bt, bp = T.ravel()[idx], P.ravel()[idx]
    w = np.pi / n
    for z in range(zoom):
        ts = []
        ps = []
        for t0, p0 in zip(bt, bp):
            tt = t0 + np.linspace(-w, w, 21, dtype=LD)
            pp = p0 + np.linspace(-w, w, 21, dtype=LD)
            TT, PP = np.meshgrid(tt, pp, indexing='ij')
            ts.append(TT.ravel()); ps.append(PP.ravel())
        T2 = np.concatenate(ts); P2 = np.concatenate(ps)
        x = sphere_points(c1, R1, w1, sph(T2, P2))
        val, _, _ = inner_min(x, c2, R2, w2)
        idx = np.argsort(val)[:8]
        best = min(best, val[idx[0]])
        bt, bp = T2[idx], P2[idx]
        w = w / 8
    return best

def tips(c1, R1, w1, c2, R2, w2):
    c1 = np.asarray(c1, dtype=LD); c2 = np.asarray(c2, dtype=LD)
    Qp = (c2 + R2 * w2) - (c1 - R1 * w1)
    Qm = (c2 - R2 * w2) - (c1 + R1 * w1)
    return Qp, Qm

def collar_exact(c1, R1, w1, c2, R2, w2):
    """Closed form: r_max = sqrt(a b), a = X + C0 - rho, b = X - C0 - rho. Returns dict."""
    C = np.asarray(c2, dtype=LD) - np.asarray(c1, dtype=LD)
    W = R1 * np.asarray(w1, dtype=LD) + R2 * np.asarray(w2, dtype=LD)
    rho = np.sqrt(-ip(W, W))
    Wh = W / rho
    C0 = -ip(C, Wh)
    Cp = C - C0 * Wh
    X = np.sqrt(ip(Cp, Cp))
    a = X + C0 - rho
    b = X - C0 - rho
    r = np.sqrt(a * b) if a > 0 and b > 0 else LD(np.nan)
    return dict(rho=rho, C0=C0, X=X, a=a, b=b, r=r, Wh=Wh, nh=Cp / X if X > 0 else None)

def rad(q, u):
    qu = ip(q, u)
    qq = ip(q, q)
    return np.where(qq > 0, qq / (np.sqrt(qu * qu + qq) + np.abs(qu)), LD(0))

def collar_u(Qp, Qm, u):
    return np.minimum(rad(Qp, u), rad(Qm, u))

def u_from_v(v):
    v = np.asarray(v, dtype=LD)
    u0 = np.sqrt(1 + np.sum(v * v, axis=-1))
    return np.concatenate([u0[..., None], v], axis=-1)

def collar_brute(Qp, Qm, rng, Wh=None, n=20000, rounds=30):
    """Independent control: maximise min rad over the 3-dim hyperboloid, by zooming random search.
    Starts: random, and at Wh."""
    best = LD(-1); bv = None
    scales = [LD(10) ** k for k in range(-3, 7)]
    for s in scales:
        v = rng.normal(size=(n // 10, 3)).astype(LD) * s
        vals = collar_u(Qp, Qm, u_from_v(v))
        i = int(np.argmax(vals))
        if vals[i] > best:
            best, bv = vals[i], v[i].copy()
    if Wh is not None:
        vv = np.asarray(Wh[1:], dtype=LD)
        val = collar_u(Qp, Qm, u_from_v(vv))
        if val > best:
            best, bv = val, vv.copy()
    s = LD(1) + np.sqrt(np.sum(bv * bv))
    for _ in range(rounds):
        v = bv + rng.normal(size=(n, 3)).astype(LD) * s
        vals = collar_u(Qp, Qm, u_from_v(v))
        i = int(np.argmax(vals))
        if vals[i] > best:
            best, bv = vals[i], v[i].copy()
        else:
            s = s * LD(0.6)
    return best, bv

def in_dc(z, c, R, w):
    """closed double cone membership by tips"""
    p = np.asarray(c, dtype=LD) - R * w
    r = np.asarray(c, dtype=LD) + R * w
    a = z - p
    b = r - z
    return (a[..., 0] >= 0) & (ip(a, a) <= 0) & (b[..., 0] >= 0) & (ip(b, b) <= 0)

def sample_dc(c, R, w, rng, n):
    """Uniform-ish sample in a double cone: tau w + (R-|tau|) s^(1/3) n."""
    tau = rng.uniform(-1, 1, size=n).astype(LD) * R
    rr = (R - np.abs(tau)) * rng.uniform(0, 1, size=n).astype(LD) ** (LD(1) / 3)
    v = rng.normal(size=(n, 3)).astype(LD)
    v /= np.sqrt(np.sum(v * v, axis=1, keepdims=True))
    F = frame(w)
    return np.asarray(c, dtype=LD) + tau[:, None] * w + rr[:, None] * (v @ F)

def f_K(K):
    return np.sqrt(K * K + 1) - K
