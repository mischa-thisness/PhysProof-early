import DCCollar
import DCFreeNet

/-! Check: the statements as REPORTED, retyped from the report, are exactly what the compiled names prove.
Each `example` restates the report's text and closes it with the named theorem. -/

noncomputable section
open Set
namespace PhysProof.DCCollar
open FreeScalarLorentzFrameClustering FreeScalarVacuumAlgebraNet

example : ¬ ∃ c : ℝ, 0 < c ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
      ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d →
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
      ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
        HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (c * d) := no_uniform_collar_constant

example {D : ℝ} (hD : 0 < D) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace,
      ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      lorentzInner (y₁ - x₁) (y₁ - x₁) = -4 ∧ lorentzInner (y₂ - x₂) (y₂ - x₂) = -4 ∧
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ D ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u 3 := unit_radius_no_collar hD

example {d r : ℝ} (hd : 0 < d) (hr : 0 < r) :
    ∃ x₁ y₁ x₂ y₂ : MinkowskiSpace,
      ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧
      (∀ x ∈ OpenDoubleCone x₁ y₁, ∀ y ∈ OpenDoubleCone x₂ y₂,
        lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (OpenDoubleCone x₁ y₁) (OpenDoubleCone x₂ y₂) u r :=
  openDoubleCone_no_collar hd hr

example {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂) (τ : MinkowskiSpace) :
    ((fun y => y + τ) '' DoubleCone x₂ y₂ ⊆ causalComplement (DoubleCone x₁ y₁)) ↔
      0 < lorentzInner (y₂ - x₁ + τ) (y₂ - x₁ + τ) ∧
      0 < lorentzInner (x₂ - y₁ + τ) (x₂ - y₁ + τ) := translate_subset_causalComplement_iff h₁ h₂ τ

example {x₁ y₁ x₂ y₂ : MinkowskiSpace}
    (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂) (τ : MinkowskiSpace) :
    ((fun y => y + τ) '' DoubleCone x₂ y₂ ⊆ causalComplement (DoubleCone x₁ y₁)) ↔
    ((fun y => y + τ) '' DoubleCone (x₂ - y₁) (y₂ - x₁) ⊆ causalComplement {(0 : MinkowskiSpace)}) :=
  translation_data_eq_hull h₁ h₂ τ

variable {x₁ y₁ x₂ y₂ : MinkowskiSpace}

example (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁)) :
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u (collarMax x₁ y₁ x₂ y₂) :=
  exists_collar h₁ h₂ hW hp hm

example (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁))
    {u : MinkowskiSpace} (hu : lorentzInner u u = -1) {r : ℝ} (hr : collarMax x₁ y₁ x₂ y₂ < r) :
    ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u r :=
  no_collar_above h₁ h₂ hW hp hm hu hr

example (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0)
    (hp : 0 < lorentzInner (y₂ - x₁) (y₂ - x₁)) (hm : 0 < lorentzInner (x₂ - y₁) (x₂ - y₁)) :
    (collarMax x₁ y₁ x₂ y₂) ^ 2 =
      lorentzInner (y₂ - x₁) (x₂ - y₁) -
        Real.sqrt ((lorentzInner (y₂ - x₁) (x₂ - y₁)) ^ 2 -
          lorentzInner (y₂ - x₁) (y₂ - x₁) * lorentzInner (x₂ - y₁) (x₂ - y₁)) :=
  collarMax_sq_eq_tips hW hp hm

example (h₁ : MinkowskiPrecedes x₁ y₁) (h₂ : MinkowskiPrecedes x₂ y₂)
    (hW : lorentzInner (hullAxis x₁ y₁ x₂ y₂) (hullAxis x₁ y₁ x₂ y₂) < 0) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂ ≤
      collarMax x₁ y₁ x₂ y₂ :=
  collar_lower_bound h₁ h₂ hW hd hpairs

example {K ε : ℝ} (hK : 0 < K) (hε : 0 < ε) :
    ∃ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ), ProperTips x₁ y₁ ∧ ProperTips x₂ y₂ ∧ 0 < d ∧
      hullHeight x₁ y₁ x₂ y₂ ≤ K * d ∧
      (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) ∧
      ∀ u : MinkowskiSpace, lorentzInner u u = -1 →
        ¬ HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u ((ratioFactor K + ε) * d) :=
  ratio_bound_sharp hK hε

example {E : MinkowskiSpace} (hE : lorentzInner E E = -1) (hE0 : 0 < E 0)
    {κ₁ κ₂ : ℝ} (hκ₁ : 0 ≤ κ₁) (hκ₂ : 0 ≤ κ₂) (hκ : 0 < κ₁ + κ₂)
    (hy₁ : y₁ = x₁ + κ₁ • E) (hy₂ : y₂ = x₂ + κ₂ • E) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂,
      lorentzInner (x - y) (x - y) ≥ d ^ 2) :
    d ≤ collarMax x₁ y₁ x₂ y₂ ∧
    ∃ u : MinkowskiSpace, lorentzInner u u = -1 ∧
      HasDirectionCollar (DoubleCone x₁ y₁) (DoubleCone x₂ y₂) u d :=
  parallel_collar hE hE0 hκ₁ hκ₂ hκ hy₁ hy₂ hd hpairs

example {x y : MinkowskiSpace} (h : ProperTips x y) :
    causalCompletion (DoubleCone x y) ⊆ DoubleCone x y := causalCompletion_doubleCone_subset h

