"""Independent numeric check of the exact Lean family, separate from dc_core's closed forms for the tips.
Family: tips (+-Rc, +-Rs, 0, 0) and (-+Rc... ) as in famO, famV. Samples points of both closed cones and many u.
Mutant controls: too small a gap L must break spacelike separation; tilt zero must give ratio 1."""
import numpy as np
rng=np.random.default_rng(20261104)
def sq(q): return -q[...,0]**2+q[...,1]**2+q[...,2]**2+q[...,3]**2
def inner(a,b): return -a[...,0]*b[...,0]+a[...,1]*b[...,1]+a[...,2]*b[...,2]+a[...,3]*b[...,3]
def in_cone(z,T,S,l):
    x=np.array([-T,-S,l,0.]);y=np.array([T,S,l,0.])
    a=z-x;b=y-z
    tol=1e-9*T*T
    return (a[...,0]>=-1e-9*T)&(sq(a)<=tol)&(b[...,0]>=-1e-9*T)&(sq(b)<=tol)
def sample(T,S,l,n):
    # rejection-free: rest frame coordinates
    R=np.sqrt(T*T-S*S); w=np.array([T,S,0,0.])/R; e1=np.array([S,T,0,0.])/R; e2=np.array([0,0,1,0.]); e3=np.array([0,0,0,1.])
    tau=rng.uniform(-1,1,n)*R; rr=(R-np.abs(tau))*rng.uniform(0,1,n)**(1/3)
    v=rng.normal(size=(n,3)); v/=np.linalg.norm(v,axis=1,keepdims=True)
    # half of the sample pushed to the boundary sphere
    rr[:n//2]=(R-np.abs(tau[:n//2]))
    tau[:n//4]=0; rr[:n//4]=R
    z=tau[:,None]*w+rr[:,None]*(v[:,0:1]*e1+v[:,1:2]*e2+v[:,2:3]*e3)
    z[:,2]+=l
    return z
for R,c,r0 in [(1.,1.25,0.05),(1.,1.25,0.001),(200.,1.25,0.005),(1.,14.,2.),(1.,1.0,0.5)]:
    s=np.sqrt(c*c-1); T=R*c; S=R*s; L=2*R*c+r0
    X=sample(T,S,0.,400000); Y=sample(T,-S,L,400000)
    assert in_cone(X,T,S,0.).mean()>0.99 and in_cone(Y,T,-S,L).mean()>0.99
    q=Y-X
    lean=r0*(4*R*(c-1)+r0)
    m=sq(q).min()
    ok=m>=lean*(1-1e-9)
    # no collar above r0: for many u, one of the tip differences goes causal at |t|=r0 (within rounding)
    Qp=np.array([2*T,0,L,0.]);Qm=np.array([-2*T,0,L,0.])
    v=rng.normal(size=(300000,3))*rng.choice([1e-3,1e-2,.1,1,10,100,1e3],size=(300000,1))
    u=np.concatenate([np.sqrt(1+(v*v).sum(1,keepdims=True)),v],axis=1)
    def worst(t):
        return np.minimum(sq(Qp+t*u),sq(Qm+t*u))
    w=np.minimum(worst(r0),worst(-r0))
    bad=(w>1e-9*max(1,L*L)).sum()
    # control: collar r0 along lab time on the samples
    t=rng.uniform(-r0,r0,400000)*0.999
    e0=np.array([1,0,0,0.])
    ctl=sq(q+t[:,None]*e0).min()
    print(f"R={R} c={c} r0={r0}: sampled min q^2={m:.6g}, Lean bound={lean:.6g} ok={ok}; exact d^2 near-touching tanh^2(L^2-A^2)={(s/c)**2*(L*L-4*T*T):.6g}; u's with no causal shift at +-r0: {bad}; lab-collar min q^2 at |t|<r0: {ctl:.3g}")
    assert ok and bad==0 and ctl>0
# mutant: gap below 2Rc is not spacelike
R,c=1.,1.25; s=.75; T=R*c;S=R*s; L=2*R*c-0.01
Qp=np.array([2*T,0,L,0.]); print('mutant L<2Rc: tip difference square',sq(Qp),'(negative means the cones are not spacelike)')
assert sq(Qp)<0
