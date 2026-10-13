from lead import *
from fractions import Fraction
import glue as G
l=rectangleLoop(x0,MU,NU,5,5); k,Ss=min_surfaces(5,5); S=Ss[0]
words=[word(l)]+[plaq_ij(i,j) for (i,j) in sorted(S)]
def nm(e): (s,mu)=e; return ("h" if mu==0 else "v")+"%d%d"%(s[0],s[1])
def show(c,ws): return str(c)+" * "+" * ".join("tr("+" ".join(nm(e)+("" if s==1 else "'") for e,s in w)+")" for w in ws)
c,ws=G.normalize(Fraction(1,2),words); print("start:",show(c,ws))
step=0
while True:
    c,ws,done=G.glue_once(c,ws)
    if done or c==0: break
    step+=1; print("step",step,":",show(c,ws))
print("final:",show(c,ws))
