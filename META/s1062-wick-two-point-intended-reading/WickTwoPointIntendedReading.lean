import PhysProof.Physics.QFT.Constructive.WickRotation
import PhysProof.Physics.QFT.Constructive.SpectralCorrelationDecay
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Physics.QFT.FreeField.FreeScalarSchwartzTie
import PhysProof.Physics.QFT.FreeField.FreeScalarComplexTimeCorrelation
import PhysProof.Util.AssertPureKernel

/-!
# The documented meaning of `WickTwoPointCompatible` is false at the free field (s1062, META)

`WickRotation.lean` declares `opaque WickTwoPointCompatible (wightman) (os) : Prop`, documented as
"`S₂(τ, x) = W₂(-iτ, x)` for `τ > 0`, the analytic continuation of the Wightman 2-point function
into Euclidean signature", and `axiom WickTwoPointCompatible.placeholder` asserting it for every
pair. The only field of `structure WickRotation` defaults to that axiom. This module is
kernel-checked evidence for owner decision `s920-ostheory-test-function-restatement`. It changes
no in-tree statement, axiom or count, and retires or relabels nothing.

## What is proved

1. **The placeholder inhabits every pair** (`wickRotation_holds`, `freeWickRotation`): `{}`
   proves `WickRotation w os` (a `Prop`: one `Prop` field) for every Wightman theory `w` and every
   `os : OSTheory`, through the default field. These two declarations carry the project axiom
   `WickTwoPointCompatible.placeholder` (disclosed; they exist to exhibit it).
   `wickRotation_iff : WickRotation w os ↔ WickTwoPointCompatible w os` is pure kernel.
2. **General schema** (`reading_iff`): for every `os : OSTheory`, every index type `X`, every
   encoding `T : X → ℝ → (ℝ⁸ → ℝ)` of the Euclidean side, every complex `W : X → ℝ → ℂ` and every
   admissibility predicate `A`, the reading `∀ x τ, A x τ → S₂(T x τ) = W x τ` holds **iff** `W`
   vanishes on `A`. Hinge: `OSTheoryCollapse.OSTheory_schwinger_eq_zero` (`S₂ ≡ 0`, s920).
3. **The Wightman side is never zero on a nonzero vector** (`re_spectralLaplaceB_pos`): for every
   Borel PVM `E`, `v ≠ 0` and `τ ≥ 0`, `0 < Re ⟨v, e^{-τ max(H, 0)} v⟩` (the in-tree
   `spectralLaplaceB`, whose heat kernel is clamped to `1` below zero energy). Hence
   `schwingerTwoPointB qft v τ = 0 ↔ v = 0` for `τ ≥ 0` (`schwingerTwoPointB_eq_zero_iff`).
4. **Field-level readings** (`ConnectedWickReading`, `FieldWickReading`): the docstring read with
   `W(α, f, τ) = schwingerTwoPointB qft v τ`, where `v = φ_α(f)Ω` or its vacuum-orthogonal part
   (informally `⟨v, e^{-τH} v⟩`). For EVERY Wightman theory, EVERY `os` and EVERY encoding `T`:
   `connectedWickReading_iff : ConnectedWickReading qft os T ↔ ¬ qft.isNontrivial` and
   `fieldWickReading_iff : FieldWickReading qft os T ↔ ∀ α f, φ_α(f)Ω = 0`.
5. **At the free field** (`not_connectedWickReading_free`,
   `docstring_meaning_refutes_placeholder`): the connected reading is false at
   `(WightmanTie.freeWightman m hm, trivialOSTheory)` for every `m > 0` and every encoding `T`, so
   the placeholder axiom with the docstring meaning would be false. It holds at the zero-field
   theory (`connectedWickReading_zeroField`), which is the degenerate model. While `OSTheory` is
   collapsed this failure is total: by `connectedWickReading_iff`, no pair with a nontrivial
   Wightman theory satisfies the reading. Only theories with `¬ isNontrivial` do, such as that
   zero-field theory.
6. **The `W` used is the honest continuation** (`freeContinuedTwoPoint_*`): for the free field,
   `FreeScalarComplexTimeCorrelation.correlation` (in-tree) is holomorphic on the open upper
   half-plane (`freeContinuedTwoPoint_analytic`) and continuous on the closed one
   (`freeContinuedTwoPoint_continuousOn`); its boundary value at real `t`
   (`freeContinuedTwoPoint_boundary_value`, from the in-tree `correlation_boundary_value`) is
   `⟨u, U(t e₀, 1) u⟩ - ⟨u, Ω⟩⟨Ω, u⟩` with
   `U = (freeWightman m hm).poincareRep` (`correlation_real_eq`); at `z = iτ`, `τ ≥ 0`, it equals
   `schwingerTwoPointB (freeWightman m hm) (centered u) τ` (`correlation_imaginary_eq`). With
   `u = φ(f)Ω`: for every `os` and every encoding `T` there is one `f` at which the legacy reading
   against this literal continuation fails at every `τ ≥ 0` (`free_literal_reading_false`).
7. **The audit's proposed fix (U49__audit-006)** is not a repair on the legacy layer:
   `auditForm_holds` (the literal form, with `∃ v`, holds at every pair through `v = 0`, `K = 0`);
   `auditFormAt_holds` (even with `v` fixed, nonzero, it holds at every pair, because a kernel's
   values on the Lebesgue-null time ray are not seen by `∫ K f`; general form
   `kernel_pinned_on_null_set`); `not_halfSpaceForm` (pinning the kernel on the open half-space
   `y₀ < x₀` instead, with `v ≠ 0`, is false at every pair: `kernel_pinned_on_open_false`).
8. **Schwartz layer (the s920 repair's setting)**: `yukawa_S₂_eq_schwingerTwoPointB` and
   `schwartzWickReading_free` show that on the free field the Schwartz-domain Euclidean two-point
   function `yukawaSchwartzTwoPoint (2πm)` equals `schwingerTwoPointB (freeWightman m hm) (R f) τ`
   for every positive-time `f` and `τ ≥ 0`, with `R` the in-tree tie map, and is strictly positive
   at the witness. `not_schwartzWickReading_yukawa_of_lt` (negative control): for `0 < M < 2πm` no
   vacuum-orthogonal `R` satisfies the same reading with `yukawaSchwartzTwoPoint M`. The reading
   discriminates the mass, not the fields: the same `R` satisfies it at the zero-field theory
   (`schwartzWickReading_zeroField`). The in-tree controls `freeScalar_schwartzTwoPointTie`,
   `not_schwartzTwoPointTie_yukawa_of_lt`, `not_schwartzTwoPointTie_zero` and
   `zeroFieldTheory_schwartzTwoPointTie` are cited, not re-proved.
9. **The all-pairs shape is false on the Schwartz layer too** (`not_forall_schwartzWickReading_free`,
   `schwartz_allPairs_reading_false`): "every Wightman theory admits a vacuum-orthogonal `R`
   satisfying the Schwartz reading against every Schwartz two-point function" fails at the
   mismatched pair `(freeWightman 1, yukawaSchwartzTwoPoint π)`. So under both discriminating
   readings tested here (legacy and Schwartz) the placeholder's all-pairs shape is false. On the
   in-tree Schwartz stand-in a matched pair succeeds (`exists_schwartzWickReading_free`), so a
   restatement whose Euclidean side contains the Yukawa two-point functions would admit
   non-degenerate matched pairs. It does not make the all-pairs axiom provable.

## What this implies for the placeholder (an inference, stated, not a Lean theorem)

For any reading `C`, the all-pairs axiom `∀ w os, C w os` is provable only if `C` holds at every
pair, and a reading that holds at every pair imposes no relation between the two sides (the
audit's form, `auditForm_holds`, is the example found here). Every non-vacuous reading tested here
fails at some pair: the field readings and the half-space form on the legacy layer (items 5 and
7), the Schwartz reading on the Schwartz layer (item 9). So a retirement with Wick-rotation content
cannot keep the all-pairs shape: it means removing the axiom itself (and, as the U49__audit-006
verdict's minimal repair already asks, the field default that lets `{}` build `WickRotation`),
then proving `WickRotation` pair by pair under a discriminating reading. The s920 restatement is
what lets such matched-pair instances be non-degenerate. This module proves the instances, not
the general implication.

## Scope (read before citing)

* The docstring meaning is not a Lean term; `ConnectedWickReading`, `FieldWickReading`,
  `AuditForm`, `AuditFormAt` and `HalfSpaceForm` are renderings chosen here, stated in full. The
  general schema `reading_iff` covers every reading of the form "legacy `S₂` of some function
  equals some complex number".
* `timePoint` is defined here (Euclidean time `τ`, spatial origin); the audit text names a
  `timePoint` that does not exist in the tree.
* The Wightman side uses the in-tree `schwingerTwoPointB`, whose kernel is clamped to `1` below
  zero energy. For the free field the clamp changes nothing on vacuum-orthogonal vectors
  (`heat_eq_schwingerTwoPointB`). For a general `WightmanTheory` the identification of the clamped
  form with `e^{-τH}` is not proved here.
* The Schwartz-layer positive control ties the vacuum and the Hamiltonian of `freeWightman`, not
  its fields: the map `R` is built from Laplace modes of the test function, exactly as in
  `FreeScalarSchwartzTie` (whose scope note applies). A field-level Wick-rotation tie on the
  Schwartz layer is not proved anywhere in the tree, nor here.
* The Schwartz layer is represented by the in-tree `SchwartzEuclideanTwoPoint` (Yukawa family);
  the type an s920 restatement would land is not fixed, so the Schwartz-layer results are about
  this stand-in. The all-pairs refutation needs only one mismatched pair, which any restated type
  containing the Yukawa two-point functions would also contain.
* `OSTheory` stays collapsed; nothing here restates it. The decision whether and how to restate
  `OSTheory` (and then `WickTwoPointCompatible`) is the owner's.
-/

set_option autoImplicit false

noncomputable section

open MeasureTheory

namespace PhysProof.S1062WickReading

open PhysProof BoseFockSpace PhysProof.Physics.QFT.Axioms

/-! ## 1. The placeholder inhabits every pair (carries the project axiom, by design) -/

section Placeholder

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **`WickRotation w os` holds for every pair.** `WickRotation` is a structure with one `Prop`
field, so it is itself a `Prop`. The empty structure instance `{}` proves it because the only
field, `twoPointCompatible`, defaults to the axiom `WickTwoPointCompatible.placeholder`
(`WickRotation.lean`). Carries that project axiom; it is stated to exhibit it, not to use it. -/
theorem wickRotation_holds (w : WightmanTheory FI H) (os : OSTheory) : WickRotation w os := {}

/-- **The structure carries exactly the opaque, nothing more** (pure kernel; no axiom used). -/
theorem wickRotation_iff (w : WightmanTheory FI H) (os : OSTheory) :
    WickRotation w os ↔ WickTwoPointCompatible w os :=
  ⟨fun h => h.twoPointCompatible, fun h => ⟨h⟩⟩

end Placeholder

/-! ## 2. The general schema on the legacy `OSTheory` -/

/-- **A reading of `S₂ = W` on the legacy layer holds iff `W` vanishes.** For every
`os : OSTheory`, every encoding `T` of the Euclidean side as a function on `ℝ⁸`, every complex
right-hand side `W` and every admissibility predicate `A`: the reading holds exactly when `W` is
zero wherever `A` holds. `S₂ ≡ 0` on every `OSTheory` (`OSTheoryCollapse`, s920). -/
theorem reading_iff {X : Type*} (os : OSTheory)
    (T : X → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) (W : X → ℝ → ℂ)
    (A : X → ℝ → Prop) :
    (∀ x τ, A x τ → ((os.schwingerFn 2 (T x τ) : ℝ) : ℂ) = W x τ) ↔
      ∀ x τ, A x τ → W x τ = 0 := by
  have h0 : ∀ g, ((os.schwingerFn 2 g : ℝ) : ℂ) = 0 := fun g => by
    rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num) g, Complex.ofReal_zero]
  constructor
  · intro h x τ hA
    rw [← h x τ hA, h0]
  · intro h x τ hA
    rw [h x τ hA, h0]

/-- **Any reading with a right-hand side nonzero somewhere on its domain is false**, on every
`OSTheory`. -/
theorem not_reading_of_ne_zero {X : Type*} (os : OSTheory)
    (T : X → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) (W : X → ℝ → ℂ)
    (A : X → ℝ → Prop) (hW : ∃ x τ, A x τ ∧ W x τ ≠ 0) :
    ¬ ∀ x τ, A x τ → ((os.schwingerFn 2 (T x τ) : ℝ) : ℂ) = W x τ := by
  rw [reading_iff]
  intro h
  obtain ⟨x, τ, hA, hne⟩ := hW
  exact hne (h x τ hA)

/-! ## 3. The Wightman side: the clamped heat form is positive on nonzero vectors -/

section Positivity

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- For `τ ≥ 0` the in-tree spectral Laplace transform is the real integral of the clamped heat
kernel `e^{-τ max(λ, 0)}` against the scalar spectral measure `μ_v`. -/
theorem spectralLaplaceB_eq_ofReal_integral (E : BorelPVM H) (v : H) {τ : ℝ} (hτ : 0 ≤ τ) :
    BorelPVM.spectralLaplaceB E v τ =
      ((∫ t, Real.exp (-τ * max t 0) ∂(BorelPVM.scalarPVMMeasureB E v) : ℝ) : ℂ) := by
  unfold BorelPVM.spectralLaplaceB
  rw [dite_eq_left hτ, BorelPVM.inner_integralBoundedB_self, ← integral_complex_ofReal]
  rfl

theorem integrable_clampedHeat (E : BorelPVM H) (v : H) {τ : ℝ} (hτ : 0 ≤ τ) :
    Integrable (fun t : ℝ => Real.exp (-τ * max t 0)) (BorelPVM.scalarPVMMeasureB E v) := by
  refine Integrable.of_bound (Continuous.aestronglyMeasurable (by fun_prop)) 1
    (Filter.Eventually.of_forall fun t => ?_)
  rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff, neg_mul, neg_nonpos]
  exact mul_nonneg hτ (le_max_right t 0)

