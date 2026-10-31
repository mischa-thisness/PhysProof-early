#!/usr/bin/env python3
"""Reproduce the final selected-source lexical preservation census."""
from pathlib import Path
import hashlib, json, re, subprocess
meta=Path(__file__).resolve().parent
root=meta.parents[1]
source=(meta/'validate.py').read_text()
ns={'__file__':str(meta/'validate.py')}
exec(source[:source.index('before =')],ns)
receipt=json.loads((meta/'build-receipt.json').read_text())
base='d51a094084613af61f0ade24dea61fe793e8312c'
audit={}
for p in receipt['inputs_after']:
    if not p.endswith('.lean'): continue
    old=subprocess.check_output(['git','show',base+':'+p],cwd=root,text=True)
    new=(root/p).read_text()
    a,b=ns['uncomment'](old),ns['uncomment'](new)
    def rows(s,pat): return re.findall(pat,s,re.M)
    guards=r'^\s*assert_[A-Za-z0-9_]+\b[^\n]*'
    options=r'^\s*set_option\b[^\n]*'
    row={'sha256':hashlib.sha256(new.encode()).hexdigest(),
         'header_count':len(ns['headers'](old)),
         'headers_textually_preserved':ns['headers'](old)==ns['headers'](new),
         'guard_count':len(rows(a,guards)),
         'guards_preserved':rows(a,guards)==rows(b,guards),
         'options_preserved':rows(a,options)==rows(b,options),
         'trust_tokens':{t:[len(re.findall(r'\b'+t+r'\b',a)),len(re.findall(r'\b'+t+r'\b',b))] for t in ['sorry','admit','axiom','native_decide','unsafe']}}
    assert row['headers_textually_preserved'] and row['guards_preserved'] and row['options_preserved'] and all(v[0]==v[1]for v in row['trust_tokens'].values()),(p,row)
    audit[p]=row
out={'base':base,'scope':'Lexical preservation check of the15 selected source modules; proof/data review remains in per-checkpoint reports and independent receipts. Not a whole-project proof certificate.','files':audit,'totals':{'files':len(audit),'headers':sum(x['header_count']for x in audit.values()),'guards':sum(x['guard_count']for x in audit.values())}}
(meta/'canonical15-preservation.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps(out['totals']))
