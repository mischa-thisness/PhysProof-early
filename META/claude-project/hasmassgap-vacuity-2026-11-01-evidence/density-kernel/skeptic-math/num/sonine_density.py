#!/usr/bin/env python3
"""Independent numerics for the density chain. Written without reading the workers' numeric code
beyond its output. Route is deliberately NOT the Gaussian one:

 (S) Sonine-type exact identity, for p = sqrt(E^2 - m^2), r > 0:
       sin(2 pi p r)/(2 pi p r) = (1/(2r)) int_{-r}^{r} I0(2 pi m sqrt(r^2 - tau^2)) exp(2 pi i E tau) dtau.
     Equivalently, for ANY Klein-Gordon solution u of Fourier mass m:
       (spherical mean of u(t,.) about c, radius r) = (1/(2r)) int_{-r}^{r} I0(...) u(t+tau, c) dtau.
     Integrating 4 pi r^2 exp(-l r^2) dr against this gives the Gaussian law with constant
     (pi/l) exp(pi^2 m^2 / l), because 2 pi int_0^inf s exp(-l s^2) I0(2 pi m s) ds = (pi/l) exp(pi^2 m^2/l).
     So (S) is a second, independent derivation of the Lean constant kappa = pi^2 m^2.

 (D) Explicit density in the radial sector about the tube axis: a target test a(t) b(|x-c|) has shell vector
     w(E) = a^(E) B(p), and this equals phi^(E) for the REAL function
       phi(s) = int int a(t) b(r) 2 pi r I0(2 pi m sqrt(r^2-(s-t)^2)) 1_{|s-t|<r} dr dt,
     supported in |s| <= max(|t|+r): the time-axis trace of the diamond. No inverse problem at all.

Controls: wrong mass in the kernel, wrong sign of the mass term, target outside the diamond (least-squares
plateau), locality (symplectic zero) with a wrong-mass control.
"""
import numpy as np, sys
np.set_printoptions(linewidth=150, precision=4)
GLx, GLw = {}, {}
def gl(n):
    if n not in GLx:
        GLx[n], GLw[n] = np.polynomial.legendre.leggauss(n)
    return GLx[n], GLw[n]
def glab(a, b, n):
    x, w = gl(n)
    return 0.5*(b-a)*x+0.5*(a+b), 0.5*(b-a)*w
def bump(s):
    s = np.asarray(s, float); out = np.zeros_like(s); mask = np.abs(s) < 1
    out[mask] = np.exp(1-1/(1-s[mask]**2)); return out
def j0_series(x, K=80):
    x = np.asarray(x, float); term = np.ones_like(x); total = np.ones_like(x); z = -(x*x)/4
    for k in range(1, K):
        term = term*z/(k*k); total = total+term
    return total

print("="*100); print("A. Sonine identity (S), quadrature in theta with tau = r sin theta. Rel. error, right mass vs controls.")
worst = 0.0
for m in [0.25, 1.0, 2.0]:
    for r in [0.3, 1.0, 2.5]:
        for E in [m, 1.2*m, 3*m+0.5, 10.0, 40.0]:
            p = np.sqrt(max(E*E-m*m, 0.0))
            lhs = np.sinc(2*p*r)              # numpy sinc(x) = sin(pi x)/(pi x)
            th, wt = glab(-np.pi/2, np.pi/2, 4000)
            tau = r*np.sin(th); w = r*np.cos(th)*wt
            root = np.sqrt(np.maximum(r*r-tau*tau, 0))
            ker = np.i0(2*np.pi*m*root)
            rhs = (ker*np.exp(2j*np.pi*E*tau)*w).sum()/(2*r)
            wrong = (np.i0(2*np.pi*1.3*m*root)*np.exp(2j*np.pi*E*tau)*w).sum()/(2*r)
            arg = 2*np.pi*m*root
            sign = (j0_series(arg)*np.exp(2j*np.pi*E*tau)*w).sum()/(2*r) if arg.max() < 14 else np.nan
            err = abs(rhs-lhs); worst = max(worst, err)
            print(f" m={m:4.2f} r={r:3.1f} E={E:6.2f}: sinc={lhs: .10e} kernel={rhs.real: .10e} |err|={err:.1e}  im={abs(rhs.imag):.1e}"
                  f"  wrong-mass err={abs(wrong-lhs):.1e}  J0-kernel err={abs(sign-lhs):.1e}")
print(" worst absolute error, right mass:", worst)

print("="*100); print("B. Spherical-mean identity in position space, non-radial u, off-centre c. Both sides by quadrature only.")
rng = np.random.default_rng(20261104)
def make_u(n, m, spread=1.0):
    ps = rng.normal(size=(n, 3))*spread
    As = rng.normal(size=n)+1j*rng.normal(size=n)
    om = np.sqrt((ps**2).sum(1)+m*m)
    def u(t, x):      # x (...,3), t (...)
        ph = 2*np.pi*(np.einsum('...i,ji->...j', x, ps)+np.multiply.outer(np.asarray(t), om))
        return (np.exp(1j*ph)*As).sum(-1).real
    return u
