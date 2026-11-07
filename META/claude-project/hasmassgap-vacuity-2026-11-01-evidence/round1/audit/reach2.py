import re,os,sys
root='/home/mischa/projects/PhysProof'
mods={}
for d,ds,fs in os.walk(os.path.join(root,'PhysProof')):
    for f in fs:
        if f.endswith('.lean'):
            p=os.path.join(d,f)
            m=os.path.relpath(p,root)[:-5].replace('/','.')
            mods[m]=p
mods['PhysProof']=os.path.join(root,'PhysProof.lean')
def header_imports(p):
    t=open(p,encoding='utf-8',errors='replace').read()
    # strip block comments (nested) and line comments
    out=[];i=0;depth=0
    while i<len(t):
        if t.startswith('/-',i): depth+=1;i+=2;continue
        if t.startswith('-/',i) and depth>0: depth-=1;i+=2;continue
        if depth==0: out.append(t[i])
        i+=1
    t=''.join(out)
    t=re.sub(r'--.*','',t)
    res=[]
    for line in t.splitlines():
        s=line.strip()
        if not s: continue
        m=re.match(r'^(?:public\s+)?(?:meta\s+)?import\s+(?:all\s+)?(\S+)',s)
        if m: res.append(m.group(1)); continue
        if s=='module' or s.startswith('prelude'): continue
        break
    return res
seen=set();stack=['PhysProof']
missing=set()
while stack:
    m=stack.pop()
    if m in seen: continue
    seen.add(m)
    for i in header_imports(mods[m]):
        if i.startswith('PhysProof'):
            if i in mods: stack.append(i)
            else: missing.add((m,i))
absent=sorted(set(mods)-seen)
print('total',len(mods),'reachable(headers only)',len(seen),'absent',len(absent),'missing-target',missing)
for a in absent: print(' ',a)
rootimps=header_imports(mods['PhysProof'])
print('root direct imports',len(rootimps))
