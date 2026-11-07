# Independent of num/transmutation_check.py: trapezoid rule on a uniform grid, plane-by-plane,
# no closed form on either side. Phase is coefficientFourier_apply's: exp(2 pi i (omega t + <p,x>)).
import numpy as np
rng=np.random.default_rng(20261104)
def u(t,X,Y,Z,ps,As,om):
    r=np.zeros(np.broadcast(t,X).shape)
    for p,A,w in zip(ps,As,om):
        r=r+(A*np.exp(2j*np.pi*(w*t+p[0]*X+p[1]*Y+p[2]*Z))).real
    return r
def lhs(t,c,L,ps,As,om,h):
    R=6.2/np.sqrt(L); g=np.arange(-R,R+h/2,h); s=0.0
    X,Y=np.meshgrid(c[0]+g,c[1]+g,indexing='ij'); r2=(X-c[0])**2+(Y-c[1])**2
    for z in g:
        s+=(np.exp(-L*(r2+z*z))*u(t,X,Y,c[2]+z,ps,As,om)).sum()
    return s*h**3
def time(t,c,L,ps,As,om,h):
    R=6.2/np.sqrt(L); g=np.arange(-R,R+h/2,h)
    return (np.exp(-L*g*g)*u(t+g,c[0],c[1],c[2],ps,As,om)).sum()*h
print("    m     l      t            LHS            RHS     relerr | relerr under mutants: 2k, -k, (pi/l)^1.5, (pi/l)^.5")
worst=0; mutbest=[1e9]*4
for m in [0.3,1.0,1.7]:
    ps=rng.normal(size=(4,3))*0.9; As=rng.normal(size=4)+1j*rng.normal(size=4)
    om=np.sqrt((ps**2).sum(1)+m*m); k=np.pi**2*m*m
    for L in [1.0,3.0,12.0]:
        for t in [0.0,0.37,-1.1]:
            c=rng.normal(size=3)*0.5
            l=lhs(t,c,L,ps,As,om,0.09/np.sqrt(max(L/3,1))); I=time(t,c,L,ps,As,om,0.01)
            r=(np.pi/L)*np.exp(k/L)*I
            e=abs(l-r)/abs(l); worst=max(worst,e)
            muts=[(np.pi/L)*np.exp(2*k/L)*I,(np.pi/L)*np.exp(-k/L)*I,(np.pi/L)**1.5*np.exp(k/L)*I,(np.pi/L)**.5*np.exp(k/L)*I]
            me=[abs(l-x)/abs(l) for x in muts]
            mutbest=[min(a,b) for a,b in zip(mutbest,me)]
            print(f"{m:5.2f} {L:5.1f} {t:6.2f} {l:14.6e} {r:14.6e} {e:9.1e} | "+" ".join(f"{x:8.1e}" for x in me))
print("worst relerr of the true law:",worst)
print("smallest relerr of each mutant:",mutbest)
