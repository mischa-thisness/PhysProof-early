/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: parallel_transport_along
label: Parallel transport along a subdivision
phase: 2
difficulty: medium
blocks:
blockedBy: horizontal_velocity
desc: The subdivision-indexed parallel-transport API at the derivative grade — transport of a point along a base path over a NAMED subdivision, with endpoint well-definedness proved from the s799 uniqueness replacement rather than assumed, and a genuinely-proved constant-transport theorem replacing the vacuous Connection.lean one
relevance: prop-2026-08-08-003 Stage 0 + Stage 2 executed at the grade the replacement surface actually supports. The s837 stage plan's Stage 1 (re-found horizontalLift_exists on horizontalLift_deriv_existence) is NOT executable as written — s838 measured six differences between the two grades, one of which restricts the structure group to an abelian Multiplicative E. This module builds the transport API where it is provable instead of asserting it where it is not.
diffRationale: Medium — the analytic content was landed in s799 (existence + uniqueness replacements, both pure kernel); what is built here is the transport surface over them plus the well-definedness theorem. The constant-transport theorem is short but is the first NON-vacuous statement of its kind in the tree.
ref: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 and Proposition II.3.2
url: https://en.wikipedia.org/wiki/Parallel_transport
links:
  - Wikipedia: Parallel transport | https://en.wikipedia.org/wiki/Parallel_transport | wikipedia
  - Kobayashi & Nomizu, Foundations of Differential Geometry, Vol. I | https://doi.org/10.1002/9781118165584 | textbook
---
# Parallel transport along a named subdivision

**`prop-2026-08-08-003`, Stage 0 and Stage 2, executed at the honest grade.**

## Stage 0 — the design decision, and the measured reason for it

`parallelTransport` must gain a subdivision. The proposal offered three shapes:
(a) an explicit subdivision parameter, (b) `parallelTransportAlong` as a
subdivision-indexed family, (c) wait for the smooth grade. Both the proposal and
the s837 stage plan recommended **(b)**, on taste. This module adopts (b), and
records a reason stronger than taste, measured in s838:

**At this grade the endpoint is not known to be subdivision-independent, so a
bare `parallelTransport γ p₀` would assert a well-definedness the grade cannot
supply.** `HorizontalLiftDerivUniquenessProperty` quantifies over the
subdivision `t` and the patch assignment `idx` and requires *both* lifts to use
the same ones; nothing at this grade relates `A i` to `A j` on an overlap (that
is the gauge law, and it needs differentiable transitions — the standing
smooth-grade non-deliverable). So uniqueness is available exactly over a common
subdivision, and shape (b) is the only shape whose well-definedness theorem is
provable here. Shape (a) is the same content with an uglier signature; shape (c)
defers indefinitely.

The subdivision is therefore **in the type**, not hidden in a `Classical.choose`.
That is the whole point: the defect this road exists to repair
(`BundleHorizontalLift.lean` § S5d/S5e) was a `Classical.choose` standing where a
real object belonged.

## What this module does NOT do — read before citing it

It does **not** retire `horizontalLift_ode_existence` or
`horizontalLift_ode_uniqueness`, and it does not re-found `Connection.lean`'s
`horizontalLift_exists`, `parallelTransport`, or `holonomy`. The s837 stage plan
said Stage 1 would re-found `horizontalLift_exists` on
`horizontalLift_deriv_existence`, with one hypothesis strengthened
(`PrincipalBundle` to `LocallyTrivialPrincipalBundle`). Read off the two types
(s838, both signatures printed and compared), the gap is **six** changes, and
the load-bearing one is not a strengthening:

1. `PrincipalBundle G P M` to `LocallyTrivialPrincipalBundle (Multiplicative E) P M ι`
   — the change the plan named, and a genuine strengthening.
2. **`G` an arbitrary topological group, to `Multiplicative E` for `E` a normed
   real vector space.** `Multiplicative E` is then a `CommGroup` — the instance
   is found by `inferInstance` — so this **restricts the theorem to abelian
   structure groups**. That is a narrowing of what the theorem is *about*, not a
   strengthening of hypotheses about the same objects, and it is load-bearing:
   the Yang-Mills road needs `SU(N)`, non-abelian for `N ≥ 2`.
3. `ConnectionForm G P M PB` to a chosen per-patch field `A : ι → ℝ → (E →L[ℝ] E)`.
   No map from the former to the latter exists in the tree; building one is the
   gauge-potential extraction, which needs the smooth grade.
4. New analytic hypotheses with no counterpart in the old statement: a uniform
   bound `‖A i t‖ ≤ Mb i`, continuity of `fun t => -(A i t x)`, `Continuous γ`,
   and `[CompleteSpace E]`.
