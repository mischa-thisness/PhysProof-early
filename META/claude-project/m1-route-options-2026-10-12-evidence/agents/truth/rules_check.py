import numpy as np
from lattice import qmul,qconj,haar
rng=np.random.default_rng(3); n=4_000_000
V=haar(rng,()); W=haar(rng,())
U=haar(rng,(n,))
tr=lambda q:2*q[...,0]
Vb=np.broadcast_to(V,(n,4)); Wb=np.broadcast_to(W,(n,4))
# tr(U V U W) vs -1/2 tr(V W^-1)
a=tr(qmul(qmul(qmul(U,Vb),U),Wb)); print("UVUW",a.mean(),"+-",a.std()/n**.5," rule",-0.5*tr(qmul(V,qconj(W))))
# tr(U V U^-1 W) vs 1/2 trV trW
a=tr(qmul(qmul(qmul(U,Vb),qconj(U)),Wb)); print("UVU^-1W",a.mean(),"+-",a.std()/n**.5," rule",0.5*tr(V)*tr(W))
# tr(UV)tr(UW) vs 1/2 tr(V W^-1)
a=tr(qmul(U,Vb))*tr(qmul(U,Wb)); print("UV.UW",a.mean(),"+-",a.std()/n**.5," rule",0.5*tr(qmul(V,qconj(W))))
# tr(UV)tr(U^-1 W) vs 1/2 tr(VW)
a=tr(qmul(U,Vb))*tr(qmul(qconj(U),Wb)); print("UV.U^-1W",a.mean(),"+-",a.std()/n**.5," rule",0.5*tr(qmul(V,W)))
g=haar(rng,(n,)); g3=qmul(qmul(g,g),g); a=tr(g)*tr(g3); print("E tr g tr g^3",a.mean(),"+-",a.std()/n**.5)
