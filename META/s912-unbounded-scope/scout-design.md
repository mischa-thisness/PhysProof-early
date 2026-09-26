# s912 unbounded-calculus scout: statement design with probes

## Progress
- [start] checkpoint file created; grepping API first.
- [grep 1] **SIBLING GRADE ALREADY HOLDS THE ARGUMENT.** SpectralMeasure.lean lines 3701-4235 (road-001 U4, s902)
  carry the full ALL-SETS unbounded calculus: `symTrunc f n` (3725), `symTrunc_measurable/_norm_le/_eq_of_le/_tendsto`,
  `tendsto_tail_integral` (3764), `norm_symTrunc_sub_le_of_ge` (3802), `cauchySeq_pvmBorelOp_symTrunc` (3822),
  `pvmUnbDomain` Submodule (3922), `mem_pvmUnbDomain`, `exists_tendsto_pvmBorelOp_symTrunc`, `pvmUnbOp` (3955),
  `tendsto_pvmUnbOp`, `pvmUnbOp_add/_smul`, `mem_pvmUnbDomain_of_bounded`, `pvmUnbOp_eq_pvmBorelOp`,
  `inner_pvmUnbOp_self` (Born rule), `pvmUnbOp_symmetric`, `inner_pvmUnbOp_self_nonneg`, `symBddSet*`,
  `proj_mem_pvmUnbDomain`, `pvmUnbDomain_dense`, `pvmUnbOperator` (4220). BorelPVM grade = port, not construction.
- [grep 2] Grade-free symbol helpers are reusable AS-IS (they never mention E): `ProjectionValuedMeasure.symTrunc`,
  `symTrunc_measurable/_norm_le/_eq_of_le/_tendsto/_conj`, `norm_symTrunc_sub_le_of_ge`, `norm_symTrunc_le`,
  `symBddSet*`. Only the E-dependent lemmas need a B twin.
- [grep 3] B-grade inputs present: `norm_offDiagOpB_apply_sq`, `offDiagOpB_sub`, `offDiagOpB_congr`,
  `inner_offDiagOpB_self`, `offDiagOpB_isSelfAdjoint`, `offDiagOpB_inner`, `scalarPVMMeasureB_parallelogram_measure`,
  `scalarPVMMeasureB_smul_measure`, `scalarPVMMeasureB_proj` (BoundedBorelIntegration:1433, restrict),
  `BorelPVM.proj_compl`, `tendsto_proj_Ico_to_id` (B-grade windows only; NO B-grade monotone-union lemma --
  density of D_f for general f needs either a B twin of `tendsto_proj_iUnion_of_monotone` or a measure route
  ‖x - E(A)x‖² = μ_x(Aᶜ) → 0).
- [grep 4] Identification target already has its all-sets shape: `PVMRepresentsBorel` (SpectralTheorem.lean:229) =
  domain equality + ⟪T x, y⟫ = ⟪T_id x, y⟫. At B grade, `RepresentsBW T hsa E` (SpectralUniqueness.lean:319) =
  `RepresentsB` (domain ↔ Integrable λ² μ_x, energy identity) ∧ first-moment tie ⟪T x, y⟫ = offDiagIntegralB E id x y
  for x y ∈ dom T. So (4) = "RepresentsBW → T equals the B-grade unbounded calculus at idℂ" and should need only:
  domain clause (λ² vs ‖(λ:ℂ)‖²), the defining property (3) on D×D, symmetry, density of dom T (a field of T).
- [probe 1] `probes/UnbB_statements.lean` -- ALL statements ELABORATE with sorry bodies (1.8s):
  unbDomainB (Submodule), cauchySeq_offDiagOpB_symTrunc, unbOpB (limUnder), inner_unbOpB (x,y ∈ D_f),
  unbDomainB_dense, unbOpB_add/_smul, unbOperatorB (UnboundedOperator), eq_unbOperatorB_of_representsBW
  (T = unbOperatorB E idℂ), spectral_theoremB_operator (∃! E, RepresentsBW ∧ T = ∫ λ dE).
  Design point: (3) is stated with BOTH x,y ∈ D_f -- offDiagIntegralB is a 4-term polarisation of Bochner
  integrals against μ_{y±x}, μ_{y±ix}; with y ∉ D_f an individual term can be non-integrable (Bochner junk 0)
  even though the true complex-measure integral exists. D×D is exactly what RepresentsBW's tie quantifies over.
