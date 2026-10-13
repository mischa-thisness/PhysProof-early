# Independent check (orchestrator's own code) of the beta^7 coefficient of W(5,5)
# on the side-4 torus: E_Haar[ (1/2)tr H_loop * prod_{p in C7} (1/2)tr U_p ], expected -1/65536.
import numpy as np, sys
L=4
def qmul(a,b):
    a0,a1,a2,a3=a[...,0],a[...,1],a[...,2],a[...,3]; b0,b1,b2,b3=b[...,0],b[...,1],b[...,2],b[...,3]
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3, a0*b1+a1*b0+a2*b3-a3*b2, a0*b2-a1*b3+a2*b0+a3*b1, a0*b3+a1*b2-a2*b1+a3*b0],-1)
def qinv(a): return a*np.array([1,-1,-1,-1])
# links in plane (mu=0,nu=1) only: index (x0,x1,dir)
def forwardLeg(x,mu,n):
    out=[]
    for k in range(n):
        y=list(x); y[mu]=(y[mu]+k)%L; out.append(((tuple(y),mu),True))
    return out
def shiftBy(x,mu,k): y=list(x); y[mu]=(y[mu]+k)%L; return tuple(y)
def reverseWalk(l): return [(e,not b) for (e,b) in l][::-1]
def rectangleLoop(x,mu,nu,I,J):
    return forwardLeg(x,mu,I)+forwardLeg(shiftBy(x,mu,I),nu,J)+reverseWalk(forwardLeg(shiftBy(x,nu,J),mu,I))+reverseWalk(forwardLeg(x,nu,J))
def plaq(x,mu,nu):
    return [((x,mu),True),((shiftBy(x,mu,1),nu),True),((shiftBy(x,nu,1),mu),False),((x,nu),False)]
def hol(U,l):
    h=None
    for (e,b) in l:
        f=U[e] if b else qinv(U[e])
        h=f if h is None else qmul(h,f)
    return h
loop=rectangleLoop((0,0),0,1,5,5)
C7=[(0,0),(1,0),(2,0),(3,0),(0,1),(0,2),(0,3)]
edges=[((a,b),d) for a in range(L) for b in range(L) for d in range(2)]
rng=np.random.default_rng(int(sys.argv[1]) if len(sys.argv)>1 else 12345)
def haar(n):
    q=rng.standard_normal((n,4)); return q/np.linalg.norm(q,axis=1,keepdims=True)
def run(nchunks,n, surf, I,J):
    lp=rectangleLoop((0,0),0,1,I,J)
    vals=[]
    for c in range(nchunks):
        U={e:haar(n) for e in edges}
        f=hol(U,lp)[:,0]
        prod=np.ones(n)
        for x in surf: prod*=hol(U,plaq(x,0,1))[:,0]
        vals.append(f*prod)
    v=np.concatenate(vals); return v.mean(), v.std()/np.sqrt(len(v))
m,s=run(40,100000,C7,5,5)
print("W(5,5) beta^7 coeff: %.4e +- %.1e  (expected %.4e)  z=%.1f"%(m,s,-1/65536,m/s))
# control: (3,3) block of 9 interior? the truth agent says (3,3) leading surface is the 7-plaquette complement too: K=+1/65536
B33c=[(a,b) for a in range(4) for b in range(4) if not (a<3 and b<3)]
m,s=run(40,100000,B33c,3,3); print("W(3,3) complement-7 coeff: %.4e +- %.1e (expected +%.4e) z=%.1f"%(m,s,1/65536,m/s))
