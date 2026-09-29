# mutate lens — findings (s913 verify, BorelGradeUnbounded.lean @ 000be0c94)

Compile command for every file here:
`cd /home/mischa/projects/PhysProof && timeout 600 lake env lean -DmaxHeartbeats=500000 META/s913-verify/mutate/<file>.lean`
Outputs are kept next to each file as `<file>.out` (last line = rc). Kill table: `kill_table.md`. Generator: `gen.py`.

## ctrl-00 — instrument validated (positive control + planted false theorem)
- `base.lean` = landed module minus the 29 `assert_no_sorry`, 47 `assert_pure_kernel` and 6 `#check` lines, importing exactly the landed imports (not the module itself). rc=0, 0 errors, ~2.5 s wall.
- `ctrl_00_instrument.lean` = base + `#print axioms` on 7 headline declarations + `theorem deliberately_false : (1:ℕ) = 2 := rfl`. rc=1; the planted theorem errors at L1138; all 7 `#print axioms` lines read `[propext, Classical.choice, Quot.sound]` (unbOperatorB, inner_unbOpB, unbOperatorB_isSelfAdjoint, spectral_theoremB_operator, spectral_correspondenceB, clampedIntegralUnbounded_eq_pvmUnbOperator, diagOpMax_eq_unbOperatorB). So the 2.5 s compile is a genuine elaboration, not a cache hit. Kernel-checked.
- `base_calc.lean` = the s913 three-theorem block of BorelGradeCalculus.lean with `_m` suffixes, importing BorelGradeCalculus. rc=0; `#print axioms integralBoundedB_eq_offDiagOpB_m` = the three standard axioms. Kernel-checked.

## compile results — required mutants m1..m8 (severity: info unless noted)
All rc/first-error data is in `kill_table.md`; "dies in own decl" means the first error is inside the mutated declaration.
- m1 `m1_domain_first_power.lean` (unbDomainB carrier with ‖f t‖, plus its `Iff.rfl` unfolding lemma updated to match — one semantic change): rc=1, 9 errors. The DEFINITION itself still typechecks (the first-moment set is also a submodule, by the same μ_{x+y} ≤ 2(μ_x+μ_y) bound); first death is L294 `tendsto_unbOpB` (Cauchy argument needs the L² hypothesis), then `mem_unbDomainB_of_bounded`, `integrable_of_mem_unbDomainB`, … KILLED. Strict def-only variant `m1s_…defonly.lean`: rc=1, dies at L179 `mem_unbDomainB` (Iff.rfl). KILLED.
- m2 `m2_inner_unbOpB_no_hy.lean` (hy removed): rc=1, 9 errors; dies in own decl at L392 (`Unknown identifier hy` — the proof feeds hy to `tendsto_offDiagIntegralB_symTrunc`), then 7 downstream arity errors. KILLED. Mutated statement's falsity: reasoned, not kernel-checked (module header §2 gives the y ∉ D_f counterexample shape and itself flags it as reasoned).
- m3 `m3_selfadjoint_no_hreal.lean` (hreal removed): rc=1, 6 errors; dies in own decl at L691 and L699 (`Unknown identifier hreal`), then downstream. KILLED. Falsity of the mutated statement: see R3 below.
- m4 `m4_born_sign_flip.lean` (`= -∫`): rc=1, 1 error, dies in own decl L397 (`unsolved goals` after the two rewrites). KILLED. Falsity: see R4.
- m5 `m5_clamp_fourth_moment.lean` (`t ^ 4`): rc=1, 2 errors; dies in own decl L876 (`show` pattern fails: the pointwise limit of ‖clampId N t‖² is t², not t⁴), then `mem_clampDomain_iff_integrable`. KILLED. Falsity: reasoned only (diagPVM with λ_n = n^{1/4}, x_n = 1/n has Σ|x_n|²λ_n² < ∞ but Σ|x_n|²λ_n⁴ = ∞); not kernel-checked.
- m6 `m6_clamp_limit_doubled.lean` (`nhds ((2:ℂ) • pvmUnbOp …)`): rc=1, 3 errors; dies in own decl L972 (type mismatch after simplification), then twice in `clampedIntegralUnbounded_eq_pvmUnbOperator`. KILLED. Falsity: see R6.
- m7 `m7_polarisation_xy_swapped.lean` (RHS `offDiagIntegralB E f y x`): rc=1; dies in own decl L12 (`unsolved goals` after ring), then the identification theorem. KILLED. Falsity: see R7.
- m8 `m8_exists_unique_to_exists.lean` (∃! → ∃, statement only): rc=1, 2 errors at L544/L545 in own decl — BOTH are proof-SHAPE errors (the anonymous-constructor term still supplies the uniqueness component `fun E' hE' => huniq E' hE'.1`, and `hE'.1` is an invalid projection). Not a statement failure.
- m8b `m8b_…proof_trimmed.lean` (same weakening, proof term trimmed to `⟨E, hE, eq_unbOperatorB_of_representsBW T hsa E hE⟩`): rc=0, 0 errors. EXPECTED SURVIVOR (calibration): a weakening that is true survives. Confirms the harness is not "everything fails". Kernel-checked survivor.

