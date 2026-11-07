# Pure-python numeric: two spacelike double cones in 3+1. d = all-pairs Lorentz distance, r = best common
# time collar over unit timelike directions. r <= d always (completed_pairs_of_collar). Is r = d?
import math, random, sys
random.seed(20261104)
def ip(a,b): return -a[0]*b[0]+a[1]*b[1]+a[2]*b[2]+a[3]*b[3]
def sub(a,b): return [x-y for x,y in zip(a,b)]
def add(a,b,t=1.0): return [x+t*y for x,y in zip(a,b)]
def scale(a,t): return [t*x for x in a]
def frame(w):
    e=[scale(w,1/math.sqrt(-ip(w,w)))]
    for k in range(1,4):
        b=[0.0]*4; b[k]=1.0
        for f in e:
            sgn=ip(f,f); b=add(b,f,-ip(b,f)/sgn)
        e.append(scale(b,1/math.sqrt(ip(b,b))))
    return e
def eq_pt(c,R,fr,n):
    nn=math.sqrt(sum(x*x for x in n)) or 1.0
    p=c[:]
    for i in range(3): p=add(p,fr[i+1],R*n[i]/nn)
    return p
def hill(obj,x0,steps=1500,s0=0.5):
    x=x0[:]; fx=obj(x); s=s0
    for it in range(steps):
        y=[xi+random.gauss(0,s) for xi in x]
        fy=obj(y)
        if fy<fx: x,fx=y,fy; s=min(s*1.1,s0*3)
        else: s=max(s*0.985,1e-5)
    return fx,x
def d2_pairs(p1,p2,q1,q2):
    c1=scale(add(p1,p2),.5); c2=scale(add(q1,q2),.5)
    w1=sub(p2,p1); w2=sub(q2,q1)
    R1=math.sqrt(-ip(w1,w1))/2; R2=math.sqrt(-ip(w2,w2))/2
    f1=frame(w1); f2=frame(w2)
    def obj(a):
        x=eq_pt(c1,R1,f1,a[:3]); y=eq_pt(c2,R2,f2,a[3:]); z=sub(x,y); return ip(z,z)
    best=min(hill(obj,[random.gauss(0,1) for _ in range(6)])[0] for _ in range(4))
    for x in (p1,p2):
        for y in (q1,q2):
            z=sub(x,y); best=min(best,ip(z,z))
    return best
def rad(z,u):
    zu=ip(z,u); zz=ip(z,z)
    if zz<=0: return 0.0
    return math.sqrt(zu*zu+zz)-abs(zu)
def rmax(p1,p2,q1,q2):
    zs=[sub(q,p) for q in (q1,q2) for p in (p1,p2)]
    def obj(v):
        u=[math.sqrt(1+sum(x*x for x in v)),*v]
        return -min(rad(z,u) for z in zs)
    return max(-hill(obj,[random.gauss(0,s) for _ in range(3)],steps=2500)[0] for s in (0.1,1,4))
def spacelike_ok(p1,p2,q1,q2):
    return all(ip(sub(q,p),sub(q,p))>1e-6 for q in (q1,q2) for p in (p1,p2))
def rand_cone(vmax):
    v=[random.gauss(0,1) for _ in range(3)]; n=math.sqrt(sum(x*x for x in v)); sp=random.uniform(0,vmax)
    w=[1.0,*[x/n*sp for x in v]]; g=math.sqrt(-ip(w,w)); w=scale(w,1/g)
    R=random.uniform(.2,1.5)
    return scale(w,-R),scale(w,R)
n=int(sys.argv[1]); vmax=float(sys.argv[2]); res=[]
while len(res)<n:
    p1,p2=rand_cone(vmax); q1,q2=rand_cone(vmax)
    t=[random.gauss(0,1) for _ in range(3)]; nn=math.sqrt(sum(x*x for x in t)); L=random.uniform(2,8)
    tt=[random.uniform(-1,1),*[x/nn*L for x in t]]
    q1=add(q1,tt); q2=add(q2,tt)
    if not spacelike_ok(p1,p2,q1,q2): continue
    d2=d2_pairs(p1,p2,q1,q2)
    if d2<=0.01: continue
    d=math.sqrt(d2); r=rmax(p1,p2,q1,q2)
    res.append((r/d,d,r))
res.sort()
print("samples",len(res),"min r/d",res[0],"median",res[len(res)//2],"max",res[-1])
