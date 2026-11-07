import os,re,sys,json,random
R=sys.argv[1]; out=sys.argv[2]
cands=[]
for root,dirs,files in os.walk(R):
    if ".git" in root: continue
    for f in files:
        if not f.endswith(".lean"): continue
        p=os.path.join(root,f)
        L=open(p,encoding="utf-8").read().split("\n")
        i=0
        while i<len(L):
            if re.match(r"\s*> ",L[i]) and (i==0 or not re.match(r"\s*>",L[i-1])):
                j=i; q=[]
                while j<len(L) and re.match(r"\s*>",L[j]):
                    q.append(re.sub(r"^\s*> ?","",L[j])); j+=1
                ctx=" ".join(L[max(0,i-3):i])
                tags=re.findall(r"Tag ([0-9A-Z]{4})",ctx)
                if tags:
                    cands.append({"file":os.path.relpath(p,R),"line":i+1,"tag":tags[-1],"quote":" ".join(q)})
                i=j
            else: i+=1
print("blockquotes preceded by a Tag reference within 3 lines:",len(cands))
print("distinct tags:",len(set(c["tag"] for c in cands)))
random.seed(0)
s=random.sample(cands,10)
json.dump({"n":len(cands),"sample":s},open(out,"w"),indent=1)
for c in s: print(c["tag"],c["file"],c["line"],c["quote"][:100])
