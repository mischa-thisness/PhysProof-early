#!/usr/bin/env python3
"""Reverse only the authorized vacuum-uniqueness delta and recover the prior checkpoint."""
from pathlib import Path
import subprocess,json,hashlib
ROOT=Path(__file__).resolve().parents[2];META=Path(__file__).resolve().parent
PATH='PhysProof/Physics/QFT/FreeField/ScalarField.lean';BASE='20abf76337bca805e7407e46373c8bab4753df62'
old=subprocess.check_output(['git','show',BASE+':'+PATH],cwd=ROOT,text=True);new=(ROOT/PATH).read_text()
def remove(s,a,b):
 start=s.index(a);end=s.index(b,start);return s[:start]+s[end:]
a=old.index('/-- **Mathlib debt axiom:** uniqueness of the Poincare-invariant vacuum');b=old.index('/-- **The common domain of the free scalar field',a);decl=old[a:b]
oldsig=decl[decl.index('private axiom'):].strip().replace('private axiom','private theorem',1)
newsig=new[new.index('private theorem freeScalarField_vacuum_unique_axiom'):].split(' := by',1)[0].strip()
r=remove(new,'/-- The real frequency associated with one coordinate of the mass shell.','/-- Coordinate translations act continuously on every actual one-particle test')
r=remove(r,'/-- **Vacuum-uniqueness axiom retired (2026-10-21):** spatial translations','/-- The actual opaque representation has continuous coordinate-translation')
r=r.replace('/-- **The common domain of the free scalar field',decl+'/-- **The common domain of the free scalar field',1)
for imp in ['import PhysProof.Physics.QFT.FreeField.FockWeakMixing\n','import PhysProof.Analysis.UnboundedOperator.WeightedPhaseWeakMixing\n']:
 assert r.count(imp)==1;r=r.replace(imp,'',1)
r=r.replace('strongly continuous coordinate translations, and spatial weak mixing proves\nvacuum uniqueness. The six remaining named model assumptions are representation\ndata, vacuum invariance, covariance, locality, the joint spectral measure and\nits spectral condition.','strongly continuous coordinate translations. The seven remaining named model\nassumptions are the representation data, vacuum invariance and uniqueness,\ncovariance, locality, the joint spectral measure and its spectral condition.',1)
r=r.replace('\nassert_not_axiom freeScalarField uses freeScalarField_vacuum_unique_axiom','',1)
for target in ['freeScalarField_jointSpectralMeasure_axiom','freeScalarField_spectralCondition_axiom','freeScalarField_energyMomentumOp_axiom','freeScalarField_translations_generated_axiom']:
 r=r.replace('\nassert_not_axiom freeScalarField_vacuum_unique_axiom\n  uses '+target,'',1)
result={'base':BASE,'old_sha256':hashlib.sha256(old.encode()).hexdigest(),'new_sha256':hashlib.sha256(new.encode()).hexdigest(),'exact_vacuum_unique_signature_preserved':oldsig==newsig,'all_prior_bytes_recovered_after_reversing_documented_delta':r==old,'prior_constructor_group_generators_tie_and_five_retirement_proof_bodies_unchanged':r==old,'uniqueness_declared_before_generator_and_spectral_data':new.index('private theorem freeScalarField_vacuum_unique_axiom')<new.index('private noncomputable def freeScalarField_translationGroup')}
(META/'vacuum-preservation.json').write_text(json.dumps(result,indent=2)+'\n');print(json.dumps(result,indent=2))
if r!=old:
 import difflib
 print(''.join(difflib.unified_diff(old.splitlines(True),r.splitlines(True),n=2))[:4000])
assert oldsig==newsig and r==old
