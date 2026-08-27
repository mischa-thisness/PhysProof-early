/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The first `HasMassGap` witness: the diagonal model has a mass gap (s719)

`HasMassGap` (PVMIntegration.lean) is the project's Clay-target predicate —
"the spectrum has no mass in `(0, Δ)` and genuine mass at `[Δ, ∞)`", stated
about an operator + its spectral measure. Until this module the repository
had theorems ABOUT the predicate but no nontrivially-constructed instance
OF it. The s717 `diagPVM` + s718 corollaries make one buildable in ~150
lines:

* `ofContinuousLinearMap_adjointDomain_eq_top` /
  `ofContinuousLinearMap_isSelfAdjoint` — the bounded-to-unbounded
  self-adjointness bridge: a bounded, everywhere-defined, self-adjoint
  operator is self-adjoint as an `UnboundedOperator` (its adjoint domain
  is everything, and the adjoint value is pinned by inner-product
  nondegeneracy). The Hellinger–Toeplitz-adjacent direction the library
  was missing.
* `diagGapOperator` — the bounded diagonal operator with real symbol
  `lam`, wrapped as an `UnboundedOperator`; `diagGapOperator_isSelfAdjoint`.
* `diagSpectralMeasure` — `diagPVM b lam` packaged as the operator's
  `SpectralMeasure`. Honesty note: the in-house `SpectralMeasure`
  structure currently carries NO compatibility law tying `pvm` to `T`
  (a known, documented gap on the spectral-theorem road); the claim
  that `diagPVM` is the RIGHT measure for THIS operator is carried by
  the s717/s718 coordinatewise theorems (`diagPVM_singleton_repr`,
  `integralBoundedContinuous_diagPVM`: `∫f dE = f(T)` for continuous
  `f`), cited here rather than smuggled.
* **`diagPVM_hasMassGap`** — THE WITNESS: a real symbol avoiding
  `(0, Δ)` with mass at or above `Δ` yields `HasMassGap` for the
  diagonal operator. Conjuncts are exactly the s718 corollaries.
* `hasMassGap_exists` — for every `Δ > 0` and every Hilbert basis, a
  mass-gapped (operator, measure) pair exists (constant symbol `Δ`).

Physics: this is the "a mass-gapped quantum system exists and is
kernel-checkable" baseline — the trivial-but-honest end of the Yang-Mills
road. The Clay problem is this statement for the SU(3) Yang-Mills
Hamiltonian instead of a diagonal toy; every intermediate construction
(lattice transfer matrices, continuum limits) will discharge the SAME
predicate this module instantiates for the first time.

Charter Layer 1 — unbounded-operator spectral theory. No axiom, no sorry.

## References
* Reed & Simon, *Methods I*, VIII.3 — bounded self-adjoint operators as
  (trivially) self-adjoint unbounded operators; Hellinger–Toeplitz.
* Jaffe & Witten, *Quantum Yang-Mills theory* (Clay problem statement) —
  the mass-gap predicate this module's `HasMassGap` witness instantiates
  in miniature.
-/

/- @dashboard
id: diagonal_mass_gap
label: First HasMassGap Witness (DiagonalMassGap)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Constructs the first nontrivial instance of the Clay-target predicate HasMassGap: a bounded diagonal operator whose real symbol avoids (0, Δ) and has mass at or above Δ satisfies all three conjuncts (diagPVM_hasMassGap), plus the bounded-to-unbounded self-adjointness bridge ofContinuousLinearMap_isSelfAdjoint and the existence theorem hasMassGap_exists. Since s771 diagSpectralMeasure carries the clamp-grade represents certificate (diagGapOperator_representsC_raw, eventually-constant clamp integrals above the symbol bound).
relevance: Until s719 the repository had theorems ABOUT HasMassGap but no constructed instance OF it — this is the honest baseline of the Yang-Mills road: a mass-gapped quantum system exists and is kernel-checkable. The Clay problem is the SAME predicate for the SU(3) Yang-Mills Hamiltonian; every intermediate construction (lattice transfer matrices, continuum limits) will discharge the predicate this module instantiates first. The s719 honesty note on SpectralMeasure carrying no pvm-to-T compatibility law was CLOSED in s727 by diagGapOperator_represents (DiagonalRepresents.lean). Key theorems: diagPVM_hasMassGap, hasMassGap_exists, ofContinuousLinearMap_isSelfAdjoint.
ref: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
  - Hellinger-Toeplitz theorem (Wikipedia) | https://en.wikipedia.org/wiki/Hellinger%E2%80%93Toeplitz_theorem | wiki
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# The first `HasMassGap` witness

