"""High precision re-evaluation (Python decimal, 60 digits) of named pairs. No floats enter d^2 or r_max:
inputs are exact decimals, alternating minimisation is closed form with sqrt only, starts are rational.
Each pair prints: Lean's lower bound where applicable, d^2, Q+^2, Q-^2, rho, r_max (closed form and tip form), ratio, f(rho/d)."""
from decimal import Decimal as D, getcontext
import sys, itertools
getcontext().prec = 60
def ip(a,b): return -a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]
def add(a,b): return [x+y for x,y in zip(a,b)]
def sub(a,b): return [x-y for x,y in zip(a,b)]
def sc(t,a): return [t*x for x in a]
def proj_unit(a,w):
    v=add(a,sc(ip(a,w),w)); return sc(1/ip(v,v).sqrt(),v)
def best_on(c,R,w,other):
    z=sub(c,other); zw=ip(z,w); zp=add(z,sc(zw,w)); pn=ip(zp,zp).sqrt()
    return sub(c,sc(R/pn,zp))
STARTS=[[D(0),D(a),D(b),D(e)] for a,b,e in itertools.product([1,-1,3,-3],[1,-1,0,2],[1,-1,2])]
def d2_min(c1,R1,w1,c2,R2,w2,iters=250,extra_starts=()):
    best=None;bq=None
    for st in list(STARTS)+list(extra_starts):
        n=proj_unit(st,w1); x=add(c1,sc(R1,n))
        prev=None
        for k in range(iters):
            y=best_on(c2,R2,w2,x); x=best_on(c1,R1,w1,y)
            if k%10==9:
                q=sub(y,x); v=ip(q,q)
                if prev is not None and abs(v-prev)<D(10)**-45*abs(v): break
                prev=v
        y=best_on(c2,R2,w2,x); q=sub(y,x); v=ip(q,q)
        if best is None or v<best: best,bq=v,q
    return best,bq
def collar(c1,R1,w1,c2,R2,w2):
    C=sub(c2,c1); W=add(sc(R1,w1),sc(R2,w2)); rho=(-ip(W,W)).sqrt(); E=sc(1/rho,W)
    C0=-ip(C,E); X=(ip(C,C)+C0*C0).sqrt(); a=X+C0-rho; b=X-C0-rho
    r=(a*b).sqrt()
    Qp=add(C,W); Qm=sub(C,W); P=ip(Qp,Qm); r2=P-(P*P-ip(Qp,Qp)*ip(Qm,Qm)).sqrt()
    return rho,r,r2.sqrt(),ip(Qp,Qp),ip(Qm,Qm)
def fK(K): return (K*K+1).sqrt()-K
def axis(c,s,sign=1): return [c,sign*s,D(0),D(0)]
def report(name,c1,R1,w1,c2,R2,w2,lean=None,extra='',starts=(),closed=None):
    rho,r,rt,qp,qm=collar(c1,R1,w1,c2,R2,w2)
    d2,q=d2_min(c1,R1,w1,c2,R2,w2,extra_starts=starts)
    if d2>qp or d2>qm: print('   alternating minimiser unconverged, above the tips: d2=',d2)
    d2=min(d2,qp,qm)
    if closed is not None:
        print(f'   closed form d^2={closed:.12E}, rel diff to numeric {abs(closed-d2)/d2:.2E}')
        assert abs(closed-d2)/d2<D(10)**-6, 'closed form mismatch'
    d=d2.sqrt(); K=rho/d
    print(f"{name}\n   d^2={d2:.12E} Q+^2={qp:.6E} Q-^2={qm:.6E} rho={rho:.8E} r_max={r:.12E} (tip form rel diff {abs(r-rt)/r:.1E})")
    print(f"   ratio r/d={r/d:.12E}  rho/d={K:.6E}  f(rho/d)={fK(K):.12E}  ratio/f={r/d/fK(K):.8f}  lean_bound_d2={lean if lean is None else f'{lean:.8E}'}  minimiser q={[f'{x:.4E}' for x in q]} {extra}",flush=True)
    assert r/d<=1+D(10)**-30, 'ratio exceeds 1'
    assert r/d>=fK(K)*(1-D(10)**-30), 'below lower bound'
    if lean is not None: assert d2>=lean*(1-D(10)**-30), 'Lean lower bound violated'
