import sys, itertools, numpy as np
from fractions import Fraction
from lattice import *
from glue import glue, mc_value
x0=(0,0,0,0); MU,NU=0,1
def word(l): return [(e, 1 if b else -1) for e,b in l]
def site(i,j): return (i%4, j%4, 0, 0)
def plaq_ij(i,j): return word(plaq(site(i,j),MU,NU))
def min_surfaces(I,J):
    a,r=divmod(I,4); b,s=divmod(J,4)
    n=[(I//4)+(1 if k< r else 0) for k in range(4)]
    m=[(J//4)+(1 if k< s else 0) for k in range(4)]
    S0=frozenset((i,j) for i in range(4) for j in range(4) if (n[i]*m[j])%2)
    S1=frozenset((i,j) for i in range(4) for j in range(4))-S0
    k=min(len(S0),len(S1))
    return k,[S for S in (S0,S1) if len(S)==k]
def check_boundary(I,J,S):
    h=hits(rectangleLoop(x0,MU,NU,I,J))
    odd={e for e,v in h.items() if v%2}
    c={}
    for (i,j) in S:
        for e,bb in plaq(site(i,j),MU,NU): c[e]=c.get(e,0)+1
    return odd=={e for e,v in c.items() if v%2}
def leading(I,J,nsamp=1_000_000):
    l=rectangleLoop(x0,MU,NU,I,J)
    if not any(v%2 for v in hits(l).values()): return None
    k,Ss=min_surfaces(I,J)
    tot=0.0; err2=0.0; info=[]
    for S in Ss:
        assert check_boundary(I,J,S)
        words=[word(l)]+[plaq_ij(i,j) for (i,j) in sorted(S)]
        coef,rem=glue(Fraction(1,2),words)
        v,e=mc_value(coef,rem,nsamp=nsamp)
        nrem=len({x for w in rem for x,_ in w})
        info.append((len(S),str(coef),len(rem),nrem,v,e))
        tot+=v; err2+=e*e
    return k,tot,err2**0.5,info
if __name__=="__main__":
    pairs=eval(sys.argv[1]); ns=int(sys.argv[2]) if len(sys.argv)>2 else 1_000_000
    for (I,J) in pairs:
        r=leading(I,J,ns)
        if r is None: print(I,J,"even"); continue
        k,t,e,info=r
        print("I=%d J=%d order beta^%d  coef(of (beta/2)^%d)=%.6g +- %.2g  ratio to 2^-n: %.4f  %s"%(I,J,k,k,t,e,t*2**k,info),flush=True)
