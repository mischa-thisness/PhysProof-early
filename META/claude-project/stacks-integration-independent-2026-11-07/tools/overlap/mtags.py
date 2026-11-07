import os, re, sys, json
M = sys.argv[1]
attr_re = re.compile(r'stacks\s+([0-9A-Z]{4})')
decl_re = re.compile(r'^\s*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|nonrec|partial|unsafe|public|meta)\s+)*(theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque)\b\s*([^\s:({\[]*)')
ns_re = re.compile(r'^\s*namespace\s+(\S+)')
end_re = re.compile(r'^\s*end\s+(\S+)')
rows=[]
for dp, dn, fn in os.walk(os.path.join(M,'Mathlib')):
    for f in fn:
        if not f.endswith('.lean'): continue
        p=os.path.join(dp,f); rel=os.path.relpath(p,M)
        lines=open(p,encoding='utf-8').read().split('\n')
        ns=[]
        i=0
        while i<len(lines):
            L=lines[i]
            m=ns_re.match(L)
            if m: ns.append(m.group(1))
            m=end_re.match(L)
            if m and ns and ns[-1]==m.group(1): ns.pop()
            if '@[' in L and re.search(r'\bstacks\s+[0-9A-Z]{4}',L):
                blk=L;j=i
                while blk.count('[')>blk.count(']') and j+1<len(lines):
                    j+=1;blk+=' '+lines[j]
                tags=attr_re.findall(blk)
                rest=blk.split(']',1)[1] if ']' in blk else ''
                dm=decl_re.match(rest) if rest.strip() else None
                k=j
                while dm is None and k+1<len(lines) and k-j<12:
                    k+=1; dm=decl_re.match(lines[k])
                name=dm.group(2) if dm else '?'
                full='.'.join(ns+[name]) if name and not name.startswith('_root_') else name
                for t in tags:
                    rows.append(dict(tag=t,decl=name,full=full,file=rel,line=i+1))
            i+=1
json.dump(rows,open(sys.argv[2],'w'))
print(len(rows), 'rows', len({r['tag'] for r in rows}), 'tags', len({r['full'] for r in rows}),'decls')
