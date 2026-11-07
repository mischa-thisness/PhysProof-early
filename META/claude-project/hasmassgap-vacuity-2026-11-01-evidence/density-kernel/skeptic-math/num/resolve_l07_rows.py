#!/usr/bin/env python3
"""Resolve the L=0.7 rows the integrator left open in num/transmutation_check.py.
Same random amplitudes (seed 7, same draw order), but 170-digit Decimal arithmetic, quadrature on both sides
(trapezoid on R: exponentially accurate for a Gaussian times a phase). No closed form on either side.
Also fits kappa from the data: kappa_fit = L * log(LHS / RHS_without_exp), for the right and for a wrong dispersion."""
import numpy as np
from decimal import Decimal as D, getcontext
getcontext().prec = 170
def pi_dec():
    # Machin
    def atan_inv(n):
        x = D(1)/n; s = x; t = x; k = 1
        while abs(t) > D(10)**(-getcontext().prec-5):
            t = -t/(n*n); k += 2; s += t/k
        return s
    return 4*(4*atan_inv(5)-atan_inv(239))
PI = pi_dec()
def cos_sin(x):
    # reduce
    x = x % (2*PI)
    # halve to speed the series
    n = 8; y = x/(2**n)
    c = D(1); s = y; tc = D(1); ts = y; k = 1
    y2 = y*y
    while True:
        tc = -tc*y2/((2*k-1)*(2*k)); ts = -ts*y2/((2*k)*(2*k+1)); c += tc; s += ts; k += 1
        if abs(tc) < D(10)**(-getcontext().prec-5): break
    for _ in range(n):
        c, s = c*c-s*s, 2*s*c
    return c, s
def gauss_phase_int(l, c0, q):
    """int exp(-l (y-c0)^2) exp(2 pi i q y) dy by the trapezoid rule; returns (re,im) as Decimal."""
    ldec = D(l)
    target = 330.0                 # digits ~ 143
    q_ = abs(float(q))
    h = 2*np.pi/(2*np.pi*q_+2*np.sqrt(target*float(l)))
    Y = np.sqrt(target/float(l))
    N = int(Y/h)+2
    h = D(h)
    # phase steps by recurrence with guard digits
    theta = 2*PI*D(q)*h
    cst, snt = cos_sin(theta)
    c0_ = D(c0)
    cb, sb = cos_sin(2*PI*D(q)*c0_)
    re = ldec*0; im = ldec*0
    # k = 0
    re += cb; im += sb
    cp, sp = cb, sb
    cm, sm = cb, sb
    for k in range(1, N+1):
        cp, sp = cp*cst-sp*snt, sp*cst+cp*snt
        cm, sm = cm*cst+sm*snt, sm*cst-cm*snt
        g = (-ldec*(k*h)**2).exp()
        re += g*(cp+cm); im += g*(sp+sm)
    return re*h, im*h
def cmul(a, b): return (a[0]*b[0]-a[1]*b[1], a[0]*b[1]+a[1]*b[0])
def lhs(l, t, c, ps, As, om):
    tot = D(0)
    for j in range(len(ps)):
        z = (D(float(As[j].real)), D(float(As[j].imag)))
        for i in range(3):
            z = cmul(z, gauss_phase_int(l, D(float(c[i])), D(float(ps[j][i]))))
        ct, st = cos_sin(2*PI*om[j]*t)
        z = cmul(z, (ct, st))
        tot += z[0]
    return tot
def rhs0(l, t, c, ps, As, om):
    """int exp(-l tau^2) u(t+tau,c) dtau, no scalar."""
    tot = D(0)
    for j in range(len(ps)):
        z = (D(float(As[j].real)), D(float(As[j].imag)))
        phase = sum(D(float(ps[j][i]))*D(float(c[i])) for i in range(3))+om[j]*t
        cp, sp = cos_sin(2*PI*phase)
        z = cmul(z, (cp, sp))
        z = cmul(z, gauss_phase_int(l, D(0), om[j]))
        tot += z[0]
    return tot
np.random.seed(7)
print("m     L    t      LHS(170dig)     RHS(170dig)    relerr     kappa_fit/(pi^2 m^2)  | wrong dispersion M=1.3m: kappa_fit/(pi^2 m^2), expected 1.69")
c = [0.3, -0.2, 0.5]
for m in [0.25, 1.0, 2.0]:
    ps = np.random.normal(size=(5, 3))*1.2
    As = np.random.normal(size=5)+1j*np.random.normal(size=5)
    mD = D(m)
    p2 = [sum(D(float(x))**2 for x in p) for p in ps]
    om = [(q+mD*mD).sqrt() for q in p2]
    omw = [(q+(mD*D('1.3'))**2).sqrt() for q in p2]
    for L in ['0.7', '2.0']:
        for t in ['0.0', '0.4', '-1.3']:
            tD = D(t); LD = D(L)
            l_ = lhs(LD, tD, c, ps, As, om)
            r0 = rhs0(LD, tD, c, ps, As, om)
            kappa = PI**2*mD*mD
            r = (PI/LD)*(kappa/LD).exp()*r0
            rel = abs(l_-r)/abs(l_)
            kfit = LD*((l_/r0)/(PI/LD)).ln() if (l_/r0) > 0 else None
            # same amplitudes, wrong dispersion in u, law still evaluated
            lw = lhs(LD, tD, c, ps, As, omw)
            r0w = rhs0(LD, tD, c, ps, As, omw)
            kw = LD*((lw/r0w)/(PI/LD)).ln() if (lw/r0w) > 0 else None
            print(f"{m:4.2f} {L:>4} {t:>5}  {float(l_): .8e} {float(r): .8e}  {float(rel):.1e}   "
                  f"{float(kfit/kappa) if kfit is not None else float('nan'):.15f}   | "
                  f"{float(kw/kappa) if kw is not None else float('nan'):.15f}")
