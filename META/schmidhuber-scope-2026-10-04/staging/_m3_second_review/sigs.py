import re,sys
def sigs(path):
    txt=open(path).read()
    out={}
    for m in re.finditer(r'^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(theorem|lemma|def)\s+(\S+)(.*?)(?=:=|\swhere\b)', txt, re.S|re.M):
        out[m.group(2)]=' '.join((m.group(1)+' '+m.group(3)).split())
    return out
a=sigs(sys.argv[1]); b=sigs(sys.argv[2])
print("decls A",len(a),"B",len(b))
for k in sorted(set(a)|set(b)):
    if a.get(k)!=b.get(k): print("DIFF",k,"\n A:",a.get(k),"\n B:",b.get(k))
print("kinds B:", {k:list(b.values()).count(k) for k in []})
import collections
print(collections.Counter(v.split()[0] for v in b.values()))
