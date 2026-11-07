# Numeric check of the Riemann-kernel identities, plain numpy.
import numpy as np, math
def I0(z):
    # series for I_0
    z=np.asarray(z,dtype=float)
    s=np.ones_like(z); t=np.ones_like(z)
    for n in range(1,60):
        t=t*(z*z/4)/(n*n); s=s+t
    return s
def bump(y,R2):
    # smooth bump in y, y<R2, compactly supported on the right, flat-ish near 0
    u=np.clip(y/R2,0,1)
    out=np.zeros_like(u)
    mask=u<1
    out[mask]=np.exp(-1.0/(1-u[mask]))
    return out
def trap(f,x): return np.trapezoid(f,x)
def Lambda(tau,psi,m,Ny=4001,R2=1.0):
    # pi * int_{tau^2}^{R2} psi(y) I0(2 pi m sqrt(y-tau^2)) dy
    if tau*tau>=R2: return 0.0
    y=np.linspace(tau*tau,R2,Ny)
    return math.pi*trap(psi(y)*I0(2*math.pi*m*np.sqrt(np.maximum(y-tau*tau,0))),y)
def lhs3d(k,psi,R):
    r=np.linspace(0,R,20001)
    # 4 pi r^2 psi(r^2) sinc(2 pi k r), sinc = sin(z)/z
    z=2*math.pi*k*r
    return trap(4*math.pi*r*r*psi(r*r)*np.sinc(z/math.pi),r)
def rhs1d(om,psi,m,R):
    taus=np.linspace(-R,R,4001)
    L=np.array([Lambda(t,psi,m,R2=R*R) for t in taus])
    return trap(L*np.cos(2*math.pi*om*taus),taus)
print("F1: sin(Kr)/K vs (1/2) int_{-r}^{r} I0(M sqrt(r^2-t^2)) cos(W t) dt, W^2=K^2+M^2")
for (K,M,r) in [(1.3,0.7,1.1),(4.0,2.0,0.9),(0.2,3.0,2.0),(7.0,6.283,1.5)]:
    W=math.sqrt(K*K+M*M)
    t=np.linspace(-r,r,400001)
    rhs=0.5*trap(I0(M*np.sqrt(np.maximum(r*r-t*t,0)))*np.cos(W*t),t)
    print(f"K={K} M={M} r={r}: lhs={math.sin(K*r)/K:.10f} rhs={rhs:.10f} diff={math.sin(K*r)/K-rhs:.2e}")
print("F3: FT3[psi(|x|^2)](p) vs FT1[Lambda_psi](omega_p), m=1 (2 pi conventions)")
for R in [1.0,2.0]:
    psi=lambda y,R=R: bump(y,R*R)
    for m in [0.3,1.0]:
        for k in [0.0,0.3,1.0,2.0]:
            om=math.sqrt(k*k+m*m)
            kk=k if k>0 else 1e-12
            a=lhs3d(kk,psi,R); b=rhs1d(om,psi,m,R)
            print(f"R={R} m={m} k={k}: FT3={a:.8e} FT1={b:.8e} rel={abs(a-b)/max(abs(a),1e-30):.2e}")
print("Control: wrong kernel J0-type sign, I0 replaced by constant 1 (massless kernel)")
R=1.0; m=1.0; psi=lambda y: bump(y,R*R)
for k in [0.3,1.0]:
    om=math.sqrt(k*k+m*m)
    taus=np.linspace(-R,R,4001)
    def L0(t):
        if t*t>=R*R: return 0.0
        y=np.linspace(t*t,R*R,4001); return math.pi*trap(psi(y),y)
    L=np.array([L0(t) for t in taus])
    print(f"k={k}: FT3={lhs3d(k,psi,R):.6e}  massless-kernel FT1={trap(L*np.cos(2*math.pi*om*taus),taus):.6e}")
