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
import Mathlib.Topology.Connected.PathConnected
import Mathlib.Analysis.Normed.Algebra.QuaternionExponential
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
      simp only [Function.comp_def, one_smul] at h3
      convert h3 using 1 <;> rfl)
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

/-! ## Does the rest condition cost anything? (session 864)

`IsRestTransport` (s857) carries five clauses on the defining data, and one of
them — `RestsAtEnds A T ε` — is not a physical requirement. It is a
*normalisation*: it was put there so that concatenation could glue two lifts
without a seam condition (s854/s861), and it has been carried ever since as an
admission price. The honest question the subgroup packaging (s858) left open is
whether that price is real: is `restTransportSubgroup` the group of *all*
transports, or only of the ones that happen to start and stop at rest?

This section answers it. `IsTransport` is the same predicate with the rest
clause deleted, and `isRestTransport_iff_isTransport` says the two agree. The
proof is s863's reparametrisation: re-time the path so it starts and stops at
rest, which changes the coefficient (`A ↝ dφ • (A ∘ φ)`) but not the endpoint
(`φ` fixes `0` and `T`). Every hypothesis `IsRestTransport` asks for survives
that substitution — anti-Hermitian-ness because `star` is trivial on the real
scalar, boundedness because `φ` maps the window into itself and the schedule's
speed is bounded (s864, `exists_restSchedule_bounded`).

So the answer is that the rest clause costs nothing, and
`restTransportSubgroup` is THE transport group. What it does *not* say is that
the rest clause is idle: the witnesses at the end of the section exhibit an
admissible connection that never rests, whose transport is a genuinely
non-identity rest transport. The normalisation is doing work; it just is not
narrowing the group. -/

section RestIsFree

/-- **Transport without the normalisation.** `u` is the endpoint of a lift of
an admissible coefficient — anti-Hermitian, norm-bounded — starting at `1`,
over a positive duration, with two-sided (`Icc`-grade) derivatives.

Exactly `IsRestTransport` minus `0 < ε` and `RestsAtEnds A T ε`. This is the
predicate a physicist would write; the rest clause is a device of the
construction, and the point of this section is that writing it down changes
nothing. -/
def IsTransport (u : 𝔸) : Prop :=
  ∃ (T : ℝ) (C : ℝ≥0) (A : ℝ → 𝔸) (g : ℝ → 𝔸),
    0 < T ∧
    (∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C) ∧
    (∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t) ∧
    g 0 = 1 ∧ g T = u ∧
    ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t

/-- **The introduction rule**, so callers never have to spell the existential.

DISCLOSURE (s864): this has the *conditional form* shape — the body is an
anonymous constructor projecting nine of its ten binders into an existential —
and `detect-conditional-form` reports it. That is the legitimate case the
pattern has: `IsTransport` is a **definition**, and this is its constructor,
not a theorem claiming content it did not earn. It carries no `.sorry-db`
record and is not counted as `done`, so it inflates nothing. The content of
this section is `isRestTransport_of_isTransport`, which is not of this
shape. -/
theorem isTransport_endpoint {T : ℝ} {C : ℝ≥0} {A g : ℝ → 𝔸} (hT : 0 < T)
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    IsTransport (g T) :=
  ⟨T, C, A, g, hT, hC, hanti, hg0, rfl, hg⟩

/-- **The easy direction: a rest transport is a transport.** Forgetting the two
clauses `IsTransport` does not carry. Stated for completeness — the content is
entirely in the converse. -/
theorem isTransport_of_isRestTransport {u : 𝔸} (hu : IsRestTransport u) :
    IsTransport u := by
  obtain ⟨T, _, C, A, g, hT, _, hC, hanti, _, hg0, hgT, hg⟩ := hu
  exact ⟨T, C, A, g, hT, hC, hanti, hg0, hgT, hg⟩

open MatrixHorizontalLift in
/-- **The rest clause is free: every transport is a rest transport.**

Given admissible data `(A, g)` on `[0, T]`, take `ε := T/4` — so `2ε < T`, the
condition s862 proved necessary and s863 proved sufficient — and reparametrise
by the rest schedule. The four things `IsRestTransport` asks about the new data
are each inherited:

* **at rest** — `reparam_mem_restingCoeffs`: `dφ • (A ∘ φ)` vanishes wherever
  `dφ` does, whatever `A` is. This is the clause being bought.
* **anti-Hermitian** — `star` is trivial on the real scalar `dφ t`, so the
  scalar passes through and `smul_neg` closes it.
* **bounded** — the `A`-factor is bounded because `φ` maps `[0, T]` into
  itself; the `dφ`-factor because the schedule's speed is continuous on a
  compact window (`exists_restSchedule_bounded`, s864).
* **endpoints** — `φ 0 = 0` and `φ T = T`, so `g ∘ φ` starts at `1` and ends
  where `g` ended. The transport is untouched; only the clock changed. -/
theorem isRestTransport_of_isTransport {u : 𝔸} (hu : IsTransport u) :
    IsRestTransport u := by
  obtain ⟨T, C, A, g, hT, hC, hanti, hg0, hgT, hg⟩ := hu
  have hε : (0 : ℝ) < T / 4 := by linarith
  have hTε : 2 * (T / 4) < T := by linarith
  obtain ⟨φ, dφ, D, h0, hTT, hmaps, hφ, hdφ, hDb⟩ :=
    exists_restSchedule_bounded hε hTε
  refine ⟨T, T / 4, D * C, fun t => dφ t • A (φ t), g ∘ φ,
    hT, hε, ?_, ?_, reparam_mem_restingCoeffs A φ dφ T (T / 4) hdφ,
    ?_, ?_, matrixLift_reparam A g φ dφ T hmaps hφ hg⟩
  · intro t ht
    show ‖dφ t • A (φ t)‖₊ ≤ D * C
    calc ‖dφ t • A (φ t)‖₊ ≤ ‖dφ t‖₊ * ‖A (φ t)‖₊ := nnnorm_smul_le _ _
      _ ≤ D * C := mul_le_mul' (hDb t ht) (hC _ (hmaps ht))
  · intro t ht
    show star (dφ t • A (φ t)) = -(dφ t • A (φ t))
    rw [star_smul, star_trivial, hanti _ (hmaps ht), smul_neg]
  · show g (φ 0) = 1
    rw [h0, hg0]
  · show g (φ T) = u
    rw [hTT, hgT]

/-- **The two predicates agree.** The headline of the session: the
normalisation in `IsRestTransport` is not a restriction on which unitaries are
reachable. -/
theorem isRestTransport_iff_isTransport {u : 𝔸} :
    IsRestTransport u ↔ IsTransport u :=
  ⟨isTransport_of_isRestTransport, isRestTransport_of_isTransport⟩

/-- **`restTransportSubgroup` is the transport group.** The subgroup built in
s858 out of the three rest-transport laws has, as its carrier, exactly the
unitaries reachable by *any* admissible connection.

This is what makes it worth calling a holonomy-type object: a group whose
membership test quantified over rest-normalised connections only would be a
sub-object of the physical one, and there would be no way to see from inside
whether the inclusion were proper. -/
@[simp] theorem mem_restTransportSubgroup_iff_isTransport {u : unitary 𝔸} :
    u ∈ restTransportSubgroup ↔ IsTransport (u : 𝔸) :=
  isRestTransport_iff_isTransport

/-- **Every transport lands in the subgroup**, from the raw ODE data. The
practical entry point: no `ε`, no rest condition, no existential to build. -/
theorem transport_mem_restTransportSubgroup {T : ℝ} {C : ℝ≥0} {A g : ℝ → 𝔸}
    (hT : 0 < T)
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hanti : ∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    (⟨g T, restTransport_mem_unitary (isRestTransport_of_isTransport
        (isTransport_endpoint hT hC hanti hg0 hg))⟩ : unitary 𝔸)
      ∈ restTransportSubgroup :=
  isRestTransport_of_isTransport (isTransport_endpoint hT hC hanti hg0 hg)

/-! ### The group is large: skew-adjoint elements exponentiate into it

`isRestTransport_iff_isTransport` says the group is not smaller than the
physical transports. It says nothing about how big that is, and a group can
be honestly characterised and still be `{1}`.

It is not. Every one-parameter subgroup `t ↦ exp(t a)` generated by a
skew-adjoint `a` is a lift of the *constant* connection `-a`, which is
admissible for free — bounded by `‖a‖₊`, anti-Hermitian because
`star (-a) = a`. So `exp a` is a transport for every `a` with `star a = -a`,
and by the section's main theorem, a rest transport.

This is the infinitesimal-to-global direction, and it is the side of the
holonomy story that Ambrose–Singer sharpens: there, the Lie algebra generated
by the *curvature* is what the holonomy group's identity component
exponentiates from. Nothing here computes a curvature — the connections in
this file live on an interval, where curvature is not yet defined — so this
brick is the trivial half of that statement, honestly labelled. -/

/-- **Every exponential of a skew-adjoint element is a transport.**

Witnessed by the constant connection `A ≡ -a` and its one-parameter lift
`g t = exp(t a)`, whose derivative `a * exp(t a)` is exactly `-((-a) * g t)`.
Mathlib's `hasDerivAt_exp_smul_const'` supplies the derivative; the rest is
`star_neg` and `exp_zero`. -/
theorem isTransport_exp {a : 𝔸} (ha : star a = -a) :
    IsTransport (NormedSpace.exp a) := by
  have hgT : (fun t : ℝ => NormedSpace.exp (t • a)) 1 = NormedSpace.exp a := by
    simp
  rw [← hgT]
  refine isTransport_endpoint (C := ‖a‖₊) (A := fun _ : ℝ => -a)
    (g := fun t : ℝ => NormedSpace.exp (t • a))
    one_pos (fun t _ => ?_) (fun t _ => ?_) ?_ (fun t _ => ?_)
  · show ‖-a‖₊ ≤ ‖a‖₊
    rw [nnnorm_neg]
  · show star (-a) = -(-a)
    rw [star_neg, ha, neg_neg]
  · show NormedSpace.exp ((0 : ℝ) • a) = 1
    rw [zero_smul, NormedSpace.exp_zero]
  · have h := hasDerivAt_exp_smul_const' (𝕂 := ℝ) a t
    refine (h.congr_deriv ?_).hasDerivWithinAt
    show a * NormedSpace.exp (t • a) = -(-a * NormedSpace.exp (t • a))
    rw [neg_mul, neg_neg]

/-- **…and therefore a rest transport, and a member of the subgroup.** The
group contains the whole exponential image of the skew-adjoint elements.

How much of the unitary group that is depends on `𝔸` and is NOT settled
here: for a C*-algebra the classical statement is that the exponentials
generate the identity component (Pedersen, *C\*-Algebras and their Automorphism
Groups*, 1.4.10), but that is a citation, not a theorem of this file, and
nothing below depends on it. -/
theorem exp_mem_restTransportSubgroup {a : 𝔸} (ha : star a = -a) :
    (⟨NormedSpace.exp a,
      restTransport_mem_unitary
        (isRestTransport_of_isTransport (isTransport_exp ha))⟩ : unitary 𝔸)
      ∈ restTransportSubgroup :=
  isRestTransport_of_isTransport (isTransport_exp ha)

/-! ### The clause is free, not idle (session 864)

A theorem that removes a hypothesis invites the reading "the hypothesis was
never binding". These three witnesses refute that reading over `ℂ`, where
anti-Hermitian means purely imaginary.

`A ≡ i` on `[0, 1]` is admissible — norm `1`, `star i = -i` — and rests at
*neither* end, for any `ε > 0`: it is nowhere zero. Its lift is
`g t = exp(-i t)`, and its transport `exp(-i)` is not `1`. So
`isRestTransport_of_isTransport` is applied to data that genuinely violates
the clause it establishes, and returns a genuinely non-identity element. -/

/-- **The constant connection `A ≡ i` never rests.** For every window and
every `ε > 0`: `RestsAtEnds` demands the coefficient vanish near `0`, and
`i ≠ 0`. -/
theorem constI_not_restsAtEnds {T ε : ℝ} (hε : 0 < ε) :
    ¬ MatrixHorizontalLift.RestsAtEnds (fun _ : ℝ => Complex.I) T ε := by
  rintro ⟨hlo, -⟩
  exact Complex.I_ne_zero (hlo 0 le_rfl hε)

/-- **`A ≡ i` is nonetheless admissible**, and its lift `t ↦ exp(-i t)` solves
the transport ODE on `[0, 1]` from `1`. -/
theorem isTransport_exp_neg_I :
    IsTransport (Complex.exp (-Complex.I)) := by
  have hgT : (fun t : ℝ => Complex.exp (-Complex.I * t)) 1
      = Complex.exp (-Complex.I) := by norm_num
  rw [← hgT]
  refine isTransport_endpoint (C := 1) (A := fun _ : ℝ => Complex.I)
    (g := fun t : ℝ => Complex.exp (-Complex.I * t))
    one_pos (fun t _ => ?_) (fun t _ => ?_) ?_ (fun t _ => ?_)
  · simp
  · simp
  · show Complex.exp (-Complex.I * ((0 : ℝ) : ℂ)) = 1
    norm_num
  · have hlin : HasDerivAt (fun t : ℝ => -Complex.I * (t : ℂ))
        (-Complex.I * 1) t :=
      (Complex.ofRealCLM.hasDerivAt (x := t)).const_mul (-Complex.I)
    have := hlin.cexp
    refine (this.congr_deriv ?_).hasDerivWithinAt
    show Complex.exp (-Complex.I * t) * (-Complex.I * 1)
      = -(Complex.I * Complex.exp (-Complex.I * t))
    ring

/-- **The transport produced is not the identity.** `exp(-i)` has imaginary
part `-sin 1 < 0`, and `1` has imaginary part `0`. Without this the previous
two witnesses would be compatible with the theorem only ever returning `1`. -/
theorem exp_neg_I_ne_one : Complex.exp (-Complex.I) ≠ 1 := by
  have hIm : (Complex.exp (-Complex.I)).im = Real.sin (-1) := by
    have : -Complex.I = ((-1 : ℝ) : ℂ) * Complex.I := by push_cast; ring
    rw [this, Complex.exp_ofReal_mul_I_im]
  intro h
  rw [h] at hIm
  have hpos : 0 < Real.sin 1 :=
    Real.sin_pos_of_pos_of_lt_pi one_pos (by linarith [Real.pi_gt_three])
  rw [Real.sin_neg] at hIm
  simp only [Complex.one_im] at hIm
  linarith

/-- **The two constructions agree.** The hand-built `ℂ` lift and the general
one-parameter lift reach the same element. The proofs are independent —
`HasDerivAt.cexp` versus `hasDerivAt_exp_smul_const'`, two different Mathlib
derivations of two different exponentials — so this is a cross-check on
`isTransport_exp`, not a restatement of it. -/
theorem exp_neg_I_agrees :
    Complex.exp (-Complex.I) = NormedSpace.exp (-Complex.I) :=
  congrFun Complex.exp_eq_exp_ℂ _

/-- **The general theorem reaches the concrete witness.** `-i` is skew-adjoint,
so `isTransport_exp` alone already delivers `exp(-i)` — which
`exp_neg_I_agrees` identifies with `isTransport_exp_neg_I`'s endpoint. -/
theorem isTransport_exp_neg_I_via_general :
    IsTransport (Complex.exp (-Complex.I)) := by
  rw [exp_neg_I_agrees]
  exact isTransport_exp (by simp)

/-- **The separation, assembled.** An admissible connection that rests at
neither end, whose transport is a non-identity element of the rest-transport
subgroup. The rest clause is free; it is not idle. -/
theorem restIsFree_separation :
    (∀ ε : ℝ, 0 < ε →
      ¬ MatrixHorizontalLift.RestsAtEnds (fun _ : ℝ => Complex.I) 1 ε) ∧
    IsRestTransport (Complex.exp (-Complex.I)) ∧
    Complex.exp (-Complex.I) ≠ 1 :=
  ⟨fun _ hε => constI_not_restsAtEnds hε,
   isRestTransport_of_isTransport isTransport_exp_neg_I,
   exp_neg_I_ne_one⟩


/-- **The set of unitaries realised as an exponential of a skew-adjoint
element.** Named so the *group* it generates can be talked about — the
exponential image is not itself closed under multiplication in a
noncommutative algebra, and it is the generated subgroup, not the image, that
the classical statements are about. -/
def expSkewSet : Set (unitary 𝔸) :=
  {u : unitary 𝔸 | ∃ a : 𝔸, star a = -a ∧ (u : 𝔸) = NormedSpace.exp a}

/-- **The sharpened lower bound: the whole group generated by the exponentials
lies inside.** `exp_mem_restTransportSubgroup` places each exponential in the
group; a group containing a set contains the subgroup it generates, and
`Subgroup.closure_le` is exactly that.

This is the bound worth stating, because the exponential *image* is not a
group and comparing a group to a non-group leaves the reader to do the closure
step in their head. -/
theorem closure_expSkew_le_restTransportSubgroup :
    Subgroup.closure (expSkewSet : Set (unitary 𝔸)) ≤ restTransportSubgroup := by
  rw [Subgroup.closure_le]
  rintro u ⟨a, ha, hu⟩
  exact mem_restTransportSubgroup_iff_isTransport.mpr (hu ▸ isTransport_exp ha)

/-! ### The upper bound: a transport traces a path through the unitaries

`isTransport_exp` bounds the group from below. This bounds it from above, and
the bound is not `unitary 𝔸` — it is the **path component of `1`** inside it.

The reason is already in the data and has never been said: a lift `g` is
differentiable on `[0, T]`, hence continuous there, and unitary at every time
by the s848 conservation law. So `g` *is* a path from `1` to `u` through the
unitary group; reparametrising `[0,T]` to Mathlib's `I` is the only work.

Together with the lower bound the picture is a sandwich, and over `ℂ` both
ends close (`U(1)` is path-connected, and `restTransportSubgroup_complex_eq_top`
computes the group directly). In an algebra whose unitary group is
disconnected the upper bound is strict — which is the honest reason
`restTransportSubgroup_complex_eq_top` is stated for `ℂ` and not in general. -/

open MatrixHorizontalLift in
/-- **Every transport is joined to `1` by a path of unitaries.** The lift is
the path: continuous because it is differentiable, unitary throughout by
`matrixLift_mem_unitary_Icc`, and `s ↦ g (T · s)` carries it onto `I`. -/
theorem transport_joinedIn_unitary {u : 𝔸} (hu : IsTransport u) :
    JoinedIn (unitary 𝔸 : Set 𝔸) 1 u := by
  obtain ⟨T, C, A, g, hT, hC, hanti, hg0, hgT, hg⟩ := hu
  have hcont : ContinuousOn g (Icc 0 T) := fun t ht => (hg t ht).continuousWithinAt
  have hunit : ∀ t ∈ Icc (0 : ℝ) T, g t ∈ unitary 𝔸 :=
    matrixLift_mem_unitary_Icc A g C hC hanti hg (by rw [hg0]; exact one_mem _)
  have hmaps : ∀ s : unitInterval, T * (s : ℝ) ∈ Icc (0 : ℝ) T := by
    intro s
    obtain ⟨hs0, hs1⟩ := s.2
    exact ⟨mul_nonneg hT.le hs0, by nlinarith⟩
  have hγ : Continuous fun s : unitInterval => g (T * (s : ℝ)) :=
    hcont.comp_continuous (continuous_const.mul continuous_subtype_val) hmaps
  refine ⟨⟨⟨fun s => g (T * (s : ℝ)), hγ⟩, ?_, ?_⟩, fun s => hunit _ (hmaps s)⟩
  · show g (T * ((0 : unitInterval) : ℝ)) = 1
    simp [hg0]
  · show g (T * ((1 : unitInterval) : ℝ)) = u
    simp [hgT]

/-- **The subgroup lies in the path component of the identity.** The subtype
form, which is the one the group API wants: `restTransportSubgroup` is
contained in `pathComponent (1 : unitary 𝔸)`.

This is a genuine constraint, not a restatement of unitarity: in an algebra
whose unitary group is disconnected it excludes every component but one. -/
theorem restTransportSubgroup_le_pathComponent (u : unitary 𝔸)
    (hu : u ∈ restTransportSubgroup) :
    u ∈ pathComponent (1 : unitary 𝔸) :=
  (transport_joinedIn_unitary
    (mem_restTransportSubgroup_iff_isTransport.mp hu)).joined_subtype

/-! ### The first complete determination: over `ℂ` the group is everything

Two bounds are now in hand for a general `𝔸`: the transport group contains
every `exp a` with `a` skew-adjoint (`isTransport_exp`), and it is contained in
`unitary 𝔸` (`restTransport_mem_unitary`, s857). Nothing so far says the two
bounds ever meet.

Over `ℂ` they do, and the argument is the abelian one: `‖u‖ = 1` forces
`u = exp(i·arg u)` (`Complex.norm_mul_exp_arg_mul_I`), and `i·arg u` is
skew-adjoint because `arg u` is real. So `restTransportSubgroup` over `ℂ` is
the whole unitary group — the `U(1)` holonomy group is all of `U(1)`, computed
rather than assumed.

**This does not generalise, and the file does not pretend it does.** The step
that is special to `ℂ` is surjectivity of `exp` onto the unitaries. In a
general C*-algebra the unitary group can be disconnected — `C(S¹)` is the
standard example, where the identity function is a unitary of winding number
`1` and no exponential of a skew-adjoint element reaches it — so there the
transport group is a *proper* subgroup. That is a citation (Pedersen, 1.4.10
and the following remarks), not a theorem here, and nothing below rests on
it. -/

/-- **Every unitary complex number is a transport.** `‖u‖ = 1` is exactly what
`Complex.norm_mul_exp_arg_mul_I` needs to give `u = exp(i·arg u)`, and the
exponent is skew-adjoint because `arg u` is real. -/
theorem isTransport_of_mem_unitary_complex {u : ℂ} (hu : u ∈ unitary ℂ) :
    IsTransport u := by
  have hstar : star u * u = 1 := (Unitary.mem_iff.mp hu).1
  have hsq : ‖u‖ * ‖u‖ = 1 := by
    calc ‖u‖ * ‖u‖ = ‖star u‖ * ‖u‖ := by rw [norm_star]
      _ = ‖star u * u‖ := (norm_mul _ _).symm
      _ = ‖(1 : ℂ)‖ := by rw [hstar]
      _ = 1 := norm_one
  have h1 : ‖u‖ = 1 := by nlinarith [norm_nonneg u]
  have hexp : Complex.exp ((Complex.arg u : ℂ) * Complex.I) = u := by
    have h := Complex.norm_mul_exp_arg_mul_I u
    rw [h1] at h
    simpa using h
  have hanti : star ((Complex.arg u : ℂ) * Complex.I)
      = -((Complex.arg u : ℂ) * Complex.I) := by
    simp
  rw [← hexp, congrFun Complex.exp_eq_exp_ℂ _]
  exact isTransport_exp hanti

