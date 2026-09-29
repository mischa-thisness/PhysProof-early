# support — Unit 4 findings (Borel-grade support lemma → discharge of vanishes_off_spectrum)

## U4-01 resolvent bound + measure/projection helpers — kernel-checked
Probe: META/s913-verify/support/lensU4_01_resolvent_bound.lean, rc=0, no sorry,
all four `#print axioms` = [propext, Classical.choice, Quot.sound].
- `UnboundedOperator.norm_le_of_mem_resolventSet` : z ∈ ρ(T) → ∃ C ≥ 0, ∀ x ∈ D(T), ‖x‖ ≤ C ‖(T−z)x‖  (C = ‖R‖).
  NOTE: HilleYosida.lean:~690 `resolvent_left_inverse` states R(z)(A−z)x = x; the bound above is a 6-line
  corollary of that, re-proved here from the resolventSet definition so the probe stays below StonesTheorem.
- `BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero` : E(S)=0 → μ_x(S)=0.
- `BorelPVM.proj_eq_zero_of_forall_measure_zero` : (∀ x, μ_x(S)=0) → E(S)=0.
- `BorelPVM.proj_eq_zero_of_forall_apply` : (∀ x, E(S)x=0) → E(S)=0.
Severity: info (new bricks, nothing about the landed file is wrong here).

## U4-02 band estimate + Borel-grade support lemma — kernel-checked
Probe: META/s913-verify/support/lensU4_02_support_lemma.lean, rc=0, no sorry,
all `#print axioms` = [propext, Classical.choice, Quot.sound].
- `Ioo_subset_symBddSet_idℂ r δ` : Ioo (r−δ) (r+δ) ⊆ {|λ| ≤ ⌈|r|+δ⌉₊}.
- `proj_symBddSet_proj_of_subset`, `proj_mem_unbDomainB_of_subset` : E(B)w ∈ D_f when B ⊆ {|f| ≤ n}.
- `norm_unbOpB_idℂ_sub_smul_le_of_band E r δ hδ w` :
    ‖(∫λ dE) x − r x‖ ≤ δ ‖x‖ for x = E(Ioo (r−δ) (r+δ)) w.
  Route: x = E({|λ|≤n}) x (proj_inter), unbOpB_proj_symBddSet, offDiagOpB_sub + offDiagOpB_const, norm_offDiagOpB_apply_sq,
  scalarPVMMeasureB_proj (μ_x = μ_w|_B), integral_mono_ae with the pointwise bound |t−r| ≤ δ on B.
- `exists_band_proj_zero_of_mem_resolventSet E r hr` : (r:ℂ) ∈ ρ(∫λ dE) → ∃ δ>0, E(Ioo (r−δ) (r+δ)) = 0.
  δ := 1/(2(C+1)) with C the resolvent-bound constant; ‖x‖ ≤ Cδ‖x‖, Cδ < 1 ⇒ x = 0.
This is PLAN.md §4's "one more brick", previously "reasoned, not probed". The skeptic's route (‖(T−r)x‖² = ∫(λ−r)² dμ_x)
is realised via the truncated bounded calculus on the band rather than via a symbol-linearity lemma for unbOpB
(no `unbOpB_sub`-in-the-symbol lemma exists in the landed file; none was needed).
Severity: info.

## U4-03 cover + all-sets return + DISCHARGE AT OWN STATEMENT — kernel-checked
Probe: META/s913-verify/support/lensU4_03_discharge.lean (imports BorelGradeUnbounded + Targets.ItFromBitBridge),
rc=0, no sorry.
- `BorelPVM.proj_Ioo_eq_zero_of_forall_band E a b` : (∀ r ∈ Ioo a b, ∃ δ>0, E(Ioo (r−δ)(r+δ)) = 0) → E(Ioo a b) = 0.
  Route: `choose` δ on an all-ℝ extension of the hypothesis; `TopologicalSpace.countable_cover_nhdsWithin`
  (second countability of ℝ, no Lindelöf API needed); `measure_mono_null` + `measure_biUnion_null_iff` on each μ_x;
  then `proj_eq_zero_of_forall_measure_zero`.  Axioms: [propext, Classical.choice, Quot.sound].
- `ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM` : all-sets return via the all-sets `proj_subset_zero`
  (SpectralMeasure.lean:618), using `toBorelPVM_proj` (rfl).  Axioms: [propext, Classical.choice, Quot.sound].
- `PhysProof.spectralMeasure_vanishes_off_spectrum_discharged` — binders and conclusion copied verbatim from
  ItFromBitBridge.lean:467; `#check` output is character-identical to
  `@PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum`, and
  `example : @axiom = @theorem := rfl` elaborates (statement identity up to defeq).
  `#print axioms` = [propext, Classical.choice, Quot.sound] — the live axiom is NOT in the closure.
  Route (a)→(d) exactly as PLAN.md §4 sketched: eq_unbOperatorB_of_representsBW ∘ SpectralMeasure.representsBW_toBorelPVM
  transfers T = ∫λ dE_B; `rw [hT] at hspec` turns `↑r ∉ T.spectrum` into resolvent-set membership of unbOperatorB;
  support lemma; cover; all-sets proj_subset_zero.