5. Path domain `Set.Icc (0:ℝ) 1 → M` to `ℝ → M`.
6. Conclusion shape: `∃ hp : HorizontalPath ω γ, hp.lift 0 = p₀` to a
   subdivision, a patch assignment, and windowwise derivative-horizontality.

So the two statements are not the same theorem at different hypothesis
strengths; they are theorems about different classes of bundle. The general-`G`
topological markers stay open and honest, and this module builds the transport
surface where it is actually provable.

## What is proved here (genuine, no axioms)

* `derivHorizontalLift_agree` — **well-definedness**: two derivative-horizontal
  lifts of `γ` through `p₀` over the *same* subdivision agree on `[0,1]`. From
  the s799 uniqueness replacement.
* `parallelTransportAlong_eq_of_lift` — the transport equals the endpoint of
  *any* lift over that subdivision, so the `Classical.choose` in the definition
  is inert: nothing downstream depends on which lift was chosen.
* `parallelTransportAlong_fiber` — the transported point lies over `γ 1`.
* `parallelTransportAlong_const` — **the constant-transport theorem, genuinely
  proved.** Its `Connection.lean` counterpart `parallelTransport_const_loop` is
  sorry-free and **vacuous** (it reaches both members of the inconsistent pair,
  s788). This one reaches neither, and it makes visible what the vacuous version
  concealed: at the honest grade the hypothesis `A` annihilates the start
  coordinate is *needed*, because in this formulation `A` is a free parameter
  rather than the pullback of a connection along `γ`. For a genuine pullback
  along a constant path that hypothesis holds automatically — which is why the
  classical statement is unconditional and this one is not.

REFERENCE: Kobayashi & Nomizu, Vol. I, Theorem II.3.1 (existence) and
Proposition II.3.2 (uniqueness).
-/

import PhysProof.Geometry.FiberBundle.HorizontalVelocity

namespace PhysProof

open Set

section TransportAlong

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (Multiplicative E) P]

/-- **A subdivision of `[0,1]`**: starts at `0`, monotone, and eventually pinned
    at `1`. Exactly the subdivision shape the s799 replacement statements
    quantify over, named so it can appear in a signature instead of three
    conjuncts. -/
def IsSubdivision (t : ℕ → ℝ) : Prop :=
  t 0 = 0 ∧ Monotone t ∧ ∃ N : ℕ, ∀ m ≥ N, t m = 1

/-- **`σ` is a derivative-horizontal lift of `γ` through `p₀` over the named
    subdivision `(t, idx)`.** This is the body of
    `HorizontalLiftDerivExistenceProperty` with the subdivision promoted out of
    the existential — the Stage-0 decision made concrete. -/
def IsDerivHorizontalLiftOver
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (γ : ℝ → M)
    (t : ℕ → ℝ) (idx : ℕ → ι) (σ : ℝ → P) (p₀ : P) : Prop :=
  σ 0 = p₀ ∧
  (∀ s ∈ Icc (0 : ℝ) 1, LTB.proj (σ s) = γ s) ∧
  (∀ n, ∀ s ∈ Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
  (∀ n, ∀ s ∈ Icc (t n) (t (n + 1)),
    HasHorizontalVelocityAt LTB A (idx n) σ (t n) (t (n + 1)) s)

/-- **Existence, in the named-subdivision shape.** Pure repackaging of the s799
    `horizontalLift_deriv_existence`: the subdivision it produces is exposed
    rather than left inside the existential. -/
theorem exists_derivHorizontalLiftOver [CompleteSpace E]
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    (hcont : ∀ (i : ι) (x : E), Continuous (fun t => -(A i t x)))
    (p₀ : P) (hp₀ : LTB.proj p₀ = γ 0) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (σ : ℝ → P),
      IsSubdivision t ∧ IsDerivHorizontalLiftOver LTB A γ t idx σ p₀ := by
  obtain ⟨t, idx, σ, ht0, hmono, hfin, hσ0, hcov, hpatch, hhor⟩ :=
    horizontalLift_deriv_existence LTB hγ A Mb hA hcont p₀ hp₀
  exact ⟨t, idx, σ, ⟨ht0, hmono, hfin⟩, hσ0, hcov, hpatch, hhor⟩

/-- **Well-definedness of the transport: two derivative-horizontal lifts of `γ`
    through `p₀` over the SAME subdivision agree on `[0,1]`.**

    This is the theorem that licenses shape (b). It is the s799 uniqueness
    replacement read at the named-subdivision surface; the common-subdivision
    hypothesis is not a convenience, it is the honest scope (nothing at this
    grade relates `A i` to `A j` across a patch overlap). -/
theorem derivHorizontalLift_agree
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} {σ₁ σ₂ : ℝ → P} {p₀ : P}
    (hsub : IsSubdivision t)
    (h₁ : IsDerivHorizontalLiftOver LTB A γ t idx σ₁ p₀)
    (h₂ : IsDerivHorizontalLiftOver LTB A γ t idx σ₂ p₀) :
    ∀ s ∈ Icc (0 : ℝ) 1, σ₁ s = σ₂ s := by
  obtain ⟨ht0, hmono, hfin⟩ := hsub
  obtain ⟨hσ₁0, hcov₁, hpatch, hhor₁⟩ := h₁
  obtain ⟨hσ₂0, hcov₂, _, hhor₂⟩ := h₂
  exact horizontalLift_deriv_uniqueness LTB A Mb hA γ t idx σ₁ σ₂
    ht0 hmono hfin (hσ₁0.trans hσ₂0.symm) hcov₁ hcov₂ hpatch hhor₁ hhor₂

