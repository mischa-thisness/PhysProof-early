import numpy as np, vrods as V
for d,Sig,Xi in [(3.0,3.0,2.0)]:
  for h in [0.5,0.25,0.125]:
    row=[]
    for v in [0.0,0.3,0.6,0.9]:
        o=V.assemble(d,v,h,Sig,Xi); a=V.analyse(o)
        row.append(f"v={v}: c/e^-d={a['c']/np.exp(-d):.4f} cK/e^-d={a['cK']/np.exp(-d):.4f} rmin={o['rmin']:.3f}")
    print(f"d={d} h={h} N={o['N']} | "+" | ".join(row),flush=True)
# discriminating mutant on Kff at v>0
o=V.assemble(3.0,0.6,0.25,3.0,2.0); e0=np.linalg.eigvalsh((o['C']+o['C'].T)/2)
V.MUT=-1.0
o=V.assemble(3.0,0.6,0.25,3.0,2.0); e1=np.linalg.eigvalsh((o['C']+o['C'].T)/2)
V.MUT=1.0
print(f"mutant Kff: true min/max {e0.min():.3e}/{e0.max():.3e}; mutant min/max {e1.min():.3e}/{e1.max():.3e}")
