import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062 RQ-6 controls: the OS Hilbert space of an `OSTheory` is one point, and time translation
# does not descend for `pointReflectionPositive`

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-6
(`s919-restate-os-hamiltonian`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5).
RQ-6 proposes replacing the bare-endofunction marker `ReflPos.OSHamiltonian_axiom` with a
generator object: an operator `H` on `ReflPos.OSHilbertSpace rp` that is self-adjoint,
non-negative and generates the OS time semigroup. This file checks two things such a
restatement would meet, on the in-tree definitions themselves. It changes no in-tree statement.

## What is proved

* **Part A (any `rp : ReflPos.ReflectionPositive`).** `subsingleton_iff`:
  `OSHilbertSpace rp` is a subsingleton **iff** `osForm rp f f = 0` (i.e. `S₂(θ f, f) = 0`) for
  every positive-time `f`. The hinge is `osEmbed_eq_iff`: two positive-time functions have the
  same image in the completion iff the reflected form vanishes on their difference (the
  completion map is injective on the T0 separation quotient). `osHilbertSpace_nonempty`: the
  space always has the class of `0`.
* **Part B (every `os : OSTheory`).** `OSTheory.toReflectionPositive` has `S₂ ≡ 0`
  (`toReflectionPositive_S₂_eq_zero`, from the in-tree `OSTheoryCollapse.OSTheory_schwinger_eq_zero`),
  so `OS_HilbertSpace os` is a single point (`OS_HilbertSpace_subsingleton`,
  `OS_HilbertSpace_eq_singleton`), every endofunction of it is `id`
  (`OS_HilbertSpace_endo_eq_id`), and in particular `OS_timeSemigroup os τ = id` for every `τ`
  (`OS_timeSemigroup_eq_id`). So any operator a restatement defines on this same type, the
  RQ-6 generator `H` included, is the identity of a one-point space (with any additive
  structure, also its zero map). The one point is the zero vector: with the norm Mathlib puts
  on the completion of the OS seminorm, every vector has norm `0`
  (`OS_HilbertSpace_norm_eq_zero`), so the space has no unit vector
  (`OS_HilbertSpace_no_unit_vector`) and carries no normalized state, a vacuum included. A restatement on a different carrier built from
  `os.toReflectionPositive` (a complexification, a domain subtype) is not covered by these
  theorems, although it would be fed the same `S₂ ≡ 0`.
* **Part C (`ReflPos.pointReflectionPositive`).** On positive-time functions its reflected form is
  `B(f, g) = f p · g p` with `p = (1, 0, 0, 0)` (`osForm_point`). The indicator of
  `(1/2, 0, 0, 0)` is null (`halfIndicator_null`), and its time translate by `1/2` (the
  in-tree `timeTranslateOnPositiveTime`, the map `OS_timeSemigroup` lifts) is the indicator of
  `p`, with `B = 1` (`halfIndicator_translate_form`). Hence no function at all on
  `OSHilbertSpace pointReflectionPositive` intertwines `T_{1/2}` with the canonical map
  (`point_not_descends_half`). The exact range is `point_descends_iff`: for `τ ≥ 0`, `T_τ`
  descends iff `τ = 0 ∨ 1 ≤ τ`. So the failure is EXISTENTIAL in `τ`: it happens exactly for
  `0 < τ < 1`; for `τ ≥ 1` every translate is null and the zero map descends.
* **Part D (what makes descent work).** `descends_iff`: a linear `T` descends to
  `OSHilbertSpace rp` (as a bare function) iff it maps null vectors to null vectors.
  `descends_of_invariant`: if `rp.S₂` is invariant under simultaneous time translation of
  both arguments (`TimeTranslationInvariant`), then every `T_τ`, `τ ≥ 0`, descends. The proof
  is the in-tree OS key reduction `B(T_τ f, T_τ f) = B(f, T_{2τ} f)` (re-proved here for a
  general `rp`) plus Cauchy–Schwarz; no bound is used. `point_not_invariant`:
  `pointReflectionPositive` is not invariant.
* **Controls.** `not_forall_subsingleton` (the naive "every `OSHilbertSpace rp` is one point"
  is false; `pointReflectionPositive` is the counterexample), `point_nontrivial`,
  `point_ne_toReflectionPositive` (the failing input is not in the image of
  `OSTheory.toReflectionPositive`), `point_has_unit_vector` (on `pointReflectionPositive` the
  same completion norm has a unit vector, so the no-state theorem is not an artifact of the
  construction). Mutants under `controls/`.

## What is NOT proved

* Nothing here constructs or restates the OS Hamiltonian; RQ-6 stays open.
* `Descends` asks only for a bare function. `descends_of_invariant` gives some map on the
  completion, built by choice in `descends_iff` (the induced map on the image of `osEmbed`,
  `id` off it); it is not claimed linear or continuous, and no bounded extension is proved.
  Such an extension needs a contraction bound (in-tree: `OS_contraction_property`, from OS
  temperedness), which is not used or proved here.