- [probe 2] `probes/UnbB_proofs.lean` -- ALL CLOSE, zero sorry, PURE KERNEL (#print axioms = propext, Classical.choice,
  Quot.sound) for cauchySeq_offDiagOpB_symTrunc, inner_unbOpB, unbOperatorB, eq_unbOperatorB_of_representsBW,
  spectral_theoremB_operator. Compile ~2s. Only fix needed: `Dense.eq_of_inner_left` takes 𝕜 explicitly.
  (2) is a verbatim port (norm_pvmBorelOp_apply_sq -> norm_offDiagOpB_apply_sq, pvmBorelOp_sub -> offDiagOpB_sub);
  tail lemma generalised to ANY measure (grade-free). (3) is NEW at both grades (all-sets has only the diagonal
  Born rule): 4-term polarisation, each term by dominated convergence, both states in D_f.
  Density: new B-grade continuity-from-below via the measure route ‖x-E(A)x‖ = sqrt(μ_x(Aᶜ)).
  (4): identification uses tie + (3) + symmetry + T.domain_dense; graph equality via UnboundedOperator.ext.
  NEXT: refutation pass (vacuity / degenerate model / mutant control) + scope vs SpectralTheorem domain axioms.
- [controls] added to UnbB_proofs.lean, all pure kernel:
  `idOp_eq_unbOperatorB_dirac_one` (positive instance: idOp = ∫ λ dδ₁, any H -- hypothesis inhabited, no Nontrivial);
  `idOp_ne_unbOperatorB_dirac_neg` [Nontrivial H] (NEGATIVE control: idOp ≠ ∫ λ dδ₋₁ -- the calculus reads the sign
  λ² erases, so (4) is not true for a degenerate reason); dirac example ⟪y, T_id x⟫ = a⟪y,x⟫ for (3).
- [mutants] `probes/UnbB_mutant.lean`: (a) drop the symmetry step in (4) -> rewrite fails; (b) Born rule with a
  sign flip -> unsolved goal. Harness is load-bearing (errors surface; 2s compile is real elaboration).
