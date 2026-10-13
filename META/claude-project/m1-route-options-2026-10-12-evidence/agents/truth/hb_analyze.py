import numpy as np, glob, collections
res=collections.defaultdict(list)
for f in sorted(glob.glob("hb/*.npz")):
    z=np.load(f); res[float(z['beta'])].append(z)
for beta in sorted(res):
    zs=res[beta]; IJs=[tuple(x) for x in zs[0]['IJs']]
    line=["beta=%.2f nrun=%d"%(beta,len(zs))]
    for k,p in enumerate(IJs):
        allb=[]
        for z in zs:
            w=z['W'][k]; nb=50; b=w[:len(w)//nb*nb].reshape(nb,-1).mean(1); allb.append(b)
        b=np.concatenate(allb); m=b.mean(); e=b.std(ddof=1)/np.sqrt(len(b))
        line.append("W%s=%.6f+-%.6f(%s)"%(p,m,e,"NEG" if m+3*e<0 else ("POS" if m-3*e>0 else "?")))
    print("\n  ".join(line))