* No nonzero `ReflectionPositive` satisfying `TimeTranslationInvariant` is exhibited. The only
  in-tree inputs known to satisfy it have `S₂ ≡ 0` (`OSTheory.toReflectionPositive`, by
  `OS_S2_timeTranslation_invariance` or by `S₂ ≡ 0`). Whether invariance on ALL functions
  `ℝ⁴ → ℝ` (no test-function domain) forces a degenerate form, as it does for a single
  linear functional (`OSTheoryCollapse.linear_invariant_zero`), is open. Nonzero invariant
  reflection-positive forms exist in the Schwartz prototype: see
  `SchwartzDescentPointer.lean` (`timeKernelForm`, `osTimeTranslate`).
* `pointReflectionPositive` is a rank-one toy (one-dimensional per the in-tree docstring;
  this file proves only that its OS space has two distinct points, `point_nontrivial`), not
  the Schwinger function of any field.
-/

noncomputable section

namespace PhysProof.S1062RQ6

open ReflPos

/-! ## Part A: the OS Hilbert space through a type synonym -/

/-- Type synonym for the positive-time functions carrying the OS seminorm of `rp` as its only
instance, so that the subtype topology of `positiveTimeTestFunctions` (from the product
topology on `ℝ⁴ → ℝ`) cannot be picked up instead. -/
def OSPre (_rp : ReflectionPositive) : Type := positiveTimeTestFunctions

/-- The OS seminorm `‖f‖ = √(S₂(θ f, f))` on the synonym (the in-tree, unregistered
`osSeminormedAddCommGroup rp`). -/
instance instSeminormedAddCommGroupOSPre (rp : ReflectionPositive) :
    SeminormedAddCommGroup (OSPre rp) :=
  osSeminormedAddCommGroup rp

/-- `OSHilbertSpace rp` is, definitionally, the completion of the separation quotient of the
synonym. -/
theorem osHilbertSpace_eq (rp : ReflectionPositive) :
    OSHilbertSpace rp = UniformSpace.Completion (SeparationQuotient (OSPre rp)) := rfl

/-- The identity map into the synonym. -/
def toPre (rp : ReflectionPositive) (f : positiveTimeTestFunctions) : OSPre rp := f

/-- The canonical map `f ↦ [f]` from positive-time functions into `OSHilbertSpace rp`
(class in the separation quotient, then the completion embedding). -/
def osEmbed (rp : ReflectionPositive) (f : positiveTimeTestFunctions) : OSHilbertSpace rp :=
  ((SeparationQuotient.mk (toPre rp f) : SeparationQuotient (OSPre rp)) :
    UniformSpace.Completion (SeparationQuotient (OSPre rp)))

/-- The OS seminorm is `√(S₂(θ f, f))`, definitionally. -/
theorem norm_osPre (rp : ReflectionPositive) (f : OSPre rp) :
    ‖f‖ = Real.sqrt (osForm rp f f) := rfl

/-- **Hinge.** Two positive-time functions have the same image in `OSHilbertSpace rp` iff the
reflected form vanishes on their difference. -/
theorem osEmbed_eq_iff (rp : ReflectionPositive) (f g : positiveTimeTestFunctions) :
    osEmbed rp f = osEmbed rp g ↔ osForm rp (f - g) (f - g) = 0 := by
  have h1 : osEmbed rp f = osEmbed rp g ↔
      (SeparationQuotient.mk (toPre rp f) : SeparationQuotient (OSPre rp)) =
        SeparationQuotient.mk (toPre rp g) :=
    (UniformSpace.Completion.coe_injective _).eq_iff
  rw [h1, SeparationQuotient.mk_eq_mk, Metric.inseparable_iff, dist_eq_norm, norm_osPre]
  exact Real.sqrt_eq_zero (osForm_nonneg rp _)

/-- A positive-time function is sent to the class of `0` iff it is null. -/
theorem osEmbed_eq_zero_iff (rp : ReflectionPositive) (f : positiveTimeTestFunctions) :
    osEmbed rp f = osEmbed rp 0 ↔ osForm rp f f = 0 := by
  rw [osEmbed_eq_iff, sub_zero]

/-- Density: two points of the completion are equal as soon as the canonical map identifies
every pair of positive-time functions. -/
theorem eq_of_osEmbed_eq (rp : ReflectionPositive)
    (x y : UniformSpace.Completion (SeparationQuotient (OSPre rp)))
    (h : ∀ f g : positiveTimeTestFunctions, osEmbed rp f = osEmbed rp g) : x = y := by
  refine UniformSpace.Completion.induction_on₂ x y
    (isClosed_eq continuous_fst continuous_snd) (fun a b => ?_)
  obtain ⟨f, rfl⟩ := SeparationQuotient.surjective_mk a
  obtain ⟨g, rfl⟩ := SeparationQuotient.surjective_mk b
  exact h f g

/-- **Part A.** `OSHilbertSpace rp` is a subsingleton iff the reflected two-point form vanishes on
the diagonal of the positive-time functions. -/
theorem subsingleton_iff (rp : ReflectionPositive) :
    Subsingleton (OSHilbertSpace rp) ↔ ∀ f : positiveTimeTestFunctions, osForm rp f f = 0 := by
  constructor
  · intro _ f
    exact (osEmbed_eq_zero_iff rp f).1 (Subsingleton.elim _ _)
  · intro h
    refine ⟨fun x y => eq_of_osEmbed_eq rp x y (fun f g => ?_)⟩
    exact (osEmbed_eq_iff rp f g).2 (h (f - g))

