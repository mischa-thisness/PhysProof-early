import PhysProof.Axioms.MathLibDebt

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `ArisesFromOrthogonalizingEvolution` and
# `margolus_levitin_action_lower_bound_axiom`

The pair is one specification: an uninterpreted predicate plus an axiom that says
"every (E, τ) the predicate accepts, with E, τ > 0, has E·τ ≥ c". Its consistency is by
construction (interpret the predicate as the threshold itself, or as `False`), and it is
not provable without the axiom (interpret the predicate as `True` and the s801 tripwire
refutes it). Neither the predicate nor the axiom mentions a Hilbert space, Hamiltonian,
state or evolution, so the axiom carries no Margolus–Levitin content beyond its own
inequality: whatever reads the predicate decides what it means.

The models are stated over a copy of the structure parameterised by the predicate, since
an `axiom` constant cannot be instantiated.
-/

namespace S919ML

open PhysProof.Axioms

/-- Exact-statement ties. -/
example : type_of% @ArisesFromOrthogonalizingEvolution = (ℝ → ℝ → Prop) := rfl

example : type_of% @margolus_levitin_action_lower_bound_axiom =
    ∀ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds := rfl

/-- The structure with the uninterpreted predicate made a parameter. -/
structure OE (P : ℝ → ℝ → Prop) where
  E : ℝ
  τ : ℝ
  E_pos : 0 < E
  τ_pos : 0 < τ
  arises : P E τ

/-- The axiom's statement for a given reading `P` of the predicate. -/
def MLFor (P : ℝ → ℝ → Prop) : Prop :=
  ∀ e : OE P, e.E * e.τ ≥ piHbarHalfJouleSeconds

/-- The real structure is literally `OE ArisesFromOrthogonalizingEvolution`: the live axiom
is equivalent to `MLFor ArisesFromOrthogonalizingEvolution`. -/
theorem live_axiom_iff :
    (∀ e : OrthogonalizingEvolution,
        e.meanEnergyJoules * e.durationSeconds ≥ piHbarHalfJouleSeconds)
      ↔ MLFor ArisesFromOrthogonalizingEvolution := by
  constructor
  · intro h e
    exact h ⟨e.E, e.τ, e.E_pos, e.τ_pos, e.arises⟩
  · intro h e
    exact h ⟨e.meanEnergyJoules, e.durationSeconds, e.meanEnergyJoules_pos,
      e.durationSeconds_pos, e.arises⟩

/-- Model 1 (consistency): read the predicate as the threshold itself. -/
theorem ml_holds_threshold_reading :
    MLFor (fun E τ => piHbarHalfJouleSeconds ≤ E * τ) :=
  fun e => e.arises

/-- Model 2 (consistency, vacuous): read the predicate as `False`. -/
theorem ml_holds_false_reading : MLFor (fun _ _ => False) :=
  fun e => e.arises.elim

/-- Model 3 (non-provability): read the predicate as `True` — the axiom's statement is false. -/
theorem ml_fails_true_reading : ¬ MLFor (fun _ _ => True) := by
  intro h
  apply PhysProof.Axioms.margolus_levitin_bare_positivity_yields_false
  intro E τ hE hτ
  exact h ⟨E, τ, hE, hτ, trivial⟩

/-- Any sub-predicate of a model is a model. -/
theorem ml_mono {P Q : ℝ → ℝ → Prop} (hPQ : ∀ E τ, P E τ → Q E τ) (hQ : MLFor Q) : MLFor P :=
  fun e => hQ ⟨e.E, e.τ, e.E_pos, e.τ_pos, hPQ _ _ e.arises⟩

/-! ## The constant is rounded the wrong way

