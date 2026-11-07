import numpy as np
rng=np.random.default_rng(2)
def rp(s,zz):  # s+sqrt(s^2+zz), stable
    q=np.sqrt(s*s+zz)
    return np.where(s>=0,s+q,zz/(q-s))
for L in [0.5,1,2,3,5]:
    n=2000000
    chi=rng.uniform(-L-6,L+6,n); br=rng.exponential(1.0,n); rho=np.cosh(br)
    # z+-.e via the exact light-cone formula (no large cancellations)
    sp=0.5*rho*(np.exp(chi-L)-np.exp(-chi+L)); sm=0.5*rho*(np.exp(chi+L)-np.exp(-chi-L))
    r2=np.minimum(rp(sp,1.0),rp(sm,1.0)); r1=np.minimum(rp(-sp,1.0),rp(-sm,1.0))
    v=np.sqrt(r1*r2); i=v.argmax()
    print(f"L={L}: sup sqrt(r1 r2)={v[i]:.6f} at chi={chi[i]:.3f},rho={rho[i]:.3f}; e^-L={np.exp(-L):.6f}; violations of bound: {(v>np.exp(-L)*(1+1e-9)).sum()}")
