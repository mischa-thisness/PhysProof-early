"""Second pass with a robust objective: d^2 = min(alternating 64 starts/200 iters, tips, zoom grid on S1).
Reports only numbers from the robust objective. Rapidity allowed up to theta=18 (cosh ~ 3e7)."""
import numpy as np, json, time, sys, multiprocessing as mp
from dc_core import *
from search import build, to_params, nelder_mead, rand_z

def d2_robust(c1,R1,w1,c2,R2,w2,rng):
    a,_,_ = d2_alternating(c1,R1,w1,c2,R2,w2,starts=48,iters=150,rng=rng)
    g = d2_grid(c1,R1,w1,c2,R2,w2,n=60,zoom=5)
    Qp,Qm = tips(c1,R1,w1,c2,R2,w2)
    return min(a,g,ip(Qp,Qp),ip(Qm,Qm))

def evalz(p, rng):
    theta, mu, tau, g, phi = p
    c1,R1,w1,c2,R2,w2,rho,X,C0 = build(theta,mu,tau,g,phi)
    a = X+C0-rho; b = X-C0-rho
    r = np.sqrt(a*b)
    d2 = d2_robust(c1,R1,w1,c2,R2,w2,rng)
    if d2 <= 0: return None
    d = np.sqrt(d2)
    return dict(r=float(r),d=float(d),ratio=float(r/d),K=float(rho/d),Rd=float(max(R1,R2)/d),rho=float(rho),
                theta=float(theta),mu=float(mu),tau=float(tau),g=float(g),phi=float(phi))

def obj(z, K_max=None, Rd_max=None, th_max=None, mu_fix=None, th_fix=None, seed=1):
    p = list(to_params(z))
    if mu_fix is not None: p[1]=mu_fix
    if th_fix is not None: p[0]=th_fix
    if th_max is not None and p[0]>th_max: p[0]=th_max
    if not (1e-3<p[0]<18) or not (-7<p[1]<7) or not (1e-9<p[3]<1e4): return 10.0,None
    try:
        res = evalz(p, np.random.default_rng(seed))
    except Exception:
        return 10.0,None
    if res is None or not np.isfinite(res['ratio']): return 10.0,None
    val = res['ratio']
    if K_max is not None and res['K']>K_max: val += 2+res['K']/K_max
    if Rd_max is not None and res['Rd']>Rd_max: val += 2+res['Rd']/Rd_max
    return val,res

def job(args):
    seed,cfg = args
    rng = np.random.default_rng(seed)
    f = lambda z: obj(z, seed=seed+1, **cfg)
    bestz,bestv = None,1e9
    for _ in range(25):
        z = rand_z(rng); z[0] = rng.uniform(np.log(0.01),np.log(18.))
        v = f(z)[0]
        if v<bestv: bestz,bestv=z,v
    z,(v,res) = nelder_mead(f,bestz,iters=70)
    return v,res

if __name__=='__main__':
    pool = mp.Pool(10)
    cfgs=[('unconstrained',{})]
    for K in [0.01,0.1,0.5,1,2,5,10,100]: cfgs.append((f'rho/d<={K}',dict(K_max=K)))
    for Rd in [0.001,0.01,0.1,1,10]: cfgs.append((f'Rmax/d<={Rd}',dict(Rd_max=Rd)))
    for th in [0.1,1,3]:
        for Rd in [0.1,1,10]: cfgs.append((f'theta<={th},Rmax/d<={Rd}',dict(th_max=th,Rd_max=Rd)))
    for mu in [0,1,2,3,6]:
        for K in [1,10]: cfgs.append((f'R2/R1=1e{mu},rho/d<={K}',dict(mu_fix=mu,K_max=K)))
    for th in [0.5,2,8]:
        cfgs.append((f'theta={th},free',dict(th_fix=th)))
    t0=time.time(); results=[]
    for name,cfg in cfgs:
        out = pool.map(job,[(5000+s,cfg) for s in range(30)])
        out = [o for o in out if o[1] is not None and o[0]<5]
        out.sort(key=lambda o:o[0])
        if not out: print(name,'none',flush=True); continue
        v,r = out[0]
        fk = float(f_K(LD(cfg['K_max']))) if 'K_max' in cfg else None
        print(f"{name:30s} min ratio {r['ratio']:.6f} f(Kmax)={'-' if fk is None else f'{fk:.6f}'} K={r['K']:.4g} f(K)={float(f_K(LD(r['K']))):.6f} Rd={r['Rd']:.3g} theta={r['theta']:.3g} mu={r['mu']:.2f} tau={r['tau']:.2e} g={r['g']:.3g} phi={r['phi']%np.pi:.3f} [{time.time()-t0:.0f}s]",flush=True)
        results.append((name,cfg,r))
    json.dump(results,open('search2_results.json','w'),indent=1,default=float)