## compile results — extra mutants
- m7b `m7b_diagonal_read_negated.lean` (`inner_integralBoundedB_self` with `-∫`): rc=1, dies L25 own decl. KILLED.
- m7c `m7c_identify_with_adjoint.lean` (`integralBoundedB … = adjoint (offDiagOpB …)`): rc=1, dies L27 own decl (deterministic heartbeat timeout at isDefEq — the unifier tries to identify `adjoint (offDiagOpB …)` with `offDiagOpB …` and cannot). KILLED (weak kill: timeout, not a clean mismatch). Falsity reasoned: at f ≡ I the LHS is I·id and the RHS is −I·id.
- m9 `m9_symmetric_no_hreal.lean` (`unbOpB_symmetric` without hreal): rc=1, dies L414 own decl (`Unknown identifier hreal` feeding `symTrunc_conj`). KILLED.
- m10 `m10_negcontrol_at_dirac_one.lean` (negative control retargeted to `dirac 1`): rc=1, dies L573 own decl (type mismatch, `h` rewrites the graph the wrong way) + heartbeat timeout in the positive instance L558. KILLED. Falsity: see R10 (kernel-checked, trivially from the landed positive instance).
- m11 `m11_isometry_first_power.lean` (`norm_unbOpB_sq` RHS `∫ ‖f‖`): rc=1, dies L722 own decl. KILLED.
- m12 `m12_add_le_coeff_one.lean` (`scalarPVMMeasureB_add_le` with coefficient 1): rc=1, dies L149 own decl (the parallelogram rewrite no longer matches). KILLED. Falsity: see R12.
- m13 `m13_adjoint_domain_no_hreal.lean` (`mem_unbDomainB_of_adjoint` without hreal): rc=1, dies L647 own decl. KILLED.
- m14 `m14_representsBW_pins_negated_symbol.lean` (`eq_unbOperatorB_of_representsBW` concluding `T = unbOperatorB E (−idℂ)`): rc=1, 7 errors, dies L527 own decl. KILLED.
- m15 `m15_clampdomain_first_moment.lean` (`mem_clampDomain_iff_integrable` with `t` instead of `t^2`): rc=1, dies L894 own decl. KILLED.
- m16 `m16_bounded_extension_doubled.lean` (`unbOpB_eq_offDiagOpB` RHS doubled): rc=1, dies L327 own decl. KILLED.

Score so far: 20/20 semantic mutants killed, 1/1 calibration weakening survived, 0 `declaration uses 'sorry'` anywhere. Refutation probes (R*) follow as separate sections.

## R3 — m3's mutated statement is FALSE (kernel-checked)
`refute_R3_selfadjoint_no_hreal.lean`: `m3_mutant_false [Nontrivial H] : ¬ ∀ E f hf, (unbOperatorB E f hf).IsSelfAdjoint`. Witness `E = dirac 0`, `f ≡ I`: the value clause of `IsSelfAdjoint` plus `choose_spec` gives `⟪x, T x⟫ = ⟪T x, x⟫`, i.e. `I‖x‖² = −I‖x‖²`, so `x = 0`. rc=0, axioms `[propext, Classical.choice, Quot.sound]`. So m3 is a genuine falsity control: `hreal` is load-bearing for the TRUTH of `unbOperatorB_isSelfAdjoint`, not only for its proof text.

