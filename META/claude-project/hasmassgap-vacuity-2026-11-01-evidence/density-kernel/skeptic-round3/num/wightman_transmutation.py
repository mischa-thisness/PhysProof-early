#!/usr/bin/env python3
"""skeptic-round3: independent numerics for the Gaussian transmutation law (leaf T).

Method (different from the fleet's discrete-shell sums, the Sonine I0 kernel and the trapezoid runs):
the test solution is the CLOSED-FORM complex-time Wightman two-point function of the free field,

    W(t, x) = M K_1(M sqrt(w)) / (4 pi^2 sqrt(w)),   w = |x|^2 - (t - i eps)^2,

i.e. the position-space value of  int d^3p / ((2 pi)^3 2 omega) exp(-omega eps) exp(-i(omega t - p.x)),
omega^2 = |p|^2 + M^2 (physical units, no 2 pi in the phase). u = Re W is a real Klein-Gordon solution
of physical mass M with an L^1 shell amplitude, the class covered by the leaf. K_1 is evaluated from
its integral representation K_1(z) = int_0^inf exp(-z cosh s) cosh s ds (Re z > 0), so no Fourier
sum over momenta is used for u. Both sides of the law are then computed by POSITION-SPACE quadrature:

    LHS = int_{R^3} exp(-l |x - c|^2) u(t, x) d^3x     (2D Gauss-Legendre in (rho, cos theta) about c)
    RHS = (pi / l) exp(kappa / l) int_R exp(-l tau^2) u(t + tau, c) dtau

Repo convention: phase 2 pi (omega t + p.x) with omega^2 = |p|^2 + m^2, so physical mass M = 2 pi m and the
Lean constant kappa = pi^2 m^2 equals M^2 / 4. The script checks kappa = pi^2 m^2 with m = M / (2 pi).

Controls (each must FAIL):
  (a) wrong-mass solution: u of mass 1.25 M against kappa for M;
  (b) 2 pi convention errors: kappa = m^2 and kappa = 4 pi^2 m^2;
  (c) a non-solution with the same singular structure: u(t, x) = Re W(t, 1.2 x) (wrong dispersion);
  (d) best-fit kappa(l) = l log(LHS l / (pi * timeIntegral)) must be constant = pi^2 m^2 for the true solution
      and must drift with l for the non-solution.
A first block cross-checks the closed form of W against its radial momentum integral.
"""
import numpy as np

np.set_printoptions(linewidth=160)

def gl_panels(a, b, panels, n):
    x, w = np.polynomial.legendre.leggauss(n)
    edges = np.linspace(a, b, panels + 1)
    xs, ws = [], []
    for lo, hi in zip(edges[:-1], edges[1:]):
        xs.append(0.5 * (hi - lo) * x + 0.5 * (hi + lo))
        ws.append(0.5 * (hi - lo) * w)
    return np.concatenate(xs), np.concatenate(ws)

S_NODES, S_W = gl_panels(0.0, 6.0, 60, 40)   # s-grid for K_1 integral, cosh(6) ~ 202

def K1(z):
    """K_1(z) for complex z with Re z > 0, vectorised, via int_0^S exp(-z cosh s) cosh s ds."""
    z = np.asarray(z, dtype=complex)
    out = np.empty(z.shape, dtype=complex)
    flat = z.ravel()
    res = np.empty(flat.shape, dtype=complex)
    ch = np.cosh(S_NODES)
    step = 4000
    for i in range(0, flat.size, step):
        zz = flat[i:i + step, None]
        res[i:i + step] = (np.exp(-zz * ch[None, :]) * (ch * S_W)[None, :]).sum(1)
    out[...] = res.reshape(z.shape)
    return out

def W(t, r, M, eps):
    w = r * r - (t - 1j * eps) ** 2
    sw = np.sqrt(w)                       # principal branch; Re sw > 0 here
    return M * K1(M * sw) / (4 * np.pi ** 2 * sw)

def W_fourier(t, r, M, eps):
    """Radial momentum integral of the same function, for the cross-check only."""
    p, wp = gl_panels(0.0, 60.0 / eps + 40.0, 400, 24)
    om = np.sqrt(p * p + M * M)
    integrand = p * np.sin(p * r) / om * np.exp(-om * (eps + 1j * t))
    return (integrand * wp).sum() / (4 * np.pi ** 2 * r)

def lhs(t, cn, l, ufun):
    R = 7.5 / np.sqrt(l)
    rho, wr = gl_panels(0.0, R, 12, 16)
    mu, wm = np.polynomial.legendre.leggauss(48)
    RHO, MU = np.meshgrid(rho, mu, indexing="ij")
    rr = np.sqrt(np.maximum(cn * cn + RHO * RHO + 2 * cn * RHO * MU, 0.0))
    vals = ufun(t, rr)
    inner = (vals * wm[None, :]).sum(1) * 2 * np.pi
    return (rho ** 2 * np.exp(-l * rho ** 2) * inner * wr).sum()

