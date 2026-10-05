#!/usr/bin/env python3
import subprocess,re
REPO='/home/mischa/projects/PhysProof'; WT='/home/mischa/projects/.physproof-merge-s913'
NAME='mathlib_debt_spectralMeasure_vanishes_off_spectrum'
def grep_decl(ref):
    out=subprocess.run(['git','-C',REPO,'grep','-n','-E',r'^(axiom|theorem|lemma) +'+NAME+r'\b',ref,'--','PhysProof'],capture_output=True,text=True).stdout.strip()
    return out
for ref in ['93871365e','32aa06acd^','32aa06acd','460a785f1^','460a785f1','39e63df19','fa82c1040']:
    print(ref,'->',grep_decl(ref))
def stmt(src):
    lines=src.split('\n')
    for i,l in enumerate(lines):
        m=re.match(r'^(axiom|theorem|lemma)\s+'+NAME+r'\b',l)
        if m:
            buf=[];j=i
            while j<len(lines):
                buf.append(lines[j])
                if m.group(1)!='axiom' and re.search(r':=\s*(by)?\s*$',lines[j]):break
                if m.group(1)=='axiom' and lines[j].strip()=='':break
                j+=1
            body=[];k=j+1
            while m.group(1)!='axiom' and k<len(lines) and lines[k].strip()!='':
                body.append(lines[k]);k+=1
            s=re.sub(r'^(axiom|theorem|lemma)\s+','',' '.join(' '.join(buf).split()));s=re.sub(r'\s*:=\s*(by)?\s*$','',s)
            return m.group(1),i+1,s,'\n'.join(body)
F='PhysProof/Targets/ItFromBitBridge.lean'
res={}
for ref in ['93871365e','32aa06acd','460a785f1','39e63df19','fa82c1040','WT']:
    src=open(WT+'/'+F,encoding='utf-8').read() if ref=='WT' else subprocess.check_output(['git','-C',REPO,'show',f'{ref}:{F}']).decode()
    res[ref]=stmt(src)
    print('---',ref,res[ref][0],'line',res[ref][1]);print('   stmt:',res[ref][2][:400]);print('   body:',repr(res[ref][3][:500]))
b=res['93871365e'][2]
for k,v in res.items(): print(k,'stmt==BASE:',v[2]==b)
print('WT body == 460a785f1 body:',res['WT'][3]==res['460a785f1'][3],'| WT body == fa82c1040 body:',res['WT'][3]==res['fa82c1040'][3],'| WT body == 32aa06acd body:',res['WT'][3]==res['32aa06acd'][3])
