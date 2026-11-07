# Sonine-Gegenbauer for each angular momentum, numeric. Claim, for integer l>=0, with J_{l+1/2} via spherical Bessel j_l:
#   j_l(P R)/P^l  = c_l R^{l+1}... derived as:  j_l(PR)/P^l = (R^{-l-?}) ...
# We test the proportionality form directly: Q_l(P) := \int_0^R (R^2-t^2)^{l/2} I_l(mu sqrt(R^2-t^2)) mu^{-l} cos(Omega t) dt
#   equals   R^{l+1} * j_l(P R)/P^l    (normalisation checked at mu=0, P->0 by the ratio printed).
import numpy as np
from math import factorial
xg,wg=np.polynomial.legendre.leggauss(3000)
def Il_over(l,mu,s):
    # (s^l I_l(mu s)/mu^l) by power series: s^l * sum_k (mu s/2)^{2k+l}/(k!(k+l)!) / mu^l = (s^{2l}/2^l) sum_k (mu s/2)^{2k}/(k!(k+l)!)
    s=np.asarray(s,float); q=(mu*s/2)**2; term=np.full_like(s,1.0/factorial(l)); tot=term.copy()
    for k in range(1,300):
        term=term*q/(k*(k+l)); tot=tot+term
    return (s**(2*l)/2**l)*tot
def jl(l,x):
    # upward recurrence is fine for x>l; use series for small x
    x=float(x)
    if x<max(1.0,l):
        tot=0.0; term=x**l/np.prod([2*i+1 for i in range(l+1)],dtype=float) if l>0 else 1.0
        tot=term
        for k in range(1,60):
            term=term*(-x*x/2)/(k*(2*l+2*k+1)); tot+=term
        return tot
    j0=np.sin(x)/x
    if l==0: return j0
    j1=np.sin(x)/x**2-np.cos(x)/x
    a,b=j0,j1
    for n in range(1,l):
        a,b=b,(2*n+1)/x*b-a
    return b
print(" l    mu    R     P     Q_l           R^{l+1} j_l(PR)/P^l      ratio")
for l in [0,1,2,3,5]:
  for mu in [0.0,1.0]:
    for R in [2.0,6.0]:
      for P in [0.2,1.3,5.0]:
        Om=np.sqrt(P*P+mu*mu); t=0.5*R*(xg+1); w=0.5*R*wg; s=np.sqrt(np.maximum(R*R-t*t,0))
        Q=np.sum(w*Il_over(l,mu,s)*np.cos(Om*t))
        rhs=R**(l+1)*jl(l,P*R)/P**l
        print(f"{l:2d} {mu:4.1f} {R:4.1f} {P:5.1f} {Q: .10e} {rhs: .10e} {Q/rhs: .10f}")
