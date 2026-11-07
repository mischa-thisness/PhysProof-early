#!/usr/bin/env python3
"""Replay Write/Edit tool calls and Bash heredocs from workflow agent transcripts to rebuild wiped scratch files."""
import json,os,re,sys
J=sys.argv[1]; OUT=sys.argv[2]
SCR='/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-vibrant-davinci-ea2aae/8805b005-1074-428a-ad22-7986b99aa2da/scratchpad/'
labels={}
for l in open(os.path.join(J,'journal.jsonl')):
    d=json.loads(l)
    if d['type']=='started': labels[d['agentId']]=d['label']
heredoc=re.compile(r"cat\s*>\s*(\"?)([^\s\"<>]+)\1\s*<<\s*'?\"?(\w+)'?\"?\n(.*?)\n\3(?:\n|$)",re.S)
summary={}
for aid,label in labels.items():
    p=os.path.join(J,f'agent-{aid}.jsonl')
    if not os.path.exists(p): continue
    files={}; env={}
    for line in open(p):
        try: d=json.loads(line)
        except: continue
        m=d.get('message') or {}
        c=m.get('content')
        if not isinstance(c,list): continue
        for b in c:
            if not isinstance(b,dict) or b.get('type')!='tool_use': continue
            n=b.get('name'); i=b.get('input') or {}
            if n=='Write':
                files[i.get('file_path')]=i.get('content','')
            elif n=='Edit':
                fp=i.get('file_path')
                if fp in files:
                    s=files[fp]; a=i.get('old_string',''); bb=i.get('new_string','')
                    files[fp]= s.replace(a,bb) if i.get('replace_all') else s.replace(a,bb,1)
            elif n=='Bash':
                cmd=i.get('command','')
                for ass in re.finditer(r'^(?:export\s+)?(\w+)=(\S+)\s*$',cmd,re.M):
                    env[ass.group(1)]=ass.group(2).strip('"\'')
                for h in heredoc.finditer(cmd):
                    path=h.group(2)
                    path=re.sub(r'\$\{?(\w+)\}?',lambda m:env.get(m.group(1),m.group(0)),path)
                    files[path]=h.group(4)+'\n'
    n=0
    for fp,content in files.items():
        if not fp: continue
        rel = fp[len(SCR):] if fp.startswith(SCR) else ('_abs/'+fp.strip('/') if fp.startswith('/') else '_rel/'+fp)
        dest=os.path.join(OUT,label.replace(':','_'),rel)
        os.makedirs(os.path.dirname(dest),exist_ok=True)
        try:
            open(dest,'w').write(content); n+=1
        except Exception as e: print('skip',dest,e)
    summary[label]=n
print(json.dumps(summary,indent=0))
