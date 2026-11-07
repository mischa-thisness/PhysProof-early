import json,os,sys,collections,re
lib,R=sys.argv[1],sys.argv[2]
E=json.load(open(lib))["entities"]
rows=[(t,x["name"],x["module"]) for t,e in E.items() for x in e["declarations"] if x["module"].split(".")[0] in ("StacksCore","StacksFrontier")]
c=collections.Counter(); cache={}
tagmiss=collections.Counter()
for t,n,m in rows:
    p=os.path.join(R,m.replace(".","/")+".lean")
    if p not in cache:
        cache[p]=open(p,encoding="utf-8").read() if os.path.exists(p) else None
    s=cache[p]
    if s is None: c["module_file_missing"]+=1; continue
    short=n.split(".")[-1]
    c["file_ok"]+=1
    if short not in s: c["short_name_absent"]+=1
    if t not in s: tagmiss[t]+=1; c["tag_string_absent_in_file"]+=1
print("rows",len(rows)); print(dict(c))
