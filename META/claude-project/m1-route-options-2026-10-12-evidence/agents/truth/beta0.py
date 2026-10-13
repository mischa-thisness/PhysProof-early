import numpy as np, sys
from lattice import *
rng = np.random.default_rng(12345)
x0 = (0,0,0,0)
def e(a): return 1.0 if a==0 else (0.75 if a==1 else 0.5)
def m(a): return {0:1.0, 2:-0.5}.get(a, 0.0)
def formula(I,J):
    a,r = divmod(I,4); b,s = divmod(J,4)
    if I==0 or J==0: return 1.0
    if r==0 and s==0: return 1 - 4/3*(1-0 if False else 1)*0 + 0 if False else 1-4/3*(1-e(0))*0 if False else 1-(4/3)*(e(a)*e(b) if True else 0)
    if r==0 and s!=0: return m(a)**2 if a%2==0 else None
    if s==0 and r!=0: return m(b)**2 if b%2==0 else None
    return None
Nmax = int(sys.argv[1]) if len(sys.argv)>1 else 20
NS = 200000
rows=[]
for I in range(0,Nmax+1):
    for J in range(0,Nmax+1):
        l = rectangleLoop(x0,0,1,I,J)
        h = hits(l)
        odd = any(v%2 for v in h.values())
        f = formula(I,J)
        if odd:
            assert f is None or I==0 or J==0, (I,J,f)
            rows.append((I,J,'odd',0.0,None,None)); continue
        edges = sorted(h); idx={ed:i for i,ed in enumerate(edges)}
        U = haar(rng,(NS,len(edges)))
        w = holonomy(l,U,idx)[:,0]
        rows.append((I,J,'even',f,w.mean(),w.std()/np.sqrt(NS)))
neg=[r for r in rows if r[2]=='even' and r[4] is not None and r[4]+4*r[5]<0]
bad=[r for r in rows if r[2]=='even' and r[3] is not None and abs(r[3]-r[4])>5*r[5]+1e-12]
for r in rows:
    if r[2]=='even': print("I=%2d J=%2d even formula=%s MC=%.5f +- %.5f"%(r[0],r[1],r[3],r[4],r[5]))
print("odd count",sum(1 for r in rows if r[2]=='odd'),"even count",sum(1 for r in rows if r[2]=='even'))
print("MC-negative even cases:",neg)
print("formula mismatches:",bad)
