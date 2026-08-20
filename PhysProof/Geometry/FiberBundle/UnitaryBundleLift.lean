/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

/- @dashboard
id: unitary_bundle_lift
label: Unitary Bundle Lift (non-abelian, U(n))
phase: 2
difficulty: medium
blockedBy: bundle_horizontal_lift
desc: The first NON-ABELIAN bundle-grade horizontal lift — a locally trivial principal U(n)-bundle (structure group `unitary 𝔸`, 𝔸 a complete normed *-algebra, e.g. matrices) with per-chart anti-Hermitian gauge fields admits a lift of every continuous base path from every point, with a REAL HasDerivWithinAt fibre velocity `ġ = −A(t)·g` on every window (existence via Stage 4's group-generic assembly + the s847-849 matrix solver + unitary-stay), and two such lifts agreeing at a window's left end agree on the window (Gronwall via the s850 general-linear uniqueness). Type gap to Connection.lean's HorizontalPath is unchanged (documented).
relevance: s840 accepted the twins' holes and scheduled "the non-abelian extension on its own schedule"; every landed bundle-grade lift until now (s797-799 BundleHorizontalLift, HorizontalVelocity) is over `Multiplicative E`, an abelian group — a gauge group Yang-Mills is not about. Stage 4 (CrossChartLift) is generic in the structure group and only ever needed a solver; the matrix probe (s847-849) built that solver for the Banach-algebra grade and proved solutions starting unitary stay unitary. This module is the join: G = unitary 𝔸 is non-abelian, the assembly is verbatim Stage 4, and nothing here is manifold Picard-Lindelöf.
diffRationale: Medium — three library joins (Stage 4 assembly, matrix solver, unitary-stay), one window shift, one subtype congruence; the honest scope caveats of the abelian payload (per-chart fields, no gauge law, no continuity of the assembled p) carry over verbatim.
ref: Kobayashi & Nomizu I, Thm II.3.1 + Prop II.3.2; Nakahara §10.3; Mathlib Topology.Algebra.Star.Unitary
url: https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Star/Unitary.html
links:
  - Mathlib unitary group as a topological group | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Topology/Algebra/Star/Unitary.html | docs
  - Mathlib Gronwall | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/Gronwall.html | docs
  - Kobayashi & Nomizu I | https://doi.org/10.1002/9781118165584 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-17
---
# The unitary bundle lift — Layer 7 leaves the abelian grade

Every bundle-grade horizontal lift landed so far (`BundleHorizontalLift.lean` S5,
`HorizontalVelocity.lean`, `ParallelTransportAlong.lean`) has structure group
`Multiplicative E` — an ABELIAN group, so that the chart-local ODE `ġ = −A(t)g` could
be solved in the additive Banach space `E`. That is a separately-scoped result and does
not claim `SU(N)` (DIRECTIVES.md s840). Meanwhile Stage 4 (`CrossChartLift.lean`) is
generic in `G`: `exists_crossChart_pointCurve` takes ANY solver predicate
`Sol : ι → ℝ → ℝ → (ℝ → G) → Prop` and assembles windowwise `G`-curves through the
transitions into one path over `γ`. And the matrix probe (`MatrixHorizontalLift.lean`,
s847-849) solved exactly the non-abelian chart-local equation — `g' = −A(t)·g` in a
complete normed algebra `𝔸` — and proved that for anti-Hermitian `A` a solution that
starts unitary STAYS unitary (`matrixLift_mem_unitary`).

This module joins them at `G := unitary 𝔸`:

* `SolOdeUnitary A i lo hi c` — the coerced fibre coordinate of a `unitary 𝔸`-valued
  window curve solves `ġ = −A_i(t)·g` on `[lo, hi]` (real `HasDerivWithinAt`);
* `exists_solOdeUnitary` — Stage 4's solver hypothesis, discharged: from every unitary
  starting value on every window (general-linear existence at the algebra grade +
  unitary-stay shifted to the window);
* `solOdeUnitary_unique_on_window` — two window solutions agreeing at `lo` agree on
  the window (Gronwall, via `horizontalLift_Icc_unique_of_linear`, s850);
* `exists_bundle_horizontalLift_unitary` / `_from` — the Stage-5 payload over a
  locally trivial principal `unitary 𝔸`-bundle, existence of the assembled lift.

## Honest scope

1. **This is the FIRST non-abelian bundle-grade lift in the tree**, and it is
   existence + windowwise uniqueness — not the `SU(n)` determinant refinement (out of
   scope, as in s848), not continuity of the assembled `p`, and not a gauge law
   relating `A i` to `A j` on overlaps (the per-chart fields are an arbitrary family,
   exactly as in the abelian payload — see `exists_bundle_horizontalLift`'s docstring).
2. **The type gap to `Connection.lean`'s `HorizontalPath` is unchanged.** That marker
   quantifies over a bare `TopologicalSpace P` with a `Classical.choose` velocity and
   stays open by the s840 decision. What this module changes is which grade the honest
   mathematics reaches: from "abelian only" to "any complete normed *-algebra's unitary
   group", which includes `U(n)` for every `n`.
3. Nothing here is manifold Picard-Lindelöf; every analytic step is a library theorem
   of this repository or of Mathlib.
-/

/- NARRATIVE
Parallel transport on a principal bundle asks for a curve in the total space that lies
over a given base path and moves "horizontally" with respect to a connection. Earlier
sessions proved that such lifts exist and are unique when the structure group is an
additive Banach space read multiplicatively — an abelian setting that excludes the
gauge groups of Yang-Mills. This module lifts that restriction to the unitary group of
any complete normed star-algebra, so in particular to U(n): the chart-local equation
becomes a genuinely non-commutative linear ODE in the algebra, solved by the matrix
theorems of sessions 847-849, kept inside the group by the unitary-stay conservation
law, and assembled across chart boundaries by the group-generic Stage-4 transport. Two
lifts from the same window start coincide by Gronwall. The remaining honest boundary is
stated: the topological-grade marker in Connection.lean is untouched, and no gauge law
ties the per-chart fields together.
-/

/- PLAIN
Carrying a reference frame along a trail without twisting it by hand: for a frame that
can only slide (the abelian case) this was already proved. This module handles frames
that can ROTATE — like a rigid body whose orientation is a rotation matrix — using the
rule that a frame which starts as a genuine rotation stays a genuine rotation, and that
two frames obeying the same turning rule from the same start never drift apart. Crossing
from one map sheet to the next is handled by the same hand-off procedure as before, which
never cared what kind of frame was being carried.
confidence: 78
breaks: "rotate" is the U(n) picture (complex unitary), not literally 3-D rotations; the
"map sheets" hand-off assumes the per-sheet turning rules are given independently — no
consistency between sheets is proved here; and "never twisting by hand" is
derivative-horizontality on each window, not a global geometric statement about the
bundle's connection form.
-/

import PhysProof.Geometry.FiberBundle.CrossChartLift
import PhysProof.Geometry.FiberBundle.MatrixHorizontalLift
import Mathlib.Topology.Algebra.Star.Unitary
import Mathlib.Analysis.Normed.Operator.Mul
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

open Set
open scoped NNReal

namespace PhysProof
namespace UnitaryBundleLift

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]
  [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-! ## The chart-local pieces at the algebra grade -/

/-- **Unitary-stay on an arbitrary window `[lo, hi]`** — the s848 `[0,T]` conservation
    law (`matrixLift_mem_unitary`) transported to a general window by the shift
    `u ↦ u + lo`. For anti-Hermitian `A` bounded on the window, a solution of
    `g' = −A(t)·g` (within-`[lo,hi]` derivatives) that is unitary at `lo` is unitary on
    all of `[lo, hi]`. Pure kernel. -/
theorem matrixLift_mem_unitary_Icc
    (A : ℝ → 𝔸) {lo hi : ℝ} (g : ℝ → 𝔸) (C : ℝ≥0)
    (hC : ∀ t ∈ Icc lo hi, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Icc lo hi, star (A t) = -(A t))
    (hg : ∀ t ∈ Icc lo hi, HasDerivWithinAt g (-(A t * g t)) (Icc lo hi) t)
    (h0 : g lo ∈ unitary 𝔸) :
    ∀ s ∈ Icc lo hi, g s ∈ unitary 𝔸 := by
  set T : ℝ := hi - lo with hT
  have hcont : ContinuousOn g (Icc lo hi) := HasDerivWithinAt.continuousOn hg
  have hshift : ∀ u ∈ Icc (0 : ℝ) T, u + lo ∈ Icc lo hi := by
    intro u hu; constructor <;> linarith [hu.1, hu.2]
  have hshift' : ∀ u ∈ Ico (0 : ℝ) T, u + lo ∈ Ico lo hi := by
    intro u hu; constructor <;> linarith [hu.1, hu.2]
  have key := MatrixHorizontalLift.matrixLift_mem_unitary (fun u => A (u + lo)) T
    (fun u => g (u + lo)) C
    (fun u hu => hC _ (Ico_subset_Icc_self (hshift' u hu)))
    (fun u hu => hanti _ (Ico_subset_Icc_self (hshift' u hu)))
    (hcont.comp (continuous_add_const lo).continuousOn hshift)
    (fun u hu => by
      have h1 : HasDerivWithinAt g (-(A (u + lo) * g (u + lo))) (Ici (u + lo)) (u + lo) :=
        (hg _ (Ico_subset_Icc_self (hshift' u hu))).mono_of_mem_nhdsWithin
          (Icc_mem_nhdsGE_of_mem (hshift' u hu))
      have h2 : HasDerivWithinAt (fun v : ℝ => v + lo) (1 : ℝ) (Ici u) u :=
        ((hasDerivAt_id u).add_const lo).hasDerivWithinAt
      have h3 := h1.scomp u h2 (fun v hv => by
        simp only [mem_Ici] at hv ⊢; linarith)
      simpa using h3)
    (by simpa using h0)
  intro s hs
  have hu : s - lo ∈ Icc (0 : ℝ) T := by constructor <;> linarith [hs.1, hs.2]
  simpa using key (s - lo) hu

/-- **The unitary chart-local horizontal-lift ODE as a Stage-4 solver predicate.**
    The coerced fibre coordinate `s ↦ (c s : 𝔸)` of a `unitary 𝔸`-valued window curve
    solves `ġ = −A_i(t)·g` on `[lo, hi]` with genuine within-interval derivatives.
    Compare `SolOde` (`BundleHorizontalLift.lean`), whose fibre is the ADDITIVE Banach
    space read multiplicatively; here the product is the algebra's own, non-commutative
    multiplication. -/
def SolOdeUnitary {ι : Type*} (A : ι → ℝ → 𝔸) (i : ι) (lo hi : ℝ)
    (c : ℝ → unitary 𝔸) : Prop :=
  ∀ t ∈ Icc lo hi,
    HasDerivWithinAt (fun s => ((c s : unitary 𝔸) : 𝔸)) (-(A i t * (c t : 𝔸))) (Icc lo hi) t

/-- **Stage 4's solver hypothesis, discharged at the unitary grade.** For per-chart
    anti-Hermitian fields with per-chart bounds `Mb i`, continuous in time, every window
    is solvable from every unitary starting value: general-linear existence
    (`exists_horizontalLift_Icc_of_linear` at `E := 𝔸`, `A ↦ mul ℝ 𝔸 (A i t)`) produces
    the algebra-valued solution, `matrixLift_mem_unitary_Icc` keeps it in the group, and
    the group-valued curve is read off by the subtype. The reversed-window branch is
    vacuous (`Icc lo hi = ∅`), as in `exists_solOde`. -/
theorem exists_solOdeUnitary {ι : Type*}
    (A : ι → ℝ → 𝔸) (Mb : ι → ℝ≥0)
    (hA : ∀ i t, ‖A i t‖₊ ≤ Mb i)
    (hcont : ∀ i, Continuous (A i))
    (hanti : ∀ i t, star (A i t) = -(A i t))
    (i : ι) (lo hi : ℝ) (a : unitary 𝔸) :
    ∃ c : ℝ → unitary 𝔸, c lo = a ∧ SolOdeUnitary A i lo hi c := by
  classical
  by_cases hab : lo ≤ hi
  · -- the algebra-valued solution on the window
    have hA' : ∀ t ∈ Icc lo hi, ‖ContinuousLinearMap.mul ℝ 𝔸 (A i t)‖ ≤ ((Mb i : ℝ)) :=
      fun t _ => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 (A i t)).trans
        (by exact_mod_cast hA i t)
    have hcont' : ∀ x : 𝔸,
        ContinuousOn (fun t => -(ContinuousLinearMap.mul ℝ 𝔸 (A i t) x)) (Icc lo hi) := by
      intro x
      simp only [ContinuousLinearMap.mul_apply']
      exact (((hcont i).mul continuous_const).neg).continuousOn
    obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
      (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A i t)) hab (Mb i) hA' hcont' (a : 𝔸)
    have hgd' : ∀ t ∈ Icc lo hi, HasDerivWithinAt g (-(A i t * g t)) (Icc lo hi) t :=
      fun t ht => by simpa [ContinuousLinearMap.mul_apply'] using hgd t ht
    -- it stays unitary on the window
    have hmem : ∀ s ∈ Icc lo hi, g s ∈ unitary 𝔸 :=
      matrixLift_mem_unitary_Icc (A i) g (Mb i) (fun t _ => hA i t) (fun t _ => hanti i t)
        hgd' (by rw [hg0]; exact a.2)
    -- read the group-valued curve off the subtype (junk value `a` off the window)
    refine ⟨fun s => if h : g s ∈ unitary 𝔸 then ⟨g s, h⟩ else a, ?_, ?_⟩
    · have hlo : g lo ∈ unitary 𝔸 := by rw [hg0]; exact a.2
      simp only [hlo, dite_true]
      exact Subtype.ext hg0
    · intro t ht
      have hcoe : ∀ s ∈ Icc lo hi,
          (((fun s => if h : g s ∈ unitary 𝔸 then (⟨g s, h⟩ : unitary 𝔸) else a) s
            : unitary 𝔸) : 𝔸) = g s := by
        intro s hs; simp [hmem s hs]
      have h := (hgd' t ht).congr_of_mem hcoe ht
      rw [hcoe t ht]
      exact h
  · refine ⟨fun _ => a, rfl, ?_⟩
    intro t ht
    exact absurd (le_trans ht.1 ht.2) hab

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
/-- **Windowwise uniqueness at the unitary grade** — two `SolOdeUnitary` solutions on
    the same window with the same value at `lo` agree on the window, as elements of the
    group. Gronwall through the s850 general-linear uniqueness
    `horizontalLift_Icc_unique_of_linear` at `E := 𝔸`; the group equality is `Subtype.ext`
    of the coerced curves. -/
theorem solOdeUnitary_unique_on_window {ι : Type*}
    (A : ι → ℝ → 𝔸) (Mb : ι → ℝ≥0)
    (hA : ∀ i t, ‖A i t‖₊ ≤ Mb i)
    (i : ι) {lo hi : ℝ} {c₁ c₂ : ℝ → unitary 𝔸}
    (h₁ : SolOdeUnitary A i lo hi c₁) (h₂ : SolOdeUnitary A i lo hi c₂)
    (h0 : c₁ lo = c₂ lo) :
    ∀ s ∈ Icc lo hi, c₁ s = c₂ s := by
  have hA' : ∀ t ∈ Ico lo hi, ‖ContinuousLinearMap.mul ℝ 𝔸 (A i t)‖ ≤ ((Mb i : ℝ)) :=
    fun t _ => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 (A i t)).trans
      (by exact_mod_cast hA i t)
  have heq : EqOn (fun s => ((c₁ s : unitary 𝔸) : 𝔸)) (fun s => ((c₂ s : unitary 𝔸) : 𝔸))
      (Icc lo hi) :=
    horizontalLift_Icc_unique_of_linear (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A i t))
      (Mb i) hA'
      (fun t ht => by simpa [ContinuousLinearMap.mul_apply'] using h₁ t ht)
      (fun t ht => by simpa [ContinuousLinearMap.mul_apply'] using h₂ t ht)
      (by simp [h0])
  intro s hs
  exact Subtype.ext (heq hs)

/-! ## The bundle-level payload at the unitary grade

Stage 4's assembly with the abstract predicate replaced by the unitary equation. -/

section Bundle

variable {P M ι : Type*} [TopologicalSpace P] [TopologicalSpace M]
variable [MulAction (unitary 𝔸) P]

/-- **The Stage-5 payload over a locally trivial principal `unitary 𝔸`-bundle — the
    first NON-ABELIAN bundle-grade horizontal lift.** Given a continuous base path `γ`,
    per-chart anti-Hermitian gauge fields `A i : ℝ → 𝔸` with per-chart bounds and
    continuous in time, and an initial fibre coordinate `c₀ : unitary 𝔸`, there exist a
    subdivision `t`, patch assignment `idx`, windowwise unitary curves `c` and one path
    `p : ℝ → P` such that each window's fibre coordinate solves `ġ = −A_{idx n}(t)·g`
    (`SolOdeUnitary`), the windows are joined through the transitions into `p`, and
    `π (p s) = γ s` on `[0,1]`.

    Same honest scope as `exists_bundle_horizontalLift` (abelian): the `A i` are an
    arbitrary per-chart family (no gauge law across overlaps is imposed), horizontality
    is per-chart, and no continuity of `p` is claimed. What is NEW is `G`: `unitary 𝔸`
    is non-abelian for every non-commutative `𝔸`, so `U(n)` for all `n` is covered. -/
theorem exists_bundle_horizontalLift_unitary
    (LTB : LocallyTrivialPrincipalBundle (unitary 𝔸) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → 𝔸) (Mb : ι → ℝ≥0)
    (hA : ∀ i t, ‖A i t‖₊ ≤ Mb i)
    (hcont : ∀ i, Continuous (A i))
    (hanti : ∀ i t, star (A i t) = -(A i t))
    (c₀ : unitary 𝔸) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → unitary 𝔸) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      c 0 (t 0) = c₀ ∧
      (∀ n, SolOdeUnitary A (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) :=
  LTB.exists_crossChart_pointCurve hγ (SolOdeUnitary A) c₀
    (exists_solOdeUnitary A Mb hA hcont hanti)

/-- **Point-anchored form**: the same lift started at a prescribed point `p₀ : P` over
    `γ 0`, with windows-in-patch exposed (`γ s ∈ baseSet (idx n)` on each window) —
    the shape the derivative-interface consumers use (`exists_crossChart_pointCurve_from`,
    s799). -/
theorem exists_bundle_horizontalLift_unitary_from
    (LTB : LocallyTrivialPrincipalBundle (unitary 𝔸) P M ι)
    {γ : ℝ → M} (hγ : Continuous γ)
    (A : ι → ℝ → 𝔸) (Mb : ι → ℝ≥0)
    (hA : ∀ i t, ‖A i t‖₊ ≤ Mb i)
    (hcont : ∀ i, Continuous (A i))
    (hanti : ∀ i t, star (A i t) = -(A i t))
    (p₀ : P) (hp₀ : LTB.proj p₀ = γ 0) :
    ∃ (t : ℕ → ℝ) (idx : ℕ → ι) (c : ℕ → ℝ → unitary 𝔸) (p : ℝ → P),
      t 0 = 0 ∧ Monotone t ∧ (∃ N : ℕ, ∀ m ≥ N, t m = 1) ∧
      p 0 = p₀ ∧
      (∀ n, ∀ s ∈ Icc (t n) (t (n + 1)), γ s ∈ LTB.baseSet (idx n)) ∧
      (∀ n, SolOdeUnitary A (idx n) (t n) (t (n + 1)) (c n)) ∧
      (∀ n, ∀ s ∈ Icc (t n) (t (n + 1)),
        p s = PrincipalBundle.LocalTrivialization.chartPoint
          (LTB.triv (idx n)) (c n s) (γ s)) ∧
      (∀ s ∈ Icc (0 : ℝ) 1, LTB.proj (p s) = γ s) :=
  LTB.exists_crossChart_pointCurve_from hγ (SolOdeUnitary A) p₀ hp₀
    (exists_solOdeUnitary A Mb hA hcont hanti)

end Bundle

/-! ## Inline probes (Core Principle 6) -/

-- Type-check verification
#check @matrixLift_mem_unitary_Icc
#check @exists_solOdeUnitary
#check @solOdeUnitary_unique_on_window
#check @exists_bundle_horizontalLift_unitary
#check @exists_bundle_horizontalLift_unitary_from

-- NON-VACUITY, non-degenerate: over `𝔸 = ℂ` (unitary ℂ = the circle) with the constant
-- anti-Hermitian field `A ≡ I`, the solver returns a window solution of `ġ = −i·g` from
-- `1` — the rotating phase `e^{−it}`, a genuinely MOVING unitary curve, not a constant.
-- (`unitary ℂ` is commutative, so this probe exercises the unitary-stay and subtype
-- plumbing, not non-commutativity; the theorems above are stated for arbitrary `𝔸`.)
example : ∃ c : ℝ → unitary ℂ, c 0 = 1 ∧
    SolOdeUnitary (ι := Unit) (fun _ _ => Complex.I) () 0 1 c :=
  exists_solOdeUnitary (ι := Unit) (fun _ _ => Complex.I) (fun _ => 1)
    (fun _ _ => by simp) (fun _ => continuous_const)
    (fun _ _ => by simp) () 0 1 1

-- The two probes compose: the solver's curve is THE curve from `1` on `[0,1]`.
example (c : ℝ → unitary ℂ) (hc0 : c 0 = 1)
    (hc : SolOdeUnitary (ι := Unit) (fun _ _ => Complex.I) () 0 1 c)
    (c' : ℝ → unitary ℂ) (hc'0 : c' 0 = 1)
    (hc' : SolOdeUnitary (ι := Unit) (fun _ _ => Complex.I) () 0 1 c') :
    ∀ s ∈ Icc (0 : ℝ) 1, c s = c' s :=
  solOdeUnitary_unique_on_window (ι := Unit) (fun _ _ => Complex.I) (fun _ => 1)
    (fun _ _ => by simp) () hc hc' (by rw [hc0, hc'0])

/-! ## The transport set — the three laws, collected (session 857)

Identity (`A = 0`), inverses (s855 §Reversal) and products (s856
§EndpointRest) are each proved, at one common grade, for connections at rest
near their endpoints. What the tree still lacked was an OBJECT: nothing
*collected* the transports, so "the transports form a subgroup" was three
sentences standing near each other rather than one. This section defines the
set, proves the three membership laws against it, and proves the membership
transfer into the unitary group.

**Honest scope, three ways.** (1) The base is a time interval, not a manifold
with loops: this is the transport structure of time-dependent `u(n)`-valued
connections — the algebraic skeleton Ambrose–Singer sits on — and NOT bundle
holonomy; no loop space, no base point, no curvature statement is made.
(2) Membership quantifies over all durations `T > 0`: a fixed-duration
version would not be closed under products, because durations add — which is
exactly why the classical construction reparametrises loops to `[0,1]`, a
rescaling this section does not need and does not build. (3) The set is
DEFINED and the laws are PROVED, but no `Subgroup (unitary 𝔸)` instance is
constructed: that packaging needs the subtype plumbing on top of
`restTransport_mem_unitary` below, and is the named next brick rather than a
casualty of rushing. -/

section TransportSet

open MatrixHorizontalLift in
/-- **The rest-transport predicate.** `u` is the endpoint of a lift of some
admissible coefficient — anti-Hermitian (`u(n)`-valued), norm-bounded, at
rest near both ends — starting at `1`, with two-sided (`Icc`-grade)
derivatives at every time of a positive duration.

The norm bound is part of admissibility on purpose: a continuous coefficient
on a compact window is bounded, so the physical inputs all qualify, and the
bound is what lets membership TRANSFER into the unitary group
(`restTransport_mem_unitary`) rather than being assumed there. -/
def IsRestTransport (u : 𝔸) : Prop :=
  ∃ (T ε : ℝ) (C : ℝ≥0) (A : ℝ → 𝔸) (g : ℝ → 𝔸),
    0 < T ∧ 0 < ε ∧
    (∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C) ∧
    (∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t) ∧
    RestsAtEnds A T ε ∧
    g 0 = 1 ∧ g T = u ∧
    ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t

/-- **The membership transfer: every rest transport is unitary.** The window
conservation law (`matrixLift_mem_unitary_Icc`) applied to the defining data,
from `g 0 = 1 ∈ unitary 𝔸`. This is what earns `star u` the name `u⁻¹` in
the inverse law below, and it is the bridge the future
`Subgroup (unitary 𝔸)` packaging will ride. -/
theorem restTransport_mem_unitary {u : 𝔸} (hu : IsRestTransport u) :
    u ∈ unitary 𝔸 := by
  obtain ⟨T, ε, C, A, g, hT, hε, hC, hanti, hrest, hg0, hgT, hg⟩ := hu
  have h0 : g 0 ∈ unitary 𝔸 := by rw [hg0]; exact one_mem _
  have key := matrixLift_mem_unitary_Icc A g C hC hanti hg h0
  rw [← hgT]
  exact key T ⟨hT.le, le_rfl⟩

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
open MatrixHorizontalLift in
/-- **Law 1: the identity is a rest transport.** The zero coefficient — at
rest everywhere, anti-Hermitian and bounded trivially — lifts to the
constant curve `1`. -/
theorem one_mem_restTransport : IsRestTransport (1 : 𝔸) := by
  refine ⟨1, 1, 0, fun _ => 0, fun _ => 1, one_pos, one_pos, ?_, ?_, ?_, rfl, rfl, ?_⟩
  · intro t _; simp
  · intro t _; simp
  · exact ⟨fun _ _ _ => rfl, fun _ _ _ => rfl⟩
  · intro t _
    simpa using hasDerivWithinAt_const t (Icc (0 : ℝ) 1) (1 : 𝔸)

open MatrixHorizontalLift in
/-- **Law 2: closure under `star`, which IS the inverse.** If `g` lifts `A`
from `1` to `u`, then `σ ↦ g (T − σ) * star u` lifts the reversed coefficient
`σ ↦ −A (T − σ)` from `1` to `star u` — the s855 reversal at the `Icc` grade,
right-translated by the endpoint. The reversed coefficient is anti-Hermitian
(the `u(n)` closure of s855), same-bounded, and at rest by
`restsAtEnds_reverse`. No unitarity premise: `restTransport_mem_unitary`
supplies both endpoint equations from the membership itself. -/
theorem star_mem_restTransport {u : 𝔸} (hu : IsRestTransport u) :
    IsRestTransport (star u) := by
  have huU : u ∈ unitary 𝔸 := restTransport_mem_unitary hu
  obtain ⟨T, ε, C, A, g, hT, hε, hC, hanti, hrest, hg0, hgT, hg⟩ := hu
  refine ⟨T, ε, C, fun σ => -A (T - σ), fun σ => g (T - σ) * star u,
    hT, hε, ?_, ?_, restsAtEnds_reverse A T ε hrest, ?_, ?_, ?_⟩
  · -- the bound survives reversal
    intro t ht
    obtain ⟨ht0, htT⟩ := ht
    have hmem : T - t ∈ Icc (0 : ℝ) T := ⟨by linarith, by linarith⟩
    show ‖-A (T - t)‖₊ ≤ C
    rw [nnnorm_neg]
    exact hC (T - t) hmem
  · -- anti-Hermitian survives reversal
    intro t ht
    obtain ⟨ht0, htT⟩ := ht
    have hmem : T - t ∈ Icc (0 : ℝ) T := ⟨by linarith, by linarith⟩
    show star (-A (T - t)) = -(-A (T - t))
    rw [star_neg, hanti (T - t) hmem]
  · -- starts at 1: g (T − 0) · u⁻¹ = u · star u = 1
    show g (T - 0) * star u = 1
    rw [sub_zero, hgT]
    exact (Unitary.mem_iff.mp huU).2
  · -- ends at star u
    show g (T - T) * star u = star u
    rw [sub_self, hg0, one_mul]
  · -- the reversed, right-translated curve solves the reversed equation
    intro s hs
    have h := (matrixLift_reverse A T g hg s hs).mul_const (star u)
    have heq : -(-A (T - s) * g (T - s)) * star u
        = -(-A (T - s) * (g (T - s) * star u)) := by noncomm_ring
    rw [heq] at h
    exact h

omit [CompleteSpace 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸] in
open MatrixHorizontalLift in
/-- **Law 3: closure under multiplication.** The s856 concatenation realises
`v * u` — the product in `transport_comp`'s order (first `u`, then `v`) —
over the summed duration. The seam agreement is NOT a premise: both
coefficients vanish at the handover by their own rest conditions
(`seam_agree_of_restsAtEnds`), which is the entire point of endpoint rest.
Bound `max C₁ C₂`; rest window `min ε₁ ε₂`. -/
theorem mul_mem_restTransport {u v : 𝔸}
    (hu : IsRestTransport u) (hv : IsRestTransport v) :
    IsRestTransport (v * u) := by
  obtain ⟨T₁, ε₁, C₁, A₁, g₁, hT₁, hε₁, hC₁, hanti₁, hrest₁, hg₁0, hg₁T, hg₁⟩ := hu
  obtain ⟨T₂, ε₂, C₂, A₂, g₂, hT₂, hε₂, hC₂, hanti₂, hrest₂, hg₂0, hg₂T, hg₂⟩ := hv
  have hseam : A₁ T₁ = A₂ 0 := by
    rw [hrest₁.2 T₁ (by linarith) le_rfl, hrest₂.1 0 le_rfl hε₂]
  refine ⟨T₁ + T₂, min ε₁ ε₂, max C₁ C₂, concatCoeff A₁ A₂ T₁,
    concatLift g₁ g₂ T₁, by linarith, lt_min hε₁ hε₂, ?_, ?_, ⟨?_, ?_⟩, ?_, ?_, ?_⟩
  · -- the bound: whichever branch, ≤ its own constant ≤ the max
    intro t ht
    obtain ⟨ht0, htT⟩ := ht
    by_cases hlt : t < T₁
    · have : concatCoeff A₁ A₂ T₁ t = A₁ t := by simp [concatCoeff, hlt]
      rw [this]
      exact le_trans (hC₁ t ⟨ht0, hlt.le⟩) (le_max_left _ _)
    · have : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by simp [concatCoeff, hlt]
      rw [this]
      replace hlt : T₁ ≤ t := not_lt.mp hlt
      exact le_trans (hC₂ (t - T₁) ⟨by linarith, by linarith⟩) (le_max_right _ _)
  · -- anti-Hermitian: branchwise
    intro t ht
    obtain ⟨ht0, htT⟩ := ht
    by_cases hlt : t < T₁
    · have h : concatCoeff A₁ A₂ T₁ t = A₁ t := by simp [concatCoeff, hlt]
      rw [h]
      exact hanti₁ t ⟨ht0, hlt.le⟩
    · have h : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by simp [concatCoeff, hlt]
      rw [h]
      replace hlt : T₁ ≤ t := not_lt.mp hlt
      exact hanti₂ (t - T₁) ⟨by linarith, by linarith⟩
  · -- rest at the low end: below min ε₁ ε₂, whichever branch owns t vanishes
    intro t ht0 htε
    by_cases hlt : t < T₁
    · have h : concatCoeff A₁ A₂ T₁ t = A₁ t := by simp [concatCoeff, hlt]
      rw [h]
      exact hrest₁.1 t ht0 (lt_of_lt_of_le htε (min_le_left _ _))
    · have h : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by simp [concatCoeff, hlt]
      rw [h]
      replace hlt : T₁ ≤ t := not_lt.mp hlt
      have hε₂' : t - T₁ < ε₂ := by
        have := lt_of_lt_of_le htε (min_le_right ε₁ ε₂)
        linarith
      exact hrest₂.1 (t - T₁) (by linarith) hε₂'
  · -- rest at the high end
    intro t htlo hthi
    by_cases hlt : t < T₁
    · have h : concatCoeff A₁ A₂ T₁ t = A₁ t := by simp [concatCoeff, hlt]
      rw [h]
      have hεle : min ε₁ ε₂ ≤ ε₁ := min_le_left _ _
      exact hrest₁.2 t (by linarith) hlt.le
    · have h : concatCoeff A₁ A₂ T₁ t = A₂ (t - T₁) := by simp [concatCoeff, hlt]
      rw [h]
      replace hlt : T₁ ≤ t := not_lt.mp hlt
      have hεle : min ε₁ ε₂ ≤ ε₂ := min_le_right _ _
      exact hrest₂.2 (t - T₁) (by linarith) (by linarith)
  · -- starts at 1
    rw [concatLift_zero g₁ g₂ T₁ hT₁.le, hg₁0]
  · -- ends at v * u
    rw [concatLift_end g₁ g₂ T₁ T₂ hT₂, hg₂T, hg₁T]
  · -- the splice solves the concatenated equation, two-sided
    exact matrixLift_concat_Icc A₁ A₂ T₁ T₂ hT₁.le hT₂.le g₁ g₂ hg₂0 hseam hg₁ hg₂

-- Type-check verification (Core Principle 6)
#check @IsRestTransport
#check @restTransport_mem_unitary
#check @one_mem_restTransport
#check @star_mem_restTransport
#check @mul_mem_restTransport

-- Inline probe (Core Principle 6): the three laws COMPOSE — the set is
-- closed under the compound star (v · u), with the unitarity that the
-- inverse law needs supplied by the transfer, not assumed. This is the
-- shape the future Subgroup packaging will use.
example {u v : 𝔸} (hu : IsRestTransport u) (hv : IsRestTransport v) :
    IsRestTransport (star (v * u)) :=
  star_mem_restTransport (mul_mem_restTransport hu hv)

-- Inline probe: the transfer is consistent with the laws — the product of
-- two members is unitary via the SET, without touching either lift.
example {u v : 𝔸} (hu : IsRestTransport u) (hv : IsRestTransport v) :
    v * u ∈ unitary 𝔸 :=
  restTransport_mem_unitary (mul_mem_restTransport hu hv)

end TransportSet

/-! ## The subgroup packaging (session 858)

s857 defined `IsRestTransport` and proved the three membership laws against
it, then deliberately stopped short of constructing the `Subgroup` instance
rather than rush the subtype plumbing. This is that brick.

`restTransportSubgroup` is a `Subgroup (unitary 𝔸)`: the transports, carried
as elements of Mathlib's unitary group, with the three laws supplying
`one_mem'`, `mul_mem'` and `inv_mem'` directly. The point is not new
mathematics — every field is one of s857's theorems — but that the group
structure stops being three standalone lemmas and becomes an object the
Mathlib API applies to: `Subgroup.closure`, `≤`, `Subgroup.map` along a
group hom, and everything else that takes a `Subgroup` argument.

Two joints are worth naming because they are where a rushed version would
have gone wrong:

* **The multiplication order flips.** `Subgroup.mul_mem'` asks for
  `a * b ∈ S` from `ha : a ∈ S`, `hb : b ∈ S`, while
  `mul_mem_restTransport hu hv : IsRestTransport (v * u)` — because
  `transport_comp` (s854) composes *first `u`, then `v`* into `v * u`. So the
  arguments are supplied in the opposite order to the binders, and getting
  that backwards would still typecheck against a symmetric statement. It is
  not symmetric: the transports live in a noncommutative algebra.

* **Inversion is `star`, and that is a theorem, not a definition.**
  `Unitary.star_eq_inv` identifies the group inverse with `star`, and
  `star_mem_restTransport` (s857) is what makes `star u` a transport — which
  it proves *without* a unitarity premise, because
  `restTransport_mem_unitary` derives that from membership. The subgroup
  therefore needs no side conditions at all. -/

section SubgroupPackaging

open MatrixHorizontalLift in
/-- **The rest-transport subgroup of the unitary group.**

Carrier: those unitaries realised as the endpoint of a lift of an admissible
coefficient. The three s857 laws are the three fields; `star_eq_inv` turns
the `star` law into the inverse law. -/
def restTransportSubgroup : Subgroup (unitary 𝔸) where
  carrier := {u : unitary 𝔸 | IsRestTransport (u : 𝔸)}
  one_mem' := by
    show IsRestTransport ((1 : unitary 𝔸) : 𝔸)
    simpa using (one_mem_restTransport : IsRestTransport (1 : 𝔸))
  mul_mem' := by
    intro a b ha hb
    -- NOTE the order: `mul_mem_restTransport hu hv` gives `v * u`, because
    -- transport composes first-then-second into second * first (s854
    -- `transport_comp`). For `a * b` the first factor applied is `b`.
    show IsRestTransport ((a * b : unitary 𝔸) : 𝔸)
    simpa using mul_mem_restTransport (u := (b : 𝔸)) (v := (a : 𝔸)) hb ha
  inv_mem' := by
    intro a ha
    show IsRestTransport ((a⁻¹ : unitary 𝔸) : 𝔸)
    rw [← Unitary.star_eq_inv]
    simpa using star_mem_restTransport ha

@[simp] theorem mem_restTransportSubgroup {u : unitary 𝔸} :
    u ∈ restTransportSubgroup ↔ IsRestTransport (u : 𝔸) := Iff.rfl

/-- **The packaging is faithful: membership in the subgroup is exactly the
s857 predicate.** Stated over the ambient algebra, so a caller holding a
bare `u : 𝔸` with a unitarity proof can cross in either direction without
unfolding the subtype. -/
theorem mem_restTransportSubgroup_iff_of_mem_unitary {u : 𝔸} (hu : u ∈ unitary 𝔸) :
    (⟨u, hu⟩ : unitary 𝔸) ∈ restTransportSubgroup ↔ IsRestTransport u := Iff.rfl

/-- **Every rest transport is a member.** The bridge in the useful direction:
`restTransport_mem_unitary` (s857) supplies the unitarity, so a caller needs
only the transport property. -/
theorem restTransport_mem_subgroup {u : 𝔸} (hu : IsRestTransport u) :
    (⟨u, restTransport_mem_unitary hu⟩ : unitary 𝔸) ∈ restTransportSubgroup := hu

-- Type-check verification (Core Principle 6)
#check @restTransportSubgroup
#check @mem_restTransportSubgroup
#check @restTransport_mem_subgroup

-- Inline probe (Core Principle 6): the Mathlib API now applies — closure,
-- products of members, and inverses all typecheck through the instance
-- rather than through the standalone lemmas.
example {a b : unitary 𝔸} (ha : a ∈ restTransportSubgroup)
    (hb : b ∈ restTransportSubgroup) :
    a * b⁻¹ ∈ restTransportSubgroup :=
  mul_mem ha (inv_mem hb)

-- Inline probe: this is what the packaging buys that the lemmas did not —
-- `Subgroup.closure` of any set of transports is contained in it, a
-- statement that could not even be spelled before the instance existed.
example (S : Set (unitary 𝔸))
    (hS : ∀ x ∈ S, x ∈ (restTransportSubgroup : Subgroup (unitary 𝔸))) :
    Subgroup.closure S ≤ restTransportSubgroup :=
  (Subgroup.closure_le _).mpr hS

end SubgroupPackaging

end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry UnitaryBundleLift.matrixLift_mem_unitary_Icc
assert_no_sorry UnitaryBundleLift.exists_solOdeUnitary
assert_no_sorry UnitaryBundleLift.solOdeUnitary_unique_on_window
assert_no_sorry UnitaryBundleLift.exists_bundle_horizontalLift_unitary
assert_no_sorry UnitaryBundleLift.exists_bundle_horizontalLift_unitary_from
assert_no_sorry UnitaryBundleLift.restTransport_mem_unitary
assert_no_sorry UnitaryBundleLift.one_mem_restTransport
assert_no_sorry UnitaryBundleLift.star_mem_restTransport
assert_no_sorry UnitaryBundleLift.mul_mem_restTransport
assert_no_sorry UnitaryBundleLift.restTransportSubgroup
assert_no_sorry UnitaryBundleLift.mem_restTransportSubgroup
assert_no_sorry UnitaryBundleLift.mem_restTransportSubgroup_iff_of_mem_unitary
assert_no_sorry UnitaryBundleLift.restTransport_mem_subgroup
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 851): the non-abelian bundle-grade lift rides only Mathlib's
-- ODE API + this repository's Stage 2-4 and matrix bricks — no project axiom, no sorry,
-- no native_decide.
namespace PhysProof.UnitaryBundleLift
assert_pure_kernel matrixLift_mem_unitary_Icc
assert_pure_kernel exists_solOdeUnitary
assert_pure_kernel solOdeUnitary_unique_on_window
assert_pure_kernel exists_bundle_horizontalLift_unitary
assert_pure_kernel exists_bundle_horizontalLift_unitary_from
assert_pure_kernel restTransport_mem_unitary
assert_pure_kernel one_mem_restTransport
assert_pure_kernel star_mem_restTransport
assert_pure_kernel mul_mem_restTransport
assert_pure_kernel restTransportSubgroup
assert_pure_kernel mem_restTransportSubgroup
assert_pure_kernel mem_restTransportSubgroup_iff_of_mem_unitary
assert_pure_kernel restTransport_mem_subgroup
end PhysProof.UnitaryBundleLift
-- ============================================================
