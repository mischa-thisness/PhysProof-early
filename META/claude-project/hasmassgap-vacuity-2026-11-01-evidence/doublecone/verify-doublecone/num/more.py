# Extra independent checks. Reuses only my own helper functions.
import importlib.util,sys,math,re
import numpy as np
src=open('indep.py').read().split('print("== Lean family')[0]
exec(src)
print("== 1. an explicit pair inside every rejection rule of dc_check.py (R<=1.5, L in [2,8], d^2>0.01, |v|<0.9)")
R,c,r0=1.5,2.0,0.1
s=math.sqrt(c*c-1)
print(" boost speed v=s/c=",s/c)
x1,y1,x2,y2=fam(R,c,2*R*c+r0)
print(" L=",2*R*c+r0)
Qs=[b-a for b in (x2,y2) for a in (x1,y1)]
print(" min tip interval^2 (dc_check spacelike_ok needs >1e-6):",min(ip(Q,Q) for Q in Qs))
row("dc_check-admissible",x1,y1,x2,y2)
print("== 2. dc_check sampler with exact collar and DE distance, how rare are low ratios?")
rng2=np.random.default_rng(11)
def rand_cone(vmax):
    v=rng2.normal(size=3); n=np.linalg.norm(v); sp=rng2.uniform(0,vmax)
    w=np.array([1.,*(v/n*sp)]); g=math.sqrt(-ip(w,w)); w=w/g
    R=rng2.uniform(.2,1.5)
    return -R*w,R*w
for vmax,N in [(0.995,400)]:
    res=[]
    while len(res)<N:
        p1,p2=rand_cone(vmax); q1,q2=rand_cone(vmax)
        t=rng2.normal(size=3); t=t/np.linalg.norm(t); L=rng2.uniform(2,8)
        tt=np.array([rng2.uniform(-1,1),*(t*L)])
        q1=q1+tt;q2=q2+tt
        if not all(ip(q-p,q-p)>1e-6 for q in (q1,q2) for p in (p1,p2)): continue
        d2=de_min(p1,p2,q1,q2,pop=60,gens=200)
        if d2<=0.01: continue
        res.append(closed(p1,p2,q1,q2)/math.sqrt(d2))
    res=np.array(sorted(res))
    print(f" vmax={vmax} N={N} min={res[0]:.4f} p1={res[N//100]:.4f} p5={res[N//20]:.4f} median={res[N//2]:.4f} frac<0.73={np.mean(res<.73):.4f}")
print("== 3. high R row the colleague's family_check sampled at 278 against an exact 1.8")
R,c,r0=200.,1.25,.005
x1,y1,x2,y2=fam(R,c,2*R*c+r0)
d2,r,rc=row("R=200 c=1.25 r0=.005 (closed d2=1.800009)",x1,y1,x2,y2)
print("    Lean bound",r0*(4*R*(c-1)+r0),"closed",fam_exact(R,c,2*R*c+r0))
print("== 4. asymmetric collar: sqrt(r1 r2) over t in (-r1,r2) cannot beat r_max on the family (in-plane u scan)")
R,c,r0=1.,1.25,.05
x1,y1,x2,y2=fam(R,c,2*R*c+r0)
Qp=y2-x1;Qm=x2-y1
best=0
for phi in np.linspace(-3,3,6001):
    for nn in ([0,0,1,0],[0,1,0,0]):
        n=np.array(nn,float)
        u=np.array([math.cosh(phi),0,0,0])+math.sinh(phi)*n
        def roots(Q):
            qu=ip(Q,u);qq=ip(Q,Q);D=math.sqrt(qu*qu+qq)
            return qu+D,qu-D   # (Q+tu)^2=qq+2t qu - t^2 vanishes at t=qu+-D
        rp=[roots(Q) for Q in (Qp,Qm,y2-y1+0*Qp+x1*0 if False else x2-x1,y2-y1)]
        up=min(a for a,b in rp); dn=min(-b for a,b in rp)
        best=max(best,math.sqrt(up*dn))
print(" best sqrt(r1 r2) =",best," r_max =",closed(x1,y1,x2,y2))