/-- **Positivity of the Euclidean two-point form.** For every Borel PVM `E`, every `v ≠ 0` and
every `τ ≥ 0`, `0 < Re ⟨v, e^{-τ max(H, 0)} v⟩` (the in-tree clamped form; it is `⟨v, e^{-τH} v⟩`
when the spectral measure of `v` sits in `[0, ∞)`). The integrand is strictly positive and `μ_v`
has total mass `‖v‖² > 0`. -/
theorem re_spectralLaplaceB_pos (E : BorelPVM H) {v : H} (hv : v ≠ 0) {τ : ℝ} (hτ : 0 ≤ τ) :
    0 < (BorelPVM.spectralLaplaceB E v τ).re := by
  rw [spectralLaplaceB_eq_ofReal_integral E v hτ, Complex.ofReal_re,
    integral_pos_iff_support_of_nonneg (fun t => (Real.exp_pos _).le)
      (integrable_clampedHeat E v hτ)]
  have hsupp : Function.support (fun t : ℝ => Real.exp (-τ * max t 0)) = Set.univ := by
    ext t
    simp [(Real.exp_pos _).ne']
  rw [hsupp, BorelPVM.scalarPVMMeasureB_univ]
  exact ENNReal.ofReal_pos.mpr (mul_self_pos.mpr (norm_ne_zero_iff.mpr hv))

/-- The spectral Laplace transform is real. -/
theorem im_spectralLaplaceB (E : BorelPVM H) (v : H) (τ : ℝ) :
    (BorelPVM.spectralLaplaceB E v τ).im = 0 := by
  rcases le_or_gt 0 τ with hτ | hτ
  · rw [spectralLaplaceB_eq_ofReal_integral E v hτ, Complex.ofReal_im]
  · unfold BorelPVM.spectralLaplaceB
    rw [dite_eq_right (not_le.mpr hτ), Complex.zero_im]

theorem spectralLaplaceB_zero_vector (E : BorelPVM H) (τ : ℝ) :
    BorelPVM.spectralLaplaceB E 0 τ = 0 := by
  unfold BorelPVM.spectralLaplaceB
  split_ifs <;> simp

/-- At `τ = 0` the form is `‖v‖²`. -/
theorem spectralLaplaceB_zero_time (E : BorelPVM H) (v : H) :
    BorelPVM.spectralLaplaceB E v 0 = ((‖v‖ ^ 2 : ℝ) : ℂ) := by
  rw [spectralLaplaceB_eq_ofReal_integral E v le_rfl]
  congr 1
  simp only [neg_zero, zero_mul, Real.exp_zero]
  rw [integral_const, smul_eq_mul, measureReal_def, BorelPVM.scalarPVMMeasureB_univ,
    ENNReal.toReal_ofReal (by positivity)]
  ring

/-- Below Euclidean time zero the in-tree form is `0` by definition. -/
theorem spectralLaplaceB_neg_time (E : BorelPVM H) (v : H) {τ : ℝ} (hτ : τ < 0) :
    BorelPVM.spectralLaplaceB E v τ = 0 := by
  unfold BorelPVM.spectralLaplaceB
  rw [dite_eq_right (not_le.mpr hτ)]

theorem spectralLaplaceB_eq_zero_iff (E : BorelPVM H) (v : H) {τ : ℝ} (hτ : 0 ≤ τ) :
    BorelPVM.spectralLaplaceB E v τ = 0 ↔ v = 0 := by
  constructor
  · intro h
    by_contra hv
    have hpos := re_spectralLaplaceB_pos E hv hτ
    rw [h, Complex.zero_re] at hpos
    exact lt_irrefl _ hpos
  · rintro rfl
    exact spectralLaplaceB_zero_vector E τ

variable {FI : Type*} [Fintype FI] [DecidableEq FI]

/-- `schwingerTwoPointB` (`WickRotation.lean`) vanishes at `τ ≥ 0` exactly on the zero vector. -/
theorem schwingerTwoPointB_eq_zero_iff (qft : WightmanTheory FI H) (v : H) {τ : ℝ}
    (hτ : 0 ≤ τ) : schwingerTwoPointB qft v τ = 0 ↔ v = 0 :=
  spectralLaplaceB_eq_zero_iff _ v hτ

theorem re_schwingerTwoPointB_pos (qft : WightmanTheory FI H) {v : H} (hv : v ≠ 0) {τ : ℝ}
    (hτ : 0 ≤ τ) : 0 < (schwingerTwoPointB qft v τ).re :=
  re_spectralLaplaceB_pos _ hv hτ

theorem schwingerTwoPointB_zero_time (qft : WightmanTheory FI H) (v : H) :
    schwingerTwoPointB qft v 0 = ((‖v‖ ^ 2 : ℝ) : ℂ) :=
  spectralLaplaceB_zero_time _ v

/-- Control (the `v ≠ 0` hypothesis of `re_spectralLaplaceB_pos` is load-bearing): positivity
fails at the zero vector. -/
theorem not_forall_re_spectralLaplaceB_pos (E : BorelPVM H) (τ : ℝ) :
    ¬ ∀ v : H, 0 < (BorelPVM.spectralLaplaceB E v τ).re := by
  intro h
  have h0 := h 0
  rw [spectralLaplaceB_zero_vector, Complex.zero_re] at h0
  exact lt_irrefl _ h0

end Positivity

/-! ## 4. Field-level readings, for every Wightman theory and every `OSTheory` -/

section FieldReading

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- `φ_α(f) Ω`, the field applied to the vacuum, as a vector of `H`. -/
def fieldVacuum (qft : WightmanTheory FI H) (α : FI) (f : PhysProof.SchwartzSpace4) : H :=
  (qft.fieldMap α f ⟨qft.vacuum, qft.vacuum_in_domain⟩ : H)

/-- `φ_α(f) Ω - ⟨Ω, φ_α(f) Ω⟩ Ω`, its vacuum-orthogonal part. -/
def centeredField (qft : WightmanTheory FI H) (α : FI) (f : PhysProof.SchwartzSpace4) : H :=
  fieldVacuum qft α f - (inner ℂ qft.vacuum (fieldVacuum qft α f)) • qft.vacuum

theorem centeredField_eq_zero_iff (qft : WightmanTheory FI H) (α : FI)
    (f : PhysProof.SchwartzSpace4) :
    centeredField qft α f = 0 ↔ ∃ c : ℂ, fieldVacuum qft α f = c • qft.vacuum := by
  constructor
  · intro h
    exact ⟨_, sub_eq_zero.mp h⟩
  · rintro ⟨c, hc⟩
    have hΩ : inner ℂ qft.vacuum qft.vacuum = (1 : ℂ) := by
      rw [inner_self_eq_norm_sq_to_K, qft.vacuum_norm]
      norm_num
    simp only [centeredField, hc, inner_smul_right, hΩ, mul_one, sub_self]

/-- `isNontrivial` says exactly that some vacuum-orthogonal field vector is nonzero. -/
theorem isNontrivial_iff (qft : WightmanTheory FI H) :
    qft.isNontrivial ↔ ∃ α f, centeredField qft α f ≠ 0 := by
  unfold WightmanTheory.isNontrivial
  simp only [ne_eq, centeredField_eq_zero_iff]
  constructor
  · rintro ⟨α, f, h⟩
    exact ⟨α, f, fun ⟨c, hc⟩ => h ⟨c, Subtype.ext hc⟩⟩
  · rintro ⟨α, f, h⟩
    exact ⟨α, f, fun ⟨c, hc⟩ => h ⟨c, congrArg Subtype.val hc⟩⟩

/-- **The docstring reading, connected form.** For every field component `α`, test function `f`
and Euclidean time `τ > 0`, the legacy Schwinger function of the encoded test function `T α f τ`
equals `schwingerTwoPointB qft φ_α(f)Ω_c τ` (informally `⟨φ_α(f)Ω_c, e^{-τH} φ_α(f)Ω_c⟩`; the
in-tree form clamps the heat kernel below zero energy), with `φ_α(f)Ω_c` the vacuum-orthogonal
part of `φ_α(f)Ω`. The encoding `T` is left free. -/
def ConnectedWickReading (qft : WightmanTheory FI H) (os : OSTheory)
    (T : FI → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) : Prop :=
  ∀ α f τ, 0 < τ →
    ((os.schwingerFn 2 (T α f τ) : ℝ) : ℂ) = schwingerTwoPointB qft (centeredField qft α f) τ

/-- **The docstring reading, full form** (no vacuum subtraction). -/
def FieldWickReading (qft : WightmanTheory FI H) (os : OSTheory)
    (T : FI → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) : Prop :=
  ∀ α f τ, 0 < τ →
    ((os.schwingerFn 2 (T α f τ) : ℝ) : ℂ) = schwingerTwoPointB qft (fieldVacuum qft α f) τ

/-- **The connected reading holds exactly for theories that are not nontrivial**, for every
`os : OSTheory` and every encoding `T`. -/
theorem connectedWickReading_iff (qft : WightmanTheory FI H) (os : OSTheory)
    (T : FI → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ConnectedWickReading qft os T ↔ ¬ qft.isNontrivial := by
  rw [isNontrivial_iff]
  have h0 : ∀ g, ((os.schwingerFn 2 g : ℝ) : ℂ) = 0 := fun g => by
    rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num) g, Complex.ofReal_zero]
  constructor
  · rintro h ⟨α, f, hne⟩
    have h1 := h α f 1 one_pos
    rw [h0] at h1
    exact hne ((schwingerTwoPointB_eq_zero_iff qft _ zero_le_one).mp h1.symm)
  · intro h α f τ _
    push Not at h
    rw [h α f, h0]
    exact (spectralLaplaceB_zero_vector _ τ).symm

