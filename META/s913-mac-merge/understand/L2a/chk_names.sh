#!/bin/bash
cd /home/mischa/projects/PhysProof
for n in "idℂ" "idℂ_measurable" "idℂ_real" "norm_idℂ_sq" "unbDomainB" "mem_unbDomainB" "unbOpB" "unbOperatorB" "unbOperatorB_isSelfAdjoint" "offDiagOpB_tendsto_unbOpB_of_L2" "mem_unbDomainB_of_bounded" "unbOpB_eq_offDiagOpB" "spectral_theoremB_operator" "dirac" "idOp_eq_unbOperatorB_dirac_one" "idOp_ne_unbOperatorB_dirac_neg" "offDiagOpB_congr" "offDiagOpB_one" "offDiagOpB_mul" "offDiagOpB_adjoint" "offDiagOpB_const_smul" "offDiagOpB_sub" "norm_offDiagOpB_sub_unbOpB_sq" "norm_unbOpB_sq" "stoneQuotFun_norm_le_abs" "stoneQuotFun_tendsto" "stoneQuotFun_continuous" "stoneQuotFun_bdd" "expFun_measurable" "expFun_zero" "expFun_mul" "expFun_conj" "expFun_conj_mul" "exp_diff_quot_tendsto" "generator_commutes_value" "generator_domain_invariant" "generator_isSymmetric" "IsExtensionOf" "tendsto_unbOpB" "norm_offDiagOpB_apply_sq" "eq_of_symmetric_extension" "idOp" "ext'" "norm_apply"; do
  printf "%-36s " "$n"
  git grep -nE "^\s*(@\[[^]]*\]\s*)?(private |protected |noncomputable )*(theorem|def|lemma|abbrev) ([A-Za-z_.]*\.)?$n( |\$|\{|\[|\()" main -- 'PhysProof/Analysis/*.lean' | awk -F: '{printf "%s:%s  ", $2, $3}' | sed 's#PhysProof/Analysis/UnboundedOperator/##g'
  echo
done