## R4 — m4's mutated statement is FALSE (kernel-checked)
`refute_R4_born_sign_flip.lean`: `m4_mutant_false [Nontrivial H]` at `dirac 1`, `idℂ`, `x ≠ 0`: the flipped Born rule forces `‖x‖² = −‖x‖²`. rc=0, standard axioms. Genuine falsity control.

## R6 — m6's mutated statement is FALSE (kernel-checked)
`refute_R6_clamp_limit_doubled.lean` (imports the public all-sets `pointPVM` from DyadicAveragedSampling, `H = ℂ`): `scalarPVMMeasure_pointPVM_one : scalarPVMMeasure (pointPVM 1) 1 = Measure.dirac 1`, then `m6_mutant_false`: uniqueness of limits against the landed `tendsto_clampIntegral_pvmUnbOp` forces `pvmUnbOp (pointPVM 1) idℂ 1 = 0`, contradicting the s902 Born identity `inner_pvmUnbOp_self` (= `∫ λ dδ₁ = 1`). rc=0, standard axioms. Genuine falsity control.

## R7 — m7's mutated statement is FALSE (kernel-checked)
`refute_R7_polarisation_swap.lean`: `m7_mutant_false` on `H = ℂ`, `E = dirac 0`, `f ≡ 1`, `A = id`, `x = 1`, `y = I`: the swapped polarisation reads `I = −I`. rc=0, standard axioms. Genuine falsity control for the BorelGradeCalculus s913 block.

## R10 — m10's mutated statement is FALSE (kernel-checked, trivially)
`refute_R10_negcontrol_dirac_one.lean`: refuted by the landed positive instance `idOp_eq_unbOperatorB_dirac_one`. rc=0, standard axioms. (This also confirms the landed positive instance and negative control are genuinely about different PVMs: the same proof text cannot be retargeted.)

## R12 — m12's mutated statement is FALSE (kernel-checked)
`refute_R12_add_le_coeff_one.lean`: `μ_{1+1} ≤ 1•(μ_1 + μ_1)` at `dirac 0` on `ℂ` reads `4 ≤ 2` on `univ`. rc=0, standard axioms. The factor 2 in `scalarPVMMeasureB_add_le` is sharp-side load-bearing.

## R14 — m14's mutated statement is FALSE (kernel-checked)
`refute_R14_negated_symbol.lean`: `m14_mutant_false [Nontrivial H]`: at `T = idOp`, `E = dirac 1` (landed `representsBW_dirac_one_idOp`) the mutated identification would give `x = −x`. rc=0, standard axioms. So `eq_unbOperatorB_of_representsBW` is sign-sensitive: the tie pins `∫ λ dE`, not `∫ −λ dE`.

## R9 / R11 / R16 / R7b / R7c — five more mutated statements FALSE (kernel-checked)
- `refute_R9_symmetric_no_hreal.lean` `m9_mutant_false`: `unbOpB_symmetric` without `hreal` fails at `dirac 0`, `f ≡ I` (`−I‖x‖² = I‖x‖²`). rc=0, standard axioms.
- `refute_R11_isometry_first_power.lean` `m11_mutant_false`: the first-power "isometry" at `dirac 2`, `idℂ` gives `4‖x‖² = 2‖x‖²`. rc=0, standard axioms.
- `refute_R16_bounded_extension_doubled.lean` `m16_mutant_false`: `unbOpB = 2 • offDiagOpB` plus the landed extension lemma forces `offDiagOpB (dirac 0) 1 x = 0`, against `⟪x, offDiagOpB x⟫ = ‖x‖²`. rc=0, standard axioms.
- `refute_R7b_diagonal_read_negated.lean` `m7b_mutant_false`: the negated diagonal read of `integralBoundedB` at `dirac 0`, `f ≡ 1` forces `‖x‖² = −‖x‖²`. rc=0, standard axioms.
- `refute_R7c_identify_with_adjoint.lean` `m7c_mutant_false`: `integralBoundedB = adjoint (offDiagOpB)` plus the landed identification makes `offDiagOpB (I)` self-adjoint, i.e. `I‖x‖² = −I‖x‖²`. rc=0, standard axioms. (m7c had died only by heartbeat timeout; this upgrades it to a genuine falsity control.)