/-- **The full reading holds exactly when every field annihilates the vacuum**, for every
`os : OSTheory` and every encoding `T`. -/
theorem fieldWickReading_iff (qft : WightmanTheory FI H) (os : OSTheory)
    (T : FI → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    FieldWickReading qft os T ↔ ∀ α f, fieldVacuum qft α f = 0 := by
  have h0 : ∀ g, ((os.schwingerFn 2 g : ℝ) : ℂ) = 0 := fun g => by
    rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num) g, Complex.ofReal_zero]
  constructor
  · intro h α f
    have h1 := h α f 1 one_pos
    rw [h0] at h1
    exact (schwingerTwoPointB_eq_zero_iff qft _ zero_le_one).mp h1.symm
  · intro h α f τ _
    rw [h α f, h0]
    exact (spectralLaplaceB_zero_vector _ τ).symm

/-- A nontrivial theory has a field vector that is not zero, so the full reading fails too. -/
theorem not_fieldWickReading_of_isNontrivial (qft : WightmanTheory FI H)
    (hnt : qft.isNontrivial) (os : OSTheory)
    (T : FI → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ¬ FieldWickReading qft os T := by
  rw [fieldWickReading_iff]
  intro h
  obtain ⟨α, f, hne⟩ := (isNontrivial_iff qft).mp hnt
  apply hne
  rw [centeredField, h α f, inner_zero_right, zero_smul, sub_zero]

end FieldReading

/-! ## 5. The free field: the reading is false at `(freeWightman m hm, trivialOSTheory)` -/

section FreeField

variable (m : ℝ) (hm : 0 < m)

/-- **The documented meaning fails at the free field**, for every mass `m > 0` and every encoding
`T`, at `trivialOSTheory` (the only `OSTheory`). -/
theorem not_connectedWickReading_free
    (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ¬ ConnectedWickReading (WightmanTie.freeWightman m hm) trivialOSTheory T :=
  fun h => (connectedWickReading_iff _ _ T).mp h (WightmanTie.freeWightman_isNontrivial m hm)

/-- **The placeholder axiom with the documented meaning would be false.** Whatever encoding `T`
is chosen, the statement "every Wightman theory is compatible with every OS theory", with
compatibility read as `ConnectedWickReading`, fails at `(freeWightman 1, trivialOSTheory)`. This
is the shape of `WickTwoPointCompatible.placeholder` (at `FieldIndex = Unit`, `H : Type`). -/
theorem docstring_meaning_refutes_placeholder
    (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ¬ ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory Unit H) (os : OSTheory), ConnectedWickReading qft os T :=
  fun h => not_connectedWickReading_free 1 one_pos T
    (h (ScalarFockSpace 1 one_pos) (WightmanTie.freeWightman 1 one_pos) trivialOSTheory)

/-- **Degenerate-model control.** The connected reading holds at the zero-field theory built
from `freeWightman m hm` (same vacuum and Hamiltonian, every field zero), so the
`isNontrivial` hypothesis is what the refutation uses. -/
theorem connectedWickReading_zeroField
    (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ConnectedWickReading (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm))
      trivialOSTheory T :=
  (connectedWickReading_iff _ _ T).mpr (WightmanTie.zeroFieldTheory_not_isNontrivial _)

/-- **Control (the `τ > 0` restriction is load-bearing).** At negative Euclidean time the in-tree
`schwingerTwoPointB` is `0` by definition, so the reading restricted to `τ < 0` holds at the free
field for every encoding. -/
theorem connectedReading_negTime_free
    (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ∀ α f τ, τ < 0 → ((trivialOSTheory.schwingerFn 2 (T α f τ) : ℝ) : ℂ) =
      schwingerTwoPointB (WightmanTie.freeWightman m hm)
        (centeredField (WightmanTie.freeWightman m hm) α f) τ := by
  intro α f τ hτ
  rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero _ 2 (by norm_num), Complex.ofReal_zero]
  exact (spectralLaplaceB_neg_time _ _ hτ).symm

/-- **`WickRotation` holds at a pair at which its documented reading is false.**
`WickRotation (freeWightman m hm) trivialOSTheory` (a `Prop`) is proved by `{}` through the
placeholder axiom (disclosed), while the connected reading fails there for every encoding. -/
theorem freeWickRotation
    (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    WickRotation (WightmanTie.freeWightman m hm) trivialOSTheory ∧
      ¬ ConnectedWickReading (WightmanTie.freeWightman m hm) trivialOSTheory T :=
  ⟨{}, not_connectedWickReading_free m hm T⟩

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- `FreeScalarEuclideanDecay.centered` subtracts the vacuum component. -/
theorem centered_eq (v : ScalarFockSpace m hm) :
    FreeScalarEuclideanDecay.centered m hm v =
      v - (inner ℂ (WightmanTie.freeWightman m hm).vacuum v) •
        (WightmanTie.freeWightman m hm).vacuum := by
  change v - InnerProductSpace.rankOne ℂ (vacuum (OneParticleSpace m hm))
    (vacuum (OneParticleSpace m hm)) v = _
  rw [InnerProductSpace.rankOne_apply]
  rfl

/-- **Imaginary axis of the in-tree continuation.** `FreeScalarComplexTimeCorrelation.correlation`
at `z = iτ`, `τ ≥ 0`, is `schwingerTwoPointB (freeWightman m hm)` of the centered vector. -/
theorem correlation_imaginary_eq (u : ScalarFockSpace m hm) {τ : ℝ} (hτ : 0 ≤ τ) :
    FreeScalarComplexTimeCorrelation.correlation m hm u u ((τ : ℂ) * Complex.I) =
      schwingerTwoPointB (WightmanTie.freeWightman m hm)
        (FreeScalarEuclideanDecay.centered m hm u) τ := by
  rw [FreeScalarComplexTimeCorrelation.correlation_imaginary m hm u u τ hτ,
    FreeScalarEuclideanDecay.connected_eq_centered]
  unfold schwingerTwoPointB
  rw [WightmanTie.freeWightman_pvm_eq]
  exact SpectralCorrelationDecay.correlation_diag _ _ τ hτ

/-- **Real boundary of the in-tree continuation** is the free theory's own time-translation
coefficient, `⟨u, U(t e₀, 1) u⟩ - ⟨u, Ω⟩⟨Ω, u⟩`, with `U = (freeWightman m hm).poincareRep`. -/
theorem correlation_real_eq (u : ScalarFockSpace m hm) (t : ℝ) :
    FreeScalarComplexTimeCorrelation.correlation m hm u u (t : ℂ) =
      inner ℂ u ((WightmanTie.freeWightman m hm).poincareRep
          ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) u) -
        inner ℂ u (WightmanTie.freeWightman m hm).vacuum *
          inner ℂ (WightmanTie.freeWightman m hm).vacuum u := by
  have h := WightmanTie.freeWightman_rep_eq m hm ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))
  rw [FreeScalarComplexTimeCorrelation.correlation_real, ← h]
  rfl

/-- `φ(f)Ω` for the free field. -/
def freeFieldVacuum (f : PhysProof.SchwartzSpace4) : ScalarFockSpace m hm :=
  fieldVacuum (WightmanTie.freeWightman m hm) () f

/-- **The free field's Wightman two-point coefficient, continued**: `z ↦` the in-tree
`correlation` of `φ(f)Ω` with itself. -/
def freeContinuedTwoPoint (f : PhysProof.SchwartzSpace4) (z : ℂ) : ℂ :=
  FreeScalarComplexTimeCorrelation.correlation m hm (freeFieldVacuum m hm f)
    (freeFieldVacuum m hm f) z

/-- It is holomorphic on the open upper half-plane (in-tree `analyticOnNhd_correlation`). -/
theorem freeContinuedTwoPoint_analytic (f : PhysProof.SchwartzSpace4) :
    AnalyticOnNhd ℂ (freeContinuedTwoPoint m hm f) {z : ℂ | 0 < z.im} :=
  FreeScalarComplexTimeCorrelation.analyticOnNhd_correlation m hm _ _

/-- Its real boundary is the connected Wightman coefficient of `freeWightman m hm`. -/
theorem freeContinuedTwoPoint_real (f : PhysProof.SchwartzSpace4) (t : ℝ) :
    freeContinuedTwoPoint m hm f (t : ℂ) =
      inner ℂ (freeFieldVacuum m hm f) ((WightmanTie.freeWightman m hm).poincareRep
          ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) (freeFieldVacuum m hm f)) -
        inner ℂ (freeFieldVacuum m hm f) (WightmanTie.freeWightman m hm).vacuum *
          inner ℂ (WightmanTie.freeWightman m hm).vacuum (freeFieldVacuum m hm f) :=
  correlation_real_eq m hm _ t

/-- On the imaginary axis it is the connected `schwingerTwoPointB` of `φ(f)Ω`. -/
theorem freeContinuedTwoPoint_imaginary (f : PhysProof.SchwartzSpace4) {τ : ℝ} (hτ : 0 ≤ τ) :
    freeContinuedTwoPoint m hm f ((τ : ℂ) * Complex.I) =
      schwingerTwoPointB (WightmanTie.freeWightman m hm)
        (centeredField (WightmanTie.freeWightman m hm) () f) τ := by
  rw [freeContinuedTwoPoint, correlation_imaginary_eq m hm _ hτ, centered_eq]
  rfl

/-- It is continuous on the closed upper half-plane (in-tree `continuousOn_correlation`). -/
theorem freeContinuedTwoPoint_continuousOn (f : PhysProof.SchwartzSpace4) :
    ContinuousOn (freeContinuedTwoPoint m hm f) {z : ℂ | 0 ≤ z.im} :=
  FreeScalarComplexTimeCorrelation.continuousOn_correlation m hm _ _

