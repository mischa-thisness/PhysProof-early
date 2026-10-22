from pathlib import Path
import json,subprocess,hashlib,re
meta=Path(__file__).resolve().parent;root=meta.parent.parent
base='cd9f673ae089ff001c0457acfecdafbd165461af'
source='PhysProof/Physics/QFT/FreeField/ScalarField.lean'
old=subprocess.check_output(['git','show',base+':'+source],cwd=root,text=True)
new=(root/source).read_text();rev=new
fixes=json.loads((meta/'finalization-edits.json').read_text())
draft=json.loads((meta/'draft-record.json').read_text())
for edit in reversed(fixes):
 assert edit['new'] and rev.count(edit['new'])==1,('final correction',edit['reason'],rev.count(edit['new']))
 rev=rev.replace(edit['new'],edit['old'])
assert hashlib.sha256(rev.encode()).hexdigest()==draft['candidate_source_sha256']
for edit in reversed(draft['edits']):
 assert rev.count(edit['new'])==1,('draft reversal',edit['reason'],rev.count(edit['new']))
 rev=rev.replace(edit['new'],edit['old'])
assert rev==old,'whole-file recovery failed'
names=['freeScalarField_poincareRep_axiom','freeScalarField_vacuum_invariant_axiom','freeScalarField_covariance_axiom']
def sig(s,name):
 match=re.search(r'^private (?:noncomputable )?(?:axiom|def|theorem) '+name+r'\b',s,re.M)
 tail=s[match.end():]
 block=tail.split('\n\n',1)[0]
 code='\n'.join(line.split('--',1)[0] for line in block.splitlines())
 return code.split(':=',1)[0].strip()
signatures={name:{'old':sig(old,name),'new':sig(new,name)} for name in names}
for name,pair in signatures.items(): assert pair['old']==pair['new'],name
axioms=lambda s:re.findall(r'^private axiom (\w+)',s,re.M)
before=axioms(old);after=axioms(new)
assert set(before)-set(after)==set(names) and not(set(after)-set(before))
# Keep the entire constructor literal, including its historical comments, intact.
start=old.index('noncomputable def freeScalarField (')
end=old.index('\n/-- There exists a nonzero complex Schwartz function',start)
constructor=old[start:end].rstrip()
assert constructor in new,'constructor not preserved byte-for-byte'
report={'base':base,'source':source,'baseline_sha256':hashlib.sha256(old.encode()).hexdigest(),'source_sha256':hashlib.sha256(new.encode()).hexdigest(),'whole_file_reversal_exact':True,'draft_reconstructed_exact':True,'constructor_bytes_unchanged':True,'original_signatures_exact':signatures,'before_axioms':before,'after_axioms':after,'removed_axioms':sorted(set(before)-set(after)),'added_axioms':[],'current_count':len(after),'note':'Exact reversal restores every other original source byte; the only authored proof replacements are the three named declarations. New helper/control/guard additions and current-status prose are explicitly enumerated in draft-record.json and finalization-edits.json.'}
(meta/'source-preservation.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({k:v for k,v in report.items() if k!='original_signatures_exact'},indent=2))
