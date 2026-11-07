import json, numpy as np
from dc_core import *
from search import build
res = json.load(open('search_results.json'))
print("name | ratio_search | d2_alt200 | d2_grid | Q+^2 | Q-^2 | ratio_robust | K_robust | f(K_robust)")
for name, cfg, r in res:
    p = (r['theta'], r['mu'], r['tau'], r['g'], r['phi'])
    c1,R1,w1,c2,R2,w2,rho,X,C0 = build(*p)
    a2,_,_ = d2_alternating(c1,R1,w1,c2,R2,w2,starts=128,iters=2000,rng=np.random.default_rng(3))
    g2 = d2_grid(c1,R1,w1,c2,R2,w2,n=300,zoom=8)
    Qp,Qm = tips(c1,R1,w1,c2,R2,w2)
    qp,qm = ip(Qp,Qp),ip(Qm,Qm)
    d2 = min(a2,g2,qp,qm)
    e = collar_exact(c1,R1,w1,c2,R2,w2)
    rr = e['r']/np.sqrt(d2); K=e['rho']/np.sqrt(d2)
    flag = '' if rr>=f_K(K)*(1-1e-9) else 'VIOL'
    print(f"{name:32s} {r['ratio']:.5f} {float(a2):.6g} {float(g2):.6g} {float(qp):.6g} {float(qm):.6g} {float(rr):.6f} {float(K):.4g} {float(f_K(K)):.6f} {flag}")