O=[D(0)]*4
# T1: the Lean family at d=1, r=1/100 (fixed axes cosh=5/4)
c,s=D(5)/4,D(3)/4
for (dd,rr) in [(D(1),D('0.01')),(D(1),D('1e-6')),(D(1000),D(1))]:
    R=2*dd*dd/rr; r0=rr/2; L=2*R*c+r0
    report(f"T1 fixed axes cosh(theta/2)=5/4: d_target={dd} r_target={rr}, R={R}",O,R,axis(c,s),[D(0),D(0),L,D(0)],R,axis(c,s,-1),lean=r0*(4*R*(c-1)+r0))
# T2: unit radius, D large
for DD in [D(10),D(1000),D(10)**6]:
    c=(DD*DD+4)/8+1; s=(c*c-1).sqrt(); R=D(1); r0=D(2); L=2*R*c+r0
    report(f"T2 unit radii, target d={DD}, cosh(theta/2)={c:.4E}",O,R,axis(c,s),[D(0),D(0),L,D(0)],R,axis(c,s,-1),lean=r0*(4*R*(c-1)+r0))
# T3: sharpness family for K
for K,eps in [(D(1),D('1e-3')),(D(10),D('1e-4')),(D('0.1'),D('1e-3'))]:
    c=K/eps+1; s=(c*c-1).sqrt(); R=1/(2*c); g=1-1/c; dd=1/K; r0=(g*g+dd*dd).sqrt()-g; L=2*R*c+r0
    report(f"T3 sharp family K={K} eps={eps} (target r/d <= {fK(K)+eps:.8f})",O,R,axis(c,s),[D(0),D(0),L,D(0)],R,axis(c,s,-1),lean=r0*(4*R*(c-1)+r0))
# T4: very unequal radii, huge rapidity. R1=1, R2=1e6, relative rapidity theta with e^theta = 1e13, C perpendicular.
def rapid(et): return (et+1/et)/2,(et-1/et)/2
for mu,et in [(D(10)**3,D(10)**4),(D(10)**6,D(10)**7),(D(10)**6,D(10)**13)]:
    c12,s12=rapid(et)
    w1=[D(1),D(0),D(0),D(0)]; w2=[c12,s12,D(0),D(0)]
    W=add(w1,sc(mu,w2)); rho=(-ip(W,W)).sqrt(); E=sc(1/rho,W)
    for g in [D('1e-3'),D(1)]:
        # centre difference: time-symmetric in the W frame, along e2 (perpendicular to the plane of the axes)
        C=[D(0),D(0),(1+g)*rho,D(0)]
        report(f"T4 R2/R1={mu}, e^theta={et}, gap g={g}",O,D(1),w1,C,mu,w2)
# T4b: radius ratio large, rapidity not: the smaller cone acts as a point, ratio near 1
for mu,et in [(D(10)**6,D(10)**2),(D(10)**6,D(10)**5)]:
    c12,s12=rapid(et)
    w1=[D(1),D(0),D(0),D(0)]; w2=[c12,s12,D(0),D(0)]
    W=add(w1,sc(mu,w2)); rho=(-ip(W,W)).sqrt()
    for g in [D('1e-3'),D(1)]:
        C=[D(0),D(0),(1+g)*rho,D(0)]
        report(f"T4b R2/R1={mu}, e^theta={et}, gap g={g}",O,D(1),w1,C,mu,w2)
# T5: nearly touching at small rapidity; T6: parallel with time shift, T7: in-plane centre difference
c,s=rapid(D('1.1'))
tan2=(s/c)**2
for g in [D('1e-3'),D('1e-9'),D('1e-20')]:
    A=2*c; L=A*(1+g)
    ca=L/(2*c*c); sa=(1-ca*ca).sqrt()
    st=[add(sc(sa,[s,c,D(0),D(0)]),sc(ca,[D(0),D(0),D(1),D(0)])), add(sc(-sa,[s,c,D(0),D(0)]),sc(ca,[D(0),D(0),D(1),D(0)]))]
    report(f"T5 e^(theta/2)=1.1, gap g={g}",O,D(1),axis(c,s),[D(0),D(0),L,D(0)],D(1),axis(c,s,-1),starts=st,closed=tan2*(L*L-A*A))
report("T6 parallel, unequal radii, time shift: ratio must be 1",O,D(2),[D(1),D(0),D(0),D(0)],[D(3),D(30),D(0),D(0)],D(5),[D(1),D(0),D(0),D(0)])
c,s=rapid(D(4))
report("T7 tilted, centre difference in the plane of the axes (1+1 reduction): ratio must be 1",O,D(1),axis(c,s),[D(2),D(40),D(0),D(0)],D(3),axis(c,s,-1))
report("T8 same axes tilt, centre difference out of plane by a little",O,D(1),axis(c,s),[D(2),D(40),D(1),D(0)],D(3),axis(c,s,-1))
