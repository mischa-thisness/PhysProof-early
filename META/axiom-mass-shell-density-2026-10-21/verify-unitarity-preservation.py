#!/usr/bin/env python3
"""Reverse only the authorized third-retirement delta and compare exact old bytes."""
from pathlib import Path
import subprocess,json,hashlib
ROOT=Path(__file__).resolve().parents[2]
META=Path(__file__).resolve().parent
PATH='PhysProof/Physics/QFT/FreeField/ScalarField.lean'
BASE='0c1e536b706ef7466442c56d4cb2d2b69e3ae0d9'
old=subprocess.check_output(['git','show',BASE+':'+PATH],cwd=ROOT,text=True)
new=(ROOT/PATH).read_text()
oldstart=old.index('/-- **Mathlib debt axiom:** unitarity of the Fock Poincare rep. -/')
oldend=old.index('/-- **Mathlib debt axiom:** Poincare-invariance',oldstart)
old_decl=old[oldstart:oldend]
newstart=new.index('/-- **Redundant axiom retired (2026-10-21):** bounded covariance and vacuum')
newend=new.index('/-- **Redundant axiom retired (2026-10-21):** covariance, vacuum invariance and',newstart)
old_sig=old_decl[old_decl.index('private axiom'):].strip().replace('private axiom','private theorem',1)
new_sig=new[new.index('private theorem freeScalarField_poincareRep_unitary_axiom',newstart):].split(' := by',1)[0].strip()
recovered=new[:newstart]+new[newend:]
for name in ['FockImplementerRigidity','FockIsometricIntertwiner']:
 recovered=recovered.replace('import PhysProof.Physics.QFT.FreeField.'+name+'\n','',1)
marker='/-- **Mathlib debt axiom:** Poincare-invariance'
recovered=recovered.replace(marker,old_decl+marker,1)
recovered=recovered.replace('The representation, covariance and vacuum-invariance assumptions remain:\n    unitarity is now derived above. This does not construct the opaque representation.','The representation, covariance, vacuum-invariance and unitarity assumptions remain:\n    this removes an independent assumption, not the second-quantization debt.',1)
recovered=recovered.replace('\nassert_not_axiom freeScalarField uses freeScalarField_poincareRep_unitary_axiom','',1)
recovered=recovered.replace('-- Introduced as an axiom in s904; derived from covariance and vacuum invariance above.','-- s904: the one new (true) axiom of the option-(a) narrowing.',1)
result={'base':BASE,'old_sha256':hashlib.sha256(old.encode()).hexdigest(),'new_sha256':hashlib.sha256(new.encode()).hexdigest(),'exact_unitarity_signature_preserved':old_sig==new_sig,'reversing_decl_relocation_proof_imports_controls_and_doc_correction_recovers_old_bytes':recovered==old,'unchanged_identity_constructor_code_and_two_retirement_proofs':recovered==old}
(META/'unitarity-preservation.json').write_text(json.dumps(result,indent=2)+'\n')
print(json.dumps(result,indent=2))
assert old_sig==new_sig and recovered==old
