"""Build FreezeCheck.lean: the record's sections 0-6 compiled against the PRE-s919 tree.

Imports the real (pre-repair) `PhysProof.Physics.QFT.FreeField.ScalarField` olean, adds as a
shim the two helper lemmas that the s919 patch adds to ScalarField (verbatim from the patched
copy), then the record body up to the section-7 marker, then kernel freeze checks: the frozen
definitions are definitionally the pre-s919 library definitions, and the record's hypothesis
form applied to the library's own private axioms derives False (live form).
"""
import sys, re
D = sys.argv[1]
pat = open(f'{D}/ScalarFieldPatched.lean', encoding='utf-8').read()
rec = open(f'{D}/ScalarFieldSignDefect.lean', encoding='utf-8').read()
def grab(name):
    i = pat.index(f'theorem {name}')
    i = pat.rindex('/--', 0, i)
    j = pat.index('\n\n', pat.index(':= by', i))
    return pat[i:j]
shim = '\n\n'.join(grab(n) for n in
    ['poincareActTestFn_timeTranslation_apply', 'inner_timeTranslation_massShellEmbed'])
lines = rec.split('\n')
imports = [l for l in lines if l.startswith('import ')]
body = '\n'.join(l for l in lines if not l.startswith('import '))
cut = body.index('-- s919 REPAIR CHECK (§7)')
cut = body.rindex('-- ====', 0, cut)
body = body[:cut]
tail = r'''
end PhysProof.FreeScalarSignDefect

end

/-! ## Freeze checks (pre-s919 tree only) -/

namespace PhysProof.FreeScalarSignDefect

/-- The frozen restriction IS the pre-s919 library restriction (definitional). -/
example : @fwdShellFn = @massShellRestrictionFn := rfl
/-- The frozen `L²` element IS the pre-s919 `massShellRestriction` (definitional). -/
example : @fwdShellL2 = @massShellRestriction := rfl
/-- The frozen Segal field IS the pre-s919 `segalFieldFn` (definitional). -/
example : @fwdSegalFieldFn = @segalFieldFn := rfl

open private freeScalarField_poincareRep_axiom freeScalarField_vacuum_invariant_axiom
  freeScalarField_energyMomentumOp_axiom freeScalarField_momentum_selfAdjoint_axiom
  freeScalarField_jointSpectralMeasure_axiom freeScalarField_spectralCondition_axiom
  freeScalarField_covariance_axiom freeScalarField_translations_generated_axiom
  from PhysProof.Physics.QFT.FreeField.ScalarField

/-- Live form at freeze time: the pre-s919 library axioms instantiate the record. That the
application type-checks shows each hypothesis of the record is the axiom's own statement. -/
theorem pre_s919_library_axioms_derive_false (m : ℝ) (hm : 0 < m) : False :=
  pre_s919_free_scalar_axioms_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    (freeScalarField_translations_generated_axiom m hm)
    (freeScalarField_spectralCondition_axiom m hm)

/-- `WightmanTheory`-value form at freeze time. -/
theorem pre_s919_freeScalarField_derives_false (m : ℝ) (hm : 0 < m) : False :=
  pre_s919_free_scalar_axioms_inconsistent m hm
    (freeScalarField m hm).poincareRep
    (freeScalarField m hm).energyMomentumOp
    (freeScalarField m hm).momentum_selfAdjoint
    (freeScalarField m hm).jointSpectralMeasure
    (freeScalarField m hm).vacuum_invariant
    (fun g α f x hx => (freeScalarField m hm).covariance g α f ⟨x, hx⟩)
    (freeScalarField m hm).translations_generated
    (freeScalarField m hm).spectralCondition

#print axioms pre_s919_free_scalar_axioms_inconsistent
#print axioms pre_s919_library_axioms_derive_false
#print axioms pre_s919_freeScalarField_derives_false

end PhysProof.FreeScalarSignDefect
'''
out = '\n'.join(imports) + '\n\n' + \
  '-- s919 FREEZE CHECK against the PRE-s919 tree. Shim: helper lemmas the patch adds.\n' + \
  'namespace PhysProof\n\n' + shim + '\n\nend PhysProof\n' + body + tail
open(f'{D}/FreezeCheck.lean', 'w', encoding='utf-8').write(out)
print('ok')
