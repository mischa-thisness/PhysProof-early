import numpy as np, vrods as V
h=0.5
Rpp,Rff,_=V.gram_tables(h)
for i in [6,12,20]:
    r=i*h; print(f"norm control: offset {r}: Rpp/(h^4 W)={Rpp[i,0]/(h**4*np.exp(-r)/(4*np.pi*r)):.4f}")
print("Rpp sym check",abs(Rpp[3,1]-Rpp[1,3]),"Rpp[0,0]",Rpp[0,0],"Rff[0,0]",Rff[0,0])
# sensitivity: d->small must push c up (instrument responds); rigorous bound e^{-d} at v=0
for d in [0.1,0.5,1.0,2.0]:
    o=V.assemble(d,0.0,0.25,6.0,3.0); a=V.analyse(o)
    print(f"v=0 d={d}: c={a['c']:.4f} e^-d={np.exp(-d):.4f} cK={a['cK']:.4f} ok(c<=e^-d)={a['c']<=np.exp(-d)} ok(cK<=e^-d)={a['cK']<=np.exp(-d)}")
# mutation: flip the sign of the mixed kernel block; reflection positivity must fail when v>0
o=V.assemble(3.0,0.5,0.5,6.0,3.0); N=o['N']
ev0=np.linalg.eigvalsh((o['C']+o['C'].T)/2)
C2=o['C'].copy(); C2[N:,:N]*=-1; C2[:N,N:]*=-1
ev1=np.linalg.eigvalsh((C2+C2.T)/2)
print(f"mutant: true form min/max eig {ev0.min():.3e}/{ev0.max():.3e}; sign-flipped mixed block min/max {ev1.min():.3e}/{ev1.max():.3e}")
