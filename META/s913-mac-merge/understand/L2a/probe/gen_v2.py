#!/usr/bin/env python3
"""Generate probe v1: THEIRS-only declarations, verbatim by line range from
Stones.THEIRS.lean / BGU.THEIRS.lean, on top of OURS' compiled StonesTheorem."""
import pathlib
U = pathlib.Path('/home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand/L2a')
T = (U/'Stones.THEIRS.lean').read_text().split('\n')
O = (U/'Stones.OURS.lean').read_text().split('\n')
B = (U/'BGU.THEIRS.lean').read_text().split('\n')
def rng(L, a, b):  # 1-indexed inclusive
    return '\n'.join(L[a-1:b])
out = []
out.append('''import PhysProof.Analysis.UnboundedOperator.StonesTheorem

/-! PROBE L2a v2 — THEIRS-only StonesTheorem declarations on top of OURS' StonesTheorem.
Verbatim line ranges from sourcehut/main bcf4c0c76. -/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate
open MeasureTheory intervalIntegral

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

-- PROBE-ONLY: `exp_diff_quot_tendsto` is `private` in StonesTheorem.lean (OURS 1312), so a probe
-- file cannot see it; verbatim copy of OURS 1304-1362. NOT part of Stones.append.lean.
''')
out.append(rng(O, 1304, 1362))
out.append('\n-- ===== BLOCK A: THEIRS StonesTheorem.lean 1287-1324 (hasDerivAt_apply, hasDerivAt_apply_generator)\n')
out.append(rng(T, 1287, 1324))
out.append('''
#check @hasDerivAt_apply
#check @hasDerivAt_apply_generator
#check @eq_of_generator_eq
#check @generator_injective

end StronglyContUnitaryGroup
''')
out.append('\n-- ===== BLOCK B: THEIRS StonesTheorem.lean 1453-1579 (scalarPhaseGroup controls)\n')
out.append(rng(T, 1453, 1579))
out.append('\n\n-- ===== BLOCK C: THEIRS BorelGradeUnbounded.lean 622-640, ONE call-site adapted to OURS argument order (offDiagOpB_tendsto_unbOpB_of_L2)\nnamespace BorelPVM\nopen Filter\n')
out.append(rng(B, 622, 640).replace("norm_offDiagOpB_sub_unbOpB_sq E (g i) f (hg i) (hgb i) hf hx", "norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx"))
out.append('\nend BorelPVM\n')
out.append('\n-- ===== BLOCK D: THEIRS StonesTheorem.lean 2967-3206\n')
out.append(rng(T, 2967, 3206))
out.append('''
#print axioms PhysProof.BorelPVM.unitaryGroup
#print axioms PhysProof.BorelPVM.unitaryGroup_generator
#print axioms PhysProof.BorelPVM.mem_unitaryGroup_generator_domain
#print axioms PhysProof.stones_theorem_forward_nativeBorel
#print axioms PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply
#print axioms PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator
#print axioms PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne
#print axioms PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator
#print axioms PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2

end PhysProof
''')
(U/'probe'/'probe_v2.lean').write_text('\n'.join(out))
print('written', len('\n'.join(out).split('\n')), 'lines')