def sphere_mean(u, t, c, r, nth=400, nph=800):
    ct, wct = gl(nth); ph = 2*np.pi*np.arange(nph)/nph
    st = np.sqrt(1-ct*ct)
    X = np.stack([np.outer(st, np.cos(ph)), np.outer(st, np.sin(ph)), np.outer(ct, np.ones(nph))], -1)*r+c
    return (wct[:, None]*u(np.full(X.shape[:2], t), X)).sum()/(2*nph)
def axis_mean(u, t, c, r, mk, n=4000):
    th, wt = glab(-np.pi/2, np.pi/2, n); tau = r*np.sin(th); w = r*np.cos(th)*wt
    ker = np.i0(2*np.pi*mk*np.sqrt(np.maximum(r*r-tau*tau, 0)))
    return (ker*u(t+tau, np.broadcast_to(c, tau.shape+(3,)))*w).sum()/(2*r)
c = np.array([0.3, -0.2, 0.5]); worst = 0.0
for m in [0.25, 1.0, 2.0]:
    u = make_u(6, m)
    for r in [0.4, 1.3]:
        for t in [0.0, 0.7]:
            L = sphere_mean(u, t, c, r); R = axis_mean(u, t, c, r, m); W = axis_mean(u, t, c, r, 1.3*m)
            worst = max(worst, abs(L-R)/max(abs(L), 1e-300))
            print(f" m={m:4.2f} r={r:3.1f} t={t:3.1f}: sphere={L: .10e} axis={R: .10e} rel={abs(L-R)/abs(L):.1e}  wrong-mass rel={abs(L-W)/abs(L):.1e}")
print(" worst rel error, right mass:", worst)

print("="*100); print("C. The constant: 2 pi int_0^inf s exp(-l s^2) I0(2 pi m s) ds against (pi/l) exp(pi^2 m^2 / l)")
for m in [0.25, 1.0, 2.0]:
    for l in [0.7, 2.0, 5.0, 20.0]:
        smax = (2*np.pi*m/(2*l))+20/np.sqrt(l)
        s, w = glab(0, smax, 6000)
        # scaled Bessel to avoid overflow is unnecessary here: exp(-l s^2) dominates
        val = 2*np.pi*(s*np.exp(-l*s*s)*np.i0(2*np.pi*m*s)*w).sum()
        ex = (np.pi/l)*np.exp(np.pi**2*m*m/l)
        kfit = l*np.log(val/(np.pi/l))
        print(f" m={m:4.2f} l={l:5.1f}: quad={val: .12e} formula={ex: .12e} rel={abs(val-ex)/ex:.1e} fitted kappa/(pi^2 m^2)={kfit/(np.pi**2*m*m):.12f}")

print("="*100); print("D. Explicit density in the radial sector. Relative shell-L2 error of phi^ against the target vector w.")
def target_and_phi(m, r0, dr, dt, kmass=None, NS=2400, NT=120, NR=120):
    kmass = m if kmass is None else kmass
    Smax = dt+r0+dr
    s, ws = glab(-Smax, Smax, NS)
    ti, wti = glab(-dt, dt, NT); ati = bump(ti/dt)
    x, wx = gl(NR)
    phi = np.zeros_like(s)
    for it, (t, wt, a) in enumerate(zip(ti, wti, ati)):
        tau = np.abs(s-t)
        lo = np.maximum(tau, r0-dr); hi = r0+dr
        mask = lo < hi
        lom = lo[mask]; taum = tau[mask]
        rr = 0.5*(hi-lom)[:, None]*x[None, :]+0.5*(hi+lom)[:, None]
        wr = 0.5*(hi-lom)[:, None]*wx[None, :]
        val = bump((rr-r0)/dr)*2*np.pi*rr*np.i0(2*np.pi*kmass*np.sqrt(np.maximum(rr*rr-taum[:, None]**2, 0)))
        phi[mask] += a*wt*(val*wr).sum(1)
    return s, ws, phi, Smax
def shell_grid(m, Emax, N=1500):
    etamax = np.arccosh(Emax/m)
    eta, w = glab(0.0, etamax, N)
    E = m*np.cosh(eta); p = m*np.sinh(eta)
    return E, p, 2*np.pi*p*p*w          # d^3p/(2E) on the radial sector = 2 pi p^2 d eta
def ahat(E, dt, n=1200):
    t, w = glab(-dt, dt, n)
    return (bump(t/dt)[None, :]*np.exp(2j*np.pi*np.outer(E, t))*w[None, :]).sum(1)