/-- **The `U(1)` transport group is all of `U(1)`.** The first transport group
in this development that is *determined*, not merely bounded above and below.

Read against the general theorem, this is the abelian case of "which unitaries
are reachable by parallel transport": over `ℂ` the answer is all of them, and
the answer is a computation, not a hypothesis. -/
theorem restTransportSubgroup_complex_eq_top :
    (restTransportSubgroup : Subgroup (unitary ℂ)) = ⊤ := by
  ext u
  simp only [Subgroup.mem_top, iff_true, mem_restTransportSubgroup_iff_isTransport]
  exact isTransport_of_mem_unitary_complex u.2

/-- **…and the group is not the trivial one either**, so `= ⊤` is not `⊤ = ⊥`
in disguise: `exp(-i)` is a member (s864 separation) and is not `1`. -/
theorem restTransportSubgroup_complex_ne_bot :
    (restTransportSubgroup : Subgroup (unitary ℂ)) ≠ ⊥ := by
  intro h
  have hmem : (⟨Complex.exp (-Complex.I),
      restTransport_mem_unitary restIsFree_separation.2.1⟩ : unitary ℂ)
      ∈ (⊥ : Subgroup (unitary ℂ)) := by
    rw [← h]; exact restIsFree_separation.2.1
  exact restIsFree_separation.2.2
    (congrArg Subtype.val (Subgroup.mem_bot.mp hmem))

/-! ### The duration is a normalisation too (session 864)

`IsTransport` existentially quantifies the duration `T`, which is honest but
not canonical: the same unitary is reached over every window, and a predicate
that has to say "for some `T`" cannot be compared to one that fixes it.

Linear re-timing settles it. `φ s = (T/S)·s` carries `[0, S]` onto `[0, T]`,
and `matrixLift_reparam_cross` — the two-window chain rule, which was the
same-window one all along — transports the ODE. The coefficient picks up the
constant factor `T/S` and nothing else changes, so **the transport group does
not depend on the duration**, and `T = 1` is a canonical representative.

This is the third normalisation this session has shown free: the rest clause,
and now the clock's total length. Both were introduced for the convenience of
a construction, and neither narrows what is reachable. -/

/-- **Transport over a fixed duration.** `IsTransport` with `T` supplied rather
than quantified. -/
def IsTransportOn (T : ℝ) (u : 𝔸) : Prop :=
  ∃ (C : ℝ≥0) (A g : ℝ → 𝔸),
    (∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C) ∧
    (∀ t ∈ Icc (0 : ℝ) T, star (A t) = -A t) ∧
    g 0 = 1 ∧ g T = u ∧
    ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t

/-- **Unpacking**: `IsTransport` is `IsTransportOn` at some positive duration.
Pure existential bookkeeping, stated so the rescaling below can be applied
without re-deriving it at each use. -/
theorem isTransport_iff_exists_isTransportOn {u : 𝔸} :
    IsTransport u ↔ ∃ T, 0 < T ∧ IsTransportOn T u := by
  constructor
  · rintro ⟨T, C, A, g, hT, hC, hanti, hg0, hgT, hg⟩
    exact ⟨T, hT, C, A, g, hC, hanti, hg0, hgT, hg⟩
  · rintro ⟨T, hT, C, A, g, hC, hanti, hg0, hgT, hg⟩
    exact ⟨T, C, A, g, hT, hC, hanti, hg0, hgT, hg⟩

open MatrixHorizontalLift in
/-- **The duration is free.** Re-time by `φ s = (T/S)·s`: the coefficient
scales by the constant `T/S`, which preserves both admissibility conditions
(`star` is trivial on a real scalar; the norm bound picks up a constant
factor), and the endpoints go `0 ↦ 0`, `S ↦ T`. -/
theorem isTransportOn_rescale {S T : ℝ} {u : 𝔸} (hS : 0 < S) (hT : 0 < T)
    (h : IsTransportOn T u) : IsTransportOn S u := by
  obtain ⟨C, A, g, hC, hanti, hg0, hgT, hg⟩ := h
  set c : ℝ := T / S with hcdef
  have hcpos : 0 < c := div_pos hT hS
  have hcS : c * S = T := div_mul_cancel₀ T (ne_of_gt hS)
  have hmaps : Set.MapsTo (fun s : ℝ => c * s) (Icc 0 S) (Icc 0 T) := by
    rintro s ⟨hs0, hs1⟩
    exact ⟨mul_nonneg hcpos.le hs0, hcS ▸ mul_le_mul_of_nonneg_left hs1 hcpos.le⟩
  have hφ : ∀ s ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt (fun s : ℝ => c * s) c (Icc 0 S) s := by
    intro s _
    simpa using ((hasDerivAt_id s).const_mul c).hasDerivWithinAt
  have hcnn : ‖c‖₊ ≤ Real.toNNReal c := by
    rw [← NNReal.coe_le_coe, coe_nnnorm, Real.coe_toNNReal', Real.norm_eq_abs,
      abs_of_pos hcpos]
    exact le_max_left _ _
  refine ⟨Real.toNNReal c * C, fun s => c • A (c * s), g ∘ (fun s : ℝ => c * s),
    ?_, ?_, ?_, ?_, matrixLift_reparam_cross A g (fun s : ℝ => c * s)
      (fun _ => c) S T hmaps hφ hg⟩
  · intro s hs
    show ‖c • A (c * s)‖₊ ≤ Real.toNNReal c * C
    calc ‖c • A (c * s)‖₊ ≤ ‖c‖₊ * ‖A (c * s)‖₊ := nnnorm_smul_le _ _
      _ ≤ Real.toNNReal c * C := mul_le_mul' hcnn (hC _ (hmaps hs))
  · intro s hs
    show star (c • A (c * s)) = -(c • A (c * s))
    rw [star_smul, star_trivial, hanti _ (hmaps hs), smul_neg]
  · show g (c * 0) = 1
    rw [mul_zero, hg0]
  · show g (c * S) = u
    rw [hcS, hgT]

/-- **`T = 1` is canonical.** The transport group is the set of time-`1`
endpoints of bounded anti-Hermitian ODEs from `1`, with no duration to
quantify away. -/
theorem isTransport_iff_isTransportOn_one {u : 𝔸} :
    IsTransport u ↔ IsTransportOn 1 u := by
  constructor
  · intro h
    obtain ⟨T, hT, hOn⟩ := isTransport_iff_exists_isTransportOn.mp h
    exact isTransportOn_rescale one_pos hT hOn
  · intro h
    exact isTransport_iff_exists_isTransportOn.mpr ⟨1, one_pos, h⟩

@[simp] theorem mem_restTransportSubgroup_iff_isTransportOn_one {u : unitary 𝔸} :
    u ∈ restTransportSubgroup ↔ IsTransportOn 1 (u : 𝔸) :=
  isRestTransport_iff_isTransport.trans isTransport_iff_isTransportOn_one

-- Type-check verification (Core Principle 6)
#check @IsTransport
#check @isTransport_endpoint
#check @isRestTransport_of_isTransport
#check @isRestTransport_iff_isTransport
#check @mem_restTransportSubgroup_iff_isTransport
#check @transport_mem_restTransportSubgroup
#check @isTransport_exp
#check @exp_mem_restTransportSubgroup
#check @restIsFree_separation
#check @transport_joinedIn_unitary
#check @restTransportSubgroup_le_pathComponent
#check @restTransportSubgroup_complex_eq_top
#check @closure_expSkew_le_restTransportSubgroup
#check @isTransportOn_rescale
#check @isTransport_iff_isTransportOn_one

-- Inline probe (Core Principle 6): the equivalence is usable in the direction
-- that matters — a caller holding raw ODE data gets Mathlib's group API.
example {a b : unitary 𝔸} (ha : IsTransport (a : 𝔸)) (hb : IsTransport (b : 𝔸)) :
    IsTransport ((a * b⁻¹ : unitary 𝔸) : 𝔸) :=
  mem_restTransportSubgroup_iff_isTransport.mp
    (mul_mem (mem_restTransportSubgroup_iff_isTransport.mpr ha)
      (inv_mem (mem_restTransportSubgroup_iff_isTransport.mpr hb)))

end RestIsFree

/-! ## The rectangle holonomy: where curvature first meets holonomy (session 865)

Everything in the `RestIsFree` section above lives on an *interval*, where
there is no curvature to compute. The first object with one is a rectangle,
and this section builds the smallest honest version of it: a connection whose
two components are the **constants** `a` and `b`.

For constant components the four edge transports are exactly four
exponentials — `isTransport_exp` supplies each — and `rectHolonomy` is their
composite in the order the s854 composition law prescribes (first-then-second
becomes second-times-first). Two things are worth stating plainly about what
that does and does not establish:

* **(s865, since superseded.)** The identification of `rectHolonomy` with *the
  holonomy of a rectangle* was by construction, not by theorem: there was no
  two-parameter connection object, so nothing to derive the four edges from,
  and the definition recorded the convention. **s867 closed this**:
  `transport_const_eq_exp` shows the constant-coefficient transport *is* the
  exponential (uniqueness, not just existence), and
  `rectHolonomy_eq_edge_composite` shows that for *arbitrary* lifts of the two
  edge ODEs from `1`, the composite of the four edge transports equals
  `rectHolonomy a b S T`. The convention is now forced.
* The flatness result below is the **trivial half** of Ambrose–Singer. For
  constant components the field strength `∂₁A₂ − ∂₂A₁ + [A₁, A₂]` loses its
  derivative terms, so flatness *is* `Commute a b`, and the holonomy collapses
  because commuting exponentials cancel in pairs. The hard direction — that
  curvature *generates* the holonomy algebra — needs the `O(ε²)` expansion of
  a non-constant rectangle and is not attempted here. -/

section RectangleHolonomy

/-- **Composition at the physical grade.** The s857 laws, restated over
`IsTransport` now that the two predicates are known to agree — so a caller
composing transports never has to mention the rest normalisation. Note the
order: `transport_comp` (s854) composes *first `u`, then `v`* into `v * u`. -/
theorem isTransport_mul {u v : 𝔸} (hu : IsTransport u) (hv : IsTransport v) :
    IsTransport (v * u) :=
  isTransport_of_isRestTransport
    (mul_mem_restTransport (isRestTransport_of_isTransport hu)
      (isRestTransport_of_isTransport hv))

/-- **The identity at the physical grade.** -/
theorem isTransport_one : IsTransport (1 : 𝔸) :=
  isTransport_of_isRestTransport one_mem_restTransport

/-- **Reversal at the physical grade.** -/
theorem isTransport_star {u : 𝔸} (hu : IsTransport u) : IsTransport (star u) :=
  isTransport_of_isRestTransport
    (star_mem_restTransport (isRestTransport_of_isTransport hu))

/-- **Skew-adjointness survives real scaling.** `star` is trivial on the
scalar, so the sign passes straight through. Used four times below and once in
`isRestTransport_of_isTransport`, where it is inlined. -/
theorem star_smul_eq_neg {a : 𝔸} (ha : star a = -a) (r : ℝ) :
    star (r • a) = -(r • a) := by
  rw [star_smul, star_trivial, ha, smul_neg]

/-- **`exp` and its inverse.** Stated without `exp_neg`, which wants an `Inv`
the ambient algebra need not have: `x` commutes with `-x`, so
`exp_add_of_commute` and `exp_zero` do it directly. -/
theorem exp_mul_exp_neg (x : 𝔸) :
    NormedSpace.exp x * NormedSpace.exp (-x) = 1 := by
  -- `exp_add_of_commute` is stated over `ℚ` (it needs `CharZero`); restricting
  -- the ℝ-algebra structure supplies that, the same way Mathlib's own
  -- quaternion file does.
  letI : NormedAlgebra ℚ 𝔸 := NormedAlgebra.restrictScalars ℚ ℝ 𝔸
  rw [← NormedSpace.exp_add_of_commute ((Commute.refl x).neg_right),
    add_neg_cancel, NormedSpace.exp_zero]

/-- **The holonomy of a coordinate rectangle with constant components.**

The four edges of the `S × T` rectangle, traversed bottom → right → top
backwards → left backwards, transport by `exp(-(S•a))`, `exp(-(T•b))`,
`exp(S•a)`, `exp(T•b)` respectively; composing in the s854 order gives the
group commutator below. -/
noncomputable def rectHolonomy (a b : 𝔸) (S T : ℝ) : 𝔸 :=
  NormedSpace.exp (T • b) * NormedSpace.exp (S • a)
    * NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a))

/-- **The rectangle holonomy is a transport.** Each of the four factors is
`exp` of a skew-adjoint element, hence a transport (`isTransport_exp`), and the
group law does the rest. So the object below is a member of
`restTransportSubgroup`, not merely a product of unitaries. -/
theorem rectHolonomy_isTransport {a b : 𝔸} (ha : star a = -a) (hb : star b = -b)
    (S T : ℝ) : IsTransport (rectHolonomy a b S T) := by
  have h1 : IsTransport (NormedSpace.exp (T • b)) :=
    isTransport_exp (star_smul_eq_neg hb T)
  have h2 : IsTransport (NormedSpace.exp (S • a)) :=
    isTransport_exp (star_smul_eq_neg ha S)
  have h3 : IsTransport (NormedSpace.exp (-(T • b))) :=
    isTransport_exp (by rw [star_neg, star_smul_eq_neg hb T])
  have h4 : IsTransport (NormedSpace.exp (-(S • a))) :=
    isTransport_exp (by rw [star_neg, star_smul_eq_neg ha S])
  exact isTransport_mul h4 (isTransport_mul h3 (isTransport_mul h2 h1))

/-- **Flat ⟹ trivial: commuting components give holonomy `1`.**

With `a` and `b` commuting, all four exponentials commute pairwise, so the
middle pair can be swapped and the product falls into two cancelling halves.
This is the trivial half of Ambrose–Singer, at the only grade this development
currently reaches: for *constant* components the field strength
`∂₁A₂ − ∂₂A₁ + [A₁, A₂]` is just `[a, b]`, so the hypothesis is flatness. -/
theorem rectHolonomy_eq_one_of_commute {a b : 𝔸} (h : Commute a b) (S T : ℝ) :
    rectHolonomy a b S T = 1 := by
  have hc : Commute (S • a) (-(T • b)) := ((h.smul_left S).smul_right T).neg_right
  have h23 : NormedSpace.exp (S • a) * NormedSpace.exp (-(T • b))
      = NormedSpace.exp (-(T • b)) * NormedSpace.exp (S • a) := hc.exp
  calc rectHolonomy a b S T
      = NormedSpace.exp (T • b) * NormedSpace.exp (S • a)
        * NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a)) := rfl
    _ = NormedSpace.exp (T • b) * (NormedSpace.exp (S • a)
          * NormedSpace.exp (-(T • b))) * NormedSpace.exp (-(S • a)) := by
        rw [mul_assoc (NormedSpace.exp (T • b))]
    _ = NormedSpace.exp (T • b) * (NormedSpace.exp (-(T • b))
          * NormedSpace.exp (S • a)) * NormedSpace.exp (-(S • a)) := by rw [h23]
    _ = (NormedSpace.exp (T • b) * NormedSpace.exp (-(T • b)))
          * (NormedSpace.exp (S • a) * NormedSpace.exp (-(S • a))) := by
        rw [← mul_assoc (NormedSpace.exp (T • b)), mul_assoc]
    _ = 1 := by rw [exp_mul_exp_neg, exp_mul_exp_neg, mul_one]

/-- **The same statement with the curvature written out.** For constant
components the field strength is the commutator, and `⁅a, b⁆ = 0` is exactly
the hypothesis above. Stated separately so the flatness reading is on the page
rather than in a docstring. -/
theorem rectHolonomy_eq_one_of_curvature_zero {a b : 𝔸} (hF : a * b - b * a = 0)
    (S T : ℝ) : rectHolonomy a b S T = 1 :=
  rectHolonomy_eq_one_of_commute ((commute_iff_eq a b).mpr (sub_eq_zero.mp hF)) S T

/-! ### The non-flat witness: quaternions, and the SU(2) sign

`rectHolonomy_eq_one_of_commute` deletes the holonomy under a hypothesis, and
by this development's own standard (s864, "free is not idle") that invites the
reading "the holonomy is always `1`". It is not.

Quaternions are the smallest algebra here with a non-commuting pair of
skew-adjoint elements: `i` and `j`, both purely imaginary, with `ij = k` and
`ji = -k`. Over a quarter-turn window the four edge exponentials are exactly
`±i` and `±j` — `Quaternion.exp_of_re_eq_zero` is the closed form — and the
composite is

  `j · i · (-j) · (-i) = (ji)(ji)ᶜʸᶜ = -1`.

The value is not an accident of the window: `-1` is the sign a spinor picks up
under a `2π` rotation, and this rectangle is exactly the `SU(2)` commutator
that produces it. It is also, concretely, an element of the transport group
that is not `1`, which is what makes the flatness theorem a theorem about
flatness rather than about everything. -/

/-- **`StarModule ℝ ℍ`, which Mathlib proves but does not package.**
`Quaternion.star_smul` is the fact (`star (s • a) = s • star a`); the
`StarModule` class is what `IsRestTransport`'s variable block asks for, and no
instance carries it. Declared here rather than worked around, and flagged as an
upstream candidate — if Mathlib ever adds one this declaration should go, since
two instances of the same class on the same type is a diamond waiting to
happen. -/
instance : StarModule ℝ (Quaternion ℝ) where
  star_smul r a := by rw [Quaternion.star_smul, star_trivial r]

/-- `i`, as a quaternion. Mathlib carries no such constant — quaternions are a
four-field structure — so the two units used here are named locally. -/
def quatI : Quaternion ℝ := ⟨0, 1, 0, 0⟩

/-- `j`, as a quaternion. -/
def quatJ : Quaternion ℝ := ⟨0, 0, 1, 0⟩

@[simp] theorem quatI_re : quatI.re = 0 := rfl
@[simp] theorem quatJ_re : quatJ.re = 0 := rfl

/-- **Both units are skew-adjoint**, so both are admissible connection
components. -/
theorem star_quatI : star quatI = -quatI := by
  ext <;> simp [quatI]

theorem star_quatJ : star quatJ = -quatJ := by
  ext <;> simp [quatJ]

/-- **They do not commute** — so the flatness hypothesis of
`rectHolonomy_eq_one_of_commute` is a genuine restriction on admissible
connections, not a condition every pair satisfies. -/
theorem quatI_not_commute_quatJ : ¬ Commute quatI quatJ := by
  intro h
  have h2 := congrArg (fun q : Quaternion ℝ => q.imK) h
  norm_num [quatI, quatJ] at h2

/-- **The curvature of the `(i, j)` connection is nonzero**, written as the
commutator that `rectHolonomy_eq_one_of_curvature_zero` asks to vanish. -/
theorem quat_curvature_ne_zero : quatI * quatJ - quatJ * quatI ≠ 0 := by
  intro h
  exact quatI_not_commute_quatJ ((commute_iff_eq _ _).mpr (sub_eq_zero.mp h))

theorem norm_quatI : ‖quatI‖ = 1 := by
  have h : ‖quatI‖ * ‖quatI‖ = 1 := by
    rw [← Quaternion.normSq_eq_norm_mul_self]
    simp [quatI, Quaternion.normSq_def']
  nlinarith [norm_nonneg quatI]

theorem norm_quatJ : ‖quatJ‖ = 1 := by
  have h : ‖quatJ‖ * ‖quatJ‖ = 1 := by
    rw [← Quaternion.normSq_eq_norm_mul_self]
    simp [quatJ, Quaternion.normSq_def']
  nlinarith [norm_nonneg quatJ]

/-- **A quarter turn about a unit imaginary axis exponentiates to the axis.**
`Quaternion.exp_of_re_eq_zero` is the closed form `cos‖q‖ + (sin‖q‖/‖q‖)·q`; at
`‖q‖ = π/2` the cosine dies and the sine is `1`, so the scale factor is exactly
the one that undoes the `π/2`. -/
theorem exp_quarter_turn (q : Quaternion ℝ) (hre : q.re = 0) (hn : ‖q‖ = 1) :
    NormedSpace.exp ((Real.pi / 2) • q) = q := by
  have hpos : (0 : ℝ) < Real.pi / 2 := by linarith [Real.pi_pos]
  have hnorm : ‖(Real.pi / 2) • q‖ = Real.pi / 2 := by
    rw [norm_smul, hn, mul_one, Real.norm_eq_abs, abs_of_pos hpos]
  have hre' : ((Real.pi / 2) • q).re = 0 := by simp [hre]
  rw [Quaternion.exp_of_re_eq_zero _ hre', hnorm, Real.cos_pi_div_two,
    Real.sin_pi_div_two, smul_smul, one_div, inv_mul_cancel₀ (ne_of_gt hpos),
    one_smul, Quaternion.coe_zero, zero_add]

/-- **…and the reverse quarter turn to the opposite axis.** The same lemma at
`-q`, which is what `-((π/2) • q)` is. -/
theorem exp_neg_quarter_turn (q : Quaternion ℝ) (hre : q.re = 0) (hn : ‖q‖ = 1) :
    NormedSpace.exp (-((Real.pi / 2) • q)) = -q := by
  rw [← smul_neg]
  exact exp_quarter_turn (-q) (by simp [hre]) (by simpa using hn)

/-- **The non-flat rectangle holonomy is `-1`.**

The four edge transports of the `(i, j)` connection over a quarter-turn window
are `j`, `i`, `-j`, `-i`; composing gives `ji · ji` with the middle signs
cancelling, and `(ji)² = (-k)² = -1`.

So the flatness hypothesis of `rectHolonomy_eq_one_of_commute` is doing work:
drop it and the holonomy is not `1`. And the value is the one the physics
predicts — `-1` is the sign a spinor acquires under a `2π` rotation, and this
rectangle is the `SU(2)` commutator that produces it. -/
theorem rectHolonomy_quatI_quatJ :
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) = -1 := by
  simp only [rectHolonomy, exp_quarter_turn quatI rfl norm_quatI,
    exp_quarter_turn quatJ rfl norm_quatJ,
    exp_neg_quarter_turn quatI rfl norm_quatI,
    exp_neg_quarter_turn quatJ rfl norm_quatJ]
  ext <;> norm_num [quatI, quatJ, Quaternion.re_one, Quaternion.imI_one,
    Quaternion.imJ_one, Quaternion.imK_one]

/-- **…and `-1 ≠ 1`, so this is a genuinely nontrivial element of the transport
group.** Together with `rectHolonomy_isTransport` and `quat_curvature_ne_zero`:
a curvature that does not vanish, a holonomy that is not the identity, and both
inside `restTransportSubgroup`. -/
theorem rectHolonomy_quatI_quatJ_ne_one :
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) ≠ 1 := by
  rw [rectHolonomy_quatI_quatJ]
  intro h
  have h2 := congrArg (fun q : Quaternion ℝ => q.re) h
  norm_num [Quaternion.re_one] at h2