def time_integral(t, cn, l, ufun):
    R = 7.5 / np.sqrt(l)
    tau, wt = gl_panels(-R, R, 24, 16)
    vals = ufun(t + tau, np.full_like(tau, cn))
    return (np.exp(-l * tau ** 2) * vals * wt).sum()

def main():
    eps = 1.0
    print("== cross-check: closed-form W vs radial momentum integral (M=2, eps=1)")
    worst = 0.0
    for (t, r) in [(0.0, 0.5), (0.7, 1.3), (-2.1, 0.4), (3.0, 2.5), (5.5, 0.9)]:
        a = W(np.array([t]), np.array([r]), 2.0, eps)[0]
        b = W_fourier(t, r, 2.0, eps)
        e = abs(a - b) / abs(b)
        worst = max(worst, e)
        print(f"  t={t:5.2f} r={r:4.2f}  closed={a.real:+.12e}{a.imag:+.12e}i  fourier={b.real:+.12e}{b.imag:+.12e}i  rel={e:.1e}")
    print(f"  worst rel diff {worst:.1e}")

    print("\n== transmutation law, kappa = pi^2 m^2 with m = M/(2 pi)  (repo units)")
    print("   M      m       l     t     |c|      LHS                 RHS                rel.err   (a) M'=1.25M  (b) k=m^2  (b) k=4pi^2m^2  (c) non-sol")
    worst_true, best_ctrl = 0.0, np.inf
    rows = []
    for M in [1.0, 2.0, 3.5]:
        m = M / (2 * np.pi)
        kappa = np.pi ** 2 * m ** 2
        u = lambda t, r, M=M: W(t, r, M, eps).real
        u_wrong = lambda t, r, M=M: W(t, r, 1.25 * M, eps).real
        u_nonsol = lambda t, r, M=M: W(t, 1.2 * r, M, eps).real
        for l in [0.4, 1.0, 3.0]:
            for (t, cn) in [(0.0, 0.0), (0.6, 0.8), (-1.7, 2.3)]:
                L = lhs(t, cn, l, u)
                Ti = time_integral(t, cn, l, u)
                R_ = (np.pi / l) * np.exp(kappa / l) * Ti
                e = abs(L - R_) / abs(L)
                worst_true = max(worst_true, e)
                La = lhs(t, cn, l, u_wrong)
                Ra = (np.pi / l) * np.exp(kappa / l) * time_integral(t, cn, l, u_wrong)
                ea = abs(La - Ra) / abs(La)
                eb1 = abs(L - (np.pi / l) * np.exp(m * m / l) * Ti) / abs(L)
                eb2 = abs(L - (np.pi / l) * np.exp(4 * np.pi ** 2 * m * m / l) * Ti) / abs(L)
                Lc = lhs(t, cn, l, u_nonsol)
                Rc = (np.pi / l) * np.exp(kappa / l) * time_integral(t, cn, l, u_nonsol)
                ec = abs(Lc - Rc) / abs(Lc)
                best_ctrl = min(best_ctrl, ea, eb1, eb2, ec)
                rows.append((M, l, t, cn, L, Ti))
                print(f"  {M:4.2f} {m:7.4f} {l:5.2f} {t:5.2f} {cn:5.2f}  {L:+.12e}  {R_:+.12e}  {e:.1e}    {ea:.2e}     {eb1:.2e}   {eb2:.2e}      {ec:.2e}")
    print(f"  worst rel.err (true law): {worst_true:.2e};  smallest control rel.err: {best_ctrl:.2e}")

    print("\n== (d) fitted kappa(l) / (pi^2 m^2), t=0.6, |c|=0.8 ; constant 1 for the solution, drifting for the non-solution")
    for M in [2.0]:
        m = M / (2 * np.pi)
        kappa = np.pi ** 2 * m ** 2
        u = lambda t, r: W(t, r, M, eps).real
        u_nonsol = lambda t, r: W(t, 1.2 * r, M, eps).real
        for l in [0.3, 0.6, 1.2, 2.5, 5.0]:
            fits = []
            for f in (u, u_nonsol):
                L = lhs(0.6, 0.8, l, f)
                Ti = time_integral(0.6, 0.8, l, f)
                ratio = L * l / (np.pi * Ti)
                fits.append(l * np.log(ratio) / kappa if ratio > 0 else float("nan"))
            print(f"  l={l:4.2f}  solution: {fits[0]:.12f}   non-solution: {fits[1]:.6f}")

if __name__ == "__main__":
    main()