`π ℏ / 2 = h / 4`, and since the 2019 SI redefinition `h = 6.62607015 × 10⁻³⁴ J·s` exactly
(the value `PhysProof/Physics/CondensedMatter/JosephsonRelation.lean` already uses). So the
true Margolus–Levitin floor is `1.6565175375 × 10⁻³⁴ J·s`, while
`piHbarHalfJouleSeconds = 1.6566 × 10⁻³⁴ J·s` is LARGER. The ML bound is attained (the
two-level gate of Margolus–Levitin 1998 §3, cited by the consumer docstring in
`Foundations/InformationThermodynamics/MargolusLevitin.lean`: `⟨E⟩ = (E₁ − E₀)/2`,
`τ = π ℏ / (E₁ − E₀)`, so `⟨E⟩ τ = π ℏ / 2` exactly). Under the predicate's documented
meaning that evolution arises, and the axiom then fails at it. -/

/-- `π ℏ / 2 = h / 4` in SI units with the exact 2019 value of `h`. -/
noncomputable def piHbarHalfSI : ℝ := (662607015 / 10 ^ 8 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) / 4

theorem piHbarHalfSI_lt_constant : piHbarHalfSI < piHbarHalfJouleSeconds := by
  unfold piHbarHalfSI piHbarHalfJouleSeconds
  have h : (0 : ℝ) < (10 : ℝ) ^ (-34 : ℤ) := by positivity
  nlinarith [h]

/-- Any reading of the predicate that accepts one saturating evolution falsifies the
axiom's statement. -/
theorem ml_fails_if_saturating_pair_arises (P : ℝ → ℝ → Prop) (E τ : ℝ) (hE : 0 < E)
    (hτ : 0 < τ) (hsat : E * τ = piHbarHalfSI) (hP : P E τ) : ¬ MLFor P := by
  intro h
  have h1 := h ⟨E, τ, hE, hτ, hP⟩
  have h2 := piHbarHalfSI_lt_constant
  simp only at h1
  linarith

/-- Live form: the axiom, as stated, says no ML-saturating evolution arises — contradicting
the attainment of the Margolus–Levitin bound. (Closure includes the axiom by design.) -/
theorem live_axiom_forbids_saturation (E τ : ℝ) (hE : 0 < E) (hτ : 0 < τ)
    (hsat : E * τ = piHbarHalfSI) : ¬ ArisesFromOrthogonalizingEvolution E τ := by
  intro hP
  have h1 := margolus_levitin_action_lower_bound_axiom ⟨E, τ, hE, hτ, hP⟩
  have h2 := piHbarHalfSI_lt_constant
  simp only at h1
  linarith

/-- Concretely: a 1 J mean-energy two-level gate orthogonalizing in `h/4` seconds. -/
theorem live_axiom_forbids_one_joule_gate :
    ¬ ArisesFromOrthogonalizingEvolution 1 piHbarHalfSI := by
  have hpos : (0 : ℝ) < piHbarHalfSI := by unfold piHbarHalfSI; positivity
  exact live_axiom_forbids_saturation 1 piHbarHalfSI one_pos hpos (one_mul _)

/-- Nothing in the environment produces the predicate: within this probe's imports, the
only way to obtain an `OrthogonalizingEvolution` is to already hold an `arises` proof. So
every consumer theorem quantifies over an unconstructible type. This is the s904 census
verdict, restated; it is not a kernel fact (absence of producers is not provable). -/
example (e : OrthogonalizingEvolution) :
    ArisesFromOrthogonalizingEvolution e.meanEnergyJoules e.durationSeconds := e.arises

end S919ML

#print axioms S919ML.live_axiom_iff
#print axioms S919ML.ml_holds_threshold_reading
#print axioms S919ML.ml_holds_false_reading
#print axioms S919ML.ml_fails_true_reading
#print axioms S919ML.ml_mono
#print axioms S919ML.piHbarHalfSI_lt_constant
#print axioms S919ML.ml_fails_if_saturating_pair_arises
#print axioms S919ML.live_axiom_forbids_saturation
#print axioms S919ML.live_axiom_forbids_one_joule_gate
