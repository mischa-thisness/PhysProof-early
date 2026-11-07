# Explicit no-limit counterexample family, numerics. Physical mass mu = 2*pi*m.  Lean measure d^3p/(2 omega) = (2pi)^-2 d^3P/(2 Omega).
# a(t,y)=A(t)alpha(|y|) in box, g_T(t,x)=b(t)(sigma_R * phi)(x-x0), f_T(t,x)=(kappa_R *_t b)(t) phi(x-x0) in tube T, [f_T]=[g_T] exactly.
import numpy as np, sys
xg,wg=np.polynomial.legendre.leggauss(1200)
def bump(u):
    out=np.zeros_like(u); mask=np.abs(u)<1
    out[mask]=np.exp(-1.0/(1-u[mask]**2)); return out
def ft_time(tau,Om):   # int b(t) cos(Om t) dt, normalised int b =1
    t=tau*xg; w=tau*wg; b=bump(xg); nrm=np.sum(w*b)
    out=np.zeros_like(Om)
    for i in range(0,len(Om),2000):
        out[i:i+2000]=(np.cos(np.outer(Om[i:i+2000],t))@(w*b))/nrm
    return out
def ft_radial(rho,P):  # int alpha(|y|) e^{iPy} d^3y normalised =1 at P=0
    r=0.5*rho*(xg+1); w=0.5*rho*wg; al=bump(r/rho); nrm=np.sum(w*4*np.pi*r*r*al)
    out=np.zeros_like(P)
    for i in range(0,len(P),2000):
        Pi=P[i:i+2000]
        out[i:i+2000]=(np.sinc(np.outer(Pi,r)/np.pi)@(w*4*np.pi*r*r*al))/nrm
    return out
mu=float(sys.argv[1]) if len(sys.argv)>1 else 1.0
Z=(2*np.pi)**-2
tau_a,rho_a,tau_b,rho_phi=0.5,0.5,0.125,0.125
Pmax,dP=900.0,0.002
P=(np.arange(int(Pmax/dP))+0.0)*dP; Om=np.sqrt(P*P+mu*mu)
Ahat=ft_time(tau_a,Om); bhat=ft_time(tau_b,Om); alhat=ft_radial(rho_a,P); phat=ft_radial(rho_phi,P)
G=Ahat*bhat*alhat*phat/Om
def trap_even(F):  # trapezoid on [0,inf) for an even smooth integrand
    return dP*(0.5*F[0]+F[1:].sum())
def Hhat(y): return trap_even(G*np.cos(P*y))
Na2=Z*4*np.pi*trap_even(P*P/(2*Om)*(Ahat*alhat)**2)
Na=np.sqrt(Na2)
gnorm_fn=(bhat*phat)**2/Om
I0_=trap_even(gnorm_fn)
print(f"mu={mu}  ||[a]||={Na:.6e}   I=int b^2 phi^2/Omega dP={I0_:.6e}")
print(" T        R        D       L     Hhat(L)        O(T)=<a,g>     ||g||          rho=O/(Na Ng)   rho*D      |cov|=(1-e^-rho)/e  d=sqrt(inf interval)  exp(-mu*d)     collar exp(-mu*13.75)")
L=None
for T in [8,10,20,50,100,300,1000,1e4,1e6,1e8]:
    R=T-0.25; Dd=T+16.0; L=Dd-R; S=Dd+R
    HL=Hhat(L); HS=Hhat(S) if S*dP<1.0 else 0.0
    O=Z*4*np.pi*(HL-HS)/(4*R*Dd)
    Ng2=Z*np.pi/(R*R)*(I0_-(trap_even(gnorm_fn*np.cos(2*R*P)) if 2*R*dP<1.0 else 0.0))
    Ng=np.sqrt(Ng2)
    rho=O/(Na*Ng)
    cov=np.exp(-1.0)*(1-np.exp(-rho))
    d=np.sqrt((55/4)*(2*T+63/4))
    print(f"{T:8.0f} {R:9.2f} {Dd:9.2f} {L:5.2f} {HL: .6e} {O: .6e} {Ng:.6e} {rho:.6e} {rho*Dd:.6e} {cov:.6e} {d:10.3f} {np.exp(-mu*d):.3e} {np.exp(-mu*13.75):.3e}")
# position-space prediction of Hhat(L) for pointlike sources: K0(mu L)
def K0(x):
    t=np.linspace(0,8,200001); return np.trapezoid(np.exp(-x*np.cosh(t)),t)
print("K0(mu L) pointlike reference:",K0(mu*L))