/-- **Boundary value.** As `z → t` within the closed upper half-plane, the continuation tends to
the connected Wightman coefficient of `freeWightman m hm` at real time `t` (the in-tree
`correlation_boundary_value`, restated for `φ(f)Ω`). With `freeContinuedTwoPoint_analytic` and
`freeContinuedTwoPoint_imaginary` this is what "the continuation of the Wightman two-point
coefficient" means here: holomorphic inside, continuous up to the real axis, with the Wightman
coefficient as its real boundary value and `schwingerTwoPointB` on the imaginary axis. -/
theorem freeContinuedTwoPoint_boundary_value (f : PhysProof.SchwartzSpace4) (t : ℝ) :
    Filter.Tendsto (freeContinuedTwoPoint m hm f) (nhdsWithin (t : ℂ) {z : ℂ | 0 ≤ z.im})
      (nhds (inner ℂ (freeFieldVacuum m hm f) ((WightmanTie.freeWightman m hm).poincareRep
          ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C)) (freeFieldVacuum m hm f)) -
        inner ℂ (freeFieldVacuum m hm f) (WightmanTie.freeWightman m hm).vacuum *
          inner ℂ (WightmanTie.freeWightman m hm).vacuum (freeFieldVacuum m hm f))) := by
  rw [← freeContinuedTwoPoint_real m hm f t]
  exact freeContinuedTwoPoint_continuousOn m hm f _ (by simp)

/-- **The literal reading against the honest continuation fails at every Euclidean time.** For
every `os` and every encoding `T` there is a test function `f` with
`S₂(T f τ) ≠ W_free(f, iτ)` for all `τ ≥ 0`; indeed `0 < Re W_free(f, iτ)` there. -/
theorem free_literal_reading_false (os : OSTheory)
    (T : PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ∃ f : PhysProof.SchwartzSpace4, ∀ τ : ℝ, 0 ≤ τ →
      0 < (freeContinuedTwoPoint m hm f ((τ : ℂ) * Complex.I)).re ∧
        ((os.schwingerFn 2 (T f τ) : ℝ) : ℂ) ≠
          freeContinuedTwoPoint m hm f ((τ : ℂ) * Complex.I) := by
  obtain ⟨α, f, hne⟩ :=
    (isNontrivial_iff (WightmanTie.freeWightman m hm)).mp
      (WightmanTie.freeWightman_isNontrivial m hm)
  cases α
  refine ⟨f, fun τ hτ => ?_⟩
  have hpos : 0 < (freeContinuedTwoPoint m hm f ((τ : ℂ) * Complex.I)).re := by
    rw [freeContinuedTwoPoint_imaginary m hm f hτ]
    exact re_schwingerTwoPointB_pos _ hne hτ
  refine ⟨hpos, fun h => ?_⟩
  rw [← h, OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num), Complex.ofReal_zero,
    Complex.zero_re] at hpos
  exact lt_irrefl _ hpos

/-- The same, packaged as the failure of the universally quantified reading at the only
`OSTheory`. -/
theorem not_free_literal_reading
    (T : PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ¬ ∀ f τ, 0 < τ → ((trivialOSTheory.schwingerFn 2 (T f τ) : ℝ) : ℂ) =
        freeContinuedTwoPoint m hm f ((τ : ℂ) * Complex.I) := by
  intro h
  obtain ⟨f, hf⟩ := free_literal_reading_false m hm trivialOSTheory T
  exact (hf 1 zero_le_one).2 (h f 1 one_pos)

end FreeField

/-! ## 6. The audit's proposed fix (U49__audit-006) on the legacy layer -/

section Audit

/-- The Euclidean point at time `τ` and spatial origin. (The audit text names `timePoint`; no
declaration of that name exists in the tree, so it is defined here.) -/
def timePoint (τ : ℝ) : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => if j = 0 then τ else 0)

/-- The point `(timePoint τ, 0)` of `ℝ⁸` at which the audit's form evaluates the kernel. -/
def rayPoint (τ : ℝ) : EuclideanSpace ℝ (Fin (4 * 2)) :=
  combinePoints (timePoint τ) 0

def e0 : EuclideanSpace ℝ (Fin (4 * 2)) :=
  (WithLp.equiv 2 (Fin (4 * 2) → ℝ)).symm (fun i => if (i : ℕ) = 0 then 1 else 0)

def e1 : EuclideanSpace ℝ (Fin (4 * 2)) :=
  (WithLp.equiv 2 (Fin (4 * 2) → ℝ)).symm (fun i => if (i : ℕ) = 1 then 1 else 0)

theorem rayPoint_apply (τ : ℝ) (i : Fin (4 * 2)) :
    rayPoint τ i = if (i : ℕ) = 0 then τ else 0 := by
  unfold rayPoint combinePoints timePoint
  by_cases h4 : (i : ℕ) < 4
  · change (if h : (i : ℕ) < 4 then (if (⟨i, h⟩ : Fin 4) = 0 then τ else 0) else _) = _
    rw [dite_eq_left h4]
    by_cases h0 : (i : ℕ) = 0
    · rw [ite_eq_left h0, ite_eq_left (Fin.ext h0)]
    · rw [ite_eq_right h0, ite_eq_right (fun h => h0 (congrArg Fin.val h))]
  · change (if h : (i : ℕ) < 4 then _ else (0 : EuclideanSpace4) ⟨(i : ℕ) - 4, by omega⟩) = _
    rw [dite_eq_right h4, ite_eq_right (by omega)]
    rfl

theorem rayPoint_eq_smul (τ : ℝ) : rayPoint τ = τ • e0 := by
  ext i
  rw [rayPoint_apply, PiLp.smul_apply]
  change _ = τ • (if (i : ℕ) = 0 then (1 : ℝ) else 0)
  split_ifs <;> simp

theorem span_e0_ne_top : Submodule.span ℝ {e0} ≠ ⊤ := by
  intro h
  have he1 : e1 ∈ Submodule.span ℝ {e0} := h ▸ Submodule.mem_top
  obtain ⟨a, ha⟩ := Submodule.mem_span_singleton.mp he1
  have h1 := congrArg (fun x : EuclideanSpace ℝ (Fin (4 * 2)) => x ⟨1, by norm_num⟩) ha
  change a • (if ((⟨1, by norm_num⟩ : Fin (4 * 2)) : ℕ) = 0 then (1 : ℝ) else 0) =
    (if ((⟨1, by norm_num⟩ : Fin (4 * 2)) : ℕ) = 1 then (1 : ℝ) else 0) at h1
  norm_num at h1

/-- **The audit's evaluation ray is Lebesgue-null in `ℝ⁸`** (it lies in a line). -/
theorem volume_range_rayPoint : volume (Set.range rayPoint) = 0 := by
  refine measure_mono_null (fun p hp => ?_)
    (Measure.addHaar_submodule volume _ span_e0_ne_top)
  obtain ⟨τ, rfl⟩ := hp
  rw [rayPoint_eq_smul]
  exact Submodule.mem_span_singleton.mpr ⟨τ, rfl⟩

/-- **A kernel can be pinned arbitrarily on a null set**, on every `OSTheory`: for every
Lebesgue-null `N ⊆ ℝ⁸` and every `g`, some `K` represents `S₂` (`S₂ f = ∫ K f` for every `f`)
and equals `g` on `N`. -/
theorem kernel_pinned_on_null_set (os : OSTheory) (N : Set (EuclideanSpace ℝ (Fin (4 * 2))))
    (hN : volume N = 0) (g : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ) :
    ∃ K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = ∫ p, K p * f p) ∧
      ∀ p ∈ N, K p = g p := by
  refine ⟨N.indicator g, fun f => ?_, fun p hp => Set.indicator_of_mem hp g⟩
  rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num)]
  have hc : ∀ᵐ p ∂(volume : Measure (EuclideanSpace ℝ (Fin (4 * 2)))), p ∉ N :=
    measure_eq_zero_iff_ae_notMem.mp hN
  have h0 : (fun p => N.indicator g p * f p) =ᵐ[volume] fun _ => (0 : ℝ) := by
    filter_upwards [hc] with p hp
    rw [Set.indicator_of_notMem hp, zero_mul]
  rw [integral_congr_ae h0, integral_zero]

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The audit's proposed definition, verbatim up to `timePoint`** (U49__audit-006,
`META/audit-2026-09-03/raw/findings/U49__audit.jsonl`): some kernel `K` represents `S₂` and,
for some `v : H`, its values on the time ray are `schwingerTwoPointB qft v τ`. -/
def AuditForm (qft : WightmanTheory FI H) (os : OSTheory) : Prop :=
  ∃ K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    ∃ v : H, ∀ τ : ℝ, 0 ≤ τ →
      ((K (combinePoints (timePoint τ) 0) : ℝ) : ℂ) = schwingerTwoPointB qft v τ

/-- The audit's form with the vector `v` fixed in advance. -/
def AuditFormAt (qft : WightmanTheory FI H) (os : OSTheory) (v : H) : Prop :=
  ∃ K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    ∀ τ : ℝ, 0 ≤ τ →
      ((K (combinePoints (timePoint τ) 0) : ℝ) : ℂ) = schwingerTwoPointB qft v τ

/-- **The audit's form holds at every pair** (`K = 0`, `v = 0`). Replacing the opaque by it would
let the placeholder axiom be proved with no Wick-rotation content. -/
theorem auditForm_holds (qft : WightmanTheory FI H) (os : OSTheory) : AuditForm qft os := by
  refine ⟨fun _ => 0, fun f => ?_, 0, fun τ _ => ?_⟩
  · rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num)]
    simp
  · rw [Complex.ofReal_zero]
    exact (spectralLaplaceB_zero_vector _ τ).symm

/-- **Even with `v` fixed, the audit's form holds at every pair**: the kernel's values on the
null ray are invisible to `∫ K f`. -/
theorem auditFormAt_holds (qft : WightmanTheory FI H) (os : OSTheory) (v : H) :
    AuditFormAt qft os v := by
  obtain ⟨K, hK, hKN⟩ := kernel_pinned_on_null_set os (Set.range rayPoint) volume_range_rayPoint
    (fun p => (schwingerTwoPointB qft v (p ⟨0, by norm_num⟩)).re)
  refine ⟨K, hK, fun τ _ => ?_⟩
  change ((K (rayPoint τ) : ℝ) : ℂ) = _
  rw [hKN _ ⟨τ, rfl⟩]
  simp only
  rw [rayPoint_apply]
  simp only [ite_true]
  apply Complex.ext
  · rw [Complex.ofReal_re]
  · rw [Complex.ofReal_im]
    exact (im_spectralLaplaceB _ v τ).symm

/-- At the free field with a nonzero vacuum-orthogonal field vector: the audit's form holds at
`(freeWightman m hm, trivialOSTheory)` with pinned values that are strictly positive at every
`τ ≥ 0`, while `S₂ ≡ 0` there. -/
theorem auditFormAt_free_positive (m : ℝ) (hm : 0 < m) :
    ∃ v : ScalarFockSpace m hm, v ≠ 0 ∧
      AuditFormAt (WightmanTie.freeWightman m hm) trivialOSTheory v ∧
      ∀ τ : ℝ, 0 ≤ τ → 0 < (schwingerTwoPointB (WightmanTie.freeWightman m hm) v τ).re := by
  obtain ⟨α, f, hne⟩ :=
    (isNontrivial_iff (WightmanTie.freeWightman m hm)).mp
      (WightmanTie.freeWightman_isNontrivial m hm)
  exact ⟨_, hne, auditFormAt_holds _ _ _, fun τ hτ => re_schwingerTwoPointB_pos _ hne hτ⟩

/-! ### Pinning the kernel on a set of positive measure is false -/

