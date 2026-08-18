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
end PhysProof.UnitaryBundleLift
-- ============================================================
