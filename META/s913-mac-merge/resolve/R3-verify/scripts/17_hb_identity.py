#!/usr/bin/env python3
import subprocess,re
REPO='/home/mischa/projects/PhysProof'
R1='/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/resolve/R1/heartbeats.merged.md'
def entries(text):
    parts=re.split(r'(?m)^(?=### Heartbeat \d+)',text)
    d={}
    for p in parts:
        m=re.match(r'### Heartbeat (\d+)',p)
        if m: d.setdefault(int(m.group(1)),[]).append(p)
    return d
mac=entries(subprocess.check_output(['git','-C',REPO,'show','39e63df19:heartbeats.md']).decode())
loc=entries(subprocess.check_output(['git','-C',REPO,'show','fa82c1040:heartbeats.md']).decode())
cod=entries(subprocess.check_output(['git','-C',REPO,'show','d9a7e1e9b:heartbeats.md']).decode())
mer=entries(open(R1,encoding='utf-8').read())
print('duplicates in merged:',[k for k,v in mer.items() if len(v)>1])
print('merged max:',max(mer),'count 668..685 present:',[n for n in range(668,686) if n in mer])
for n in range(672,680):
    print(n,'Mac entry byte-identical in merged:',mer[n][0].rstrip('\n')==mac[n][0].rstrip('\n'))
def strip_prov(e,newn,oldn):
    lines=e.split('\n')
    out=[l for l in lines if not l.startswith('> **Provenance (merged s917')]
    t='\n'.join(out).replace(f'### Heartbeat {newn}',f'### Heartbeat {oldn}',1)
    return re.sub(r'\n{3,}','\n\n',t).strip()
for old,new,src in [(672,680,loc),(673,681,loc),(674,682,cod),(675,683,cod),(676,684,cod),(677,685,cod)]:
    a=strip_prov(mer[new][0],new,old); b=re.sub(r'\n{3,}','\n\n',src[old][0]).strip()
    print(f'{old}->{new}: body identical modulo heading+provenance line: {a==b}; provenance lines: {mer[new][0].count("> **Provenance (merged s917")}')
    if a!=b:
        import difflib
        for l in list(difflib.unified_diff(b.split('\n'),a.split('\n'),lineterm='',n=0))[:12]: print('    ',l[:200])