/-- **A kernel cannot be pinned to a continuous nonzero function on an open set**, on any
`OSTheory`. With `U` open, `g` continuous and `g p₀ ≠ 0` at some `p₀ ∈ U`, no `K` represents `S₂`
and equals `g` on `U`: integrate against the indicator of a small ball where `g` keeps its sign. -/
theorem kernel_pinned_on_open_false (os : OSTheory) {U : Set (EuclideanSpace ℝ (Fin (4 * 2)))}
    (hU : IsOpen U) {g : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ} (hg : Continuous g)
    {p₀ : EuclideanSpace ℝ (Fin (4 * 2))} (hp₀ : p₀ ∈ U) (hgp₀ : g p₀ ≠ 0) :
    ¬ ∃ K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = ∫ p, K p * f p) ∧
      ∀ p ∈ U, K p = g p := by
  have key : ∀ K' g' : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, ∫ p, K' p * f p = 0) → Continuous g' →
      (∀ p ∈ U, K' p = g' p) → 0 < g' p₀ → False := by
    intro K' g' hK' hg' hKU' hpos
    obtain ⟨r, hr, hball⟩ := Metric.isOpen_iff.mp (hU.inter (isOpen_lt continuous_const hg'))
      p₀ ⟨hp₀, hpos⟩
    have hint := hK' ((Metric.ball p₀ r).indicator fun _ => (1 : ℝ))
    have heq : (fun p => K' p * (Metric.ball p₀ r).indicator (fun _ => (1 : ℝ)) p) =
        (Metric.ball p₀ r).indicator K' := by
      ext p
      by_cases hp : p ∈ Metric.ball p₀ r
      · rw [Set.indicator_of_mem hp, Set.indicator_of_mem hp, mul_one]
      · rw [Set.indicator_of_notMem hp, Set.indicator_of_notMem hp, mul_zero]
    rw [heq, integral_indicator Metric.isOpen_ball.measurableSet,
      setIntegral_congr_fun Metric.isOpen_ball.measurableSet
        (fun p hp => hKU' p (hball hp).1)] at hint
    have hpos' : 0 < ∫ p in Metric.ball p₀ r, g' p := by
      rw [setIntegral_pos_iff_support_of_nonneg_ae
        (Filter.eventually_of_mem (self_mem_ae_restrict Metric.isOpen_ball.measurableSet)
          (fun p hp => (hball hp).2.le))
        ((hg'.continuousOn.integrableOn_compact (isCompact_closedBall p₀ r)).mono_set
          Metric.ball_subset_closedBall)]
      have hsub : Function.support g' ∩ Metric.ball p₀ r = Metric.ball p₀ r :=
        Set.inter_eq_right.mpr (fun p hp => ne_of_gt (hball hp).2)
      rw [hsub]
      exact Metric.measure_ball_pos volume p₀ hr
    linarith
  have hS : ∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = 0 :=
    OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num)
  rintro ⟨K, hK, hKU⟩
  rcases lt_or_gt_of_ne hgp₀ with hneg | hpos
  · refine key (fun p => -K p) (fun p => -g p) (fun f => ?_) hg.neg
      (fun p hp => by rw [hKU p hp]) (by linarith)
    have hneg' : (fun p => -K p * f p) = fun p => -(K p * f p) := by
      ext p
      ring
    rw [hneg', integral_neg, ← hK f, hS f, neg_zero]
  · exact key K g (fun f => by rw [← hK f, hS f]) hg hKU hpos

/-- First four coordinates of a point of `ℝ⁸`. -/
def fstPt (p : EuclideanSpace ℝ (Fin (4 * 2))) : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => p ⟨j, by omega⟩)

/-- Last four coordinates of a point of `ℝ⁸`. -/
def sndPt (p : EuclideanSpace ℝ (Fin (4 * 2))) : EuclideanSpace4 :=
  (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun j => p ⟨4 + j, by omega⟩)

theorem combinePoints_fstPt_sndPt (p : EuclideanSpace ℝ (Fin (4 * 2))) :
    combinePoints (fstPt p) (sndPt p) = p := by
  ext i
  unfold combinePoints fstPt sndPt
  by_cases h4 : (i : ℕ) < 4
  · change (if h : (i : ℕ) < 4 then p ⟨i, by omega⟩ else _) = _
    rw [dite_eq_left h4]
  · change (if h : (i : ℕ) < 4 then _ else p ⟨4 + ((i : ℕ) - 4), by omega⟩) = _
    rw [dite_eq_right h4]
    have hi : (⟨4 + ((i : ℕ) - 4), by omega⟩ : Fin (4 * 2)) = i := Fin.ext (by simp only; omega)
    rw [hi]

/-- The clamped spectral Laplace integral with the time also clamped: continuous in `τ`. -/
def clampedLaplace {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (E : BorelPVM H) (v : H) (τ : ℝ) : ℝ :=
  ∫ t, Real.exp (-max τ 0 * max t 0) ∂(BorelPVM.scalarPVMMeasureB E v)

theorem continuous_clampedLaplace {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (E : BorelPVM H) (v : H) : Continuous (clampedLaplace E v) := by
  refine continuous_of_dominated (bound := fun _ => 1)
    (fun τ => Continuous.aestronglyMeasurable (by fun_prop))
    (fun τ => Filter.Eventually.of_forall fun t => ?_) (integrable_const 1)
    (Filter.Eventually.of_forall fun t => by fun_prop)
  rw [Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff, neg_mul, neg_nonpos]
  exact mul_nonneg (le_max_right τ 0) (le_max_right t 0)

/-- The audit's form with the kernel pinned on the open half-space `y₀ < x₀` (every pair of
points with positive Euclidean time separation, any spatial positions), at fixed `v`. -/
def HalfSpaceForm (qft : WightmanTheory FI H) (os : OSTheory) (v : H) : Prop :=
  ∃ K : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ, os.schwingerFn 2 f = ∫ p, K p * f p) ∧
    ∀ x y : EuclideanSpace4, y 0 < x 0 →
      ((K (combinePoints x y) : ℝ) : ℂ) = schwingerTwoPointB qft v (x 0 - y 0)

/-- **Pinned on a set of positive measure, the audit's form is false** for every `v ≠ 0`, every
Wightman theory and every `OSTheory`. -/
theorem not_halfSpaceForm (qft : WightmanTheory FI H) (os : OSTheory) {v : H} (hv : v ≠ 0) :
    ¬ HalfSpaceForm qft os v := by
  rintro ⟨K, hK, hKxy⟩
  set E := qft.spectralMeasureH.pvm
  have hS : ∀ τ : ℝ, 0 ≤ τ → schwingerTwoPointB qft v τ = ((clampedLaplace E v τ : ℝ) : ℂ) := by
    intro τ hτ
    unfold schwingerTwoPointB clampedLaplace
    rw [spectralLaplaceB_eq_ofReal_integral _ _ hτ, max_eq_left hτ]
  let i0 : Fin (4 * 2) := ⟨0, by norm_num⟩
  let i4 : Fin (4 * 2) := ⟨4, by norm_num⟩
  let U : Set (EuclideanSpace ℝ (Fin (4 * 2))) := {p | p i4 < p i0}
  have hU : IsOpen U := isOpen_lt (PiLp.continuous_apply 2 _ i4) (PiLp.continuous_apply 2 _ i0)
  let g : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ := fun p => clampedLaplace E v (p i0 - p i4)
  have hg : Continuous g := (continuous_clampedLaplace E v).comp
    ((PiLp.continuous_apply 2 _ i0).sub (PiLp.continuous_apply 2 _ i4))
  have hfst : ∀ p : EuclideanSpace ℝ (Fin (4 * 2)), fstPt p 0 = p i0 := fun p => rfl
  have hsnd : ∀ p : EuclideanSpace ℝ (Fin (4 * 2)), sndPt p 0 = p i4 := fun p => rfl
  have hKU : ∀ p ∈ U, K p = g p := by
    intro p hp
    have hlt : sndPt p 0 < fstPt p 0 := by rw [hfst, hsnd]; exact hp
    have h := hKxy (fstPt p) (sndPt p) hlt
    rw [combinePoints_fstPt_sndPt, hS _ (by linarith), hfst, hsnd] at h
    exact_mod_cast h
  have hr0 : rayPoint 1 i0 = 1 := by
    rw [rayPoint_apply]
    simp [i0]
  have hr4 : rayPoint 1 i4 = 0 := by
    rw [rayPoint_apply]
    simp [i4]
  have hp₀ : rayPoint 1 ∈ U := by
    change rayPoint 1 i4 < rayPoint 1 i0
    rw [hr0, hr4]
    norm_num
  have hg₀ : g (rayPoint 1) ≠ 0 := by
    change clampedLaplace E v (rayPoint 1 i0 - rayPoint 1 i4) ≠ 0
    rw [hr0, hr4, sub_zero]
    have hpos := re_schwingerTwoPointB_pos qft hv zero_le_one
    rw [hS 1 zero_le_one, Complex.ofReal_re] at hpos
    exact hpos.ne'
  exact kernel_pinned_on_open_false os hU hg hp₀ hg₀ ⟨K, hK, hKU⟩

/-- Control (the `v ≠ 0` hypothesis of `not_halfSpaceForm` is load-bearing): at `v = 0` the
half-space form holds at every pair, with `K = 0`. -/
theorem halfSpaceForm_zero (qft : WightmanTheory FI H) (os : OSTheory) :
    HalfSpaceForm qft os (0 : H) := by
  refine ⟨fun _ => 0, fun f => ?_, fun x y _ => ?_⟩
  · rw [OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num)]
    simp
  · rw [Complex.ofReal_zero]
    exact (spectralLaplaceB_zero_vector _ _).symm

/-- **The dichotomy at the free field.** For a nonzero vacuum-orthogonal field vector `v` of
`freeWightman m hm`, the audit's ray form holds at `(freeWightman m hm, trivialOSTheory)` and the
half-space form fails there. -/
theorem audit_dichotomy_free (m : ℝ) (hm : 0 < m) :
    ∃ v : ScalarFockSpace m hm, v ≠ 0 ∧
      AuditFormAt (WightmanTie.freeWightman m hm) trivialOSTheory v ∧
      ¬ HalfSpaceForm (WightmanTie.freeWightman m hm) trivialOSTheory v := by
  obtain ⟨α, f, hne⟩ :=
    (isNontrivial_iff (WightmanTie.freeWightman m hm)).mp
      (WightmanTie.freeWightman_isNontrivial m hm)
  exact ⟨_, hne, auditFormAt_holds _ _ _, not_halfSpaceForm _ _ hne⟩

end Audit

/-! ## 7. The Schwartz layer: the reading holds, non-vacuously, at the free field -/

section Schwartz

local notation "𝓢₄" => PhysProof.Physics.QFT.Axioms.SchwartzSpace4

variable {FI : Type*} [Fintype FI] [DecidableEq FI]
  {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The reading on the Schwartz layer** for a map `R` from test functions to vectors: for every
positive-time `f` and `τ ≥ 0`, the Schwartz-domain Euclidean two-point function
`T.S₂(θf, f_τ)` equals `schwingerTwoPointB qft (R f) τ`. -/
def SchwartzWickReading (T : SchwartzEuclideanTwoPoint) (qft : WightmanTheory FI H)
    (R : 𝓢₄ → H) : Prop :=
  ∀ f : 𝓢₄, PositiveTimeSupported f → ∀ τ : ℝ, 0 ≤ τ →
    ((T.S₂ (timeReflect f) (timeShift τ f) : ℝ) : ℂ) = schwingerTwoPointB qft (R f) τ

variable (m : ℝ) (hm : 0 < m)

set_option allowUnsafeReducibility true in
attribute [local reducible] BoseFockSpace ScalarFockSpace

/-- **For the free field the unclamped heat element is `schwingerTwoPointB` on vectors
orthogonal to the vacuum** (their energy lies in `[2πm, ∞)`, where the clamp is inactive). -/
theorem heat_eq_schwingerTwoPointB (x : ScalarFockSpace m hm)
    (hx : inner ℂ ((WightmanTie.freeWightman m hm).vacuum) x = 0) {τ : ℝ} (hτ : 0 ≤ τ) :
    BorelPVM.offDiagIntegralB (FreeScalarSchwartzTie.freeEnergyPVM m hm)
        (fun lam => ((Real.exp (-(τ * lam)) : ℝ) : ℂ)) x x =
      schwingerTwoPointB (WightmanTie.freeWightman m hm) x τ := by
  unfold schwingerTwoPointB
  rw [BorelPVM.offDiagIntegralB_self, FreeScalarSchwartzTie.freeWightman_pvm_eq',
    spectralLaplaceB_eq_ofReal_integral _ _ hτ, ← integral_complex_ofReal]
  refine integral_congr_ae ?_
  have hae : ∀ᵐ lam ∂((FreeScalarSchwartzTie.freeEnergyPVM m hm).scalarPVMMeasureB x),
      2 * Real.pi * m ≤ lam := by
    rw [ae_iff]
    have h := FreeScalarSchwartzTie.scalarPVMMeasureB_Iio_eq_zero m hm x hx
    simp only [not_le]
    exact h
  filter_upwards [hae] with lam hlam
  have h0 : 0 ≤ lam := le_trans (by positivity) hlam
  rw [max_eq_left h0, neg_mul]

/-- **The free field's Schwartz Euclidean two-point function is `schwingerTwoPointB`**:
`yukawaSchwartzTwoPoint (2πm)` at `(θf, f_τ)` equals
`schwingerTwoPointB (freeWightman m hm) (R f) τ`, with `R` the in-tree tie map
`FreeScalarSchwartzTie.yukawaFockVector` (built from Laplace modes, not from the fields). -/
theorem yukawa_S₂_eq_schwingerTwoPointB {f : 𝓢₄} (hf : PositiveTimeSupported f)
    {τ : ℝ} (hτ : 0 ≤ τ) :
    (((yukawaSchwartzTwoPoint (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm)).S₂
        (timeReflect f) (timeShift τ f) : ℝ) : ℂ) =
      schwingerTwoPointB (WightmanTie.freeWightman m hm)
        (FreeScalarSchwartzTie.yukawaFockVector m hm f) τ := by
  rw [yukawaSchwartzTwoPoint_S₂_apply,
    ← FreeScalarSchwartzTie.offDiagIntegralB_heat_yukawaFockVector m hm hf hf hτ]
  exact heat_eq_schwingerTwoPointB m hm _
    (FreeScalarSchwartzTie.inner_vacuum_yukawaFockVector m hm f) hτ

theorem yukawaFockVector_witness_ne_zero :
    FreeScalarSchwartzTie.yukawaFockVector m hm positiveTimeWitness ≠ 0 := by
  intro h
  have h2 := FreeScalarSchwartzTie.inner_yukawaFockVector m hm positiveTimeWitness_supported
    positiveTimeWitness_supported
  have h4 : inner ℂ (FreeScalarSchwartzTie.yukawaFockVector m hm positiveTimeWitness)
      (FreeScalarSchwartzTie.yukawaFockVector m hm positiveTimeWitness) = (0 : ℂ) :=
    inner_self_eq_zero.mpr h
  rw [h4] at h2
  have hpos := yukawa_connected_variance_pos (FreeScalarSchwartzTie.yukawaMass_pos m hm)
  rw [yukawaSchwartzTwoPoint_S₁_apply, yukawaSchwartzTwoPoint_S₂_apply] at hpos
  have h3 : yukawaForm (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm)
      (timeReflect positiveTimeWitness) positiveTimeWitness = 0 := by
    exact_mod_cast h2.symm
  rw [h3] at hpos
  norm_num at hpos

/-- **Positive control on the Schwartz layer.** At the free field the Schwartz reading holds with
the in-tree tie map, and it is not vacuous: the Schwartz two-point function is strictly positive
at the witness for every `τ ≥ 0`. (Contrast `not_connectedWickReading_free` on the legacy layer.)
Scope: `R` ties the vacuum and the Hamiltonian, not the fields; the same `R` satisfies the reading
at the zero-field theory (`schwartzWickReading_zeroField`). What this reading discriminates is
the mass (`not_schwartzWickReading_yukawa_of_lt`), not the fields. -/
theorem schwartzWickReading_free :
    SchwartzWickReading
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm))
        (WightmanTie.freeWightman m hm) (FreeScalarSchwartzTie.yukawaFockVector m hm) ∧
      ∀ τ : ℝ, 0 ≤ τ →
        0 < (yukawaSchwartzTwoPoint (2 * Real.pi * m)
          (FreeScalarSchwartzTie.yukawaMass_pos m hm)).S₂ (timeReflect positiveTimeWitness)
            (timeShift τ positiveTimeWitness) := by
  refine ⟨fun f hf τ hτ => yukawa_S₂_eq_schwingerTwoPointB m hm hf hτ, fun τ hτ => ?_⟩
  have h := congrArg Complex.re
    (yukawa_S₂_eq_schwingerTwoPointB m hm positiveTimeWitness_supported hτ)
  rw [Complex.ofReal_re] at h
  rw [h]
  exact re_schwingerTwoPointB_pos _ (yukawaFockVector_witness_ne_zero m hm) hτ

/-- **The threshold mass is realized** (refutes the mutant `controls/M2MassAtThreshold.lean`):
some vacuum-orthogonal `R` satisfies the Schwartz reading for `yukawaSchwartzTwoPoint (2πm)`, so
the strict inequality `M < 2πm` in `not_schwartzWickReading_yukawa_of_lt` cannot be weakened. -/
theorem exists_schwartzWickReading_free :
    ∃ R : 𝓢₄ → ScalarFockSpace m hm,
      (∀ f, PositiveTimeSupported f →
        inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) ∧
      SchwartzWickReading
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm))
        (WightmanTie.freeWightman m hm) R :=
  ⟨FreeScalarSchwartzTie.yukawaFockVector m hm,
    fun f _ => FreeScalarSchwartzTie.inner_vacuum_yukawaFockVector m hm f,
    (schwartzWickReading_free m hm).1⟩

/-- **Negative control on the Schwartz layer.** For `0 < M < 2πm`, no map `R` whose values on
positive-time test functions are orthogonal to the vacuum satisfies the Schwartz reading for
`yukawaSchwartzTwoPoint M` at the free field. The reading pins the mass from below, as the in-tree
`not_schwartzTwoPointTie_yukawa_of_lt` does for the full tie; the decay argument is the same. -/
theorem not_schwartzWickReading_yukawa_of_lt {M : ℝ} (hM : 0 < M) (hlt : M < 2 * Real.pi * m)
    (R : 𝓢₄ → ScalarFockSpace m hm)
    (hR : ∀ f, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) :
    ¬ SchwartzWickReading (yukawaSchwartzTwoPoint M hM) (WightmanTie.freeWightman m hm) R := by
  intro hread
  have hf := positiveTimeWitness_supported
  have hx := hR _ hf
  have hnorm : ‖R positiveTimeWitness‖ ^ 2 =
      yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness := by
    have h := hread _ hf 0 le_rfl
    rw [timeShift_zero, yukawaSchwartzTwoPoint_S₂_apply, schwingerTwoPointB_zero_time] at h
    exact_mod_cast h.symm
  have hdecay : ∀ τ : ℝ, 0 ≤ τ →
      yukawaForm M hM (timeReflect positiveTimeWitness) (timeShift τ positiveTimeWitness) ≤
        Real.exp (-(τ * (2 * Real.pi * m))) *
          yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness := by
    intro τ hτ
    have h := hread _ hf τ hτ
    rw [yukawaSchwartzTwoPoint_S₂_apply, ← heat_eq_schwingerTwoPointB m hm _ hx hτ] at h
    have hb := FreeScalarSchwartzTie.heat_re_le m hm _ hx hτ
    rw [← h, Complex.ofReal_re, hnorm] at hb
    exact hb
  set M' : ℝ := (M + 2 * Real.pi * m) / 2 with hM'
  have hMM' : M < M' := by rw [hM']; linarith
  have hM'2 : 0 < 2 * Real.pi * m - M' := by rw [hM']; linarith
  set c := ∫ ξ in {ξ | yukawaDispersion M ξ < M'},
      (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M positiveTimeWitness ξ‖ ^ 2 with hc
  have hcpos : 0 < c := FreeScalarSchwartzTie.witness_setIntegral_pos hM hMM'
  set S := yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness with hS
  have key : ∀ τ : ℝ, 0 ≤ τ → c ≤ Real.exp (-((2 * Real.pi * m - M') * τ)) * S := by
    intro τ hτ
    have hboth := (FreeScalarSchwartzTie.yukawaForm_heat_ge hM hf hτ M').trans (hdecay τ hτ)
    calc c = Real.exp (M' * τ) * (Real.exp (-(M' * τ)) * c) := by
          rw [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul]
      _ ≤ Real.exp (M' * τ) * (Real.exp (-(τ * (2 * Real.pi * m))) * S) :=
          mul_le_mul_of_nonneg_left hboth (Real.exp_pos _).le
      _ = Real.exp (-((2 * Real.pi * m - M') * τ)) * S := by
          rw [← mul_assoc, ← Real.exp_add]
          congr 2
          ring
  have htend : Filter.Tendsto (fun τ : ℝ => Real.exp (-((2 * Real.pi * m - M') * τ)) * S)
      Filter.atTop (nhds 0) := by
    have h := (Real.tendsto_exp_neg_atTop_nhds_zero.comp
      (Filter.tendsto_id.const_mul_atTop hM'2)).mul_const S
    simpa only [zero_mul, Function.comp_def, id] using h
  obtain ⟨τ, hτ1, hτ2⟩ :=
    ((htend.eventually (gt_mem_nhds hcpos)).and (Filter.eventually_ge_atTop 0)).exists
  exact absurd (key τ hτ2) (not_le.mpr hτ1)

/-- The mass parameter `m` itself is refuted (`m < 2πm`). -/
theorem not_schwartzWickReading_yukawa_mass_parameter
    (R : 𝓢₄ → ScalarFockSpace m hm)
    (hR : ∀ f, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) :
    ¬ SchwartzWickReading (yukawaSchwartzTwoPoint m hm) (WightmanTie.freeWightman m hm) R :=
  not_schwartzWickReading_yukawa_of_lt m hm hm (by nlinarith [Real.pi_gt_three]) R hR

/-- **Scope control: the Schwartz reading does not see the fields.** The same tie map `R`
satisfies the Schwartz reading at the zero-field theory built from `freeWightman m hm` (same
vacuum and Hamiltonian, every field zero), which is not nontrivial. So `schwartzWickReading_free`
certifies the vacuum, the Hamiltonian and the mass, not a Wick rotation of the fields. This
mirrors the in-tree `FreeScalarSchwartzTie.zeroFieldTheory_schwartzTwoPointTie`. Contrast the
legacy-layer `connectedWickReading_iff`, which does see the fields (it holds iff the theory is not
nontrivial). -/
theorem schwartzWickReading_zeroField :
    SchwartzWickReading
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (FreeScalarSchwartzTie.yukawaMass_pos m hm))
        (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm))
        (FreeScalarSchwartzTie.yukawaFockVector m hm) ∧
      ¬ (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman m hm)).isNontrivial :=
  ⟨fun f hf τ hτ => (schwartzWickReading_free m hm).1 f hf τ hτ,
    WightmanTie.zeroFieldTheory_not_isNontrivial _⟩

/-- **Control: the hypothesis `M < 2πm` of the negative control is load-bearing**, in the kernel.
The negative control with that hypothesis dropped ("for every `M > 0`, no vacuum-orthogonal `R`
satisfies the reading") is false, refuted at `M = 2πm` by `exists_schwartzWickReading_free`. This
is the claim the compile-failure mutant `controls/M2MassAtThreshold.lean` instantiates. -/
theorem not_forall_not_schwartzWickReading_free :
    ¬ ∀ (M : ℝ) (hM : 0 < M) (R : 𝓢₄ → ScalarFockSpace m hm),
      (∀ f, PositiveTimeSupported f →
        inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) →
      ¬ SchwartzWickReading (yukawaSchwartzTwoPoint M hM) (WightmanTie.freeWightman m hm) R := by
  intro h
  obtain ⟨R, hR, hread⟩ := exists_schwartzWickReading_free m hm
  exact h _ _ R hR hread

/-- **The Schwartz reading, quantified over the Euclidean side, fails at the free field.** Not
every Yukawa two-point function admits a vacuum-orthogonal `R` satisfying the Schwartz reading
against `freeWightman m hm`: the mismatched mass `M = πm < 2πm` admits none
(`not_schwartzWickReading_yukawa_of_lt`). -/
theorem not_forall_schwartzWickReading_free :
    ¬ ∀ (M : ℝ) (hM : 0 < M), ∃ R : 𝓢₄ → ScalarFockSpace m hm,
      (∀ f, PositiveTimeSupported f →
        inner ℂ (WightmanTie.freeWightman m hm).vacuum (R f) = 0) ∧
      SchwartzWickReading (yukawaSchwartzTwoPoint M hM) (WightmanTie.freeWightman m hm) R := by
  intro h
  have hπm : 0 < Real.pi * m := mul_pos Real.pi_pos hm
  obtain ⟨R, hR, hread⟩ := h (Real.pi * m) hπm
  exact not_schwartzWickReading_yukawa_of_lt m hm hπm (by linarith) R hR hread

/-- **The placeholder's all-pairs shape is false on the Schwartz layer too.** Read compatibility
of a Wightman theory `qft` with a Schwartz-domain Euclidean two-point function `T` (the in-tree
stand-in for the s920-restated Euclidean side) as "some `R` with vacuum-orthogonal values on
positive-time test functions satisfies `SchwartzWickReading T qft R`". Then "every Wightman theory
is compatible with every `T`" is false, at `(freeWightman 1, yukawaSchwartzTwoPoint π)`. Together
with `docstring_meaning_refutes_placeholder` (legacy layer): under either discriminating reading
tested here, the all-pairs axiom is false on both layers. On this stand-in matched-pair instances
are satisfiable (`exists_schwartzWickReading_free`), but the all-pairs axiom is not a theorem.
Stated at `FieldIndex = Unit`, `H : Type`. -/
theorem schwartz_allPairs_reading_false :
    ¬ ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (qft : WightmanTheory Unit H) (T : SchwartzEuclideanTwoPoint),
        ∃ R : 𝓢₄ → H, (∀ f, PositiveTimeSupported f → inner ℂ qft.vacuum (R f) = 0) ∧
          SchwartzWickReading T qft R :=
  fun h => not_forall_schwartzWickReading_free 1 one_pos
    (fun M hM => h (ScalarFockSpace 1 one_pos) (WightmanTie.freeWightman 1 one_pos)
      (yukawaSchwartzTwoPoint M hM))

/-- **Control for mutant M1, in the kernel.** The flipped positivity claim
("`Re ⟨v, e^{-τ max(H,0)} v⟩ < 0` for every Borel PVM, `v ≠ 0`, `τ ≥ 0`") is false: at the free
field's energy PVM, the vacuum and `τ = 0` the value is `‖Ω‖² = 1`. -/
theorem flipped_positivity_false :
    ¬ ∀ (H : Type) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
        (E : BorelPVM H) (v : H), v ≠ 0 → ∀ τ : ℝ, 0 ≤ τ →
          (BorelPVM.spectralLaplaceB E v τ).re < 0 := by
  intro h
  have hv : (WightmanTie.freeWightman 1 one_pos).vacuum ≠ 0 := norm_ne_zero_iff.mp (by
    rw [(WightmanTie.freeWightman 1 one_pos).vacuum_norm]
    norm_num)
  have h1 := h (ScalarFockSpace 1 one_pos)
    (WightmanTie.freeWightman 1 one_pos).spectralMeasureH.pvm _ hv 0 le_rfl
  have h2 := re_spectralLaplaceB_pos
    (WightmanTie.freeWightman 1 one_pos).spectralMeasureH.pvm hv (le_refl (0 : ℝ))
  linarith

end Schwartz

/-! ## 8. Inline verification -/

section Checks

-- The in-tree objects this module reads.
#check @WickTwoPointCompatible.placeholder
#check @WickRotation
#check @schwingerTwoPointB
#check @OSTheoryCollapse.OSTheory_schwinger_eq_zero
#check @OSTheoryCollapse.OSTheory_eq_trivial
#check @FreeScalarComplexTimeCorrelation.correlation_imaginary
#check @FreeScalarComplexTimeCorrelation.correlation_real
#check @FreeScalarComplexTimeCorrelation.continuousOn_correlation
#check @FreeScalarComplexTimeCorrelation.correlation_boundary_value
-- In-tree Schwartz-layer controls, cited (not re-proved here).
#check @FreeScalarSchwartzTie.freeScalar_schwartzTwoPointTie
#check @FreeScalarSchwartzTie.not_schwartzTwoPointTie_yukawa_of_lt
#check @FreeScalarSchwartzTie.not_schwartzTwoPointTie_yukawa_mass_parameter
#check @not_schwartzTwoPointTie_zero
#check @FreeScalarSchwartzTie.zeroFieldTheory_schwartzTwoPointTie
#check @yukawaSchwartzTwoPoint_ne_zero

-- Target 1 on a concrete pair: the empty instance elaborates at (free field of mass 1, trivial OS).
example : WickRotation (WightmanTie.freeWightman 1 one_pos) trivialOSTheory := {}

-- Target 2 on a concrete encoding (the constant-zero test function) at mass 1.
example : ¬ ConnectedWickReading (WightmanTie.freeWightman 1 one_pos) trivialOSTheory
    (fun _ _ _ _ => 0) :=
  not_connectedWickReading_free 1 one_pos _

-- Every encoding fails for the full (non-connected) reading too.
example (T : Unit → PhysProof.SchwartzSpace4 → ℝ → (EuclideanSpace ℝ (Fin (4 * 2)) → ℝ)) :
    ¬ FieldWickReading (WightmanTie.freeWightman 2 two_pos) trivialOSTheory T :=
  not_fieldWickReading_of_isNontrivial _ (WightmanTie.freeWightman_isNontrivial 2 two_pos) _ T

-- The degenerate model satisfies it.
example : ConnectedWickReading
    (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman 1 one_pos)) trivialOSTheory
    (fun _ _ _ _ => 0) :=
  connectedWickReading_zeroField 1 one_pos _

-- The audit's form at a concrete pair, and the half-space form failing at the vacuum.
example : AuditForm (WightmanTie.freeWightman 1 one_pos) trivialOSTheory :=
  auditForm_holds _ _

example : ¬ HalfSpaceForm (WightmanTie.freeWightman 1 one_pos) trivialOSTheory
    (WightmanTie.freeWightman 1 one_pos).vacuum :=
  not_halfSpaceForm _ _ (norm_ne_zero_iff.mp (by
    rw [(WightmanTie.freeWightman 1 one_pos).vacuum_norm]
    norm_num))

-- Schwartz layer: the tie map that realizes mass `2π` fails at the mass parameter `1`.
example : ¬ SchwartzWickReading (yukawaSchwartzTwoPoint 1 one_pos)
    (WightmanTie.freeWightman 1 one_pos) (FreeScalarSchwartzTie.yukawaFockVector 1 one_pos) :=
  not_schwartzWickReading_yukawa_mass_parameter 1 one_pos _
    (fun f _ => FreeScalarSchwartzTie.inner_vacuum_yukawaFockVector 1 one_pos f)

example : SchwartzWickReading
    (yukawaSchwartzTwoPoint (2 * Real.pi * 1) (FreeScalarSchwartzTie.yukawaMass_pos 1 one_pos))
    (WightmanTie.freeWightman 1 one_pos) (FreeScalarSchwartzTie.yukawaFockVector 1 one_pos) :=
  (schwartzWickReading_free 1 one_pos).1

-- Repair round: the zero-field theory satisfies the Schwartz reading at mass `2π` (scope control).
example : SchwartzWickReading
    (yukawaSchwartzTwoPoint (2 * Real.pi * 1) (FreeScalarSchwartzTie.yukawaMass_pos 1 one_pos))
    (WightmanTie.zeroFieldTheory (WightmanTie.freeWightman 1 one_pos))
    (FreeScalarSchwartzTie.yukawaFockVector 1 one_pos) :=
  (schwartzWickReading_zeroField 1 one_pos).1

-- Repair round: at mass parameter 2 the Euclidean side `yukawaSchwartzTwoPoint (π * 2)` admits no
-- vacuum-orthogonal `R` (the mismatched pair behind `not_forall_schwartzWickReading_free`).
example (R : PhysProof.Physics.QFT.Axioms.SchwartzSpace4 → ScalarFockSpace 2 two_pos)
    (hR : ∀ f, PositiveTimeSupported f →
      inner ℂ (WightmanTie.freeWightman 2 two_pos).vacuum (R f) = 0) :
    ¬ SchwartzWickReading (yukawaSchwartzTwoPoint (Real.pi * 2) (by positivity))
      (WightmanTie.freeWightman 2 two_pos) R :=
  not_schwartzWickReading_yukawa_of_lt 2 two_pos (by positivity) (by linarith [Real.pi_pos]) R hR

end Checks

end PhysProof.S1062WickReading

-- Declarations carrying the project axiom `WickTwoPointCompatible.placeholder` (by design).
#print axioms PhysProof.S1062WickReading.wickRotation_holds
#print axioms PhysProof.S1062WickReading.freeWickRotation

-- Every other declaration: #print axioms and a pure-kernel guard.
#print axioms PhysProof.S1062WickReading.wickRotation_iff
#print axioms PhysProof.S1062WickReading.reading_iff
#print axioms PhysProof.S1062WickReading.not_reading_of_ne_zero
#print axioms PhysProof.S1062WickReading.spectralLaplaceB_eq_ofReal_integral
#print axioms PhysProof.S1062WickReading.integrable_clampedHeat
#print axioms PhysProof.S1062WickReading.re_spectralLaplaceB_pos
#print axioms PhysProof.S1062WickReading.im_spectralLaplaceB
#print axioms PhysProof.S1062WickReading.spectralLaplaceB_zero_vector
#print axioms PhysProof.S1062WickReading.spectralLaplaceB_zero_time
#print axioms PhysProof.S1062WickReading.spectralLaplaceB_neg_time
#print axioms PhysProof.S1062WickReading.spectralLaplaceB_eq_zero_iff
#print axioms PhysProof.S1062WickReading.schwingerTwoPointB_eq_zero_iff
#print axioms PhysProof.S1062WickReading.re_schwingerTwoPointB_pos
#print axioms PhysProof.S1062WickReading.schwingerTwoPointB_zero_time
#print axioms PhysProof.S1062WickReading.not_forall_re_spectralLaplaceB_pos
#print axioms PhysProof.S1062WickReading.fieldVacuum
#print axioms PhysProof.S1062WickReading.centeredField
#print axioms PhysProof.S1062WickReading.centeredField_eq_zero_iff
#print axioms PhysProof.S1062WickReading.isNontrivial_iff
#print axioms PhysProof.S1062WickReading.ConnectedWickReading
#print axioms PhysProof.S1062WickReading.FieldWickReading
#print axioms PhysProof.S1062WickReading.connectedWickReading_iff
#print axioms PhysProof.S1062WickReading.fieldWickReading_iff
#print axioms PhysProof.S1062WickReading.not_fieldWickReading_of_isNontrivial
#print axioms PhysProof.S1062WickReading.not_connectedWickReading_free
#print axioms PhysProof.S1062WickReading.connectedReading_negTime_free
#print axioms PhysProof.S1062WickReading.docstring_meaning_refutes_placeholder
#print axioms PhysProof.S1062WickReading.connectedWickReading_zeroField
#print axioms PhysProof.S1062WickReading.centered_eq
#print axioms PhysProof.S1062WickReading.correlation_imaginary_eq
#print axioms PhysProof.S1062WickReading.correlation_real_eq
#print axioms PhysProof.S1062WickReading.freeFieldVacuum
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint_analytic
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint_real
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint_imaginary
#print axioms PhysProof.S1062WickReading.free_literal_reading_false
#print axioms PhysProof.S1062WickReading.not_free_literal_reading
#print axioms PhysProof.S1062WickReading.timePoint
#print axioms PhysProof.S1062WickReading.rayPoint
#print axioms PhysProof.S1062WickReading.e0
#print axioms PhysProof.S1062WickReading.e1
#print axioms PhysProof.S1062WickReading.rayPoint_apply
#print axioms PhysProof.S1062WickReading.rayPoint_eq_smul
#print axioms PhysProof.S1062WickReading.span_e0_ne_top
#print axioms PhysProof.S1062WickReading.volume_range_rayPoint
#print axioms PhysProof.S1062WickReading.kernel_pinned_on_null_set
#print axioms PhysProof.S1062WickReading.AuditForm
#print axioms PhysProof.S1062WickReading.AuditFormAt
#print axioms PhysProof.S1062WickReading.auditForm_holds
#print axioms PhysProof.S1062WickReading.auditFormAt_holds
#print axioms PhysProof.S1062WickReading.auditFormAt_free_positive
#print axioms PhysProof.S1062WickReading.kernel_pinned_on_open_false
#print axioms PhysProof.S1062WickReading.fstPt
#print axioms PhysProof.S1062WickReading.sndPt
#print axioms PhysProof.S1062WickReading.combinePoints_fstPt_sndPt
#print axioms PhysProof.S1062WickReading.clampedLaplace
#print axioms PhysProof.S1062WickReading.continuous_clampedLaplace
#print axioms PhysProof.S1062WickReading.HalfSpaceForm
#print axioms PhysProof.S1062WickReading.not_halfSpaceForm
#print axioms PhysProof.S1062WickReading.halfSpaceForm_zero
#print axioms PhysProof.S1062WickReading.audit_dichotomy_free
#print axioms PhysProof.S1062WickReading.SchwartzWickReading
#print axioms PhysProof.S1062WickReading.heat_eq_schwingerTwoPointB
#print axioms PhysProof.S1062WickReading.yukawa_S₂_eq_schwingerTwoPointB
#print axioms PhysProof.S1062WickReading.yukawaFockVector_witness_ne_zero
#print axioms PhysProof.S1062WickReading.schwartzWickReading_free
#print axioms PhysProof.S1062WickReading.exists_schwartzWickReading_free
#print axioms PhysProof.S1062WickReading.not_schwartzWickReading_yukawa_of_lt
#print axioms PhysProof.S1062WickReading.not_schwartzWickReading_yukawa_mass_parameter
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint_continuousOn
#print axioms PhysProof.S1062WickReading.freeContinuedTwoPoint_boundary_value
#print axioms PhysProof.S1062WickReading.schwartzWickReading_zeroField
#print axioms PhysProof.S1062WickReading.not_forall_not_schwartzWickReading_free
#print axioms PhysProof.S1062WickReading.not_forall_schwartzWickReading_free
#print axioms PhysProof.S1062WickReading.schwartz_allPairs_reading_false
#print axioms PhysProof.S1062WickReading.flipped_positivity_false

assert_pure_kernel PhysProof.S1062WickReading.wickRotation_iff
assert_pure_kernel PhysProof.S1062WickReading.reading_iff
assert_pure_kernel PhysProof.S1062WickReading.not_reading_of_ne_zero
assert_pure_kernel PhysProof.S1062WickReading.spectralLaplaceB_eq_ofReal_integral
assert_pure_kernel PhysProof.S1062WickReading.integrable_clampedHeat
assert_pure_kernel PhysProof.S1062WickReading.re_spectralLaplaceB_pos
assert_pure_kernel PhysProof.S1062WickReading.im_spectralLaplaceB
assert_pure_kernel PhysProof.S1062WickReading.spectralLaplaceB_zero_vector
assert_pure_kernel PhysProof.S1062WickReading.spectralLaplaceB_zero_time
assert_pure_kernel PhysProof.S1062WickReading.spectralLaplaceB_neg_time
assert_pure_kernel PhysProof.S1062WickReading.spectralLaplaceB_eq_zero_iff
assert_pure_kernel PhysProof.S1062WickReading.schwingerTwoPointB_eq_zero_iff
assert_pure_kernel PhysProof.S1062WickReading.re_schwingerTwoPointB_pos
assert_pure_kernel PhysProof.S1062WickReading.schwingerTwoPointB_zero_time
assert_pure_kernel PhysProof.S1062WickReading.not_forall_re_spectralLaplaceB_pos
assert_pure_kernel PhysProof.S1062WickReading.fieldVacuum
assert_pure_kernel PhysProof.S1062WickReading.centeredField
assert_pure_kernel PhysProof.S1062WickReading.centeredField_eq_zero_iff
assert_pure_kernel PhysProof.S1062WickReading.isNontrivial_iff
assert_pure_kernel PhysProof.S1062WickReading.ConnectedWickReading
assert_pure_kernel PhysProof.S1062WickReading.FieldWickReading
assert_pure_kernel PhysProof.S1062WickReading.connectedWickReading_iff
assert_pure_kernel PhysProof.S1062WickReading.fieldWickReading_iff
assert_pure_kernel PhysProof.S1062WickReading.not_fieldWickReading_of_isNontrivial
assert_pure_kernel PhysProof.S1062WickReading.not_connectedWickReading_free
assert_pure_kernel PhysProof.S1062WickReading.connectedReading_negTime_free
assert_pure_kernel PhysProof.S1062WickReading.docstring_meaning_refutes_placeholder
assert_pure_kernel PhysProof.S1062WickReading.connectedWickReading_zeroField
assert_pure_kernel PhysProof.S1062WickReading.centered_eq
assert_pure_kernel PhysProof.S1062WickReading.correlation_imaginary_eq
assert_pure_kernel PhysProof.S1062WickReading.correlation_real_eq
assert_pure_kernel PhysProof.S1062WickReading.freeFieldVacuum
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint_analytic
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint_real
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint_imaginary
assert_pure_kernel PhysProof.S1062WickReading.free_literal_reading_false
assert_pure_kernel PhysProof.S1062WickReading.not_free_literal_reading
assert_pure_kernel PhysProof.S1062WickReading.timePoint
assert_pure_kernel PhysProof.S1062WickReading.rayPoint
assert_pure_kernel PhysProof.S1062WickReading.e0
assert_pure_kernel PhysProof.S1062WickReading.e1
assert_pure_kernel PhysProof.S1062WickReading.rayPoint_apply
assert_pure_kernel PhysProof.S1062WickReading.rayPoint_eq_smul
assert_pure_kernel PhysProof.S1062WickReading.span_e0_ne_top
assert_pure_kernel PhysProof.S1062WickReading.volume_range_rayPoint
assert_pure_kernel PhysProof.S1062WickReading.kernel_pinned_on_null_set
assert_pure_kernel PhysProof.S1062WickReading.AuditForm
assert_pure_kernel PhysProof.S1062WickReading.AuditFormAt
assert_pure_kernel PhysProof.S1062WickReading.auditForm_holds
assert_pure_kernel PhysProof.S1062WickReading.auditFormAt_holds
assert_pure_kernel PhysProof.S1062WickReading.auditFormAt_free_positive
assert_pure_kernel PhysProof.S1062WickReading.kernel_pinned_on_open_false
assert_pure_kernel PhysProof.S1062WickReading.fstPt
assert_pure_kernel PhysProof.S1062WickReading.sndPt
assert_pure_kernel PhysProof.S1062WickReading.combinePoints_fstPt_sndPt
assert_pure_kernel PhysProof.S1062WickReading.clampedLaplace
assert_pure_kernel PhysProof.S1062WickReading.continuous_clampedLaplace
assert_pure_kernel PhysProof.S1062WickReading.HalfSpaceForm
assert_pure_kernel PhysProof.S1062WickReading.not_halfSpaceForm
assert_pure_kernel PhysProof.S1062WickReading.halfSpaceForm_zero
assert_pure_kernel PhysProof.S1062WickReading.audit_dichotomy_free
assert_pure_kernel PhysProof.S1062WickReading.SchwartzWickReading
assert_pure_kernel PhysProof.S1062WickReading.heat_eq_schwingerTwoPointB
assert_pure_kernel PhysProof.S1062WickReading.yukawa_S₂_eq_schwingerTwoPointB
assert_pure_kernel PhysProof.S1062WickReading.yukawaFockVector_witness_ne_zero
assert_pure_kernel PhysProof.S1062WickReading.schwartzWickReading_free
assert_pure_kernel PhysProof.S1062WickReading.exists_schwartzWickReading_free
assert_pure_kernel PhysProof.S1062WickReading.not_schwartzWickReading_yukawa_of_lt
assert_pure_kernel PhysProof.S1062WickReading.not_schwartzWickReading_yukawa_mass_parameter
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint_continuousOn
assert_pure_kernel PhysProof.S1062WickReading.freeContinuedTwoPoint_boundary_value
assert_pure_kernel PhysProof.S1062WickReading.schwartzWickReading_zeroField
assert_pure_kernel PhysProof.S1062WickReading.not_forall_not_schwartzWickReading_free
assert_pure_kernel PhysProof.S1062WickReading.not_forall_schwartzWickReading_free
assert_pure_kernel PhysProof.S1062WickReading.schwartz_allPairs_reading_false
assert_pure_kernel PhysProof.S1062WickReading.flipped_positivity_false