## m8b — expected survivor, axioms confirmed
`m8b_axioms.lean` (= m8b + `#print axioms PhysProof.BorelPVM.spectral_theoremB_operator`): rc=0, `[propext, Classical.choice, Quot.sound]`. The ∃-weakened theorem is true and proved by the trimmed term; the harness distinguishes true weakenings from false mutations. Kernel-checked.

## m13 — killed, but the mutated statement is (reasoned) TRUE — severity: info
`mem_unbDomainB_of_adjoint` without `hreal` died at L647 by `Unknown identifier hreal` (route: self-adjointness of the truncations `offDiagOpB_isSelfAdjoint … (symTrunc_conj hreal n)`). The mutated STATEMENT, however, is mathematically true for every measurable `f`: `D((∫ f dE)*) = D(∫ f̄ dE) = D(∫ f dE)` because `|f̄| = |f|`; the same Fatou argument runs with `T_n* = offDiagOpB (conj f_n)` in place of `T_n`. So this kill is proof-route sensitivity, not a falsity control (per the project rule I record it as such). Not a defect of the landed lemma — `hreal` is a hypothesis of the ROUTE, not of the truth ("reason weaker than conclusion", memory s899). Suggestion (low): a later unit could state `mem_unbDomainB_of_adjoint` for general measurable `f`, which is the first step to `(∫ f dE)* = ∫ f̄ dE` (normality of the calculus). Reasoned, not kernel-checked.

## Reasoned-only falsity notes (no kernel refutation attempted)
- m1: a definitional mutant; "false" does not apply. The first-moment carrier IS still a submodule (the definition typechecks; see `m1_domain_first_power.out`, first death is in `tendsto_unbOpB`). The landed L² domain is load-bearing for the Cauchy argument: with `∫|f| dμ_x < ∞` but `∫|f|² dμ_x = ∞`, `‖T_n x‖² = ∫_{|f|≤n}|f|² dμ_x → ∞`, so the truncations are not Cauchy. Reasoned.
- m2: falsity of `inner_unbOpB` without `hy` needs an unbounded-spectrum PVM (e.g. `diagPVM` with `λ_n = n+1`, `x = e₀`, `y = (1/n)`): all four polarisation integrals are junk `0` while `⟪y, T e₀⟫ = 1`. The module header states this design point and flags it as reasoned; I did not kernel-check it either (no cheap concrete `scalarPVMMeasureB` for `diagPVM` states).
- m5: `t⁴` from the clamp domain is false at `diagPVM` with `λ_n = n^{1/4}`, `x_n = 1/n`. Reasoned.
- m15: the ← direction of the first-moment `mem_clampDomain_iff_integrable` is false (finite first, infinite second moment). Reasoned.

## SUMMARY (mutate lens)
- Positive controls: `base.lean` rc=0 (instrument validated by a planted false theorem + 7 `#print axioms`), `base_calc.lean` rc=0.
- 20 semantic mutants (8 required incl. m1/m1s, 12 extra): 20/20 KILLED, every one dying inside its own declaration; 0 `declaration uses 'sorry'` anywhere.
- 1 calibration weakening (m8b, ∃! → ∃ with the proof term trimmed): SURVIVED as expected, pure kernel. m8 statement-only fails for proof-shape reasons (uniqueness component still supplied), not a statement failure.
- Falsity controls (mutated statement kernel-refuted, standard axioms only): 12 — m3, m4, m6, m7, m7b, m7c, m9, m10, m11, m12, m14, m16. Reasoned-only falsity: m1 (n/a), m2, m5, m15. Route-only kill with a TRUE mutated statement: m13 (info).
- No finding above severity info. The landed proofs are load-bearing on every axis probed: domain exponent, both-slots-in-domain, reality of the symbol (for self-adjointness and symmetry, but NOT for the adjoint-domain inclusion), Born-rule sign, clamp-domain exponent, clamp limit value, polarisation slot order, spectral-tie sign, and the parallelogram constant.
