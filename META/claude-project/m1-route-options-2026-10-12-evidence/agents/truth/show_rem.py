from lead import *
from fractions import Fraction
import sys
for (I,J) in eval(sys.argv[1]):
    l=rectangleLoop(x0,MU,NU,I,J); k,Ss=min_surfaces(I,J)
    for S in Ss:
        words=[word(l)]+[plaq_ij(i,j) for (i,j) in sorted(S)]
        coef,rem=glue(Fraction(1,2),words)
        names={}
        def nm(e):
            if e not in names: names[e]="ABCDEFGHIJKLMNOPQRSTUVWXYZ"[len(names)]
            return names[e]
        print((I,J),"S=",sorted(S),"coef",coef)
        for w in rem: print("   tr(", " ".join(nm(e)+("" if s==1 else "^-1") for e,s in w),")")
        print("   links:",{v:k for k,v in names.items()})
