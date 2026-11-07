#!/usr/bin/env python3
"""A genuinely massive, non-plane-wave solution with a real vanishing cylinder: radial data b(r) on r<R, zero velocity.
Checks: (a) hypothesis of the UC theorem is met by a nonzero solution (finite propagation), (b) the Gaussian law holds on it,
(c) the decay rate of the Gaussian integral is exactly (T'-|t|)^2, so leaf D's rate is attained, not just an upper bound,
(d) wrong-mass RHS fails."""
import numpy as np
m, R, Lc = 1.0, 1.0, 3.0           # data radius R, centre distance Lc, so T' = Lc - R = 2
def bump(s):
    s = np.asarray(s, float); out = np.zeros_like(s); mask = np.abs(s) < 1
    out[mask] = np.exp(1-1/(1-s[mask]**2)); return out
def glab(a, b, n):
    x, w = np.polynomial.legendre.leggauss(n); return 0.5*(b-a)*x+0.5*(a+b), 0.5*(b-a)*w
rn, rw = glab(0, R, 800)
pmax = 80.0
pn, pw = glab(0, pmax, 12000)
def Bhat(p):
    return (np.sinc(2*np.outer(p, rn))*(bump(rn/R)*4*np.pi*rn*rn*rw)).sum(1)
B = Bhat(pn)
print(f"B(0)={B[0]:.4e}, |B| at p=40,60,80: {abs(Bhat(np.array([40.]))[0]):.2e} {abs(Bhat(np.array([60.]))[0]):.2e} {abs(Bhat(np.array([80.]))[0]):.2e}")
E = np.sqrt(pn*pn+m*m)
def u(tau, rho, mass=m):
    """u(tau, rho) on arrays of equal shape, by the momentum integral."""
    En = np.sqrt(pn*pn+mass*mass)
    out = np.zeros(np.shape(tau))
    tau = np.asarray(tau, float); rho = np.asarray(rho, float)
    for i in range(0, tau.size, 400):
        tt = tau.ravel()[i:i+400]; rr = rho.ravel()[i:i+400]
        k = np.cos(2*np.pi*np.outer(tt, En))*np.sinc(2*np.outer(rr, pn))
        out.ravel()[i:i+400] = (k*(B*4*np.pi*pn*pn*pw)).sum(1)
    return out
print("(a) finite propagation on the axis point at distance 3 from the data: |u(tau, 3)|")
for tau in [0.0, 0.5, 1.0, 1.5, 1.9, 1.99, 2.05, 2.2, 2.5, 3.0, 4.0]:
    print(f"   tau={tau:5.2f}  u={u(np.array([tau]), np.array([Lc]))[0]: .4e}")
print("(b)(c) law on this solution. t is the slice, D=T'-|t|, LHS = int exp(-l|x-c|^2) u(t,x) dx (angular part exact), RHS by time quadrature.")
for t in [0.0, 0.5]:
    rg, rgw = glab(1e-6, R+abs(t)+1e-9, 1500)       # support of u(t,.) is r <= R+|t|
    ug = u(np.full(rg.shape, t), rg)
    taug, taugw = glab(-(12.0), 12.0, 4500)
    uax = u(t+taug, np.full(taug.shape, Lc))
    print(f"  t={t}  D={Lc-R-abs(t)}")
    prev = None
    for l in [0.5, 1, 2, 4, 8, 16]:
        # log-safe evaluation
        ang = 2*np.pi*(np.exp(-l*(rg-Lc)**2)-np.exp(-l*(rg+Lc)**2))/(2*l*rg*Lc)
        L_ = (ug*rg*rg*ang*rgw).sum()
        R0 = (np.exp(-l*taug**2)*uax*taugw).sum()
        R_ = (np.pi/l)*np.exp(np.pi**2*m*m/l)*R0
        RW = (np.pi/l)*np.exp(np.pi**2*(1.3*m)**2/l)*R0
        rate = None if prev is None else -(np.log(abs(L_))-prev[1])/(l-prev[0])
        print(f"    l={l:5.1f} LHS={L_: .6e} RHS={R_: .6e} rel={abs(L_-R_)/abs(L_):.1e} wrong-mass rel={abs(L_-RW)/abs(L_):.1e}  -dlog|LHS|/dl={'' if rate is None else f'{rate:.3f}'}  (D^2={(Lc-R-abs(t))**2})")
        prev = (l, np.log(abs(L_)))