/-- **Endpoint well-definedness** — the specialisation of `derivHorizontalLift_agree`
    at `s = 1` that the transport definition needs. -/
theorem derivHorizontalLift_endpoint_eq
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} {σ₁ σ₂ : ℝ → P} {p₀ : P}
    (hsub : IsSubdivision t)
    (h₁ : IsDerivHorizontalLiftOver LTB A γ t idx σ₁ p₀)
    (h₂ : IsDerivHorizontalLiftOver LTB A γ t idx σ₂ p₀) :
    σ₁ 1 = σ₂ 1 :=
  derivHorizontalLift_agree LTB A Mb hA hsub h₁ h₂ 1 ⟨zero_le_one, le_rfl⟩

/-- **Parallel transport of `p₀` along `γ` over the named subdivision `(t, idx)`.**

    The endpoint of a derivative-horizontal lift over that subdivision. The
    `Classical.choose` here is inert — `parallelTransportAlong_eq_of_lift` shows
    the value equals the endpoint of *any* such lift — which is exactly the
    difference between this and the `Connection.lean` definition it is modelled
    on, where the corresponding choice is over an inconsistent axiom. -/
noncomputable def parallelTransportAlong
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (γ : ℝ → M)
    (t : ℕ → ℝ) (idx : ℕ → ι) (p₀ : P)
    (h : ∃ σ : ℝ → P, IsDerivHorizontalLiftOver LTB A γ t idx σ p₀) : P :=
  h.choose 1

/-- **The choice is inert.** The transport equals the endpoint of any
    derivative-horizontal lift over the same subdivision — so no downstream
    statement depends on which lift `Classical.choose` returned. -/
theorem parallelTransportAlong_eq_of_lift
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} {p₀ : P} {σ : ℝ → P}
    (hsub : IsSubdivision t)
    (h : ∃ σ' : ℝ → P, IsDerivHorizontalLiftOver LTB A γ t idx σ' p₀)
    (hσ : IsDerivHorizontalLiftOver LTB A γ t idx σ p₀) :
    parallelTransportAlong LTB A γ t idx p₀ h = σ 1 :=
  derivHorizontalLift_endpoint_eq LTB A Mb hA hsub h.choose_spec hσ

/-- **The transported point lies in the fibre over `γ 1`.** -/
theorem parallelTransportAlong_fiber
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (γ : ℝ → M)
    (t : ℕ → ℝ) (idx : ℕ → ι) (p₀ : P)
    (h : ∃ σ : ℝ → P, IsDerivHorizontalLiftOver LTB A γ t idx σ p₀) :
    LTB.proj (parallelTransportAlong LTB A γ t idx p₀ h) = γ 1 :=
  h.choose_spec.2.1 1 ⟨zero_le_one, le_rfl⟩

/-! ### The constant transport — genuinely proved

`Connection.lean`'s `parallelTransport_const_loop` is sorry-free and **vacuous**
(s788): it reaches both members of the inconsistent ODE pair. The theorems below
are its honest counterpart at this grade. They reach neither axiom, and the extra
hypothesis they carry is the content the vacuous version concealed. -/

/-- The constant path at `p₀` has constant fibre coordinate in every chart. -/
theorem fibreCoordPath_const
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (i : ι) (p₀ : P) :
    fibreCoordPath LTB i (fun _ => p₀)
      = fun _ => Multiplicative.toAdd ((LTB.triv i).coord p₀) :=
  rfl

/-- **The constant path is a derivative-horizontal lift of a constant base path,
    exactly when the field annihilates the start coordinate.**

    The hypothesis `hAann` is not decoration. In this formulation `A` is a free
    parameter, *not* the pullback of a connection along `γ`, so nothing in the
    types forces it to vanish when `γ` is constant. For a genuine pullback the
    hypothesis holds automatically (the pullback carries a factor of the base
    velocity), which is why the classical Kobayashi–Nomizu statement is
    unconditional while this one is not. Stating it is the honest move; the
    `Connection.lean` version hid the same gap behind an inconsistent axiom. -/