`diagPVM_hasMassGap` (s719): a real diagonal symbol avoiding the window
`(0, Δ)` with mass at or above `Δ` gives the diagonal operator a genuine mass
gap — the first constructed instance of the project's Clay-target predicate,
with `hasMassGap_exists` discharging bare existence for every `Δ > 0`. Also
supplies the bounded-to-unbounded self-adjointness bridge (the easy
Hellinger–Toeplitz direction). Stated over the diagonal model, not Yang-Mills;
the gap between this witness and the SU(3) Hamiltonian is the open program.
Sorry-free, no axioms.
-/
/- PLAIN
The Yang-Mills prize asks for a certificate that one enormously complicated machine has a mass gap. Before attempting that, this file earns the very same certificate for the simplest machine that could hold one — the **mass gap** certificate demands energy readings that are either zero or at least Delta, with something genuinely present at Delta — proving the checklist is not vacuous and that a machine passing it really exists. The million-dollar question is the identical checklist run on the real machine.
confidence: 74
breaks: the certificate metaphor hides the operator and spectral-measure objects the three checklist items are actually stated about
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="26" y1="10" x2="26" y2="70" stroke="var(--text3)"/>
  <line x1="54" y1="10" x2="54" y2="70" stroke="var(--text3)"/>
  <line x1="26" y1="64" x2="54" y2="64" stroke="var(--green)" stroke-width="2.4"/>
  <text x="58" y="67" font-size="7" fill="var(--green)" stroke="none">vacuum</text>
  <rect x="26" y="40" width="28" height="18" fill="var(--amber)" opacity="0.2" stroke="none"/>
  <text x="30" y="52" font-size="7" fill="var(--amber)" stroke="none">no rungs</text>
  <line x1="26" y1="34" x2="54" y2="34" stroke="var(--text2)" stroke-width="2"/>
  <line x1="26" y1="22" x2="54" y2="22" stroke="var(--text2)" stroke-width="2"/>
  <text x="58" y="37" font-size="7" fill="var(--text3)" stroke="none">first step</text>
  <text x="6" y="76" font-size="7" fill="var(--text3)" stroke="none">the first step costs Delta, verified</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalPVMOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.DiagonalFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral

open scoped ENNReal
open Filter Function

namespace PhysProof

namespace UnboundedOperator

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H]

/-! ### The bounded-to-unbounded self-adjointness bridge -/

/-- The adjoint domain of a bounded everywhere-defined self-adjoint
    operator is everything: `z := f y` witnesses `⟨y, f x⟩ = ⟨z, x⟩`. -/
theorem ofContinuousLinearMap_adjointDomain_eq_top
    {f : H →L[ℂ] H} (hf : _root_.IsSelfAdjoint f) :
    ((ofContinuousLinearMap f).adjointDomain : Set H) = Set.univ := by
  refine Set.eq_univ_of_forall (fun y => ?_)
  refine ⟨f y, fun x => ?_⟩
  -- ⟨y, f x⟩ = ⟨f y, x⟩ by self-adjointness.
  have hsymm : ∀ a b : H, @inner ℂ H _ (f a) b = @inner ℂ H _ a (f b) := by
    intro a b
    have h := hf.adjoint_eq
    calc @inner ℂ H _ (f a) b
        = @inner ℂ H _ ((ContinuousLinearMap.adjoint f) a) b := by rw [h]
      _ = @inner ℂ H _ a (f b) := ContinuousLinearMap.adjoint_inner_left f b a
  exact (hsymm y ↑x).symm

