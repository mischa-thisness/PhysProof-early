# Settles the "unresolved" L=0.7 rows of num/transmutation_check.py at 90 digits. Same RNG draws and
# parameters as that script. Quadrature on both sides (trapezoid sums, spatial integral as a product of
# 1D sums for each plane wave). No closed form is used for either side.
from decimal import Decimal as D, getcontext
import numpy as np
getcontext().prec=90
def _pi():
    def at(x):
        x=D(1)/D(x); s=D(0); t=x; n=1; x2=x*x; sg=1
        while abs(t)>D(10)**-95:
            s+=sg*t/n; t*=x2; n+=2; sg=-sg
        return s
    return 16*at(5)-4*at(239)
PI=_pi(); TP=2*PI
def cs(x):
    x=x%TP
    c=D(0); s=D(0); t=D(1); j=0
    while True:
        r=j%4
        if r==0: c+=t
        elif r==1: s+=t
        elif r==2: c-=t
        else: s-=t
        j+=1; t=t*x/j
        if abs(t)<D(10)**-92 and j>4: break
    return c,s
def trap(L,freq,center):
    # int exp(-L (y-center)^2) exp(2 pi i freq y) dy on a uniform grid centred at `center`
    R=D(22); h=D(1)/D(25)
    re=D(0); im=D(0)
    n=int(R/h)
    for k in range(-n,n+1):
        z=k*h
        w=(-L*z*z).exp()
        c,s=cs(TP*freq*(center+z))
        re+=w*c; im+=w*s
    return re*h,im*h
def cmul(a,b): return (a[0]*b[0]-a[1]*b[1], a[0]*b[1]+a[1]*b[0])
np.random.seed(7)
rows=[]
for m in [0.25,1.0,2.0]:
    ps=np.random.normal(size=(5,3))*1.2
    As=np.random.normal(size=5)+1j*np.random.normal(size=5)
    if m==0.25: continue
    M=D(m); L=D("0.7")
    c=[D("0.3"),D("-0.2"),D("0.5")]
    P=[[D(float(x)) for x in row] for row in ps]
    A=[(D(float(a.real)),D(float(a.imag))) for a in As]
    Om=[(sum(x*x for x in p)+M*M).sqrt() for p in P]
    spat=[]
    tim=[]
    for j in range(5):
        v=(D(1),D(0))
        for i in range(3):
            v=cmul(v,trap(L,P[j][i],c[i]))
        spat.append(v)
        tim.append(trap(L,Om[j],D(0)))
    for t in [D(0),D("0.4"),D("-1.3")]:
        lhs=D(0); rhs0=D(0); 
        for j in range(5):
            ph=cs(TP*Om[j]*t)
            # LHS mode: A * e^{2 pi i om t} * product of spatial sums
            lhs+=cmul(A[j],cmul(ph,spat[j]))[0]
            # RHS mode: A * e^{2 pi i (om t + p.c)} * time sum
            pc=cs(TP*sum(P[j][i]*c[i] for i in range(3)))
            rhs0+=cmul(A[j],cmul(cmul(ph,pc),tim[j]))[0]
        k=PI*PI*M*M/L
        rhs=(PI/L)*k.__class__(k).exp()*rhs0
        wrong=(PI/L)*(2*k).exp()*rhs0
        print(f"m={m} L=0.7 t={float(t):5.1f} LHS={lhs:.12e} RHS={rhs:.12e} relerr={abs(lhs-rhs)/abs(lhs):.2e} doubled-kappa relerr={abs(lhs-wrong)/abs(lhs):.2e}",flush=True)
