import re,html,json,sys
S=sys.argv[1]; D=sys.argv[2]
def words(t):
    t=re.sub(r"\\[a-zA-Z]+","",t)
    return re.findall(r"[a-z]{2,}",t.lower())
def page(tag):
    s=open(f"{D}/col/{tag}.html",encoding="utf-8").read()
    s=re.sub(r"<script.*?</script>|<style.*?</style>","",s,flags=re.S)
    tx=html.unescape(re.sub(r"\s+"," ",re.sub(r"<[^>]+>"," ",s)))
    a=tx.find("statistics"); b=tx.find("Comments (")
    return tx[a:b if b>0 else None]
def cover(q,p,n=5):
    pw=words(p); grams=set(tuple(pw[i:i+n]) for i in range(len(pw)-n+1))
    qw=words(q); hit=[False]*len(qw)
    for i in range(len(qw)-n+1):
        if tuple(qw[i:i+n]) in grams:
            for k in range(i,i+n): hit[k]=True
    # longest common contiguous run
    best=0
    pset=" "+" ".join(pw)+" "
    for i in range(len(qw)):
        for j in range(i+best+1,len(qw)+1):
            if " "+" ".join(qw[i:j])+" " in pset: best=j-i
            else: break
    return len(qw),sum(hit),best
d=json.load(open(S))
for c in d["sample"]:
    n,h,b=cover(c["quote"],page(c["tag"]))
    print(f'{c["tag"]} {c["file"]}:{c["line"]} words={n} in_5gram_match={h} ({(100*h/n if n else 0):.0f}%) longest_run={b}')
for t,q in [("000G",sys.argv[3]),("0753",sys.argv[4])]:
    n,h,b=cover(q,page(t)); print(f"{t} docstring words={n} in_5gram_match={h} ({100*h/n:.0f}%) longest_run={b}")