/-- **The whole picture at one point.** A connection whose curvature does not
vanish, whose rectangle holonomy is a member of the transport group, and whose
value there is `-1` rather than `1`.

Read against `rectHolonomy_eq_one_of_curvature_zero`, this is the pair that
makes the flatness result a statement about flatness: same construction, same
grade, curvature on versus curvature off, and the answers differ. -/
theorem quat_nonflat_separation :
    quatI * quatJ - quatJ * quatI ≠ 0 ∧
    IsTransport (rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2)) ∧
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) = -1 ∧
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) ≠ 1 :=
  ⟨quat_curvature_ne_zero,
   rectHolonomy_isTransport star_quatI star_quatJ _ _,
   rectHolonomy_quatI_quatJ,
   rectHolonomy_quatI_quatJ_ne_one⟩

/-! ### The second complete determination: over `ℍ` the group is all of `SU(2)`

`restTransportSubgroup_complex_eq_top` (s864) determined the group over `ℂ`,
and that is the abelian case — the answer `U(1)` was compatible with the whole
development being blind to non-commutativity.

The unit quaternions **are** `SU(2)`, and the same answer holds there: every
unit quaternion is `exp` of an imaginary one, by the axis–angle decomposition.
Where `ℂ` used `arg` (a branch choice on a circle), this uses `arccos` on the
real part and normalises the imaginary part to an axis — the two are the same
argument at different ranks, and the quaternion one is the first *non-abelian*
determination in this development.

`rectHolonomy_quatI_quatJ` sits inside this group: `-1` is `SU(2)`'s central
element, so the `s865` witness is not an outlier of the construction but an
ordinary member with a name in physics. -/

/-- **The axis–angle exponential.** For a unit imaginary `n` and `θ > 0`,
`exp(θ·n) = cos θ + sin θ · n`. The `sin‖q‖/‖q‖` factor of
`Quaternion.exp_of_re_eq_zero` cancels the `θ` exactly. -/
theorem exp_axis_angle (n : Quaternion ℝ) (hre : n.re = 0) (hn : ‖n‖ = 1)
    (θ : ℝ) (hθ : 0 < θ) :
    NormedSpace.exp (θ • n) = ↑(Real.cos θ) + Real.sin θ • n := by
  have hnorm : ‖θ • n‖ = θ := by
    rw [norm_smul, hn, mul_one, Real.norm_eq_abs, abs_of_pos hθ]
  have hre' : (θ • n).re = 0 := by simp [hre]
  rw [Quaternion.exp_of_re_eq_zero _ hre', hnorm, smul_smul,
    div_mul_cancel₀ _ (ne_of_gt hθ)]