def Bhat(p2, r0, dr, n=1200):
    r, w = glab(r0-dr, r0+dr, n)
    # f(z) = sin(2 pi sqrt z)/(2 pi sqrt z) continued to z<0
    z = np.outer(p2, r*r)
    y = 2*np.pi*np.sqrt(np.abs(z))
    with np.errstate(invalid='ignore', divide='ignore'):
        f = np.where(z >= 0, np.sinc(y/np.pi), np.sinh(y)/y)
    f = np.where(z == 0, 1.0, f)
    return (f*bump((r-r0)/dr)*4*np.pi*r*r*w).sum(1)
def fourier(s, ws, phi, E):
    out = np.zeros(E.shape, complex)
    for i in range(0, len(E), 200):
        out[i:i+200] = (np.exp(2j*np.pi*np.outer(E[i:i+200], s))*(phi*ws)).sum(1)
    return out
for (m, r0, dr, dt) in [(1.0, 0.6, 0.15, 0.15), (0.25, 0.6, 0.15, 0.15), (2.0, 0.6, 0.15, 0.15), (1.0, 2.0, 0.3, 0.3)]:
    E, p, W = shell_grid(m, 60.0)
    w = ahat(E, dt)*Bhat(p*p, r0, dr)
    s, ws, phi, Smax = target_and_phi(m, r0, dr, dt)
    ph = fourier(s, ws, phi, E)
    s2, ws2, phi2, _ = target_and_phi(m, r0, dr, dt, kmass=1.3*m)
    ph2 = fourier(s2, ws2, phi2, E)
    nw = np.sqrt((np.abs(w)**2*W).sum())
    nz = np.abs(phi) > 1e-12*np.abs(phi).max()
    print(f" m={m:4.2f} shell r in [{r0-dr:.2f},{r0+dr:.2f}], |t|<={dt}: ||w||={nw:.4e} "
          f" rel err explicit phi={np.sqrt((np.abs(ph-w)**2*W).sum())/nw:.2e}"
          f"  rel err wrong-mass kernel={np.sqrt((np.abs(ph2-w)**2*W).sum())/nw:.2e}"
          f"  phi is real by construction; numerical support |s|<={np.abs(s[nz]).max():.4f}, diamond tip={dt+r0+dr:.4f}")

print("="*100); print("E. Least squares in the tube: residual of w on real phi supported in (-T,T), and the locality zero.")
def basis_hat(T, J, E, k=8, Ns=2600):
    s, ws = glab(-T, T, Ns)
    x = s/T
    H = np.zeros((len(E), J), complex)
    P = np.polynomial.legendre.legvander(x, J-1)
    env = (1-x*x)**k
    B = (P*env[:, None])
    B = B/np.sqrt((B**2*ws[:, None]).sum(0))
    for i in range(0, len(E), 200):
        H[i:i+200] = np.exp(2j*np.pi*np.outer(E[i:i+200], s))@(B*ws[:, None])
    return H
def ls_resid(H, w, W):
    sw = np.sqrt(W)
    A = np.concatenate([H.real*sw[:, None], H.imag*sw[:, None]], 0)
    y = np.concatenate([w.real*sw, w.imag*sw])
    Q, R = np.linalg.qr(A)
    return np.linalg.norm(y-Q@(Q.T@y))/np.linalg.norm(y)
m, r0, dr, dt = 1.0, 0.6, 0.15, 0.15
E, p, W = shell_grid(m, 60.0, N=2000)
w = ahat(E, dt)*Bhat(p*p, r0, dr)
print(f" target shell r in [{r0-dr},{r0+dr}], |t|<={dt}, m={m}. Diamond needs T > {dt+r0+dr}. Spacelike to tube iff T < {r0-dr-dt}.")
print("  T     |"+"".join(f"J={J:<9d}" for J in [10, 20, 40, 80, 160, 320, 480]))
for T in [1.2, 1.0, 0.95, 0.85, 0.7, 0.5, 0.25]:
    row = []
    for J in [10, 20, 40, 80, 160, 320, 480]:
        H = basis_hat(T, J, E)
        row.append(ls_resid(H, w, W))
    print(f"  {T:4.2f}  |"+"".join(f"{x:<11.2e}" for x in row))
print(" Locality zero: |Im <w, phi_j^>| / (||w|| ||phi_j^||) over j<40, with T=0.25 (spacelike), right mass vs wrong-mass target")
H = basis_hat(0.25, 40, E)
wbad = ahat(E, dt)*Bhat(E*E-(1.3*m)**2, r0, dr)
def locmax(w_, H_, W_):
    nh = np.sqrt((np.abs(H_)**2*W_[:, None]).sum(0)); nw_ = np.sqrt((np.abs(w_)**2*W_).sum())
    return np.max(np.abs(((np.conj(w_)[:, None]*H_)*W_[:, None]).sum(0).imag)/(nh*nw_))
print(f"  right mass {locmax(w, H, W):.2e}   wrong-mass target {locmax(wbad, H, W):.2e}")
H2 = basis_hat(1.0, 40, E)
print(f"  control, T=1.0 (not spacelike): right mass {locmax(w, H2, W):.2e}")
