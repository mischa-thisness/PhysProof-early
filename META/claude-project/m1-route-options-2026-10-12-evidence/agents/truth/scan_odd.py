from lead import *
import sys
Nmax=int(sys.argv[1]); ns=int(sys.argv[2])
res=[]
for I in range(1,Nmax+1):
    for J in range(I,Nmax+1):
        r=leading(I,J,ns)
        if r is None: continue
        k,t,e,info=r
        flag = "NEG" if t+5*e<0 else ("POS" if t-5*e>0 else "UNRESOLVED")
        exact = all(x[2]==0 for x in info)
        print("I=%2d J=%2d n=%2d c=%.6g +- %.2g  %s exact=%s rem=%s"%(I,J,k,t,e,flag,exact,[(x[0],x[1],x[2],x[3]) for x in info]),flush=True)