theorem isDerivHorizontalLiftOver_const
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) {γ : ℝ → M}
    (t : ℕ → ℝ) (idx : ℕ → ι) (p₀ : P)
    (hγconst : ∀ s ∈ Icc (0 : ℝ) 1, γ s = LTB.proj p₀)
    (hpatch : ∀ n, ∀ s ∈ Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n))
    (hAann : ∀ n, ∀ s ∈ Icc (t n) (t (n + 1)),
      A (idx n) s (Multiplicative.toAdd ((LTB.triv (idx n)).coord p₀)) = 0) :
    IsDerivHorizontalLiftOver LTB A γ t idx (fun _ => p₀) p₀ := by
  refine ⟨rfl, ?_, hpatch, ?_⟩
  · intro s hs
    exact (hγconst s hs).symm
  · intro n s hs
    -- The coordinate path is constant, so its within-derivative is `0`; the
    -- gauge-prescribed value is `-(A · (coord p₀))`, which `hAann` sends to `0`.
    show HasDerivWithinAt (fibreCoordPath LTB (idx n) (fun _ => p₀))
      (-(A (idx n) s (fibreCoordPath LTB (idx n) (fun _ => p₀) s)))
      (Icc (t n) (t (n + 1))) s
    rw [fibreCoordPath_const, hAann n s hs, neg_zero]
    exact hasDerivWithinAt_const _ _ _

/-- **Constant transport, genuinely proved.** Over a constant base path and a
    field annihilating the start coordinate, transport returns the start point.
    The honest counterpart of the vacuous `parallelTransport_const_loop`. -/
theorem parallelTransportAlong_const
    (LTB : LocallyTrivialPrincipalBundle (Multiplicative E) P M ι)
    (A : ι → ℝ → (E →L[ℝ] E)) (Mb : ι → NNReal)
    (hA : ∀ i t, ‖A i t‖ ≤ ((Mb i : ℝ)))
    {γ : ℝ → M} {t : ℕ → ℝ} {idx : ℕ → ι} (p₀ : P)
    (hsub : IsSubdivision t)
    (hγconst : ∀ s ∈ Icc (0 : ℝ) 1, γ s = LTB.proj p₀)
    (hpatch : ∀ n, ∀ s ∈ Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n))
    (hAann : ∀ n, ∀ s ∈ Icc (t n) (t (n + 1)),
      A (idx n) s (Multiplicative.toAdd ((LTB.triv (idx n)).coord p₀)) = 0)
    (h : ∃ σ : ℝ → P, IsDerivHorizontalLiftOver LTB A γ t idx σ p₀) :
    parallelTransportAlong LTB A γ t idx p₀ h = p₀ :=
  parallelTransportAlong_eq_of_lift LTB A Mb hA hsub h
    (isDerivHorizontalLiftOver_const LTB A t idx p₀ hγconst hpatch hAann)

end TransportAlong

end PhysProof

/-! ## Inline tests (`#check`) -/

namespace PhysProof

#check @IsSubdivision
#check @IsDerivHorizontalLiftOver
#check @exists_derivHorizontalLiftOver
#check @derivHorizontalLift_agree
#check @parallelTransportAlong
#check @parallelTransportAlong_const

-- Sorry regression pins.
assert_no_sorry exists_derivHorizontalLiftOver
assert_no_sorry derivHorizontalLift_agree
assert_no_sorry derivHorizontalLift_endpoint_eq
assert_no_sorry parallelTransportAlong_eq_of_lift
assert_no_sorry parallelTransportAlong_fiber
assert_no_sorry isDerivHorizontalLiftOver_const
assert_no_sorry parallelTransportAlong_const

-- The whole transport surface owes nothing to any PhysProof axiom — in
-- particular not to the two inconsistent ODE axioms it is chartered to
-- eventually replace. This is the claim that makes the module worth having.
assert_pure_kernel exists_derivHorizontalLiftOver
assert_pure_kernel derivHorizontalLift_agree
assert_pure_kernel derivHorizontalLift_endpoint_eq
assert_pure_kernel parallelTransportAlong_eq_of_lift
assert_pure_kernel parallelTransportAlong_fiber
assert_pure_kernel isDerivHorizontalLiftOver_const
assert_pure_kernel parallelTransportAlong_const

assert_not_axiom_matching parallelTransportAlong_const uses
  "PhysProof.horizontalLift_ode_existence"
assert_not_axiom_matching parallelTransportAlong_const uses
  "PhysProof.horizontalLift_ode_uniqueness"
assert_not_axiom_matching derivHorizontalLift_agree uses
  "PhysProof.horizontalLift_ode_uniqueness"
assert_not_axiom_matching exists_derivHorizontalLiftOver uses
  "PhysProof.horizontalLift_ode_existence"

end PhysProof
