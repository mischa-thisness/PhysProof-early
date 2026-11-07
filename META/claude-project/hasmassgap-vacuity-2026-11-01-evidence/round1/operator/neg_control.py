# Negative controls for the shell-axis identity: it must FAIL when mutated.
import numpy as np
xg,wg=np.polynomial.legendre.leggauss(4000)
def I0(x):
    x=np.asarray(x,float); s=np.ones_like(x); term=np.ones_like(x); q=(x/2)**2
    for k in range(1,300):
        term=term*q/(k*k); s=s+term
    return s
def Q(R,mu_kernel,Om,Tcut=None):
    up=R if Tcut is None else min(R,Tcut)
    t=0.5*up*(xg+1); w=0.5*up*wg
    return np.sum(w*I0(mu_kernel*np.sqrt(np.maximum(R*R-t*t,0)))*np.cos(Om*t))
R=7.0; mu=1.0
Ps=np.array([0.2,0.7,1.3,2.7,5.0,9.0])
print("P      exact sin(RP)/P   correct kernel    wrong-mass kernel(1.1)  off-shell Omega(+0.1)  truncated |t|<6 (R=7)")
for P in Ps:
    Om=np.sqrt(P*P+mu*mu)
    print(f"{P:4.1f} {np.sin(R*P)/P: .8e} {Q(R,mu,Om): .8e} {Q(R,1.1,Om): .8e} {Q(R,mu,Om+0.1): .8e} {Q(R,mu,Om,6.0): .8e}")