- [scope vs SpectralTheorem.lean domain axioms] no live axiom there; `constructSpectralPVM_domain_scalarMeasure_axiom`
  (integer-grid BddAbove second moment) is RETIRED + refuted. D_id here is genuine Integrable ‖λ‖² μ_x -- the
  true statement `mem_domain_iff_integrable_sq` / RepresentsB conj 1. Nothing in .refuted-axioms.json retired[] is
  rebuilt (no stepApprox sampling, no integralBounded, no grid domain). Only remaining neighbourhood axiom is
  PVMBridge `spectralPVM_exists_axiom` (all-sets) -- not in any closure here (#print axioms pure).
- [collisions] none of the new names exist in PhysProof/. BorelGradeCalculus is a LEAF (only root imports it):
  landing can append there (+ imports SpectralUniqueness, SpectralTheorem) or in a new leaf imported by PhysProof.lean.
- [second-spelling risk] B grade carries TWO bounded calculi: `integralBoundedB` (UC bounded, stepApprox limit,
  BoundedBorelIntegration:1307; consumers SpectralUniqueness, WickRotation) and `offDiagOpB` (measurable bounded,
  Riesz). No B-grade identification in tree (all-sets twin exists: CalculusIdentification.offDiagOp_eq_integralBoundedContinuous).
  Probing it next.
- [two spellings] `probes/UnbB_twoSpellings.lean` -- CLOSES, pure kernel: `integralBoundedB_eq_offDiagOpB`
  (UC bounded f: stepApprox-limit calculus = Riesz calculus). Route = diagonal read
  (`inner_integralBoundedB_eq_lim` x x + `tendsto_pvmSumB_self_integral`, tendsto_nhds_unique) + a general
  polarisation lemma `inner_eq_offDiagIntegralB_of_diag` (any CLM with the Borel diagonal reads has the Borel
  off-diagonal matrix elements; simp + ring_nf + I_sq) + `eq_offDiagOpB_of_inner`. ~30 lines.
  Mutant (swap x,y slots in the polarisation target) fails -> the ring closure is not vacuous.
  Consequence: every offDiagOpB theorem (mul, adjoint, sharp bound, isometry) transfers to the operator
  SpectralUniqueness/WickRotation consume, and the resolvent symbol is now reachable from BOTH lines.
- [(5) plan] self-adjointness of unbOperatorB E f for REAL f and ARBITRARY E (the open s902 item (a), all-sets
  grade). Route: y ∈ D(T*) with witness z; key lemma K: T(E(A_n)w) = T_{f_n} w (A_n = {‖f‖ ≤ n},
  offDiagOpB_proj_right_of + eventual constancy); then T_n y = E(A_n) z, so ∫‖f_n‖² dμ_y = ‖E(A_n)z‖² ≤ ‖z‖²;
  Fatou (Mathlib `integrable_of_tendsto`, ℝ→ℝ on Measure ℝ) gives y ∈ D_f. Value: density + symmetry.
  Writing probes/UnbB_selfAdjoint.lean.
- [(5) CLOSED] `probes/UnbB_selfAdjoint.lean`: `unbOpB_proj_symBddSet` (K), `mem_unbDomainB_of_adjoint`
  (Fatou via Mathlib integrable_of_tendsto), `unbOperatorB_isSelfAdjoint` -- pure kernel, ~110 lines on top.
  This is the item s902 left OPEN at all-sets grade ("symmetry, not self-adjointness"); closed here at B grade
  for EVERY Borel PVM and every real measurable symbol.
- [(6) plan] converse: every BorelPVM E satisfies RepresentsBW (∫ λ dE) _ E (needs unbounded isometry for the
  energy clause), then Function.Bijective (E ↦ ⟨∫ λ dE, sa⟩ : BorelPVM H → {T // T.IsSelfAdjoint}) [Nontrivial H].
- [(6) CLOSED] in UnbB_selfAdjoint.lean: `norm_unbOpB_sq` (unbounded isometry), `representsBW_unbOperatorB`
  (every BorelPVM E: RepresentsBW (∫λ dE) _ E), `spectral_correspondenceB` [Nontrivial H]:
  Function.Bijective (E ↦ ⟨∫ λ dE, sa⟩ : BorelPVM H → {T // T.IsSelfAdjoint}). All pure kernel.
- [grade bridge] `probes/UnbB_gradeBridge.lean` CLOSES pure kernel: scalarPVMMeasure E x = scalarPVMMeasureB
  E.toBorelPVM x (Measure.ext, rfl on measurable sets); offDiagIntegral = offDiagIntegralB of restriction (simp);
  `pvmBorelOp_eq_offDiagOpB` (uniqueness); pvmUnbOp = limUnder of B truncations (term by term). So the ALL-SETS
  calculus (bounded and unbounded) is the B calculus of the restriction -- a third spelling pair. Transfers B
  results (incl. self-adjointness) to pvmUnbOperator. Checking pvmUnbOperator = unbOperatorB E.toBorelPVM next.
- [grade bridge CLOSED] appended to UnbB_selfAdjoint.lean: `pvmUnbDomain_eq_unbDomainB`, `pvmUnbOp_eq_unbOpB`,
  `pvmUnbOperator_eq_unbOperatorB` (all-sets unbounded calculus = B calculus of E.toBorelPVM, UnboundedOperator
  equality) and `pvmUnbOperator_isSelfAdjoint` (s902 open item (a) at ALL-SETS grade, by transfer). Pure kernel.
- [olean freshness] BorelGradeCalculus.lean changed after its olean only by a 20-line comment block (@dashboard/PLAIN)
  in merge 3e520c71e; source mtime 18:13:51 < olean 18:14:44. Other imported modules unchanged since build.
- [sibling files] probes/ also holds AxiomInventory.lean, BorelUnbPortProbe.lean, IntegralBoundedBIdentProbe.lean,
  scout_ident_restrict.lean + scout-consumers.md / scout-inventory.md from sibling scouts -- untouched by me.

## SUMMARY (design scout, final)
| stmt | probe | status | true difficulty |
|---|---|---|---|
| (1) unbDomainB submodule | UnbB_proofs | CLOSED pure kernel | trivial port, 15 lines |
| (2) cauchySeq_offDiagOpB_symTrunc | UnbB_proofs | CLOSED pure kernel | trivial port ~60 + grade-free tail lemma 30 |
| (3) inner_unbOpB on D_f×D_f | UnbB_proofs | CLOSED pure kernel | small, NEW at both grades, 25 lines |
| (3') dense domain / unbOperatorB | UnbB_proofs | CLOSED | small; new B-grade continuity-from-below via μ_x(Aᶜ) |
| (4) eq_unbOperatorB_of_representsBW + spectral_theoremB_operator | UnbB_proofs | CLOSED | small, 40 lines |
| (5) unbOperatorB_isSelfAdjoint (real f, any E) | UnbB_selfAdjoint | CLOSED | medium-small ~110 (K lemma + Fatou) |
| (6) representsBW_unbOperatorB + spectral_correspondenceB (bijection) | UnbB_selfAdjoint | CLOSED | small ~60 |
| spelling: integralBoundedB = offDiagOpB | UnbB_twoSpellings | CLOSED | ~30 |
| spelling: pvmUnbOperator = unbOperatorB ∘ toBorelPVM | UnbB_selfAdjoint | CLOSED | ~70 |
Controls: positive (idOp = ∫λ dδ₁), negative (idOp ≠ ∫λ dδ₋₁), 3 planted mutants fail.
