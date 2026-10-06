import PhysProof.Targets.YangMillsMassGap
set_option autoImplicit false

/-!
# s919 axiom sweep (qft-axioms): the action inputs of
`constructive_yang_mills_existence_axiom` are decorative

`hasClassicalLimit qft S D` (WightmanAxioms.lean:1042) is
`boundedBelow S ∧ minimizer S ∧ nontrivial S ∧ schwingerDysonCondition qft D`.
The first three ARE the axiom's hypotheses `hBoundedBelow hMinimizer hNontrivial`
(s856). The fourth (s904) asks, for each index `i` and test functions `f g`, for the
Schwartz representative `Df` of `D f` (supplied by `hEL.2`) with
`⟨Ω, φ_i(Df) φ_i(g) Ω⟩ = 0`. That holds for EVERY `D` as soon as the theory's
diagonal two-point function vanishes identically.

`WightmanTheory` has no hermiticity field (`φ(f)* ⊇ φ(f̄)`), so the vanishing is
not excluded by nontriviality: the creation-only free field `φ(f) := a†(f̃)` on the
finite-particle Fock domain is nontrivial (`a†(f̃)Ω` is a one-particle vector), local
(creation operators commute), covariant, has the free field's gap, and has
`⟨Ω, a†a†Ω⟩ = 0`.

`clay_of_vanishing_twoPoint` (pure kernel) shows: one nontrivial gapped Wightman
theory on `yangMillsFieldContent G` with vanishing diagonal two-point function
discharges the axiom's conclusion for ALL admissible `(S, D, hEL)` at once. So,
modulo the existence of such a theory, the axiom says nothing about the action, the
Euler–Lagrange operator or (beyond `lieDim G`, which s918/s647 record as
group-independent) the gauge group.
-/

open PhysProof

namespace S919QFT

universe u

/-- A nontrivial gapped Wightman theory on the Yang–Mills field content whose diagonal
two-point function vanishes identically. -/
def ExistsVanishingTwoPointTheory (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] : Prop :=
  ∃ (H : Type) (_ : NormedAddCommGroup H) (_ : InnerProductSpace ℂ H)
    (_ : CompleteSpace H) (qft : WightmanTheory (yangMillsFieldContent G) H),
    qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
    ∀ (i : yangMillsFieldContent G) (f g : SchwartzSpace4),
      @inner ℂ H _ qft.vacuum
        (qft.fieldMap i f (qft.fieldMap i g ⟨qft.vacuum, qft.vacuum_in_domain⟩) : H) = 0

theorem clay_of_vanishing_twoPoint (G : Type u) [TopologicalSpace G] [Group G]
    [CompactSimpleLieGroup G] (hex : ExistsVanishingTwoPointTheory G)
    (classicalAction : (MinkowskiSpace → ℝ) → ℝ)
    (eulerLagrangeOp : (MinkowskiSpace → ℝ) → MinkowskiSpace → ℝ)
    (hEL : IsEulerLagrangeOpOf classicalAction eulerLagrangeOp)
    (hBoundedBelow : ∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, classicalAction φ ≥ C)
    (hMinimizer : ∃ φ₀ : MinkowskiSpace → ℝ,
      ∀ φ : MinkowskiSpace → ℝ, classicalAction φ₀ ≤ classicalAction φ)
    (hNontrivial : ∃ φ : MinkowskiSpace → ℝ, classicalAction φ ≠ 0) :
    ∃ (H_space : Type)
      (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧
      (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ∧
      qft.hasClassicalLimit classicalAction eulerLagrangeOp := by
  obtain ⟨H, i1, i2, i3, qft, hnt, hgap, hW⟩ := hex
  refine ⟨H, i1, i2, i3, qft, hnt, hgap, hBoundedBelow, hMinimizer, hNontrivial, ?_⟩
  dsimp only [schwingerDysonCondition]
  intro i f g
  obtain ⟨Df, hDf⟩ := hEL.2 f
  exact ⟨Df, hDf, hW i Df g⟩

/-- Exact-statement anchor: a family of vanishing-two-point theories inhabits the
axiom's full type (universe `u`), with the action data never consulted. -/
example (hall : ∀ (G : Type u) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G],
      ExistsVanishingTwoPointTheory G) :
    type_of% @PhysProof.constructive_yang_mills_existence_axiom.{u} :=
  fun G _ _ _ S D hEL hB hM hN => clay_of_vanishing_twoPoint G (hall G) S D hEL hB hM hN

/-- Non-vacuity of the hypotheses: the constant action `1` with Euler–Lagrange
operator `0` satisfies all four (in-tree `isEulerLagrangeOpOf_const`). -/
example : IsEulerLagrangeOpOf (fun _ => (1 : ℝ)) (fun _ _ => 0) ∧
    (∃ C : ℝ, ∀ φ : MinkowskiSpace → ℝ, (fun _ => (1 : ℝ)) φ ≥ C) ∧
    (∃ φ₀ : MinkowskiSpace → ℝ, ∀ φ : MinkowskiSpace → ℝ,
      (fun _ => (1 : ℝ)) φ₀ ≤ (fun _ => (1 : ℝ)) φ) ∧
    (∃ φ : MinkowskiSpace → ℝ, (fun _ => (1 : ℝ)) φ ≠ 0) :=
  ⟨isEulerLagrangeOpOf_const 1, ⟨1, fun _ => le_rfl⟩, ⟨0, fun _ => le_rfl⟩,
   ⟨0, one_ne_zero⟩⟩

#print axioms clay_of_vanishing_twoPoint

end S919QFT
