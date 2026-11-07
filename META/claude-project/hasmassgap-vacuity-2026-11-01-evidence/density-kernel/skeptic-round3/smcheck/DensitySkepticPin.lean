import DensityEndToEnd

/-! Skeptic's meaning pin. The stored predicate on the actual net is restated with nothing hidden: the
vacuum functional is the inner product with the Fock vacuum vector, the embeddings are forgotten, the norms are
operator norms, the Lorentz form is written in coordinates. If `theory` hid a junk state or a junk embedding, the
`Iff.rfl`-style proof below would not go through. Then the refutation is read off this explicit form. -/

noncomputable section
open Set

namespace PhysProof.DensitySkeptic

open BoseFockSpace FreeScalarVacuumAlgebraNet

variable (m : ℝ) (hm : 0 < m)

local notation "Ω" => BoseFockSpace.vacuum (OneParticleSpace m hm)
local notation "Oper" => ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm

/-- The predicate, with its contents exposed. -/
def ExplicitGap (Δ : ℝ) : Prop :=
  0 < Δ ∧ ∃ C : ℝ, 0 < C ∧
    ∀ (O V : Set MinkowskiSpace) (a : regionAlgebra m hm O) (b : regionAlgebra m hm V),
      (∀ y ∈ V, ∀ x ∈ O, 0 < -(y 0 - x 0) ^ 2 + (y 1 - x 1) ^ 2 + (y 2 - x 2) ^ 2 + (y 3 - x 3) ^ 2) →
      ∀ d : ℝ, 0 < d →
      (∀ x ∈ O, ∀ y ∈ V, -(x 0 - y 0) ^ 2 + (x 1 - y 1) ^ 2 + (x 2 - y 2) ^ 2 + (x 3 - y 3) ^ 2 ≥ d ^ 2) →
      ‖@inner ℂ (ScalarFockSpace m hm) _ Ω (((a : Oper) * (b : Oper)) Ω) -
          @inner ℂ (ScalarFockSpace m hm) _ Ω ((a : Oper) Ω) *
            @inner ℂ (ScalarFockSpace m hm) _ Ω ((b : Oper) Ω)‖ ≤
        C * ‖(a : Oper)‖ * ‖(b : Oper)‖ * Real.exp (-Δ * d)

set_option backward.isDefEq.respectTransparency false in
theorem hasMassGap_iff_explicit (Δ : ℝ) :
    (theory m hm).hasMassGap Δ ↔ ExplicitGap m hm Δ := by
  have hL (z : MinkowskiSpace) :
      lorentzInner z z = -(z 0) ^ 2 + (z 1) ^ 2 + (z 2) ^ 2 + (z 3) ^ 2 := by
    simpa using FreeScalarLocalityBoundaryMatching.lorentz_square z
  constructor
  · rintro ⟨hΔ, C, hC, hb⟩
    refine ⟨hΔ, C, hC, fun O V a b hloc d hd hsep => ?_⟩
    have hloc' : V ⊆ causalComplement O := fun y hy x hx => by
      have := hL (y - x)
      simp only [Pi.sub_apply] at this
      rw [this]
      exact hloc y hy x hx
    have hsep' : ∀ x ∈ O, ∀ y ∈ V, lorentzInner (x - y) (x - y) ≥ d ^ 2 := fun x hx y hy => by
      have := hL (x - y)
      simp only [Pi.sub_apply] at this
      rw [this]
      exact hsep x hx y hy
    exact hb O V a b hloc' d hd hsep'
  · rintro ⟨hΔ, C, hC, hb⟩
    refine ⟨hΔ, C, hC, fun O V a b hloc d hd hsep => ?_⟩
    have hloc' : ∀ y ∈ V, ∀ x ∈ O,
        0 < -(y 0 - x 0) ^ 2 + (y 1 - x 1) ^ 2 + (y 2 - x 2) ^ 2 + (y 3 - x 3) ^ 2 := fun y hy x hx => by
      have := hL (y - x)
      simp only [Pi.sub_apply] at this
      rw [← this]
      exact hloc hy x hx
    have hsep' : ∀ x ∈ O, ∀ y ∈ V,
        -(x 0 - y 0) ^ 2 + (x 1 - y 1) ^ 2 + (x 2 - y 2) ^ 2 + (x 3 - y 3) ^ 2 ≥ d ^ 2 := fun x hx y hy => by
      have := hL (x - y)
      simp only [Pi.sub_apply] at this
      rw [← this]
      exact hsep x hx y hy
    exact hb O V a b hloc' d hd hsep'

/-- The end-to-end theorem read through the explicit form. -/
theorem not_explicitGap (Δ : ℝ) : ¬ ExplicitGap m hm Δ :=
  fun h => DensityRoute.free_scalar_not_hasMassGap m hm Δ ((hasMassGap_iff_explicit m hm Δ).mpr h)

#print axioms hasMassGap_iff_explicit
#print axioms not_explicitGap

end PhysProof.DensitySkeptic
