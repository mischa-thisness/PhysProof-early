# uniq unit — progress

## DONE (unit complete)
- deliverable.lean: GREEN, pure kernel [propext, Classical.choice, Quot.sound] on
  eq_of_generator_eq (headline), toClm_apply_eq_of_generator_eq (pointwise corollary),
  generator_injective, hasDerivAt_orbit, exists_ne (non-degeneracy witness).
  Compile: timeout 300 lake env lean -DmaxHeartbeats=500000 META/s913-stone-port/uniq/deliverable.lean
- Mutation control (m1.lean): headline with hypothesis h DELETED (∀ G₁ G₂, G₁ = G₂), same proof script
  → compile FAILS (only error: `Unknown identifier h` at the final exact). Mutated statement is
  KERNEL-REFUTED: mutant_refuted : ¬ (∀ G₁ G₂ : StronglyContUnitaryGroup ℂ, G₁ = G₂), pure kernel,
  via trivialGroup ≠ phaseGroup (e^{iπ} · 1 = -1 ≠ 1).
- Route: w = U₁y − U₂y on D(A); φ = ⟪w,w⟫_ℂ with HasDerivAt φ 0 (HasDerivAt.inner ℂ — 𝕜 EXPLICIT — plus
  generator_isSymmetric); is_const_of_deriv_eq_zero; inner_self_eq_zero; ContinuousLinearMap.ext_on +
  Submodule.span_eq + UnboundedOperator.domain_dense; UnitaryOp.ext' + new ext_of_U.
- Probe scratch: d1.lean (derivative lemma), d2.lean (chain), m1.lean (mutant + refutation).

## NEXT
- nothing; unit delivered. Integration target: StonesTheorem.lean below generator_isSymmetric
  (or a new leaf importing StonesTheorem) — needs no BorelGradeUnbounded import.
