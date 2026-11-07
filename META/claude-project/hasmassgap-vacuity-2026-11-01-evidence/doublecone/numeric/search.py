"""Global search for the infimum of r_max/d over spacelike pairs of double cones in 3+1.
Parametrisation (complete up to Poincare and scale): work in the frame where W = R1 w1 + R2 w2 is at rest.
  theta  = relative rapidity of the two axes (>=0)
  mu     = log10(R2/R1)
  tau    = C0/rho, the time offset of the centres in the W frame
  g      = (X - |C0| - rho)/rho > 0, the gap
  phi    = angle between the spatial centre difference and the boost axis.
r_max is the closed form sqrt(ab). d^2 is minimised numerically on S1 x S2 by closed-form alternating
minimisation from many random starts, in longdouble.
Methods: uniform-in-log random sampling; Nelder-Mead from the best samples; differential evolution."""
import numpy as np, sys, json, time, multiprocessing as mp
from dc_core import *

def build(theta, mu, tau, g, phi):
    R1 = LD(1); R2 = LD(10) ** LD(mu)
    # find th1, th2 with th1+th2 = theta and R1 sinh th1 = R2 sinh th2
    # tanh th1 = R2 sinh(theta) / (R1 + R2 cosh(theta))
    th = LD(theta)
    th1 = np.arctanh(R2 * np.sinh(th) / (R1 + R2 * np.cosh(th)))
    th2 = th - th1
    w1 = np.array([np.cosh(th1), np.sinh(th1), 0, 0], dtype=LD)
    w2 = np.array([np.cosh(th2), -np.sinh(th2), 0, 0], dtype=LD)
    rho = R1 * w1[0] + R2 * w2[0]
    C0 = LD(tau) * rho
    X = (LD(1) + abs(LD(tau)) + LD(g)) * rho
    C = np.array([C0, X * np.cos(LD(phi)), X * np.sin(LD(phi)), 0], dtype=LD)
    return np.zeros(4, dtype=LD), R1, w1, C, R2, w2, rho, X, C0

def ratio_of(p, rng=None, starts=24, iters=40):
    theta, mu, tau, g, phi = p
    c1, R1, w1, c2, R2, w2, rho, X, C0 = build(theta, mu, tau, g, phi)
    a = X + C0 - rho; b = X - C0 - rho
    r = np.sqrt(a * b)
    d2, x, y = d2_alternating(c1, R1, w1, c2, R2, w2, starts=starts, iters=iters, rng=rng or np.random.default_rng(1))
    if d2 <= 0:
        return None
    d = np.sqrt(d2)
    return dict(r=float(r), d=float(d), ratio=float(r / d), K=float(rho / d), Rd=float(max(R1, R2) / d),
                rho=float(rho), theta=float(theta), mu=float(mu), tau=float(tau), g=float(g), phi=float(phi))

def to_params(z):
    """unconstrained z -> (theta,mu,tau,g,phi)"""
    return (float(np.exp(z[0])), float(z[1]), float(np.tanh(z[2]) * 3), float(np.exp(z[3])), float(z[4]))

def obj(z, K_max=None, Rd_max=None, th_max=None, mu_fix=None, rng=None):
    p = list(to_params(z))
    if mu_fix is not None:
        p[1] = mu_fix
    if th_max is not None and p[0] > th_max:
        p[0] = th_max
    if not (1e-3 < p[0] < 11) or not (-7 < p[1] < 7) or not (1e-9 < p[3] < 1e4):
        return 10.0, None
    try:
        res = ratio_of(p, rng=rng)
    except Exception:
        return 10.0, None
    if res is None or not np.isfinite(res['ratio']):
        return 10.0, None
    val = res['ratio']
    if K_max is not None and res['K'] > K_max:
        val += 2 + (res['K'] / K_max)
    if Rd_max is not None and res['Rd'] > Rd_max:
        val += 2 + (res['Rd'] / Rd_max)
    return val, res

