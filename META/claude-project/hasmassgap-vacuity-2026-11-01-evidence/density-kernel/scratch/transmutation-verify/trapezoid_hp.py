# Same RNG draws and parameters as trapezoid_check.py, at 80 digits via stdlib decimal.
# Still quadrature on both sides: time = 1D trapezoid sum, space = per-mode product of 1D trapezoid sums.
# Also reports the double-precision time integral, to test whether the earlier miss was roundoff.
from decimal import Decimal as D, getcontext
import numpy as np
getcontext().prec=90
def _pi():
    # Machin: pi = 16 atan(1/5) - 4 atan(1/239)
    def at(x):
        x=D(1)/D(x); s=D(0); t=x; n=1; x2=x*x; sgn=1
        while abs(t)>D(10)**-95:
            s+=sgn*t/n; t*=x2; n+=2; sgn=-sgn
        return s
    return 16*at(5)-4*at(239)
PI=_pi(); TWO_PI=2*PI
def dexp(x):
    # e^x = (e^(x/2^k))^(2^k) with a small Taylor core
    k=0; y=x
    while abs(y)>D("0.25"): y/=2; k+=1
    s=D(1); t=D(1); n=1
    while True:
        t=t*y/n; 
        if abs(t)<D(10)**-95: break
        s+=t; n+=1
    for _ in range(k): s=s*s
    return s
def cs(x):
    x=x%TWO_PI
    c=D(1); s=D(0); tc=D(1); ts=x; n=1
    # Taylor series with both parts
    c=D(0); s=D(0); t=D(1); j=0
    while True:
        r=j%4
        if r==0: c+=t
        elif r==1: s+=t
        elif r==2: c-=t
        else: s-=t
        j+=1; t=t*x/j
        if abs(t)<D(10)**-95 and j>4: break
    return c,s
def grid(L,nu):
    R=(D(190)/L).sqrt(); h=1/((D(190)*L).sqrt()/PI+nu+2)
    n=int(R/h)+1
    return h,[h*j for j in range(-n,n+1)]
def time_hp(t,c,L,ps,As,om):
    h,g=grid(L,max(om)); s=D(0)
    for tau in g:
        w=dexp(-L*tau*tau)
        for p,A,o in zip(ps,As,om):
            co,si=cs(TWO_PI*(o*(t+tau)+p[0]*c[0]+p[1]*c[1]+p[2]*c[2]))
            s+=w*(A[0]*co-A[1]*si)
    return s*h
def space_hp(t,c,L,ps,As,om):
    tot=D(0)
    for p,A,o in zip(ps,As,om):
        co,si=cs(TWO_PI*o*t)
        re=A[0]*co-A[1]*si; im=A[0]*si+A[1]*co
        for a in range(3):
            h,g=grid(L,abs(p[a])); sr=D(0); si2=D(0)
            for y in g:
                w=dexp(-L*y*y); co,si=cs(TWO_PI*p[a]*(c[a]+y))
                sr+=w*co; si2+=w*si
            sr*=h; si2*=h
            re,im=re*sr-im*si2,re*si2+im*sr
        tot+=re
    return tot
rng=np.random.default_rng(20261104)
def Df(x): return D(float(x))
worst=D(0); rows=[]; wmut=[D(10)**9]*2
for m in [0.3,1.0,1.7]:
    ps0=rng.normal(size=(4,3))*0.9; As0=rng.normal(size=4)+1j*rng.normal(size=4)
    mm=Df(m); ps=[[Df(x) for x in p] for p in ps0]; As=[(Df(a.real),Df(a.imag)) for a in As0]
    om=[(sum(x*x for x in p)+mm*mm).sqrt() for p in ps]; k=PI*PI*mm*mm
    for L0 in [1.0,3.0,12.0]:
        for t0 in [0.0,0.37,-1.1]:
            c0=rng.normal(size=3)*0.5
            L=Df(L0); t=Df(t0); c=[Df(x) for x in c0]
            I=time_hp(t,c,L,ps,As,om); l=space_hp(t,c,L,ps,As,om); r=(PI/L)*dexp(k/L)*I
            e=abs(l-r)/abs(l); worst=max(worst,e)
            r2=(PI/L)*dexp(2*k/L)*I; r3=(PI/L)*dexp(-k/L)*I
            wmut=[min(wmut[0],abs(l-r2)/abs(l)),min(wmut[1],abs(l-r3)/abs(l))]
            g=np.arange(-6.2/np.sqrt(L0),6.2/np.sqrt(L0)+0.005,0.01); on=np.sqrt((ps0**2).sum(1)+m*m)
            d=sum(((A*np.exp(2j*np.pi*(w*(t0+g)+p@c0))).real*np.exp(-L0*g*g)).sum() for p,A,w in zip(ps0,As0,on))*0.01
            rows.append((m,L0,t0,float(l),float(r),float(e),float(I),float(d)))
print("    m     l      t        LHS(80dig)     RHS(80dig)   relerr80      I(80dig)    I(double)")
for x in rows: print(f"{x[0]:5.2f} {x[1]:5.1f} {x[2]:6.2f} {x[3]:14.6e} {x[4]:14.6e} {x[5]:10.1e} {x[6]:12.3e} {x[7]:12.3e}")
print("worst relerr of the true law at 80 digits:",f"{float(worst):.3e}")
print("smallest relerr of mutants 2k, -k at 80 digits:",[f"{float(x):.3e}" for x in wmut])