/-- **The real part and the imaginary part split the norm.** -/
theorem normSq_split (u : Quaternion ℝ) :
    Quaternion.normSq u = u.re ^ 2 + Quaternion.normSq u.im := by
  simp [Quaternion.normSq_def', Quaternion.im]
  ring

/-- **Every unit quaternion is a transport.** Axis–angle: write `u` as
`cos θ + sin θ · n` with `θ = arccos (re u)` and `n` the normalised imaginary
part; then `u = exp(θ·n)` and `θ·n` is skew-adjoint because it is imaginary.

The degenerate case `im u = 0` is `u = ±1`, and `-1 = exp(π·i)`. -/
theorem isTransport_of_mem_unitary_quaternion {u : Quaternion ℝ}
    (hu : u ∈ unitary (Quaternion ℝ)) : IsTransport u := by
  have hstar : star u * u = 1 := (Unitary.mem_iff.mp hu).1
  have hsq : ‖u‖ * ‖u‖ = 1 := by
    calc ‖u‖ * ‖u‖ = ‖star u‖ * ‖u‖ := by rw [Quaternion.norm_star]
      _ = ‖star u * u‖ := (norm_mul _ _).symm
      _ = ‖(1 : Quaternion ℝ)‖ := by rw [hstar]
      _ = 1 := norm_one
  have hns : Quaternion.normSq u = 1 := by
    rw [Quaternion.normSq_eq_norm_mul_self, hsq]
  have hsplit := normSq_split u
  by_cases him : u.im = 0
  · -- `u = ↑(re u)` with `(re u)² = 1`
    have hre2 : u.re ^ 2 = 1 := by
      rw [him] at hsplit; simpa [hns] using hsplit.symm
    have hu' : (↑u.re : Quaternion ℝ) = u := by
      conv_rhs => rw [← Quaternion.re_add_im u]
      rw [him, add_zero]
    have hfac : (u.re - 1) * (u.re + 1) = 0 := by nlinarith
    rcases mul_eq_zero.mp hfac with h | h
    · have h1 : u.re = 1 := by linarith
      rw [← hu', h1]
      simpa using isTransport_one
    · have h1 : u.re = -1 := by linarith
      -- `u = -1 = exp(π · i)`
      have hpi := exp_axis_angle quatI rfl norm_quatI Real.pi Real.pi_pos
      rw [Real.cos_pi, Real.sin_pi, zero_smul, add_zero] at hpi
      rw [← hu', h1, ← hpi]
      exact isTransport_exp (Quaternion.star_eq_neg.mpr (by simp [quatI]))
  · -- the generic case
    set m : ℝ := ‖u.im‖ with hmdef
    have hmpos : 0 < m := norm_pos_iff.mpr him
    set n : Quaternion ℝ := m⁻¹ • u.im with hndef
    have hnre : n.re = 0 := by simp [hndef]
    have hnn : ‖n‖ = 1 := by
      rw [hndef, norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hmpos),
        ← hmdef, inv_mul_cancel₀ (ne_of_gt hmpos)]
    have hm2 : m ^ 2 = 1 - u.re ^ 2 := by
      have : Quaternion.normSq u.im = m * m := Quaternion.normSq_eq_norm_mul_self u.im
      rw [this] at hsplit
      nlinarith [hns, hsplit]
    have hre_lt : u.re < 1 := by nlinarith [hmpos]
    have hre_le : u.re ≤ 1 := le_of_lt hre_lt
    have hre_ge : -1 ≤ u.re := by nlinarith [hmpos]
    set θ : ℝ := Real.arccos u.re with hθdef
    have hθpos : 0 < θ := Real.arccos_pos.mpr hre_lt
    have hcos : Real.cos θ = u.re := Real.cos_arccos hre_ge hre_le
    have hsin : Real.sin θ = m := by
      rw [hθdef, Real.sin_arccos, ← hm2]
      exact Real.sqrt_sq hmpos.le
    have hexp : NormedSpace.exp (θ • n) = u := by
      rw [exp_axis_angle n hnre hnn θ hθpos, hcos, hsin, hndef, smul_smul,
        mul_inv_cancel₀ (ne_of_gt hmpos), one_smul, Quaternion.re_add_im]
    rw [← hexp]
    exact isTransport_exp (Quaternion.star_eq_neg.mpr (by simp [hnre]))

/-- **The `SU(2)` transport group is all of `SU(2)`.** The first *non-abelian*
transport group in this development that is determined rather than bounded.

`rectHolonomy_quatI_quatJ`'s `-1` is a member of this group by construction;
what this adds is that so is everything else. -/
theorem restTransportSubgroup_quaternion_eq_top :
    (restTransportSubgroup : Subgroup (unitary (Quaternion ℝ))) = ⊤ := by
  ext u
  simp only [Subgroup.mem_top, iff_true, mem_restTransportSubgroup_iff_isTransport]
  exact isTransport_of_mem_unitary_quaternion u.2

/-- **`i` is a unit quaternion.** `star i · i = -i · i = -(i²) = 1`. -/
theorem quatI_mem_unitary : quatI ∈ unitary (Quaternion ℝ) := by
  refine Unitary.mem_iff.mpr ⟨?_, ?_⟩ <;>
    · rw [star_quatI]
      ext <;> norm_num [quatI, Quaternion.re_one, Quaternion.imI_one,
        Quaternion.imJ_one, Quaternion.imK_one]

/-- **`j` is a unit quaternion.** -/
theorem quatJ_mem_unitary : quatJ ∈ unitary (Quaternion ℝ) := by
  refine Unitary.mem_iff.mpr ⟨?_, ?_⟩ <;>
    · rw [star_quatJ]
      ext <;> norm_num [quatJ, Quaternion.re_one, Quaternion.imI_one,
        Quaternion.imJ_one, Quaternion.imK_one]

/-- **The transport group over `ℍ` is genuinely non-abelian.**

Everything proved before s865 was compatible with the whole development being
blind to non-commutativity: `restTransportSubgroup_complex_eq_top` determined an
abelian group, and no statement anywhere forced two transports to fail to
commute. This is the witness that they do — `i` and `j` are both unit
quaternions, hence both members by
`restTransportSubgroup_quaternion_eq_top`, and `ij ≠ ji`.

It is also where the s865 rectangle comes from: `rectHolonomy quatI quatJ` is
the group commutator of exactly these two members, and its value `-1` is the
extent to which they fail to commute. -/
theorem restTransportSubgroup_quaternion_noncommutative :
    ∃ a b : unitary (Quaternion ℝ),
      a ∈ (restTransportSubgroup : Subgroup (unitary (Quaternion ℝ))) ∧
      b ∈ (restTransportSubgroup : Subgroup (unitary (Quaternion ℝ))) ∧
      a * b ≠ b * a := by
  refine ⟨⟨quatI, quatI_mem_unitary⟩, ⟨quatJ, quatJ_mem_unitary⟩,
    restTransportSubgroup_quaternion_eq_top ▸ Subgroup.mem_top _,
    restTransportSubgroup_quaternion_eq_top ▸ Subgroup.mem_top _, ?_⟩
  intro h
  exact quatI_not_commute_quatJ ((commute_iff_eq _ _).mpr (congrArg Subtype.val h))

-- Type-check verification (Core Principle 6)
#check @rectHolonomy
#check @rectHolonomy_isTransport
#check @rectHolonomy_eq_one_of_commute
#check @rectHolonomy_eq_one_of_curvature_zero
#check @rectHolonomy_quatI_quatJ
#check @quat_nonflat_separation
#check @exp_axis_angle
#check @restTransportSubgroup_quaternion_eq_top
#check @restTransportSubgroup_quaternion_noncommutative

end RectangleHolonomy

/-! ## Existence and uniqueness at the physical grade (session 867)

Everything above takes a lift `g` as given. That is honest but incomplete: a
group whose members are "endpoints of lifts" says nothing until lifts are known
to exist, and says nothing *well-defined* until they are known to be unique.

Both are available — `exists_horizontalLift_Icc_of_linear` and
`horizontalLift_Icc_unique_of_linear` (s850, Picard–Lindelöf and Grönwall at
the general-linear Banach grade) — and this section carries them across to
`IsTransport` by reading `a ↦ A t · a` as a bounded operator.

The consequence worth naming: **a connection has a transport, and it has only
one**. `transport_const_eq_exp` then identifies it in the constant case, which
is what turns s865's `rectHolonomy` from a definition recording a convention
into the composite of four objects that exist and are determined. -/

section ExistenceUniqueness

/-- The multiplication operator `a ↦ A t · a`, bounded by `‖A t‖`. This is the
whole translation between the algebra-valued ODE and the Banach-space one. -/
private theorem opNorm_mulOp_le {C : ℝ≥0} {A : ℝ → 𝔸} {S : Set ℝ}
    (hC : ∀ t ∈ S, ‖A t‖₊ ≤ C) :
    ∀ t ∈ S, ‖ContinuousLinearMap.mul ℝ 𝔸 (A t)‖ ≤ (C : ℝ) :=
  fun t ht => (ContinuousLinearMap.opNorm_mul_apply_le ℝ 𝔸 (A t)).trans
    (by exact_mod_cast hC t ht)

/-- **Every admissible connection has a transport.** Picard–Lindelöf at the
general-linear grade, read through the multiplication operator: a continuous,
norm-bounded, anti-Hermitian coefficient on `[0, T]` has a lift from `1`, and
its endpoint is a member of the transport group.

Before this, `IsTransport` could in principle have been satisfied by nothing
but the objects other theorems handed it. -/
theorem exists_transport_of_coefficient {T : ℝ} (hT : 0 < T) {C : ℝ≥0} {A : ℝ → 𝔸}
    (hC : ∀ t, ‖A t‖₊ ≤ C) (hcont : Continuous A)
    (hanti : ∀ t, star (A t) = -A t) :
    ∃ g : ℝ → 𝔸, g 0 = 1 ∧
      (∀ t ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) ∧
      IsTransport (g T) := by
  have hA' := opNorm_mulOp_le (S := Icc (0 : ℝ) T) (fun t _ => hC t)
  have hcont' : ∀ x : 𝔸,
      ContinuousOn (fun t => -(ContinuousLinearMap.mul ℝ 𝔸 (A t) x)) (Icc 0 T) := by
    intro x
    simp only [ContinuousLinearMap.mul_apply']
    exact ((hcont.mul continuous_const).neg).continuousOn
  obtain ⟨g, hg0, hgd⟩ := exists_horizontalLift_Icc_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A t)) hT.le C hA' hcont' (1 : 𝔸)
  have hgd' : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc 0 T) t :=
    fun t ht => by simpa [ContinuousLinearMap.mul_apply'] using hgd t ht
  exact ⟨g, hg0, hgd',
    isTransport_endpoint hT (fun t _ => hC t) (fun t _ => hanti t) hg0 hgd'⟩

/-- **And only one.** Grönwall at the general-linear grade: two lifts of the
same coefficient that agree at `0` agree on the whole window, so the endpoint
`g T` is a function of the coefficient and not of the choice of lift. -/
theorem transport_unique {T : ℝ} {C : ℝ≥0} {A g₁ g₂ : ℝ → 𝔸}
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖₊ ≤ C)
    (hg₁ : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g₁ (-(A t * g₁ t)) (Icc (0 : ℝ) T) t)
    (hg₂ : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g₂ (-(A t * g₂ t)) (Icc (0 : ℝ) T) t)
    (h0 : g₁ 0 = g₂ 0) :
    Set.EqOn g₁ g₂ (Icc (0 : ℝ) T) := by
  refine horizontalLift_Icc_unique_of_linear (E := 𝔸)
    (A := fun t => ContinuousLinearMap.mul ℝ 𝔸 (A t)) C
    (fun t ht => opNorm_mulOp_le (S := Icc (0 : ℝ) T) hC t (Set.mem_Icc_of_Ico ht))
    (fun t ht => ?_) (fun t ht => ?_) h0
  · simpa [ContinuousLinearMap.mul_apply'] using hg₁ t ht
  · simpa [ContinuousLinearMap.mul_apply'] using hg₂ t ht

/-- **The constant-coefficient transport IS the exponential.**

`isTransport_exp` (s864) showed `exp a` is *a* transport. This shows it is *the*
one: every lift of the constant connection `A ≡ a` from `1` equals
`t ↦ exp(−t·a)` on the window, because that curve solves the same ODE from the
same start and `transport_unique` leaves no room.

This is what justifies s865's `rectHolonomy`: for a connection with constant
components the four edge transports are not *posited* to be exponentials, they
*are* exponentials. -/
theorem transport_const_eq_exp {a : 𝔸} {T : ℝ} (hT : 0 ≤ T) {g : ℝ → 𝔸}
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(a * g t)) (Icc (0 : ℝ) T) t) :
    Set.EqOn g (fun t => NormedSpace.exp (-(t • a))) (Icc (0 : ℝ) T) := by
  have hexp : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt (fun u : ℝ => NormedSpace.exp (-(u • a)))
        (-(a * NormedSpace.exp (-(t • a)))) (Icc (0 : ℝ) T) t := by
    intro t _
    have h := hasDerivAt_exp_smul_const' (𝕂 := ℝ) (-a) t
    have hcongr : ((-a) * NormedSpace.exp (t • (-a)))
        = -(a * NormedSpace.exp (-(t • a))) := by
      rw [smul_neg, neg_mul]
    refine ((h.congr_deriv hcongr).congr_of_eventuallyEq ?_).hasDerivWithinAt
    filter_upwards with u
    rw [smul_neg]
  exact transport_unique (C := ‖a‖₊) (fun _ _ => le_rfl) hg hexp
    (by simpa [hg0] using (NormedSpace.exp_zero (𝔸 := 𝔸)).symm)

/-- **`star` of a skew exponential is the exponential of the negative.** The
reverse traversal of an edge, in one lemma. -/
theorem star_exp_of_skew {x : 𝔸} (hx : star x = -x) :
    star (NormedSpace.exp x) = NormedSpace.exp (-x) := by
  rw [NormedSpace.star_exp, hx]

/-- **s865's `rectHolonomy` is the composite of four genuine edge transports.**

For a connection whose components are the constants `a` (first coordinate) and
`b` (second), the bottom and top edges carry the same coefficient `a`, and the
left and right edges the same `b`. So two lifts suffice: `gb` along the first
coordinate and `gr` along the second. Going bottom → right → top backwards →
left backwards and composing in the s854 order (first-then-second becomes
second-times-first) gives

  `star (gr T) · star (gb S) · gr T · gb S`

and `transport_const_eq_exp` identifies each factor, leaving exactly
`rectHolonomy a b S T`.

This is what s865 could not say. There, the four factors were written down and
the docstring recorded that their identification with a rectangle was *by
construction*. Here the lifts are arbitrary — any solutions of the two edge
ODEs from `1` — and the identification is forced. -/
theorem rectHolonomy_eq_edge_composite {a b : 𝔸} (ha : star a = -a) (hb : star b = -b)
    {S T : ℝ} (hS : 0 ≤ S) (hT : 0 ≤ T) {gb gr : ℝ → 𝔸}
    (hgb0 : gb 0 = 1)
    (hgb : ∀ σ ∈ Icc (0 : ℝ) S, HasDerivWithinAt gb (-(a * gb σ)) (Icc (0 : ℝ) S) σ)
    (hgr0 : gr 0 = 1)
    (hgr : ∀ τ ∈ Icc (0 : ℝ) T, HasDerivWithinAt gr (-(b * gr τ)) (Icc (0 : ℝ) T) τ) :
    star (gr T) * star (gb S) * gr T * gb S = rectHolonomy a b S T := by
  have hbS : gb S = NormedSpace.exp (-(S • a)) :=
    transport_const_eq_exp hS hgb0 hgb ⟨hS, le_rfl⟩
  have hrT : gr T = NormedSpace.exp (-(T • b)) :=
    transport_const_eq_exp hT hgr0 hgr ⟨hT, le_rfl⟩
  have haS : star (-(S • a)) = -(-(S • a)) := by
    rw [star_neg, star_smul_eq_neg ha S]
  have hbT : star (-(T • b)) = -(-(T • b)) := by
    rw [star_neg, star_smul_eq_neg hb T]
  rw [hbS, hrT, star_exp_of_skew haS, star_exp_of_skew hbT, neg_neg, neg_neg]
  rfl

-- Type-check verification (Core Principle 6)
#check @exists_transport_of_coefficient
#check @transport_unique
#check @transport_const_eq_exp
#check @rectHolonomy_eq_edge_composite

end ExistenceUniqueness

/-! ## The two-parameter connection (session 868)

Every rectangle statement so far has been about a connection whose components
are **constants**, where opposite sides carry literally the same coefficient and
two lifts suffice for four edges. That is the case where "rectangle" is doing
more work in the prose than in the types.

`PlanarConnection` is the object that fixes it: two component fields on the
plane, bounded, continuous and anti-Hermitian, with the four edges of `[0,S] ×
[0,T]` as four **distinct** restrictions. s867's existence and uniqueness are
exactly its input — each edge coefficient inherits admissibility from the
structure's fields, so each edge has a transport and has only one, and the
composite is therefore an object rather than a choice.

What this does **not** yet do is compute anything. The `O(ε²)` expansion that
makes curvature the generator of holonomy needs derivatives of `A₁`, `A₂` in
the *other* coordinate, and this structure deliberately does not assume them:
adding differentiability to the fields before there is a theorem that needs it
would be an unrealized clause. -/

section PlanarConnections

variable (𝔸) in
/-- **A connection on the coordinate plane**, given by its two components.

Bounded by a single constant and continuous jointly, which is what the edge
restrictions need in order to be admissible coefficients in the sense of
`exists_transport_of_coefficient`. Anti-Hermitian pointwise, which is what
keeps the transports unitary. -/
structure PlanarConnection where
  /-- Component along the first coordinate. -/
  A₁ : ℝ → ℝ → 𝔸
  /-- Component along the second coordinate. -/
  A₂ : ℝ → ℝ → 𝔸
  /-- A single bound for both components, over the whole plane. -/
  bd : ℝ≥0
  /-- `A₁` is bounded by `bd`. -/
  bd₁ : ∀ s t, ‖A₁ s t‖₊ ≤ bd
  /-- `A₂` is bounded by `bd`. -/
  bd₂ : ∀ s t, ‖A₂ s t‖₊ ≤ bd
  /-- `A₁` is jointly continuous. -/
  cont₁ : Continuous (Function.uncurry A₁)
  /-- `A₂` is jointly continuous. -/
  cont₂ : Continuous (Function.uncurry A₂)
  /-- `A₁` is anti-Hermitian. -/
  anti₁ : ∀ s t, star (A₁ s t) = -A₁ s t
  /-- `A₂` is anti-Hermitian. -/
  anti₂ : ∀ s t, star (A₂ s t) = -A₂ s t

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- The bottom edge of `[0,S] × [0,T]`: `A₁` at height `0`. -/
def bottom : ℝ → 𝔸 := fun σ => P.A₁ σ 0

/-- The right edge: `A₂` at abscissa `S`. -/
def right (S : ℝ) : ℝ → 𝔸 := fun τ => P.A₂ S τ

/-- The top edge: `A₁` at height `T`. -/
def top (T : ℝ) : ℝ → 𝔸 := fun σ => P.A₁ σ T

/-- The left edge: `A₂` at abscissa `0`. -/
def left : ℝ → 𝔸 := fun τ => P.A₂ 0 τ

/-- **Every edge is an admissible coefficient.** Boundedness and
anti-Hermitian-ness are pointwise, so they restrict for free; continuity needs
the *joint* continuity of the field composed with the affine inclusion of the
edge into the plane, which is why the structure asks for `Continuous
(Function.uncurry ·)` rather than continuity in each variable. -/
theorem bottom_admissible :
    (∀ σ, ‖P.bottom σ‖₊ ≤ P.bd) ∧ Continuous P.bottom ∧
      (∀ σ, star (P.bottom σ) = -P.bottom σ) :=
  ⟨fun σ => P.bd₁ σ 0,
   P.cont₁.comp (continuous_id.prodMk continuous_const),
   fun σ => P.anti₁ σ 0⟩

theorem right_admissible (S : ℝ) :
    (∀ τ, ‖P.right S τ‖₊ ≤ P.bd) ∧ Continuous (P.right S) ∧
      (∀ τ, star (P.right S τ) = -P.right S τ) :=
  ⟨fun τ => P.bd₂ S τ,
   P.cont₂.comp (continuous_const.prodMk continuous_id),
   fun τ => P.anti₂ S τ⟩

theorem top_admissible (T : ℝ) :
    (∀ σ, ‖P.top T σ‖₊ ≤ P.bd) ∧ Continuous (P.top T) ∧
      (∀ σ, star (P.top T σ) = -P.top T σ) :=
  ⟨fun σ => P.bd₁ σ T,
   P.cont₁.comp (continuous_id.prodMk continuous_const),
   fun σ => P.anti₁ σ T⟩

theorem left_admissible :
    (∀ τ, ‖P.left τ‖₊ ≤ P.bd) ∧ Continuous P.left ∧
      (∀ τ, star (P.left τ) = -P.left τ) :=
  ⟨fun τ => P.bd₂ 0 τ,
   P.cont₂.comp (continuous_const.prodMk continuous_id),
   fun τ => P.anti₂ 0 τ⟩

/-- **The four edges all have lifts, and their composite is a transport.**

Bottom → right → top backwards → left backwards, composed in the s854 order
(first-then-second becomes second-times-first), so the two return edges
contribute the `star`s of their forward transports. Existence is
`exists_transport_of_coefficient` four times; membership is the three group
laws at the physical grade. -/
theorem exists_rectangleHolonomy (P : PlanarConnection 𝔸) {S T : ℝ}
    (hS : 0 < S) (hT : 0 < T) :
    ∃ gb gr gt gl : ℝ → 𝔸,
      (gb 0 = 1 ∧ ∀ σ ∈ Icc (0 : ℝ) S,
        HasDerivWithinAt gb (-(P.bottom σ * gb σ)) (Icc (0 : ℝ) S) σ) ∧
      (gr 0 = 1 ∧ ∀ τ ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt gr (-(P.right S τ * gr τ)) (Icc (0 : ℝ) T) τ) ∧
      (gt 0 = 1 ∧ ∀ σ ∈ Icc (0 : ℝ) S,
        HasDerivWithinAt gt (-(P.top T σ * gt σ)) (Icc (0 : ℝ) S) σ) ∧
      (gl 0 = 1 ∧ ∀ τ ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt gl (-(P.left τ * gl τ)) (Icc (0 : ℝ) T) τ) ∧
      IsTransport (star (gl T) * star (gt S) * gr T * gb S) := by
  obtain ⟨hbB, hbC, hbA⟩ := P.bottom_admissible
  obtain ⟨hrB, hrC, hrA⟩ := P.right_admissible S
  obtain ⟨htB, htC, htA⟩ := P.top_admissible T
  obtain ⟨hlB, hlC, hlA⟩ := P.left_admissible
  obtain ⟨gb, hgb0, hgbd, hgbT⟩ := exists_transport_of_coefficient hS hbB hbC hbA
  obtain ⟨gr, hgr0, hgrd, hgrT⟩ := exists_transport_of_coefficient hT hrB hrC hrA
  obtain ⟨gt, hgt0, hgtd, hgtT⟩ := exists_transport_of_coefficient hS htB htC htA
  obtain ⟨gl, hgl0, hgld, hglT⟩ := exists_transport_of_coefficient hT hlB hlC hlA
  exact ⟨gb, gr, gt, gl, ⟨hgb0, hgbd⟩, ⟨hgr0, hgrd⟩, ⟨hgt0, hgtd⟩, ⟨hgl0, hgld⟩,
    isTransport_mul hgbT (isTransport_mul hgrT
      (isTransport_mul (isTransport_star hgtT) (isTransport_star hglT)))⟩

/-- **The composite does not depend on which lifts were chosen.** Four
applications of `transport_unique`, one per edge — which is what turns "the
composite of four transports" from a construction into an object.

Stated over two arbitrary families rather than over a `Classical.choose`d one,
so no caller has to unfold a choice to use it. -/
theorem rectangleHolonomy_well_defined (P : PlanarConnection 𝔸) {S T : ℝ}
    (hS : 0 ≤ S) (hT : 0 ≤ T)
    {gb gr gt gl gb' gr' gt' gl' : ℝ → 𝔸}
    (hgb0 : gb 0 = 1) (hgb : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gb (-(P.bottom σ * gb σ)) (Icc (0 : ℝ) S) σ)
    (hgr0 : gr 0 = 1) (hgr : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-(P.right S τ * gr τ)) (Icc (0 : ℝ) T) τ)
    (hgt0 : gt 0 = 1) (hgt : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt (-(P.top T σ * gt σ)) (Icc (0 : ℝ) S) σ)
    (hgl0 : gl 0 = 1) (hgl : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl (-(P.left τ * gl τ)) (Icc (0 : ℝ) T) τ)
    (hgb0' : gb' 0 = 1) (hgb' : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gb' (-(P.bottom σ * gb' σ)) (Icc (0 : ℝ) S) σ)
    (hgr0' : gr' 0 = 1) (hgr' : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr' (-(P.right S τ * gr' τ)) (Icc (0 : ℝ) T) τ)
    (hgt0' : gt' 0 = 1) (hgt' : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt' (-(P.top T σ * gt' σ)) (Icc (0 : ℝ) S) σ)
    (hgl0' : gl' 0 = 1) (hgl' : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl' (-(P.left τ * gl' τ)) (Icc (0 : ℝ) T) τ) :
    star (gl T) * star (gt S) * gr T * gb S
      = star (gl' T) * star (gt' S) * gr' T * gb' S := by
  have eb : gb S = gb' S :=
    transport_unique (C := P.bd) (fun σ _ => (P.bottom_admissible).1 σ) hgb hgb'
      (hgb0.trans hgb0'.symm) ⟨hS, le_rfl⟩
  have er : gr T = gr' T :=
    transport_unique (C := P.bd) (fun τ _ => (P.right_admissible S).1 τ) hgr hgr'
      (hgr0.trans hgr0'.symm) ⟨hT, le_rfl⟩
  have et : gt S = gt' S :=
    transport_unique (C := P.bd) (fun σ _ => (P.top_admissible T).1 σ) hgt hgt'
      (hgt0.trans hgt0'.symm) ⟨hS, le_rfl⟩
  have el : gl T = gl' T :=
    transport_unique (C := P.bd) (fun τ _ => (P.left_admissible).1 τ) hgl hgl'
      (hgl0.trans hgl0'.symm) ⟨hT, le_rfl⟩
  rw [eb, er, et, el]

/-- **The constant planar connection**, whose four edges are the two constants
`a` and `b`. This is the object s865's `rectHolonomy` was written for, and it
is now an instance of a general definition rather than the only case. -/
def constPlanar (a b : 𝔸) (ha : star a = -a) (hb : star b = -b) :
    PlanarConnection 𝔸 where
  A₁ := fun _ _ => a
  A₂ := fun _ _ => b
  bd := max ‖a‖₊ ‖b‖₊
  bd₁ := fun _ _ => le_max_left _ _
  bd₂ := fun _ _ => le_max_right _ _
  cont₁ := continuous_const
  cont₂ := continuous_const
  anti₁ := fun _ _ => ha
  anti₂ := fun _ _ => hb

/-- **The two-parameter holonomy of a constant connection is `rectHolonomy`.**

The last step of the s865 → s867 → s868 chain: `rectHolonomy` was a product of
four exponentials (s865, by convention), then the composite of two edge
transports for a constant coefficient (s867, forced by uniqueness), and is now
the four-edge composite of a genuine planar connection. The opposite sides
carry the same coefficient, so uniqueness collapses `gt S` onto `gb S` and
`gl T` onto `gr T`, and `rectHolonomy_eq_edge_composite` finishes. -/
theorem constPlanar_rectangleHolonomy (a b : 𝔸) (ha : star a = -a) (hb : star b = -b)
    {S T : ℝ} (hS : 0 ≤ S) (hT : 0 ≤ T) {gb gr gt gl : ℝ → 𝔸}
    (hgb0 : gb 0 = 1) (hgb : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gb (-((constPlanar a b ha hb).bottom σ * gb σ)) (Icc (0 : ℝ) S) σ)
    (hgr0 : gr 0 = 1) (hgr : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-((constPlanar a b ha hb).right S τ * gr τ)) (Icc (0 : ℝ) T) τ)
    (hgt0 : gt 0 = 1) (hgt : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt (-((constPlanar a b ha hb).top T σ * gt σ)) (Icc (0 : ℝ) S) σ)
    (hgl0 : gl 0 = 1) (hgl : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl (-((constPlanar a b ha hb).left τ * gl τ)) (Icc (0 : ℝ) T) τ) :
    star (gl T) * star (gt S) * gr T * gb S = rectHolonomy a b S T := by
  have hgb' : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gb (-(a * gb σ)) (Icc (0 : ℝ) S) σ := hgb
  have hgt' : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt (-(a * gt σ)) (Icc (0 : ℝ) S) σ := hgt
  have hgr' : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-(b * gr τ)) (Icc (0 : ℝ) T) τ := hgr
  have hgl' : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl (-(b * gl τ)) (Icc (0 : ℝ) T) τ := hgl
  have et : gt S = gb S :=
    transport_unique (C := ‖a‖₊) (fun _ _ => le_rfl) hgt' hgb'
      (hgt0.trans hgb0.symm) ⟨hS, le_rfl⟩
  have el : gl T = gr T :=
    transport_unique (C := ‖b‖₊) (fun _ _ => le_rfl) hgl' hgr'
      (hgl0.trans hgr0.symm) ⟨hT, le_rfl⟩
  rw [et, el]
  exact rectHolonomy_eq_edge_composite ha hb hS hT hgb0 hgb' hgr0 hgr'

end PlanarConnection

/-! ### Boundary cases: what the composite does when the rectangle degenerates

Three checks that the orientation convention in `exists_rectangleHolonomy` is
the right one. None is deep; all would fail loudly if the four factors were
composed in the wrong order or with the wrong two starred, and between them
they pin the convention without appeal to a picture.

They are also the boundary conditions any `O(ε²)` expansion must respect: a
rectangle with a zero side has trivial holonomy, and a connection with only one
nonzero component has holonomy equal to the discrepancy between its two
parallel edges. -/

/-- A lift of the identically-zero coefficient from `1` is constantly `1`.
`transport_const_eq_exp` at `a = 0`. -/
theorem transport_zero_eq_one {T : ℝ} (hT : 0 ≤ T) {g : ℝ → 𝔸} (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-((0 : 𝔸) * g t)) (Icc (0 : ℝ) T) t) :
    ∀ t ∈ Icc (0 : ℝ) T, g t = 1 := by
  intro t ht
  simpa using transport_const_eq_exp (a := (0 : 𝔸)) hT hg0 hg ht

/-- Every transport is unitary, at the physical grade. -/
theorem isTransport_mem_unitary {u : 𝔸} (hu : IsTransport u) : u ∈ unitary 𝔸 :=
  restTransport_mem_unitary (isRestTransport_of_isTransport hu)

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- Any lift of an edge from `1` is unitary at the far end. Stated for `0 ≤ T`,
which `isTransport_endpoint` cannot serve (it wants `0 < T`), so the s848
window law is used directly. -/
theorem edge_lift_mem_unitary {T : ℝ} (hT : 0 ≤ T) {A g : ℝ → 𝔸} {C : ℝ≥0}
    (hC : ∀ t, ‖A t‖₊ ≤ C) (hanti : ∀ t, star (A t) = -A t)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    g T ∈ unitary 𝔸 :=
  matrixLift_mem_unitary_Icc A g C (fun t _ => hC t) (fun t _ => hanti t) hg
    (by rw [hg0]; exact one_mem _) T ⟨hT, le_rfl⟩

/-- **A rectangle of zero width has trivial holonomy.** With `S = 0` the two
`A₁`-edges are traversed over `[0,0]` and contribute `1`, while the right edge
`A₂ 0 ·` is *literally the left edge*, so uniqueness makes the two `A₂`-factors
inverse to one another and they cancel.

This is where the composition order earns its keep: had the `star`s been on the
forward pair rather than the return pair, this would be `gr T · gr T`. -/
theorem rectangleHolonomy_width_zero {T : ℝ} (hT : 0 ≤ T) {gb gr gt gl : ℝ → 𝔸}
    (hgb0 : gb 0 = 1) (hgr0 : gr 0 = 1) (hgt0 : gt 0 = 1) (hgl0 : gl 0 = 1)
    (hgr : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-(P.right 0 τ * gr τ)) (Icc (0 : ℝ) T) τ)
    (hgl : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl (-(P.left τ * gl τ)) (Icc (0 : ℝ) T) τ) :
    star (gl T) * star (gt 0) * gr T * gb 0 = 1 := by
  have hgr' : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-(P.left τ * gr τ)) (Icc (0 : ℝ) T) τ := hgr
  have el : gl T = gr T :=
    transport_unique (C := P.bd) (fun τ _ => (P.left_admissible).1 τ) hgl hgr'
      (hgl0.trans hgr0.symm) ⟨hT, le_rfl⟩
  have hunit : gr T ∈ unitary 𝔸 :=
    edge_lift_mem_unitary hT (P.left_admissible).1 (P.left_admissible).2.2 hgr0 hgr'
  rw [el, hgt0, hgb0, star_one, mul_one, mul_one]
  exact (Unitary.mem_iff.mp hunit).1

/-- **A rectangle of zero height has trivial holonomy.** The mirror statement:
at `T = 0` the two `A₂`-edges contribute `1` and the top edge `A₁ · 0` is
literally the bottom edge. -/
theorem rectangleHolonomy_height_zero {S : ℝ} (hS : 0 ≤ S) {gb gr gt gl : ℝ → 𝔸}
    (hgb0 : gb 0 = 1) (hgr0 : gr 0 = 1) (hgt0 : gt 0 = 1) (hgl0 : gl 0 = 1)
    (hgb : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gb (-(P.bottom σ * gb σ)) (Icc (0 : ℝ) S) σ)
    (hgt : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt (-(P.top 0 σ * gt σ)) (Icc (0 : ℝ) S) σ) :
    star (gl 0) * star (gt S) * gr 0 * gb S = 1 := by
  have hgt' : ∀ σ ∈ Icc (0 : ℝ) S,
      HasDerivWithinAt gt (-(P.bottom σ * gt σ)) (Icc (0 : ℝ) S) σ := hgt
  have et : gt S = gb S :=
    transport_unique (C := P.bd) (fun σ _ => (P.bottom_admissible).1 σ) hgt' hgb
      (hgt0.trans hgb0.symm) ⟨hS, le_rfl⟩
  have hunit : gb S ∈ unitary 𝔸 :=
    edge_lift_mem_unitary hS (P.bottom_admissible).1 (P.bottom_admissible).2.2
      hgb0 hgb
  rw [et, hgl0, hgr0, star_one, mul_one, one_mul]
  exact (Unitary.mem_iff.mp hunit).1

/-- **With only one component, the holonomy is the discrepancy between the two
parallel edges.** If `A₂ ≡ 0` the two vertical lifts are constantly `1`, so the
composite collapses to `star (gt S) · gb S` — which is `1` exactly when the top
and bottom edges transport the same way.

The point is that this is *not* automatically `1`: a connection can have a
single nonzero component and still be curved, because that component may vary
in the *other* coordinate. `⁅A₁, A₂⁆` vanishes here and `∂₂A₁` need not. -/
theorem rectangleHolonomy_second_component_zero (hA₂ : ∀ s t, P.A₂ s t = 0)
    {S T : ℝ} (hT : 0 ≤ T) {gb gr gt gl : ℝ → 𝔸}
    (hgr0 : gr 0 = 1) (hgl0 : gl 0 = 1)
    (hgr : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gr (-(P.right S τ * gr τ)) (Icc (0 : ℝ) T) τ)
    (hgl : ∀ τ ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt gl (-(P.left τ * gl τ)) (Icc (0 : ℝ) T) τ) :
    star (gl T) * star (gt S) * gr T * gb S = star (gt S) * gb S := by
  have hr0 : P.right S = fun _ => (0 : 𝔸) := funext fun τ => hA₂ S τ
  have hl0 : P.left = fun _ => (0 : 𝔸) := funext fun τ => hA₂ 0 τ
  have hgrT : gr T = 1 :=
    transport_zero_eq_one hT hgr0 (by simpa [hr0] using hgr) T ⟨hT, le_rfl⟩
  have hglT : gl T = 1 :=
    transport_zero_eq_one hT hgl0 (by simpa [hl0] using hgl) T ⟨hT, le_rfl⟩
  rw [hgrT, hglT, star_one, one_mul, mul_one]

end PlanarConnection

/-! ### Reversal, and the group the rectangles generate (session 870)

Two structural facts about the composite that do not need the expansion.

The first is that traversing the loop the other way round gives the `star`, and
therefore the inverse. That is not automatic from the algebra — it is automatic
*given* that every edge transport is unitary, which is s857's window law, and it
is what makes "the holonomy of a loop" a group-valued rather than merely
algebra-valued invariant.

The second is that the rectangle holonomies of a planar connection generate a
subgroup of `restTransportSubgroup`. This is the object whose size
Ambrose–Singer is a statement about — the theorem says its Lie algebra is
generated by the curvature — and naming it does not require knowing the answer. -/

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- **The reverse traversal is the `star`, hence the inverse.**

Going left → top → right backwards → bottom backwards composes (in the s854
order) to `star (gb S) · star (gr T) · gt S · gl T`, and that is exactly
`star` of the forward composite. Together with unitarity of the composite this
says the two traversals are inverse.

Pure algebra given `star_mul` — but it is the algebra that fails if the
orientation convention is wrong, so it belongs beside
`rectangleHolonomy_width_zero`. -/
theorem rectangleHolonomy_reverse (gb gr gt gl : ℝ → 𝔸) (S T : ℝ) :
    star (star (gl T) * star (gt S) * gr T * gb S)
      = star (gb S) * star (gr T) * gt S * gl T := by
  simp only [star_mul, star_star]
  rw [mul_assoc, mul_assoc]

/-- **The holonomy and its reverse are inverse.** The `star` of a unitary is its
inverse, so the two traversals compose to `1`. -/
theorem rectangleHolonomy_mul_reverse {u : 𝔸} (hu : IsTransport u) :
    star u * u = 1 :=
  (Unitary.mem_iff.mp (isTransport_mem_unitary hu)).1

end PlanarConnection

/-- **The rectangle holonomies of a planar connection generate a subgroup of the
transport group.**

`holonomySet P` collects the unitaries realised as a rectangle holonomy of `P`;
`closure_holonomySet_le` says the subgroup they generate sits inside
`restTransportSubgroup`. This is the object Ambrose–Singer is a statement about
— the theorem asserts that its Lie algebra is generated by the curvature — and
naming it costs nothing, whereas computing it is the whole difficulty.

Stated with the *closure*, not the set: a set of holonomies is not a group (the
product of two rectangle holonomies is generally not a rectangle holonomy
unless the rectangles share an edge), so comparing the raw set to a subgroup
would leave the reader to take the closure themselves. -/
def holonomySet (P : PlanarConnection 𝔸) : Set (unitary 𝔸) :=
  {u : unitary 𝔸 | ∃ S T : ℝ, 0 < S ∧ 0 < T ∧
    ∃ gb gr gt gl : ℝ → 𝔸,
      (gb 0 = 1 ∧ ∀ σ ∈ Icc (0 : ℝ) S,
        HasDerivWithinAt gb (-(P.bottom σ * gb σ)) (Icc (0 : ℝ) S) σ) ∧
      (gr 0 = 1 ∧ ∀ τ ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt gr (-(P.right S τ * gr τ)) (Icc (0 : ℝ) T) τ) ∧
      (gt 0 = 1 ∧ ∀ σ ∈ Icc (0 : ℝ) S,
        HasDerivWithinAt gt (-(P.top T σ * gt σ)) (Icc (0 : ℝ) S) σ) ∧
      (gl 0 = 1 ∧ ∀ τ ∈ Icc (0 : ℝ) T,
        HasDerivWithinAt gl (-(P.left τ * gl τ)) (Icc (0 : ℝ) T) τ) ∧
      (u : 𝔸) = star (gl T) * star (gt S) * gr T * gb S}

/-- **The generated holonomy group is inside the transport group.** Each
rectangle holonomy is a transport by `exists_rectangleHolonomy`'s membership
half; `Subgroup.closure_le` does the rest. -/
theorem closure_holonomySet_le (P : PlanarConnection 𝔸) :
    Subgroup.closure (holonomySet P) ≤ restTransportSubgroup := by
  rw [Subgroup.closure_le]
  rintro u ⟨S, T, hS, hT, gb, gr, gt, gl, ⟨hgb0, hgb⟩, ⟨hgr0, hgr⟩,
    ⟨hgt0, hgt⟩, ⟨hgl0, hgl⟩, hval⟩
  refine mem_restTransportSubgroup_iff_isTransport.mpr ?_
  rw [hval]
  have hbT : IsTransport (gb S) :=
    isTransport_endpoint (C := P.bd) hS (fun σ _ => (P.bottom_admissible).1 σ)
      (fun σ _ => (P.bottom_admissible).2.2 σ) hgb0 hgb
  have hrT : IsTransport (gr T) :=
    isTransport_endpoint (C := P.bd) hT (fun τ _ => (P.right_admissible S).1 τ)
      (fun τ _ => (P.right_admissible S).2.2 τ) hgr0 hgr
  have htT : IsTransport (gt S) :=
    isTransport_endpoint (C := P.bd) hS (fun σ _ => (P.top_admissible T).1 σ)
      (fun σ _ => (P.top_admissible T).2.2 σ) hgt0 hgt
  have hlT : IsTransport (gl T) :=
    isTransport_endpoint (C := P.bd) hT (fun τ _ => (P.left_admissible).1 τ)
      (fun τ _ => (P.left_admissible).2.2 τ) hgl0 hgl
  exact isTransport_mul hbT (isTransport_mul hrT
    (isTransport_mul (isTransport_star htT) (isTransport_star hlT)))

/-! ### The holonomy group is not trivial (session 871)

`closure_holonomySet_le` bounds the holonomy group from above and says nothing
about whether it contains anything but `1`. This closes that: the constant
planar connection's rectangle holonomy **is** a member, so s865's computed
`-1` over the quaternions is an element of a holonomy group in the s870 sense,
not merely of the ambient transport group. -/

/-- The exponential curve solves the constant ODE — the `hexp` step of
`transport_const_eq_exp`, extracted so a witness can use it. -/
theorem hasDerivWithinAt_exp_neg_smul (a : 𝔸) (T : ℝ) :
    ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt (fun u : ℝ => NormedSpace.exp (-(u • a)))
        (-(a * NormedSpace.exp (-(t • a)))) (Icc (0 : ℝ) T) t := by
  intro t _
  have h := hasDerivAt_exp_smul_const' (𝕂 := ℝ) (-a) t
  have hcongr : ((-a) * NormedSpace.exp (t • (-a)))
      = -(a * NormedSpace.exp (-(t • a))) := by rw [smul_neg, neg_mul]
  refine ((h.congr_deriv hcongr).congr_of_eventuallyEq ?_).hasDerivWithinAt
  filter_upwards with u
  rw [smul_neg]

/-- **s865's rectangle holonomy is a member of s870's holonomy set.** The four
edge lifts are the exponential curves; `star_exp_of_skew` turns the two return
factors into the positive exponentials, and the composite is `rectHolonomy` by
definition. -/
theorem rectHolonomy_mem_holonomySet (a b : 𝔸) (ha : star a = -a) (hb : star b = -b)
    {S T : ℝ} (hS : 0 < S) (hT : 0 < T) :
    (⟨rectHolonomy a b S T,
      isTransport_mem_unitary (rectHolonomy_isTransport ha hb S T)⟩ : unitary 𝔸)
      ∈ holonomySet (PlanarConnection.constPlanar a b ha hb) := by
  refine ⟨S, T, hS, hT, fun t => NormedSpace.exp (-(t • a)),
    fun t => NormedSpace.exp (-(t • b)), fun t => NormedSpace.exp (-(t • a)),
    fun t => NormedSpace.exp (-(t • b)),
    ⟨by simp, hasDerivWithinAt_exp_neg_smul a S⟩,
    ⟨by simp, hasDerivWithinAt_exp_neg_smul b T⟩,
    ⟨by simp, hasDerivWithinAt_exp_neg_smul a S⟩,
    ⟨by simp, hasDerivWithinAt_exp_neg_smul b T⟩, ?_⟩
  have haS : star (-(S • a)) = -(-(S • a)) := by
    rw [star_neg, star_smul_eq_neg ha S]
  have hbT : star (-(T • b)) = -(-(T • b)) := by
    rw [star_neg, star_smul_eq_neg hb T]
  show rectHolonomy a b S T
    = star (NormedSpace.exp (-(T • b))) * star (NormedSpace.exp (-(S • a)))
      * NormedSpace.exp (-(T • b)) * NormedSpace.exp (-(S • a))
  rw [star_exp_of_skew haS, star_exp_of_skew hbT, neg_neg, neg_neg]
  rfl

/-- **The quaternion holonomy group is not trivial.** It contains `-1`, the
central element of `SU(2)` and the sign a spinor acquires under a `2π`
rotation, computed in s865.

So `closure_holonomySet_le`'s upper bound is not an upper bound on `{1}`. -/
theorem quaternion_holonomySet_ne_one :
    ∃ u : unitary (Quaternion ℝ),
      u ∈ holonomySet (PlanarConnection.constPlanar quatI quatJ star_quatI star_quatJ) ∧
      (u : Quaternion ℝ) ≠ 1 := by
  have hpi : (0 : ℝ) < Real.pi / 2 := by linarith [Real.pi_pos]
  refine ⟨_, rectHolonomy_mem_holonomySet quatI quatJ star_quatI star_quatJ hpi hpi, ?_⟩
  exact rectHolonomy_quatI_quatJ_ne_one

/-! ### How far a transport can get in a short time (session 872)

The `O(ε²)` expansion needs, before anything else, a *quantitative* handle on
how far `g T` can be from `1`. This is the first-order half of that, and it is
the mean value inequality: the derivative of a lift is `−A(t)·g(t)`, so a bound
on that bounds the whole excursion linearly in `T`.

Stated with the derivative bound as the hypothesis rather than derived from
bounds on `A` and `g` separately, because that is exactly what
`Convex.norm_image_sub_le_of_norm_hasDerivWithin_le` consumes and a caller may
have the product bounded more sharply than the factors. The convenience form
with separate bounds is the corollary below.

This does **not** give the expansion. It gives `‖g T − 1‖ = O(T)`; the
expansion needs the `O(T²)` remainder after subtracting `∫A`, which needs the
integral form of the ODE and is not attempted here. -/

/-- **A lift cannot travel faster than its derivative bound.** The mean value
inequality on `[0, T]`, which is convex; `g 0 = 1` turns the displacement into
a distance from `1`. -/
theorem norm_transport_sub_one_le {T : ℝ} (hT : 0 ≤ T) {K : ℝ} {A g : ℝ → 𝔸}
    (hK : ∀ t ∈ Icc (0 : ℝ) T, ‖A t * g t‖ ≤ K)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖g T - 1‖ ≤ K * T := by
  have hconv : Convex ℝ (Icc (0 : ℝ) T) := convex_Icc 0 T
  have h0 : (0 : ℝ) ∈ Icc (0 : ℝ) T := ⟨le_rfl, hT⟩
  have hTmem : T ∈ Icc (0 : ℝ) T := ⟨hT, le_rfl⟩
  have hbound : ∀ t ∈ Icc (0 : ℝ) T, ‖-(A t * g t)‖ ≤ K := by
    intro t ht; rw [norm_neg]; exact hK t ht
  have := hconv.norm_image_sub_le_of_norm_hasDerivWithin_le hg hbound h0 hTmem
  rwa [hg0, sub_zero, Real.norm_eq_abs, abs_of_nonneg hT] at this

/-- **The convenience form**, with the coefficient and the lift bounded
separately. `‖A t · g t‖ ≤ ‖A t‖ · ‖g t‖ ≤ C · M` is the whole step. -/
theorem norm_transport_sub_one_le' {T : ℝ} (hT : 0 ≤ T) {C M : ℝ} {A g : ℝ → 𝔸}
    (hMnn : 0 ≤ M)
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hM : ∀ t ∈ Icc (0 : ℝ) T, ‖g t‖ ≤ M)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖g T - 1‖ ≤ C * M * T :=
  norm_transport_sub_one_le hT
    (fun t ht => (norm_mul_le _ _).trans
      (mul_le_mul (hC t ht) (hM t ht) (norm_nonneg _)
        (le_trans (norm_nonneg _) (hC 0 ⟨le_rfl, hT⟩))))
    hg0 hg

/-- **Products stay near `1` if the factors do.** `x·y − 1 = x·(y−1) + (x−1)`,
so the errors add with the left factor's norm as the weight. Composable: the
four-factor rectangle bound is three applications.

This is the shape the expansion will need — the holonomy is a product of four
edge transports, each within `O(S)` or `O(T)` of `1` by
`norm_transport_sub_one_le`, and the *cancellation* that turns the sum of four
`O(S+T)` errors into a single `O(ST)` is exactly what is not proved here. -/
theorem norm_mul_sub_one_le {x y : 𝔸} {a b M : ℝ}
    (hx : ‖x - 1‖ ≤ a) (hy : ‖y - 1‖ ≤ b) (hxM : ‖x‖ ≤ M) (hMnn : 0 ≤ M) :
    ‖x * y - 1‖ ≤ M * b + a := by
  have hsplit : x * y - 1 = x * (y - 1) + (x - 1) := by
    rw [mul_sub, mul_one]; abel
  have h1 : ‖x * (y - 1)‖ ≤ M * b :=
    (norm_mul_le _ _).trans (mul_le_mul hxM hy (norm_nonneg _) hMnn)
  calc ‖x * y - 1‖ = ‖x * (y - 1) + (x - 1)‖ := by rw [hsplit]
    _ ≤ ‖x * (y - 1)‖ + ‖x - 1‖ := norm_add_le _ _
    _ ≤ M * b + a := add_le_add h1 hx

omit [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸] [StarRing 𝔸] [StarModule ℝ 𝔸]
  [ContinuousStar 𝔸] in
/-- **Over the zero window a transport is exactly `1`.** The degenerate case of
the bound, and the sanity check that the estimate is not vacuous at the one
point where the answer is known. -/
theorem transport_zero_window {A g : ℝ → 𝔸} (hg0 : g 0 = 1) :
    ‖g 0 - 1‖ = 0 := by rw [hg0, sub_self, norm_zero]

/-- **A lift cannot grow faster than the exponential of its coefficient
bound.** Grönwall at the algebra grade: `‖g′ t‖ = ‖A t · g t‖ ≤ C‖g t‖`, so
`‖g t‖ ≤ ‖g 0‖ · exp(C·t)` on the window.

This is what removes the `M` hypothesis from `norm_transport_sub_one_le'`: a
caller no longer has to supply a bound on the lift, only on the coefficient.
The `‖g 0‖` rather than `1` is honest bookkeeping — a `NormedRing` need not be
a `NormOneClass`, so `‖(1 : 𝔸)‖` is not `1` in general, and every lift in this
arc starts at `1`.

The `Ico`-indexed right-derivative hypothesis Mathlib's Grönwall wants is
supplied by `mono_of_mem_nhdsWithin`: a within-`[0,T]` derivative at a point of
`[0,T)` is a right derivative there, because `Icc 0 T ∈ 𝓝[≥] t`. -/
theorem norm_transport_le_exp {T C : ℝ} {A g : ℝ → 𝔸}
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ∀ t ∈ Icc (0 : ℝ) T, ‖g t‖ ≤ ‖g 0‖ * Real.exp (C * t) := by
  intro t ht
  have hcont : ContinuousOn g (Icc 0 T) := HasDerivWithinAt.continuousOn hg
  have hright : ∀ x ∈ Ico (0 : ℝ) T,
      HasDerivWithinAt g (-(A x * g x)) (Ici x) x := fun x hx =>
    (hg x (Set.Ico_subset_Icc_self hx)).mono_of_mem_nhdsWithin
      (Icc_mem_nhdsGE_of_mem hx)
  have hbound : ∀ x ∈ Ico (0 : ℝ) T, ‖-(A x * g x)‖ ≤ C * ‖g x‖ + 0 := by
    intro x hx
    rw [norm_neg, add_zero]
    exact (norm_mul_le _ _).trans
      (mul_le_mul_of_nonneg_right (hC x (Set.Ico_subset_Icc_self hx)) (norm_nonneg _))
  have := norm_le_gronwallBound_of_norm_deriv_right_le hcont hright
    (le_refl ‖g 0‖) hbound t ht
  rwa [gronwallBound_ε0, sub_zero] at this

/-- **The first-order bound with no hypothesis on the lift.**
`norm_transport_sub_one_le'` with the `M` supplied by `norm_transport_le_exp`:
a coefficient bounded by `C` on `[0, T]` gives
`‖g T − 1‖ ≤ C · (‖(1 : 𝔸)‖ · exp(C·T)) · T`. -/
theorem norm_transport_sub_one_le_of_coefficient {T C : ℝ} (hT : 0 ≤ T)
    (hCnn : 0 ≤ C) {A g : ℝ → 𝔸}
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖g T - 1‖ ≤ C * (‖(1 : 𝔸)‖ * Real.exp (C * T)) * T := by
  have hM : ∀ t ∈ Icc (0 : ℝ) T, ‖g t‖ ≤ ‖(1 : 𝔸)‖ * Real.exp (C * T) := by
    intro t ht
    refine (norm_transport_le_exp hC hg t ht).trans ?_
    rw [hg0]
    exact mul_le_mul_of_nonneg_left
      (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left ht.2 hCnn)) (norm_nonneg _)
  exact norm_transport_sub_one_le' hT
    (mul_nonneg (norm_nonneg _) (Real.exp_pos _).le) hC hM hg0 hg

/-- **Four factors near `1` give a product near `1` — additively.** Three
applications of `norm_mul_sub_one_le`, with the partial products bounded by the
same `M`.

The conclusion is deliberately left in its nested additive form
`M·d + (M·c + (M·b + a))` rather than collected: **the additivity is the
point**. Applied to the four edges of a rectangle with `a, c = O(S)` and
`b, d = O(T)`, this gives an `O(S + T)` bound — proportional to the
*perimeter*. The `O(ε²)` expansion says the truth is `O(S·T)`, proportional to
the *area*, because the four edges partly refund each other.

So this lemma is the sharpest bound obtainable **without** the cancellation,
and stating it in a form where the four contributions are visibly separate is
what keeps the gap to the expansion a quantity rather than an absence. -/
theorem norm_mul4_sub_one_le {x y z w : 𝔸} {a b c d M : ℝ}
    (hx : ‖x - 1‖ ≤ a) (hy : ‖y - 1‖ ≤ b) (hz : ‖z - 1‖ ≤ c) (hw : ‖w - 1‖ ≤ d)
    (hxM : ‖x‖ ≤ M) (hxyM : ‖x * y‖ ≤ M) (hxyzM : ‖x * y * z‖ ≤ M)
    (hMnn : 0 ≤ M) :
    ‖x * y * z * w - 1‖ ≤ M * d + (M * c + (M * b + a)) :=
  norm_mul_sub_one_le
    (norm_mul_sub_one_le (norm_mul_sub_one_le hx hy hxM hMnn) hz hxyM hMnn)
    hw hxyzM hMnn

/-- **The integral form of the transport equation.**

`g T = 1 − ∫₀ᵀ A(t)·g(t) dt` — the fundamental theorem of calculus applied to
the lift, at the Bochner-integral grade that a Banach algebra supports.

This has been the named prerequisite for the `O(ε²)` expansion since s872:
every second-order estimate goes through the integral form, because that is
where "subtract the leading term and bound the remainder" becomes an
operation. It is *ordinary* analysis, and this is it — the expansion's
remaining difficulty is the four-edge cancellation, not this.

Mathlib's `integral_eq_sub_of_hasDeriv_right_of_le` wants the derivative within
`Ioi x` on the open interval; this arc carries it within `Icc 0 T`, and the
bridge is the same `mono_of_mem_nhdsWithin` step Grönwall needed in s873,
followed by `Ioi_subset_Ici_self`. -/
theorem transport_integral_form {T : ℝ} (hT : 0 ≤ T) {A g : ℝ → 𝔸}
    (hAc : ContinuousOn A (Icc 0 T))
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    g T = 1 - ∫ t in (0 : ℝ)..T, A t * g t := by
  have hcont : ContinuousOn g (Icc 0 T) := HasDerivWithinAt.continuousOn hg
  have hprod : ContinuousOn (fun t => A t * g t) (Icc 0 T) := hAc.mul hcont
  have hint : IntervalIntegrable (fun t => A t * g t) MeasureTheory.volume 0 T := by
    apply ContinuousOn.intervalIntegrable
    rwa [Set.uIcc_of_le hT]
  have hright : ∀ x ∈ Ioo (0 : ℝ) T,
      HasDerivWithinAt g (-(A x * g x)) (Ioi x) x := fun x hx =>
    ((hg x (Set.Ioo_subset_Icc_self hx)).mono_of_mem_nhdsWithin
      (Icc_mem_nhdsGE_of_mem (Set.Ioo_subset_Ico_self hx))).mono Set.Ioi_subset_Ici_self
  have hftc := intervalIntegral.integral_eq_sub_of_hasDeriv_right_of_le hT hcont hright
    hint.neg
  rw [intervalIntegral.integral_neg, hg0] at hftc
  linear_combination (norm := module) -hftc

/-- **The first Dyson step: the remainder after subtracting `∫A` is second
order.**

`transport_integral_form` gives `g T = 1 − ∫A·g`, and `g` is within `O(T)` of
`1` (s872/s873), so replacing `g` by `1` inside the integral costs
`∫ A·(g − 1)`, which is `O(T)·O(T) = O(T²)`:

```
‖g T − (1 − ∫₀ᵀ A)‖ ≤ C · (C · M · T) · T ,   M = ‖(1 : 𝔸)‖ · exp(C·T)
```

This is the one-parameter rehearsal for the `O(ε²)` expansion, and it is the
first statement in this arc whose conclusion is genuinely **second** order.
What it is not: the rectangle statement. There the four edges each contribute
an `O(S)` or `O(T)` first-order term and those terms must *cancel* against one
another; here there is one edge and the first-order term `∫A` is simply
subtracted by hand. The cancellation remains the open step. -/
theorem norm_transport_sub_first_order_le {T C : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C)
    {A g : ℝ → 𝔸} (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖g T - (1 - ∫ t in (0 : ℝ)..T, A t)‖
      ≤ C * (C * (‖(1 : 𝔸)‖ * Real.exp (C * T)) * T) * T := by
  set M : ℝ := ‖(1 : 𝔸)‖ * Real.exp (C * T) with hMdef
  have hMnn : 0 ≤ M := mul_nonneg (norm_norm (1 : 𝔸) ▸ norm_nonneg _)
    (Real.exp_pos _).le
  have hcont : ContinuousOn g (Icc 0 T) := HasDerivWithinAt.continuousOn hg
  -- each initial segment is a window of its own
  have hseg : ∀ t ∈ Icc (0 : ℝ) T, ‖g t - 1‖ ≤ C * M * t := by
    intro t ht
    have hsub : Icc (0 : ℝ) t ⊆ Icc (0 : ℝ) T :=
      Set.Icc_subset_Icc le_rfl ht.2
    have hgt : ∀ s ∈ Icc (0 : ℝ) t,
        HasDerivWithinAt g (-(A s * g s)) (Icc (0 : ℝ) t) s :=
      fun s hs => (hg s (hsub hs)).mono hsub
    have hMt : ∀ s ∈ Icc (0 : ℝ) t, ‖g s‖ ≤ M := by
      intro s hs
      refine (norm_transport_le_exp (fun r hr => hC r (hsub hr)) hgt s hs).trans ?_
      rw [hg0, hMdef]
      exact mul_le_mul_of_nonneg_left
        (Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_left
          ((hs.2).trans ht.2) hCnn)) (norm_nonneg _)
    exact norm_transport_sub_one_le' ht.1 hMnn
      (fun s hs => hC s (hsub hs)) hMt hg0 hgt
  -- the integrands
  have hAint : IntervalIntegrable A MeasureTheory.volume 0 T := by
    apply ContinuousOn.intervalIntegrable; rwa [Set.uIcc_of_le hT]
  have hAgint : IntervalIntegrable (fun t => A t * g t) MeasureTheory.volume 0 T := by
    apply ContinuousOn.intervalIntegrable
    rw [Set.uIcc_of_le hT]; exact hAc.mul hcont
  have hkey : g T - (1 - ∫ t in (0 : ℝ)..T, A t)
      = -∫ t in (0 : ℝ)..T, (A t * g t - A t) := by
    rw [transport_integral_form hT hAc hg0 hg, intervalIntegral.integral_sub hAgint hAint]
    abel
  rw [hkey, norm_neg]
  have hbound : ∀ t ∈ Set.uIoc (0 : ℝ) T,
      ‖A t * g t - A t‖ ≤ C * (C * M * T) := by
    intro t ht
    have htIcc : t ∈ Icc (0 : ℝ) T := by
      rw [Set.uIoc_of_le hT] at ht
      exact ⟨ht.1.le, ht.2⟩
    have hfac : A t * g t - A t = A t * (g t - 1) := by rw [mul_sub, mul_one]
    rw [hfac]
    refine (norm_mul_le _ _).trans (mul_le_mul (hC t htIcc) ?_ (norm_nonneg _) hCnn)
    exact (hseg t htIcc).trans
      (mul_le_mul_of_nonneg_left htIcc.2 (mul_nonneg hCnn hMnn))
  have := intervalIntegral.norm_integral_le_of_norm_le_const hbound
  rwa [sub_zero, abs_of_nonneg hT] at this

/-! ### The four-edge cancellation (session 877)

This is the step every session since s872 has named as the blocker, and it is
the reason the rectangle holonomy is `O(area)` rather than `O(perimeter)`.

Expand the four edge transports to first order (s875's integral form, with
s876's `O(T²)` remainder). The two return edges contribute the `star` of their
forward transports, and `star (1 − X) = 1 + X` for anti-Hermitian `X`, so the
first-order part of the product is a **difference of differences**:

```
∫₀ˢ (A₁(σ,T) − A₁(σ,0)) dσ  −  ∫₀ᵀ (A₂(S,τ) − A₂(0,τ)) dτ
```

Each of the four integrals separately is `O(S)` or `O(T)` — that is the
perimeter bound of s874. But they do not appear separately: they appear in
*pairs*, each pair a difference of the same component at two values of the
transverse coordinate. A transverse Lipschitz bound makes each difference
`O(T)` or `O(S)` pointwise, and integrating over a window of the other length
gives `O(S·T)`.

**That is the whole cancellation.** It needs no differentiability of `A` — only
Lipschitz continuity in the transverse variable — and it needs no integrability
hypothesis, because `norm_integral_le_of_norm_le_const` bounds the integral
whether or not it converges.

What this is *not*: the full expansion. It bounds the first-order **term**, not
the holonomy; assembling it with s876's remainders into a statement about
`rectangleHolonomy` itself is the next step, and it is bookkeeping rather than
idea. -/

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- **The first-order term of the rectangle holonomy.** The signed sum of the
four edge integrals, written as the two transverse differences it collapses
into. -/
noncomputable def firstOrderTerm (S T : ℝ) : 𝔸 :=
  (∫ σ in (0 : ℝ)..S, (P.A₁ σ T - P.A₁ σ 0))
    - ∫ τ in (0 : ℝ)..T, (P.A₂ S τ - P.A₂ 0 τ)

/-- **The four-edge cancellation: the first-order term is `O(area)`.**

With `L` a Lipschitz constant for each component in its *transverse* variable,

```
‖firstOrderTerm S T‖ ≤ L·T·S + L·S·T
```

— proportional to `S·T`, the area, where s874's perimeter bound gives only
`O(S + T)`. This is the estimate the `O(ε²)` expansion is named after, and it
is why a rectangle holonomy is second order in the side lengths while each of
its four edges is only first order. -/
theorem norm_firstOrderTerm_le {L : ℝ}
    (hL₁ : ∀ σ t t' : ℝ, ‖P.A₁ σ t - P.A₁ σ t'‖ ≤ L * |t - t'|)
    (hL₂ : ∀ s s' τ : ℝ, ‖P.A₂ s τ - P.A₂ s' τ‖ ≤ L * |s - s'|)
    {S T : ℝ} (hS : 0 ≤ S) (hT : 0 ≤ T) :
    ‖P.firstOrderTerm S T‖ ≤ L * T * S + L * S * T := by
  have h₁ : ‖∫ σ in (0 : ℝ)..S, (P.A₁ σ T - P.A₁ σ 0)‖ ≤ L * T * S := by
    have hb : ∀ σ ∈ Set.uIoc (0 : ℝ) S, ‖P.A₁ σ T - P.A₁ σ 0‖ ≤ L * T := by
      intro σ _
      simpa [abs_of_nonneg hT] using hL₁ σ T 0
    simpa [abs_of_nonneg hS] using
      intervalIntegral.norm_integral_le_of_norm_le_const hb
  have h₂ : ‖∫ τ in (0 : ℝ)..T, (P.A₂ S τ - P.A₂ 0 τ)‖ ≤ L * S * T := by
    have hb : ∀ τ ∈ Set.uIoc (0 : ℝ) T, ‖P.A₂ S τ - P.A₂ 0 τ‖ ≤ L * S := by
      intro τ _
      simpa [abs_of_nonneg hS] using hL₂ S 0 τ
    simpa [abs_of_nonneg hT] using
      intervalIntegral.norm_integral_le_of_norm_le_const hb
  exact (norm_sub_le _ _).trans (add_le_add h₁ h₂)

/-- **The constant connection has no first-order term at all.** Both transverse
differences vanish identically, so the estimate above is `0 ≤ 0` — consistent
with s865's `rectHolonomy_eq_one_of_commute`, where a constant *commuting*
connection has holonomy exactly `1`, and with the fact that a constant
*non-commuting* one has holonomy `−1` purely from the second-order term. -/
theorem constPlanar_firstOrderTerm (a b : 𝔸) (ha : star a = -a) (hb : star b = -b)
    (S T : ℝ) : (constPlanar a b ha hb).firstOrderTerm S T = 0 := by
  simp [firstOrderTerm, constPlanar]

end PlanarConnection

/-! ### The return edges (session 878)

The assembly of the expansion needs the *return* edges expanded too, and those
contribute `star` of a forward transport. Two facts are needed and neither was
in the file:

* `star` commutes with the interval integral — via `starL'`, which packages
  `star` as a continuous `ℝ`-linear equivalence exactly when the section's
  existing `StarModule ℝ 𝔸` and `ContinuousStar 𝔸` hold;
* `star` is an isometry, which is `NormedStarGroup 𝔸` — a class this file does
  **not** carry in its variable block, and which is therefore requested per
  theorem rather than imposed on the whole development. -/

/-- **`star` passes through an interval integral.** `starL'` is `star` as a
continuous `ℝ`-linear equivalence (available from `StarModule ℝ 𝔸` and
`ContinuousStar 𝔸`), and continuous linear maps commute with the Bochner
integral. -/
theorem star_intervalIntegral (f : ℝ → 𝔸) {a b : ℝ}
    (hf : IntervalIntegrable f MeasureTheory.volume a b) :
    star (∫ t in a..b, f t) = ∫ t in a..b, star (f t) := by
  have h := ContinuousLinearMap.intervalIntegral_comp_comm
    ((starL' ℝ : 𝔸 ≃L[ℝ] 𝔸) : 𝔸 →L[ℝ] 𝔸) hf
  simpa using h.symm

/-- **The first-order form of a return edge.**

`star (g T)` is within `O(T²)` of `1 + ∫₀ᵀ A` — the **plus** sign is the whole
point, and it is where the four-edge pairing of s877 comes from: for
anti-Hermitian `A`, `star (1 − ∫A) = 1 + ∫A`.

`NormedStarGroup 𝔸` is requested here rather than in the section's variable
block, because every result before this one holds without it. -/
theorem norm_star_transport_sub_first_order_le [NormedStarGroup 𝔸]
    {T C : ℝ} (hT : 0 ≤ T) (hCnn : 0 ≤ C) {A g : ℝ → 𝔸}
    (hAc : ContinuousOn A (Icc 0 T))
    (hC : ∀ t ∈ Icc (0 : ℝ) T, ‖A t‖ ≤ C)
    (hanti : ∀ t, star (A t) = -A t)
    (hg0 : g 0 = 1)
    (hg : ∀ t ∈ Icc (0 : ℝ) T,
      HasDerivWithinAt g (-(A t * g t)) (Icc (0 : ℝ) T) t) :
    ‖star (g T) - (1 + ∫ t in (0 : ℝ)..T, A t)‖
      ≤ C * (C * (‖(1 : 𝔸)‖ * Real.exp (C * T)) * T) * T := by
  have hAint : IntervalIntegrable A MeasureTheory.volume 0 T := by
    apply ContinuousOn.intervalIntegrable; rwa [Set.uIcc_of_le hT]
  have hflip : star (1 - ∫ t in (0 : ℝ)..T, A t)
      = 1 + ∫ t in (0 : ℝ)..T, A t := by
    rw [star_sub, star_one, star_intervalIntegral A hAint]
    simp only [hanti]
    rw [intervalIntegral.integral_neg, sub_neg_eq_add]
  rw [← hflip, ← star_sub, norm_star]
  exact norm_transport_sub_first_order_le hT hCnn hAc hC hg0 hg

/-! ### The assembly primitive (session 879)

s874's `norm_mul_sub_one_le` composes deviations *from `1`*, and that is why it
gives a perimeter bound: it never sees the first-order terms, so it cannot see
them cancel.

This is the same lemma one order up. Each factor is given as `1 + X + (small)`,
and the conclusion tracks `1 + (X + Y)` — so the first-order terms are carried
*through* the product rather than absorbed into its error, and every term in
the bound is a product of two small things.

Composed four times over the rectangle's edges, the carried first-order part is
`PlanarConnection.firstOrderTerm`, which s877 bounds by `O(S·T)`; every other
term is a product of two `O(S)`-or-`O(T)` quantities. That is the shape of the
`O(ε²)` expansion, and this lemma is the step that makes it expressible. -/

/-- **Products carry first-order terms.** With `x = 1 + X + u`, `y = 1 + Y + v`,

```
x·y − (1 + (X + Y))  =  v + u + X·Y + X·v + u·Y + u·v
```

so the deviation from the *first-order model* `1 + (X + Y)` is bounded by the
two remainders plus every pairwise product. When `X, Y, u, v` are all first
order in the window, every term on the right is second order.

Contrast `norm_mul_sub_one_le` (s872), which bounds the deviation from `1` and
therefore charges `‖X‖ + ‖Y‖` — first order — with no way for `X` and `Y` to
cancel. -/
theorem norm_mul_sub_one_sub_add_le {x y X Y : 𝔸} {rx ry mx my : ℝ}
    (hx : ‖x - (1 + X)‖ ≤ rx) (hy : ‖y - (1 + Y)‖ ≤ ry)
    (hX : ‖X‖ ≤ mx) (hY : ‖Y‖ ≤ my) :
    ‖x * y - (1 + (X + Y))‖
      ≤ ry + rx + mx * my + mx * ry + rx * my + rx * ry := by
  set u : 𝔸 := x - (1 + X) with hu
  set v : 𝔸 := y - (1 + Y) with hv
  have hxe : x = 1 + X + u := by rw [hu]; abel
  have hye : y = 1 + Y + v := by rw [hv]; abel
  have hexp : x * y - (1 + (X + Y))
      = v + u + X * Y + X * v + u * Y + u * v := by
    rw [hxe, hye]; noncomm_ring
  rw [hexp]
  have hunn : ‖u‖ ≤ rx := hx
  have hvnn : ‖v‖ ≤ ry := hy
  calc ‖v + u + X * Y + X * v + u * Y + u * v‖
      ≤ ‖v + u + X * Y + X * v + u * Y‖ + ‖u * v‖ := norm_add_le _ _
    _ ≤ (‖v + u + X * Y + X * v‖ + ‖u * Y‖) + ‖u * v‖ := by
        gcongr; exact norm_add_le _ _
    _ ≤ ((‖v + u + X * Y‖ + ‖X * v‖) + ‖u * Y‖) + ‖u * v‖ := by
        gcongr; exact norm_add_le _ _
    _ ≤ (((‖v + u‖ + ‖X * Y‖) + ‖X * v‖) + ‖u * Y‖) + ‖u * v‖ := by
        gcongr; exact norm_add_le _ _
    _ ≤ ((((‖v‖ + ‖u‖) + ‖X * Y‖) + ‖X * v‖) + ‖u * Y‖) + ‖u * v‖ := by
        gcongr; exact norm_add_le _ _
    _ ≤ ((((ry + rx) + mx * my) + mx * ry) + rx * my) + rx * ry := by
        gcongr <;>
          first
            | exact hvnn
            | exact hunn
            | exact (norm_mul_le _ _).trans
                (mul_le_mul hX hY (norm_nonneg _) (le_trans (norm_nonneg _) hX))
            | exact (norm_mul_le _ _).trans
                (mul_le_mul hX hvnn (norm_nonneg _) (le_trans (norm_nonneg _) hX))
            | exact (norm_mul_le _ _).trans
                (mul_le_mul hunn hY (norm_nonneg _) (le_trans (norm_nonneg _) hunn))
            | exact (norm_mul_le _ _).trans
                (mul_le_mul hunn hvnn (norm_nonneg _) (le_trans (norm_nonneg _) hunn))
    _ = ry + rx + mx * my + mx * ry + rx * my + rx * ry := by ring

/-- **The error budget of one product step.** Named so the four-fold
composition below is readable: without it the bound is a forty-term expression
and nobody can see that it is three nested applications of the same rule. -/
def prodErr (rA mA rB mB : ℝ) : ℝ :=
  rB + rA + mA * mB + mA * rB + rA * mB + rA * rB

/-- `norm_mul_sub_one_sub_add_le` with the bound named. -/
theorem norm_mul_sub_one_sub_add_le' {x y X Y : 𝔸} {rx ry mx my : ℝ}
    (hx : ‖x - (1 + X)‖ ≤ rx) (hy : ‖y - (1 + Y)‖ ≤ ry)
    (hX : ‖X‖ ≤ mx) (hY : ‖Y‖ ≤ my) :
    ‖x * y - (1 + (X + Y))‖ ≤ prodErr rx mx ry my :=
  norm_mul_sub_one_sub_add_le hx hy hX hY

/-- **Four factors, first-order terms carried.**

Three nested applications of `norm_mul_sub_one_sub_add_le'`, each step folding
the accumulated first-order term into the next product's `X`. The conclusion
compares `x·y·z·w` against `1 + (X + Y + Z + W)` — so the four first-order
terms survive into the statement as a *sum*, which is where a cancellation
between them becomes visible.

Instantiated at a rectangle's four edges, that sum is
`PlanarConnection.firstOrderTerm` (up to the two `star` sign flips of s878),
which `norm_firstOrderTerm_le` (s877) bounds by `O(S·T)` — while every term
inside `prodErr` is a product of two first-order quantities. Both halves are
second order, which is the `O(ε²)` expansion. -/
theorem norm_mul4_sub_one_sub_add_le {x y z w X Y Z W : 𝔸}
    {rx ry rz rw mx my mz mw : ℝ}
    (hx : ‖x - (1 + X)‖ ≤ rx) (hy : ‖y - (1 + Y)‖ ≤ ry)
    (hz : ‖z - (1 + Z)‖ ≤ rz) (hw : ‖w - (1 + W)‖ ≤ rw)
    (hX : ‖X‖ ≤ mx) (hY : ‖Y‖ ≤ my) (hZ : ‖Z‖ ≤ mz) (hW : ‖W‖ ≤ mw) :
    ‖x * y * z * w - (1 + (X + Y + Z + W))‖
      ≤ prodErr (prodErr (prodErr rx mx ry my) (mx + my) rz mz)
          (mx + my + mz) rw mw := by
  have hXY : ‖X + Y‖ ≤ mx + my := (norm_add_le _ _).trans (add_le_add hX hY)
  have hXYZ : ‖X + Y + Z‖ ≤ mx + my + mz :=
    (norm_add_le _ _).trans (add_le_add hXY hZ)
  have h1 : ‖x * y - (1 + (X + Y))‖ ≤ prodErr rx mx ry my :=
    norm_mul_sub_one_sub_add_le' hx hy hX hY
  have h2 : ‖x * y * z - (1 + (X + Y + Z))‖
      ≤ prodErr (prodErr rx mx ry my) (mx + my) rz mz :=
    norm_mul_sub_one_sub_add_le' h1 hz hXY hZ
  exact norm_mul_sub_one_sub_add_le' h2 hw hXYZ hW

/-! ### The sign matching (session 881)

Four journals have called the instantiation "bookkeeping". This is the half of
it that can actually go wrong: matching the four edge first-order terms —
two of them sign-flipped by `star` (s878) — against
`PlanarConnection.firstOrderTerm`'s `(∫₀ˢ …) − (∫₀ᵀ …)` shape.

Both orderings typecheck. Only one is true. -/

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- Each edge is interval-integrable on any window: the `_admissible` lemmas
give *full* continuity (not merely `ContinuousOn`), so
`Continuous.intervalIntegrable` applies with no hypothesis on the endpoints. -/
theorem bottom_intervalIntegrable (a b : ℝ) :
    IntervalIntegrable P.bottom MeasureTheory.volume a b :=
  (P.bottom_admissible).2.1.intervalIntegrable a b

theorem top_intervalIntegrable (T a b : ℝ) :
    IntervalIntegrable (P.top T) MeasureTheory.volume a b :=
  (P.top_admissible T).2.1.intervalIntegrable a b

theorem right_intervalIntegrable (S a b : ℝ) :
    IntervalIntegrable (P.right S) MeasureTheory.volume a b :=
  (P.right_admissible S).2.1.intervalIntegrable a b

theorem left_intervalIntegrable (a b : ℝ) :
    IntervalIntegrable P.left MeasureTheory.volume a b :=
  (P.left_admissible).2.1.intervalIntegrable a b

/-- **The four edge first-order terms sum to `firstOrderTerm`.**

Going bottom → right → top backwards → left backwards, and composing in the
s854 order, the four contributions are

```
+∫₀ᵀ left ,  +∫₀ˢ (top T) ,  −∫₀ᵀ (right S) ,  −∫₀ˢ bottom
```

— the first two carrying `+` because they arrive through `star` (s878's
`star (1 − X) = 1 + X`). Their sum reassociates into
`(∫ top − ∫ bottom) − (∫ right − ∫ left)`, which is exactly
`firstOrderTerm S T` once `intervalIntegral.integral_sub` pulls the two
differences inside the integrals.

This is the step that could have been wrong: the same four integrals with the
`star` signs on the *other* pair would typecheck and would give the sum rather
than the difference, and the `O(S·T)` bound of s877 would then be about a
quantity the holonomy does not have. -/
theorem edge_firstOrder_sum (S T : ℝ) :
    (∫ τ in (0 : ℝ)..T, P.left τ) + (∫ σ in (0 : ℝ)..S, P.top T σ)
      + (-∫ τ in (0 : ℝ)..T, P.right S τ) + (-∫ σ in (0 : ℝ)..S, P.bottom σ)
      = P.firstOrderTerm S T := by
  have h₁ : (∫ σ in (0 : ℝ)..S, (P.A₁ σ T - P.A₁ σ 0))
      = (∫ σ in (0 : ℝ)..S, P.top T σ) - ∫ σ in (0 : ℝ)..S, P.bottom σ :=
    intervalIntegral.integral_sub (P.top_intervalIntegrable T 0 S)
      (P.bottom_intervalIntegrable 0 S)
  have h₂ : (∫ τ in (0 : ℝ)..T, (P.A₂ S τ - P.A₂ 0 τ))
      = (∫ τ in (0 : ℝ)..T, P.right S τ) - ∫ τ in (0 : ℝ)..T, P.left τ :=
    intervalIntegral.integral_sub (P.right_intervalIntegrable S 0 T)
      (P.left_intervalIntegrable 0 T)
  rw [firstOrderTerm, h₁, h₂]
  abel

end PlanarConnection

/-! ### The expansion (session 881)

Nine sessions of `NOT ATTEMPTED`. Here it is.

The four edge transports are each within `O(S²)` or `O(T²)` of their
first-order models (s876 forward, s878 reverse); the four-fold assembly
(s880) carries their first-order terms into the statement as a sum; the sign
matching above identifies that sum with `firstOrderTerm`; and s877 bounds
`firstOrderTerm` by `O(S·T)`.

Both halves of the resulting bound are second order in the side lengths. That
is the `O(ε²)` expansion. -/

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- **The rectangle holonomy, to first order.**

`‖H − (1 + firstOrderTerm)‖` is bounded by three nested `prodErr` steps, each
term of which is a product of two of the inputs — so with `r = O(S²) + O(T²)`
and `m = O(S) + O(T)` from the edge estimates, the whole bound is second
order.

Stated with a uniform remainder `r` and a uniform first-order size `m` across
the four edges: the four edges of a rectangle are bounded by the same
`P.bd` and the same window lengths, so carrying four separate constants would
add signature without adding generality. -/
theorem norm_rectangleHolonomy_sub_firstOrder_le [NormedStarGroup 𝔸]
    {S T : ℝ} {gb gr gt gl : ℝ → 𝔸} {r m : ℝ}
    (hlr : ‖star (gl T) - (1 + ∫ τ in (0 : ℝ)..T, P.left τ)‖ ≤ r)
    (htr : ‖star (gt S) - (1 + ∫ σ in (0 : ℝ)..S, P.top T σ)‖ ≤ r)
    (hrr : ‖gr T - (1 + -∫ τ in (0 : ℝ)..T, P.right S τ)‖ ≤ r)
    (hbr : ‖gb S - (1 + -∫ σ in (0 : ℝ)..S, P.bottom σ)‖ ≤ r)
    (hlm : ‖∫ τ in (0 : ℝ)..T, P.left τ‖ ≤ m)
    (htm : ‖∫ σ in (0 : ℝ)..S, P.top T σ‖ ≤ m)
    (hrm : ‖-∫ τ in (0 : ℝ)..T, P.right S τ‖ ≤ m)
    (hbm : ‖-∫ σ in (0 : ℝ)..S, P.bottom σ‖ ≤ m) :
    ‖star (gl T) * star (gt S) * gr T * gb S - (1 + P.firstOrderTerm S T)‖
      ≤ prodErr (prodErr (prodErr r m r m) (m + m) r m) (m + m + m) r m := by
  rw [← P.edge_firstOrder_sum S T]
  exact norm_mul4_sub_one_sub_add_le hlr htr hrr hbr hlm htm hrm hbm

/-- **The `O(ε²)` expansion.**

`‖H − 1‖ ≤ ‖firstOrderTerm‖ + (second-order budget)`, and `firstOrderTerm` is
`O(S·T)` by `norm_firstOrderTerm_le` (s877). Every term in the `prodErr`
budget is a product of two of `r, m`, so with `r = O(S² + T²)` and
`m = O(S + T)` from the edge estimates the whole right-hand side is second
order in the side lengths — for a square of side `ε`, `O(ε²)`.

This is the statement nine sessions of this arc were built for, and it is
where the lattice action's `a²` comes from: the `a¹` term is not small, it is
**absent**, because the four edges cancel it. -/
theorem norm_rectangleHolonomy_sub_one_le' [NormedStarGroup 𝔸] {L : ℝ}
    (hL₁ : ∀ σ t t' : ℝ, ‖P.A₁ σ t - P.A₁ σ t'‖ ≤ L * |t - t'|)
    (hL₂ : ∀ s s' τ : ℝ, ‖P.A₂ s τ - P.A₂ s' τ‖ ≤ L * |s - s'|)
    {S T : ℝ} (hS : 0 ≤ S) (hT : 0 ≤ T)
    {gb gr gt gl : ℝ → 𝔸} {r m : ℝ}
    (hlr : ‖star (gl T) - (1 + ∫ τ in (0 : ℝ)..T, P.left τ)‖ ≤ r)
    (htr : ‖star (gt S) - (1 + ∫ σ in (0 : ℝ)..S, P.top T σ)‖ ≤ r)
    (hrr : ‖gr T - (1 + -∫ τ in (0 : ℝ)..T, P.right S τ)‖ ≤ r)
    (hbr : ‖gb S - (1 + -∫ σ in (0 : ℝ)..S, P.bottom σ)‖ ≤ r)
    (hlm : ‖∫ τ in (0 : ℝ)..T, P.left τ‖ ≤ m)
    (htm : ‖∫ σ in (0 : ℝ)..S, P.top T σ‖ ≤ m)
    (hrm : ‖-∫ τ in (0 : ℝ)..T, P.right S τ‖ ≤ m)
    (hbm : ‖-∫ σ in (0 : ℝ)..S, P.bottom σ‖ ≤ m) :
    ‖star (gl T) * star (gt S) * gr T * gb S - 1‖
      ≤ (L * T * S + L * S * T)
        + prodErr (prodErr (prodErr r m r m) (m + m) r m) (m + m + m) r m := by
  have hsplit : star (gl T) * star (gt S) * gr T * gb S - 1
      = P.firstOrderTerm S T
        + (star (gl T) * star (gt S) * gr T * gb S - (1 + P.firstOrderTerm S T)) := by
    abel
  rw [hsplit]
  refine (norm_add_le _ _).trans (add_le_add ?_ ?_)
  · exact P.norm_firstOrderTerm_le hL₁ hL₂ hS hT
  · exact P.norm_rectangleHolonomy_sub_firstOrder_le hlr htr hrr hbr hlm htm hrm hbm

end PlanarConnection

/-! ### The square (session 882)

s881's expansion takes the four edge remainders `r` and first-order sizes `m`
as hypotheses. That is the right factoring for the theorem and the wrong one
for a *caller*, who has a `PlanarConnection` and four lifts and no reason to
have computed either constant.

This closes that gap for the case the headline is actually about: a **square**
of side `ε`. Both constants are then derivable from `P.bd` and `ε` alone, and
every term of the resulting bound is visibly `O(ε²)`.

Squares rather than general rectangles because uniformising `r` and `m` across
two different side lengths means carrying `max S T` through six places for no
gain — the `O(ε²)` statement is about squares, and the general-rectangle
version is s881's, with the constants supplied by hand. -/

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- Each edge's first-order term is bounded by `P.bd · ε` on a window of length
`ε` — the pointwise coefficient bound integrated over the window. -/
theorem norm_edge_integral_le {ε : ℝ} (hε : 0 ≤ ε) (f : ℝ → 𝔸)
    (hf : ∀ t, ‖f t‖ ≤ (P.bd : ℝ)) :
    ‖∫ t in (0 : ℝ)..ε, f t‖ ≤ (P.bd : ℝ) * ε := by
  simpa [abs_of_nonneg hε] using
    intervalIntegral.norm_integral_le_of_norm_le_const
      (fun t _ => hf t) (a := (0 : ℝ)) (b := ε)

/-- **The `O(ε²)` bound on a square, from the connection alone.**

`m = P.bd · ε` bounds each edge's first-order term and `r` is the s876/s878
second-order remainder at window `ε`; both are `O(ε)` and `O(ε²)`
respectively, so every term of the `prodErr` tower — each a product of two of
them — is `O(ε²)` or smaller, and `norm_firstOrderTerm_le`'s `2·L·ε²` is
second order by construction.

The caller supplies four lifts and their ODEs; the constants come from
`P.bd`. -/
theorem norm_squareHolonomy_sub_one_le [NormedStarGroup 𝔸] {L ε : ℝ}
    (hL₁ : ∀ σ t t' : ℝ, ‖P.A₁ σ t - P.A₁ σ t'‖ ≤ L * |t - t'|)
    (hL₂ : ∀ s s' τ : ℝ, ‖P.A₂ s τ - P.A₂ s' τ‖ ≤ L * |s - s'|)
    (hε : 0 ≤ ε) {gb gr gt gl : ℝ → 𝔸}
    (hlr : ‖star (gl ε) - (1 + ∫ τ in (0 : ℝ)..ε, P.left τ)‖
      ≤ (P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
    (htr : ‖star (gt ε) - (1 + ∫ σ in (0 : ℝ)..ε, P.top ε σ)‖
      ≤ (P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
    (hrr : ‖gr ε - (1 + -∫ τ in (0 : ℝ)..ε, P.right ε τ)‖
      ≤ (P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
    (hbr : ‖gb ε - (1 + -∫ σ in (0 : ℝ)..ε, P.bottom σ)‖
      ≤ (P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε) :
    ‖star (gl ε) * star (gt ε) * gr ε * gb ε - 1‖
      ≤ (L * ε * ε + L * ε * ε)
        + prodErr
            (prodErr
              (prodErr
                ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
                ((P.bd : ℝ) * ε)
                ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
                ((P.bd : ℝ) * ε))
              ((P.bd : ℝ) * ε + (P.bd : ℝ) * ε)
              ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
              ((P.bd : ℝ) * ε))
            ((P.bd : ℝ) * ε + (P.bd : ℝ) * ε + (P.bd : ℝ) * ε)
            ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
            ((P.bd : ℝ) * ε) := by
  have hbdb : ∀ f : ℝ → 𝔸, (∀ t, ‖f t‖ ≤ (P.bd : ℝ)) →
      ‖∫ t in (0 : ℝ)..ε, f t‖ ≤ (P.bd : ℝ) * ε := fun f hf => P.norm_edge_integral_le hε f hf
  have hb : ∀ σ, ‖P.bottom σ‖ ≤ (P.bd : ℝ) := fun σ => by
    exact_mod_cast (P.bottom_admissible).1 σ
  have ht : ∀ σ, ‖P.top ε σ‖ ≤ (P.bd : ℝ) := fun σ => by
    exact_mod_cast (P.top_admissible ε).1 σ
  have hr : ∀ τ, ‖P.right ε τ‖ ≤ (P.bd : ℝ) := fun τ => by
    exact_mod_cast (P.right_admissible ε).1 τ
  have hl : ∀ τ, ‖P.left τ‖ ≤ (P.bd : ℝ) := fun τ => by
    exact_mod_cast (P.left_admissible).1 τ
  exact P.norm_rectangleHolonomy_sub_one_le' hL₁ hL₂ hε hε hlr htr hrr hbr
    (hbdb _ hl) (hbdb _ ht) (by rw [norm_neg]; exact hbdb _ hr)
    (by rw [norm_neg]; exact hbdb _ hb)

end PlanarConnection

/-! ### Is the bound informative? (session 883)

An `O(ε²)` bound that never gets small is not a statement about second order,
it is a statement about nothing. `norm_squareHolonomy_sub_one_le`'s right-hand
side is a `prodErr` tower over an exponential and it is not obvious by
inspection that it vanishes with `ε`.

It does, and this names it and proves it. `squareBound` is the theorem's
right-hand side as a function of the side length; it is `0` at `ε = 0` and
continuous, so it tends to `0` as the square shrinks.

What this does *not* establish is the **rate** — that the bound is `Θ(ε²)`
rather than merely `o(1)`. Every term visibly carries at least two factors of
`ε`, so the rate is there to be extracted, and extracting it is a separate
statement about `squareBound / ε²`. -/

/-- **The square bound as a function of the side length.** `C` is the
connection's coefficient bound, `nrm` is `‖(1 : 𝔸)‖`, `L` the transverse
Lipschitz constant. Definitionally the right-hand side of
`PlanarConnection.norm_squareHolonomy_sub_one_le`. -/
noncomputable def squareBound (C nrm L ε : ℝ) : ℝ :=
  (L * ε * ε + L * ε * ε)
    + prodErr
        (prodErr
          (prodErr (C * (C * (nrm * Real.exp (C * ε)) * ε) * ε) (C * ε)
            (C * (C * (nrm * Real.exp (C * ε)) * ε) * ε) (C * ε))
          (C * ε + C * ε)
          (C * (C * (nrm * Real.exp (C * ε)) * ε) * ε) (C * ε))
        (C * ε + C * ε + C * ε)
        (C * (C * (nrm * Real.exp (C * ε)) * ε) * ε) (C * ε)

/-- **A degenerate square has bound zero.** Every term carries at least one
factor of `ε`, so the whole tower collapses. -/
@[simp] theorem squareBound_zero (C nrm L : ℝ) : squareBound C nrm L 0 = 0 := by
  simp [squareBound, prodErr]

/-- **The bound is continuous in the side length.** A polynomial in `ε` and
`Real.exp (C · ε)`. -/
theorem continuous_squareBound (C nrm L : ℝ) :
    Continuous (squareBound C nrm L) := by
  unfold squareBound prodErr
  fun_prop

/-- **The bound vanishes as the square shrinks.** Continuity plus the value at
`0` — which is what makes `norm_squareHolonomy_sub_one_le` a statement about
small squares rather than a true inequality that never bites.

The *rate* is not established here: this says `o(1)`, and every term carries at
least two factors of `ε` so `O(ε²)` is available, but that is a separate
statement about `squareBound / ε²`. -/
theorem tendsto_squareBound_zero (C nrm L : ℝ) :
    Filter.Tendsto (squareBound C nrm L) (nhds 0) (nhds 0) := by
  have h := (continuous_squareBound C nrm L).continuousAt (x := (0 : ℝ))
  rwa [ContinuousAt, squareBound_zero] at h

namespace PlanarConnection

variable (P : PlanarConnection 𝔸)

/-- **The theorem's right-hand side is `squareBound`.** By `rfl`; stated so the
vanishing above transfers to `norm_squareHolonomy_sub_one_le` without anyone
re-reading the tower. -/
theorem squareHolonomy_bound_eq (L ε : ℝ) :
    (L * ε * ε + L * ε * ε)
      + prodErr
          (prodErr
            (prodErr
              ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
              ((P.bd : ℝ) * ε)
              ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
              ((P.bd : ℝ) * ε))
            ((P.bd : ℝ) * ε + (P.bd : ℝ) * ε)
            ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
            ((P.bd : ℝ) * ε))
          ((P.bd : ℝ) * ε + (P.bd : ℝ) * ε + (P.bd : ℝ) * ε)
          ((P.bd : ℝ) * ((P.bd : ℝ) * (‖(1 : 𝔸)‖ * Real.exp ((P.bd : ℝ) * ε)) * ε) * ε)
          ((P.bd : ℝ) * ε)
      = squareBound (P.bd : ℝ) ‖(1 : 𝔸)‖ L ε := rfl

end PlanarConnection

/-! ### The rate (session 884)

s883 proved `squareBound → 0` and said plainly that the **rate** — that it
vanishes like `ε²` rather than merely vanishing — was still prose. This is the
structural half of that: `prodErr` *preserves* second order.

Given inputs that are `O(ε²)` (the remainders) and `O(ε)` (the first-order
sizes), every one of `prodErr`'s six terms is `O(ε²)` on `ε ∈ [0,1]` — two are
already, and the other four are `ε³` or `ε⁴` which are smaller. So one product
step cannot degrade the order, and the three-deep tower therefore cannot
either.

What remains after this is arithmetic, not structure: instantiating the
constants through three nested applications, where the accumulated first-order
size grows `K₂ → 2K₂ → 3K₂`. Named in the journal rather than claimed. -/

/-- **One product step preserves second order.**

If both remainders are `≤ K₁·ε²` and both first-order sizes are `≤ K₂·ε`, then
`prodErr` of them is `≤ (2K₁ + K₂² + 2K₁K₂ + K₁²)·ε²` for `ε ∈ [0,1]`.

The `ε ≤ 1` hypothesis is where `ε³ ≤ ε²` and `ε⁴ ≤ ε²` come from — the four
mixed terms are *better* than second order and are simply absorbed. -/
theorem prodErr_le_of_le {rA mA rB mB K₁ K₂ ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hrA0 : 0 ≤ rA) (hrB0 : 0 ≤ rB) (hmA0 : 0 ≤ mA) (hmB0 : 0 ≤ mB)
    (hK1 : 0 ≤ K₁) (hK2 : 0 ≤ K₂)
    (hrA : rA ≤ K₁ * ε ^ 2) (hrB : rB ≤ K₁ * ε ^ 2)
    (hmA : mA ≤ K₂ * ε) (hmB : mB ≤ K₂ * ε) :
    prodErr rA mA rB mB ≤ (2 * K₁ + K₂ ^ 2 + 2 * K₁ * K₂ + K₁ ^ 2) * ε ^ 2 := by
  have hε2 : (0 : ℝ) ≤ ε ^ 2 := sq_nonneg ε
  have hcube : ε ^ 3 ≤ ε ^ 2 := by nlinarith
  have hquart : ε ^ 4 ≤ ε ^ 2 := by nlinarith
  have hKe : (0 : ℝ) ≤ K₂ * ε := mul_nonneg hK2 hε0
  have hKe2 : (0 : ℝ) ≤ K₁ * ε ^ 2 := mul_nonneg hK1 hε2
  have h1 : mA * mB ≤ K₂ ^ 2 * ε ^ 2 :=
    calc mA * mB ≤ (K₂ * ε) * (K₂ * ε) := mul_le_mul hmA hmB hmB0 hKe
      _ = K₂ ^ 2 * ε ^ 2 := by ring
  have h2 : mA * rB ≤ K₁ * K₂ * ε ^ 2 :=
    calc mA * rB ≤ (K₂ * ε) * (K₁ * ε ^ 2) := mul_le_mul hmA hrB hrB0 hKe
      _ = (K₁ * K₂) * ε ^ 3 := by ring
      _ ≤ (K₁ * K₂) * ε ^ 2 :=
          mul_le_mul_of_nonneg_left hcube (mul_nonneg hK1 hK2)
  have h3 : rA * mB ≤ K₁ * K₂ * ε ^ 2 :=
    calc rA * mB ≤ (K₁ * ε ^ 2) * (K₂ * ε) := mul_le_mul hrA hmB hmB0 hKe2
      _ = (K₁ * K₂) * ε ^ 3 := by ring
      _ ≤ (K₁ * K₂) * ε ^ 2 :=
          mul_le_mul_of_nonneg_left hcube (mul_nonneg hK1 hK2)
  have h4 : rA * rB ≤ K₁ ^ 2 * ε ^ 2 :=
    calc rA * rB ≤ (K₁ * ε ^ 2) * (K₁ * ε ^ 2) := mul_le_mul hrA hrB hrB0 hKe2
      _ = K₁ ^ 2 * ε ^ 4 := by ring
      _ ≤ K₁ ^ 2 * ε ^ 2 := mul_le_mul_of_nonneg_left hquart (sq_nonneg K₁)
  unfold prodErr
  nlinarith

/-! ### The rate, instantiated (session 885)

s884 proved that one product step preserves second order and left the constants
as "arithmetic, named not claimed". Doing that arithmetic turned up something
better than a constant: **the bounding constant is `prodErr` of the bounding
constants**.

That is not a coincidence. `prodErr` is bilinear in exactly the way the
estimate is, so the second-order coefficient of a product step is the same
expression applied to the coefficients. The three-deep tower's coefficient is
therefore the same three-deep tower, evaluated at `K₁ = C²·nrm·e^C` and
`K₂ = C` — the shape of `squareBound` reproduced one level up. -/

/-- **One product step, with independent constants — and the bound is `prodErr`
of them.**

The s884 version required the same `K₁, K₂` on both sides, which does not
compose: the accumulated first-order size grows at each step. This takes four
constants and returns `prodErr KA₁ KA₂ KB₁ KB₂ · ε²`, so the constants nest
exactly as the quantities do. -/
theorem prodErr_le_of_le' {rA mA rB mB KA₁ KA₂ KB₁ KB₂ ε : ℝ}
    (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hrA0 : 0 ≤ rA) (hrB0 : 0 ≤ rB) (hmB0 : 0 ≤ mB)
    (hKA1 : 0 ≤ KA₁) (hKA2 : 0 ≤ KA₂) (hKB1 : 0 ≤ KB₁) (hKB2 : 0 ≤ KB₂)
    (hrA : rA ≤ KA₁ * ε ^ 2) (hrB : rB ≤ KB₁ * ε ^ 2)
    (hmA : mA ≤ KA₂ * ε) (hmB : mB ≤ KB₂ * ε) (hmA0 : 0 ≤ mA) :
    prodErr rA mA rB mB ≤ prodErr KA₁ KA₂ KB₁ KB₂ * ε ^ 2 := by
  have hε2 : (0 : ℝ) ≤ ε ^ 2 := sq_nonneg ε
  have hcube : ε ^ 3 ≤ ε ^ 2 := by nlinarith
  have hquart : ε ^ 4 ≤ ε ^ 2 := by nlinarith
  have hA2e : (0 : ℝ) ≤ KA₂ * ε := mul_nonneg hKA2 hε0
  have hA1e : (0 : ℝ) ≤ KA₁ * ε ^ 2 := mul_nonneg hKA1 hε2
  have h1 : mA * mB ≤ KA₂ * KB₂ * ε ^ 2 :=
    calc mA * mB ≤ (KA₂ * ε) * (KB₂ * ε) := mul_le_mul hmA hmB hmB0 hA2e
      _ = KA₂ * KB₂ * ε ^ 2 := by ring
  have h2 : mA * rB ≤ KA₂ * KB₁ * ε ^ 2 :=
    calc mA * rB ≤ (KA₂ * ε) * (KB₁ * ε ^ 2) := mul_le_mul hmA hrB hrB0 hA2e
      _ = (KA₂ * KB₁) * ε ^ 3 := by ring
      _ ≤ (KA₂ * KB₁) * ε ^ 2 :=
          mul_le_mul_of_nonneg_left hcube (mul_nonneg hKA2 hKB1)
  have h3 : rA * mB ≤ KA₁ * KB₂ * ε ^ 2 :=
    calc rA * mB ≤ (KA₁ * ε ^ 2) * (KB₂ * ε) := mul_le_mul hrA hmB hmB0 hA1e
      _ = (KA₁ * KB₂) * ε ^ 3 := by ring
      _ ≤ (KA₁ * KB₂) * ε ^ 2 :=
          mul_le_mul_of_nonneg_left hcube (mul_nonneg hKA1 hKB2)
  have h4 : rA * rB ≤ KA₁ * KB₁ * ε ^ 2 :=
    calc rA * rB ≤ (KA₁ * ε ^ 2) * (KB₁ * ε ^ 2) := mul_le_mul hrA hrB hrB0 hA1e
      _ = (KA₁ * KB₁) * ε ^ 4 := by ring
      _ ≤ (KA₁ * KB₁) * ε ^ 2 :=
          mul_le_mul_of_nonneg_left hquart (mul_nonneg hKA1 hKB1)
  unfold prodErr
  nlinarith

/-- `prodErr` of nonnegatives is nonnegative — needed to feed one step's output
into the next as a remainder. -/
theorem prodErr_nonneg {rA mA rB mB : ℝ} (hrA : 0 ≤ rA) (hmA : 0 ≤ mA)
    (hrB : 0 ≤ rB) (hmB : 0 ≤ mB) : 0 ≤ prodErr rA mA rB mB := by
  unfold prodErr; positivity

/-- **The rate, instantiated: `squareBound` is `O(ε²)` with an explicit
constant, and the constant is the same tower.**

With `K₁ = C²·nrm·e^C` bounding each edge remainder and `K₂ = C` each
first-order size, three applications of `prodErr_le_of_le'` give

```
squareBound C nrm L ε ≤ (2L + prodErr (prodErr (prodErr K₁ K₂ K₁ K₂) 2K₂ K₁ K₂) 3K₂ K₁ K₂) · ε²
```

on `ε ∈ [0, 1]` — the coefficient is `squareBound`'s own shape evaluated at the
coefficients, because `prodErr` is bilinear in exactly the way the estimate is.

This closes what s883 named: the `O(ε²)` claim made in the s881 and s882
journals is now a theorem rather than an observation about a formula. -/
theorem squareBound_le {C nrm L ε : ℝ} (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (hC : 0 ≤ C) (hnrm : 0 ≤ nrm) (hL : 0 ≤ L) :
    squareBound C nrm L ε
      ≤ (2 * L
          + prodErr
              (prodErr (prodErr (C ^ 2 * nrm * Real.exp C) C
                  (C ^ 2 * nrm * Real.exp C) C)
                (C + C) (C ^ 2 * nrm * Real.exp C) C)
              (C + C + C) (C ^ 2 * nrm * Real.exp C) C) * ε ^ 2 := by
  set K₁ : ℝ := C ^ 2 * nrm * Real.exp C with hK₁
  set R : ℝ := C * (C * (nrm * Real.exp (C * ε)) * ε) * ε with hR
  have hε2 : (0 : ℝ) ≤ ε ^ 2 := sq_nonneg ε
  have hCe : (0 : ℝ) ≤ C * ε := mul_nonneg hC hε0
  have hK₁0 : (0 : ℝ) ≤ K₁ := by
    rw [hK₁]; exact mul_nonneg (mul_nonneg (sq_nonneg C) hnrm) (Real.exp_pos _).le
  have hR0 : (0 : ℝ) ≤ R := by
    rw [hR]
    exact mul_nonneg (mul_nonneg hC
      (mul_nonneg (mul_nonneg hC (mul_nonneg hnrm (Real.exp_pos _).le)) hε0)) hε0
  have hRle : R ≤ K₁ * ε ^ 2 := by
    have hexp : Real.exp (C * ε) ≤ Real.exp C := Real.exp_le_exp.mpr (by nlinarith)
    have hshape : R = (C ^ 2 * nrm * ε ^ 2) * Real.exp (C * ε) := by rw [hR]; ring
    have hnn : (0 : ℝ) ≤ C ^ 2 * nrm * ε ^ 2 :=
      mul_nonneg (mul_nonneg (sq_nonneg C) hnrm) hε2
    rw [hshape, hK₁]
    calc (C ^ 2 * nrm * ε ^ 2) * Real.exp (C * ε)
        ≤ (C ^ 2 * nrm * ε ^ 2) * Real.exp C := mul_le_mul_of_nonneg_left hexp hnn
      _ = C ^ 2 * nrm * Real.exp C * ε ^ 2 := by ring
  -- step 1
  have s1 : prodErr R (C * ε) R (C * ε) ≤ prodErr K₁ C K₁ C * ε ^ 2 :=
    prodErr_le_of_le' hε0 hε1 hR0 hR0 hCe hK₁0 hC hK₁0 hC hRle hRle le_rfl le_rfl hCe
  have s10 : (0 : ℝ) ≤ prodErr R (C * ε) R (C * ε) := prodErr_nonneg hR0 hCe hR0 hCe
  have hK1P : (0 : ℝ) ≤ prodErr K₁ C K₁ C := prodErr_nonneg hK₁0 hC hK₁0 hC
  -- step 2
  have hm2 : C * ε + C * ε ≤ (C + C) * ε := le_of_eq (by ring)
  have hm20 : (0 : ℝ) ≤ C * ε + C * ε := add_nonneg hCe hCe
  have s2 : prodErr (prodErr R (C * ε) R (C * ε)) (C * ε + C * ε) R (C * ε)
      ≤ prodErr (prodErr K₁ C K₁ C) (C + C) K₁ C * ε ^ 2 :=
    prodErr_le_of_le' hε0 hε1 s10 hR0 hCe hK1P (add_nonneg hC hC) hK₁0 hC s1 hRle hm2 le_rfl hm20
  have s20 : (0 : ℝ) ≤ prodErr (prodErr R (C * ε) R (C * ε)) (C * ε + C * ε) R (C * ε) :=
    prodErr_nonneg s10 hm20 hR0 hCe
  have hK2P : (0 : ℝ) ≤ prodErr (prodErr K₁ C K₁ C) (C + C) K₁ C :=
    prodErr_nonneg hK1P (add_nonneg hC hC) hK₁0 hC
  -- step 3
  have hm3 : C * ε + C * ε + C * ε ≤ (C + C + C) * ε := le_of_eq (by ring)
  have hm30 : (0 : ℝ) ≤ C * ε + C * ε + C * ε := add_nonneg hm20 hCe
  have s3 : prodErr (prodErr (prodErr R (C * ε) R (C * ε)) (C * ε + C * ε) R (C * ε))
        (C * ε + C * ε + C * ε) R (C * ε)
      ≤ prodErr (prodErr (prodErr K₁ C K₁ C) (C + C) K₁ C) (C + C + C) K₁ C * ε ^ 2 :=
    prodErr_le_of_le' hε0 hε1 s20 hR0 hCe hK2P (add_nonneg (add_nonneg hC hC) hC) hK₁0 hC
      s2 hRle hm3 le_rfl hm30
  have hfirst : L * ε * ε + L * ε * ε = 2 * L * ε ^ 2 := by ring
  unfold squareBound
  rw [← hR, hfirst]
  nlinarith [s3]

/-! ### Where the estimate does not reach (session 886)

Three journals have carried the same open question: *how loose is the bound?*
The arc has exactly one case with an exact answer — s865's quaternion square,
where `rectHolonomy quatI quatJ (π/2) (π/2) = -1` — and comparing the two is
the only available reality check.

The comparison cannot be made, and the reason is the honest finding:
`squareBound_le` requires `ε ≤ 1`, and the quaternion square has `ε = π/2 > 1`.
**The one instance with an exact answer lies outside the estimate's
hypotheses.**

That is not a defect. `ε ≤ 1` is where `ε³ ≤ ε²` comes from, and an asymptotic
estimate has no obligation to be informative at a quarter turn. But it does
mean the arc's `O(ε²)` machinery and the arc's one computed holonomy have never
been in contact, and saying so is better than leaving the question open a
fourth time.

Also here: a second, independent derivation of `constPlanar_firstOrderTerm`
(s877) through the Lipschitz route, which is the cross-check the two results
deserve. -/

namespace PlanarConnection

/-- **A constant connection is `0`-Lipschitz transversely.** Both components
are constant, so both transverse differences are identically zero. -/
theorem constPlanar_lipschitz_zero (a b : 𝔸) (ha : star a = -a) (hb : star b = -b) :
    (∀ σ t t' : ℝ,
      ‖(constPlanar a b ha hb).A₁ σ t - (constPlanar a b ha hb).A₁ σ t'‖
        ≤ 0 * |t - t'|) ∧
    (∀ s s' τ : ℝ,
      ‖(constPlanar a b ha hb).A₂ s τ - (constPlanar a b ha hb).A₂ s' τ‖
        ≤ 0 * |s - s'|) := by
  constructor <;> intro _ _ _ <;> simp [constPlanar]

/-- **`constPlanar`'s first-order term vanishes — by the second route.**
`norm_firstOrderTerm_le` at `L = 0` gives `‖firstOrderTerm‖ ≤ 0`, hence `= 0`.

s877 proved the same thing by computing the two transverse differences
directly. Two independent derivations agreeing is worth more than either alone:
the s877 version is a `simp` on the definition, this one runs through the whole
`O(S·T)` cancellation estimate, and if the estimate had a sign error they would
disagree. -/
theorem constPlanar_firstOrderTerm_via_lipschitz (a b : 𝔸)
    (ha : star a = -a) (hb : star b = -b) {S T : ℝ} (hS : 0 ≤ S) (hT : 0 ≤ T) :
    (constPlanar a b ha hb).firstOrderTerm S T = 0 := by
  obtain ⟨h1, h2⟩ := constPlanar_lipschitz_zero a b ha hb
  have := (constPlanar a b ha hb).norm_firstOrderTerm_le (L := 0) h1 h2 hS hT
  simp only [zero_mul] at this
  exact norm_le_zero_iff.mp (by simpa using this)

end PlanarConnection

/-- **The quarter turn is outside the estimate's range.** `squareBound_le`
needs `ε ≤ 1`; the quaternion square of s865 has `ε = π/2 > 1`. -/
theorem quatSquare_side_gt_one : (1 : ℝ) < Real.pi / 2 := by
  linarith [Real.pi_gt_three]

/-- **The arc's one exact answer and its one estimate have never been in
contact.**

`rectHolonomy quatI quatJ (π/2) (π/2) = -1` is exact (s865). `squareBound_le`
is the estimate. The square's side is `π/2 > 1`, and the estimate assumes
`ε ≤ 1` — so the estimate says nothing here, and no comparison between them
exists.

Stated rather than left as an open question for a fourth journal. The honest
consequence: this development's `O(ε²)` machinery has never been checked
against a case where the answer is independently known, and the only candidate
is out of range. -/
theorem quatSquare_exact_but_out_of_range :
    rectHolonomy quatI quatJ (Real.pi / 2) (Real.pi / 2) = -1 ∧ (1 : ℝ) < Real.pi / 2 :=
  ⟨rectHolonomy_quatI_quatJ, quatSquare_side_gt_one⟩

-- Type-check verification (Core Principle 6)
#check @PlanarConnection
#check @PlanarConnection.exists_rectangleHolonomy
#check @PlanarConnection.rectangleHolonomy_well_defined
#check @PlanarConnection.constPlanar_rectangleHolonomy
#check @PlanarConnection.rectangleHolonomy_width_zero
#check @PlanarConnection.rectangleHolonomy_height_zero
#check @PlanarConnection.rectangleHolonomy_second_component_zero
#check @PlanarConnection.rectangleHolonomy_reverse
#check @closure_holonomySet_le
#check @rectHolonomy_mem_holonomySet
#check @quaternion_holonomySet_ne_one
#check @norm_transport_sub_one_le
#check @norm_mul_sub_one_le
#check @norm_transport_le_exp
#check @norm_transport_sub_one_le_of_coefficient
#check @norm_mul4_sub_one_le
#check @transport_integral_form
#check @norm_transport_sub_first_order_le
#check @PlanarConnection.firstOrderTerm
#check @PlanarConnection.norm_firstOrderTerm_le
#check @star_intervalIntegral
#check @norm_star_transport_sub_first_order_le
#check @norm_mul_sub_one_sub_add_le
#check @prodErr
#check @norm_mul4_sub_one_sub_add_le
#check @PlanarConnection.edge_firstOrder_sum
#check @PlanarConnection.norm_rectangleHolonomy_sub_firstOrder_le
#check @PlanarConnection.norm_rectangleHolonomy_sub_one_le'
#check @PlanarConnection.norm_squareHolonomy_sub_one_le
#check @squareBound
#check @tendsto_squareBound_zero
#check @prodErr_le_of_le
#check @prodErr_le_of_le'
#check @squareBound_le
#check @quatSquare_exact_but_out_of_range

end PlanarConnections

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
assert_no_sorry UnitaryBundleLift.isTransport_endpoint
assert_no_sorry UnitaryBundleLift.isTransport_of_isRestTransport
assert_no_sorry UnitaryBundleLift.isRestTransport_of_isTransport
assert_no_sorry UnitaryBundleLift.isRestTransport_iff_isTransport
assert_no_sorry UnitaryBundleLift.mem_restTransportSubgroup_iff_isTransport
assert_no_sorry UnitaryBundleLift.transport_mem_restTransportSubgroup
assert_no_sorry UnitaryBundleLift.constI_not_restsAtEnds
assert_no_sorry UnitaryBundleLift.isTransport_exp_neg_I
assert_no_sorry UnitaryBundleLift.exp_neg_I_ne_one
assert_no_sorry UnitaryBundleLift.restIsFree_separation
assert_no_sorry UnitaryBundleLift.isTransport_exp
assert_no_sorry UnitaryBundleLift.exp_mem_restTransportSubgroup
assert_no_sorry UnitaryBundleLift.exp_neg_I_agrees
assert_no_sorry UnitaryBundleLift.isTransport_exp_neg_I_via_general
assert_no_sorry UnitaryBundleLift.transport_joinedIn_unitary
assert_no_sorry UnitaryBundleLift.restTransportSubgroup_le_pathComponent
assert_no_sorry UnitaryBundleLift.isTransport_of_mem_unitary_complex
assert_no_sorry UnitaryBundleLift.restTransportSubgroup_complex_eq_top
assert_no_sorry UnitaryBundleLift.restTransportSubgroup_complex_ne_bot
assert_no_sorry UnitaryBundleLift.closure_expSkew_le_restTransportSubgroup
assert_no_sorry UnitaryBundleLift.isTransport_iff_exists_isTransportOn
assert_no_sorry UnitaryBundleLift.isTransportOn_rescale
assert_no_sorry UnitaryBundleLift.isTransport_iff_isTransportOn_one
assert_no_sorry UnitaryBundleLift.mem_restTransportSubgroup_iff_isTransportOn_one
-- s865: the rectangle holonomy and the non-flat quaternion witness.
assert_no_sorry UnitaryBundleLift.isTransport_mul
assert_no_sorry UnitaryBundleLift.isTransport_one
assert_no_sorry UnitaryBundleLift.isTransport_star
assert_no_sorry UnitaryBundleLift.star_smul_eq_neg
assert_no_sorry UnitaryBundleLift.exp_mul_exp_neg
assert_no_sorry UnitaryBundleLift.rectHolonomy_isTransport
assert_no_sorry UnitaryBundleLift.rectHolonomy_eq_one_of_commute
assert_no_sorry UnitaryBundleLift.rectHolonomy_eq_one_of_curvature_zero
assert_no_sorry UnitaryBundleLift.star_quatI
assert_no_sorry UnitaryBundleLift.star_quatJ
assert_no_sorry UnitaryBundleLift.quatI_not_commute_quatJ
assert_no_sorry UnitaryBundleLift.quat_curvature_ne_zero
assert_no_sorry UnitaryBundleLift.norm_quatI
assert_no_sorry UnitaryBundleLift.norm_quatJ
assert_no_sorry UnitaryBundleLift.exp_quarter_turn
assert_no_sorry UnitaryBundleLift.exp_neg_quarter_turn
assert_no_sorry UnitaryBundleLift.rectHolonomy_quatI_quatJ
assert_no_sorry UnitaryBundleLift.rectHolonomy_quatI_quatJ_ne_one
assert_no_sorry UnitaryBundleLift.quat_nonflat_separation
-- s866: the axis-angle determination of the SU(2) transport group.
assert_no_sorry UnitaryBundleLift.exp_axis_angle
assert_no_sorry UnitaryBundleLift.normSq_split
assert_no_sorry UnitaryBundleLift.isTransport_of_mem_unitary_quaternion
assert_no_sorry UnitaryBundleLift.restTransportSubgroup_quaternion_eq_top
assert_no_sorry UnitaryBundleLift.quatI_mem_unitary
assert_no_sorry UnitaryBundleLift.quatJ_mem_unitary
assert_no_sorry UnitaryBundleLift.restTransportSubgroup_quaternion_noncommutative
-- s867: existence + uniqueness of the transport, and rectHolonomy derived.
assert_no_sorry UnitaryBundleLift.exists_transport_of_coefficient
assert_no_sorry UnitaryBundleLift.transport_unique
assert_no_sorry UnitaryBundleLift.transport_const_eq_exp
assert_no_sorry UnitaryBundleLift.star_exp_of_skew
assert_no_sorry UnitaryBundleLift.rectHolonomy_eq_edge_composite
-- s868: the two-parameter connection and its rectangle holonomy.
assert_no_sorry UnitaryBundleLift.PlanarConnection
assert_no_sorry UnitaryBundleLift.PlanarConnection.bottom
assert_no_sorry UnitaryBundleLift.PlanarConnection.right
assert_no_sorry UnitaryBundleLift.PlanarConnection.top
assert_no_sorry UnitaryBundleLift.PlanarConnection.left
assert_no_sorry UnitaryBundleLift.PlanarConnection.bottom_admissible
assert_no_sorry UnitaryBundleLift.PlanarConnection.right_admissible
assert_no_sorry UnitaryBundleLift.PlanarConnection.top_admissible
assert_no_sorry UnitaryBundleLift.PlanarConnection.left_admissible
assert_no_sorry UnitaryBundleLift.PlanarConnection.exists_rectangleHolonomy
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_well_defined
assert_no_sorry UnitaryBundleLift.PlanarConnection.constPlanar
assert_no_sorry UnitaryBundleLift.PlanarConnection.constPlanar_rectangleHolonomy
-- s869: the degenerate-rectangle boundary cases.
assert_no_sorry UnitaryBundleLift.transport_zero_eq_one
assert_no_sorry UnitaryBundleLift.isTransport_mem_unitary
assert_no_sorry UnitaryBundleLift.PlanarConnection.edge_lift_mem_unitary
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_width_zero
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_height_zero
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_second_component_zero
-- s870: reversal, and the group the rectangles generate.
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_reverse
assert_no_sorry UnitaryBundleLift.PlanarConnection.rectangleHolonomy_mul_reverse
assert_no_sorry UnitaryBundleLift.holonomySet
assert_no_sorry UnitaryBundleLift.closure_holonomySet_le
-- s871: the holonomy group is not trivial.
assert_no_sorry UnitaryBundleLift.hasDerivWithinAt_exp_neg_smul
assert_no_sorry UnitaryBundleLift.rectHolonomy_mem_holonomySet
assert_no_sorry UnitaryBundleLift.quaternion_holonomySet_ne_one
-- s872: the first-order transport bound.
assert_no_sorry UnitaryBundleLift.norm_transport_sub_one_le
assert_no_sorry UnitaryBundleLift.norm_transport_sub_one_le'
assert_no_sorry UnitaryBundleLift.norm_mul_sub_one_le
assert_no_sorry UnitaryBundleLift.transport_zero_window
-- s873: Gronwall at the algebra grade.
assert_no_sorry UnitaryBundleLift.norm_transport_le_exp
assert_no_sorry UnitaryBundleLift.norm_transport_sub_one_le_of_coefficient
-- s874: the four-factor perimeter bound.
assert_no_sorry UnitaryBundleLift.norm_mul4_sub_one_le
-- s875: the integral form of the transport equation.
assert_no_sorry UnitaryBundleLift.transport_integral_form
-- s876: the first Dyson step (second-order remainder, one parameter).
assert_no_sorry UnitaryBundleLift.norm_transport_sub_first_order_le
-- s877: the four-edge cancellation.
assert_no_sorry UnitaryBundleLift.PlanarConnection.firstOrderTerm
assert_no_sorry UnitaryBundleLift.PlanarConnection.norm_firstOrderTerm_le
assert_no_sorry UnitaryBundleLift.PlanarConnection.constPlanar_firstOrderTerm
-- s878: the return edges.
assert_no_sorry UnitaryBundleLift.star_intervalIntegral
assert_no_sorry UnitaryBundleLift.norm_star_transport_sub_first_order_le
-- s879: the assembly primitive (products carry first-order terms).
assert_no_sorry UnitaryBundleLift.norm_mul_sub_one_sub_add_le
-- s880: the four-fold assembly.
assert_no_sorry UnitaryBundleLift.norm_mul_sub_one_sub_add_le'
assert_no_sorry UnitaryBundleLift.norm_mul4_sub_one_sub_add_le
-- s881: the O(eps^2) expansion.
assert_no_sorry UnitaryBundleLift.PlanarConnection.bottom_intervalIntegrable
assert_no_sorry UnitaryBundleLift.PlanarConnection.top_intervalIntegrable
assert_no_sorry UnitaryBundleLift.PlanarConnection.right_intervalIntegrable
assert_no_sorry UnitaryBundleLift.PlanarConnection.left_intervalIntegrable
assert_no_sorry UnitaryBundleLift.PlanarConnection.edge_firstOrder_sum
assert_no_sorry UnitaryBundleLift.PlanarConnection.norm_rectangleHolonomy_sub_firstOrder_le
assert_no_sorry UnitaryBundleLift.PlanarConnection.norm_rectangleHolonomy_sub_one_le'
-- s882: the square, with constants from the connection alone.
assert_no_sorry UnitaryBundleLift.PlanarConnection.norm_edge_integral_le
assert_no_sorry UnitaryBundleLift.PlanarConnection.norm_squareHolonomy_sub_one_le
-- s883: is the bound informative?
assert_no_sorry UnitaryBundleLift.squareBound_zero
assert_no_sorry UnitaryBundleLift.continuous_squareBound
assert_no_sorry UnitaryBundleLift.tendsto_squareBound_zero
-- s884: the rate -- prodErr preserves second order.
assert_no_sorry UnitaryBundleLift.prodErr_le_of_le
-- s885: the rate, instantiated.
assert_no_sorry UnitaryBundleLift.prodErr_le_of_le'
assert_no_sorry UnitaryBundleLift.prodErr_nonneg
assert_no_sorry UnitaryBundleLift.squareBound_le
-- s886: where the estimate does not reach.
assert_no_sorry UnitaryBundleLift.PlanarConnection.constPlanar_lipschitz_zero
assert_no_sorry UnitaryBundleLift.PlanarConnection.constPlanar_firstOrderTerm_via_lipschitz
assert_no_sorry UnitaryBundleLift.quatSquare_side_gt_one
assert_no_sorry UnitaryBundleLift.quatSquare_exact_but_out_of_range
assert_no_sorry UnitaryBundleLift.PlanarConnection.squareHolonomy_bound_eq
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
-- s864: the rest clause is free -- the equivalence and its concrete separation.
assert_pure_kernel IsTransport
assert_pure_kernel isTransport_endpoint
assert_pure_kernel isTransport_of_isRestTransport
assert_pure_kernel isRestTransport_of_isTransport
assert_pure_kernel isRestTransport_iff_isTransport
assert_pure_kernel mem_restTransportSubgroup_iff_isTransport
assert_pure_kernel transport_mem_restTransportSubgroup
assert_pure_kernel constI_not_restsAtEnds
assert_pure_kernel isTransport_exp_neg_I
assert_pure_kernel exp_neg_I_ne_one
assert_pure_kernel restIsFree_separation
assert_pure_kernel isTransport_exp
assert_pure_kernel exp_mem_restTransportSubgroup
assert_pure_kernel exp_neg_I_agrees
assert_pure_kernel isTransport_exp_neg_I_via_general
-- s864: the sandwich (exp image below, path component above) and the C determination.
assert_pure_kernel transport_joinedIn_unitary
assert_pure_kernel restTransportSubgroup_le_pathComponent
assert_pure_kernel isTransport_of_mem_unitary_complex
assert_pure_kernel restTransportSubgroup_complex_eq_top
assert_pure_kernel restTransportSubgroup_complex_ne_bot
-- s864: the generated-subgroup lower bound, and the duration normalisation.
assert_pure_kernel expSkewSet
assert_pure_kernel closure_expSkew_le_restTransportSubgroup
assert_pure_kernel IsTransportOn
assert_pure_kernel isTransport_iff_exists_isTransportOn
assert_pure_kernel isTransportOn_rescale
assert_pure_kernel isTransport_iff_isTransportOn_one
assert_pure_kernel mem_restTransportSubgroup_iff_isTransportOn_one
-- s865: the rectangle holonomy and the non-flat quaternion witness.
assert_pure_kernel isTransport_mul
assert_pure_kernel isTransport_one
assert_pure_kernel isTransport_star
assert_pure_kernel star_smul_eq_neg
assert_pure_kernel exp_mul_exp_neg
assert_pure_kernel rectHolonomy
assert_pure_kernel rectHolonomy_isTransport
assert_pure_kernel rectHolonomy_eq_one_of_commute
assert_pure_kernel rectHolonomy_eq_one_of_curvature_zero
assert_pure_kernel quatI
assert_pure_kernel quatJ
assert_pure_kernel star_quatI
assert_pure_kernel star_quatJ
assert_pure_kernel quatI_not_commute_quatJ
assert_pure_kernel quat_curvature_ne_zero
assert_pure_kernel norm_quatI
assert_pure_kernel norm_quatJ
assert_pure_kernel exp_quarter_turn
assert_pure_kernel exp_neg_quarter_turn
assert_pure_kernel rectHolonomy_quatI_quatJ
assert_pure_kernel rectHolonomy_quatI_quatJ_ne_one
assert_pure_kernel quat_nonflat_separation
-- s866: the axis-angle determination of the SU(2) transport group.
assert_pure_kernel exp_axis_angle
assert_pure_kernel normSq_split
assert_pure_kernel isTransport_of_mem_unitary_quaternion
assert_pure_kernel restTransportSubgroup_quaternion_eq_top
assert_pure_kernel quatI_mem_unitary
assert_pure_kernel quatJ_mem_unitary
assert_pure_kernel restTransportSubgroup_quaternion_noncommutative
-- s867: existence + uniqueness of the transport, and rectHolonomy derived.
assert_pure_kernel exists_transport_of_coefficient
assert_pure_kernel transport_unique
assert_pure_kernel transport_const_eq_exp
assert_pure_kernel star_exp_of_skew
assert_pure_kernel rectHolonomy_eq_edge_composite
-- s868: the two-parameter connection and its rectangle holonomy.
assert_pure_kernel PlanarConnection
assert_pure_kernel PlanarConnection.bottom
assert_pure_kernel PlanarConnection.right
assert_pure_kernel PlanarConnection.top
assert_pure_kernel PlanarConnection.left
assert_pure_kernel PlanarConnection.bottom_admissible
assert_pure_kernel PlanarConnection.right_admissible
assert_pure_kernel PlanarConnection.top_admissible
assert_pure_kernel PlanarConnection.left_admissible
assert_pure_kernel PlanarConnection.exists_rectangleHolonomy
assert_pure_kernel PlanarConnection.rectangleHolonomy_well_defined
assert_pure_kernel PlanarConnection.constPlanar
assert_pure_kernel PlanarConnection.constPlanar_rectangleHolonomy
-- s869: the degenerate-rectangle boundary cases.
assert_pure_kernel transport_zero_eq_one
assert_pure_kernel isTransport_mem_unitary
assert_pure_kernel PlanarConnection.edge_lift_mem_unitary
assert_pure_kernel PlanarConnection.rectangleHolonomy_width_zero
assert_pure_kernel PlanarConnection.rectangleHolonomy_height_zero
assert_pure_kernel PlanarConnection.rectangleHolonomy_second_component_zero
-- s870: reversal, and the group the rectangles generate.
assert_pure_kernel PlanarConnection.rectangleHolonomy_reverse
assert_pure_kernel PlanarConnection.rectangleHolonomy_mul_reverse
assert_pure_kernel holonomySet
assert_pure_kernel closure_holonomySet_le
-- s871: the holonomy group is not trivial.
assert_pure_kernel hasDerivWithinAt_exp_neg_smul
assert_pure_kernel rectHolonomy_mem_holonomySet
assert_pure_kernel quaternion_holonomySet_ne_one
-- s872: the first-order transport bound.
assert_pure_kernel norm_transport_sub_one_le
assert_pure_kernel norm_transport_sub_one_le'
assert_pure_kernel norm_mul_sub_one_le
assert_pure_kernel transport_zero_window
-- s873: Gronwall at the algebra grade.
assert_pure_kernel norm_transport_le_exp
assert_pure_kernel norm_transport_sub_one_le_of_coefficient
-- s874: the four-factor perimeter bound.
assert_pure_kernel norm_mul4_sub_one_le
-- s875: the integral form of the transport equation.
assert_pure_kernel transport_integral_form
-- s876: the first Dyson step (second-order remainder, one parameter).
assert_pure_kernel norm_transport_sub_first_order_le
-- s877: the four-edge cancellation.
assert_pure_kernel PlanarConnection.firstOrderTerm
assert_pure_kernel PlanarConnection.norm_firstOrderTerm_le
assert_pure_kernel PlanarConnection.constPlanar_firstOrderTerm
-- s878: the return edges.
assert_pure_kernel star_intervalIntegral
assert_pure_kernel norm_star_transport_sub_first_order_le
-- s879: the assembly primitive (products carry first-order terms).
assert_pure_kernel norm_mul_sub_one_sub_add_le
-- s880: the four-fold assembly.
assert_pure_kernel prodErr
assert_pure_kernel norm_mul_sub_one_sub_add_le'
assert_pure_kernel norm_mul4_sub_one_sub_add_le
-- s881: the O(eps^2) expansion.
assert_pure_kernel PlanarConnection.bottom_intervalIntegrable
assert_pure_kernel PlanarConnection.top_intervalIntegrable
assert_pure_kernel PlanarConnection.right_intervalIntegrable
assert_pure_kernel PlanarConnection.left_intervalIntegrable
assert_pure_kernel PlanarConnection.edge_firstOrder_sum
assert_pure_kernel PlanarConnection.norm_rectangleHolonomy_sub_firstOrder_le
assert_pure_kernel PlanarConnection.norm_rectangleHolonomy_sub_one_le'
-- s882: the square, with constants from the connection alone.
assert_pure_kernel PlanarConnection.norm_edge_integral_le
assert_pure_kernel PlanarConnection.norm_squareHolonomy_sub_one_le
-- s883: is the bound informative?
assert_pure_kernel squareBound
assert_pure_kernel squareBound_zero
assert_pure_kernel continuous_squareBound
assert_pure_kernel tendsto_squareBound_zero
-- s884: the rate -- prodErr preserves second order.
assert_pure_kernel prodErr_le_of_le
-- s885: the rate, instantiated.
assert_pure_kernel prodErr_le_of_le'
assert_pure_kernel prodErr_nonneg
assert_pure_kernel squareBound_le
-- s886: where the estimate does not reach.
assert_pure_kernel PlanarConnection.constPlanar_lipschitz_zero
assert_pure_kernel PlanarConnection.constPlanar_firstOrderTerm_via_lipschitz
assert_pure_kernel quatSquare_side_gt_one
assert_pure_kernel quatSquare_exact_but_out_of_range
assert_pure_kernel PlanarConnection.squareHolonomy_bound_eq
end PhysProof.UnitaryBundleLift
-- ============================================================
