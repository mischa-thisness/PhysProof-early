import sys, pathlib
base = pathlib.Path("base.lean").read_text()
def mutant(name, pairs):
    s = base
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, f"{name}: pattern occurs {n} times: {old[:60]!r}"
        s = s.replace(old, new)
    pathlib.Path(name).write_text(s)
    print("wrote", name)

# m1: domain with first power (definition + its unfolding lemma, one semantic change)
mutant("m1_domain_first_power.lean", [
 ("carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}",
  "carrier := {x : H | Integrable (fun t => ‖f t‖) (scalarPVMMeasureB E x)}"),
 ("    x ∈ unbDomainB E f ↔ Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=\n  Iff.rfl",
  "    x ∈ unbDomainB E f ↔ Integrable (fun t => ‖f t‖) (scalarPVMMeasureB E x) :=\n  Iff.rfl"),
])
# m1s: definition only (strict single edit)
mutant("m1s_domain_first_power_defonly.lean", [
 ("carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}",
  "carrier := {x : H | Integrable (fun t => ‖f t‖) (scalarPVMMeasureB E x)}"),
])
# m2: inner_unbOpB with hy removed
mutant("m2_inner_unbOpB_no_hy.lean", [
 ("theorem inner_unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)\n    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :\n    @inner ℂ H _ y (unbOpB E f hf x) = offDiagIntegralB E f y x := by",
  "theorem inner_unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)\n    {x y : H} (hx : x ∈ unbDomainB E f) :\n    @inner ℂ H _ y (unbOpB E f hf x) = offDiagIntegralB E f y x := by"),
])
# m3: unbOperatorB_isSelfAdjoint with hreal removed
mutant("m3_selfadjoint_no_hreal.lean", [
 ("theorem unbOperatorB_isSelfAdjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)\n    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :\n    (unbOperatorB E f hf).IsSelfAdjoint := by",
  "theorem unbOperatorB_isSelfAdjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) :\n    (unbOperatorB E f hf).IsSelfAdjoint := by"),
])
# m4: inner_unbOpB_self sign flipped
mutant("m4_born_sign_flip.lean", [
 ("    @inner ℂ H _ x (unbOpB E f hf x) = ∫ t, f t ∂(scalarPVMMeasureB E x) := by\n  rw [inner_unbOpB E f hf hx hx, offDiagIntegralB_self]",
  "    @inner ℂ H _ x (unbOpB E f hf x) = -∫ t, f t ∂(scalarPVMMeasureB E x) := by\n  rw [inner_unbOpB E f hf hx hx, offDiagIntegralB_self]"),
])
# m5: integrable_sq_of_mem_clampDomain concluding t^4
mutant("m5_clamp_fourth_moment.lean", [
 ("    (hx : x ∈ clampDomain E) :\n    Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by\n  have hbdd",
  "    (hx : x ∈ clampDomain E) :\n    Integrable (fun t : ℝ => t ^ 4) (scalarPVMMeasure E x) := by\n  have hbdd"),
])
# m6: tendsto_clampIntegral_pvmUnbOp converging to 2 • pvmUnbOp
mutant("m6_clamp_limit_doubled.lean", [
 ("    Tendsto (fun N : ℕ => clampIntegral E N x) atTop\n      (nhds (pvmUnbOp E idℂ idℂ_measurable x)) := by",
  "    Tendsto (fun N : ℕ => clampIntegral E N x) atTop\n      (nhds ((2 : ℂ) • pvmUnbOp E idℂ idℂ_measurable x)) := by"),
])
# m8: ∃! weakened to ∃ (statement only)
mutant("m8_exists_unique_to_exists.lean", [
 ("    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧\n      T = unbOperatorB E idℂ idℂ_measurable := by",
  "    ∃ E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧\n      T = unbOperatorB E idℂ idℂ_measurable := by"),
])
# m8b: same weakening with the proof term trimmed to the weaker shape (calibration survivor)
mutant("m8b_exists_unique_to_exists_proof_trimmed.lean", [
 ("    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧\n      T = unbOperatorB E idℂ idℂ_measurable := by\n  obtain ⟨E, hE, huniq⟩ := BoundedTransformLift.spectral_theoremB T hsa\n  exact ⟨E, ⟨hE, eq_unbOperatorB_of_representsBW T hsa E hE⟩,\n    fun E' hE' => huniq E' hE'.1⟩",
  "    ∃ E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧\n      T = unbOperatorB E idℂ idℂ_measurable := by\n  obtain ⟨E, hE, huniq⟩ := BoundedTransformLift.spectral_theoremB T hsa\n  exact ⟨E, hE, eq_unbOperatorB_of_representsBW T hsa E hE⟩"),
])
# --- extra mutants beyond the required set ---
# m9: unbOpB_symmetric without hreal
mutant("m9_symmetric_no_hreal.lean", [
 ("theorem unbOpB_symmetric (E : BorelPVM H) (f : ℝ → ℂ)\n    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t)\n    {x y : H}",
  "theorem unbOpB_symmetric (E : BorelPVM H) (f : ℝ → ℂ)\n    (hf : Measurable f)\n    {x y : H}"),
])
# m10: negative control mutated to dirac 1 (claims idOp ≠ ∫λ dδ₁, contradicting the positive instance)
mutant("m10_negcontrol_at_dirac_one.lean", [
 ("    UnboundedOperator.idOp (H := H) ≠ unbOperatorB (dirac (-1)) idℂ idℂ_measurable := by",
  "    UnboundedOperator.idOp (H := H) ≠ unbOperatorB (dirac 1) idℂ idℂ_measurable := by"),
])
# m11: norm_unbOpB_sq with first power on the right
mutant("m11_isometry_first_power.lean", [
 ("    ‖unbOpB E f hf x‖ ^ 2 = ∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by",
  "    ‖unbOpB E f hf x‖ ^ 2 = ∫ t, ‖f t‖ ∂(scalarPVMMeasureB E x) := by"),
])
# m12: parallelogram bound with coefficient 1
mutant("m12_add_le_coeff_one.lean", [
 ("      ≤ (2 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by",
  "      ≤ (1 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by"),
])
# m13: mem_unbDomainB_of_adjoint without hreal
mutant("m13_adjoint_domain_no_hreal.lean", [
 ("theorem mem_unbDomainB_of_adjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)\n    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) {y z : H}",
  "theorem mem_unbDomainB_of_adjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)\n    {y z : H}"),
])
# m14: eq_unbOperatorB_of_representsBW concluding with the mirror symbol (-idℂ)
mutant("m14_representsBW_pins_negated_symbol.lean", [
 ("    (E : BorelPVM H) (hE : BoundedTransformLift.RepresentsBW T hsa E) :\n    T = unbOperatorB E idℂ idℂ_measurable := by\n  obtain",
  "    (E : BorelPVM H) (hE : BoundedTransformLift.RepresentsBW T hsa E) :\n    T = unbOperatorB E (fun t => -idℂ t) idℂ_measurable.neg := by\n  obtain"),
])
# m15: mem_clampDomain_iff_integrable with t (first power)
mutant("m15_clampdomain_first_moment.lean", [
 ("    x ∈ clampDomain E ↔ Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by",
  "    x ∈ clampDomain E ↔ Integrable (fun t : ℝ => t) (scalarPVMMeasure E x) := by"),
])
# m16: unbOpB_eq_offDiagOpB conclusion doubled
mutant("m16_bounded_extension_doubled.lean", [
 ("    unbOpB E f hf x = (offDiagOpB E f hf hb) x := by",
  "    unbOpB E f hf x = (2 : ℂ) • (offDiagOpB E f hf hb) x := by"),
])
