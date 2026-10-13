# Orchestrator's own SU(2) heat bath on the 4^4 torus with the tree's action
# S = sum_{x, mu<nu} (1 - (1/2) tr U_p), weight exp(-beta S). Measures W(5,5) and W(1,1),
# averaged over all sites and the 12 ordered (mu,nu), mu != nu.
import numpy as np, sys
L=4; D=4
beta=float(sys.argv[1]); nsweep=int(sys.argv[2]); seed=int(sys.argv[3])
rng=np.random.default_rng(seed)
def qmul(a,b):
    a0,a1,a2,a3=a[...,0],a[...,1],a[...,2],a[...,3]; b0,b1,b2,b3=b[...,0],b[...,1],b[...,2],b[...,3]
    return np.stack([a0*b0-a1*b1-a2*b2-a3*b3, a0*b1+a1*b0+a2*b3-a3*b2, a0*b2-a1*b3+a2*b0+a3*b1, a0*b3+a1*b2-a2*b1+a3*b0],-1)
def qinv(a): return a*np.array([1.,-1,-1,-1])
U=np.zeros((D,L,L,L,L,4)); U[...,0]=1.0   # cold start U[mu][x]
def sh(A,mu,k): return np.roll(A,-k,axis=mu)   # sh(A,mu,1)[x] = A[x+mu]
par=np.indices((L,)*D).sum(0)%2
def staple(mu):
    S=np.zeros((L,)*D+(4,))
    for nu in range(D):
        if nu==mu: continue
        # forward: U_nu(x+mu) U_mu(x+nu)^-1 U_nu(x)^-1
        A=qmul(qmul(sh(U[nu],mu,1),qinv(sh(U[mu],nu,1))),qinv(U[nu]))
        # backward: U_nu(x+mu-nu)^-1 U_mu(x-nu)^-1 U_nu(x-nu)
        Unm=sh(U[nu],nu,-1); Umm=sh(U[mu],nu,-1)
        B=qmul(qmul(qinv(sh(Unm,mu,1)),qinv(Umm)),Unm)
        S+=A+B
    return S
def kp(alpha):
    # Kennedy-Pendleton: sample a0 with density sqrt(1-a0^2) exp(alpha a0)
    n=alpha.shape[0]; out=np.empty(n); todo=np.arange(n)
    while todo.size:
        a=alpha[todo]
        r1,r2,r3,r4=(1-rng.random((4,todo.size)))
        lam2=-(np.log(r1)+np.cos(2*np.pi*r2)**2*np.log(r3))/(2*a)
        ok=r4**2<=1-lam2
        idx=todo[ok]; out[idx]=1-2*lam2[ok]; todo=todo[~ok]
    return out
def update():
    for mu in range(D):
        for p in (0,1):
            S=staple(mu); m=(par==p)
            s=S[m]; k=np.linalg.norm(s,axis=1); V=s/k[:,None]
            a0=kp(beta*k)  # weight exp(beta*(1/2)*Re tr(U S)) = exp(beta*k*Re(UV)_0)
            v=rng.standard_normal((a0.size,3)); v/=np.linalg.norm(v,axis=1,keepdims=True)
            W=np.concatenate([a0[:,None],np.sqrt(np.maximum(0,1-a0**2))[:,None]*v],1)
            U[mu][m]=qmul(W,qinv(V))
def line(mu,n,start):  # product of n forward mu-links starting at each x shifted by start
    h=None
    for k in range(n):
        f=sh(U[mu],mu,k)
        h=f if h is None else qmul(h,f)
    return h
def wilson(mu,nu,I,J):
    A=line(mu,I,0)                      # x -> x+I mu
    B=sh(line(nu,J,0),mu,I)             # x+I mu -> +J nu
    C=sh(line(mu,I,0),nu,J)             # (x+J nu) -> +I mu ; traversed reversed
    Dl=line(nu,J,0)
    H=qmul(qmul(qmul(A,B),qinv(C)),qinv(Dl))
    return H[...,0].mean()
def meas():
    w11=[];w55=[]
    for mu in range(D):
        for nu in range(D):
            if mu==nu: continue
            w11.append(wilson(mu,nu,1,1)); w55.append(wilson(mu,nu,5,5))
    return np.mean(w11),np.mean(w55)
for t in range(300): update()
r=[]
for t in range(nsweep):
    update(); r.append(meas())
r=np.array(r); nb=50; bs=len(r)//nb
bm=r[:nb*bs].reshape(nb,bs,2).mean(1)
m=bm.mean(0); e=bm.std(0,ddof=1)/np.sqrt(nb)
print("beta=%.3f sweeps=%d seed=%d  W11=%.5f+-%.5f  W55=%.3e+-%.1e  z55=%.1f"%(beta,nsweep,seed,m[0],e[0],m[1],e[1],m[1]/e[1]))