Severity: n/a (this is the deliverable). The axiom is dischargeable at its own statement with ~180 code lines on top of the
landed s913 module. No gated restatement, no consumer migration.

## U4-04 planted-mutant control — harness is load-bearing
Probe: META/s913-verify/support/lensU4_04_mutant.lean (= lensU4_03 with the band bound tightened to the FALSE
`|t − r| ≤ δ/2`), rc=1. Exactly one error, at the planted line (157: `linarith failed`), and `sorryAx` propagates to
`spectralMeasure_vanishes_off_spectrum_discharged` (output saved in lensU4_04_mutant.out). The unmutated sibling
lensU4_03 is rc=0 pure kernel, so the ~3 s compile is measuring the mathematics, not the harness.

## U4-05 import-closure facts for landing (reasoned from probes, not a proof)
Probe: META/s913-verify/support/lensU4_05_closure_check.lean under `import BorelGradeUnbounded` alone:
`UnboundedOperator.resolvent_left_inverse` (HilleYosida) and `diagOpMax_mem_resolventSet` (DiagonalOperatorSpectrum)
are BOTH unknown, i.e. neither module is in the landed leaf's closure. Consequences:
- `norm_le_of_mem_resolventSet` is not a duplicate inside the closure; its natural home is Spectrum.lean (next to
  `resolventSet`), where HilleYosida can later derive it from `resolvent_left_inverse` or vice versa.
- The support lemma + cover lemma belong in BorelGradeUnbounded.lean (they use only its closure).
- The discharge theorem must live where both `SpectralMeasure` (ClampedIntegral) and `unbOperatorB` are visible:
  ItFromBitBridge.lean itself (add `import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded`; probe 03
  imported both modules together with no cycle) — replacing `axiom` by `theorem` with the identical statement is the
  AXIOM-DISCHARGE-PROTOCOL's name-preserving retirement. Consumers: `bit_implies_it_unconditional`
  (ItFromBitBridge:745) and the s339 `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` chain lose this axiom from
  their closure; `.axiom-dependency-matrix.json` lists ~20 dependants (all closure entries, recomputed by `make end`).
Severity: info.

## U4-06 positive instance (non-vacuity on an UNBOUNDED operator, nontrivial H) — kernel-checked
Probe: META/s913-verify/support/lensU4_06_positive_instance.lean (adds `import DiagonalOperatorSpectrum`), rc=0, no sorry,
all `#print axioms` = [propext, Classical.choice, Quot.sound].
- `numberOperatorMax_spectrum_empty_Ioo_zero_one` : ∀ r ∈ Ioo 0 1, ↑r ∉ σ(N_max)  (from `numberOperatorMax_spectrum_gap`).
- `numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one` : the discharged theorem applied to N_max on ℓ² with its
  legacy `diagOpMaxSpectralMeasure`: E(S) = 0 for every S ⊆ (0,1).
- `numberOperatorMax_spectralMeasure_univ_ne_zero` : E(univ) = id ≠ 0 (stdHilbertBasis 0 is a unit vector), so the
  vanishing is not the degenerate all-zero PVM.
So the hypotheses of the discharge are inhabited by a genuinely unbounded self-adjoint operator on a nontrivial space,
and the conclusion is a real restriction there. (Hypothesis `_hab : a < b` is unused by the proof, as it was unused by
the axiom's own consumers — it is kept only because the statement is copied verbatim.)
Severity: info.

## Summary
Unit 4 of META/s912-unbounded-scope/PLAN.md §4 is DONE as probes: `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
is discharged AT ITS OWN STATEMENT, pure kernel, without using it, in META/s913-verify/support/lemmas.lean (~235 code
lines; the deliverable compiles standalone against the current oleans). Nothing found wrong in the landed s913 module
along this road: every landed lemma the route consumed (`eq_unbOperatorB_of_representsBW`,
`SpectralMeasure.representsBW_toBorelPVM`, `unbOpB_proj_symBddSet`, `proj_mem_unbDomainB`, `norm_offDiagOpB_apply_sq`,
`scalarPVMMeasureB_proj`, `offDiagOpB_sub/_const`) had the statement its docstring claims and did the job on first USE.
Landing is a tracked-file change (not done here, per the hard rules): support+cover lemmas → BorelGradeUnbounded.lean,
resolvent bound → Spectrum.lean, `axiom` → `theorem` in ItFromBitBridge.lean with one added import.
