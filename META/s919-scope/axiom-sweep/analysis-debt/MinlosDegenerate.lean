import PhysProof.Analysis.Measure.Cylindrical

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `minlos_extension_axiom` — statement checks

Verdict CONSISTENT_GENUINE (Minlos 1959). This probe only spot-checks the statement:

* the hypothesis class is inhabited by the most degenerate model (`E = PUnit`, every
  seminorm `0`, which is Hilbertian, Hilbert–Schmidt-embedded, and generates the unique
  topology), and
* the axiom's conclusion holds there WITHOUT the axiom (every cylindrical measure on `PUnit`
  is `δ₀` marginal-by-marginal, and `δ₀` on the weak dual extends it).

So the degenerate model does not refute the statement. The general case is the genuine
theorem (Kolmogorov extension + nuclear concentration), not attempted here.
-/

namespace S919Minlos

open MeasureTheory PhysProof

#check @PhysProof.minlos_extension_axiom

theorem punit_topology_eq (t₁ t₂ : TopologicalSpace PUnit) : t₁ = t₂ := by
  ext s
  rcases (Set.subsingleton_of_subsingleton (s := s)).eq_empty_or_singleton with hs | ⟨y, hs⟩
  · subst hs
    exact ⟨fun _ => @isOpen_empty _ t₂, fun _ => @isOpen_empty _ t₁⟩
  · have : s = Set.univ := by
      rw [hs]
      exact Set.eq_univ_of_forall fun z => Set.mem_singleton_iff.mpr (Subsingleton.elim z y)
    subst this
    exact ⟨fun _ => @isOpen_univ _ t₂, fun _ => @isOpen_univ _ t₁⟩

/-- `PUnit` is a countably-Hilbert nuclear space (all seminorms zero). -/
theorem punit_isHilbertNuclear : IsHilbertNuclear PUnit := by
  refine ⟨⟨fun _ => 0, fun _ x y => by simp, ⟨punit_topology_eq _ _⟩,
    fun _ => ⟨le_rfl, 0, fun m e _ => by simp⟩⟩⟩

/-- Every cylindrical measure on `PUnit` has all marginals `δ₀`. -/
theorem marginal_punit (μ : CylindricalMeasure PUnit) (n : ℕ) (f : Fin n → PUnit) :
    μ.marginal n f = Measure.dirac 0 := by
  have h := μ.consistent (m := n) (fun i : Fin 0 => Fin.elim0 i) (0 : Matrix (Fin n) (Fin 0) ℝ)
  have hf : (fun j : Fin n => ∑ i : Fin 0, (0 : Matrix (Fin n) (Fin 0) ℝ) j i • Fin.elim0 i) = f :=
    Subsingleton.elim _ _
  have hmv : (fun v : Fin 0 → ℝ => (0 : Matrix (Fin n) (Fin 0) ℝ).mulVec v)
      = fun _ => (0 : Fin n → ℝ) := by
    funext v; exact Matrix.zero_mulVec v
  rw [hf, hmv, Measure.map_const, measure_univ, one_smul] at h
  exact h

/-- The axiom's conclusion on the degenerate model, proved without the axiom. -/
theorem minlos_conclusion_punit (μ : CylindricalMeasure PUnit) :
    ∃ ν : Measure (WeakDual ℝ PUnit), IsProbabilityMeasure ν ∧ CylindricalMeasure.Extends ν μ := by
  refine ⟨Measure.dirac 0, inferInstance, fun n f => ?_⟩
  rw [marginal_punit μ n f, Measure.map_dirac' (WeakDual.measurable_evalAt f)]
  congr 1

/-- The axiom applied to the degenerate model agrees with the direct proof (sanity). -/
example (μ : CylindricalMeasure PUnit) (hcont : Continuous μ.charFn) :
    ∃ ν : Measure (WeakDual ℝ PUnit), IsProbabilityMeasure ν ∧ CylindricalMeasure.Extends ν μ :=
  haveI := punit_isHilbertNuclear
  minlos_extension_axiom μ hcont

end S919Minlos

#print axioms S919Minlos.punit_isHilbertNuclear
#print axioms S919Minlos.minlos_conclusion_punit
#print axioms PhysProof.minlos_extension_axiom