def nelder_mead(f, x0, step=0.5, iters=300):
    n = len(x0)
    S = [np.array(x0, float)]
    for i in range(n):
        v = np.array(x0, float); v[i] += step; S.append(v)
    F = [f(s)[0] for s in S]
    best_res = None
    for it in range(iters):
        idx = np.argsort(F); S = [S[i] for i in idx]; F = [F[i] for i in idx]
        c = np.mean(S[:-1], axis=0)
        xr = c + (c - S[-1]); fr = f(xr)[0]
        if fr < F[0]:
            xe = c + 2 * (c - S[-1]); fe = f(xe)[0]
            if fe < fr: S[-1], F[-1] = xe, fe
            else: S[-1], F[-1] = xr, fr
        elif fr < F[-2]:
            S[-1], F[-1] = xr, fr
        else:
            xc = c + 0.5 * (S[-1] - c); fc = f(xc)[0]
            if fc < F[-1]:
                S[-1], F[-1] = xc, fc
            else:
                for i in range(1, n + 1):
                    S[i] = S[0] + 0.5 * (S[i] - S[0]); F[i] = f(S[i])[0]
    i = int(np.argmin(F))
    return S[i], f(S[i])

def rand_z(rng):
    return np.array([rng.uniform(np.log(0.01), np.log(10.)), rng.uniform(-6, 6), rng.uniform(-2, 2),
                     rng.uniform(np.log(1e-6), np.log(100.)), rng.uniform(0, np.pi / 2)])

def job(args):
    seed, cfg = args
    rng = np.random.default_rng(seed)
    f = lambda z: obj(z, rng=np.random.default_rng(seed + 1), **cfg)
    # random stage
    bestz, bestv = None, 1e9
    t0 = time.time()
    for _ in range(40):
        z = rand_z(rng)
        v = f(z)[0]
        if v < bestv:
            bestz, bestv = z, v
    z, (v, res) = nelder_mead(f, bestz, iters=120)
    return v, res

def de(cfg, seed=7, pop=40, gens=40):
    rng = np.random.default_rng(seed)
    f = lambda z: obj(z, rng=np.random.default_rng(seed), **cfg)
    P = [rand_z(rng) for _ in range(pop)]
    F = [f(z)[0] for z in P]
    for g in range(gens):
        for i in range(pop):
            a, b, c = rng.choice(pop, 3, replace=False)
            v = P[a] + 0.7 * (P[b] - P[c])
            cr = rng.uniform(size=len(v)) < 0.8
            u = np.where(cr, v, P[i])
            fu = f(u)[0]
            if fu < F[i]:
                P[i], F[i] = u, fu
    i = int(np.argmin(F))
    return F[i], f(P[i])[1]

def run_cfg(name, cfg, pool, nseeds=48):
    out = pool.map(job, [(1000 + s, cfg) for s in range(nseeds)])
    out = [o for o in out if o[1] is not None and o[0] < 5]
    out.sort(key=lambda o: o[0])
    return name, cfg, out[:3]

if __name__ == '__main__':
    pool = mp.Pool(10)
    t0 = time.time()
    cfgs = []
    cfgs.append(('unconstrained', {}))
    for K in [0.01, 0.1, 0.5, 1, 2, 5, 10, 100]:
        cfgs.append((f'rho/d<={K}', dict(K_max=K)))
    for Rd in [0.01, 0.1, 1, 10, 100]:
        cfgs.append((f'Rmax/d<={Rd}', dict(Rd_max=Rd)))
    for th in [0.1, 1, 3]:
        for Rd in [0.1, 1, 10]:
            cfgs.append((f'theta<={th},Rmax/d<={Rd}', dict(th_max=th, Rd_max=Rd)))
    for mu in [0, 1, 2, 3, 6]:
        for K in [1, 10]:
            cfgs.append((f'R2/R1=1e{mu},rho/d<={K}', dict(mu_fix=mu, K_max=K)))
    results = []
    for name, cfg in cfgs:
        n, c, top = run_cfg(name, cfg, pool)
        fk = float(f_K(LD(c['K_max']))) if 'K_max' in c else None
        if top:
            v, r = top[0]
            print(f"{n:34s} min ratio {r['ratio']:.6f}  f(K)={fk if fk is None else round(fk,6)}  K={r['K']:.3g} Rd={r['Rd']:.3g} theta={r['theta']:.3g} mu={r['mu']:.2f} tau={r['tau']:.3g} g={r['g']:.3g} phi={r['phi']%3.14159265:.3f}  [{time.time()-t0:.0f}s]", flush=True)
            results.append((n, c, r))
        else:
            print(n, 'no feasible', flush=True)
    json.dump(results, open('search_results.json', 'w'), indent=1, default=float)
