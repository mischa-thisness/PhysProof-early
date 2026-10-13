import numpy as np
from fractions import Fraction
from lattice import *
from lead import *
from glue import mc_value
# brute force: no gluing, all links MC
for (I,J,ns) in [(5,1,4_000_000),(9,1,4_000_000),(3,3,16_000_000),(5,5,16_000_000)]:
    l=rectangleLoop(x0,MU,NU,I,J); k,Ss=min_surfaces(I,J)
    for S in Ss:
        words=[word(l)]+[plaq_ij(i,j) for (i,j) in sorted(S)]
        v,e=mc_value(Fraction(1,2),words,nsamp=ns,seed=7)
        print(I,J,"|S|=",len(S),"brute MC",v,"+-",e,flush=True)
