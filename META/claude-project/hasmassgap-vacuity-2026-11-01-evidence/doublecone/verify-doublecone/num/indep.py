# Independent numeric check, written from scratch; does not import the colleague's core.
# Signature (-,+,+,+). Cone = (lower tip, upper tip). Minimises over the FULL cones, not just equators.
import numpy as np, math, sys
rng=np.random.default_rng(7)
eta=np.array([-1.,1.,1.,1.])
def ip(a,b): return np.sum(eta*a*b,axis=-1)
def triad(T):
    w=T/np.sqrt(-ip(T,T))
    es=[]
    for k in range(1,4):
        b=np.zeros(4); b[k]=1.
        b=b+ip(b,w)*w
        for f in es: b=b-ip(b,f)*f
        es.append(b/np.sqrt(ip(b,b)))
    return w,np.array(es)
def to_cone(p,x,y):
    # p: (...,4) raw -> a point of the cone by radial projection onto |t|+|v|<=1
    T=y-x; R=math.sqrt(-ip(T,T))/2; w,E=triad(T); c=(x+y)/2
    t=p[...,0]; v=p[...,1:]
    nv=np.sqrt(np.sum(v*v,axis=-1)); s=np.abs(t)+nv
    f=np.where(s>1,1/np.maximum(s,1e-300),1.)
    t=t*f; v=v*f[...,None]
    return c+R*(t[...,None]*w+np.einsum('...i,ij->...j',v,E))
def de_min(x1,y1,x2,y2,pop=400,gens=1500,seeds=()):
    P=rng.normal(0,.7,size=(pop,8))
    for i,s in enumerate(seeds): P[i]=s
    def f(P):
        a=to_cone(P[:,:4],x1,y1); b=to_cone(P[:,4:],x2,y2); q=a-b
        return ip(q,q)
    F=f(P)
    for g in range(gens):
        i=rng.permutation(pop); j=rng.permutation(pop); k=rng.permutation(pop)
        best=P[np.argmin(F)]
        Fm=rng.uniform(.3,.9,size=(pop,1))
        V=P+Fm*(best-P)+Fm*(P[i]-P[j]) if g%2==0 else P[k]+Fm*(P[i]-P[j])
        cr=rng.uniform(size=(pop,8))<.8
        U=np.where(cr,V,P)
        FU=f(U); m=FU<F
        P[m]=U[m]; F[m]=FU[m]
    return float(F.min())
def rmax_brute(x1,y1,x2,y2,n=400000):
    # no use of the closed form: search over unit timelike u, minimum root over all four tip pairs
    Qs=[b-a for b in (x2,y2) for a in (x1,y1)]
    def rad(Q,u):
        qu=ip(Q,u); qq=ip(Q,Q)
        return np.where(qq>0,np.sqrt(qu*qu+qq)-np.abs(qu),0.)
    def val(u): return np.min(np.stack([rad(Q,u) for Q in Qs]),axis=0)
    def u_of(v):
        return np.concatenate([np.sqrt(1+np.sum(v*v,axis=-1,keepdims=True)),v],axis=-1)
    best=-1;bv=np.zeros(3)
    for scale in (0.1,1,10,100):
        v=rng.normal(0,scale,size=(n//4,3)); r=val(u_of(v)); i=int(np.argmax(r))
        if r[i]>best: best=float(r[i]); bv=v[i]
    s=1.
    for it in range(600):
        v=bv+rng.normal(0,s,size=(4000,3)); r=val(u_of(v)); i=int(np.argmax(r))
        if r[i]>best: best=float(r[i]); bv=v[i]
        else: s*=.97
    return best,bv
def closed(x1,y1,x2,y2):
    Qp=y2-x1;Qm=x2-y1;P=ip(Qp,Qm)
    return math.sqrt(P-math.sqrt(P*P-ip(Qp,Qp)*ip(Qm,Qm)))
def fam(R,c,L,inplane=False):
    s=math.sqrt(c*c-1)
    a=np.array([R*c,R*s,0,0]); b=np.array([R*c,-R*s,0,0])
    disp=np.array([0,L,0,0]) if inplane else np.array([0,0,L,0])
    return -a,a,disp-b,disp+b
def row(name,x1,y1,x2,y2,seeds=()):
    d2=de_min(x1,y1,x2,y2,seeds=seeds)
    r,_=rmax_brute(x1,y1,x2,y2); rc=closed(x1,y1,x2,y2)
    print(f"{name:42s} d2_DE={d2:.8g} d={math.sqrt(max(d2,0)):.6f} r_brute={r:.6f} r_closed={rc:.6f} ratio={rc/math.sqrt(d2):.6f}",flush=True)
    return d2,r,rc
def fam_exact(R,c,L):
    t2=(c*c-1)/(c*c)
    return t2*(L*L-4*R*R*c*c) if L<=2*R*c*c else (L-2*R)**2
print("== Lean family, closed-form d^2 vs full-cone DE")
for R,c,r0 in [(1,1.25,.05),(1,1.25,.01),(1,1.25,1.0),(1,2.0,.1),(1.5,2.0,.1)]:
    x1,y1,x2,y2=fam(R,c,2*R*c+r0)
    d2,r,rc=row(f"R={R} c={c} r0={r0}",x1,y1,x2,y2)
    print(f"    Lean bound r0(4R(c-1)+r0)={r0*(4*R*(c-1)+r0):.6g}  mutant bound r0(4Rc+r0)={r0*(4*R*c+r0):.6g}  closed d2={fam_exact(R,c,2*R*c+r0):.6g}")
print("== colleague's 'bounded rapidity and radius' rows: symmetric family at the box corner")
def solve(theta,R,dt=1.0):
    c=math.cosh(theta/2); t2=math.tanh(theta/2)**2
    L1=math.sqrt(dt*dt/t2+4*R*R*c*c)
    L=L1 if L1<=2*R*c*c else 2*R+dt
    if L<=2*R*c: raise SystemExit("infeasible")
    return c,L
for theta,Rd,rep in [(0.1,1,.9975),(1,1,.7457),(3,1,.1349),(1,10,.1137),(3,10,.025006),(3,.1,.731196),(1,.1,.974581)]:
    c,L=solve(theta,Rd)
    x1,y1,x2,y2=fam(Rd,c,L)
    d2,r,rc=row(f"theta={theta} R/d={Rd} (reported {rep})",x1,y1,x2,y2)
print("== in-plane displacement control: tilted but ratio should be 1")
for R,c,r0 in [(1,1.25,.05),(1,2.0,.1),(1,14.0,2.0)]:
    x1,y1,x2,y2=fam(R,c,2*R*c+r0,inplane=True)
    row(f"inplane R={R} c={c} r0={r0}",x1,y1,x2,y2)
print("== same-tilt (parallel) control")
for R,c,r0 in [(1,1.25,.05),(1,2.0,.1)]:
    s=math.sqrt(c*c-1); L=2*R*c+r0
    a=np.array([R*c,R*s,0,0]); disp=np.array([0,0,L,0])
    row(f"parallel R={R} c={c} r0={r0}",-a,a,disp-a,disp+a)
