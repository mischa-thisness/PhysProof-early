import sys
from lead import *
from fractions import Fraction
from glue import glue, mc_value
for (I,J) in eval(sys.argv[1]):
    l=rectangleLoop(x0,MU,NU,I,J); k,Ss=min_surfaces(I,J); tot=0; e2=0
    for S in Ss:
        words=[word(l)]+[plaq_ij(i,j) for (i,j) in sorted(S)]
        coef,rem=glue(Fraction(1,2),words)
        v,e=mc_value(coef,rem,nsamp=int(sys.argv[2]),seed=int(sys.argv[3]))
        tot+=v; e2+=e*e
    print(I,J,"n=",k,"c=",tot,"+-",e2**.5,"sigma=",tot/e2**.5 if e2>0 else None,flush=True)