/-- `S₂ ≡ 0` (the target's form of the hypothesis) gives a subsingleton. -/
theorem subsingleton_of_S₂_eq_zero (rp : ReflectionPositive)
    (h : ∀ f g : EuclideanSpace ℝ (Fin 4) → ℝ, rp.S₂ f g = 0) :
    Subsingleton (OSHilbertSpace rp) :=
  (subsingleton_iff rp).2 (fun _ => h _ _)

/-- `OSHilbertSpace rp` is never empty: it contains the class of `0`. -/
theorem osHilbertSpace_nonempty (rp : ReflectionPositive) : Nonempty (OSHilbertSpace rp) :=
  ⟨osEmbed rp 0⟩

/-! ## Part B: every `OSTheory` -/

/-- The two-point form extracted from any `OSTheory` is identically zero, by the in-tree
collapse `OSTheoryCollapse.OSTheory_schwinger_eq_zero` at `n = 2`. -/
theorem toReflectionPositive_S₂_eq_zero (os : OSTheory) (f g : EuclideanSpace ℝ (Fin 4) → ℝ) :
    os.toReflectionPositive.S₂ f g = 0 :=
  OSTheoryCollapse.OSTheory_schwinger_eq_zero os 2 (by norm_num) _

/-- **Part B.** For every `os : OSTheory`, `OS_HilbertSpace os` is a subsingleton. -/
theorem OS_HilbertSpace_subsingleton (os : OSTheory) : Subsingleton (OS_HilbertSpace os) :=
  subsingleton_of_S₂_eq_zero os.toReflectionPositive (toReflectionPositive_S₂_eq_zero os)

/-- For every `os : OSTheory`, `OS_HilbertSpace os` is a single point. -/
theorem OS_HilbertSpace_eq_singleton (os : OSTheory) :
    ∃ x : OS_HilbertSpace os, ∀ y : OS_HilbertSpace os, y = x :=
  ⟨osEmbed os.toReflectionPositive 0, fun _ =>
    @Subsingleton.elim _ (OS_HilbertSpace_subsingleton os) _ _⟩

/-- For every `os : OSTheory`, every endofunction of `OS_HilbertSpace os` is the identity. This
covers the semigroup, the current marker `OS_Hamiltonian os`, and any operator a restatement
would place on this space. -/
theorem OS_HilbertSpace_endo_eq_id (os : OSTheory)
    (F : OS_HilbertSpace os → OS_HilbertSpace os) : F = id :=
  funext fun _ => @Subsingleton.elim _ (OS_HilbertSpace_subsingleton os) _ _

/-- **Part B, semigroup.** `OS_timeSemigroup os τ = id` for every `os : OSTheory` and every `τ`. -/
theorem OS_timeSemigroup_eq_id (os : OSTheory) (τ : ℝ) : OS_timeSemigroup os τ = id :=
  OS_HilbertSpace_endo_eq_id os _

/-- **Part B, the one point is zero.** Give `OS_HilbertSpace os` the norm Mathlib puts on the
completion of the separation quotient of the synonym (the in-tree OS seminorm
`√(S₂(θ f, f))`, `norm_osPre`; the carrier is definitionally `OS_HilbertSpace os`,
`osHilbertSpace_eq`). Then every vector has norm `0`: the single point is the zero vector. -/
theorem OS_HilbertSpace_norm_eq_zero (os : OSTheory)
    (x : UniformSpace.Completion (SeparationQuotient (OSPre os.toReflectionPositive))) :
    ‖x‖ = 0 := by
  have hx : x = 0 := @Subsingleton.elim _ (OS_HilbertSpace_subsingleton os) _ _
  rw [hx, norm_zero]

/-- **Part B, no state.** With that norm, `OS_HilbertSpace os` has no unit vector, so no
normalized state (a vacuum included) lives on it. It is the zero space, not a one-state world. -/
theorem OS_HilbertSpace_no_unit_vector (os : OSTheory) :
    ¬ ∃ x : UniformSpace.Completion (SeparationQuotient (OSPre os.toReflectionPositive)),
      ‖x‖ = 1 := by
  rintro ⟨x, hx⟩
  rw [OS_HilbertSpace_norm_eq_zero os x] at hx
  exact zero_ne_one hx

/-! ## Part C: `pointReflectionPositive` -/

/-- Shorthand for `ℝ⁴`. -/
abbrev E4 := EuclideanSpace ℝ (Fin 4)

/-- A positive-time function vanishes at `θ p = (-1, 0, 0, 0)`. -/
theorem apply_reflect_unitTimePoint (g : positiveTimeTestFunctions) :
    (g : E4 → ℝ) (euclideanTimeReflection unitTimePoint) = 0 := by
  by_contra h
  have hg : ReflPos.supportedInPositiveTime (g : E4 → ℝ) := g.prop
  have hmem := hg _ h
  simp [positiveTimeHalfSpace, euclideanTimeReflection, unitTimePoint] at hmem
  linarith

/-- On positive-time functions the reflected form of `pointReflectionPositive` is
`B(f, g) = f p · g p`, `p = (1, 0, 0, 0)`. -/
theorem osForm_point (f g : positiveTimeTestFunctions) :
    osForm pointReflectionPositive f g =
      (f : E4 → ℝ) unitTimePoint * (g : E4 → ℝ) unitTimePoint := by
  simp only [osForm, pointReflectionPositive, Function.comp,
    euclideanTimeReflection_involutive unitTimePoint, apply_reflect_unitTimePoint]
  ring

theorem osForm_point_self (f : positiveTimeTestFunctions) :
    osForm pointReflectionPositive f f = (f : E4 → ℝ) unitTimePoint ^ 2 := by
  rw [osForm_point, sq]

/-- A positive-time function is null for `pointReflectionPositive` iff it vanishes at `p`. -/
theorem point_null_iff (f : positiveTimeTestFunctions) :
    osForm pointReflectionPositive f f = 0 ↔ (f : E4 → ℝ) unitTimePoint = 0 := by
  rw [osForm_point_self, pow_eq_zero_iff two_ne_zero]

/-- The point `(s, 0, 0, 0)`. -/
def timePoint (s : ℝ) : E4 := EuclideanSpace.single (0 : Fin 4) s

theorem timePoint_mem {s : ℝ} (hs : 0 < s) : timePoint s ∈ positiveTimeHalfSpace := by
  simp [positiveTimeHalfSpace, timePoint, hs]

theorem timePoint_not_mem {s : ℝ} (hs : s ≤ 0) : timePoint s ∉ positiveTimeHalfSpace := by
  simp [positiveTimeHalfSpace, timePoint, hs]

theorem timePoint_injective : Function.Injective timePoint := by
  intro s t h
  have := congrArg (fun x : E4 => EuclideanSpace.equiv (Fin 4) ℝ x 0) h
  simpa [timePoint] using this

theorem unitTimePoint_eq : unitTimePoint = timePoint 1 := rfl

/-- `euclideanTimeTranslation τ` moves `p = (1, 0, 0, 0)` to `(1 - τ, 0, 0, 0)`. -/
theorem translate_unitTimePoint (τ : ℝ) :
    euclideanTimeTranslation τ unitTimePoint = timePoint (1 - τ) := by
  ext i
  fin_cases i <;> simp [euclideanTimeTranslation, unitTimePoint, timePoint, EuclideanSpace.equiv]

/-- The in-tree forward translate `T_τ = timeTranslateOnPositiveTime τ`, evaluated at `p`, reads
`f` at `(1 - τ, 0, 0, 0)`. -/
theorem timeTranslate_apply_unitTimePoint (τ : ℝ) (hτ : 0 ≤ τ) (f : positiveTimeTestFunctions) :
    ((timeTranslateOnPositiveTime τ hτ f : positiveTimeTestFunctions) : E4 → ℝ) unitTimePoint =
      (f : E4 → ℝ) (timePoint (1 - τ)) := by
  simp [timeTranslateOnPositiveTime, timeTranslateTestFn, translate_unitTimePoint]

/-- The indicator of `(s, 0, 0, 0)`, `s > 0`, as a positive-time function. -/
def timeIndicator (s : ℝ) (hs : 0 < s) : positiveTimeTestFunctions :=
  ⟨fun x => if x = timePoint s then 1 else 0, by
    intro x hx
    by_cases h : x = timePoint s
    · subst h; exact timePoint_mem hs
    · exact absurd (by simp [h]) hx⟩

theorem timeIndicator_apply_self (s : ℝ) (hs : 0 < s) :
    (timeIndicator s hs : E4 → ℝ) (timePoint s) = 1 := by
  simp [timeIndicator]

theorem timeIndicator_apply_ne (s : ℝ) (hs : 0 < s) {x : E4} (hx : x ≠ timePoint s) :
    (timeIndicator s hs : E4 → ℝ) x = 0 := by
  simp [timeIndicator, hx]

/-- The indicator of `(1/2, 0, 0, 0)` is null for `pointReflectionPositive`. -/
theorem halfIndicator_null :
    osForm pointReflectionPositive (timeIndicator (1 / 2) (by norm_num))
      (timeIndicator (1 / 2) (by norm_num)) = 0 := by
  rw [point_null_iff, unitTimePoint_eq]
  exact timeIndicator_apply_ne _ _ (fun h => by
    have := timePoint_injective h; norm_num at this)

/-- Its translate by `τ = 1/2` is the indicator of `p` (as a function at `p`), with form `1`. -/
theorem halfIndicator_translate_form :
    osForm pointReflectionPositive
      (timeTranslateOnPositiveTime (1 / 2) (by norm_num) (timeIndicator (1 / 2) (by norm_num)))
      (timeTranslateOnPositiveTime (1 / 2) (by norm_num) (timeIndicator (1 / 2) (by norm_num)))
      = 1 := by
  rw [osForm_point_self, timeTranslate_apply_unitTimePoint,
    show (1 : ℝ) - 1 / 2 = 1 / 2 by norm_num, timeIndicator_apply_self]
  norm_num

/-! ## Part D: the descent criterion -/

/-- A map `T` on positive-time functions *descends* to `OSHilbertSpace rp` when some function
on the completed space intertwines it with the canonical map `osEmbed rp`. Only a bare function
is asked for: no linearity, continuity or boundedness. -/
def Descends (rp : ReflectionPositive)
    (T : positiveTimeTestFunctions → positiveTimeTestFunctions) : Prop :=
  ∃ F : OSHilbertSpace rp → OSHilbertSpace rp, ∀ f, F (osEmbed rp f) = osEmbed rp (T f)

/-- **Descent criterion.** A linear `T` descends iff it maps null vectors to null vectors. The
reverse direction builds `F` by choice on the image of `osEmbed` and as the identity off it. -/
theorem descends_iff (rp : ReflectionPositive)
    (T : positiveTimeTestFunctions →ₗ[ℝ] positiveTimeTestFunctions) :
    Descends rp T ↔ ∀ f, osForm rp f f = 0 → osForm rp (T f) (T f) = 0 := by
  constructor
  · rintro ⟨F, hF⟩ f hf
    have h1 : osEmbed rp f = osEmbed rp 0 := (osEmbed_eq_zero_iff rp f).2 hf
    have h2 : osEmbed rp (T f) = osEmbed rp (T 0) := by rw [← hF, ← hF, h1]
    rw [map_zero] at h2
    exact (osEmbed_eq_zero_iff rp _).1 h2
  · intro hT
    classical
    refine ⟨fun x => if h : ∃ g, osEmbed rp g = x then osEmbed rp (T h.choose) else x,
      fun f => ?_⟩
    have hex : ∃ g, osEmbed rp g = osEmbed rp f := ⟨f, rfl⟩
    dsimp only
    rw [dite_eq_left hex]
    apply (osEmbed_eq_iff rp _ _).2
    rw [← map_sub]
    exact hT _ ((osEmbed_eq_iff rp _ _).1 hex.choose_spec)

/-- **Part C, headline.** No function on `OSHilbertSpace pointReflectionPositive` intertwines the
forward time translate `T_{1/2}` with the canonical map. -/
theorem point_not_descends_half :
    ¬ Descends pointReflectionPositive
      (timeTranslateOnPositiveTime (1 / 2) (by norm_num)) := by
  rw [descends_iff]
  intro h
  have := h _ halfIndicator_null
  rw [halfIndicator_translate_form] at this
  norm_num at this

/-- **Part C, exact range.** For `pointReflectionPositive` and `τ ≥ 0`, `T_τ` descends iff
`τ = 0` or `τ ≥ 1`. The failure is existential in `τ`: it happens exactly on `0 < τ < 1`. -/
theorem point_descends_iff (τ : ℝ) (hτ : 0 ≤ τ) :
    Descends pointReflectionPositive (timeTranslateOnPositiveTime τ hτ) ↔ τ = 0 ∨ 1 ≤ τ := by
  rw [descends_iff]
  simp only [point_null_iff, timeTranslate_apply_unitTimePoint]
  constructor
  · intro h
    by_contra hne
    obtain ⟨h0, h1⟩ := not_or.1 hne
    have hpos : 0 < 1 - τ := by linarith [not_le.1 h1]
    have h2 := h (timeIndicator (1 - τ) hpos) (by
      rw [unitTimePoint_eq]
      exact timeIndicator_apply_ne _ _ (fun h' => by
        have := timePoint_injective h'
        exact h0 (by linarith)))
    rw [timeIndicator_apply_self] at h2
    norm_num at h2
  · rintro (rfl | h1) f hf
    · rw [sub_zero, ← unitTimePoint_eq]; exact hf
    · by_contra hne
      have hg : ReflPos.supportedInPositiveTime (f : E4 → ℝ) := f.prop
      exact timePoint_not_mem (by linarith) (hg _ hne)

/-- Invariance of the two-point form under simultaneous Euclidean time translation of both
arguments, by every `t ∈ ℝ`. This is the hypothesis `ReflectionPositive` does not carry; the
in-tree `OS_S2_timeTranslation_invariance` proves it for `OSTheory.toReflectionPositive`. -/
def TimeTranslationInvariant (rp : ReflectionPositive) : Prop :=
  ∀ (t : ℝ) (g h : E4 → ℝ),
    rp.S₂ (timeTranslateTestFn t g) (timeTranslateTestFn t h) = rp.S₂ g h

/-- The OS key reduction `B(T_τ f, T_τ f) = B(f, T_{2τ} f)` for a general invariant `rp`; the
proof is the in-tree `OS_contraction_key_reduction` with `OSTheory` replaced by the
invariance hypothesis. -/
theorem key_reduction (rp : ReflectionPositive) (hinv : TimeTranslationInvariant rp)
    (τ : ℝ) (hτ : 0 ≤ τ) (f : positiveTimeTestFunctions) :
    osForm rp (timeTranslateOnPositiveTime τ hτ f) (timeTranslateOnPositiveTime τ hτ f) =
      osForm rp f (timeTranslateOnPositiveTime (2 * τ) (by linarith) f) := by
  unfold osForm
  have h_theta : ((timeTranslateOnPositiveTime τ hτ f : E4 → ℝ) ∘ euclideanTimeReflection) =
      timeTranslateTestFn τ ((f : E4 → ℝ) ∘ euclideanTimeReflection) :=
    (timeTranslate_comp_theta τ f.val).symm
  rw [h_theta, ← hinv (-τ), timeTranslateTestFn_comp, show -τ + τ = (0 : ℝ) by ring,
    timeTranslateTestFn_zero]
  congr 1
  ext x
  simp only [timeTranslateOnPositiveTime, LinearMap.coe_mk, AddHom.coe_mk]
  have := congr_fun (timeTranslateTestFn_comp (-τ) (-τ) (f : E4 → ℝ)) x
  simp only [show -τ + -τ = -(2 * τ) by ring] at this
  exact this

/-- Cauchy–Schwarz consequence: a null vector pairs to zero with everything. -/
theorem osForm_eq_zero_of_null (rp : ReflectionPositive) {f : positiveTimeTestFunctions}
    (hf : osForm rp f f = 0) (g : positiveTimeTestFunctions) : osForm rp f g = 0 := by
  have hcs := InnerProductSpace.Core.inner_mul_inner_self_le (𝕜 := ℝ)
    (c := osPreInnerProductCore rp) f g
  change ‖osForm rp f g‖ * ‖osForm rp g f‖ ≤ osForm rp f f * osForm rp g g at hcs
  rw [hf, zero_mul, osForm_symm rp g f, Real.norm_eq_abs, ← sq, sq_abs] at hcs
  exact pow_eq_zero_iff two_ne_zero |>.1 (le_antisymm hcs (sq_nonneg _))

/-- **Part D, sufficiency.** If `rp.S₂` is time-translation invariant, every forward translate
`T_τ`, `τ ≥ 0`, descends to `OSHilbertSpace rp` (as a bare function; see `Descends`). No bound
is used, and no nonzero invariant `rp` is exhibited here (module header). -/
theorem descends_of_invariant (rp : ReflectionPositive) (hinv : TimeTranslationInvariant rp)
    (τ : ℝ) (hτ : 0 ≤ τ) : Descends rp (timeTranslateOnPositiveTime τ hτ) := by
  rw [descends_iff]
  intro f hf
  rw [key_reduction rp hinv τ hτ f]
  exact osForm_eq_zero_of_null rp hf _

/-- `pointReflectionPositive` is not time-translation invariant. -/
theorem point_not_invariant : ¬ TimeTranslationInvariant pointReflectionPositive :=
  fun h => point_not_descends_half (descends_of_invariant _ h _ _)

/-- On `OSTheory` inputs every `T_τ` descends, trivially: the space is one point and `id`
intertwines. -/
theorem OSTheory_descends (os : OSTheory) (τ : ℝ) (hτ : 0 ≤ τ) :
    Descends os.toReflectionPositive (timeTranslateOnPositiveTime τ hτ) :=
  ⟨id, fun _ => @Subsingleton.elim _ (OS_HilbertSpace_subsingleton os) _ _⟩

/-! ## Controls -/

/-- **Negative control on Part B.** The naive universal variant "every `OSHilbertSpace rp` is a
single point" is false: `pointReflectionPositive` is a counterexample. -/
theorem not_forall_subsingleton : ¬ ∀ rp : ReflectionPositive, Subsingleton (OSHilbertSpace rp) :=
  fun h => by
    have := (subsingleton_iff pointReflectionPositive).1 (h _) unitTimeIndicator
    rw [pointReflectionPositive_osForm_indicator] at this
    norm_num at this

/-- `OSHilbertSpace pointReflectionPositive` has two distinct points. -/
theorem point_nontrivial : Nontrivial (OSHilbertSpace pointReflectionPositive) := by
  rw [← not_subsingleton_iff_nontrivial, subsingleton_iff]
  intro h
  have := h unitTimeIndicator
  rw [pointReflectionPositive_osForm_indicator] at this
  norm_num at this

/-- **Control on the no-state theorem.** For `pointReflectionPositive` the same completion norm
has a unit vector, the class of the indicator of `p` (`B = 1` there), so
`OS_HilbertSpace_no_unit_vector` comes from `S₂ ≡ 0`, not from how the completion is built. -/
theorem point_has_unit_vector :
    ∃ x : UniformSpace.Completion (SeparationQuotient (OSPre pointReflectionPositive)),
      ‖x‖ = 1 := by
  refine ⟨osEmbed pointReflectionPositive unitTimeIndicator, ?_⟩
  unfold osEmbed
  rw [UniformSpace.Completion.norm_coe, SeparationQuotient.norm_mk, norm_osPre]
  change Real.sqrt (osForm pointReflectionPositive unitTimeIndicator unitTimeIndicator) = 1
  rw [pointReflectionPositive_osForm_indicator, Real.sqrt_one]

/-- The failing input is outside the image of `OSTheory.toReflectionPositive`. -/
theorem point_ne_toReflectionPositive (os : OSTheory) :
    os.toReflectionPositive ≠ pointReflectionPositive := by
  intro h
  have h0 : osForm os.toReflectionPositive unitTimeIndicator unitTimeIndicator = 0 :=
    toReflectionPositive_S₂_eq_zero os _ _
  rw [h, pointReflectionPositive_osForm_indicator] at h0
  norm_num at h0

/-! ## Instantiations -/

#check @subsingleton_iff
#check @OS_timeSemigroup_eq_id
#check @OS_HilbertSpace_no_unit_vector
#check @point_descends_iff
#check @descends_of_invariant

/-- On the in-tree `trivialOSTheory`. -/
example : OS_timeSemigroup trivialOSTheory 1 = id := OS_timeSemigroup_eq_id _ _

/-- The current marker equals `id` on every `OSTheory`. This instantiation depends on the
project axiom `ReflPos.OSHamiltonian_axiom` through `OS_Hamiltonian`; it is an `example`, not
a pinned theorem. -/
example (os : OSTheory) : OS_Hamiltonian os = id := OS_HilbertSpace_endo_eq_id os _

/-- The `OS_timeSemigroup` recipe (`Completion.map ∘ SeparationQuotient.map`) applied to
`pointReflectionPositive` at `τ = 1/2` does not intertwine. -/
example : ¬ ∀ f : positiveTimeTestFunctions,
    (UniformSpace.Completion.map (SeparationQuotient.map
      (α := OSPre pointReflectionPositive) (β := OSPre pointReflectionPositive)
      (fun g => timeTranslateOnPositiveTime (1 / 2) (by norm_num) g)) :
      OSHilbertSpace pointReflectionPositive → OSHilbertSpace pointReflectionPositive)
      (osEmbed _ f) =
    osEmbed _ (timeTranslateOnPositiveTime (1 / 2) (by norm_num) f) :=
  fun h => point_not_descends_half ⟨_, h⟩

/-- `τ = 2`: descent holds (every translate is null). -/
example : Descends pointReflectionPositive (timeTranslateOnPositiveTime 2 (by norm_num)) :=
  (point_descends_iff 2 _).2 (Or.inr (by norm_num))

/-- `τ = 3/4`: descent fails. -/
example : ¬ Descends pointReflectionPositive (timeTranslateOnPositiveTime (3 / 4) (by norm_num)) :=
  fun h => by
    rcases (point_descends_iff _ _).1 h with h | h <;> norm_num at h

/-- The zero form is time-translation invariant, so `descends_of_invariant` is not vacuous
as an implication; it is a degenerate instance (header, "What is NOT proved"). -/
example (os : OSTheory) : TimeTranslationInvariant os.toReflectionPositive :=
  fun t g h => OS_S2_timeTranslation_invariance os t g h

end PhysProof.S1062RQ6

#print axioms PhysProof.S1062RQ6.osHilbertSpace_eq
#print axioms PhysProof.S1062RQ6.norm_osPre
#print axioms PhysProof.S1062RQ6.osEmbed_eq_iff
#print axioms PhysProof.S1062RQ6.osEmbed_eq_zero_iff
#print axioms PhysProof.S1062RQ6.eq_of_osEmbed_eq
#print axioms PhysProof.S1062RQ6.subsingleton_iff
#print axioms PhysProof.S1062RQ6.subsingleton_of_S₂_eq_zero
#print axioms PhysProof.S1062RQ6.osHilbertSpace_nonempty
#print axioms PhysProof.S1062RQ6.toReflectionPositive_S₂_eq_zero
#print axioms PhysProof.S1062RQ6.OS_HilbertSpace_subsingleton
#print axioms PhysProof.S1062RQ6.OS_HilbertSpace_eq_singleton
#print axioms PhysProof.S1062RQ6.OS_HilbertSpace_endo_eq_id
#print axioms PhysProof.S1062RQ6.OS_timeSemigroup_eq_id
#print axioms PhysProof.S1062RQ6.OS_HilbertSpace_norm_eq_zero
#print axioms PhysProof.S1062RQ6.OS_HilbertSpace_no_unit_vector
#print axioms PhysProof.S1062RQ6.apply_reflect_unitTimePoint
#print axioms PhysProof.S1062RQ6.osForm_point
#print axioms PhysProof.S1062RQ6.osForm_point_self
#print axioms PhysProof.S1062RQ6.point_null_iff
#print axioms PhysProof.S1062RQ6.timePoint_mem
#print axioms PhysProof.S1062RQ6.timePoint_not_mem
#print axioms PhysProof.S1062RQ6.timePoint_injective
#print axioms PhysProof.S1062RQ6.unitTimePoint_eq
#print axioms PhysProof.S1062RQ6.translate_unitTimePoint
#print axioms PhysProof.S1062RQ6.timeTranslate_apply_unitTimePoint
#print axioms PhysProof.S1062RQ6.timeIndicator_apply_self
#print axioms PhysProof.S1062RQ6.timeIndicator_apply_ne
#print axioms PhysProof.S1062RQ6.halfIndicator_null
#print axioms PhysProof.S1062RQ6.halfIndicator_translate_form
#print axioms PhysProof.S1062RQ6.descends_iff
#print axioms PhysProof.S1062RQ6.point_not_descends_half
#print axioms PhysProof.S1062RQ6.point_descends_iff
#print axioms PhysProof.S1062RQ6.key_reduction
#print axioms PhysProof.S1062RQ6.osForm_eq_zero_of_null
#print axioms PhysProof.S1062RQ6.descends_of_invariant
#print axioms PhysProof.S1062RQ6.point_not_invariant
#print axioms PhysProof.S1062RQ6.OSTheory_descends
#print axioms PhysProof.S1062RQ6.not_forall_subsingleton
#print axioms PhysProof.S1062RQ6.point_nontrivial
#print axioms PhysProof.S1062RQ6.point_has_unit_vector
#print axioms PhysProof.S1062RQ6.point_ne_toReflectionPositive

assert_pure_kernel PhysProof.S1062RQ6.OSPre
assert_pure_kernel PhysProof.S1062RQ6.instSeminormedAddCommGroupOSPre
assert_pure_kernel PhysProof.S1062RQ6.osHilbertSpace_eq
assert_pure_kernel PhysProof.S1062RQ6.toPre
assert_pure_kernel PhysProof.S1062RQ6.osEmbed
assert_pure_kernel PhysProof.S1062RQ6.norm_osPre
assert_pure_kernel PhysProof.S1062RQ6.osEmbed_eq_iff
assert_pure_kernel PhysProof.S1062RQ6.osEmbed_eq_zero_iff
assert_pure_kernel PhysProof.S1062RQ6.eq_of_osEmbed_eq
assert_pure_kernel PhysProof.S1062RQ6.subsingleton_iff
assert_pure_kernel PhysProof.S1062RQ6.subsingleton_of_S₂_eq_zero
assert_pure_kernel PhysProof.S1062RQ6.osHilbertSpace_nonempty
assert_pure_kernel PhysProof.S1062RQ6.toReflectionPositive_S₂_eq_zero
assert_pure_kernel PhysProof.S1062RQ6.OS_HilbertSpace_subsingleton
assert_pure_kernel PhysProof.S1062RQ6.OS_HilbertSpace_eq_singleton
assert_pure_kernel PhysProof.S1062RQ6.OS_HilbertSpace_endo_eq_id
assert_pure_kernel PhysProof.S1062RQ6.OS_timeSemigroup_eq_id
assert_pure_kernel PhysProof.S1062RQ6.OS_HilbertSpace_norm_eq_zero
assert_pure_kernel PhysProof.S1062RQ6.OS_HilbertSpace_no_unit_vector
assert_pure_kernel PhysProof.S1062RQ6.E4
assert_pure_kernel PhysProof.S1062RQ6.apply_reflect_unitTimePoint
assert_pure_kernel PhysProof.S1062RQ6.osForm_point
assert_pure_kernel PhysProof.S1062RQ6.osForm_point_self
assert_pure_kernel PhysProof.S1062RQ6.point_null_iff
assert_pure_kernel PhysProof.S1062RQ6.timePoint
assert_pure_kernel PhysProof.S1062RQ6.timePoint_mem
assert_pure_kernel PhysProof.S1062RQ6.timePoint_not_mem
assert_pure_kernel PhysProof.S1062RQ6.timePoint_injective
assert_pure_kernel PhysProof.S1062RQ6.unitTimePoint_eq
assert_pure_kernel PhysProof.S1062RQ6.translate_unitTimePoint
assert_pure_kernel PhysProof.S1062RQ6.timeTranslate_apply_unitTimePoint
assert_pure_kernel PhysProof.S1062RQ6.timeIndicator
assert_pure_kernel PhysProof.S1062RQ6.timeIndicator_apply_self
assert_pure_kernel PhysProof.S1062RQ6.timeIndicator_apply_ne
assert_pure_kernel PhysProof.S1062RQ6.halfIndicator_null
assert_pure_kernel PhysProof.S1062RQ6.halfIndicator_translate_form
assert_pure_kernel PhysProof.S1062RQ6.Descends
assert_pure_kernel PhysProof.S1062RQ6.descends_iff
assert_pure_kernel PhysProof.S1062RQ6.point_not_descends_half
assert_pure_kernel PhysProof.S1062RQ6.point_descends_iff
assert_pure_kernel PhysProof.S1062RQ6.TimeTranslationInvariant
assert_pure_kernel PhysProof.S1062RQ6.key_reduction
assert_pure_kernel PhysProof.S1062RQ6.osForm_eq_zero_of_null
assert_pure_kernel PhysProof.S1062RQ6.descends_of_invariant
assert_pure_kernel PhysProof.S1062RQ6.point_not_invariant
assert_pure_kernel PhysProof.S1062RQ6.OSTheory_descends
assert_pure_kernel PhysProof.S1062RQ6.not_forall_subsingleton
assert_pure_kernel PhysProof.S1062RQ6.point_nontrivial
assert_pure_kernel PhysProof.S1062RQ6.point_has_unit_vector
assert_pure_kernel PhysProof.S1062RQ6.point_ne_toReflectionPositive