-- Definitions, as reported
example (Pc : PairClass) (hk : HKTheory) (Δ : ℝ) : HasClassGap Pc hk Δ ↔
  (0 < Δ ∧ ∃ C : ℝ, 0 < C ∧ ∀ (x₁ y₁ x₂ y₂ : MinkowskiSpace) (d : ℝ),
    ProperTips x₁ y₁ → ProperTips x₂ y₂ → 0 < d → Pc x₁ y₁ x₂ y₂ d →
    (∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2) →
    ∀ (a : hk.net.algebra (DoubleCone x₁ y₁)) (b : hk.net.algebra (DoubleCone x₂ y₂)),
      ‖truncated hk a b‖ ≤ C * ‖hk.net.embed _ a‖ * ‖hk.net.embed _ b‖ * Real.exp (-Δ * d)) := Iff.rfl
example : allPairs = fun _ _ _ _ _ => True := rfl
example : parallelClass = fun x₁ y₁ x₂ y₂ _ => ParallelTips x₁ y₁ x₂ y₂ := rfl
example (ρ₀ : ℝ) : hullClass ρ₀ = fun x₁ y₁ x₂ y₂ _ => hullHeight x₁ y₁ x₂ y₂ ≤ ρ₀ := rfl
example (K : ℝ) : ratioClass K = fun x₁ y₁ x₂ y₂ d => hullHeight x₁ y₁ x₂ y₂ ≤ K * d := rfl
example (K : ℝ) : ratioFactor K = Real.sqrt (K ^ 2 + 1) - K := rfl

variable (m : ℝ) (hm : 0 < m)

example {Δ : ℝ} (hΔ : Δ ≤ 2 * Real.pi * m) 
    (h₁ : ProperTips x₁ y₁) (h₂ : ProperTips x₂ y₂) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2)
    (a : (theory m hm).net.algebra (DoubleCone x₁ y₁))
    (b : (theory m hm).net.algebra (DoubleCone x₂ y₂)) :
    ‖truncated (theory m hm) a b‖ ≤
      ‖(theory m hm).net.embed _ a‖ * ‖(theory m hm).net.embed _ b‖ *
        Real.exp (-Δ * (Real.sqrt ((hullHeight x₁ y₁ x₂ y₂) ^ 2 + d ^ 2) - hullHeight x₁ y₁ x₂ y₂)) :=
  free_doubleCone_bound m hm hΔ h₁ h₂ hd hpairs a b

example {Δ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ 2 * Real.pi * m)
    (h₁ : ProperTips x₁ y₁) (h₂ : ProperTips x₂ y₂) {d : ℝ} (hd : 0 < d)
    (hpairs : ∀ x ∈ DoubleCone x₁ y₁, ∀ y ∈ DoubleCone x₂ y₂, lorentzInner (x - y) (x - y) ≥ d ^ 2)
    (a : (theory m hm).net.algebra (DoubleCone x₁ y₁))
    (b : (theory m hm).net.algebra (DoubleCone x₂ y₂)) :
    ‖truncated (theory m hm) a b‖ ≤
      Real.exp (Δ * hullHeight x₁ y₁ x₂ y₂) * ‖(theory m hm).net.embed _ a‖ *
        ‖(theory m hm).net.embed _ b‖ * Real.exp (-Δ * d) :=
  free_doubleCone_prefactor m hm hΔ0 hΔ h₁ h₂ hd hpairs a b

example {Δ : ℝ} : HasClassGap parallelClass (theory m hm) Δ ↔ 0 < Δ ∧ Δ ≤ 2 * Real.pi * m :=
  parallel_gap_iff m hm
example {Δ : ℝ} : (∀ ρ₀ : ℝ, 0 < ρ₀ → HasClassGap (hullClass ρ₀) (theory m hm) Δ) ↔
      0 < Δ ∧ Δ ≤ 2 * Real.pi * m := hullBounded_gap_iff m hm
example {Δ K : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ ≤ ratioFactor K * (2 * Real.pi * m)) :
    HasClassGap (ratioClass K) (theory m hm) Δ := ratio_gap m hm hΔ0 hΔ
example {Δ : ℝ} (hΔ0 : 0 < Δ) (hΔ : Δ < 2 * Real.pi * m) :
    ∃ K : ℝ, 0 < K ∧ HasClassGap (ratioClass K) (theory m hm) Δ := ratio_gap_of_lt m hm hΔ0 hΔ
example {Δ K : ℝ} (hK : 0 < K) (h : HasClassGap (ratioClass K) (theory m hm) Δ) :
    Δ ≤ 2 * Real.pi * m := ratio_gap_rate_cap m hm hK h
example {Δ : ℝ} (h : HasClassGap allPairs (theory m hm) Δ) :
    Δ ≤ 2 * Real.pi * m := doubleCone_gap_rate_cap m hm h
example {hk : HKTheory} {Δ : ℝ} (h : hk.hasMassGap Δ) :
    HasClassGap allPairs hk Δ := doubleConeGap_of_hasMassGap h
example {hk : HKTheory} {Δ : ℝ}
    (h : hk.hasCausallyCompleteMassGap Δ) : HasClassGap allPairs hk Δ :=
  doubleConeGap_of_hasCausallyCompleteMassGap h
example {hk : HKTheory} {Δ : ℝ} (h : Lens3.HasCollarMassGap hk Δ) :
    HasClassGap parallelClass hk Δ ∧
    (∀ ρ₀ : ℝ, HasClassGap (hullClass ρ₀) hk Δ) ∧
    (∀ K : ℝ, HasClassGap (ratioClass K) hk (ratioFactor K * Δ)) := classGap_of_collarGap h

end PhysProof.DCCollar
