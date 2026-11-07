"""Differential evolution with the robust objective, as an independent optimiser."""
import numpy as np, multiprocessing as mp, time
from dc_core import *
from search import rand_z
from search2 import obj
def de(args):
    name,cfg,seed = args
    rng = np.random.default_rng(seed)
    f = lambda z: obj(z, seed=seed, **cfg)
    pop=20; gens=25
    P=[]
    for _ in range(pop):
        z=rand_z(rng); z[0]=rng.uniform(np.log(0.01),np.log(18.)); P.append(z)
    F=[f(z)[0] for z in P]
    for g in range(gens):
        for i in range(pop):
            a,b,c=rng.choice(pop,3,replace=False)
            v=P[a]+0.7*(P[b]-P[c])
            cr=rng.uniform(size=len(v))<0.8
            u=np.where(cr,v,P[i])
            fu=f(u)[0]
            if fu<F[i]: P[i],F[i]=u,fu
    i=int(np.argmin(F))
    return name,cfg,F[i],f(P[i])[1]
if __name__=='__main__':
    jobs=[]
    for s in range(3):
        jobs.append(('unconstrained',{},900+s))
        for K in [0.1,1,10]: jobs.append((f'rho/d<={K}',dict(K_max=K),900+s))
        jobs.append(('Rmax/d<=1',dict(Rd_max=1),900+s))
    with mp.Pool(10) as pool:
        out=pool.map(de,jobs)
    for name,cfg,v,r in sorted(out,key=lambda o:(o[0],o[2])):
        if r is None: print(name,'none'); continue
        fk=float(f_K(LD(cfg['K_max']))) if 'K_max' in cfg else None
        print(f"{name:16s} ratio {r['ratio']:.6f} f(Kmax)={fk} K={r['K']:.4g} f(K)={float(f_K(LD(r['K']))):.6f} Rd={r['Rd']:.3g} theta={r['theta']:.3g} mu={r['mu']:.2f} g={r['g']:.3g} phi={r['phi']%np.pi:.3f}",flush=True)
