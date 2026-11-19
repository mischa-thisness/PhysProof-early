import PhysProof.Targets.MassGapFromLattice
set_option autoImplicit false

/-!
# s920 wall re-verify, probe 3: restating at rung 3 over the EXISTING defined 4-D pair

s904 proved the all-spacings form over `PhysProof.latticeMassGap` FALSE
(`lattice_massGap_uniform_hbound_unsatisfiable`). The obvious patch — restrict to
the continuum regime `a ∈ (0, a₀]` — is checked here: it collapses EXACTLY to
`0 < -log(λ₁/λ₀)` at the one fixed coupling, i.e. a finite-lattice statement in
which the spacing binder is inert. No continuum content either way.
-/

namespace S920LGSCL3

theorem targets_near_continuum_iff {G : Type*}
    [TopologicalSpace G] [Group G] [IsTopologicalGroup G]
    [CompactSpace G] [MeasurableSpace G] [BorelSpace G] [PhysProof.CompactSimpleLieGroup G]
    [SecondCountableTopology G]
    (N : ℕ) (β : ℝ) (trace : G → ℝ) (n : ℕ) (htrace : Continuous trace)
    (a₀ : ℝ) (ha₀ : 0 < a₀) :
    (∃ c : ℝ, 0 < c ∧ ∀ a : ℝ, 0 < a → a ≤ a₀ →
        c ≤ PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace) ↔
      0 < -Real.log (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
                     PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace) := by
  set C : ℝ := -Real.log (PhysProof.transferMatrix_secondEigenvalue (G := G) (N := N) β trace n htrace /
                     PhysProof.transferMatrix_largestEigenvalue (G := G) (N := N) β trace n htrace)
    with hC
  have hgap : ∀ a : ℝ, PhysProof.latticeMassGap (G := G) (N := N) β a trace n htrace = C / a := by
    intro a; simp only [PhysProof.latticeMassGap, hC]; ring
  simp only [hgap]
  constructor
  · rintro ⟨c, hc, h⟩
    have h1 := h a₀ ha₀ le_rfl
    rw [le_div_iff₀ ha₀] at h1
    nlinarith
  · intro hCpos
    refine ⟨C / a₀, div_pos hCpos ha₀, fun a ha hle => ?_⟩
    exact div_le_div_of_nonneg_left hCpos.le ha hle

end S920LGSCL3

#print axioms S920LGSCL3.targets_near_continuum_iff
