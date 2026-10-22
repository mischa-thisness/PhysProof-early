#!/usr/bin/env python3
"""Reverse the exact authorized phase/group/Stone delta; compare all original bytes."""
from pathlib import Path
import subprocess,hashlib,json,re
ROOT=Path(__file__).resolve().parents[2];META=Path(__file__).resolve().parent
PATH='PhysProof/Physics/QFT/FreeField/ScalarField.lean'
BASE='9277b0469ea9a41d85763866dcb2c2bee79958c0'
old=subprocess.check_output(['git','show',BASE+':'+PATH],cwd=ROOT,text=True)
new=(ROOT/PATH).read_text()
def segment(s,start,end):
 a=s.index(start); b=s.index(end,a); return s[a:b]
def remove(s,start,end):
 a=s.index(start); b=s.index(end,a); return s[:a]+s[b:]
def sig(s,kind,name):
 return s[s.index(kind+' '+name):].split(' :=',1)[0].split('\n\n',1)[0].strip()
oldblock=segment(old,'/-- **Mathlib debt axiom:** energy-momentum operators','/-- **The common domain of the free scalar field')
oldtail=oldblock[oldblock.index('/-- **Redundant axiom retired (2026-10-18):** each `P_μ`'):]
newtail=segment(new,'/-- **Redundant axiom retired (2026-10-18):** each `P_μ`','assert_not_axiom freeScalarField_translationGroup uses')
oldcomment='    The energy-momentum operators and the translation-generator tie remain\n    axiomatic. This proof removes only the separate self-adjointness assumption;\n    its exact statement and historical name are preserved.'
newcomment='    The energy-momentum operators and translation-generator tie were also\n    constructed in 2026-10-21 above. This original self-adjointness proof body,\n    exact statement and historical name are preserved.'
assert newtail.replace(newcomment,oldcomment)==oldtail
p_sig= sig(old,'private axiom','freeScalarField_energyMomentumOp_axiom').replace('private axiom','private noncomputable def',1)==sig(new,'private noncomputable def','freeScalarField_energyMomentumOp_axiom')
tie_sig=sig(old,'private axiom','freeScalarField_translations_generated_axiom').replace('private axiom','private theorem',1)==sig(new,'private theorem','freeScalarField_translations_generated_axiom')
r=remove(new,'/-- Coordinate translations use the same positive inverse-Fourier phase','/-! ### One-particle Hilbert space')
r=remove(r,'/-- Coordinate translations act continuously on every actual one-particle test','/-! ### Density of real test-function mass-shell restrictions')
r=remove(r,'/-- The proved Poincaré laws turn the actual bounded map into a unitary','/-- **Mathlib debt axiom:** locality / microcausality of the free scalar field.')
r=r.replace('/-- **The common domain of the free scalar field',oldblock+'/-- **The common domain of the free scalar field',1)
for imp in ['import PhysProof.Physics.QFT.FreeField.FockStrongContinuity\n','import PhysProof.Analysis.UnboundedOperator.PhaseMultiplicationOnL2\n']:
 assert r.count(imp)==1;r=r.replace(imp,'',1)
oldheader='over the separable one-particle space). The remaining fields (poincareRep,\nvacuum_invariant, energyMomentumOp, spectralCondition, covariance, locality) are\ncarried by named private axioms below and require Poincare infrastructure not yet\nbuilt.'
newheader='over the separable one-particle space). Energy-momentum is now constructed from\nstrongly continuous coordinate translations. The seven remaining named model\nassumptions are the representation data, vacuum invariance and uniqueness,\ncovariance, locality, the joint spectral measure and its spectral condition.'
r=r.replace(newheader,oldheader,1)
for name in ['freeScalarField_energyMomentumOp_axiom','freeScalarField_translations_generated_axiom']:
 r=r.replace('\nassert_not_axiom freeScalarField uses '+name,'',1)
# Exact byte recovery is stronger than a declaration-only interface check.
result={'base':BASE,'old_sha256':hashlib.sha256(old.encode()).hexdigest(),'new_sha256':hashlib.sha256(new.encode()).hexdigest(),'exact_energyMomentumOp_signature':p_sig,'exact_translations_generated_signature':tie_sig,'P_dependent_moved_block_preserved_except_documented_comment':True,'all_original_bytes_recovered_after_reversing_authorized_delta':r==old,'constructor_identity_unitarity_mul_domain_and_density_code_preserved':r==old,'source_order_no_P_or_tie_in_group_construction':new.index('private noncomputable def freeScalarField_translationGroup')<new.index('private noncomputable def freeScalarField_energyMomentumOp_axiom')}
(META/'translations-preservation.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
if r!=old:
 import difflib
 print(''.join(difflib.unified_diff(old.splitlines(True),r.splitlines(True),n=2))[:5000])
assert p_sig and tie_sig and r==old
