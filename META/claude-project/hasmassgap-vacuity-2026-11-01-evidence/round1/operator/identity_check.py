# Independent numeric check of the exact on-shell identity (double precision, stdlib+numpy only).
# sin(R P)/P = \int_0^R I0(mu sqrt(R^2-t^2)) cos(Omega t) dt,  Omega^2 = P^2 + mu^2.
# Then sinc(PR) = \int_{-R}^{R} kappa_R(t) e^{i Omega t} dt with kappa_R = I0(mu sqrt(R^2-t^2))/(2R).
import numpy as np
def I0(x):
    # power series; robust for |x|<~ 60 in double precision relative terms
    x=np.asarray(x,dtype=float); s=np.ones_like(x); term=np.ones_like(x); q=(x/2.0)**2
    for k in range(1,400):
        term=term*q/(k*k); s=s+term
    return s
xg,wg=np.polynomial.legendre.leggauss(4000)
def rhs(R,mu,P):
    Om=np.sqrt(P*P+mu*mu)
    t=0.5*R*(xg+1); w=0.5*R*wg
    return np.sum(w*I0(mu*np.sqrt(np.maximum(R*R-t*t,0)))*np.cos(Om*t))
print(" mu     R      P      lhs=sin(RP)/P        rhs=integral        rel.err  rhs_peak=I0(mu R)")
worst=0
for mu in [0.0,0.5,1.0,2*np.pi*0.25]:
  for R in [1.0,3.0,7.0,12.0]:
    for P in [0.01,0.3,1.0,2.7,10.0,31.0]:
        l=np.sin(R*P)/P; r=rhs(R,mu,P)
        e=abs(l-r)/max(abs(l),1e-300); worst=max(worst,abs(l-r))
        print(f"{mu:5.3f} {R:5.1f} {P:6.2f} {l: .12e} {r: .12e} {e:.1e} {float(I0(mu*R)):.3e}")
print("worst absolute error",worst)
