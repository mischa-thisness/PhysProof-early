# Numeric check of the Gaussian transmutation identity (T) and of the Lerch step.
#   int_{R^3} exp(-L|x-c|^2) u(t,x) dx = (pi/L) exp(pi^2 m^2 / L) int_R exp(-L tau^2) u(t+tau,c) dtau
# for u(t,x) = Re sum_j A_j exp(2 pi i (omega_j t + p_j . x)), omega_j = sqrt(|p_j|^2 + m^2).
# Quadrature only, never the closed form on either side (Gauss-Hermite on a product grid).
import numpy as np
np.random.seed(7)
def u(t,x,ps,As,m):
    om=np.sqrt((ps**2).sum(1)+m*m)
    # x: (...,3)
    phase=2*np.pi*(np.einsum('...i,ji->...j',x,ps)+np.multiply.outer(np.asarray(t),om))
    return (np.exp(1j*phase)*As).sum(-1).real
gx,gw=np.polynomial.hermite.hermgauss(200)
def lhs(t,c,L,ps,As,m):
    s=1/np.sqrt(L)
    X,Y,Z=np.meshgrid(gx,gx,gx,indexing='ij')
    W=np.einsum('i,j,k->ijk',gw,gw,gw)
    pts=np.stack([c[0]+s*X,c[1]+s*Y,c[2]+s*Z],-1)
    return (W*u(t,pts,ps,As,m)).sum()*s**3
def rhs(t,c,L,ps,As,m,kappa=None):
    s=1/np.sqrt(L)
    if kappa is None: kappa=np.pi**2*m*m
    val=(gw*u(t+s*gx,np.broadcast_to(c,(len(gx),3)),ps,As,m)).sum()*s
    return (np.pi/L)*np.exp(kappa/L)*val
print(" m     L     t      LHS            RHS          rel.err   wrong-mass RHS (m->1.3m) rel.err")
worst=0
for m in [0.25,1.0,2.0]:
  ps=np.random.normal(size=(5,3))*1.2
  As=np.random.normal(size=5)+1j*np.random.normal(size=5)
  for L in [0.7,2.0,5.0,20.0]:
    for t in [0.0,0.4,-1.3]:
      c=np.array([0.3,-0.2,0.5])
      l=lhs(t,c,L,ps,As,m); r=rhs(t,c,L,ps,As,m)
      wrong=(np.pi/L)*np.exp(np.pi**2*(1.3*m)**2/L)*(r/((np.pi/L)*np.exp(np.pi**2*m*m/L)))
      e=abs(l-r)/max(abs(l),1e-300); worst=max(worst,e)
      print(f"{m:4.2f} {L:5.1f} {t:5.1f} {l: .8e} {r: .8e} {e:.1e}   {abs(l-wrong)/max(abs(l),1e-300):.1e}")
print("worst rel err",worst)
# radial massless control with compactly supported data away from origin: decay rate exp(-L D^2)
# u(t,r)= [phi(r-t)-phi(-r-t)]/r  (d'Alembert, v=r u odd in r), phi supported on [R1,R2]; u=0 on |t|+r<R1
def phi(s,R1=2.0,R2=3.0):
    y=(s-R1)/(R2-R1); out=np.zeros_like(s)
    mask=(y>0)&(y<1); out[mask]=np.exp(-1/(y[mask]*(1-y[mask]))); return out
def urad(t,r): return (phi(r-t)-phi(-r-t))/r
r=np.linspace(1e-6,40,800001)
print("massless radial control (kappa=0): LHS=4 pi int exp(-L r^2) r^2 u dr vs RHS=(pi/L) int exp(-L tau^2) u(t+tau,0) dtau")
for t in [0.0,0.5]:
  for L in [1.0,2.0,4.0]:
    l=4*np.pi*np.trapezoid(np.exp(-L*r*r)*r*r*urad(t,r),r)
    tau=np.linspace(-20,20,1600001)
    # u(s,0)= limit r->0 of [phi(r-s)-phi(-r-s)]/r = 2 phi'(-s)
    h=1e-5; u0=(phi(-(t+tau)+h)-phi(-(t+tau)-h))/h
    rr=(np.pi/L)*np.trapezoid(np.exp(-L*tau*tau)*u0,tau)
    D=2.0-abs(t)
    print(f" t={t} L={L}: LHS={l: .6e} RHS={rr: .6e} rel={abs(l-rr)/max(abs(l),1e-300):.1e}  LHS*exp(L D^2)={l*np.exp(L*D*D): .3e}")
# Lerch step: partial-sum / kernel check 1-exp(-w)=sum_{k>=1} (-1)^{k+1} w^k/k!, kernel tends to 1_{y<b}, kernel<=exp(L0(b-y))
from math import factorial
for w in [0.1,1.0,5.0]:
    s=sum((-1)**(k+1)*w**k/factorial(k) for k in range(1,60)); print("series",w,s,1-np.exp(-w))
y=np.linspace(0,10,100001); b=3.0
for Lam in [1.,5.,50.]:
    Kk=1-np.exp(-np.exp(np.clip(Lam*(b-y),-700,50))); print("kernel Lam",Lam,"max(K-exp(L0(b-y))) with L0=1:",(Kk-np.exp(1.0*(b-y))).max(),"K(1)=",np.interp(1,y,Kk),"K(5)=",np.interp(5,y,Kk))