/-- **A bounded self-adjoint operator is self-adjoint as an unbounded
    operator** (the easy Hellinger–Toeplitz direction): the adjoint
    domain is `⊤`, and the adjoint value at each point is pinned to
    `f x` by nondegeneracy of the inner product. -/
theorem ofContinuousLinearMap_isSelfAdjoint
    {f : H →L[ℂ] H} (hf : _root_.IsSelfAdjoint f) :
    (ofContinuousLinearMap f).IsSelfAdjoint := by
  constructor
  · -- domains: ⊤ = adjointDomain
    rw [ofContinuousLinearMap_adjointDomain_eq_top hf]
    rfl
  · -- values: the chosen adjoint value equals f x
    intro x hmem
    set z := (⟨(↑x : H), hmem⟩ :
      (ofContinuousLinearMap f).adjointDomain).property.choose with hz
    have hspec := (⟨(↑x : H), hmem⟩ :
      (ofContinuousLinearMap f).adjointDomain).property.choose_spec
    -- hspec : ∀ x' : domain, ⟨↑x, f x'⟩ = ⟨z, ↑x'⟩
    -- Also ⟨↑x, f x'⟩ = ⟨f ↑x, x'⟩, so ⟨z − f ↑x, x'⟩ = 0 for all x' ∈ ⊤.
    have hsymm : ∀ a b : H, @inner ℂ H _ (f a) b = @inner ℂ H _ a (f b) := by
      intro a b
      have h := hf.adjoint_eq
      calc @inner ℂ H _ (f a) b
          = @inner ℂ H _ ((ContinuousLinearMap.adjoint f) a) b := by rw [h]
        _ = @inner ℂ H _ a (f b) := ContinuousLinearMap.adjoint_inner_left f b a
    have hdiff : ∀ w : H, @inner ℂ H _ (z - f ↑x) w = 0 := by
      intro w
      have hw : w ∈ (⊤ : Submodule ℂ H) := trivial
      have h1 : @inner ℂ H _ (↑x : H) (f w) = @inner ℂ H _ z w := hspec ⟨w, hw⟩
      -- (the domain of ofCLM is ⊤ and its toFun is f, definitionally)
      have h2 : @inner ℂ H _ (f ↑x) w = @inner ℂ H _ (↑x : H) (f w) :=
        hsymm ↑x w
      rw [inner_sub_left, ← h1, ← h2, sub_self]
    have hzero : z - f ↑x = 0 := by
      have := hdiff (z - f ↑x)
      rwa [inner_self_eq_zero] at this
    have : z = f ↑x := by
      have h := sub_eq_zero.mp hzero
      exact h
    exact this

/-! ### The diagonal mass-gap witness -/

variable {ι : Type*} [Nonempty ι]

/-- The bounded diagonal operator with real symbol `lam` (bound `M`),
    wrapped as an `UnboundedOperator` with domain `⊤`. -/
noncomputable def diagGapOperator (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) : UnboundedOperator H :=
  ofContinuousLinearMap (diagOnBasis b (fun i => (lam i : ℂ)) M hM)

