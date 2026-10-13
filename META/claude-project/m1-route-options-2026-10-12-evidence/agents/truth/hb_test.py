import time, numpy as np
from heatbath import *
for beta in (0.5, 2.3):
    rng=np.random.default_rng(1); U=np.zeros((4,)*4+(4,4)); U[...,0]=1
    t=time.time()
    for _ in range(50): sweep(U,beta,rng)
    t1=time.time()
    ws=[]
    for _ in range(100):
        sweep(U,beta,rng); ws.append(wilson(U,[(1,1),(5,5)]))
    t2=time.time()
    print(beta,"sweep s",(t1-t)/50,"sweep+meas s",(t2-t1)/100,"W11",np.mean([w[(1,1)] for w in ws]),"W55",np.mean([w[(5,5)] for w in ws]))
