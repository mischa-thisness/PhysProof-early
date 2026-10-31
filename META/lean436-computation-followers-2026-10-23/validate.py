#!/usr/bin/env python3
"""Record the exact local migration inputs and run the twelve-target wrapper check."""
import datetime, hashlib, json, os, pathlib, re, subprocess
root = pathlib.Path(__file__).resolve().parents[2]
meta = pathlib.Path(__file__).resolve().parent
base = json.loads((meta / 'baseline.json').read_text())
borrowed = json.loads((meta / 'borrowed-inputs.json').read_text())['sha256']
files = list(base['files'])
def sha(p):
    return hashlib.sha256((root / p).read_bytes()).hexdigest()
def uncomment(s):
    out, i, depth = [], 0, 0
    while i < len(s):
        if s.startswith('/-', i): depth += 1; i += 2
        elif depth and s.startswith('-/', i): depth -= 1; i += 2
        elif depth: out.append('\n' if s[i] == '\n' else ' '); i += 1
        elif s.startswith('--', i):
            j = s.find('\n', i); i = len(s) if j < 0 else j
        else: out.append(s[i]); i += 1
    return ''.join(out)
def headers(s):
    s = uncomment(s)
    starts = list(re.finditer(r'(?m)^(?:(?:private|protected|noncomputable|unsafe|partial)\s+)*(?:theorem|lemma|def|abbrev|instance|structure|class|inductive|opaque|axiom|example)\b', s))
    found = []
    for i, m in enumerate(starts):
        end = starts[i+1].start() if i+1 < len(starts) else len(s)
        h = re.split(r':=|\bwhere\b|\n\s*\|', s[m.start():end], maxsplit=1)[0]
        found.append(' '.join(h.split()))
    return found
before = {p:sha(p) for p in files + list(borrowed)}
assert all(before[p] == h for p,h in borrowed.items()), 'Borrowed inputs changed'
audit = {}
for p in files:
    old = subprocess.check_output(['git','show',base['base']+':'+p], cwd=root, text=True)
    new = (root/p).read_text()
    a,b = headers(old),headers(new)
    old_code,new_code = uncomment(old),uncomment(new)
    guards = lambda s: re.findall(r'(?m)^\s*assert_(?:pure_kernel|no_sorry|no_axioms)\b[^\n]*',s)
    options = lambda s: re.findall(r'(?m)^\s*set_option\b[^\n]*',s)
    admits = lambda s: len(re.findall(r'\bsorry\b',s))
    row={'declaration_headers':len(a),'headers_preserved':a==b,
         'guard_count':len(guards(old_code)),'guards_preserved':guards(old_code)==guards(new_code),
         'options_preserved':options(old_code)==options(new_code),
         'sorry_tokens_before':admits(old_code),'sorry_tokens_after':admits(new_code)}
    assert row['headers_preserved'] and row['guards_preserved'] and row['options_preserved'] and row['sorry_tokens_before']==row['sorry_tokens_after'], (p,row)
    audit[p]=row
(meta/'statement-audit.json').write_text(json.dumps(audit,indent=2)+'\n')
command=['taskset','-c','2,3','bash',str(root/'scripts/lake-build.sh')]+[p[:-5].replace('/','.') for p in files]
env=os.environ.copy();env.update(PHYSPROOF_AGENT='codex-trust-audit',PHYSPROOF_INVESTIGATION_ID=base['task'],LAKE_NO_EMIT='1',LAKE_QUIET='1',LEAN_NUM_THREADS='2',LAKE_BUILD_LOG=str(meta/'build04-final.log'))
start=datetime.datetime.now(datetime.timezone.utc).isoformat()
with (meta/'build04-console.log').open('w') as out:
    run=subprocess.run(command,cwd=root,env=env,stdout=out,stderr=subprocess.STDOUT)
after={p:sha(p) for p in before}
receipt={'base':base['base'],'command':command,'environment':{k:env[k] for k in ['PHYSPROOF_AGENT','PHYSPROOF_INVESTIGATION_ID','LAKE_NO_EMIT','LAKE_QUIET','LEAN_NUM_THREADS','LAKE_BUILD_LOG']},'started_at':start,'finished_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'exit_code':run.returncode,'inputs_before':before,'inputs_after':after,'inputs_stable':before==after,'wrapper_sha256':sha('scripts/lake-build.sh'),'borrowed_input_count':len(borrowed),'scope':'Incremental local build with private reused dependency artifacts; not a clean build or strict multi-kernel certificate.'}
(meta/'build-receipt.json').write_text(json.dumps(receipt,indent=2)+'\n')
print(json.dumps({'exit_code':run.returncode,'inputs_stable':before==after,'declarations':sum(x['declaration_headers'] for x in audit.values()),'guards':sum(x['guard_count'] for x in audit.values())}))
assert before==after
raise SystemExit(run.returncode)