/-- The diagonal operator is self-adjoint (real symbol + the bridge). -/
theorem diagGapOperator_isSelfAdjoint (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    (diagGapOperator b lam M hM).IsSelfAdjoint :=
  ofContinuousLinearMap_isSelfAdjoint
    (diagOnBasis_isSelfAdjoint b _ M hM (fun i => by
      simp [Complex.star_def, Complex.conj_ofReal]))

/-! ### The clamp-grade tie (s771, executing prop-2026-07-27-001)

Since s771 the `SpectralMeasure` structure carries a `represents` field —
the clamp-grade certificate that its `pvm` is the spectral measure *of*
the operator, not decoration riding alongside it. For the bounded
diagonal witness the certificate is an eventually-constant argument: once
the clamp level `N` clears the symbol bound `M`, clamping is the
identity on every eigenvalue (`clampId_of_abs_le`), so the clamped
integrals `∫ clampId N d(diagPVM b lam)` stop moving — they all EQUAL the
bounded diagonal operator. The limit is a constant sequence's limit. -/

open ProjectionValuedMeasure in
/-- **Above the symbol bound, the clamped integral IS the diagonal
operator**: for `M ≤ N`, `∫ clampId N d(diagPVM b lam) = diagOnBasis lam`.
Evaluation via `integralBoundedContinuous_diagPVM`, then coordinatewise
exactness of the clamp (`clampId_of_abs_le`: `|lam i| ≤ M ≤ N`). -/
theorem clampIntegral_diagPVM_eq_diagOnBasis_of_le (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) (N : ℕ)
    (hN : M ≤ (N : ℝ)) :
    clampIntegral (diagPVM b lam) N
      = diagOnBasis b (fun i => (lam i : ℂ)) M hM := by
  have heval : clampIntegral (diagPVM b lam) N
      = diagOnBasis b (fun i => clampId N (lam i)) (N : ℝ)
          (fun i => norm_clampId_le N (lam i)) :=
    integralBoundedContinuous_diagPVM b lam (clampId N) (N : ℝ)
      (norm_clampId_le N) (clampId_continuous N)
  rw [heval]
  ext x
  rw [diagOnBasis_apply, diagOnBasis_apply]
  congr 1
  apply lp.ext
  funext i
  simp only [mulLp_apply, smul_eq_mul]
  have habs : |lam i| ≤ (N : ℝ) := by
    have h := hM i
    rw [Complex.norm_real, Real.norm_eq_abs] at h
    exact h.trans hN
  rw [clampId_of_abs_le N habs]

open ProjectionValuedMeasure in
/-- **The clamped integrals converge at every vector** (bounded symbol):
they are eventually constant at the diagonal operator's value, from level
`⌈M⌉₊` on. -/
theorem tendsto_clampIntegrals_diagOnBasis (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) (x : H) :
    Tendsto (fun N : ℕ => clampIntegral (diagPVM b lam) N x) atTop
      (nhds (diagOnBasis b (fun i => (lam i : ℂ)) M hM x)) := by
  refine tendsto_atTop_of_eventually_const (i₀ := ⌈M⌉₊) (fun N hN => ?_)
  rw [clampIntegral_diagPVM_eq_diagOnBasis_of_le b lam M hM N
    ((Nat.le_ceil M).trans (Nat.cast_le.mpr hN))]

open ProjectionValuedMeasure in
/-- **The clamp domain is everything** when the symbol is bounded: a
convergent (eventually constant) sequence of clamped integrals is
norm-bounded. -/
theorem mem_clampDomain_diagPVM_of_bounded (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) (x : H) :
    x ∈ (clampedIntegralUnbounded (diagPVM b lam)).domain := by
  rw [mem_clampDomain_iff]
  exact ((tendsto_clampIntegrals_diagOnBasis b lam M hM x).norm).bddAbove_range

open ProjectionValuedMeasure in
/-- **The clamp-grade tie for the diagonal witness** — exactly the
`represents` field of `SpectralMeasure`: domain equality (both are `⊤`)
and weak-form agreement (the clamp calculus takes the eventually-constant
limit, which IS the bounded diagonal operator). -/
theorem diagGapOperator_representsC_raw (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    PVMRepresentsC (diagGapOperator b lam M hM) (diagPVM b lam) := by
  constructor
  · ext z
    simp only [SetLike.mem_coe]
    exact ⟨fun _ => mem_clampDomain_diagPVM_of_bounded b lam M hM z,
      fun _ => trivial⟩
  · intro x hxT hxE y
    have happ : (clampedIntegralUnbounded (diagPVM b lam)).toFun ⟨x, hxE⟩
        = diagOnBasis b (fun i => (lam i : ℂ)) M hM x :=
      clampedIntegralUnbounded_apply_eq_of_tendsto _ x hxE
        (tendsto_clampIntegrals_diagOnBasis b lam M hM x)
    rw [happ]
    rfl

/-- The diagonal PVM packaged as the operator's `SpectralMeasure`.

    **Honesty note (s719), CLOSED s727, STRUCTURAL since s771.** The s719
    note observed that `SpectralMeasure` carried no compatibility law
    between `pvm` and `T`; s727 proved the law for this pair as an
    external measurable-grade theorem (`diagGapOperator_represents`,
    `DiagonalRepresents.lean` — deleted s888 with the measurable bloc,
    prop-2026-08-12-009); s771 (executing approved prop-2026-07-27-001)
    moved the law INTO the structure as the clamp-grade `represents`
    field, so this packaging now *carries* its certificate:
    `diagGapOperator_representsC_raw` above. The earlier
    partial evidence remains as the working calculus:
    `diagPVM_singleton_repr` (s717 — `E({r})` is the `r`-eigenprojection)
    and `integralBoundedContinuous_diagPVM` (s718 — `∫f dE` recovers
    `diagOnBasis (f∘lam)` for continuous `f`). What stays open is
    CONSTRUCTING such a certified pair for ARBITRARY self-adjoint `T` —
    the general spectral theorem, multi-session. -/
noncomputable def diagSpectralMeasure (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    SpectralMeasure (diagGapOperator b lam M hM)
      (diagGapOperator_isSelfAdjoint b lam M hM) :=
  ⟨diagPVM b lam, diagGapOperator_representsC_raw b lam M hM⟩

/-- **The first `HasMassGap` witness.** A real symbol that avoids the
    open window `(0, Δ)` and has mass at or above `Δ` gives the diagonal
    operator a genuine mass gap — all three conjuncts of the Clay-target
    predicate, kernel-checked: positivity, empty gap window
    (`diagProj_gap_window_zero`, s718), and non-vacuous spectral mass
    (`diagProj_mass_present`, s718). -/
theorem diagPVM_hasMassGap (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) (Δ : ℝ) (hΔ : 0 < Δ)
    (hgap : ∀ i, lam i ∉ Set.Ioo 0 Δ) (hmass : ∃ i, lam i ∈ Set.Ici Δ) :
    HasMassGap (diagGapOperator b lam M hM)
      (diagGapOperator_isSelfAdjoint b lam M hM)
      (diagSpectralMeasure b lam M hM) Δ :=
  ⟨hΔ,
   fun _S hS => diagProj_gap_window_zero b lam hgap hS,
   diagProj_mass_present b lam hmass⟩

/-- **Existence, fully discharged**: for every `Δ > 0` and every Hilbert
    basis, a mass-gapped (operator, spectral measure) pair exists — the
    constant symbol `Δ` witnesses it. "A mass-gapped quantum system
    exists" is now a theorem with a constructed witness, the honest
    baseline of the Yang-Mills road. -/
theorem hasMassGap_exists (b : HilbertBasis ι ℂ H) (Δ : ℝ) (hΔ : 0 < Δ) :
    ∃ (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
      (E : SpectralMeasure T hsa), HasMassGap T hsa E Δ := by
  have hM : ∀ _ : ι, ‖((Δ : ℝ) : ℂ)‖ ≤ |Δ| := fun _ => by
    simp [Complex.norm_real]
  exact ⟨diagGapOperator b (fun _ => Δ) |Δ| hM,
    diagGapOperator_isSelfAdjoint b _ |Δ| hM,
    diagSpectralMeasure b _ |Δ| hM,
    diagPVM_hasMassGap b _ |Δ| hM Δ hΔ
      (fun _ h => absurd h.2 (lt_irrefl Δ))
      ⟨Classical.arbitrary ι, le_refl Δ⟩⟩

/-! ### Inline regression checks -/

#check @ofContinuousLinearMap_isSelfAdjoint
#check @diagPVM_hasMassGap
#check @hasMassGap_exists

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s719): the mass-gap witness is entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.ofContinuousLinearMap_adjointDomain_eq_top
assert_no_sorry UnboundedOperator.ofContinuousLinearMap_isSelfAdjoint
assert_no_sorry UnboundedOperator.diagGapOperator_isSelfAdjoint
assert_no_sorry UnboundedOperator.diagGapOperator_representsC_raw
assert_no_sorry UnboundedOperator.diagPVM_hasMassGap
assert_no_sorry UnboundedOperator.hasMassGap_exists
end PhysProof
-- ============================================================
