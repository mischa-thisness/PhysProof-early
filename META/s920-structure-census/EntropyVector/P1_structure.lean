import PhysProof.Targets.HolographicEntropyCone
set_option autoImplicit false

/-! P1: shape of `EntropyVector` itself — inhabited, not a subsingleton (for nonempty ι),
both Prop fields genuinely constrain, and the one degenerate parameter (ι empty). -/

open PhysProof.Targets.HolographicEntropyCone

/-- Q1: inhabited at EVERY index type (the zero vector). -/
def zeroEV (ι : Type*) [DecidableEq ι] : EntropyVector ι where
  S := fun _ => 0
  nonneg := fun _ => le_refl 0
  empty := rfl

/-- Q2/Q4: NOT a subsingleton for nonempty ι — the zero vector and the product-state
vector `cardModel` differ on the singleton `{i}` (entropy 0 vs 1). -/
theorem ev_not_subsingleton (ι : Type*) [DecidableEq ι] (i : ι) :
    zeroEV ι ≠ cardModel ι := by
  intro h
  have h1 : (zeroEV ι).S {i} = (cardModel ι).S {i} := by rw [h]
  simp [zeroEV, cardModel] at h1

/-- Q4: the type is in fact infinite-dimensional-ish: every nonnegative scaling of
`cardModel` is a distinct inhabitant (injective in c). -/
theorem smul_cardModel_injective (ι : Type*) [DecidableEq ι] (i : ι)
    (c d : ℝ) (hc : 0 ≤ c) (hd : 0 ≤ d)
    (h : (cardModel ι).smul c hc = (cardModel ι).smul d hd) : c = d := by
  have h1 : ((cardModel ι).smul c hc).S {i} = ((cardModel ι).smul d hd).S {i} := by rw [h]
  simpa [cardModel] using h1

/-- Q3: field `empty` constrains — the constant-1 function (nonnegative) is not the
entropy function of any `EntropyVector`. -/
theorem empty_field_constrains (ι : Type*) [DecidableEq ι] :
    ¬ ∃ E : EntropyVector ι, E.S = fun _ => (1 : ℝ) := by
  rintro ⟨E, hE⟩
  have := E.empty
  rw [hE] at this
  norm_num at this

/-- Q3: field `nonneg` constrains — a function vanishing on ∅ but negative elsewhere is
not the entropy function of any `EntropyVector` (as soon as ι is nonempty). -/
theorem nonneg_field_constrains (ι : Type*) [DecidableEq ι] (i : ι) :
    ¬ ∃ E : EntropyVector ι,
      E.S = fun A => if A = ∅ then (0 : ℝ) else -1 := by
  rintro ⟨E, hE⟩
  have h := E.nonneg {i}
  rw [hE] at h
  simp at h
  norm_num at h

/-- The single degenerate parameter: with no parties (ι empty) the only subsystem is ∅,
so `EntropyVector` is a subsingleton. Physically correct (no regions, no entropies);
nothing in the library instantiates ι empty. -/
theorem subsingleton_of_isEmpty (ι : Type*) [DecidableEq ι] [IsEmpty ι]
    (E₁ E₂ : EntropyVector ι) : E₁ = E₂ := by
  obtain ⟨S₁, n₁, e₁⟩ := E₁
  obtain ⟨S₂, n₂, e₂⟩ := E₂
  have : S₁ = S₂ := by
    funext A
    rw [Finset.eq_empty_of_isEmpty A, e₁, e₂]
  subst this
  rfl

#print axioms zeroEV
#print axioms ev_not_subsingleton
#print axioms smul_cardModel_injective
#print axioms empty_field_constrains
#print axioms nonneg_field_constrains
#print axioms subsingleton_of_isEmpty
