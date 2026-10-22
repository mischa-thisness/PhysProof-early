from pathlib import Path
import subprocess,json,hashlib
root=Path(__file__).resolve().parents[2]
meta=root/'META/axiom-mass-shell-density-2026-10-21'
p=root/'PhysProof/Physics/QFT/FreeField/ScalarField.lean'
s=p.read_text(); original=s
old=subprocess.check_output(['git','show','e39bafa25b69441c5f3835f5a5b377bfb3d036f2:PhysProof/Physics/QFT/FreeField/ScalarField.lean'],cwd=root,text=True)
for imp in ['PhysProof.Physics.QFT.FreeField.FockCyclicity','PhysProof.Physics.QFT.FreeField.PoincareActionLaw','PhysProof.Analysis.UnboundedOperator.CyclicCovariance']:
 s=s.replace('import '+imp+'\n','',1)
a=s.index('/-! ### Representation laws forced');b=s.index('/-- **Redundant axiom retired (2026-10-18):** the identity',a)
newblock=s[a:b];s=s[:a]+s[b:]
a=s.index('/-- **Redundant axiom retired (2026-10-18):** the identity');b=s.index('/-- **Mathlib debt axiom:** locality / microcausality',a)
one=s[a:b];s=s[:a]+s[b:]
one=one.replace('The representation, covariance, vacuum-invariance and unitarity assumptions remain:', 'The representation, multiplication and unitarity assumptions remain:')
s=s.replace('/-- **Mathlib debt axiom:** Poincare-invariance',one+'/-- **Mathlib debt axiom:** Poincare-invariance',1)
dep=json.loads((meta/'continuation-dependencies.json').read_text())
s=s.replace('/-- **Mathlib debt axiom:** unitarity',dep['old_mul_declaration']+'/-- **Mathlib debt axiom:** unitarity',1)
s=s.replace('/-- `Memℓp` at exponent 2',dep['old_domain_declaration']+'/-- `Memℓp` at exponent 2',1)
a=s.index('/-! ### Density of real test-function mass-shell restrictions');b=s.index('/-- The Segal field operator as a plain function on Fock space:',a)
density=s[a:b];s=s[:a]+s[b:]
s=s.replace('open scoped ContDiff\n\nprivate def massShellControlBump','private def massShellControlBump',1)
s=s.replace('private def massShellControlBump',density+'private def massShellControlBump',1)
s=s.replace('segalFieldFn_smul` everywhere). The domain axiom introduced in s904 was\n    retired on 2026-10-21 using actual finite-cutoff cyclicity and covariance;\n    its historical name `freeScalarField_poincareRep_domain_axiom` remains.', 'segalFieldFn_smul` everywhere); `poincareRep_domain` is the one new\n    axiom `freeScalarField_poincareRep_domain_axiom`.')
s=s.replace('assert_not_axiom freeScalarField uses freeScalarField_poincareRep_mul_axiom\nassert_not_axiom freeScalarField uses freeScalarField_poincareRep_domain_axiom\n','',1)
assert s==old,'Unexpected prior byte changes'
types={}
for name,key in [('freeScalarField_poincareRep_mul_axiom','old_mul_declaration'),('freeScalarField_poincareRep_domain_axiom','old_domain_declaration')]:
 olddecl=dep[key];oldsig=olddecl[olddecl.index(name):].strip()
 newdecl=newblock[newblock.index('private theorem '+name):]
 newsig=newdecl[newdecl.index(name):newdecl.index(' := by')].strip()
 assert oldsig==newsig
 types[name]='exact source signature preserved'
r={'prior_submitted_tip':'e39bafa25b69441c5f3835f5a5b377bfb3d036f2','all_other_prior_bytes_recovered_exactly':True,'method':'Reverse new imports/helper block/guards, move density and identity blocks back, restore only two original axiom declarations and two explanatory doc comments, remove additional local notation scope; compare whole file byte-for-byte.','exact_signatures':types,'new_scalar_sha256':hashlib.sha256(original.encode()).hexdigest(),'pure_density_block_unchanged':True,'identity_proof_body_unchanged':True,'constructor_body_unchanged':True}
(meta/'continuation-preservation-final.json').write_text(json.dumps(r,indent=2)+'\n')
print(json.dumps(r,indent=2))
