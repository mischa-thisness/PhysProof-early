#!/bin/bash
cd /home/mischa/projects/PhysProof
echo "== THEIRS-only short names: any declaration of that short name anywhere in OURS (main) =="
for n in expFun_norm expOp expOp_adjoint expOp_comp expOp_inner_preserving expOp_strong_continuity expOp_surjective expOp_zero mem_unitaryGroup_generator_domain stoneQuotFun_L2 unitaryGroup unitaryGroup_generator unitaryGroup_quotient_eq unitaryGroup_quotient_tendsto exists_full_domain_nonzero_generator exists_generator_domain_eq_and_ne hasDerivAt_apply hasDerivAt_apply_generator eq_of_symmetric_extension scalarPhaseGroup scalarPhaseGroup_domain scalarPhaseGroup_generator_apply scalarPhaseGroup_mem_domain scalarPhaseGroup_quotient scalarPhaseGroup_zero_ne_one stones_theorem_forward_nativeBorel offDiagOpB_tendsto_unbOpB_of_L2 norm_offDiagOpB_sub_unbOpB_sq; do
  printf "%-42s " "$n"
  git grep -nE "(theorem|def|lemma|abbrev) ([A-Za-z_.]*\.)?$n( |\$|\{|\[|\()" main -- '*.lean' | awk -F: '{printf "%s:%s  ", $2, $3}'
  echo
done
echo "== uses of the BGU extras / THEIRS-only Stones names elsewhere in THEIRS (sourcehut/main), outside the two files =="
for n in offDiagOpB_tendsto_unbOpB_of_L2 norm_offDiagOpB_sub_unbOpB_sq unitaryGroup_generator "BorelPVM.unitaryGroup" expOp stones_theorem_forward_nativeBorel eq_of_symmetric_extension hasDerivAt_apply exists_generator_domain_eq_and_ne exists_full_domain_nonzero_generator mem_unitaryGroup_generator_domain stoneQuotFun_L2 generator_injective eq_of_generator_eq; do
  echo "-- $n"
  git grep -n "$n" sourcehut/main -- '*.lean' '*.py' '*.md' '*.json' '*.sh' 2>/dev/null | grep -v "^sourcehut/main:PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean" | grep -v "^sourcehut/main:PhysProof/Analysis/UnboundedOperator/BorelGradeUnbounded.lean" | cut -c1-220 | head -12
done
