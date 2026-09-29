/- @dashboard
id: spectral_measure
label: Spectral Measures
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectrum
desc: Projection-valued measures for self-adjoint operators; the mathematical foundation for quantum measurement
relevance: The spectral measure E of the Hamiltonian H defines quantum measurement: E(S) projects onto states with energy in S. The mass gap condition E((0,Δ)) = 0 is stated directly in terms of spectral measures. Without PVMs, the mass gap has no precise definition.
diffRationale: Mathlib has no projection-valued measure infrastructure. Requires: σ-additive multiplicative orthogonal-projection-valued set functions, integration with respect to PVMs, and the link to unbounded operators via ⟨Tx,y⟩ = ∫λ d⟨E(λ)x,y⟩. Roughly 500-1000 lines of new infrastructure. integralBounded and integralUnbounded are now structurally defined (via Riesz representation and domain/map decomposition). 2 sorrys remaining: stepApprox_convergence (THE bottleneck: needs L^2 integration w.r.t. scalar PVM measures for general bounded f; continuous case is sorry-free via cauchySeq_stepApprox), integralBounded_indicatorBdd_tendsto (blocked by stepApprox_convergence). norm_sq_stepApprox_diff_le FIXED (session 153: false squared bound replaced with correct triangle inequality decomposition norm_stepApprox_diff_le). integralDomain_dense proved (session 149), cauchySeq_truncIntegrals proved (session 150).
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-04
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Spectral theory (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theory | wiki
  - Mathlib: MeasureTheory.Measure.MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
  - Mathlib: InnerProductSpace.Basic | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - nLab: spectral theorem | https://ncatlab.org/nlab/show/spectral+theorem | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Colbrook-Horning-Townsend 2020: Computing spectral measures of self-adjoint operators | https://arxiv.org/abs/2006.01766 | paper
  - Berezansky-Kondratiev 2025: The projection spectral theorem and quasi-free states | https://arxiv.org/abs/2508.19147 | paper
---
# Projection-Valued Measures and Spectral Measures

This file defines projection-valued measures (PVMs) on a Hilbert space
and the spectral measure associated to a self-adjoint operator.

A projection-valued measure is a map from Borel subsets of ℝ to
orthogonal projections on a Hilbert space satisfying σ-additivity
and the normalization E(ℝ) = I.
-/

/- NARRATIVE
Projection-valued measures are the mathematical language of quantum measurement.
The spectral measure E of a self-adjoint operator T assigns to each Borel set
S an orthogonal projection E(S) representing the observable "is the measurement
outcome in S?" The mass gap condition E((0, Delta)) = 0 states that no energy
eigenvalues exist between zero and Delta -- the defining property of the Yang-Mills
mass gap. This file builds PVMs from scratch (Mathlib has no PVM infrastructure),
defining sigma-additivity, multiplicativity E(A)E(B) = E(A intersect B), and
completeness E(R) = I. The scalar measure mu_y(S) = <y, E(S)y> connects PVMs
to ordinary measures, enabling integration theory via PVMIntegration.lean.
-/

/- PLAIN
Imagine measuring a quantity that can take any value on an endless ruler — and wanting to build new gauges out of it (its square, its energy) even when the readings run off to infinity. This file shows how to do that by **slicing the infinite ruler into tidy unit-length bins**, reading the gauge at each bin's edge to build a **staircase approximation**, and proving that as the bins shrink and the ruler lengthens that patchwork staircase settles down onto one exact, well-defined instrument (the smooth curve it was tracing all along).
confidence: 77
breaks: the staircase-onto-curve image shows number-line refinement but hides that each reading is an orthogonal projection on a Hilbert space and that convergence is controlled by a Pythagorean norm identity, not pointwise function approximation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="60" x2="74" y2="60" stroke="var(--text2)"/>
  <polyline points="11,56 6,60 11,64" stroke="var(--amber)"/>
  <polyline points="69,56 74,60 69,64" stroke="var(--amber)"/>
  <line x1="20" y1="56" x2="20" y2="64" stroke="var(--text2)"/>
  <line x1="36" y1="56" x2="36" y2="64" stroke="var(--text2)"/>
  <line x1="52" y1="56" x2="52" y2="64" stroke="var(--text2)"/>
  <polyline points="8,48 20,48 20,41 36,41 36,35 52,35 52,38 68,38" stroke="var(--amber)"/>
  <path d="M 8 48 Q 38 25 68 42" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="20" cy="41" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="36" cy="35" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="52" cy="36" r="2.4" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon Vol. I, Thm VII.2 (Borel functional calculus)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: Reed & Simon Vol. I, Thm VII.2
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Reed & Simon Vol. I, Thm VII.2 (spectral integral convergence)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: Standard Riemann sum refinement, one-step version
  url: https://doi.org/10.1142/s0219691322500606
  doi: 10.1142/s0219691322500606
  cited_by: 3

PAPER: Standard partition refinement for Riemann-Stieltjes integrals
  url: https://doi.org/10.14711/thesis-b781816
  doi: 10.14711/thesis-b781816

PAPER: Reed & Simon Vol. I, Sec. VII.2
  url: https://doi.org/10.6028/nbs.ir.84-3000
  doi: 10.6028/nbs.ir.84-3000

PAPER: Reed & Simon Vol. I, Thm VIII.5
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: Reed & Simon Vol. I, Thm VIII.4, proof of domain density
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: Standard Hilbert space Pythagoras
  url: https://doi.org/10.1016/0016-0032(71)90075-5
  doi: 10.1016/0016-0032(71)90075-5

PAPER: Reed & Simon Vol. I, proof of Thm VIII.4
  url: https://doi.org/10.1007/978-3-540-36392-7_8
  doi: 10.1007/978-3-540-36392-7_8

PAPER: [Reed & Simon, Methods of Modern Mathematical Physics Vol. I: Functional Analysis](https://scholar.google.com/scholar?q=Reed%20%26%20Simon%2C%20Methods%20of%20Modern%20Mathematical%20Physics%20Vol.%20I%3A%20Functional%20Analysis)
  url: https://scholar.google.com/scholar?q=Reed%20%26%20Simon%2C%20Methods%20of%20Modern%20Mathematical%20Physics%20Vol.%20I%3A%20Functional%20Analysis
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.MeasureTheory.Measure.Complex
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Integral.Bochner.ContinuousLinearMap
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Function.SimpleFuncDense
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.MeasureTheory.Measure.Typeclasses.Finite
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Rayleigh
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

structure OrthogonalProjection (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  toClm : H →L[ℂ] H
  idempotent : toClm.comp toClm = toClm
  self_adjoint : ∀ (x y : H), @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace OrthogonalProjection

def zero : OrthogonalProjection H where
  toClm := 0
  idempotent := by simp [ContinuousLinearMap.comp_zero]
  self_adjoint := by simp [inner_zero_left, inner_zero_right]

def id : OrthogonalProjection H where
  toClm := ContinuousLinearMap.id ℂ H
  idempotent := by ext x; simp
  self_adjoint := by intro x y; simp

def le (E F : OrthogonalProjection H) : Prop :=
  E.toClm.comp F.toClm = E.toClm

lemma apply_apply (P : OrthogonalProjection H) (x : H) :
    P.toClm (P.toClm x) = P.toClm x := by
  have h := P.idempotent
  have : (P.toClm.comp P.toClm) x = P.toClm x := by rw [h]
  rwa [ContinuousLinearMap.comp_apply] at this

theorem norm_apply_le (P : OrthogonalProjection H) (x : H) :
    ‖P.toClm x‖ ≤ ‖x‖ := by
  by_cases hPx : P.toClm x = 0
  · simp [hPx]
  · have hpos : (0 : ℝ) < ‖P.toClm x‖ := norm_pos_iff.mpr hPx
    have key : ‖P.toClm x‖ * ‖P.toClm x‖ ≤ ‖x‖ * ‖P.toClm x‖ :=
      calc ‖P.toClm x‖ * ‖P.toClm x‖
          = RCLike.re (@inner ℂ H _ (P.toClm x) (P.toClm x)) := by
            rw [inner_self_eq_norm_mul_norm]
        _ = RCLike.re (@inner ℂ H _ x (P.toClm (P.toClm x))) := by
            rw [P.self_adjoint]
        _ = RCLike.re (@inner ℂ H _ x (P.toClm x)) := by
            rw [P.apply_apply]
        _ ≤ ‖@inner ℂ H _ x (P.toClm x)‖ := RCLike.re_le_norm _
        _ ≤ ‖x‖ * ‖P.toClm x‖ := norm_inner_le_norm x (P.toClm x)
    exact le_of_mul_le_mul_of_pos_right key hpos

theorem opNorm_le_one (P : OrthogonalProjection H) :
    ‖P.toClm‖ ≤ 1 :=
  ContinuousLinearMap.opNorm_le_bound _ zero_le_one (fun x => by
    simp only [one_mul]; exact P.norm_apply_le x)

end OrthogonalProjection

structure ProjectionValuedMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : Set ℝ → OrthogonalProjection H
  proj_empty : proj ∅ = OrthogonalProjection.zero
  proj_univ : proj univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set ℝ), (proj (S ∩ T)).toClm =
    (proj S).toClm.comp (proj T).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

def scalarMeasure (E : ProjectionValuedMeasure H) (x y : H) : Set ℝ → ℂ :=
  fun S => @inner ℂ H _ x ((E.proj S).toClm y)

theorem inner_proj_disjoint (E : ProjectionValuedMeasure H)
    (S T : Set ℝ) (hST : Disjoint S T) (x y : H) :
    @inner ℂ H _ ((E.proj S).toClm x) ((E.proj T).toClm y) = 0 := by
  have hinter : S ∩ T = ∅ := Set.disjoint_iff_inter_eq_empty.mp hST
  calc @inner ℂ H _ ((E.proj S).toClm x) ((E.proj T).toClm y)
      = @inner ℂ H _ x ((E.proj S).toClm ((E.proj T).toClm y)) := by
        rw [(E.proj S).self_adjoint]
    _ = @inner ℂ H _ x ((E.proj (S ∩ T)).toClm y) := by
        rw [E.proj_inter]; rfl
    _ = @inner ℂ H _ x ((E.proj ∅).toClm y) := by
        rw [hinter]
    _ = @inner ℂ H _ x (0 : H) := by
        rw [E.proj_empty]; simp [OrthogonalProjection.zero]
    _ = 0 := inner_zero_right x

omit [CompleteSpace H] in
theorem norm_sq_sum_orthogonal
    {ι : Type*} (s : Finset ι) (v : ι → H)
    (hortho : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → @inner ℂ H _ (v i) (v j) = 0) :
    ‖Finset.sum s v‖ * ‖Finset.sum s v‖ = Finset.sum s (fun i => ‖v i‖ * ‖v i‖) := by
  classical
  induction s using Finset.cons_induction_on with
  | empty => simp
  | cons a s' hna ih =>
    rw [Finset.sum_cons, Finset.sum_cons]
    have : @inner ℂ H _ (v a) (Finset.sum s' v) = 0 := by
      rw [inner_sum]; apply Finset.sum_eq_zero
      intro j hj; exact hortho a (Finset.mem_cons_self a s') j (Finset.mem_cons_of_mem hj)
        (fun h => hna (h ▸ hj))
    rw [norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ this]; congr 1
    exact ih (fun i hi j hj hij => hortho i (Finset.mem_cons_of_mem hi)
      j (Finset.mem_cons_of_mem hj) hij)

/-! ### The mass a PVM puts on an ARBITRARY set (session 805)

`ProjectionValuedMeasure.proj` has type `Set ℝ → OrthogonalProjection H`, and
`proj_iUnion_disjoint` quantifies over **arbitrary** countable disjoint
families. Nothing in the structure asks for measurability anywhere. The three
results below say plainly what that commits the project to: every PVM and every
vector induce a **total, finite, σ-additive measure on the full power set of
`ℝ`**.

**Why this is worth stating, rather than left as a remark.** That object is
exactly the one Ulam's 1930 theorem constrains. A σ-additive measure on
`𝒫(ℝ)` that is not purely atomic makes the continuum a real-valued measurable
cardinal — equivalently, it extends Lebesgue measure to every subset of `ℝ`,
which is consistent only relative to a measurable cardinal and is refuted
outright under CH. So the all-sets grade is not a stylistic choice about how
much generality to write down; it decides the *set-theoretic strength* of every
statement quantified over `ProjectionValuedMeasure`.

Two axioms in this project are graded by that argument, in opposite directions:

* `spectralPVM_exists_axiom` (`PVMBridge.lean`) asserts such a PVM **exists**
  for an operator with continuous spectrum, which is unprovable in ZFC.
* `proj_inner_diag_of_measurable_agreement` (`SpectralTheorem.lean`) asserted
  agreement on measurable sets forces agreement everywhere, which is *true*
  under CH and fails under a real-valued measurable cardinal. **DELETED s839**
  with the rest of the warrant-empty legacy uniqueness chain
  (`prop-2026-08-13-001`); the grading is kept here as the record of why an
  axiom of that shape is not innocent.

Both gradings were prose until now, in the docstrings of the axioms they grade
and in `META/citation-audit-verification-s803.md`. The point of putting the
underlying object in the kernel is that the prose can now be checked against a
theorem instead of against itself — the failure mode this repository has spent
five sessions cataloguing.

**Scope, stated because it is easy to overread.** These are theorems about the
structure as defined; they are *not* a refutation of anything, and they do not
show any particular PVM is atomic. The set-theoretic step (Ulam) is not
formalized here and Mathlib does not carry it. What is formalized is the
hypothesis that step consumes. -/

/-- The mass `E` assigns to an arbitrary `S ⊆ ℝ` at the vector `x`, as a real.

    Equal to `⟪x, E(S) x⟫` by self-adjointness and idempotence, but stated as a
    norm-square so it is manifestly real and nonnegative. -/
noncomputable def diagMass (E : ProjectionValuedMeasure H) (x : H) (S : Set ℝ) : ℝ :=
  ‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖

lemma diagMass_nonneg (E : ProjectionValuedMeasure H) (x : H) (S : Set ℝ) :
    0 ≤ diagMass E x S := mul_nonneg (norm_nonneg _) (norm_nonneg _)

lemma diagMass_empty (E : ProjectionValuedMeasure H) (x : H) :
    diagMass E x ∅ = 0 := by
  unfold diagMass
  rw [E.proj_empty]
  simp [OrthogonalProjection.zero]

/-- Total mass is `‖x‖²`, so the measure is finite — the hypothesis Ulam's
    theorem needs, and the reason the all-sets grade is not harmless. -/
lemma diagMass_univ (E : ProjectionValuedMeasure H) (x : H) :
    diagMass E x Set.univ = ‖x‖ * ‖x‖ := by
  unfold diagMass
  rw [E.proj_univ]
  rfl

/-- **σ-additivity over the full power set of `ℝ`.**

    For *any* pairwise-disjoint family of *arbitrary* subsets — no
    measurability hypothesis anywhere — the partial sums of the masses converge
    to the mass of the union.

    The proof is orthogonality plus continuity of the norm: the vectors
    `E(fᵢ) x` are pairwise orthogonal (`inner_proj_disjoint`), so partial sums
    of their squared norms are the squared norm of the partial sum
    (`norm_sq_sum_orthogonal`), and `proj_iUnion_disjoint` sends those partial
    sums to `E(⋃ fᵢ) x`. -/
theorem diagMass_tendsto_of_disjoint (E : ProjectionValuedMeasure H) (x : H)
    (f : ℕ → Set ℝ) (hdisj : Pairwise (Disjoint on f)) :
    Filter.Tendsto (fun n => (Finset.range n).sum (fun i => diagMass E x (f i)))
      Filter.atTop (nhds (diagMass E x (⋃ i, f i))) := by
  have hortho : ∀ n : ℕ, (Finset.range n).sum (fun i => diagMass E x (f i))
      = ‖(Finset.range n).sum (fun i => (E.proj (f i)).toClm x)‖
        * ‖(Finset.range n).sum (fun i => (E.proj (f i)).toClm x)‖ := by
    intro n
    refine (norm_sq_sum_orthogonal (Finset.range n)
      (fun i => (E.proj (f i)).toClm x) ?_).symm
    intro i _ j _ hij
    exact E.inner_proj_disjoint (f i) (f j) (hdisj hij) x x
  simp only [hortho]
  have hvec := E.proj_iUnion_disjoint f hdisj x
  exact (hvec.norm.mul hvec.norm)

omit [CompleteSpace H] in
theorem ico_dyadic_disjoint (n : ℕ) (j k : ℤ) (hjk : j ≠ k) :
    Disjoint (Ico ((j : ℝ) / (2^n : ℝ)) ((j + 1 : ℝ) / (2^n : ℝ)))
             (Ico ((k : ℝ) / (2^n : ℝ)) ((k + 1 : ℝ) / (2^n : ℝ))) := by
  rw [Set.Ico_disjoint_Ico]
  have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
  rcases ne_iff_lt_or_gt.mp hjk with hjk | hjk
  · -- j < k, so j + 1 ≤ k
    have hle : (j + 1 : ℤ) ≤ k := hjk
    have : (j + 1 : ℝ) / 2^n ≤ (k : ℝ) / 2^n := by
      apply div_le_div_of_nonneg_right _ h2n.le
      exact_mod_cast hle
    calc min ((j + 1 : ℝ) / 2^n) ((k + 1 : ℝ) / 2^n)
        ≤ (j + 1 : ℝ) / 2^n := min_le_left _ _
      _ ≤ (k : ℝ) / 2^n := this
      _ ≤ max ((j : ℝ) / 2^n) ((k : ℝ) / 2^n) := le_max_right _ _
  · -- k < j, so k + 1 ≤ j
    have hle : (k + 1 : ℤ) ≤ j := hjk
    have : (k + 1 : ℝ) / 2^n ≤ (j : ℝ) / 2^n := by
      apply div_le_div_of_nonneg_right _ h2n.le
      exact_mod_cast hle
    calc min ((j + 1 : ℝ) / 2^n) ((k + 1 : ℝ) / 2^n)
        ≤ (k + 1 : ℝ) / 2^n := min_le_right _ _
      _ ≤ (j : ℝ) / 2^n := this
      _ ≤ max ((j : ℝ) / 2^n) ((k : ℝ) / 2^n) := le_max_left _ _

theorem sum_norm_sq_proj_le (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖)
    ≤ ‖x‖ * ‖x‖ := by
  -- Define the projection vectors
  set S := Finset.range (2 * n * 2^n)
  set v : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * 2^n + k : ℤ)
    (E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))).toClm x
  -- Show pairwise orthogonality of projection vectors
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (v i) (v j) = 0 := by
    intro i _ j _ hij
    apply E.inner_proj_disjoint
    apply ico_dyadic_disjoint n
    omega
  -- Pythagorean theorem: ‖∑ v_k‖² = ∑ ‖v_k‖²
  have hpyth := norm_sq_sum_orthogonal S v hortho
  -- Set w = ∑ v_k
  set w := Finset.sum S v
  -- Each inner product ⟨v_k, v_k⟩ = ⟨x, v_k⟩ (self-adjoint + idempotent)
  have hinner_eq : ∀ k, @inner ℂ H _ (v k) (v k) = @inner ℂ H _ x (v k) := by
    intro k
    simp only [v]
    set ik := (-(n : ℤ) * 2^n + k : ℤ)
    set I := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
    set P := E.proj I
    calc @inner ℂ H _ (P.toClm x) (P.toClm x)
        = @inner ℂ H _ x (P.toClm (P.toClm x)) := by rw [P.self_adjoint]
      _ = @inner ℂ H _ x (P.toClm x) := by rw [P.apply_apply]
  -- ‖w‖² = ∑ ‖v_k‖² = ∑ re⟨v_k, v_k⟩ = ∑ re⟨x, v_k⟩ = re⟨x, w⟩
  have hwnorm_eq : ‖w‖ * ‖w‖ = RCLike.re (@inner ℂ H _ x w) := by
    -- ‖w‖² = ∑ ‖v_k‖²  (Pythagorean theorem)
    rw [hpyth]
    -- ∑ ‖v_k‖ * ‖v_k‖ = ∑ re⟨v_k, v_k⟩ = ∑ re⟨x, v_k⟩
    have : Finset.sum S (fun k => ‖v k‖ * ‖v k‖) =
        Finset.sum S (fun k => RCLike.re (@inner ℂ H _ x (v k))) := by
      congr 1; ext k
      rw [show ‖v k‖ * ‖v k‖ = RCLike.re (@inner ℂ H _ (v k) (v k)) from
        (inner_self_eq_norm_mul_norm (𝕜 := ℂ) (v k)).symm, hinner_eq]
    rw [this]
    -- ∑ re⟨x, v_k⟩ = re(∑ ⟨x, v_k⟩) = re⟨x, ∑ v_k⟩ = re⟨x, w⟩
    rw [← map_sum, inner_sum]
  -- By Cauchy-Schwarz: re⟨x, w⟩ ≤ ‖x‖ * ‖w‖
  have hCS : RCLike.re (@inner ℂ H _ x w) ≤ ‖x‖ * ‖w‖ :=
    le_trans (RCLike.re_le_norm _) (norm_inner_le_norm x w)
  -- Therefore ‖w‖ ≤ ‖x‖
  have hw_le : ‖w‖ ≤ ‖x‖ := by
    by_cases hw : ‖w‖ = 0
    · rw [hw]; exact norm_nonneg x
    · have hwpos : 0 < ‖w‖ := lt_of_le_of_ne (norm_nonneg w) (Ne.symm hw)
      nlinarith
  -- Finally: ∑ ‖v_k‖² = ‖w‖² ≤ ‖x‖²
  calc Finset.sum S (fun k => ‖v k‖ * ‖v k‖)
      = ‖w‖ * ‖w‖ := hpyth.symm
    _ ≤ ‖x‖ * ‖x‖ := mul_le_mul hw_le hw_le (norm_nonneg w) (norm_nonneg x)

def stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  let N := 2^n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    (f val) • (E.proj (Ico val (val + 1/N))).toClm)

/-- **Step approximation of the zero function is the zero CLM**
    (s498, ST-A6 enabling helper). For `f = fun _ => 0`, every
    summand of `stepApprox` is `0 • E(I_k).toClm = 0`, so the sum
    of zeros is the zero CLM. Closes by `simp [stepApprox]`.

    Enabler for `integralBoundedContinuous_zero` in
    `PVMIntegration.lean` (the failed ST-A6 Artifact 9 attempt in
    session 498 was blocked by the absence of this helper). -/
@[simp]
theorem stepApprox_zero (E : ProjectionValuedMeasure H) (n : ℕ) :
    stepApprox E (fun _ => (0 : ℂ)) n = 0 := by
  simp [stepApprox]

/-- stepApprox only depends on f at the sample points val_k ∈ [-n, n).
If f and g agree at all sample points, then stepApprox E f n = stepApprox E g n. -/
theorem stepApprox_congr (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (n : ℕ)
    (h : ∀ k ∈ Finset.range (2 * n * 2^n),
      f ((↑(-(n : ℤ) * (2 : ℤ)^n + ↑k) : ℝ) / (2 : ℝ)^n) =
      g ((↑(-(n : ℤ) * (2 : ℤ)^n + ↑k) : ℝ) / (2 : ℝ)^n)) :
    stepApprox E f n = stepApprox E g n := by
  simp only [stepApprox]
  apply Finset.sum_congr rfl
  intro k hk
  have hfg := h k hk
  congr 1
  convert hfg using 2 <;> push_cast <;> ring

/-- Step approximation is additive in the function argument:
    stepApprox E (f + g) n = stepApprox E f n + stepApprox E g n.
    Proof: (f+g)(val_k) • P_k = f(val_k) • P_k + g(val_k) • P_k by add_smul,
    then distribute the sum by Finset.sum_add_distrib. -/
theorem stepApprox_add (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (n : ℕ) :
    stepApprox E (f + g) n = stepApprox E f n + stepApprox E g n := by
  simp only [stepApprox, Pi.add_apply, add_smul, ← Finset.sum_add_distrib]

/-- Step approximation is homogeneous in the function argument:
    stepApprox E (c • f) n = c • stepApprox E f n. -/
theorem stepApprox_smul (E : ProjectionValuedMeasure H)
    (c : ℂ) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E (c • f) n = c • stepApprox E f n := by
  simp only [stepApprox, Pi.smul_apply, smul_eq_mul, mul_smul,
    Finset.smul_sum]

/-- Step approximation of negation: stepApprox E (-f) n = -stepApprox E f n. -/
theorem stepApprox_neg (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E (-f) n = -stepApprox E f n := by
  simp only [stepApprox, Pi.neg_apply, neg_smul, Finset.sum_neg_distrib]

/-- Step approximation of subtraction:
    stepApprox E (f - g) n = stepApprox E f n - stepApprox E g n. -/
theorem stepApprox_sub' (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (n : ℕ) :
    stepApprox E (f - g) n = stepApprox E f n - stepApprox E g n := by
  simp only [sub_eq_add_neg, stepApprox_add, stepApprox_neg]

-- Helper: the interval val + 1/2^n = (ik+1)/2^n
theorem ico_interval_eq (n : ℕ) (ik : ℤ) :
    Ico ((ik : ℝ) / (2 : ℝ)^n) ((ik : ℝ) / (2 : ℝ)^n + 1 / (2 : ℝ)^n)
    = Ico ((ik : ℝ) / (2 : ℝ)^n) ((ik + 1 : ℝ) / (2 : ℝ)^n) := by
  congr 1
  field_simp

theorem norm_stepApprox_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n : ℕ) (x : H) :
    ‖(stepApprox E f n) x‖ ≤ C * ‖x‖ := by
  -- Unfold stepApprox
  have happly : (stepApprox E f n) x = Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      f val • (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm x) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * n * 2^n)
  -- Define the projection vectors (unscaled)
  set pv : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^n
    (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm x
  -- Define the scaled vectors
  set w : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^n
    f val • pv k
  -- The pv_k are pairwise orthogonal (projections onto disjoint intervals)
  have hortho_pv : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    rw [ico_interval_eq, ico_interval_eq]
    apply E.inner_proj_disjoint
    apply ico_dyadic_disjoint n
    omega
  -- Therefore w_k are also orthogonal
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    simp only [w, inner_smul_left, inner_smul_right]
    rw [hortho_pv i hi j hj hij]; ring
  -- Pythagorean: ‖∑ w_k‖² = ∑ ‖w_k‖²
  have hpyth := norm_sq_sum_orthogonal S w hortho
  -- Reduce to squared norm bound
  suffices hsq : ‖Finset.sum S w‖ * ‖Finset.sum S w‖ ≤
      C * C * (‖x‖ * ‖x‖) by
    have h1 := norm_nonneg (Finset.sum S w)
    have h2 := mul_nonneg hC (norm_nonneg x)
    -- From a² ≤ b² with a ≥ 0, b ≥ 0, derive a ≤ b
    by_contra h
    push_neg at h
    have : C * ‖x‖ < ‖Finset.sum S w‖ := h
    have : C * C * (‖x‖ * ‖x‖) < ‖Finset.sum S w‖ * ‖Finset.sum S w‖ := by nlinarith
    linarith
  rw [hpyth]
  -- ∑ ‖w_k‖² ≤ C² * ∑ ‖pv_k‖² ≤ C² * ‖x‖²
  -- Step 1: ‖w_k‖ = ‖f_k‖ * ‖pv_k‖, so ‖w_k‖² ≤ C² * ‖pv_k‖²
  have hbound : ∀ k, ‖w k‖ * ‖w k‖ ≤
      C * C * (‖pv k‖ * ‖pv k‖) := by
    intro k
    simp only [w, norm_smul]
    set a := ‖f ((↑(-(↑n : ℤ) * (2 : ℤ) ^ n + ↑k) : ℝ) / (2 : ℝ) ^ n)‖
    set b := ‖pv k‖
    have ha : a ≤ C := hf _
    have hab : 0 ≤ a := norm_nonneg _
    have hb : 0 ≤ b := norm_nonneg _
    -- Need: a * b * (a * b) ≤ C * C * (b * b)
    -- = (a * a) * (b * b) ≤ (C * C) * (b * b)
    have : a * b * (a * b) = a * a * (b * b) := by ring
    rw [this]
    exact mul_le_mul (mul_le_mul ha ha hab hC) le_rfl (mul_self_nonneg _) (mul_self_nonneg _)
  -- Step 2: ∑ ‖w_k‖² ≤ C² * ∑ ‖pv_k‖²
  have hsum : Finset.sum S (fun i => ‖w i‖ * ‖w i‖) ≤
      C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
    calc Finset.sum S (fun i => ‖w i‖ * ‖w i‖)
        ≤ Finset.sum S (fun i => C * C * (‖pv i‖ * ‖pv i‖)) :=
          Finset.sum_le_sum (fun k _ => hbound k)
      _ = C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
          rw [← Finset.mul_sum]
  -- Step 3: ∑ ‖pv_k‖² ≤ ‖x‖² (Bessel inequality)
  -- Need to connect pv to the projection format in sum_norm_sq_proj_le
  have hbessel : Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) ≤ ‖x‖ * ‖x‖ := by
    have := sum_norm_sq_proj_le E n x
    convert this using 1
    congr 1; ext k; simp only [pv]
    rw [ico_interval_eq]
  linarith [mul_le_mul_of_nonneg_left hbessel (mul_self_nonneg (a := C))]

/-- For a PVM and disjoint sets, E(S) composed with E(S ∪ T) = E(S) when S and T are disjoint.
This follows from proj_inter and S ∩ (S ∪ T) = S. -/
theorem proj_subset (E : ProjectionValuedMeasure H) (S T : Set ℝ) (h : S ⊆ T) :
    (E.proj S).toClm.comp (E.proj T).toClm = (E.proj S).toClm := by
  have := E.proj_inter S T
  rw [Set.inter_eq_left.mpr h] at this
  exact this.symm

/-- **Spectral projections of a PVM pairwise commute.** For any two measurable
sets `S T : Set ℝ`, the spectral projections `E(S)` and `E(T)` commute as
continuous linear maps. This is the multiplicativity field `proj_inter`
combined with the symmetry of set intersection (`S ∩ T = T ∩ S`).

The `PVMBridge` construction relies on this fact in prose ("the E-projections,
which pairwise commute by `proj_inter`") but it was never stated as a lemma;
this fills that documented gap. It is the standard "the spectral projections
of one self-adjoint operator commute" fact (Reed & Simon Vol. I, §VII). -/
theorem proj_commute (E : ProjectionValuedMeasure H) (S T : Set ℝ) :
    (E.proj S).toClm.comp (E.proj T).toClm =
      (E.proj T).toClm.comp (E.proj S).toClm := by
  rw [← E.proj_inter S T, ← E.proj_inter T S, Set.inter_comm]

/-- **PVM monotonicity for zero projections.** If `S ⊆ T` and `E.proj T = 0`,
    then `E.proj S = 0`. Direct consequence of `proj_subset`: from
    `(proj S).toClm ∘ (proj T).toClm = (proj S).toClm`, substituting
    `(proj T).toClm = 0` forces `(proj S).toClm = 0`, hence
    `proj S = OrthogonalProjection.zero` by structure extensionality.

    This is the key monotonicity property for spectral-measure arguments
    (e.g., retiring `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited`
    in `ItFromBitBridge.lean`). -/
theorem proj_subset_zero (E : ProjectionValuedMeasure H) (S T : Set ℝ)
    (h : S ⊆ T) (hzero : E.proj T = OrthogonalProjection.zero) :
    E.proj S = OrthogonalProjection.zero := by
  have hcomp : (E.proj S).toClm.comp (E.proj T).toClm = (E.proj S).toClm :=
    E.proj_subset S T h
  -- After substituting hzero: (proj S).toClm ∘ 0 = (proj S).toClm, hence (proj S).toClm = 0.
  rw [hzero] at hcomp
  simp only [OrthogonalProjection.zero, ContinuousLinearMap.comp_zero] at hcomp
  -- hcomp : 0 = (E.proj S).toClm
  have hclm_zero : (E.proj S).toClm = 0 := hcomp.symm
  -- Use the same pattern as `OrthogonalProjection.ext_of_diag_inner`:
  -- destructure both sides and reduce to clm-equality via mk.injEq.
  cases h_eq : E.proj S
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm_zero
  exact hclm_zero

/-- For S ⊆ T, ‖E(S)x‖² ≤ ‖E(T)x‖². This is because E(S) = E(S)E(T),
so ‖E(S)x‖ = ‖E(S)(E(T)x)‖ ≤ ‖E(T)x‖ by projection contractivity. -/
theorem norm_proj_mono (E : ProjectionValuedMeasure H) (S T : Set ℝ)
    (h : S ⊆ T) (x : H) :
    ‖(E.proj S).toClm x‖ ≤ ‖(E.proj T).toClm x‖ := by
  have hcomp := E.proj_subset S T h
  have : (E.proj S).toClm x = (E.proj S).toClm ((E.proj T).toClm x) := by
    rw [← ContinuousLinearMap.comp_apply, hcomp]
  rw [this]
  exact (E.proj S).norm_apply_le _

/-- Projection onto [-n, n) is dominated by projection onto [-m, m) when n ≤ m. -/
theorem norm_proj_Ico_mono (E : ProjectionValuedMeasure H) (n m : ℕ) (hnm : n ≤ m) (x : H) :
    ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ ≤ ‖(E.proj (Ico (-(m : ℝ)) m)).toClm x‖ := by
  apply E.norm_proj_mono
  apply Ico_subset_Ico
  · exact neg_le_neg (Nat.cast_le.mpr hnm)
  · exact Nat.cast_le.mpr hnm

/-- For a PVM, the sequence ‖E([-n,n))x‖² is monotone non-decreasing. -/
theorem norm_sq_proj_Ico_mono (E : ProjectionValuedMeasure H) (n m : ℕ)
    (hnm : n ≤ m) (x : H) :
    ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖^2 ≤
    ‖(E.proj (Ico (-(m : ℝ)) m)).toClm x‖^2 := by
  exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mpr (norm_proj_Ico_mono E n m hnm x)

/-- For a finite PVM partition of disjoint sets that eventually become empty,
the partial sums stabilize to the projection on the union.
This is the finite case of proj_iUnion_disjoint. -/
theorem proj_finite_sum (E : ProjectionValuedMeasure H) (N : ℕ) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x) =
    (E.proj (⋃ i, f i)).toClm x := by
  -- The sigma-additivity gives convergence to the union projection
  have htend := E.proj_iUnion_disjoint f hf_disj x
  -- For n ≥ N, the partial sum = the partial sum at N (tail terms are E(∅) = 0)
  have hstab : ∀ n, N ≤ n →
      Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x) =
      Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x) := by
    intro n hn
    rw [← Finset.sum_range_add_sum_Ico (h := hn)]
    suffices Finset.sum (Finset.Ico N n) (fun i => (E.proj (f i)).toClm x) = 0 by
      rw [this, add_zero]
    apply Finset.sum_eq_zero
    intro k hk
    rw [Finset.mem_Ico] at hk
    rw [hf_tail k hk.1, E.proj_empty]
    simp [OrthogonalProjection.zero]
  -- A sequence that stabilizes to a value must converge to that value
  set target := Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x)
  have hconv : Filter.Tendsto (fun n => Finset.sum (Finset.range n)
      (fun i => (E.proj (f i)).toClm x)) Filter.atTop (nhds target) :=
    tendsto_atTop_of_eventually_const hstab
  -- Both limits must be equal (PVM gives one limit, stabilization gives another)
  exact tendsto_nhds_unique hconv htend

/-- **Binary additivity of a PVM on disjoint sets.** For disjoint `S T`,
`E(S ∪ T) = E(S) + E(T)` pointwise. This is the 2-set case of
`proj_iUnion_disjoint`, obtained from `proj_finite_sum` on the family
`[S, T, ∅, ∅, …]`. It is the everyday workhorse for complement and
inclusion–exclusion arguments (e.g. `E(Sᶜ) = id − E(S)`), turning σ-additivity
into the pairwise-additive form. -/
theorem proj_pair_add (E : ProjectionValuedMeasure H) {S T : Set ℝ}
    (hST : Disjoint S T) (x : H) :
    (E.proj (S ∪ T)).toClm x = (E.proj S).toClm x + (E.proj T).toClm x := by
  classical
  set f : ℕ → Set ℝ := fun k => if k = 0 then S else if k = 1 then T else ∅ with hf
  have hf0 : f 0 = S := by simp [hf]
  have hf1 : f 1 = T := by simp [hf]
  have hf_tail : ∀ k, 2 ≤ k → f k = ∅ := by
    intro k hk
    have h0 : k ≠ 0 := by omega
    have h1 : k ≠ 1 := by omega
    simp [hf, h0, h1]
  have hf_disj : Pairwise (Disjoint on f) := by
    intro i j hij
    simp only [Function.onFun, hf]
    rcases lt_or_ge i 2 with hi | hi
    · rcases lt_or_ge j 2 with hj | hj
      · interval_cases i <;> interval_cases j <;> simp_all [hST, hST.symm]
      · have hje : (if j = 0 then S else if j = 1 then T else ∅) = ∅ := by
          have h0 : j ≠ 0 := by omega
          have h1 : j ≠ 1 := by omega
          simp [h0, h1]
        rw [hje]
        exact Set.disjoint_iff_inter_eq_empty.mpr (Set.inter_empty _)
    · have hie : (if i = 0 then S else if i = 1 then T else ∅) = ∅ := by
        have h0 : i ≠ 0 := by omega
        have h1 : i ≠ 1 := by omega
        simp [h0, h1]
      rw [hie]
      exact Set.disjoint_iff_inter_eq_empty.mpr (Set.empty_inter _)
  have hunion : (⋃ i, f i) = S ∪ T := by
    ext y
    simp only [Set.mem_iUnion, Set.mem_union, hf]
    constructor
    · rintro ⟨i, hi⟩
      split_ifs at hi with h0 h1
      · exact Or.inl hi
      · exact Or.inr hi
      · exact absurd hi (Set.notMem_empty y)
    · rintro (hS | hT)
      · exact ⟨0, by simp [hS]⟩
      · exact ⟨1, by simp [hT]⟩
  have hsum := proj_finite_sum E 2 f hf_disj hf_tail x
  rw [hunion] at hsum
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, hf0, hf1] at hsum
  exact hsum.symm

/-- **PVM complement.** `E(Sᶜ) = id − E(S)` pointwise: the projection onto the
complement is the orthogonal complement of `E(S)`. Immediate from binary
additivity (`E(S ∪ Sᶜ) = E(S) + E(Sᶜ)`), `S ∪ Sᶜ = univ`, and `E(univ) = id`.
The spectral form of "everything not in `S`": a building block for the
spectrum-off-a-set and gap arguments. -/
theorem proj_compl (E : ProjectionValuedMeasure H) (S : Set ℝ) (x : H) :
    (E.proj Sᶜ).toClm x = x - (E.proj S).toClm x := by
  have hpair := proj_pair_add E (S := S) (T := Sᶜ) disjoint_compl_right x
  rw [Set.union_compl_self, E.proj_univ] at hpair
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply] at hpair
  -- hpair : x = (E.proj S).toClm x + (E.proj Sᶜ).toClm x
  rw [eq_comm, add_comm] at hpair
  exact eq_sub_of_add_eq hpair

/-! ### Continuity of a PVM along monotone and antitone families (s810)

The structure gives σ-additivity on *disjoint* families (`proj_iUnion_disjoint`).
The two everyday consequences — a projection is the strong limit of its
projections along an increasing exhaustion, and along a decreasing intersection —
are not derivable by rewriting and are built here.

Motivation (s809 §14, `SpectralGeneralCaseAudit.lean`): `PVMRepresentsC` reads
its measure only on the countable dyadic grid, so whether it *pins* the measure
reduces to whether two PVMs agreeing on that grid must agree everywhere. Getting
from cells to singletons is exactly continuity from above, since
`{t} = ⋂ₙ (the level-n cell containing t)`. These two lemmas are that brick;
the atomic-pinning theorem that consumes them is not yet landed. -/

/-- Partial unions of Mathlib's `disjointed` recover a monotone family. -/
theorem biUnion_range_disjointed_of_monotone {A : ℕ → Set ℝ} (h : Monotone A) (n : ℕ) :
    (⋃ k ∈ Finset.range (n + 1), disjointed A k) = A n := by
  have h1 : partialSups (disjointed A) n = partialSups A n := by
    rw [partialSups_disjointed]
  rw [h.partialSups_eq] at h1
  rw [← h1]
  simp only [partialSups_eq_biSup]
  ext x
  simp [Finset.mem_range]

/-- **Continuity from below.** For a monotone family of sets, the projections
converge strongly to the projection of the union. -/
theorem tendsto_proj_iUnion_of_monotone (E : ProjectionValuedMeasure H)
    {A : ℕ → Set ℝ} (hmono : Monotone A) (x : H) :
    Filter.Tendsto (fun n => (E.proj (A n)).toClm x) Filter.atTop
      (nhds ((E.proj (⋃ n, A n)).toClm x)) := by
  classical
  set B : ℕ → Set ℝ := disjointed A with hB
  have hBdisj : Pairwise (Disjoint on B) := disjoint_disjointed A
  -- σ-additivity along B
  have htend := E.proj_iUnion_disjoint B hBdisj x
  rw [show (⋃ i, B i) = ⋃ i, A i from iUnion_disjointed] at htend
  -- the (n+1)-th partial sum is E(A n) x
  have hpart : ∀ n : ℕ, Finset.sum (Finset.range (n + 1))
      (fun i => (E.proj (B i)).toClm x) = (E.proj (A n)).toClm x := by
    intro n
    set g : ℕ → Set ℝ := fun k => if k < n + 1 then B k else ∅ with hg
    have hgdisj : Pairwise (Disjoint on g) := by
      intro i j hij
      simp only [Function.onFun, hg]
      split_ifs with hi hj hj
      · exact hBdisj hij
      · exact disjoint_empty _
      · exact Set.empty_disjoint _
      · exact disjoint_empty _
    have hgtail : ∀ k, n + 1 ≤ k → g k = ∅ := by
      intro k hk
      simp only [hg]
      rw [if_neg (by omega : ¬ k < n + 1)]
    have hgunion : (⋃ k, g k) = A n := by
      rw [← biUnion_range_disjointed_of_monotone hmono n]
      ext t
      simp only [Set.mem_iUnion, hg, Finset.mem_range]
      constructor
      · rintro ⟨k, hk⟩
        by_cases hlt : k < n + 1
        · rw [if_pos hlt] at hk
          exact ⟨k, hlt, hk⟩
        · rw [if_neg hlt] at hk
          exact absurd hk (Set.notMem_empty t)
      · rintro ⟨k, hlt, hk⟩
        exact ⟨k, by rw [if_pos hlt]; exact hk⟩
    have hfin := proj_finite_sum E (n + 1) g hgdisj hgtail x
    rw [hgunion] at hfin
    rw [← hfin]
    refine Finset.sum_congr rfl (fun k hk => ?_)
    rw [Finset.mem_range] at hk
    simp only [hg]
    rw [if_pos hk]
  -- so the shifted subsequence of partial sums is n ↦ E(A n) x
  have hshift : (fun n : ℕ => (E.proj (A n)).toClm x)
      = (fun n : ℕ => Finset.sum (Finset.range (n + 1))
          (fun i => (E.proj (B i)).toClm x)) := by
    funext n; exact (hpart n).symm
  rw [hshift]
  exact htend.comp (Filter.tendsto_atTop_atTop_of_monotone
    (fun a b h => by omega) (fun b => ⟨b, by omega⟩))

/-- **Continuity from above.** For an antitone family of sets, the projections
converge strongly to the projection of the intersection. Proved by
complementing inside `C 0` and applying continuity from below. -/
theorem tendsto_proj_iInter_of_antitone (E : ProjectionValuedMeasure H)
    {C : ℕ → Set ℝ} (hanti : Antitone C) (x : H) :
    Filter.Tendsto (fun n => (E.proj (C n)).toClm x) Filter.atTop
      (nhds ((E.proj (⋂ n, C n)).toClm x)) := by
  classical
  set A : ℕ → Set ℝ := fun n => C 0 \ C n with hA
  have hAmono : Monotone A := by
    intro i j hij
    simp only [hA]
    exact Set.diff_subset_diff_right (hanti hij)
  have hAunion : (⋃ n, A n) = C 0 \ (⋂ n, C n) := by
    simp only [hA, Set.diff_iInter]
  -- split C 0 as C n ⊔ (C 0 \ C n)
  have hsplit : ∀ n : ℕ, (E.proj (C 0)).toClm x
      = (E.proj (C n)).toClm x + (E.proj (A n)).toClm x := by
    intro n
    have hsub : C n ⊆ C 0 := hanti (Nat.zero_le n)
    have hdisj : Disjoint (C n) (A n) := by
      simp only [hA]; exact Set.disjoint_sdiff_right
    have hun : C n ∪ A n = C 0 := by
      simp only [hA]; exact Set.union_diff_cancel' subset_rfl hsub
    have := proj_pair_add E hdisj x
    rw [hun] at this
    exact this
  -- and as (⋂ C) ⊔ (C 0 \ ⋂ C)
  have hsplit_lim : (E.proj (C 0)).toClm x
      = (E.proj (⋂ n, C n)).toClm x + (E.proj (⋃ n, A n)).toClm x := by
    have hsub : (⋂ n, C n) ⊆ C 0 := Set.iInter_subset _ 0
    have hdisj : Disjoint (⋂ n, C n) (C 0 \ (⋂ n, C n)) := Set.disjoint_sdiff_right
    have hun : (⋂ n, C n) ∪ (C 0 \ (⋂ n, C n)) = C 0 :=
      Set.union_diff_cancel' subset_rfl hsub
    have := proj_pair_add E hdisj x
    rw [hun] at this
    rw [hAunion]
    exact this
  -- continuity from below on A
  have hbelow := tendsto_proj_iUnion_of_monotone E hAmono x
  -- E(C n) x = E(C 0) x - E(A n) x  →  E(C 0) x - E(⋃ A) x = E(⋂ C) x
  have hrw : (fun n : ℕ => (E.proj (C n)).toClm x)
      = fun n : ℕ => (E.proj (C 0)).toClm x - (E.proj (A n)).toClm x := by
    funext n; rw [hsplit n]; abel
  have hlim : (E.proj (⋂ n, C n)).toClm x
      = (E.proj (C 0)).toClm x - (E.proj (⋃ n, A n)).toClm x := by
    rw [hsplit_lim]; abel
  rw [hrw, hlim]
  exact tendsto_const_nhds.sub hbelow

/-- Pythagorean theorem for PVM: for finitely many disjoint sets,
‖E(⋃ S_i) x‖² = ∑ ‖E(S_i) x‖². Uses ‖·‖*‖·‖ form. -/
theorem norm_sq_proj_eq_sum (E : ProjectionValuedMeasure H) (N : ℕ) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    ‖(E.proj (⋃ i, f i)).toClm x‖ * ‖(E.proj (⋃ i, f i)).toClm x‖ =
    Finset.sum (Finset.range N)
      (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖) := by
  -- Use the finite sum identity
  rw [← proj_finite_sum E N f hf_disj hf_tail x]
  -- Apply Pythagorean theorem for orthogonal vectors
  apply norm_sq_sum_orthogonal
  intro i hi j hj hij
  apply E.inner_proj_disjoint
  exact hf_disj hij

/-- The dyadic intervals at level n form a pairwise disjoint family. -/
theorem dyadic_family_disjoint (n : ℕ) :
    Pairwise (Disjoint on (fun k : ℕ =>
      let ik := (-(n : ℤ) * 2^n + k : ℤ)
      Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ)))) := by
  intro i j hij
  simp only [Function.onFun]
  apply ico_dyadic_disjoint n
  omega

/-- Each level-n interval is contained in [-n, n). -/
theorem dyadic_interval_subset (n : ℕ) (k : ℕ) (hk : k < 2 * n * 2^n) :
    Ico ((-(n : ℤ) * 2^n + k : ℤ) / (2^n : ℝ))
        (((-(n : ℤ) * 2^n + k : ℤ) + 1) / (2^n : ℝ)) ⊆
    Ico (-(n : ℝ)) (n : ℝ) := by
  intro t ⟨ht_lo, ht_hi⟩
  have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
  have hk_int : (k : ℤ) < 2 * (n : ℤ) * 2^n := by exact_mod_cast hk
  constructor
  · calc -(n : ℝ) = (-(n : ℤ) * 2^n : ℤ) / (2^n : ℝ) := by push_cast; field_simp
      _ ≤ (-(n : ℤ) * 2^n + k : ℤ) / (2^n : ℝ) := by
          apply div_le_div_of_nonneg_right _ h2n.le; push_cast; linarith
      _ ≤ t := ht_lo
  · have hk_bound : (-(n : ℤ) * 2^n + (k : ℤ) + 1 : ℤ) ≤ (n : ℤ) * 2^n := by
      have : (k : ℤ) + 1 ≤ 2 * (n : ℤ) * 2^n := by exact_mod_cast Nat.lt_iff_add_one_le.mp hk
      linarith
    calc t < ((-(n : ℤ) * 2^n + k : ℤ) + 1) / (2^n : ℝ) := ht_hi
      _ ≤ ((n : ℤ) * 2^n) / (2^n : ℝ) := by
          apply div_le_div_of_nonneg_right _ h2n.le; push_cast; exact_mod_cast hk_bound
      _ = (n : ℝ) := by push_cast; field_simp

/-- The union of all dyadic intervals at level n equals [-n, n).
Defines the extended family (empty for k ≥ N) and shows the ℕ-indexed union. -/
def dyadicFamily (n : ℕ) (k : ℕ) : Set ℝ :=
  if k < 2 * n * 2^n then
    let ik := (-(n : ℤ) * 2^n + k : ℤ)
    Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ))
  else ∅

theorem dyadicFamily_tail (n : ℕ) (k : ℕ) (hk : 2 * n * 2^n ≤ k) :
    dyadicFamily n k = ∅ := by
  simp [dyadicFamily, not_lt.mpr hk]

theorem dyadicFamily_eq (n : ℕ) (k : ℕ) (hk : k < 2 * n * 2^n) :
    dyadicFamily n k =
      let ik := (-(n : ℤ) * 2^n + k : ℤ)
      Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ)) := by
  simp [dyadicFamily, hk]

theorem dyadicFamily_disjoint (n : ℕ) :
    Pairwise (Disjoint on dyadicFamily n) := by
  intro i j hij
  simp only [Function.onFun, dyadicFamily]
  split_ifs with hi hj hj
  · exact ico_dyadic_disjoint n _ _ (by omega)
  · exact disjoint_empty _
  · exact Set.empty_disjoint _
  · exact disjoint_empty _

theorem dyadicFamily_iUnion_eq (n : ℕ) :
    ⋃ k, dyadicFamily n k = Ico (-(n : ℝ)) (n : ℝ) := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_Ico]
  constructor
  · rintro ⟨k, hk_mem⟩
    simp only [dyadicFamily] at hk_mem
    split_ifs at hk_mem with hk
    · exact dyadic_interval_subset n k hk hk_mem
    · simp at hk_mem
  · rintro ⟨ht_lo, ht_hi⟩
    have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
    -- Find j = ⌊t * 2^n⌋, the integer part
    set j := ⌊t * (2^n : ℝ)⌋ with hj_def
    have hj_lo : (j : ℝ) ≤ t * 2^n := Int.floor_le _
    have hj_hi : t * 2^n < j + 1 := Int.lt_floor_add_one _
    -- j ∈ [-n*2^n, n*2^n)
    have hj_range_lo : -(n : ℤ) * 2^n ≤ j := by
      rw [hj_def]
      apply Int.le_floor.mpr
      have : (↑(-(n : ℤ) * (2 : ℤ)^n) : ℝ) = -(n : ℝ) * 2^n := by push_cast; ring
      rw [this]
      exact mul_le_mul_of_nonneg_right ht_lo h2n.le
    have hj_range_hi : j < (n : ℤ) * 2^n := by
      rw [hj_def]
      apply Int.floor_lt.mpr
      have : (↑((n : ℤ) * (2 : ℤ)^n) : ℝ) = (n : ℝ) * 2^n := by push_cast; ring
      rw [this]
      exact mul_lt_mul_of_pos_right ht_hi h2n
    -- k = j + n*2^n is a natural number in range
    have hk_nn : 0 ≤ j + (n : ℤ) * 2^n := by linarith
    set k := (j + (n : ℤ) * 2^n).toNat
    have hk_eq : (k : ℤ) = j + (n : ℤ) * 2^n := Int.toNat_of_nonneg hk_nn
    have hk_lt : k < 2 * n * 2^n := by
      have : (k : ℤ) < 2 * (n : ℤ) * 2^n := by rw [hk_eq]; linarith
      exact_mod_cast this
    refine ⟨k, ?_⟩
    rw [dyadicFamily_eq n k hk_lt]
    simp only
    -- Need: t ∈ Ico ((-(n:ℤ)*2^n + k)/2^n) (((-(n:ℤ)*2^n + k) + 1)/2^n)
    -- Since k = j + n*2^n, -(n)*2^n + k = j
    have hik_eq : (-(n : ℤ) * 2^n + (k : ℤ)) = j := by rw [hk_eq]; ring
    constructor
    · -- lower bound: j/2^n ≤ t
      have ht_ge : (j : ℝ) / 2^n ≤ t := (div_le_iff₀ h2n).mpr hj_lo
      calc ((-(n : ℤ) * 2^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n
          = (j : ℝ) / 2^n := by congr 1; exact_mod_cast hik_eq
        _ ≤ t := ht_ge
    · -- upper bound: t < (j+1)/2^n
      have ht_lt : t < ((j : ℝ) + 1) / 2^n := (lt_div_iff₀ h2n).mpr hj_hi
      calc t < ((j : ℝ) + 1) / 2^n := ht_lt
        _ = (((-(n : ℤ) * 2^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n := by
            congr 1; exact_mod_cast (show (j : ℤ) + 1 = -(n : ℤ) * 2^n + (k : ℤ) + 1 by omega)

/-- The dyadic sum at level n equals the norm squared of the projection onto [-n, n).
This connects the finite dyadic sum to a single projection norm. -/
theorem sum_norm_sq_eq_proj_norm_sq (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖)
    = ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ * ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ := by
  -- Use norm_sq_proj_eq_sum with the dyadic family
  have hkey := norm_sq_proj_eq_sum E (2 * n * 2^n) (dyadicFamily n)
    (dyadicFamily_disjoint n) (dyadicFamily_tail n) x
  -- Replace ⋃ with [-n, n)
  rw [dyadicFamily_iUnion_eq n] at hkey
  -- The sum over the family = the sum over the explicit intervals
  -- We need to show the two sums are equal
  suffices hsums : Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => ‖(E.proj (dyadicFamily n k)).toClm x‖ *
                ‖(E.proj (dyadicFamily n k)).toClm x‖) =
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖) by
    rw [← hsums]; exact hkey.symm
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  rw [dyadicFamily_eq n k hk]

/-! ## Scalar PVM Measure

Given a PVM `E` and a vector `x : H`, the function `S ↦ ‖E(S)x‖²` defines a
finite positive Borel measure on ℝ. This is the scalar spectral measure μ_x.

The key property is countable additivity: for pairwise disjoint measurable sets S_i,
  μ_x(⋃ S_i) = Σ μ_x(S_i)
which follows from:
1. PVM σ-additivity: E(⋃ S_i)x = Σ E(S_i)x (norm convergence)
2. Orthogonality: E(S_i)x ⊥ E(S_j)x for i ≠ j (from PVM multiplicativity)
3. Pythagorean theorem: ‖Σ v_i‖² = Σ ‖v_i‖² for orthogonal v_i
-/

/-- Infinite Pythagorean theorem for PVM projections: for pairwise disjoint sets S_i,
‖E(⋃ S_i) x‖² = Σ' ‖E(S_i) x‖². Uses `HasSum` form (‖·‖*‖·‖ convention). -/
theorem hasSum_norm_sq_proj (E : ProjectionValuedMeasure H) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f)) (x : H) :
    HasSum (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖)
      (‖(E.proj (⋃ i, f i)).toClm x‖ * ‖(E.proj (⋃ i, f i)).toClm x‖) := by
  -- Step 1: The partial sums of E(S_i)x converge to E(⋃ S_i)x in norm (PVM σ-additivity)
  have htend := E.proj_iUnion_disjoint f hf_disj x
  -- Step 2: ‖·‖*‖·‖ is continuous, so ‖∑_{i<n} E(S_i)x‖² → ‖E(⋃ S_i)x‖²
  have hcont : Continuous (fun v : H => ‖v‖ * ‖v‖) :=
    continuous_norm.mul continuous_norm
  have hnorm_tend : Filter.Tendsto
      (fun n => ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖ *
                ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖)
      Filter.atTop
      (nhds (‖(E.proj (⋃ i, f i)).toClm x‖ * ‖(E.proj (⋃ i, f i)).toClm x‖)) :=
    hcont.continuousAt.tendsto.comp htend
  -- Step 3: By the Pythagorean theorem (orthogonality of E(S_i)x for disjoint S_i),
  -- ‖∑_{i<n} E(S_i)x‖² = ∑_{i<n} ‖E(S_i)x‖²
  have hpyth : ∀ n, ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖ *
      ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖ =
      Finset.sum (Finset.range n) (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖) := by
    intro n
    apply norm_sq_sum_orthogonal
    intro i _ j _ hij
    exact E.inner_proj_disjoint _ _ (hf_disj hij) x x
  -- Step 4: Combine: partial sums ∑_{i<n} ‖E(S_i)x‖² → ‖E(⋃ S_i)x‖²
  have htend_sum : Filter.Tendsto
      (fun n => Finset.sum (Finset.range n)
        (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖))
      Filter.atTop
      (nhds (‖(E.proj (⋃ i, f i)).toClm x‖ * ‖(E.proj (⋃ i, f i)).toClm x‖)) := by
    have : (fun n => Finset.sum (Finset.range n)
        (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖)) =
      (fun n => ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖ *
                ‖Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x)‖) :=
      funext (fun n => (hpyth n).symm)
    rw [this]
    exact hnorm_tend
  -- Step 5: For non-negative functions, tendsto of partial sums ↔ HasSum
  exact (hasSum_iff_tendsto_nat_of_nonneg
    (fun i => mul_self_nonneg _) _).mpr htend_sum

/-- The scalar PVM set function: `S ↦ ‖E(S)x‖² ∈ ENNReal`.
This is the raw set function before constructing the measure. -/
private def scalarPVMSetFn (E : ProjectionValuedMeasure H) (x : H) :
    ∀ (S : Set ℝ), MeasurableSet S → ENNReal :=
  fun S _ => ENNReal.ofReal (‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖)

private theorem scalarPVMSetFn_empty (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMSetFn E x ∅ MeasurableSet.empty = 0 := by
  simp only [scalarPVMSetFn]
  rw [E.proj_empty]
  simp [OrthogonalProjection.zero, ENNReal.ofReal_eq_zero]

private theorem scalarPVMSetFn_iUnion (E : ProjectionValuedMeasure H) (x : H) :
    ∀ ⦃f : ℕ → Set ℝ⦄ (hf : ∀ i, MeasurableSet (f i)),
      Pairwise (Disjoint on f) →
      scalarPVMSetFn E x (⋃ i, f i) (MeasurableSet.iUnion hf) =
      ∑' i, scalarPVMSetFn E x (f i) (hf i) := by
  intro g hg hg_disj
  simp only [scalarPVMSetFn]
  -- The HasSum in ℝ gives us Summable + tsum equality
  have hhas := hasSum_norm_sq_proj E g hg_disj x
  set F : ℕ → ℝ := fun i =>
    ‖(E.proj (g i)).toClm x‖ * ‖(E.proj (g i)).toClm x‖ with hF_def
  -- hhas : HasSum F (‖E(⋃ g_i)x‖ * ‖E(⋃ g_i)x‖)
  -- Goal: ENNReal.ofReal (‖E(⋃ g_i)x‖ * ‖E(⋃ g_i)x‖) = ∑' i, ENNReal.ofReal (F i)
  calc ENNReal.ofReal (‖(E.proj (⋃ i, g i)).toClm x‖ *
        ‖(E.proj (⋃ i, g i)).toClm x‖)
      = ENNReal.ofReal (∑' i, F i) := by rw [hhas.tsum_eq]
    _ = ∑' i, ENNReal.ofReal (F i) :=
        ENNReal.ofReal_tsum_of_nonneg (fun n => mul_self_nonneg _) hhas.summable

/-- The scalar spectral measure μ_x associated to a PVM E and vector x.

Given a projection-valued measure E on a Hilbert space H and a vector x : H,
the scalar spectral measure is the positive finite Borel measure defined by:
  μ_x(S) = ‖E(S)x‖²

This measure governs the spectral properties of x with respect to E:
- The total mass is μ_x(ℝ) = ‖x‖² (since E(ℝ) = I)
- For the spectral measure of a self-adjoint operator H, μ_x gives the
  probability distribution of measurement outcomes: μ_x(S) = ⟨x, E(S)x⟩
  when x is a unit vector (Born rule)

## Key properties
- μ_x(∅) = 0
- Countably additive: μ_x(⋃ S_i) = Σ μ_x(S_i) for disjoint S_i
- μ_x(ℝ) = ‖x‖² (finite measure)
- μ_x(S) = ‖E(S)x‖² = ⟨x, E(S)x⟩ (since E(S) is an orthogonal projection)

## Physics context
For the Hamiltonian H with spectral measure E, μ_x(S) = Prob(energy ∈ S | state x).
The mass gap condition E((0,Δ)) = 0 translates to μ_x((0,Δ)) = 0 for all x.
-/
noncomputable def scalarPVMMeasure (E : ProjectionValuedMeasure H) (x : H) :
    MeasureTheory.Measure ℝ :=
  Measure.ofMeasurable (scalarPVMSetFn E x)
    (scalarPVMSetFn_empty E x) (scalarPVMSetFn_iUnion E x)

/-- The scalar PVM measure evaluated on a measurable set equals ‖E(S)x‖². -/
theorem scalarPVMMeasure_apply (E : ProjectionValuedMeasure H) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasure E x S =
    ENNReal.ofReal (‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖) := by
  unfold scalarPVMMeasure
  rw [Measure.ofMeasurable_apply S hS]
  rfl

/-- **Born-rule form of the scalar spectral measure (inner-product identity).**

The scalar spectral measure on a measurable set equals the real part of the
expectation value `⟨x, E(S) x⟩`:
  μ_x(S) = Re ⟨x, E(S) x⟩.

This is the second equality the `scalarPVMMeasure` docstring promises
(`μ_x(S) = ‖E(S)x‖² = ⟨x, E(S)x⟩`); `scalarPVMMeasure_apply` proves the
`‖E(S)x‖²` half, and this lemma proves the inner-product half. The two sides
are definitionally different objects (a norm-product vs a real inner part);
they coincide because `E(S)` is a self-adjoint idempotent, so
`‖E(S)x‖² = ⟨E(S)x, E(S)x⟩ = ⟨x, E(S)²x⟩ = ⟨x, E(S)x⟩` (the same
self-adjoint+idempotent collapse used in `OrthogonalProjection.norm_apply_le`).

Physically this is the Born rule: for the spectral measure of a self-adjoint
Hamiltonian, `Re ⟨x, E(S)x⟩` is the (unnormalised) probability that a
measurement of the observable on the state `x` lands in the energy band `S`.
It is the inner-product (expectation-value) form every measure-theoretic
consumer wants, because it linearises in `S` via `proj_pair_add` and is
monotone via `proj_subset`. Charter Layer 1 (in-house spectral theory). -/
theorem scalarPVMMeasure_eq_re_inner (E : ProjectionValuedMeasure H) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasure E x S =
    ENNReal.ofReal (RCLike.re (@inner ℂ H _ x ((E.proj S).toClm x))) := by
  rw [scalarPVMMeasure_apply E x S hS]
  congr 1
  -- Goal: ‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖
  --         = RCLike.re ⟨x, (E.proj S).toClm x⟩
  -- Reuse the self-adjoint + idempotent collapse from `norm_apply_le`.
  calc ‖(E.proj S).toClm x‖ * ‖(E.proj S).toClm x‖
      = RCLike.re (@inner ℂ H _ ((E.proj S).toClm x) ((E.proj S).toClm x)) := by
        rw [inner_self_eq_norm_mul_norm]
    _ = RCLike.re (@inner ℂ H _ x ((E.proj S).toClm ((E.proj S).toClm x))) := by
        rw [(E.proj S).self_adjoint]
    _ = RCLike.re (@inner ℂ H _ x ((E.proj S).toClm x)) := by
        rw [(E.proj S).apply_apply]

/-- **Quadratic state-homogeneity of the scalar spectral measure.**

Scaling the state by `c : ℂ` scales the scalar spectral measure by `‖c‖²`:
  `μ_{c • x}(S) = ‖c‖² · μ_x(S)`.

This is the Born-rule normalization behaviour — probabilities are quadratic in the
state amplitude, so `μ_{c•x} = ‖c‖² μ_x` as measures on every measurable set. It is
the homogeneity half of the sesquilinearity of `x ↦ μ_x` (the additive half is the
parallelogram law), and is what lets the functional calculus
`⟨x, f(A) x⟩ = ∫ f dμ_x` extend to the sesquilinear `⟨x, f(A) y⟩`.

Note the contrast with *set*-additivity (`μ_x(S ∪ T) = μ_x(S) + μ_x(T)` on disjoint
measurable `S, T`), which is **already free** from the `Measure` structure via
`measure_union` — no projection-level work needed. The `x`-dependence here is the
genuinely new content: `x` is a fixed parameter of the measure constructor, so no
measure-theoretic lemma relates `μ_{c•x}` to `μ_x`; it comes from the `‖E(S)·‖²`
form (`scalarPVMMeasure_apply`) and linearity of `E(S)`. Charter Layer 1 (in-house
spectral theory). -/
theorem scalarPVMMeasure_smul (E : ProjectionValuedMeasure H) (c : ℂ) (x : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasure E (c • x) S =
    ENNReal.ofReal (‖c‖ * ‖c‖) * scalarPVMMeasure E x S := by
  rw [scalarPVMMeasure_apply E (c • x) S hS, scalarPVMMeasure_apply E x S hS,
    ← ENNReal.ofReal_mul (mul_nonneg (norm_nonneg c) (norm_nonneg c))]
  congr 1
  simp only [map_smul, norm_smul]
  ring

/-- **Parallelogram law for the scalar spectral measure (additive half).**

The scalar spectral measure obeys the parallelogram identity in the state:
  `μ_{x+y}(S) + μ_{x-y}(S) = 2 · (μ_x(S) + μ_y(S))`.

Together with `scalarPVMMeasure_smul` (the multiplicative half), this is the
sesquilinearity of `x ↦ μ_x` — the structural reason `μ_x` is the diagonal of a
sesquilinear form (`⟨x, E(·) y⟩`), and the input needed to polarise the
diagonal functional calculus `⟨x, f(A) x⟩ = ∫ f dμ_x` into its full sesquilinear
form `⟨x, f(A) y⟩`. It descends from Mathlib's `parallelogram_law_with_norm_mul`
on `H` applied to `E(S) x` and `E(S) y` (each `E(S)` is linear), pushed through
`ENNReal.ofReal`. Charter Layer 1 (in-house spectral theory). -/
theorem scalarPVMMeasure_parallelogram (E : ProjectionValuedMeasure H) (x y : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    scalarPVMMeasure E (x + y) S + scalarPVMMeasure E (x - y) S =
    2 * (scalarPVMMeasure E x S + scalarPVMMeasure E y S) := by
  rw [scalarPVMMeasure_apply E (x + y) S hS, scalarPVMMeasure_apply E (x - y) S hS,
      scalarPVMMeasure_apply E x S hS, scalarPVMMeasure_apply E y S hS]
  simp only [map_add, map_sub]
  rw [← ENNReal.ofReal_add (mul_self_nonneg _) (mul_self_nonneg _),
      parallelogram_law_with_norm_mul ℂ,
      ENNReal.ofReal_mul (by norm_num : (0:ℝ) ≤ 2),
      ENNReal.ofReal_ofNat,
      ENNReal.ofReal_add (mul_self_nonneg _) (mul_self_nonneg _)]

/-- **Self-adjoint + idempotent collapse for the off-diagonal projection form.**

`⟨x, E(S) y⟩ = ⟨E(S) x, E(S) y⟩`. Because `E(S)` is a self-adjoint idempotent, an
inner product against `E(S) y` is unchanged by projecting the *other* slot too:
move `E(S)` from the right slot into the left via `self_adjoint`, then collapse
the resulting `E(S)(E(S) y)` to `E(S) y` via `apply_apply` (idempotence).

This is the off-diagonal analogue of the diagonal collapse used in
`scalarPVMMeasure_eq_re_inner` (`μ_x(S) = Re⟨x, E(S)x⟩`). Stated for distinct
`x, y`, it is exactly what lets the off-diagonal form `⟨x, E(S) y⟩` be written
through *squared norms of `E(S)` applied to combinations of `x` and `y`* — the
polarisation input below. Charter Layer 1 (in-house spectral theory). -/
theorem inner_proj_collapse (E : ProjectionValuedMeasure H) (x y : H) (S : Set ℝ) :
    @inner ℂ H _ x ((E.proj S).toClm y) =
    @inner ℂ H _ ((E.proj S).toClm x) ((E.proj S).toClm y) := by
  rw [(E.proj S).self_adjoint x ((E.proj S).toClm y), (E.proj S).apply_apply y]

/-- **Polarisation of the off-diagonal projection form (norm form).**

The off-diagonal expectation `⟨x, E(S) y⟩` is the complex polarisation of the
squared norms `‖E(S)(x ± y)‖²`, `‖E(S)(x ± i y)‖²`:
  `⟨x, E(S) y⟩ = (‖E(S)(x+y)‖² − ‖E(S)(x−y)‖² + (‖E(S)(x−iy)‖² − ‖E(S)(x+iy)‖²)·i) / 4`.

This is the structural step from the *diagonal* scalar spectral measure
(`scalarPVMMeasure E x S = ‖E(S)x‖²`, the Born-rule probabilities) up to the
*off-diagonal* sesquilinear form `⟨x, E(S) y⟩` (the full complex amplitudes,
phase included). It is Mathlib's polarisation identity
`inner_eq_sum_norm_sq_div_four` applied to `(E(S)x, E(S)y)` — legitimate because
`inner_proj_collapse` turns `⟨x, E(S)y⟩` into `⟨E(S)x, E(S)y⟩` — with the four
arguments `E(S)x ± E(S)y`, `E(S)x ± i·E(S)y` refolded by linearity of `E(S)`
into `E(S)(x ± y)`, `E(S)(x ± i y)`. The off-diagonal form is **not** free from
the diagonal measure: each diagonal `μ_x` knows only `S ↦ ‖E(S)x‖²`, losing the
relative phase between `x` and `y`; polarisation recovers it by probing four
shifted states. Charter Layer 1 (in-house spectral theory). -/
theorem inner_proj_eq_polarization (E : ProjectionValuedMeasure H) (x y : H)
    (S : Set ℝ) :
    @inner ℂ H _ x ((E.proj S).toClm y) =
    ((‖(E.proj S).toClm (x + y)‖ : ℂ) ^ 2 - (‖(E.proj S).toClm (x - y)‖ : ℂ) ^ 2 +
      ((‖(E.proj S).toClm (x - Complex.I • y)‖ : ℂ) ^ 2 -
        (‖(E.proj S).toClm (x + Complex.I • y)‖ : ℂ) ^ 2) * Complex.I) / 4 := by
  rw [inner_proj_collapse E x y S,
      inner_eq_sum_norm_sq_div_four ((E.proj S).toClm x) ((E.proj S).toClm y)]
  simp only [map_add, map_sub, map_smul]
  -- residual differs only by `RCLike.I` (Mathlib's `IK`) vs `Complex.I`, which are
  -- definitionally equal because the `RCLike ℂ` instance sets `I := Complex.I`.
  rfl

/-- **Polarisation of the off-diagonal form through the diagonal scalar measures.**

The headline identity of the off-diagonal arc: the complex expectation
`⟨x, E(S) y⟩` is recovered entirely from the four *diagonal* scalar spectral
measures of the shifted states `x ± y`, `x ± i y`:
  `⟨x, E(S) y⟩ = (μ_{x+y}(S) − μ_{x−y}(S) + (μ_{x−iy}(S) − μ_{x+iy}(S))·i) / 4`,
reading `μ_v(S) := (scalarPVMMeasure E v S).toReal = ‖E(S)v‖²`.

This is `inner_proj_eq_polarization` with each squared norm replaced by the
corresponding scalar measure via `scalarPVMMeasure_apply` (`μ_v(S) =
ofReal ‖E(S)v‖²`) and `ENNReal.toReal_ofReal` (the integrand is `≥ 0`). It says
the full sesquilinear spectral form is determined by the Born-rule probability
content alone — exactly what makes the functional calculus `⟨x, f(A) x⟩ = ∫ f dμ_x`
extend to `⟨x, f(A) y⟩`, and the bridge a Riesz representation of `E(S)`/`f(A)`
off the diagonal stands on. Charter Layer 1 (in-house spectral theory). -/
theorem scalarPVMMeasure_polarization (E : ProjectionValuedMeasure H) (x y : H)
    (S : Set ℝ) (hS : MeasurableSet S) :
    @inner ℂ H _ x ((E.proj S).toClm y) =
    (((scalarPVMMeasure E (x + y) S).toReal : ℂ) -
        ((scalarPVMMeasure E (x - y) S).toReal : ℂ) +
      (((scalarPVMMeasure E (x - Complex.I • y) S).toReal : ℂ) -
        ((scalarPVMMeasure E (x + Complex.I • y) S).toReal : ℂ)) * Complex.I) / 4 := by
  have hμ : ∀ v : H, (scalarPVMMeasure E v S).toReal = ‖(E.proj S).toClm v‖ ^ 2 := by
    intro v
    rw [scalarPVMMeasure_apply E v S hS, ENNReal.toReal_ofReal (mul_self_nonneg _)]
    ring
  rw [inner_proj_eq_polarization E x y S, hμ (x + y), hμ (x - y),
      hμ (x - Complex.I • y), hμ (x + Complex.I • y)]
  push_cast
  ring

/-- **Hermitian symmetry of the off-diagonal projection form.**

`⟨y, E(S) x⟩ = conj ⟨x, E(S) y⟩`. Swapping the two states conjugates the
off-diagonal expectation: `S ↦ ⟨x, E(S) y⟩` is a *Hermitian* sesquilinear form,
the complex analogue of the diagonal `μ_x` being a (real, positive) measure. It
follows from the conjugate symmetry of the inner product (`inner_conj_symm`)
together with the self-adjointness of `E(S)`. This is the property that makes the
resulting off-diagonal functional calculus `⟨x, f(A) y⟩` represent a *self-adjoint*
operator when `f` is real-valued. Charter Layer 1 (in-house spectral theory). -/
theorem inner_proj_conj_symm (E : ProjectionValuedMeasure H) (x y : H) (S : Set ℝ) :
    @inner ℂ H _ y ((E.proj S).toClm x) =
    (starRingEnd ℂ) (@inner ℂ H _ x ((E.proj S).toClm y)) := by
  rw [inner_conj_symm ((E.proj S).toClm y) x, (E.proj S).self_adjoint y x]

/-- **Finite additivity in the band of the off-diagonal projection form.**

For disjoint measurable bands `S, T`, the off-diagonal expectation is additive:
  `⟨x, E(S ∪ T) y⟩ = ⟨x, E(S) y⟩ + ⟨x, E(T) y⟩`.

Together with `inner_proj_conj_symm` this shows `S ↦ ⟨x, E(S) y⟩` behaves as a
(Hermitian) complex measure — the off-diagonal counterpart of the real measure
`scalarPVMMeasure E x` (whose additivity is `proj_pair_add` pushed through the
norm). It is `proj_pair_add` (additivity of the projections `E(S ∪ T) = E(S) + E(T)`
on disjoint sets) pushed through linearity of the inner product in its right slot.
This is the additivity a spectral integral `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` integrates
against. Charter Layer 1 (in-house spectral theory). -/
theorem inner_proj_pair_add (E : ProjectionValuedMeasure H) {S T : Set ℝ}
    (hST : Disjoint S T) (x y : H) :
    @inner ℂ H _ x ((E.proj (S ∪ T)).toClm y) =
    @inner ℂ H _ x ((E.proj S).toClm y) + @inner ℂ H _ x ((E.proj T).toClm y) := by
  rw [proj_pair_add E hST y, inner_add_right]

/-- **Countable additivity of the off-diagonal projection form (complex measure).**

For a countable disjoint family of bands `f`, the off-diagonal expectation is
countably additive:
  `HasSum (fun i => ⟨x, E(f i) y⟩) ⟨x, E(⋃ i, f i) y⟩`.

With `inner_proj_conj_symm` (Hermitian symmetry) and `inner_proj_pair_add` (finite
additivity), this upgrades `S ↦ ⟨x, E(S) y⟩` from a finitely-additive form to a
genuine **Hermitian complex measure** `μ_{x,y}` — the off-diagonal counterpart of
the real diagonal measure `scalarPVMMeasure E x` (whose own countable additivity is
`hasSum_norm_sq_proj`, packaged into `Measure.ofMeasurable`).

The proof is the *polarised `iUnion`* of the journal's open question: each
off-diagonal term is the complex polarisation (`inner_proj_eq_polarization`) of the
four diagonal squared norms `‖E(f i)(x ± y)‖²`, `‖E(f i)(x ± i y)‖²`, every one of
which is a `HasSum` by `hasSum_norm_sq_proj`; a `HasSum` is closed under the linear
combination `(A − B + (C − D)·i)/4` (`HasSum.sub/.add/.mul_right/.div_const`,
coerced `ℝ → ℂ` by `Complex.hasSum_ofReal`), and `inner_proj_eq_polarization` re-folds
the combination back to the inner product at both the summand and the union. This is
the countable-additivity axiom a spectral integral `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}`
integrates against. Charter Layer 1 (in-house spectral theory). -/
theorem hasSum_inner_proj (E : ProjectionValuedMeasure H) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f)) (x y : H) :
    HasSum (fun i => @inner ℂ H _ x ((E.proj (f i)).toClm y))
      (@inner ℂ H _ x ((E.proj (⋃ i, f i)).toClm y)) := by
  -- the four diagonal squared-norm HasSums, coerced to ℂ
  have hA := Complex.hasSum_ofReal.mpr (hasSum_norm_sq_proj E f hf_disj (x + y))
  have hB := Complex.hasSum_ofReal.mpr (hasSum_norm_sq_proj E f hf_disj (x - y))
  have hC := Complex.hasSum_ofReal.mpr
    (hasSum_norm_sq_proj E f hf_disj (x - Complex.I • y))
  have hD := Complex.hasSum_ofReal.mpr
    (hasSum_norm_sq_proj E f hf_disj (x + Complex.I • y))
  -- linear combination (A − B + (C − D)·i)/4 is again a HasSum
  have hcomb := (((hA.sub hB).add ((hC.sub hD).mul_right Complex.I)).div_const 4)
  -- re-fold each side into the inner product via the polarisation identity
  convert hcomb using 2 with i
  · rw [inner_proj_eq_polarization E x y (f i)]; push_cast; ring
  · rw [inner_proj_eq_polarization E x y (⋃ i, f i)]; push_cast; ring

/-- The off-diagonal complex set function `S ↦ ⟨x, E(S) y⟩`, **restricted** to the
Borel σ-algebra: it returns the off-diagonal expectation on measurable `S` and `0`
on non-measurable `S`. The restriction is the off-diagonal analogue of the
`Measure.ofMeasurable` convention used for the diagonal `scalarPVMMeasure`; it is
forced because `E.proj` is total on `Set ℝ`, so the unguarded form `⟨x, E(S) y⟩`
is generally non-zero on non-measurable `S` and could not satisfy a vector
measure's `not_measurable'` axiom. -/
private noncomputable def offDiagSetFn (E : ProjectionValuedMeasure H) (x y : H) :
    Set ℝ → ℂ :=
  fun S =>
    letI := Classical.propDecidable (MeasurableSet S)
    if MeasurableSet S then @inner ℂ H _ x ((E.proj S).toClm y) else 0

private theorem offDiagSetFn_empty (E : ProjectionValuedMeasure H) (x y : H) :
    offDiagSetFn E x y ∅ = 0 := by
  unfold offDiagSetFn
  rw [if_pos MeasurableSet.empty, E.proj_empty]
  simp [OrthogonalProjection.zero, inner_zero_right]

private theorem offDiagSetFn_not_measurable (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : ¬ MeasurableSet S) : offDiagSetFn E x y S = 0 := by
  unfold offDiagSetFn
  rw [if_neg hS]

private theorem offDiagSetFn_apply (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagSetFn E x y S = @inner ℂ H _ x ((E.proj S).toClm y) := by
  unfold offDiagSetFn
  rw [if_pos hS]

private theorem offDiagSetFn_iUnion (E : ProjectionValuedMeasure H) (x y : H)
    {f : ℕ → Set ℝ} (hf : ∀ i, MeasurableSet (f i)) (hf_disj : Pairwise (Disjoint on f)) :
    HasSum (fun i => offDiagSetFn E x y (f i)) (offDiagSetFn E x y (⋃ i, f i)) := by
  rw [offDiagSetFn_apply E x y (MeasurableSet.iUnion hf)]
  have hfun : (fun i => offDiagSetFn E x y (f i))
            = (fun i => @inner ℂ H _ x ((E.proj (f i)).toClm y)) := by
    funext i
    exact offDiagSetFn_apply E x y (hf i)
  rw [hfun]
  exact hasSum_inner_proj E f hf_disj x y

/-- **The off-diagonal complex spectral measure `μ_{x,y}` as a literal `ComplexMeasure ℝ`.**

The off-diagonal sesquilinear form `S ↦ ⟨x, E(S) y⟩`, restricted to the Borel
σ-algebra (set to `0` off it), packaged as an honest
`MeasureTheory.ComplexMeasure ℝ`. This is the object the spectral integral
`⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` integrates against — the off-diagonal counterpart of
the real diagonal measure `scalarPVMMeasure E x` (whose total mass is `‖x‖²`).

The three `VectorMeasure` axioms are exactly the off-diagonal facts proved above:
- `empty'` is `E(∅) = 0` (`offDiagSetFn_empty`),
- `not_measurable'` is the restriction convention (`offDiagSetFn_not_measurable`),
- `m_iUnion'` **is** `hasSum_inner_proj` — countable additivity of `S ↦ ⟨x, E(S) y⟩`
  (`offDiagSetFn_iUnion`).

The restriction to measurable sets is forced, not cosmetic: `E.proj` is total on
`Set ℝ`, so the raw form `⟨x, E(S) y⟩` is generally non-zero on non-measurable `S`
and cannot itself satisfy `not_measurable'`. The diagonal `scalarPVMMeasure` handles
the same issue via `Measure.ofMeasurable`. With this object in hand, the off-diagonal
functional calculus has a measure to integrate against, and the terminal Riesz
representation `(x, y) ↦ ⟨x, f(A) y⟩` (Reed & Simon §VII) has a target. Charter
Layer 1 (in-house spectral theory). -/
noncomputable def offDiagComplexMeasure (E : ProjectionValuedMeasure H) (x y : H) :
    MeasureTheory.ComplexMeasure ℝ where
  measureOf' := offDiagSetFn E x y
  empty' := offDiagSetFn_empty E x y
  not_measurable' _ hS := offDiagSetFn_not_measurable E x y hS
  m_iUnion' _ hf hf_disj := offDiagSetFn_iUnion E x y hf hf_disj

/-- **`μ_{x,y}` evaluated on a measurable band equals the off-diagonal expectation.**

On any Borel set `S`, the complex spectral measure `μ_{x,y}` returns exactly the
off-diagonal form `⟨x, E(S) y⟩`. This is the defining identity of
`offDiagComplexMeasure`: it says the wrapper genuinely *is* `S ↦ ⟨x, E(S) y⟩`
on the σ-algebra where it carries content (off the Borel sets it is `0` by the
restriction convention). Charter Layer 1 (in-house spectral theory). -/
theorem offDiagComplexMeasure_apply (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagComplexMeasure E x y S = @inner ℂ H _ x ((E.proj S).toClm y) :=
  offDiagSetFn_apply E x y hS

/-- On measurable bands, `μ_{x,y}` agrees with the raw off-diagonal set function
`scalarMeasure E x y` (`S ↦ ⟨x, E(S) y⟩`). The wrapper restricts that raw form to
the Borel σ-algebra and certifies it as a genuine countably-additive complex
measure. -/
theorem offDiagComplexMeasure_apply_eq_scalarMeasure (E : ProjectionValuedMeasure H)
    (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagComplexMeasure E x y S = scalarMeasure E x y S :=
  offDiagComplexMeasure_apply E x y hS

/-- The scalar PVM measure of ∅ is zero. -/
theorem scalarPVMMeasure_empty (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMMeasure E x ∅ = 0 :=
  measure_empty

/-- The total mass of the scalar PVM measure is ‖x‖². -/
theorem scalarPVMMeasure_univ (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMMeasure E x univ = ENNReal.ofReal (‖x‖ * ‖x‖) := by
  rw [scalarPVMMeasure_apply E x univ MeasurableSet.univ]
  congr 1
  have : E.proj univ = OrthogonalProjection.id := E.proj_univ
  rw [this]
  simp [OrthogonalProjection.id]

/-- The scalar PVM measure is a finite measure (total mass = ‖x‖² < ∞). -/
instance scalarPVMMeasure_isFiniteMeasure (E : ProjectionValuedMeasure H) (x : H) :
    IsFiniteMeasure (scalarPVMMeasure E x) where
  measure_univ_lt_top := by
    rw [scalarPVMMeasure_univ]
    exact ENNReal.ofReal_lt_top

/-! ### The off-diagonal spectral integral `∫ f dμ_{x,y}`

With `offDiagComplexMeasure` (`μ_{x,y}`) packaged as a literal `ComplexMeasure ℝ`, the
next layer of the off-diagonal arc is the *integral* against it: the off-diagonal
functional calculus `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` for a bounded Borel symbol `f`.

Mathlib's Bochner integral `∫ f ∂μ` is defined against **positive** measures only;
there is no integration theory for complex/vector measures. The honest construction —
and the textbook one (Reed & Simon §VII) — is therefore the **complex polarisation of
four ordinary Bochner integrals** against the four positive diagonal measures
`μ_{x±y}`, `μ_{x±iy}`, mirroring `scalarPVMMeasure_polarization` one level up
(`set ↦ integral`). The keystone `offDiagIntegral_indicator` then certifies that this
polarised integral genuinely *is* `∫ · dμ_{x,y}`: on an indicator `1_S` it returns
`⟨x, E(S) y⟩ = offDiagComplexMeasure E x y S`.

Sesquilinearity in `(x, y)` for a *general* bounded Borel `f` is the genuinely hard
analytic step: `v ↦ ∫ f dμ_v` is a **quadratic** functional (`μ_{c•x} = ‖c‖² μ_x`,
parallelogram), so its polarisation is sesquilinear only via the Jordan–von Neumann
argument / simple-function density (lift the per-band `inner_proj_pair_add` through the
integral). It is proved here at the **grounded** indicator level
(`offDiagIntegral_indicator_add_right`/`_smul_right`/`_conj_symm`); the general-`f` lift
is the named next brick. Charter Layer 1 (in-house spectral theory). -/

/-- The **off-diagonal spectral integral** `∫ f dμ_{x,y}`, defined as the complex
polarisation of the four diagonal Bochner integrals of `f` against the scalar spectral
measures of the shifted states `x ± y`, `x ± i y`:
  `∫ f dμ_{x,y} := (∫ f dμ_{x+y} − ∫ f dμ_{x−y} + (∫ f dμ_{x−iy} − ∫ f dμ_{x+iy})·i) / 4`.

This is the integral the off-diagonal functional calculus `⟨x, f(A) y⟩` is built from.
Because Mathlib integrates only against positive measures, the off-diagonal complex
measure `μ_{x,y}` (= `offDiagComplexMeasure E x y`) is integrated *through* its
polarisation into the four positive diagonal measures, exactly as
`scalarPVMMeasure_polarization` expresses `⟨x, E(S) y⟩` through the four `μ_v(S)`.
Charter Layer 1 (in-house spectral theory). -/
noncomputable def offDiagIntegral (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    ℂ :=
  ((∫ t, f t ∂(scalarPVMMeasure E (x + y))) - (∫ t, f t ∂(scalarPVMMeasure E (x - y)))
      + ((∫ t, f t ∂(scalarPVMMeasure E (x - Complex.I • y)))
          - (∫ t, f t ∂(scalarPVMMeasure E (x + Complex.I • y)))) * Complex.I) / 4

/-- **Keystone: the off-diagonal integral integrates against `μ_{x,y}`.**

On the indicator `1_S` of a measurable band `S`, the off-diagonal spectral integral
returns exactly the off-diagonal expectation `⟨x, E(S) y⟩`:
  `∫ 1_S dμ_{x,y} = ⟨x, E(S) y⟩`.

This certifies that `offDiagIntegral` genuinely *is* `∫ · dμ_{x,y}` — it agrees with the
complex measure `offDiagComplexMeasure` on the indicators the integral is built from.
Each diagonal integral collapses to `(μ_v S).toReal` by `integral_indicator_const`, and
the polarised combination is then exactly `scalarPVMMeasure_polarization`. Charter
Layer 1 (in-house spectral theory). -/
theorem offDiagIntegral_indicator (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y =
    @inner ℂ H _ x ((E.proj S).toClm y) := by
  have hint : ∀ v : H,
      (∫ t, S.indicator (fun _ => (1 : ℂ)) t ∂(scalarPVMMeasure E v))
        = ((scalarPVMMeasure E v S).toReal : ℂ) := by
    intro v
    rw [integral_indicator_const (1 : ℂ) hS, MeasureTheory.measureReal_def]
    show (((scalarPVMMeasure E v) S).toReal • (1 : ℂ)) =
      (((scalarPVMMeasure E v) S).toReal : ℂ)
    simp [RCLike.real_smul_eq_coe_mul]
  simp only [offDiagIntegral, hint]
  exact (scalarPVMMeasure_polarization E x y S hS).symm

/-- The off-diagonal integral on an indicator equals the complex measure
`offDiagComplexMeasure E x y` on that band — the explicit `integral ↔ measure` bridge. -/
theorem offDiagIntegral_indicator_eq_measure (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y =
    offDiagComplexMeasure E x y S := by
  rw [offDiagIntegral_indicator E x y hS, offDiagComplexMeasure_apply E x y hS]

/-- The off-diagonal spectral integral is ℂ-homogeneous in the symbol `f`:
  `∫ (c • f) dμ_{x,y} = c • ∫ f dμ_{x,y}`. Immediate from `integral_smul` on each of the
  four diagonal integrals (no integrability hypothesis needed). -/
theorem offDiagIntegral_smul (E : ProjectionValuedMeasure H) (c : ℂ) (f : ℝ → ℂ)
    (x y : H) :
    offDiagIntegral E (fun t => c • f t) x y = c • offDiagIntegral E f x y := by
  simp only [offDiagIntegral]
  rw [integral_smul c f, integral_smul c f, integral_smul c f, integral_smul c f]
  simp only [smul_eq_mul]
  ring

/-- The off-diagonal spectral integral of the zero symbol is `0`. -/
theorem offDiagIntegral_zero (E : ProjectionValuedMeasure H) (x y : H) :
    offDiagIntegral E (fun _ => (0 : ℂ)) x y = 0 := by
  unfold offDiagIntegral
  simp [integral_zero]

/-- **Additivity in the right state `y`** of the grounded (indicator) off-diagonal
integral — the linear slot. From the keystone + linearity of `E(S)` and of the inner
product's right argument. -/
theorem offDiagIntegral_indicator_add_right (E : ProjectionValuedMeasure H)
    (x y₁ y₂ : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x (y₁ + y₂) =
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₁ +
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₂ := by
  rw [offDiagIntegral_indicator E x (y₁ + y₂) hS, offDiagIntegral_indicator E x y₁ hS,
      offDiagIntegral_indicator E x y₂ hS, map_add, inner_add_right]

/-- **ℂ-homogeneity in the right state `y`** (the linear slot) of the grounded
off-diagonal integral. From the keystone + `map_smul` + `inner_smul_right`. -/
theorem offDiagIntegral_indicator_smul_right (E : ProjectionValuedMeasure H)
    (c : ℂ) (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x (c • y) =
    c • offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y := by
  rw [offDiagIntegral_indicator E x (c • y) hS, offDiagIntegral_indicator E x y hS,
      map_smul, inner_smul_right, smul_eq_mul]

/-- **Hermitian (conjugate) symmetry** of the grounded off-diagonal integral: swapping
the two states conjugates it. The grounded analogue of `inner_proj_conj_symm`; with
linearity in `y` it makes `(x, y) ↦ ∫ 1_S dμ_{x,y}` a Hermitian sesquilinear form. -/
theorem offDiagIntegral_indicator_conj_symm (E : ProjectionValuedMeasure H) (x y : H)
    {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) y x =
    (starRingEnd ℂ) (offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y) := by
  rw [offDiagIntegral_indicator E y x hS, offDiagIntegral_indicator E x y hS]
  exact inner_proj_conj_symm E x y S

/-- **Additivity in the left state `x`** of the grounded off-diagonal integral. From
the keystone + additivity of the inner product's left argument. -/
theorem offDiagIntegral_indicator_add_left (E : ProjectionValuedMeasure H)
    (x₁ x₂ y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) (x₁ + x₂) y =
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x₁ y +
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x₂ y := by
  rw [offDiagIntegral_indicator E (x₁ + x₂) y hS, offDiagIntegral_indicator E x₁ y hS,
      offDiagIntegral_indicator E x₂ y hS, inner_add_left]

/-- **Conjugate-homogeneity in the left state `x`** (the antilinear slot) of the
grounded off-diagonal integral: scaling `x` by `c` scales the form by `conj c`. With
`_add_left`, `_add_right`, `_smul_right` this completes the *sesquilinear* form
`(x, y) ↦ ∫ 1_S dμ_{x,y}` — antilinear in `x`, linear in `y`. -/
theorem offDiagIntegral_indicator_smul_left (E : ProjectionValuedMeasure H)
    (c : ℂ) (x y : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) (c • x) y =
    (starRingEnd ℂ) c • offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y := by
  rw [offDiagIntegral_indicator E (c • x) y hS, offDiagIntegral_indicator E x y hS,
      inner_smul_left, smul_eq_mul]

/-- The scalar spectral measure of a scaled state, **as measures**: `μ_{c•x} = ‖c‖² • μ_x`.
The measure-level form of `scalarPVMMeasure_smul`, obtained by `Measure.ext` from
agreement on every measurable band. Lifts the state-homogeneity from set-values to the
measure itself, so it commutes with the integral. -/
theorem scalarPVMMeasure_smul_measure (E : ProjectionValuedMeasure H) (c : ℂ) (x : H) :
    scalarPVMMeasure E (c • x) =
    (ENNReal.ofReal (‖c‖ * ‖c‖)) • scalarPVMMeasure E x := by
  ext S hS
  rw [Measure.smul_apply, smul_eq_mul, scalarPVMMeasure_smul E c x S hS]

/-- **State-homogeneity of each diagonal integral**: `∫ f dμ_{c•x} = ‖c‖² · ∫ f dμ_x`.
The integral-level lift of `scalarPVMMeasure_smul_measure` (via `integral_smul_measure`).
A building block toward the general-`f` homogeneity of the off-diagonal integral. -/
theorem integral_scalarPVMMeasure_smul (E : ProjectionValuedMeasure H) (c : ℂ) (x : H)
    (f : ℝ → ℂ) :
    ∫ t, f t ∂(scalarPVMMeasure E (c • x)) =
      (‖c‖ * ‖c‖ : ℝ) • ∫ t, f t ∂(scalarPVMMeasure E x) := by
  rw [scalarPVMMeasure_smul_measure E c x, integral_smul_measure]
  congr 1
  exact ENNReal.toReal_ofReal (by positivity)

/-- **Bounded measurable symbols are integrable against every scalar spectral measure.**

Each `scalarPVMMeasure E v` is a finite measure (total mass `‖v‖²`), so any
a.e.-strongly-measurable `f : ℝ → ℂ` bounded by a real constant `C` is integrable
against it. This is the one lemma that discharges the integrability side-conditions of
the whole off-diagonal API (`offDiagIntegral_add`, the integral parallelogram law below)
in a single move for the bounded Borel symbols the functional calculus actually uses.
Charter Layer 1 (in-house spectral theory). -/
theorem scalarPVMMeasure_integrable_of_bounded (E : ProjectionValuedMeasure H) (v : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : AEStronglyMeasurable f (scalarPVMMeasure E v))
    (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Integrable f (scalarPVMMeasure E v) :=
  (integrable_const C).mono' hf_meas (Filter.Eventually.of_forall hf_bdd)

/-- **Parallelogram law for the scalar spectral measure, at the level of measures.**

The measure-level lift of `scalarPVMMeasure_parallelogram`: the set-level identity
`μ_{x+y}(S) + μ_{x-y}(S) = 2 (μ_x(S) + μ_y(S))` holds for the measures themselves,
  `μ_{x+y} + μ_{x-y} = 2 • (μ_x + μ_y)`,
obtained by `Measure.ext` from agreement on every measurable band. This is the additive
(parallelogram) half of the sesquilinearity of `v ↦ μ_v`, now in the form that commutes
with the Bochner integral — the Jordan–von Neumann input the general-symbol off-diagonal
functional calculus consumes. Companion to `scalarPVMMeasure_smul_measure` (the
multiplicative half). Charter Layer 1 (in-house spectral theory). -/
theorem scalarPVMMeasure_parallelogram_measure (E : ProjectionValuedMeasure H) (x y : H) :
    scalarPVMMeasure E (x + y) + scalarPVMMeasure E (x - y) =
    (2 : ENNReal) • (scalarPVMMeasure E x + scalarPVMMeasure E y) := by
  ext S hS
  simp only [Measure.add_apply, Measure.smul_apply, smul_eq_mul]
  exact scalarPVMMeasure_parallelogram E x y S hS

/-- **Parallelogram law for the diagonal spectral integral.**

The integral-level lift of `scalarPVMMeasure_parallelogram_measure`: for `f` integrable
against each of the four measures involved,
  `∫ f dμ_{x+y} + ∫ f dμ_{x-y} = 2 (∫ f dμ_x + ∫ f dμ_y)`.
Combine the two left integrals into `∫ f d(μ_{x+y} + μ_{x-y})` (`integral_add_measure`),
rewrite the measure by the parallelogram law, push the `2` through `integral_smul_measure`,
and split the right integral back. This is the precise Jordan–von Neumann hypothesis the
general-`f` off-diagonal sesquilinearity will discharge against (it carries the additive
content the polarisation needs, complementing the quadratic homogeneity
`integral_scalarPVMMeasure_smul`). Charter Layer 1 (in-house spectral theory). -/
theorem integral_scalarPVMMeasure_parallelogram (E : ProjectionValuedMeasure H)
    (x y : H) (f : ℝ → ℂ)
    (h₁ : Integrable f (scalarPVMMeasure E (x + y)))
    (h₂ : Integrable f (scalarPVMMeasure E (x - y)))
    (h₃ : Integrable f (scalarPVMMeasure E x))
    (h₄ : Integrable f (scalarPVMMeasure E y)) :
    (∫ t, f t ∂(scalarPVMMeasure E (x + y))) + (∫ t, f t ∂(scalarPVMMeasure E (x - y))) =
    2 * ((∫ t, f t ∂(scalarPVMMeasure E x)) + (∫ t, f t ∂(scalarPVMMeasure E y))) := by
  rw [← integral_add_measure h₁ h₂, scalarPVMMeasure_parallelogram_measure E x y,
      integral_smul_measure, ← integral_add_measure h₃ h₄, ENNReal.toReal_ofNat]
  -- `integral_smul_measure` yields the `Module ℝ ℂ` (NormedSpace) real-smul, whose
  -- discrimination tree misses the `Algebra`-keyed `Complex.real_smul`/`RCLike` lemmas
  -- (the s665 instance diamond). `two_smul` is `Module`-based, so it matches; both sides
  -- then collapse to `Z + Z` with no coercion dance.
  rw [two_smul (R := ℝ), two_mul]

/-- **Integral parallelogram law for bounded measurable symbols.**

`integral_scalarPVMMeasure_parallelogram` with the four integrability hypotheses discharged
from boundedness (each `scalarPVMMeasure E v` is finite). The usable form for the bounded
Borel symbols of the functional calculus. Charter Layer 1 (in-house spectral theory). -/
theorem integral_scalarPVMMeasure_parallelogram_of_bounded (E : ProjectionValuedMeasure H)
    (x y : H) {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    (∫ t, f t ∂(scalarPVMMeasure E (x + y))) + (∫ t, f t ∂(scalarPVMMeasure E (x - y))) =
    2 * ((∫ t, f t ∂(scalarPVMMeasure E x)) + (∫ t, f t ∂(scalarPVMMeasure E y))) :=
  integral_scalarPVMMeasure_parallelogram E x y f
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)

/-- **Additivity of the off-diagonal spectral integral in the symbol `f`.**
  `∫ (f + g) dμ_{x,y} = ∫ f dμ_{x,y} + ∫ g dμ_{x,y}`, given integrability of `f` and `g`
  against each of the four diagonal measures of the shifted states. (For a *bounded*
  Borel symbol the four hypotheses are automatic — each `scalarPVMMeasure E v` is a
  finite measure.) With `offDiagIntegral_smul`/`_zero`, this makes
  `f ↦ ∫ f dμ_{x,y}` ℂ-linear in the symbol on every integrable class. -/
theorem offDiagIntegral_add (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) (x y : H)
    (hf₁ : Integrable f (scalarPVMMeasure E (x + y)))
    (hg₁ : Integrable g (scalarPVMMeasure E (x + y)))
    (hf₂ : Integrable f (scalarPVMMeasure E (x - y)))
    (hg₂ : Integrable g (scalarPVMMeasure E (x - y)))
    (hf₃ : Integrable f (scalarPVMMeasure E (x - Complex.I • y)))
    (hg₃ : Integrable g (scalarPVMMeasure E (x - Complex.I • y)))
    (hf₄ : Integrable f (scalarPVMMeasure E (x + Complex.I • y)))
    (hg₄ : Integrable g (scalarPVMMeasure E (x + Complex.I • y))) :
    offDiagIntegral E (fun t => f t + g t) x y =
    offDiagIntegral E f x y + offDiagIntegral E g x y := by
  simp only [offDiagIntegral]
  rw [integral_add hf₁ hg₁, integral_add hf₂ hg₂, integral_add hf₃ hg₃,
      integral_add hf₄ hg₄]
  ring

/-- **Subtractivity of the off-diagonal spectral integral in the symbol `f`.**
  `∫ (f − g) dμ_{x,y} = ∫ f dμ_{x,y} − ∫ g dμ_{x,y}`, under the same four-fold
  integrability as `offDiagIntegral_add`. -/
theorem offDiagIntegral_sub (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) (x y : H)
    (hf₁ : Integrable f (scalarPVMMeasure E (x + y)))
    (hg₁ : Integrable g (scalarPVMMeasure E (x + y)))
    (hf₂ : Integrable f (scalarPVMMeasure E (x - y)))
    (hg₂ : Integrable g (scalarPVMMeasure E (x - y)))
    (hf₃ : Integrable f (scalarPVMMeasure E (x - Complex.I • y)))
    (hg₃ : Integrable g (scalarPVMMeasure E (x - Complex.I • y)))
    (hf₄ : Integrable f (scalarPVMMeasure E (x + Complex.I • y)))
    (hg₄ : Integrable g (scalarPVMMeasure E (x + Complex.I • y))) :
    offDiagIntegral E (fun t => f t - g t) x y =
    offDiagIntegral E f x y - offDiagIntegral E g x y := by
  simp only [offDiagIntegral]
  rw [integral_sub hf₁ hg₁, integral_sub hf₂ hg₂, integral_sub hf₃ hg₃,
      integral_sub hf₄ hg₄]
  ring

/-- **Bounded-symbol additivity of the off-diagonal spectral integral.**

`offDiagIntegral_add` specialised to bounded measurable symbols: the eight integrability
side-conditions are discharged automatically — each `scalarPVMMeasure E v` is finite, so a
bounded measurable `f` (resp. `g`) is integrable against all four shifted measures via
`scalarPVMMeasure_integrable_of_bounded`. This is the form the linearity is actually used
in: `f ↦ ∫ f dμ_{x,y}` is ℂ-linear on the bounded Borel symbols of the functional calculus
without carrying eight `Integrable` hypotheses at every call site. Charter Layer 1
(in-house spectral theory). -/
theorem offDiagIntegral_add_of_bounded (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    (x y : H) {Cf Cg : ℝ} (hf_meas : Measurable f) (hg_meas : Measurable g)
    (hf_bdd : ∀ t, ‖f t‖ ≤ Cf) (hg_bdd : ∀ t, ‖g t‖ ≤ Cg) :
    offDiagIntegral E (fun t => f t + g t) x y =
    offDiagIntegral E f x y + offDiagIntegral E g x y :=
  offDiagIntegral_add E f g x y
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)

/-- **Bounded-symbol subtractivity of the off-diagonal spectral integral.**

`offDiagIntegral_sub` for bounded measurable symbols — the subtraction companion of
`offDiagIntegral_add_of_bounded`, completing the ℂ-linearity of `f ↦ ∫ f dμ_{x,y}` on the
bounded Borel symbols without integrability spam. Charter Layer 1 (in-house spectral
theory). -/
theorem offDiagIntegral_sub_of_bounded (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ)
    (x y : H) {Cf Cg : ℝ} (hf_meas : Measurable f) (hg_meas : Measurable g)
    (hf_bdd : ∀ t, ‖f t‖ ≤ Cf) (hg_bdd : ∀ t, ‖g t‖ ≤ Cg) :
    offDiagIntegral E (fun t => f t - g t) x y =
    offDiagIntegral E f x y - offDiagIntegral E g x y :=
  offDiagIntegral_sub E f g x y
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hf_meas.aestronglyMeasurable hf_bdd)
    (scalarPVMMeasure_integrable_of_bounded E _ hg_meas.aestronglyMeasurable hg_bdd)

/-! ### General-symbol sesquilinearity: the additive skeleton (road-001 U3a, s902)

The section header above named the general-`f` lift of
`offDiagIntegral_indicator_add_right`/`_add_left` "the genuinely hard analytic step",
to be reached by "the Jordan–von Neumann argument / simple-function density". It is
neither. There is a **third route**, and it is elementary.

The obstruction was that `v ↦ ∫ f dμ_v` is *quadratic*, so its polarisation is not
visibly additive. But additivity of the polarisation is equivalent to a single identity
among the diagonal measures themselves — and, crucially, that identity has **all six
terms on the correct side of the sign**, so it is an identity between two sums of
*positive* measures:

  `μ_{a+b+c} + μ_{a−c} + μ_{b−c} = μ_{a+b−c} + μ_{a+c} + μ_{b+c}`   (`scalarPVMMeasure_hexagon`)

Positive measures are exactly what `Measure.ext` compares and what
`integral_add_measure` integrates, so the identity lifts to the Bochner integral in one
move (`integral_triple_of_measure_eq`) with no density argument, no Jordan–von Neumann
polarisation theorem, and no approximation of any kind. The set-level content is a
three-vector polarisation identity for squared norms
(`norm_sq_polarization_add`), itself two applications of `norm_add_sq`/`norm_sub_sq`
plus additivity of `⟪·,·⟫` in the left slot.

Signed rearrangement is the whole trick: `∫ f dμ − ∫ f dν` is not an integral against
anything, but `∫ f d(μ + ρ) = ∫ f d(ν + σ)` is a statement Mathlib can hear.

What lands here is the **additive skeleton** of the general-symbol sesquilinear form:
additivity in each slot, vanishing at `0`, oddness in each slot, `i`-homogeneity, and
the norm bound `‖∫ f dμ_{x,y}‖ ≤ C (‖x‖² + ‖y‖²)`. What does **not** land is
`ℝ`-homogeneity — the one place where a genuine limiting argument is still required
(additivity gives `ℚ`-homogeneity; passing to `ℝ` needs continuity of `y ↦ ∫ f dμ_{x,y}`,
for which the bound above is the input and `AddMonoidHom.toRealLinearMap` the exit).
That is the next brick, and it is named honestly rather than assumed here.

Charter Layer 1 (in-house spectral theory). -/

omit [CompleteSpace H] in
/-- **Three-vector polarisation identity for squared norms.**

`‖u+v+w‖² + ‖u−w‖² + ‖v−w‖² = ‖u+v−w‖² + ‖u+w‖² + ‖v+w‖²`.

Equivalently: the real polarisation `(p, q) ↦ (‖p+q‖² − ‖p−q‖²)/4 = Re ⟪p, q⟫` is
additive in its first slot. Rearranged so that *every* term appears with a `+`, which
is what makes the measure-level lift (`scalarPVMMeasure_hexagon`) an identity between
sums of positive measures rather than a signed one. -/
theorem norm_sq_polarization_add (u v w : H) :
    ‖u + v + w‖ ^ 2 + ‖u - w‖ ^ 2 + ‖v - w‖ ^ 2
      = ‖u + v - w‖ ^ 2 + ‖u + w‖ ^ 2 + ‖v + w‖ ^ 2 := by
  have key : ∀ p q : H, ‖p + q‖ ^ 2 - ‖p - q‖ ^ 2 = 4 * RCLike.re (inner ℂ p q) := by
    intro p q
    rw [norm_add_sq (𝕜 := ℂ), norm_sub_sq (𝕜 := ℂ)]; ring
  have h1 := key (u + v) w
  have h2 := key u w
  have h3 := key v w
  have hlin : RCLike.re (inner ℂ (u + v) w)
      = RCLike.re (inner ℂ u w) + RCLike.re (inner ℂ v w) := by
    rw [inner_add_left]; simp
  linarith

/-- **The diagonal scalar spectral measure is even**: `μ_{−v} = μ_v`.

Immediate from `μ_v(S) = ‖E(S)v‖²`. Small, but load-bearing: it is what lets the single
hexagon identity serve *both* slots of the polarised form (`scalarPVMMeasure_shift_add`
is `scalarPVMMeasure_hexagon` read through this evenness). -/
theorem scalarPVMMeasure_neg (E : ProjectionValuedMeasure H) (v : H) :
    scalarPVMMeasure E (-v) = scalarPVMMeasure E v := by
  ext S hS
  simp only [scalarPVMMeasure_apply E _ S hS, map_neg, norm_neg]

/-- **The hexagon identity for the diagonal scalar spectral measures.**

  `μ_{a+b+c} + μ_{a−c} + μ_{b−c} = μ_{a+b−c} + μ_{a+c} + μ_{b+c}`,

an equality of **positive** measures, proved by `Measure.ext` from
`norm_sq_polarization_add` applied to `E(S)a, E(S)b, E(S)c`.

This is the whole additive content of general-symbol sesquilinearity, in the one form
the Bochner integral can consume: both sides are sums of positive measures, so
`integral_add_measure` splits them (`integral_triple_of_measure_eq`) and the signed
polarisation identity falls out afterwards, in ℂ, where subtraction is free. -/
theorem scalarPVMMeasure_hexagon (E : ProjectionValuedMeasure H) (a b c : H) :
    scalarPVMMeasure E (a + b + c) + scalarPVMMeasure E (a - c)
        + scalarPVMMeasure E (b - c)
      = scalarPVMMeasure E (a + b - c) + scalarPVMMeasure E (a + c)
        + scalarPVMMeasure E (b + c) := by
  ext S hS
  simp only [Measure.add_apply, scalarPVMMeasure_apply E _ S hS]
  have hsq : ∀ z : H, ‖(E.proj S).toClm z‖ * ‖(E.proj S).toClm z‖
      = ‖(E.proj S).toClm z‖ ^ 2 := fun z => (sq _).symm
  simp only [hsq]
  rw [← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_add (by positivity) (by positivity)]
  congr 1
  simp only [map_add, map_sub]
  exact norm_sq_polarization_add ((E.proj S).toClm a) ((E.proj S).toClm b)
    ((E.proj S).toClm c)

/-- **The hexagon identity in the shifted-state form** the *right* slot needs:

  `μ_{x+u+v} + μ_{x−u} + μ_{x−v} = μ_{x−u−v} + μ_{x+u} + μ_{x+v}`.

Same theorem as `scalarPVMMeasure_hexagon`, read through the evenness
`scalarPVMMeasure_neg` (which turns `μ_{u−x}` into `μ_{x−u}`) and commutativity. The
two forms are the two slots of the sesquilinear form; that one lemma covers both is
exactly the statement that `Re ⟪p, q⟫` is symmetric. -/
theorem scalarPVMMeasure_shift_add (E : ProjectionValuedMeasure H) (x u v : H) :
    scalarPVMMeasure E (x + u + v) + scalarPVMMeasure E (x - u)
        + scalarPVMMeasure E (x - v)
      = scalarPVMMeasure E (x - u - v) + scalarPVMMeasure E (x + u)
        + scalarPVMMeasure E (x + v) := by
  have h := scalarPVMMeasure_hexagon E u v x
  have e1 : u + v + x = x + u + v := by abel
  have e2 : u - x = -(x - u) := by abel
  have e3 : v - x = -(x - v) := by abel
  have e4 : u + v - x = -(x - u - v) := by abel
  have e5 : u + x = x + u := by abel
  have e6 : v + x = x + v := by abel
  rw [e1, e2, e3, e4, e5, e6, scalarPVMMeasure_neg, scalarPVMMeasure_neg,
      scalarPVMMeasure_neg] at h
  exact h

/-- **Integrate a positive-measure triple identity.**

Given `μ_p + μ_q + μ_r = μ_{p'} + μ_{q'} + μ_{r'}` and a bounded measurable symbol,
the six Bochner integrals satisfy the same identity. `integral_add_measure` is the only
tool used; it applies precisely because the hypothesis is unsigned. -/
private theorem integral_triple_of_measure_eq {f : ℝ → ℂ} {C : ℝ}
    (E : ProjectionValuedMeasure H) (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    {p q r p' q' r' : H}
    (hm : scalarPVMMeasure E p + scalarPVMMeasure E q + scalarPVMMeasure E r
        = scalarPVMMeasure E p' + scalarPVMMeasure E q' + scalarPVMMeasure E r') :
    (∫ t, f t ∂(scalarPVMMeasure E p)) + (∫ t, f t ∂(scalarPVMMeasure E q))
        + (∫ t, f t ∂(scalarPVMMeasure E r))
      = (∫ t, f t ∂(scalarPVMMeasure E p')) + (∫ t, f t ∂(scalarPVMMeasure E q'))
        + (∫ t, f t ∂(scalarPVMMeasure E r')) := by
  have I : ∀ v : H, Integrable f (scalarPVMMeasure E v) := fun v =>
    scalarPVMMeasure_integrable_of_bounded E v hf_meas.aestronglyMeasurable hf_bdd
  have three : ∀ μ ν ρ : Measure ℝ, Integrable f μ → Integrable f ν → Integrable f ρ →
      (∫ t, f t ∂μ) + (∫ t, f t ∂ν) + (∫ t, f t ∂ρ) = ∫ t, f t ∂(μ + ν + ρ) := by
    intro μ ν ρ h1 h2 h3
    rw [integral_add_measure (h1.add_measure h2) h3, integral_add_measure h1 h2]
  rw [three _ _ _ (I p) (I q) (I r), three _ _ _ (I p') (I q') (I r'), hm]

/-- **Additivity in the right state, for a general bounded measurable symbol.**

  `∫ f dμ_{x, y₁+y₂} = ∫ f dμ_{x, y₁} + ∫ f dμ_{x, y₂}`.

The general-`f` lift of `offDiagIntegral_indicator_add_right`, and the first of the two
results the module header called "the named next brick". The real block of the
polarisation is `scalarPVMMeasure_shift_add` at `(x, y₁, y₂)`; the imaginary block is
the *same lemma* at `(x, −i y₁, −i y₂)`, since `x + (−i y₁) + (−i y₂) = x − i(y₁+y₂)`
carries the four `±i` states onto the four `±` ones. Charter Layer 1. -/
theorem offDiagIntegral_add_right_of_bounded (E : ProjectionValuedMeasure H)
    (x y₁ y₂ : H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f x (y₁ + y₂)
      = offDiagIntegral E f x y₁ + offDiagIntegral E f x y₂ := by
  have hre := integral_triple_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasure_shift_add E x y₁ y₂)
  have him := integral_triple_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasure_shift_add E x (-(Complex.I • y₁)) (-(Complex.I • y₂)))
  have a1 : x + y₁ + y₂ = x + (y₁ + y₂) := by abel
  have a2 : x - y₁ - y₂ = x - (y₁ + y₂) := by abel
  have b1 : x + -(Complex.I • y₁) + -(Complex.I • y₂) = x - Complex.I • (y₁ + y₂) := by
    rw [smul_add]; abel
  have b2 : x - -(Complex.I • y₁) = x + Complex.I • y₁ := by abel
  have b3 : x - -(Complex.I • y₂) = x + Complex.I • y₂ := by abel
  have b4 : x - -(Complex.I • y₁) - -(Complex.I • y₂) = x + Complex.I • (y₁ + y₂) := by
    rw [smul_add]; abel
  have b5 : x + -(Complex.I • y₁) = x - Complex.I • y₁ := by abel
  have b6 : x + -(Complex.I • y₂) = x - Complex.I • y₂ := by abel
  rw [a1, a2] at hre
  rw [b1, b4, b2, b3, b5, b6] at him
  simp only [offDiagIntegral]
  linear_combination hre / 4 + Complex.I * him / 4

/-- **Additivity in the left state, for a general bounded measurable symbol.**

  `∫ f dμ_{x₁+x₂, y} = ∫ f dμ_{x₁, y} + ∫ f dμ_{x₂, y}`.

The general-`f` lift of `offDiagIntegral_indicator_add_left`, and the companion of
`offDiagIntegral_add_right_of_bounded` — this one uses `scalarPVMMeasure_hexagon`
in its native `(a, b, c)` shape, at `c = y` and `c = −i y`. Charter Layer 1. -/
theorem offDiagIntegral_add_left_of_bounded (E : ProjectionValuedMeasure H)
    (x₁ x₂ y : H) {f : ℝ → ℂ} {C : ℝ}
    (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f (x₁ + x₂) y
      = offDiagIntegral E f x₁ y + offDiagIntegral E f x₂ y := by
  have hre := integral_triple_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasure_hexagon E x₁ x₂ y)
  have him := integral_triple_of_measure_eq E hf_meas hf_bdd
    (scalarPVMMeasure_hexagon E x₁ x₂ (-(Complex.I • y)))
  have c1 : x₁ + x₂ + -(Complex.I • y) = x₁ + x₂ - Complex.I • y := by abel
  have c4 : x₁ + x₂ - -(Complex.I • y) = x₁ + x₂ + Complex.I • y := by abel
  have c2 : x₁ - -(Complex.I • y) = x₁ + Complex.I • y := by abel
  have c3 : x₂ - -(Complex.I • y) = x₂ + Complex.I • y := by abel
  have c5 : x₁ + -(Complex.I • y) = x₁ - Complex.I • y := by abel
  have c6 : x₂ + -(Complex.I • y) = x₂ - Complex.I • y := by abel
  rw [c1, c4, c2, c3, c5, c6] at him
  simp only [offDiagIntegral]
  linear_combination hre / 4 + Complex.I * him / 4

/-- The off-diagonal integral vanishes when the right state is `0` — for *any* symbol,
integrable or not, since all four shifted states collapse to `x`. -/
theorem offDiagIntegral_zero_right (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegral E f x 0 = 0 := by
  simp only [offDiagIntegral, add_zero, sub_zero, smul_zero]
  ring

/-- The off-diagonal integral vanishes when the left state is `0` — again for any
symbol; here the four states collapse in pairs `±v`, closed by `scalarPVMMeasure_neg`. -/
theorem offDiagIntegral_zero_left (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (y : H) :
    offDiagIntegral E f 0 y = 0 := by
  simp only [offDiagIntegral, zero_add, zero_sub, scalarPVMMeasure_neg]
  ring

/-- **Oddness in the right state**, for *any* symbol: negating `y` permutes the four
shifted states `x ± y`, `x ∓ i y` in exactly the pattern that negates the polarisation.
No integrability hypothesis — this is an algebraic identity of the definition. -/
theorem offDiagIntegral_neg_right (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (x y : H) :
    offDiagIntegral E f x (-y) = -offDiagIntegral E f x y := by
  have h1 : x + -y = x - y := by abel
  have h2 : x - -y = x + y := by abel
  have h3 : x - Complex.I • -y = x + Complex.I • y := by rw [smul_neg]; abel
  have h4 : x + Complex.I • -y = x - Complex.I • y := by rw [smul_neg]; abel
  simp only [offDiagIntegral, h1, h2, h3, h4]
  ring

/-- **Oddness in the left state**, for any symbol. Same permutation as
`offDiagIntegral_neg_right`, reached through the evenness `scalarPVMMeasure_neg`. -/
theorem offDiagIntegral_neg_left (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (x y : H) :
    offDiagIntegral E f (-x) y = -offDiagIntegral E f x y := by
  have h1 : -x + y = -(x - y) := by abel
  have h2 : -x - y = -(x + y) := by abel
  have h3 : -x - Complex.I • y = -(x + Complex.I • y) := by abel
  have h4 : -x + Complex.I • y = -(x - Complex.I • y) := by abel
  simp only [offDiagIntegral, h1, h2, h3, h4, scalarPVMMeasure_neg]
  ring

/-- **`i`-homogeneity in the right state**, for *any* symbol.

`∫ f dμ_{x, i y} = i · ∫ f dμ_{x, y}`. Free of hypotheses, and the reason the remaining
homogeneity question is only about **real** scalars: `i • (i • y) = −y` rotates the
imaginary block of the polarisation onto the real block and back, so the identity is
pure `ℂ`-arithmetic on the four integrals once `Complex.I_sq` is supplied. -/
theorem offDiagIntegral_I_smul_right (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (x y : H) :
    offDiagIntegral E f x (Complex.I • y) = Complex.I * offDiagIntegral E f x y := by
  have h1 : x - Complex.I • (Complex.I • y) = x + y := by
    rw [smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have h2 : x + Complex.I • (Complex.I • y) = x - y := by
    rw [smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  simp only [offDiagIntegral, h1, h2]
  linear_combination (((∫ t, f t ∂(scalarPVMMeasure E (x + Complex.I • y)))
      - (∫ t, f t ∂(scalarPVMMeasure E (x - Complex.I • y)))) / 4) * Complex.I_sq

/-- The total mass of `μ_v` as a real number: `μ_v(ℝ) = ‖v‖²`. -/
theorem scalarPVMMeasure_real_univ (E : ProjectionValuedMeasure H) (v : H) :
    (scalarPVMMeasure E v).real Set.univ = ‖v‖ ^ 2 := by
  rw [MeasureTheory.measureReal_def, scalarPVMMeasure_univ,
      ENNReal.toReal_ofReal (mul_self_nonneg _)]
  ring

/-- **Each diagonal integral is bounded by `C‖v‖²`** for a symbol bounded by `C`,
because `μ_v` is a finite measure of total mass `‖v‖²`. -/
theorem norm_integral_scalarPVMMeasure_le (E : ProjectionValuedMeasure H) (v : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖∫ t, f t ∂(scalarPVMMeasure E v)‖ ≤ C * ‖v‖ ^ 2 := by
  have := MeasureTheory.norm_integral_le_of_norm_le_const
    (μ := scalarPVMMeasure E v) (f := f) (C := C) (Filter.Eventually.of_forall hf_bdd)
  rwa [scalarPVMMeasure_real_univ] at this

/-- **The bound on the off-diagonal integral**: `‖∫ f dμ_{x,y}‖ ≤ C (‖x‖² + ‖y‖²)`.

The four shifted states have total squared norm `4(‖x‖² + ‖y‖²)` by the parallelogram
law applied twice (once to `x, y` and once to `x, i y`, using `‖i • y‖ = ‖y‖`), so the
quarter-sum of the four `C‖·‖²` bounds is exactly `C(‖x‖² + ‖y‖²)`.

This is a *quadratic* bound, not the sesquilinear `C‖x‖‖y‖` — and deliberately so: the
sesquilinear form is only known additive at this point, and `C‖x‖‖y‖` follows from this
bound by the `t ↦ (t x, y/t)` optimisation **once** homogeneity is available. Stating
the weaker true thing is the point; it is also precisely the input the continuity step
of the ℝ-homogeneity brick consumes. -/
theorem norm_offDiagIntegral_le (E : ProjectionValuedMeasure H) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagIntegral E f x y‖ ≤ C * (‖x‖ ^ 2 + ‖y‖ ^ 2) := by
  have hIy : ‖Complex.I • y‖ = ‖y‖ := by
    rw [norm_smul, Complex.norm_I, one_mul]
  have hb := fun v : H => norm_integral_scalarPVMMeasure_le E v hf_bdd
  have hpar1 := parallelogram_law_with_norm ℂ x y
  have hpar2 := parallelogram_law_with_norm ℂ x (Complex.I • y)
  rw [hIy] at hpar2
  set A := ∫ t, f t ∂(scalarPVMMeasure E (x + y))
  set B := ∫ t, f t ∂(scalarPVMMeasure E (x - y))
  set D := ∫ t, f t ∂(scalarPVMMeasure E (x - Complex.I • y))
  set F := ∫ t, f t ∂(scalarPVMMeasure E (x + Complex.I • y))
  have hstep : ‖(A - B + (D - F) * Complex.I) / 4‖
      ≤ (‖A‖ + ‖B‖ + ‖D‖ + ‖F‖) / 4 := by
    rw [norm_div]
    have h4 : ‖(4 : ℂ)‖ = 4 := by norm_num
    rw [h4]
    gcongr
    calc ‖A - B + (D - F) * Complex.I‖
        ≤ ‖A - B‖ + ‖(D - F) * Complex.I‖ := norm_add_le _ _
      _ ≤ (‖A‖ + ‖B‖) + (‖D‖ + ‖F‖) := by
          gcongr
          · exact norm_sub_le _ _
          · rw [norm_mul, Complex.norm_I, mul_one]; exact norm_sub_le _ _
      _ = ‖A‖ + ‖B‖ + ‖D‖ + ‖F‖ := by ring
  refine le_trans (le_trans (le_of_eq (by rw [offDiagIntegral])) hstep) ?_
  have e1 : C * ‖x + y‖ ^ 2 + C * ‖x - y‖ ^ 2 = C * (2 * (‖x‖ ^ 2 + ‖y‖ ^ 2)) := by
    rw [← mul_add, hpar1]
  have e2 : C * ‖x + Complex.I • y‖ ^ 2 + C * ‖x - Complex.I • y‖ ^ 2
      = C * (2 * (‖x‖ ^ 2 + ‖y‖ ^ 2)) := by
    rw [← mul_add, hpar2]
  linarith [hb (x + y), hb (x - y), hb (x - Complex.I • y), hb (x + Complex.I • y)]

/-- **Consistency of the general-symbol additivity with the grounded one.**

At an indicator the new `offDiagIntegral_add_right_of_bounded` must agree with the
already-landed `offDiagIntegral_indicator_add_right`, which was proved by an entirely
different route (through the keystone and `inner_add_right`, never touching the
diagonal measures). That they agree is a genuine cross-check on the hexagon: the two
proofs share no lemma below `scalarPVMMeasure_polarization`. -/
theorem offDiagIntegral_add_right_indicator_agrees (E : ProjectionValuedMeasure H)
    (x y₁ y₂ : H) {S : Set ℝ} (hS : MeasurableSet S) :
    offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x (y₁ + y₂)
      = offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₁
        + offDiagIntegral E (fun t => S.indicator (fun _ => (1 : ℂ)) t) x y₂ := by
  refine offDiagIntegral_add_right_of_bounded E x y₁ y₂ (C := 1)
    ((measurable_const.indicator hS)) (fun t => ?_)
  by_cases h : t ∈ S <;> simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-! ### General-symbol sesquilinearity: homogeneity, and the form is complete (s902)

The block above closed the *additive* half and named `ℝ`-homogeneity as the one place a
genuine limiting argument is still required. It is required, and it is here — but it is
one paragraph long, not a theory.

`norm_offDiagIntegral_le` is quadratic, so it does not vanish as `y → 0` and cannot give
continuity by itself. Additivity supplies the missing factor: evaluate at `n • y` (still
inside the unit ball when `‖y‖ ≤ 1/n`) and divide by `n`. That is
`norm_offDiagIntegral_le_of_norm_le_inv`, the only limit taken anywhere in the
general-symbol lift. From there `continuous_of_continuousAt_zero` and
`AddMonoidHom.toRealLinearMap` are mechanical, `i`-homogeneity is already free, and
`c = c.re + c.im · i` assembles the two into full `ℂ`-homogeneity.

Both slots are done here, and they are done by the *same* argument run twice, because
`norm_offDiagIntegral_le` is symmetric in `‖x‖` and `‖y‖`. The asymmetry — antilinear on
the left, linear on the right — enters at exactly one place, the sign in
`offDiagIntegral_I_smul_left`, and it enters before any analysis: it is a rearrangement
of four shifted states, not a limit.

Net: `(x, y) ↦ ∫ f dμ_{x,y}` is a **bounded sesquilinear form** for every bounded
measurable `f`. Charter Layer 1 (in-house spectral theory). -/

/-- The right slot of the off-diagonal integral, packaged as an additive
homomorphism `y ↦ ∫ f dμ_{x,y}`. Existence of the bundle is exactly
`offDiagIntegral_add_right_of_bounded`; what it buys is `map_nsmul`, and through it
the `ℕ`-homogeneity that turns the *quadratic* bound `norm_offDiagIntegral_le` into a
*vanishing* one near `0`. -/
noncomputable def offDiagRightHom (E : ProjectionValuedMeasure H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →+ ℂ :=
  AddMonoidHom.mk' (fun y => offDiagIntegral E f x y)
    (fun y₁ y₂ => offDiagIntegral_add_right_of_bounded E x y₁ y₂ hf_meas hf_bdd)

/-- `offDiagRightHom` is the off-diagonal integral, definitionally. -/
theorem offDiagRightHom_apply (E : ProjectionValuedMeasure H) (x y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagRightHom E x f hf_meas hf_bdd y = offDiagIntegral E f x y := rfl

/-- `ℕ`-homogeneity in the right state, free from additivity. -/
theorem offDiagIntegral_nsmul_right (E : ProjectionValuedMeasure H) (x y : H) (n : ℕ)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f x (n • y) = n • offDiagIntegral E f x y :=
  map_nsmul (offDiagRightHom E x f hf_meas hf_bdd) n y

/-- **The estimate that converts a quadratic bound into continuity.**

For `‖w‖ ≤ 1/n`, `‖∫ f dμ_{x,w}‖ ≤ C(‖x‖² + 1)/n`.

The bound `norm_offDiagIntegral_le` does not vanish as `w → 0` — its `C‖x‖²` term is
constant — so it cannot give continuity on its own. Additivity can: evaluate at `n • w`,
which still has norm `≤ 1`, and divide by `n`. This is the standard
"additive + locally bounded ⟹ continuous" argument, and it is the only place in the
whole general-symbol lift where a limit is taken at all. -/
theorem norm_offDiagIntegral_le_of_norm_le_inv (E : ProjectionValuedMeasure H) (x : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (hn : 0 < n) (w : H) (hw : ‖w‖ ≤ 1 / n) :
    ‖offDiagIntegral E f x w‖ ≤ C * (‖x‖ ^ 2 + 1) / n := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hnorm_nsmul : ‖(n : ℕ) • w‖ = n * ‖w‖ := by
    rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul]; simp
  have hnw : ‖(n : ℕ) • w‖ ≤ 1 := by
    rw [hnorm_nsmul]
    calc (n : ℝ) * ‖w‖ ≤ (n : ℝ) * (1 / n) := by gcongr
      _ = 1 := by field_simp
  have hbig := norm_offDiagIntegral_le E x ((n : ℕ) • w) hf_bdd
  rw [offDiagIntegral_nsmul_right E x w n hf_meas hf_bdd] at hbig
  have hns : ‖(n : ℕ) • offDiagIntegral E f x w‖ = n * ‖offDiagIntegral E f x w‖ := by
    rw [nsmul_eq_mul, norm_mul]; simp
  rw [hns] at hbig
  have hsq : C * (‖x‖ ^ 2 + ‖(n : ℕ) • w‖ ^ 2) ≤ C * (‖x‖ ^ 2 + 1) := by
    have h1 : ‖(n : ℕ) • w‖ ^ 2 ≤ 1 := by
      nlinarith [norm_nonneg ((n : ℕ) • w)]
    nlinarith
  rw [le_div_iff₀ hnR]
  linarith

/-- **Continuity in the right state**, from additivity plus the shrinking estimate.
`continuous_of_continuousAt_zero` does the rest: an additive map continuous at `0` is
continuous everywhere. -/
theorem continuous_offDiagIntegral_right (E : ProjectionValuedMeasure H) (x : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Continuous (fun y => offDiagIntegral E f x y) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  refine continuous_of_continuousAt_zero (offDiagRightHom E x f hf_meas hf_bdd) ?_
  show ContinuousAt (fun y => offDiagIntegral E f x y) 0
  rw [ContinuousAt, offDiagIntegral_zero_right, NormedAddGroup.tendsto_nhds_zero]
  intro ε hε
  obtain ⟨n, hn⟩ := exists_nat_gt (C * (‖x‖ ^ 2 + 1) / ε)
  have hnn : (0 : ℝ) ≤ C * (‖x‖ ^ 2 + 1) / ε := by positivity
  have hnR : (0 : ℝ) < n := lt_of_le_of_lt hnn hn
  have hnpos : 0 < n := by exact_mod_cast hnR
  filter_upwards [Metric.ball_mem_nhds (0 : H) (show (0 : ℝ) < 1 / n by positivity)] with w hw
  have hwle : ‖w‖ ≤ 1 / n := by
    have : dist w (0 : H) < 1 / n := hw
    rw [dist_eq_norm, sub_zero] at this
    exact this.le
  calc ‖offDiagIntegral E f x w‖
      ≤ C * (‖x‖ ^ 2 + 1) / n :=
        norm_offDiagIntegral_le_of_norm_le_inv E x hf_meas hf_bdd n hnpos w hwle
    _ < ε := by
        rw [div_lt_iff₀ hnR]
        rw [div_lt_iff₀ hε] at hn
        linarith

/-- **ℝ-homogeneity in the right state** — the brick s902 opened this section by
naming as *not yet landed*. Additivity gives only `ℚ`-homogeneity; `ℝ` needs
continuity, and `AddMonoidHom.toRealLinearMap` is the exit once continuity is in hand. -/
theorem offDiagIntegral_real_smul_right (E : ProjectionValuedMeasure H) (r : ℝ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f x (r • y) = (r : ℂ) * offDiagIntegral E f x y := by
  have hcont : Continuous ⇑(offDiagRightHom E x f hf_meas hf_bdd) :=
    continuous_offDiagIntegral_right E x hf_meas hf_bdd
  have hmap := ((offDiagRightHom E x f hf_meas hf_bdd).toRealLinearMap hcont).map_smul r y
  have hco : ∀ z : H,
      ((offDiagRightHom E x f hf_meas hf_bdd).toRealLinearMap hcont) z
        = offDiagIntegral E f x z := fun _ => rfl
  rw [← hco (r • y), hmap, hco y]
  rw [← Complex.coe_smul, smul_eq_mul]

/-- **ℂ-homogeneity in the right state**: `∫ f dμ_{x, c y} = c ∫ f dμ_{x,y}`.

`c = c.re + c.im · i` splits the scalar into a real part (handled by
`offDiagIntegral_real_smul_right`) and an imaginary part (handled by the
hypothesis-free `offDiagIntegral_I_smul_right`). With
`offDiagIntegral_add_right_of_bounded` this completes **linearity in the right slot**
for every bounded measurable symbol. -/
theorem offDiagIntegral_smul_right_of_bounded (E : ProjectionValuedMeasure H) (c : ℂ)
    (x y : H) {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f x (c • y) = c * offDiagIntegral E f x y := by
  have hdec : c • y = (c.re : ℝ) • y + (c.im : ℝ) • (Complex.I • y) := by
    rw [← Complex.coe_smul, ← Complex.coe_smul, smul_smul, ← add_smul, Complex.re_add_im]
  rw [hdec, offDiagIntegral_add_right_of_bounded E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_real_smul_right E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_real_smul_right E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_I_smul_right]
  linear_combination (offDiagIntegral E f x y) * Complex.re_add_im c


/-- **The sesquilinear bound** `‖∫ f dμ_{x,y}‖ ≤ 2C‖x‖‖y‖.

Obtained from the quadratic `norm_offDiagIntegral_le` by the standard rescaling
`y ↦ t y` with `t = ‖x‖/‖y‖` — which is available only now that homogeneity is proved,
and is exactly why the quadratic form was the honest thing to state first.

The constant `2C` is not sharp (the true functional calculus satisfies `‖f‖_∞‖x‖‖y‖`);
`2C` is what this route yields and what a Riesz representation needs. -/
theorem norm_offDiagIntegral_le_mul (E : ProjectionValuedMeasure H) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖offDiagIntegral E f x y‖ ≤ 2 * C * (‖x‖ * ‖y‖) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  rcases eq_or_ne y 0 with rfl | hy
  · rw [offDiagIntegral_zero_right]; simp
  rcases eq_or_ne x 0 with rfl | hx
  · rw [offDiagIntegral_zero_left]; simp
  have hy0 : 0 < ‖y‖ := norm_pos_iff.mpr hy
  have hx0 : 0 < ‖x‖ := norm_pos_iff.mpr hx
  set t : ℝ := ‖x‖ / ‖y‖ with ht_def
  have ht : 0 < t := div_pos hx0 hy0
  have hbd := norm_offDiagIntegral_le E x (t • y) hf_bdd
  rw [offDiagIntegral_real_smul_right E t x y hf_meas hf_bdd, norm_mul,
      Complex.norm_real, Real.norm_eq_abs, abs_of_pos ht] at hbd
  have hty : ‖t • y‖ = ‖x‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_of_pos ht, ht_def]; field_simp
  rw [hty] at hbd
  have key : t * ‖offDiagIntegral E f x y‖ ≤ t * (2 * C * (‖x‖ * ‖y‖)) := by
    have ht_eq : t * (2 * C * (‖x‖ * ‖y‖)) = C * (‖x‖ ^ 2 + ‖x‖ ^ 2) := by
      rw [ht_def]; field_simp; ring
    rw [ht_eq]; exact hbd
  exact le_of_mul_le_mul_left key ht

/-- `μ_{i v} = μ_v`: the diagonal measure is invariant under the phase `i`, since
`‖i‖ = 1`. The companion of `scalarPVMMeasure_neg`, and what makes
`offDiagIntegral_I_smul_left` hypothesis-free. -/
theorem scalarPVMMeasure_I_smul (E : ProjectionValuedMeasure H) (v : H) :
    scalarPVMMeasure E (Complex.I • v) = scalarPVMMeasure E v := by
  ext S hS
  simp only [scalarPVMMeasure_apply E _ S hS, map_smul, norm_smul, Complex.norm_I, one_mul]

/-- **`i`-homogeneity in the left state**, *conjugated*:
`∫ f dμ_{i x, y} = −i ∫ f dμ_{x,y}`.

Free of hypotheses, like its right-slot twin, but the mechanism is different: here the
four shifted states factor as `i • (x ∓ i y)`, `i • (x ∓ y)`, and the phase is then
absorbed by `scalarPVMMeasure_I_smul`. The minus sign is the antilinearity of the form's
first slot, appearing before any analysis is done. -/
theorem offDiagIntegral_I_smul_left (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E f (Complex.I • x) y = -Complex.I * offDiagIntegral E f x y := by
  have e1 : Complex.I • x + y = Complex.I • (x - Complex.I • y) := by
    rw [smul_sub, smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have e2 : Complex.I • x - y = Complex.I • (x + Complex.I • y) := by
    rw [smul_add, smul_smul, Complex.I_mul_I, neg_one_smul]; abel
  have e3 : Complex.I • x - Complex.I • y = Complex.I • (x - y) := (smul_sub _ _ _).symm
  have e4 : Complex.I • x + Complex.I • y = Complex.I • (x + y) := (smul_add _ _ _).symm
  simp only [offDiagIntegral, e1, e2, e3, e4, scalarPVMMeasure_I_smul]
  linear_combination (((∫ t, f t ∂(scalarPVMMeasure E (x - Complex.I • y)))
      - (∫ t, f t ∂(scalarPVMMeasure E (x + Complex.I • y)))) / 4) * Complex.I_sq

/-- The left slot as an additive homomorphism `x ↦ ∫ f dμ_{x,y}`. Mirror of
`offDiagRightHom`; the two slots run the same continuity argument because
`norm_offDiagIntegral_le` is symmetric in `‖x‖` and `‖y‖`. -/
noncomputable def offDiagLeftHom (E : ProjectionValuedMeasure H) (y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →+ ℂ :=
  AddMonoidHom.mk' (fun x => offDiagIntegral E f x y)
    (fun x₁ x₂ => offDiagIntegral_add_left_of_bounded E x₁ x₂ y hf_meas hf_bdd)

/-- The shrinking estimate in the left state. -/
theorem norm_offDiagIntegral_left_le_of_norm_le_inv (E : ProjectionValuedMeasure H) (y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (hn : 0 < n) (w : H) (hw : ‖w‖ ≤ 1 / n) :
    ‖offDiagIntegral E f w y‖ ≤ C * (‖y‖ ^ 2 + 1) / n := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  have hnR : (0 : ℝ) < n := by exact_mod_cast hn
  have hnorm_nsmul : ‖(n : ℕ) • w‖ = n * ‖w‖ := by
    rw [← Nat.cast_smul_eq_nsmul ℝ, norm_smul]; simp
  have hnw : ‖(n : ℕ) • w‖ ≤ 1 := by
    rw [hnorm_nsmul]
    calc (n : ℝ) * ‖w‖ ≤ (n : ℝ) * (1 / n) := by gcongr
      _ = 1 := by field_simp
  have hbig := norm_offDiagIntegral_le E ((n : ℕ) • w) y hf_bdd
  have hns0 : offDiagIntegral E f ((n : ℕ) • w) y = n • offDiagIntegral E f w y :=
    map_nsmul (offDiagLeftHom E y f hf_meas hf_bdd) n w
  rw [hns0] at hbig
  have hns : ‖(n : ℕ) • offDiagIntegral E f w y‖ = n * ‖offDiagIntegral E f w y‖ := by
    rw [nsmul_eq_mul, norm_mul]; simp
  rw [hns] at hbig
  have hsq : C * (‖(n : ℕ) • w‖ ^ 2 + ‖y‖ ^ 2) ≤ C * (‖y‖ ^ 2 + 1) := by
    have h1 : ‖(n : ℕ) • w‖ ^ 2 ≤ 1 := by nlinarith [norm_nonneg ((n : ℕ) • w)]
    nlinarith
  rw [le_div_iff₀ hnR]
  linarith

/-- **Continuity in the left state.** -/
theorem continuous_offDiagIntegral_left (E : ProjectionValuedMeasure H) (y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    Continuous (fun x => offDiagIntegral E f x y) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  refine continuous_of_continuousAt_zero (offDiagLeftHom E y f hf_meas hf_bdd) ?_
  show ContinuousAt (fun x => offDiagIntegral E f x y) 0
  rw [ContinuousAt, offDiagIntegral_zero_left, NormedAddGroup.tendsto_nhds_zero]
  intro ε hε
  obtain ⟨n, hn⟩ := exists_nat_gt (C * (‖y‖ ^ 2 + 1) / ε)
  have hnn : (0 : ℝ) ≤ C * (‖y‖ ^ 2 + 1) / ε := by positivity
  have hnR : (0 : ℝ) < n := lt_of_le_of_lt hnn hn
  have hnpos : 0 < n := by exact_mod_cast hnR
  filter_upwards [Metric.ball_mem_nhds (0 : H) (show (0 : ℝ) < 1 / n by positivity)] with w hw
  have hwle : ‖w‖ ≤ 1 / n := by
    have hd : dist w (0 : H) < 1 / n := hw
    rw [dist_eq_norm, sub_zero] at hd
    exact hd.le
  calc ‖offDiagIntegral E f w y‖
      ≤ C * (‖y‖ ^ 2 + 1) / n :=
        norm_offDiagIntegral_left_le_of_norm_le_inv E y hf_meas hf_bdd n hnpos w hwle
    _ < ε := by
        rw [div_lt_iff₀ hnR]
        rw [div_lt_iff₀ hε] at hn
        linarith

/-- **ℝ-homogeneity in the left state.** Real scalars do not see the conjugation. -/
theorem offDiagIntegral_real_smul_left (E : ProjectionValuedMeasure H) (r : ℝ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f (r • x) y = (r : ℂ) * offDiagIntegral E f x y := by
  have hcont : Continuous ⇑(offDiagLeftHom E y f hf_meas hf_bdd) :=
    continuous_offDiagIntegral_left E y hf_meas hf_bdd
  have hmap := ((offDiagLeftHom E y f hf_meas hf_bdd).toRealLinearMap hcont).map_smul r x
  have hco : ∀ z : H,
      ((offDiagLeftHom E y f hf_meas hf_bdd).toRealLinearMap hcont) z
        = offDiagIntegral E f z y := fun _ => rfl
  rw [← hco (r • x), hmap, hco x]
  rw [← Complex.coe_smul, smul_eq_mul]

/-- **Conjugate-homogeneity in the left state**:
`∫ f dμ_{c x, y} = conj(c) ∫ f dμ_{x,y}`.

With `offDiagIntegral_add_left_of_bounded`, `offDiagIntegral_add_right_of_bounded` and
`offDiagIntegral_smul_right_of_bounded`, this completes the statement that
`(x, y) ↦ ∫ f dμ_{x,y}` is a **bounded sesquilinear form** — antilinear in `x`, linear
in `y`, `‖·‖ ≤ 2C‖x‖‖y‖` — for every bounded measurable symbol `f`, with no appeal to
`stepApprox` and no dependence on either refuted axiom.

That is the full analytic content of the bounded Borel functional calculus; what remains
between here and an operator `H →L[ℂ] H` is Riesz representation, and the indicator law
`∫ 1_S dE = E S` then holds **by construction** through `offDiagIntegral_indicator` —
the very property `integralBounded` was proved to fail
(`integralBounded_not_indicatorCalculus`, s902). -/
theorem offDiagIntegral_conj_smul_left (E : ProjectionValuedMeasure H) (c : ℂ) (x y : H)
    {f : ℝ → ℂ} {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagIntegral E f (c • x) y = (starRingEnd ℂ) c * offDiagIntegral E f x y := by
  have hdec : c • x = (c.re : ℝ) • x + (c.im : ℝ) • (Complex.I • x) := by
    rw [← Complex.coe_smul, ← Complex.coe_smul, smul_smul, ← add_smul, Complex.re_add_im]
  rw [hdec, offDiagIntegral_add_left_of_bounded E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_real_smul_left E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_real_smul_left E _ _ _ hf_meas hf_bdd,
      offDiagIntegral_I_smul_left]
  have hconj : (starRingEnd ℂ) c = (c.re : ℂ) - (c.im : ℂ) * Complex.I := by
    simp [Complex.ext_iff]
  rw [hconj]; ring

/-! ### The bounded Borel functional calculus, constructed (road-001 U3a, s902)

With `(x, y) ↦ ∫ f dμ_{x,y}` known to be a bounded sesquilinear form, the operator is a
Riesz representation away. Mathlib's `InnerProductSpace.continuousLinearMapOfBilin`
takes a bundled `H →L⋆[ℂ] H →L[ℂ] ℂ` to the operator `B♯` with `⟪B♯ x, y⟫ = B x y`; the
adjoint moves it to the slot the functional calculus wants, giving

  `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`.

Every hypothesis of that construction was proved above, and none of it mentions
`stepApprox`. The consequence worth stating plainly: `∫ 1_S dE = E(S)` holds **by
construction** (`pvmBorelOp_indicator`), because the form was built to agree with
`⟨x, E(S) y⟩` on indicators. That is the defining law of a PVM integral, the law
`IndicatorCalculusProperty` names, and the law `integralBounded` was proved to fail
(`integralBounded_not_indicatorCalculus`, s902). Refuted for the old definition, proved
for the new one.

Charter Layer 1 (in-house spectral theory). -/

/-- The form at a fixed left state, bundled as a continuous linear functional
`y ↦ ∫ f dμ_{x,y}`, with operator norm at most `2C‖x‖`. Linearity is
`offDiagIntegral_add_right_of_bounded` + `offDiagIntegral_smul_right_of_bounded`;
continuity is `norm_offDiagIntegral_le_mul`. -/
noncomputable def offDiagRightCLM (E : ProjectionValuedMeasure H) (x : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun y => offDiagIntegral E f x y
      map_add' := fun y₁ y₂ => offDiagIntegral_add_right_of_bounded E x y₁ y₂ hf_meas hf_bdd
      map_smul' := fun c y => by
        simpa [smul_eq_mul] using
          offDiagIntegral_smul_right_of_bounded E c x y hf_meas hf_bdd }
    (2 * C * ‖x‖)
    (fun y => by
      have := norm_offDiagIntegral_le_mul E x y hf_meas hf_bdd
      calc ‖offDiagIntegral E f x y‖ ≤ 2 * C * (‖x‖ * ‖y‖) := this
        _ = 2 * C * ‖x‖ * ‖y‖ := by ring)

/-- `offDiagRightCLM` is the off-diagonal integral, definitionally. -/
theorem offDiagRightCLM_apply (E : ProjectionValuedMeasure H) (x y : H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    offDiagRightCLM E x f hf_meas hf_bdd y = offDiagIntegral E f x y := rfl

/-- **The bounded sesquilinear form `(x, y) ↦ ∫ f dμ_{x,y}`, bundled.**

`H →L⋆[ℂ] H →L[ℂ] ℂ` — conjugate-linear and continuous in `x`, linear and continuous in
`y`, with norm at most `2C`. Every field is one of the lemmas proved above; nothing new
is required. This is the object Riesz representation consumes. -/
noncomputable def offDiagSesq (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →L⋆[ℂ] H →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun x => offDiagRightCLM E x f hf_meas hf_bdd
      map_add' := fun x₁ x₂ => by
        ext y
        exact offDiagIntegral_add_left_of_bounded E x₁ x₂ y hf_meas hf_bdd
      map_smul' := fun c x => by
        ext y
        simpa [smul_eq_mul] using
          offDiagIntegral_conj_smul_left E c x y hf_meas hf_bdd }
    (2 * C)
    (fun x => by
      have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
      refine ContinuousLinearMap.opNorm_le_bound _ (by positivity) (fun y => ?_)
      calc ‖offDiagRightCLM E x f hf_meas hf_bdd y‖
          = ‖offDiagIntegral E f x y‖ := rfl
        _ ≤ 2 * C * (‖x‖ * ‖y‖) := norm_offDiagIntegral_le_mul E x y hf_meas hf_bdd
        _ = 2 * C * ‖x‖ * ‖y‖ := by ring)

/-- **The bounded Borel functional calculus, constructed.** `∫ f dE : H →L[ℂ] H` for
every bounded measurable `f`, defined by Riesz-representing the bounded sesquilinear form
`offDiagSesq` and taking the adjoint so that the *right* slot carries the operator:

  `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`   (`inner_pvmBorelOp`).

This is the honest replacement road-001 U3a exists to produce. It touches `stepApprox`
nowhere, and it is pure kernel: neither refuted axiom appears in its closure. Compare
`integralBounded`, whose body binds a convergence that `stepApprox_convergence_refuted`
(s900) shows to be false, and which `integralBounded_not_indicatorCalculus` (s902) shows
fails the defining law of a PVM integral. Charter Layer 1. -/
noncomputable def pvmBorelOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) : H →L[ℂ] H :=
  ContinuousLinearMap.adjoint
    (InnerProductSpace.continuousLinearMapOfBilin (offDiagSesq E f hf_meas hf_bdd))

/-- **The defining property**: `⟪x, (∫ f dE) y⟫ = ∫ f dμ_{x,y}`. Everything the
calculus is asked to do follows from this identity and the lemmas about
`offDiagIntegral`. -/
theorem inner_pvmBorelOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (x y : H) :
    @inner ℂ H _ x (pvmBorelOp E f hf_meas hf_bdd y) = offDiagIntegral E f x y := by
  rw [pvmBorelOp, ContinuousLinearMap.adjoint_inner_right,
      InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

/-- `‖(∫ f dE) x‖ ≤ 2C‖x‖`, by testing the defining identity at `x = (∫ f dE) y`:
`‖Ty‖² = ⟪Ty, Ty⟫ = ∫ f dμ_{Ty, y}`, which the sesquilinear bound caps at
`2C‖Ty‖‖y‖`. -/
theorem norm_pvmBorelOp_apply_le (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) (y : H) :
    ‖pvmBorelOp E f hf_meas hf_bdd y‖ ≤ 2 * C * ‖y‖ := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  set T := pvmBorelOp E f hf_meas hf_bdd with hT
  rcases eq_or_ne (T y) 0 with h | h
  · rw [h, norm_zero]; positivity
  · have hnz : 0 < ‖T y‖ := norm_pos_iff.mpr h
    have h1 : @inner ℂ H _ (T y) (T y) = offDiagIntegral E f (T y) y :=
      inner_pvmBorelOp E f hf_meas hf_bdd (T y) y
    have h2 : ‖offDiagIntegral E f (T y) y‖ ≤ 2 * C * (‖T y‖ * ‖y‖) :=
      norm_offDiagIntegral_le_mul E (T y) y hf_meas hf_bdd
    have h3 : ‖(@inner ℂ H _ (T y) (T y))‖ = ‖T y‖ ^ 2 := by
      rw [inner_self_eq_norm_sq_to_K]
      simp
    rw [h1] at h3
    nlinarith

/-- The operator-norm form: `‖∫ f dE‖ ≤ 2C`. (Not sharp — the true calculus is
contractive in the sup norm; `2C` is what this route yields.) -/
theorem norm_pvmBorelOp_le (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf_meas : Measurable f) (hf_bdd : ∀ t, ‖f t‖ ≤ C) :
    ‖pvmBorelOp E f hf_meas hf_bdd‖ ≤ 2 * C := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hf_bdd 0)
  exact ContinuousLinearMap.opNorm_le_bound _ (by positivity)
    (fun y => norm_pvmBorelOp_apply_le E f hf_meas hf_bdd y)

/-- `pvmBorelOp` in the signature `integralBounded` uses — bound as an existential
rather than a named constant — so that the two can be compared against the *same*
property. See `PVMIntegration.pvmBorelOpB_isIndicatorCalculus`. -/
noncomputable def pvmBorelOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ C : ℝ, ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) : H →L[ℂ] H :=
  pvmBorelOp E f hf_meas hf_bdd.choose_spec

/-- **The indicator law, proved**: `∫ 1_S dE = E(S)` for every measurable `S`.

Immediate from `inner_pvmBorelOp` and the keystone `offDiagIntegral_indicator`, by
`ext_inner_left` — it holds *by construction*, because the form the operator represents
was built to agree with `⟨x, E(S) y⟩` on indicators in the first place.

This is exactly the property `integralBounded` was proved to FAIL this session
(`integralBounded_not_indicatorCalculus`: at the Dirac PVM on `1/3` with `S = {1/3}` it
is defined, and equal to `0`, while `E {1/3}` is the identity). Refuted for the old
construction, proved for the new one — the both-sides discipline. -/
theorem pvmBorelOp_indicator (E : ProjectionValuedMeasure H) {S : Set ℝ} {C : ℝ}
    (hS : MeasurableSet S)
    (hf_meas : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t))
    (hf_bdd : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C) :
    pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t) hf_meas hf_bdd
      = (E.proj S).toClm := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, offDiagIntegral_indicator E x y hS]

/-! ### What the constructed calculus does (road-001 U3a, s902)

The construction above gives an operator and one identity. This section turns that into
the properties a consumer actually cites — unitality, `*`-linearity in the symbol,
self-adjointness on real symbols, positivity on nonnegative ones — and every one of them
is a two-line consequence of `inner_pvmBorelOp` plus a lemma about `offDiagIntegral`.
That the API is cheap is the point: the analysis was all spent upstream, in the
sesquilinearity.

The load-bearing new fact is `offDiagIntegral_self`: on the diagonal the polarisation
collapses to `∫ f dμ_x`, the Born-rule expectation. Positivity and self-adjointness
follow from it directly, and it is what makes the object physical rather than formal —
`⟪x, (∫ f dE) x⟫` is the expected value of `f` in the state `x`, which is what
`scalarPVMMeasure` was introduced to mean in the first place.

**Not proved here:** multiplicativity, `∫ fg dE = (∫ f dE)(∫ g dE)`. It is the one
`*`-algebra law still owed, it needs a genuinely different argument (the product of two
polarised integrals is not a polarised integral), and no consumer on the current road
requires it. Named rather than assumed. Charter Layer 1. -/

/-- `μ_0 = 0`: the scalar spectral measure of the zero state is the zero measure. -/
theorem scalarPVMMeasure_zero (E : ProjectionValuedMeasure H) :
    scalarPVMMeasure E (0 : H) = 0 := by
  ext S hS
  simp [scalarPVMMeasure_apply E _ S hS]

/-- **The diagonal of the off-diagonal form is the Born-rule expectation.**

  `∫ f dμ_{x,x} = ∫ f dμ_x`.

The polarisation collapses: `x + x = 2x` contributes `‖2‖² = 4` times the diagonal
integral, `x − x = 0` contributes nothing (`scalarPVMMeasure_zero`), and the two
imaginary states `(1 ∓ i)x` have *equal* measures — `‖1 − i‖ = ‖1 + i‖`, by conjugation —
so the imaginary block cancels identically without either value being computed.

This is the identity that makes the constructed calculus a *physical* object rather
than a formal one: `⟪x, (∫ f dE) x⟫` is the expectation of `f` against the Born-rule
probability measure `μ_x`, which is what `scalarPVMMeasure`'s own docstring promises
the measure means. -/
theorem offDiagIntegral_self (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x : H) :
    offDiagIntegral E f x x = ∫ t, f t ∂(scalarPVMMeasure E x) := by
  have e2 : x + x = (2 : ℂ) • x := by
    rw [two_smul]
  have e0 : x - x = (0 : H) := sub_self x
  have em : x - Complex.I • x = ((1 : ℂ) - Complex.I) • x := by
    rw [sub_smul, one_smul]
  have ep : x + Complex.I • x = ((1 : ℂ) + Complex.I) • x := by
    rw [add_smul, one_smul]
  simp only [offDiagIntegral, e2, e0, em, ep, scalarPVMMeasure_zero,
    integral_scalarPVMMeasure_smul, integral_zero_measure]
  have n2 : ‖(2 : ℂ)‖ = 2 := by norm_num
  have nmp : ‖(1 : ℂ) - Complex.I‖ = ‖(1 : ℂ) + Complex.I‖ := by
    have hc : (1 : ℂ) - Complex.I = (starRingEnd ℂ) ((1 : ℂ) + Complex.I) := by
      simp [sub_eq_add_neg]
    rw [hc, RCLike.norm_conj]
  rw [n2, nmp]
  simp only [Complex.real_smul]
  push_cast
  ring

/-- `μ_{c v} = μ_v` for any phase `‖c‖ = 1`. Generalises `scalarPVMMeasure_neg` and
`scalarPVMMeasure_I_smul`; it is what lets the four shifted states of `(y, x)` be
matched to the four of `(x, y)` in `offDiagIntegral_conj_swap`. -/
theorem scalarPVMMeasure_smul_of_norm_one (E : ProjectionValuedMeasure H) {c : ℂ}
    (hc : ‖c‖ = 1) (v : H) :
    scalarPVMMeasure E (c • v) = scalarPVMMeasure E v := by
  rw [scalarPVMMeasure_smul_measure E c v, hc]
  simp

/-- **Hermitian symmetry for a general symbol**:
`∫ conj(f) dμ_{y,x} = conj (∫ f dμ_{x,y})`.

The four shifted states swap into each other under unit phases —
`y − x = (−1)(x − y)`, `y − i x = (−i)(x + i y)`, `y + i x = i(x − i y)` — which
`scalarPVMMeasure_smul_of_norm_one` erases, and `integral_conj` moves the conjugation
through each positive-measure integral. The sign flip on the imaginary block is
`conj i = −i`.

Note the symbol conjugates too: the grounded `offDiagIntegral_indicator_conj_symm`
could leave it alone only because `1_S` is real. -/
theorem offDiagIntegral_conj_swap (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E (fun t => (starRingEnd ℂ) (f t)) y x
      = (starRingEnd ℂ) (offDiagIntegral E f x y) := by
  have hI : ‖Complex.I‖ = 1 := Complex.norm_I
  have hnI : ‖-Complex.I‖ = 1 := by rw [norm_neg]; exact Complex.norm_I
  have hn1 : ‖(-1 : ℂ)‖ = 1 := by norm_num
  have e1 : y + x = x + y := add_comm y x
  have e2 : y - x = (-1 : ℂ) • (x - y) := by
    rw [neg_one_smul]; abel
  have e3 : y - Complex.I • x = (-Complex.I) • (x + Complex.I • y) := by
    rw [smul_add, smul_smul, neg_mul, Complex.I_mul_I, neg_neg, one_smul, neg_smul]
    abel
  have e4 : y + Complex.I • x = Complex.I • (x - Complex.I • y) := by
    rw [smul_sub, smul_smul, Complex.I_mul_I, neg_one_smul, sub_neg_eq_add]
    abel
  have hconj : ∀ v : H, (∫ t, (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E v))
      = (starRingEnd ℂ) (∫ t, f t ∂(scalarPVMMeasure E v)) := fun _ => integral_conj
  have hc4 : (starRingEnd ℂ) (4 : ℂ) = 4 := by simp [Complex.ext_iff]
  simp only [offDiagIntegral, e1, e2, e3, e4,
    scalarPVMMeasure_smul_of_norm_one E hn1, scalarPVMMeasure_smul_of_norm_one E hI,
    scalarPVMMeasure_smul_of_norm_one E hnI, hconj, map_div₀, map_add, map_sub,
    map_mul, Complex.conj_I, hc4]
  ring


/-- `∫ 1 dμ_{x,y} = ⟪x, y⟫`: the constant symbol `1` is `1_ℝ`, and `E(ℝ) = I`. -/
theorem offDiagIntegral_one (E : ProjectionValuedMeasure H) (x y : H) :
    offDiagIntegral E (fun _ => (1 : ℂ)) x y = @inner ℂ H _ x y := by
  have h := offDiagIntegral_indicator E x y (MeasurableSet.univ (α := ℝ))
  simp only [Set.indicator_univ] at h
  rw [h, E.proj_univ]
  rfl

/-- **`∫ 1 dE = I`.** The calculus is unital. -/
theorem pvmBorelOp_one (E : ProjectionValuedMeasure H) {C : ℝ}
    (hm : Measurable (fun _ : ℝ => (1 : ℂ))) (hb : ∀ _t : ℝ, ‖(1 : ℂ)‖ ≤ C) :
    pvmBorelOp E (fun _ => (1 : ℂ)) hm hb = ContinuousLinearMap.id ℂ H := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, offDiagIntegral_one]
  rfl

/-- **The adjoint conjugates the symbol**: `(∫ f dE)* = ∫ conj(f) dE`.

Immediate from `offDiagIntegral_conj_swap` and the defining identity. With
`pvmBorelOp_add` and `pvmBorelOp_const_smul` this makes `f ↦ ∫ f dE` a `*`-linear map;
multiplicativity (`∫ fg dE = (∫ f dE)(∫ g dE)`) is not proved here and is the natural
next brick if a consumer needs the full `*`-homomorphism. -/
theorem adjoint_pvmBorelOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hmc : Measurable (fun t => (starRingEnd ℂ) (f t)))
    (hbc : ∀ t, ‖(starRingEnd ℂ) (f t)‖ ≤ C) :
    ContinuousLinearMap.adjoint (pvmBorelOp E f hm hb)
      = pvmBorelOp E (fun t => (starRingEnd ℂ) (f t)) hmc hbc := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [ContinuousLinearMap.adjoint_inner_right, inner_pvmBorelOp,
      ← inner_conj_symm, inner_pvmBorelOp]
  exact (offDiagIntegral_conj_swap E f y x).symm

/-- **A real symbol gives a self-adjoint operator.** The property the spectral
consumers actually ask for: `stones_theorem_forward_borel`, `spectralGenerator_extends_borel`
and the mass-gap chain all integrate real symbols. -/
theorem pvmBorelOp_isSelfAdjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    IsSelfAdjoint (pvmBorelOp E f hm hb) := by
  rw [ContinuousLinearMap.isSelfAdjoint_iff']
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  have h1 : @inner ℂ H _ x ((ContinuousLinearMap.adjoint (pvmBorelOp E f hm hb)) y)
      = @inner ℂ H _ ((pvmBorelOp E f hm hb) x) y :=
    ContinuousLinearMap.adjoint_inner_right _ x y
  have h2 : @inner ℂ H _ ((pvmBorelOp E f hm hb) x) y
      = (starRingEnd ℂ) (@inner ℂ H _ y ((pvmBorelOp E f hm hb) x)) :=
    (inner_conj_symm _ _).symm
  have h3 := inner_pvmBorelOp E f hm hb y x
  have h4 := offDiagIntegral_conj_swap E f y x
  have hfe : (fun t => (starRingEnd ℂ) (f t)) = f := funext hreal
  rw [h1, h2, h3, ← h4, hfe, inner_pvmBorelOp]

/-- `⟪x, (∫ f dE) x⟫ = ∫ f dμ_x` — the defining identity read on the diagonal,
through `offDiagIntegral_self`. -/
theorem inner_pvmBorelOp_self (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    @inner ℂ H _ x (pvmBorelOp E f hm hb x) = ∫ t, f t ∂(scalarPVMMeasure E x) := by
  rw [inner_pvmBorelOp, offDiagIntegral_self]

/-- The diagonal at a real-valued symbol is a real number. -/
theorem inner_pvmBorelOp_self_ofReal (E : ProjectionValuedMeasure H) (g : ℝ → ℝ) {C : ℝ}
    (hm : Measurable (fun t => ((g t : ℝ) : ℂ))) (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) (x : H) :
    @inner ℂ H _ x (pvmBorelOp E (fun t => ((g t : ℝ) : ℂ)) hm hb x)
      = ((∫ t, g t ∂(scalarPVMMeasure E x) : ℝ) : ℂ) := by
  rw [inner_pvmBorelOp_self]
  exact integral_ofReal

/-- **A nonnegative symbol gives a positive operator**: `0 ≤ Re ⟪x, (∫ g dE) x⟫`.

Because the diagonal *is* an integral against a positive measure
(`offDiagIntegral_self`), positivity is `integral_nonneg` and nothing more. The
mass-gap statements are inequalities of exactly this shape. -/
theorem inner_pvmBorelOp_self_nonneg (E : ProjectionValuedMeasure H) (g : ℝ → ℝ) {C : ℝ}
    (hm : Measurable (fun t => ((g t : ℝ) : ℂ))) (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C)
    (hg : ∀ t, 0 ≤ g t) (x : H) :
    0 ≤ (@inner ℂ H _ x (pvmBorelOp E (fun t => ((g t : ℝ) : ℂ)) hm hb x)).re := by
  rw [inner_pvmBorelOp_self_ofReal, Complex.ofReal_re]
  exact integral_nonneg hg

/-- Additivity in the symbol: `∫ (f + g) dE = ∫ f dE + ∫ g dE`. -/
theorem pvmBorelOp_add (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) {Cf Cg Cs : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hms : Measurable (fun t => f t + g t)) (hbs : ∀ t, ‖f t + g t‖ ≤ Cs) :
    pvmBorelOp E (fun t => f t + g t) hms hbs
      = pvmBorelOp E f hmf hbf + pvmBorelOp E g hmg hbg := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, offDiagIntegral_add_of_bounded E f g x y hmf hmg hbf hbg,
      ContinuousLinearMap.add_apply, inner_add_right, inner_pvmBorelOp, inner_pvmBorelOp]

/-- Homogeneity in the symbol: `∫ (c f) dE = c ∫ f dE`. -/
theorem pvmBorelOp_const_smul (E : ProjectionValuedMeasure H) (c : ℂ) (f : ℝ → ℂ)
    {C Cs : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hms : Measurable (fun t => c • f t)) (hbs : ∀ t, ‖c • f t‖ ≤ Cs) :
    pvmBorelOp E (fun t => c • f t) hms hbs = c • pvmBorelOp E f hm hb := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, ContinuousLinearMap.smul_apply, inner_smul_right,
      inner_pvmBorelOp, offDiagIntegral_smul, smul_eq_mul]

/-! ### The calculus and the spectral projections (road-001 U3a, s902)

Multiplicativity in general — `∫ fg dE = (∫ f dE)(∫ g dE)` — is not proved in this
module, and the previous section says so. The *projection* case is, and it is the case
the physics uses.

The route is worth recording because it is not the obvious one. A diagonal identity is
cheap here (`offDiagIntegral_self` turns `⟪x, T x⟫` into an honest integral against
`μ_x`), and over `ℂ` a diagonal identity is *enough*: `inner_map_self_eq_zero` lifts
`⟪D x, x⟫ = 0` to `D = 0` with no symmetry hypothesis. So the problem is to find a form
of the statement with the same vector in both slots — which `E(S) T E(S)` has and
`E(S) T` does not. Prove the sandwich, then peel a projection off it using
`E(S)E(Sᶜ) = 0`.

`scalarPVMMeasure_proj` is the small fact that makes the sandwich collapse: projecting
the *state* restricts the *measure*, `μ_{E(S)x} = μ_x|_S`. Charter Layer 1. -/

/-- **The scalar measure of a projected state is the restricted measure**:
`μ_{E(S)x} = μ_x|_S`.

`μ_{E(S)x}(T) = ‖E(T)E(S)x‖² = ‖E(S∩T)x‖² = μ_x(T ∩ S)`, which is exactly
`Measure.restrict`. One `Measure.ext` and the multiplicativity of `E` on sets. -/
theorem scalarPVMMeasure_proj (E : ProjectionValuedMeasure H) {S : Set ℝ}
    (hS : MeasurableSet S) (x : H) :
    scalarPVMMeasure E ((E.proj S).toClm x) = (scalarPVMMeasure E x).restrict S := by
  ext T hT
  rw [Measure.restrict_apply hT, scalarPVMMeasure_apply E _ T hT,
      scalarPVMMeasure_apply E x (T ∩ S) (hT.inter hS)]
  have hcomp : (E.proj T).toClm ((E.proj S).toClm x) = (E.proj (T ∩ S)).toClm x := by
    rw [E.proj_inter]; rfl
  rw [hcomp]

/-- `1_S · g = S.indicator g`, so the multiplicative form the consumers want and the
indicator form the integral wants are the same function. -/
theorem indicator_mul_eq (S : Set ℝ) (g : ℝ → ℂ) :
    (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) = S.indicator g := by
  funext t
  by_cases h : t ∈ S <;> simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- **`E(S) (∫ g dE) E(S) = ∫ (1_S g) dE`.**

The first multiplicative law of the constructed calculus, and it costs one diagonal
computation. On the diagonal,
`⟪x, E(S) (∫ g dE) E(S) x⟫ = ⟪E(S)x, (∫ g dE) E(S)x⟫ = ∫ g dμ_{E(S)x}` by
`offDiagIntegral_self` — the projections have moved *into the state*, where
`scalarPVMMeasure_proj` turns them into a restriction and `integral_indicator` into an
indicator. Over `ℂ`, `inner_map_self_eq_zero` lifts a diagonal identity to an operator
identity with no symmetry hypothesis, so the diagonal is all that is needed.

Sandwiching is what makes this cheap: `E(S) T E(S)` is diagonal-friendly in a way that
`E(S) T` is not, because only the sandwich puts the same vector in both slots. -/
theorem pvmBorelOp_proj_sandwich (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S).toClm).comp ((pvmBorelOp E g hm hb).comp ((E.proj S).toClm))
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  set A : H →L[ℂ] H :=
    ((E.proj S).toClm).comp ((pvmBorelOp E g hm hb).comp ((E.proj S).toClm)) with hA
  set B : H →L[ℂ] H :=
    pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs with hB
  have hzero : ∀ x : H, @inner ℂ H _ ((A - B) x) x = 0 := by
    intro x
    have hAx : @inner ℂ H _ (A x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasure E x)) := by
      have h1 : @inner ℂ H _ (A x) x
          = @inner ℂ H _ ((pvmBorelOp E g hm hb) ((E.proj S).toClm x)) ((E.proj S).toClm x) := by
        rw [hA]
        simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
        rw [(E.proj S).self_adjoint]
      rw [h1, ← inner_conj_symm, inner_pvmBorelOp_self,
          scalarPVMMeasure_proj E hS x, ← integral_indicator hS]
    have hBx : @inner ℂ H _ (B x) x
        = (starRingEnd ℂ) (∫ t, S.indicator g t ∂(scalarPVMMeasure E x)) := by
      rw [hB, ← inner_conj_symm, inner_pvmBorelOp_self, indicator_mul_eq]
    rw [ContinuousLinearMap.sub_apply, inner_sub_left, hAx, hBx, sub_self]
  have hlin := (inner_map_self_eq_zero ((A - B).toLinearMap)).mp hzero
  have hv : ∀ v : H, (A - B) v = 0 := fun v => LinearMap.ext_iff.mp hlin v
  ext v
  have hvv := hv v
  rw [ContinuousLinearMap.sub_apply, sub_eq_zero] at hvv
  exact hvv

/-- `E(S) E(Sᶜ) = 0`. -/
theorem proj_mul_compl (E : ProjectionValuedMeasure H) (S : Set ℝ) (v : H) :
    (E.proj S).toClm ((E.proj Sᶜ).toClm v) = 0 := by
  have h := E.proj_inter S Sᶜ
  rw [Set.inter_compl_self, E.proj_empty] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  rw [← this]
  simp [OrthogonalProjection.zero]

/-- `E(S) E(S) = E(S)`. -/
theorem proj_idem (E : ProjectionValuedMeasure H) (S : Set ℝ) (v : H) :
    (E.proj S).toClm ((E.proj S).toClm v) = (E.proj S).toClm v := by
  have h := E.proj_inter S S
  rw [Set.inter_self] at h
  have := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at this
  exact this.symm

/-- Equal symbols give equal operators; the boundedness and measurability witnesses are
`Prop`s and so are irrelevant. Needed because those witnesses' *types* depend on the
symbol, which blocks a plain `rw`. -/
theorem pvmBorelOp_congr (E : ProjectionValuedMeasure H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂)
    {C : ℝ} (m₁ : Measurable f₁) (b₁ : ∀ t, ‖f₁ t‖ ≤ C)
    (m₂ : Measurable f₂) (b₂ : ∀ t, ‖f₂ t‖ ≤ C) :
    pvmBorelOp E f₁ m₁ b₁ = pvmBorelOp E f₂ m₂ b₂ := by
  subst h; rfl

/-- **`E(S) (∫ g dE) = ∫ (1_S g) dE`** — the sandwich with one projection removed.

Split `g = 1_S g + 1_{Sᶜ} g`, so `∫ g dE = A + B` with `A = E(S) T E(S)` and
`B = E(Sᶜ) T E(Sᶜ)` the two sandwiches. Then `E(S) A = A` by idempotence and
`E(S) B = 0` because `E(S) E(Sᶜ) = 0`, and the claim is `E(S)(A + B) = A`.

No orthogonal-complement argument is needed: the two sandwiches already carry their
projections on the outside, which is what makes them annihilate or absorb on contact. -/
theorem pvmBorelOp_proj_left (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S).toClm).comp (pvmBorelOp E g hm hb)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hsplit : (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) = g := by
    funext t
    by_cases h : t ∈ S <;>
      simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]
  have hsS := pvmBorelOp_proj_sandwich E g hm hb hS hms hbs
  have hsC := pvmBorelOp_proj_sandwich E g hm hb hS.compl hmc hbc
  have hTsum : pvmBorelOp E g hm hb
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        + pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc := by
    rw [pvmBorelOp_congr E hsplit.symm hm hb hmsum hbsum]
    exact pvmBorelOp_add E _ _ hms hbs hmc hbc hmsum hbsum
  ext x
  have hAx : pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x
      = (E.proj S).toClm ((pvmBorelOp E g hm hb) ((E.proj S).toClm x)) := by
    conv_lhs => rw [← hsS]
    rfl
  have hBx : pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc x
      = (E.proj Sᶜ).toClm ((pvmBorelOp E g hm hb) ((E.proj Sᶜ).toClm x)) := by
    conv_lhs => rw [← hsC]
    rfl
  have hPA : (E.proj S).toClm
      (pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x := by
    rw [hAx, proj_idem]
  have hPB : (E.proj S).toClm
      (pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc x) = 0 := by
    rw [hBx, proj_mul_compl]
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [hTsum]
  simp only [ContinuousLinearMap.add_apply, map_add, hPA, hPB, add_zero]


/-- `E(Sᶜ) E(S) = 0`, the other order. -/
theorem proj_compl_mul (E : ProjectionValuedMeasure H) (S : Set ℝ) (v : H) :
    (E.proj Sᶜ).toClm ((E.proj S).toClm v) = 0 := by
  have h := E.proj_inter Sᶜ S
  rw [Set.compl_inter_self, E.proj_empty] at h
  have hv := congrArg (fun T : H →L[ℂ] H => T v) h
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply] at hv
  rw [← hv]
  simp [OrthogonalProjection.zero]

/-- **`(∫ g dE) E(S) = ∫ (1_S g) dE`** — the mirror, by the same two-sandwich argument
applied on the other side. -/
theorem pvmBorelOp_proj_right (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    (pvmBorelOp E g hm hb).comp ((E.proj S).toClm)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hsplit : (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) = g := by
    funext t
    by_cases h : t ∈ S <;>
      simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]
  have hsS := pvmBorelOp_proj_sandwich E g hm hb hS hms hbs
  have hsC := pvmBorelOp_proj_sandwich E g hm hb hS.compl hmc hbc
  have hTsum : pvmBorelOp E g hm hb
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        + pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc := by
    rw [pvmBorelOp_congr E hsplit.symm hm hb hmsum hbsum]
    exact pvmBorelOp_add E _ _ hms hbs hmc hbc hmsum hbsum
  ext x
  have hAP : pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs
        ((E.proj S).toClm x)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs x := by
    have h1 : ∀ v : H,
        pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs v
          = (E.proj S).toClm ((pvmBorelOp E g hm hb) ((E.proj S).toClm v)) := by
      intro v
      conv_lhs => rw [← hsS]
      rfl
    rw [h1, h1 x, proj_idem]
  have hBP : pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc
      ((E.proj S).toClm x) = 0 := by
    have h2 : ∀ v : H,
        pvmBorelOp E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) hmc hbc v
          = (E.proj Sᶜ).toClm ((pvmBorelOp E g hm hb) ((E.proj Sᶜ).toClm v)) := by
      intro v
      conv_lhs => rw [← hsC]
      rfl
    rw [h2, proj_compl_mul]
    simp
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [hTsum]
  simp only [ContinuousLinearMap.add_apply, hAP, hBP, add_zero]

/-- **The calculus commutes with every spectral projection**:
`E(S) (∫ g dE) = (∫ g dE) E(S)`.

Both sides equal `∫ (1_S g) dE`. This is the property the mass-gap arguments use: a
statement like "`E((0,Δ)) = 0` forces the operator to vanish on that band" is a
commutation statement, and it now holds for the axiom-free calculus. -/
theorem pvmBorelOp_commutes_proj (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C)
    (hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S).toClm).comp (pvmBorelOp E g hm hb)
      = (pvmBorelOp E g hm hb).comp ((E.proj S).toClm) := by
  rw [pvmBorelOp_proj_left E g hm hb hS hms hbs hmc hbc hmsum hbsum,
      pvmBorelOp_proj_right E g hm hb hS hms hbs hmc hbc hmsum hbsum]

/-! ### The sharp constant, on the symbols that matter (road-001 U3a, s902)

`norm_pvmBorelOp_le` gives `2C`, and the carrier it was meant to replace,
`norm_integralBounded_le` (deleted s905), gave `C`. Those are different theorems, and a replacement
table that lists them as the same is prose with no forcing function behind it.

For *real* symbols the gap closes completely: the operator is self-adjoint, a
self-adjoint operator's norm is its numerical radius, and the numerical radius is
controlled by `offDiagIntegral_self` — the diagonal is `∫ f dμ_x`, capped by `C‖x‖²`.
Real symbols are what the spectral consumers integrate, so on the migration path the
replacement is now exactly as strong as what it replaces.

For a general complex symbol `2C` stands. That is a real gap, and it is recorded rather
than rounded away. Charter Layer 1. -/

/-- **The sharp norm bound, for real symbols**: `‖∫ f dE‖ ≤ C`, no factor of two.

The generic `norm_pvmBorelOp_le` gives `2C`, because the polarisation route bounds the
sesquilinear form through four shifted states. For a *real* symbol the operator is
self-adjoint (`pvmBorelOp_isSelfAdjoint`), and a self-adjoint operator's norm is its
numerical radius (`ContinuousLinearMap.norm_eq_iSup_rayleighQuotient`) — so the bound is
whatever bounds `⟪T x, x⟫`, and that is `∫ f dμ_x` by `offDiagIntegral_self`, capped by
`C·μ_x(ℝ) = C‖x‖²`.

Why this matters for road-001 rather than being a cosmetic improvement: the carrier this
replaced, `norm_integralBounded_le` (deleted s905), stated `‖(∫ f dE) x‖ ≤ C‖x‖`. A migration that
quietly weakened it to `2C‖x‖` would be a migration that breaks a consumer somewhere and
looks like a Lean problem when it does. On real symbols — which is what
`stones_theorem_forward_borel`, `spectralGenerator_extends_borel` and the mass-gap chain integrate —
the replacement is now exactly as strong as the thing it replaces. For a general complex
symbol `2C` stands, and that gap is real and recorded. -/
theorem norm_pvmBorelOp_le_of_real (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    ‖pvmBorelOp E f hm hb‖ ≤ C := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hb 0)
  have hsa : IsSelfAdjoint (pvmBorelOp E f hm hb) :=
    pvmBorelOp_isSelfAdjoint E f hm hb hreal
  rw [ContinuousLinearMap.norm_eq_iSup_rayleighQuotient _ hsa.isSymmetric]
  refine ciSup_le (fun x => ?_)
  rcases eq_or_ne x 0 with rfl | hx
  · simp only [ContinuousLinearMap.rayleighQuotient,
      ContinuousLinearMap.reApplyInnerSelf_apply]
    simpa using hC
  · have hx0 : (0 : ℝ) < ‖x‖ ^ 2 := by positivity
    have hdiag : @inner ℂ H _ ((pvmBorelOp E f hm hb) x) x
        = (starRingEnd ℂ) (∫ t, f t ∂(scalarPVMMeasure E x)) := by
      rw [← inner_conj_symm, inner_pvmBorelOp_self]
    have hle : ‖(∫ t, f t ∂(scalarPVMMeasure E x))‖ ≤ C * ‖x‖ ^ 2 :=
      norm_integral_scalarPVMMeasure_le E x hb
    have hre : |RCLike.re (@inner ℂ H _ ((pvmBorelOp E f hm hb) x) x)| ≤ C * ‖x‖ ^ 2 := by
      rw [hdiag]
      calc |RCLike.re ((starRingEnd ℂ) (∫ t, f t ∂(scalarPVMMeasure E x)))|
          = |RCLike.re (∫ t, f t ∂(scalarPVMMeasure E x))| := by simp
        _ ≤ ‖(∫ t, f t ∂(scalarPVMMeasure E x))‖ := RCLike.abs_re_le_norm _
        _ ≤ C * ‖x‖ ^ 2 := hle
    simp only [ContinuousLinearMap.rayleighQuotient,
      ContinuousLinearMap.reApplyInnerSelf_apply, abs_div, abs_sq]
    rw [div_le_iff₀ hx0]
    exact hre


/-- `‖(∫ f dE) x‖ ≤ C‖x‖` for real `f` — the apply-level form, stated to match
`norm_integralBounded_le` (deleted s905) clause for clause. -/
theorem norm_pvmBorelOp_apply_le_of_real (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) (x : H) :
    ‖(pvmBorelOp E f hm hb) x‖ ≤ C * ‖x‖ :=
  (pvmBorelOp E f hm hb).le_of_opNorm_le (norm_pvmBorelOp_le_of_real E f hm hb hreal) x

/-- **Multiplicativity, when one factor is an indicator**:
`(∫ f dE)(∫ 1_S dE) = ∫ (1_S f) dE`.

`pvmBorelOp_proj_right` read multiplicatively, via `∫ 1_S dE = E(S)`. This is the case a
spectral consumer most often needs, because the other factor is usually a spectral
projection rather than an arbitrary symbol. General multiplicativity was proved later in
this file (`pvmBorelOp_mul`, s902); this docstring called it open until s913. -/
theorem pvmBorelOp_mul_indicator (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C C₁ : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) {S : Set ℝ}
    (hS : MeasurableSet S)
    (hm1 : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t))
    (hb1 : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ C₁)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ C)
    (hmc : Measurable (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * f t))
    (hbc : ∀ t, ‖Sᶜ.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ C)
    (hmsum : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * f t))
    (hbsum : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t
        + Sᶜ.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ C) :
    (pvmBorelOp E f hm hb).comp
        (pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t) hm1 hb1)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) hms hbs := by
  rw [pvmBorelOp_indicator E hS hm1 hb1]
  exact pvmBorelOp_proj_right E f hm hb hS hms hbs hmc hbc hmsum hbsum

/-! ### Bounded convergence for the calculus (road-001 U3a, s902)

Every classical convergence theorem for the Bochner integral applies to `offDiagIntegral`
four times over, because `offDiagIntegral` is a fixed algebraic combination of four
integrals against positive *finite* measures. Dominated convergence is the one worth
landing: it gives the bounded-convergence property of the functional calculus, which is
the engine for approximation arguments, and it costs four lines.

The dominating function is the constant `C`. It is integrable exactly because `μ_v` is a
finite measure — total mass `‖v‖²` — which is the only property of `μ_v` this section
uses. Charter Layer 1. -/

/-- Dominated convergence against a scalar spectral measure. The dominating function is
the *constant* `C`, which is integrable precisely because `μ_v` is finite — the one
property of `μ_v` this whole section rests on. -/
theorem integral_scalarPVMMeasure_tendsto_of_dominated (E : ProjectionValuedMeasure H)
    (v : H) {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) :
    Filter.Tendsto (fun n => ∫ t, g n t ∂(scalarPVMMeasure E v)) Filter.atTop
      (nhds (∫ t, G t ∂(scalarPVMMeasure E v))) := by
  refine tendsto_integral_of_dominated_convergence (fun _ => C)
    (fun n => (hmeas n).aestronglyMeasurable) (integrable_const C)
    (fun n => Filter.Eventually.of_forall (fun t => hbdd n t))
    (Filter.Eventually.of_forall hlim)

/-- **Bounded convergence for the off-diagonal form.** If `g n → G` pointwise with a
uniform bound, then `∫ g n dμ_{x,y} → ∫ G dμ_{x,y}`.

Four applications of dominated convergence and one continuity-of-arithmetic step. It is
cheap for the same structural reason everything in this arc is cheap: `offDiagIntegral`
is a fixed algebraic combination of four integrals against *positive finite* measures,
so every classical convergence theorem applies to it four times over. -/
theorem offDiagIntegral_tendsto_of_dominated (E : ProjectionValuedMeasure H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto (fun n => offDiagIntegral E (g n) x y) Filter.atTop
      (nhds (offDiagIntegral E G x y)) := by
  simp only [offDiagIntegral]
  have h₁ := integral_scalarPVMMeasure_tendsto_of_dominated E (x + y) hmeas hbdd hlim
  have h₂ := integral_scalarPVMMeasure_tendsto_of_dominated E (x - y) hmeas hbdd hlim
  have h₃ := integral_scalarPVMMeasure_tendsto_of_dominated E (x - Complex.I • y)
    hmeas hbdd hlim
  have h₄ := integral_scalarPVMMeasure_tendsto_of_dominated E (x + Complex.I • y)
    hmeas hbdd hlim
  exact (((h₁.sub h₂).add (((h₃.sub h₄)).mul tendsto_const_nhds)).div_const 4)

/-- **Bounded convergence for the constructed calculus (weak form).**

If `g n → G` pointwise with `‖g n‖ ≤ C` uniformly, then `∫ g n dE → ∫ G dE` in the weak
operator topology.

This is the classical bounded-convergence property of a functional calculus, and it is
the engine any future approximation argument runs on — notably general multiplicativity
(`U3a-3`), where the plan is: prove `T_f T_g = T_{fg}` for simple `g`, approximate a
general bounded measurable `g` pointwise and boundedly by simple functions, and pass to
the limit here.

Note what is *not* claimed: convergence in operator norm, or even strong convergence.
Weak is what four applications of dominated convergence give, and weak is what the
limit argument needs; claiming more would require a different proof. -/
theorem pvmBorelOp_tendsto_weak (E : ProjectionValuedMeasure H)
    {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
    (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
    (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
    (hlim : ∀ t, Filter.Tendsto (fun n => g n t) Filter.atTop (nhds (G t))) (x y : H) :
    Filter.Tendsto (fun n => @inner ℂ H _ x ((pvmBorelOp E (g n) (hmeas n) (fun t => hbdd n t)) y))
      Filter.atTop (nhds (@inner ℂ H _ x ((pvmBorelOp E G hmG hbG) y))) := by
  simp only [inner_pvmBorelOp]
  exact offDiagIntegral_tendsto_of_dominated E hmeas hbdd hlim x y

/-! ### Multiplicativity (road-001 U3a-3, s902)

`(∫ f dE)(∫ g dE) = ∫ (g f) dE`, the last `*`-algebra law, and the only result in this
reconstruction that needs an approximation argument.

Why it needs one, when nothing else did: a product of two polarised integrals is not a
polarised integral. Every other property of the calculus followed from an algebraic
identity among the four positive measures — the diagonal `⟪x, T x⟫` is an honest integral
against `μ_x`, and over `ℂ` a diagonal identity is an operator identity — but
`⟪x, T_f T_g x⟫` puts different vectors in the two slots and no sandwich rescues it.

So the classical route is taken, in three named steps: base case at `c·1_S`, induction to
all simple symbols, limit via `SimpleFunc.approxOn` and `pvmBorelOp_tendsto_weak`. The
approximation is used *once*, at the very end, on symbols only — never on operators, and
never as the definition of anything. That is the difference from `stepApprox`, whose
approximation was load-bearing in the definition and false in general.

Charter Layer 1 (in-house spectral theory). -/

private theorem indicator_mul_bound {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C)
    (hb : ∀ t, ‖g t‖ ≤ C) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
  by_cases h : t ∈ S
  · rw [Set.indicator_of_mem h, one_mul]; exact hb t
  · rw [Set.indicator_of_notMem h, zero_mul, norm_zero]; exact hC

private theorem indicator_mul_meas {S : Set ℝ} (hS : MeasurableSet S) {g : ℝ → ℂ}
    (hm : Measurable g) :
    Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) :=
  (measurable_const.indicator hS).mul hm

private theorem indicator_split (S : Set ℝ) (g : ℝ → ℂ) :
    (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t
      + Sᶜ.indicator (fun _ => (1 : ℂ)) t * g t) = g := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- `pvmBorelOp_proj_right` with the complement witnesses derived rather than demanded.
The complement bound needs `0 ≤ C`, which every bound hypothesis carries. -/
theorem pvmBorelOp_proj_right_of (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    (pvmBorelOp E g hm hb).comp ((E.proj S).toClm)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  have hsum := indicator_split S g
  refine pvmBorelOp_proj_right E g hm hb hS hms hbs
    (indicator_mul_meas hS.compl hm) (indicator_mul_bound hC hb) ?_ ?_
  · rw [hsum]; exact hm
  · intro t; rw [congrFun hsum t]; exact hb t

/-- `pvmBorelOp_proj_left`, likewise. -/
theorem pvmBorelOp_proj_left_of (E : ProjectionValuedMeasure H) (g : ℝ → ℂ) {C : ℝ}
    (hm : Measurable g) (hb : ∀ t, ‖g t‖ ≤ C) {S : Set ℝ} (hS : MeasurableSet S)
    (hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t))
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C) :
    ((E.proj S).toClm).comp (pvmBorelOp E g hm hb)
      = pvmBorelOp E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (g 0)) (hb 0)
  have hsum := indicator_split S g
  refine pvmBorelOp_proj_left E g hm hb hS hms hbs
    (indicator_mul_meas hS.compl hm) (indicator_mul_bound hC hb) ?_ ?_
  · rw [hsum]; exact hm
  · intro t; rw [congrFun hsum t]; exact hb t


/-- **Bound-witness independence.** `pvmBorelOp_congr` demands a shared constant `C`;
this does not, because the operator does not depend on `C` at all — `C` appears only
inside `Prop`-valued fields, which proof irrelevance collapses. Needed constantly below,
where the natural bound on a product is `C₁C₂` and the caller supplied something else. -/
theorem pvmBorelOp_congr' (E : ProjectionValuedMeasure H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂)
    {C₁ C₂ : ℝ} (m₁ : Measurable f₁) (b₁ : ∀ t, ‖f₁ t‖ ≤ C₁)
    (m₂ : Measurable f₂) (b₂ : ∀ t, ‖f₂ t‖ ≤ C₂) :
    pvmBorelOp E f₁ m₁ b₁ = pvmBorelOp E f₂ m₂ b₂ := by
  subst h; rfl

private theorem indicator_const_eq_smul (S : Set ℝ) (c : ℂ) :
    (fun t => S.indicator (fun _ => c) t)
      = fun t => c • (S.indicator (fun _ => (1 : ℂ)) t) := by
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

private theorem one_indicator_meas {S : Set ℝ} (hS : MeasurableSet S) :
    Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t) :=
  measurable_const.indicator hS

private theorem one_indicator_bound (S : Set ℝ) (t : ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := by
  by_cases h : t ∈ S <;> simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- **Multiplicativity, base case**: a symbol constant on a measurable set and zero off
it multiplies through the calculus. `c · 1_S` gives `c • E(S)`, the scalar comes out of
the composition, and `pvmBorelOp_proj_right_of` handles the projection. -/
theorem pvmBorelOp_mul_const_indicator (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (c : ℂ) {S : Set ℝ} (hS : MeasurableSet S) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (fun t => S.indicator (fun _ => c) t))
    (hbg : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg)
    (hmp : Measurable (fun t => S.indicator (fun _ => c) t * f t))
    (hbp : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp) :
    (pvmBorelOp E f hmf hbf).comp
        (pvmBorelOp E (fun t => S.indicator (fun _ => c) t) hmg hbg)
      = pvmBorelOp E (fun t => S.indicator (fun _ => c) t * f t) hmp hbp := by
  have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
  -- witnesses for the pieces
  have hm1 := one_indicator_meas hS
  have hb1 := one_indicator_bound S
  have hmsf : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) :=
    indicator_mul_meas hS hmf
  have hbsf : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ Cf :=
    indicator_mul_bound hCf hbf
  have hmcsf : Measurable (fun t => c • (S.indicator (fun _ => (1 : ℂ)) t * f t)) :=
    hmsf.const_smul c
  have hbcsf : ∀ t, ‖c • (S.indicator (fun _ => (1 : ℂ)) t * f t)‖ ≤ ‖c‖ * Cf := by
    intro t
    rw [norm_smul]
    exact mul_le_mul_of_nonneg_left (hbsf t) (norm_nonneg c)
  -- step 1: the left factor is c • E(S)
  have hgc : pvmBorelOp E (fun t => S.indicator (fun _ => c) t) hmg hbg
      = c • ((E.proj S).toClm) := by
    rw [pvmBorelOp_congr' E (indicator_const_eq_smul S c) hmg hbg
      (hm1.const_smul c) (fun t => by
        rw [← congrFun (indicator_const_eq_smul S c) t]; exact hbg t)]
    rw [pvmBorelOp_const_smul E c _ hm1 hb1, pvmBorelOp_indicator E hS hm1 hb1]
  rw [hgc, ContinuousLinearMap.comp_smul, pvmBorelOp_proj_right_of E f hmf hbf hS hmsf hbsf,
      ← pvmBorelOp_const_smul E c _ hmsf hbsf hmcsf hbcsf]
  refine pvmBorelOp_congr' E ?_ hmcsf hbcsf hmp hbp
  funext t
  by_cases h : t ∈ S <;>
    simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]


private theorem simpleFunc_bounded (s : MeasureTheory.SimpleFunc ℝ ℂ) :
    ∃ C : ℝ, ∀ t : ℝ, ‖s t‖ ≤ C := by
  obtain ⟨C, hC⟩ := (s.map (fun z : ℂ => ‖z‖)).exists_forall_le
  exact ⟨C, fun t => hC t⟩

private theorem mul_bound {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

/-- The multiplicativity property, as a predicate on simple symbols. -/
private def MulThrough (E : ProjectionValuedMeasure H)
    (s : MeasureTheory.SimpleFunc ℝ ℂ) : Prop :=
  ∀ (f : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable (⇑s)) (hbg : ∀ t, ‖s t‖ ≤ Cg)
    (hmp : Measurable (fun t => s t * f t)) (hbp : ∀ t, ‖s t * f t‖ ≤ Cp),
    (pvmBorelOp E f hmf hbf).comp (pvmBorelOp E (⇑s) hmg hbg)
      = pvmBorelOp E (fun t => s t * f t) hmp hbp

/-- **Multiplicativity for every simple symbol**, by `SimpleFunc.induction`.

The base case is `pvmBorelOp_mul_const_indicator`; the additive case is
`pvmBorelOp_add` plus distributivity of composition, and does not use the disjointness
of supports that `SimpleFunc.induction` offers. All the length is witness plumbing:
the measurability and bound hypotheses of `pvmBorelOp` mention the symbol, so every
decomposition of the symbol has to be accompanied by a decomposition of its witnesses.
-/
private theorem mulThrough_all (E : ProjectionValuedMeasure H)
    (s : MeasureTheory.SimpleFunc ℝ ℂ) : MulThrough E s := by
  induction s using MeasureTheory.SimpleFunc.induction with
  | @const c S hS =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      have hcoe : ⇑(MeasureTheory.SimpleFunc.piecewise S hS
          (MeasureTheory.SimpleFunc.const ℝ c) (MeasureTheory.SimpleFunc.const ℝ 0))
          = fun t => S.indicator (fun _ => c) t := by
        funext t
        by_cases h : t ∈ S <;>
          simp [MeasureTheory.SimpleFunc.coe_piecewise, Set.piecewise, h,
            Set.indicator_of_mem, Set.indicator_of_notMem]
      have hmg' : Measurable (fun t => S.indicator (fun _ => c) t) := hcoe ▸ hmg
      have hbg' : ∀ t, ‖S.indicator (fun _ => c) t‖ ≤ Cg := by
        intro t; rw [← congrFun hcoe t]; exact hbg t
      have hmp' : Measurable (fun t => S.indicator (fun _ => c) t * f t) := hmg'.mul hmf
      have hbp' : ∀ t, ‖S.indicator (fun _ => c) t * f t‖ ≤ Cp := by
        intro t; rw [← congrFun hcoe t]; exact hbp t
      rw [pvmBorelOp_congr' E hcoe hmg hbg hmg' hbg',
          pvmBorelOp_congr' E (by rw [hcoe] :
            (fun t => (MeasureTheory.SimpleFunc.piecewise S hS
              (MeasureTheory.SimpleFunc.const ℝ c)
              (MeasureTheory.SimpleFunc.const ℝ 0)) t * f t)
              = fun t => S.indicator (fun _ => c) t * f t) hmp hbp hmp' hbp']
      exact pvmBorelOp_mul_const_indicator E f c hS hmf hbf hmg' hbg' hmp' hbp'
  | @add s₁ s₂ _hdisj ih₁ ih₂ =>
      intro f Cf Cg Cp hmf hbf hmg hbg hmp hbp
      have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
      obtain ⟨C₁, hC₁⟩ := simpleFunc_bounded s₁
      obtain ⟨C₂, hC₂⟩ := simpleFunc_bounded s₂
      have hC₁0 : 0 ≤ C₁ := le_trans (norm_nonneg _) (hC₁ 0)
      have hC₂0 : 0 ≤ C₂ := le_trans (norm_nonneg _) (hC₂ 0)
      have hm₁ : Measurable (⇑s₁) := s₁.measurable
      have hm₂ : Measurable (⇑s₂) := s₂.measurable
      have hmp₁ : Measurable (fun t => s₁ t * f t) := hm₁.mul hmf
      have hmp₂ : Measurable (fun t => s₂ t * f t) := hm₂.mul hmf
      have hbp₁ : ∀ t, ‖s₁ t * f t‖ ≤ C₁ * Cf := mul_bound hC₁0 hC₁ hbf
      have hbp₂ : ∀ t, ‖s₂ t * f t‖ ≤ C₂ * Cf := mul_bound hC₂0 hC₂ hbf
      have hcoe : ⇑(s₁ + s₂) = fun t => s₁ t + s₂ t := by
        funext t; simp [MeasureTheory.SimpleFunc.coe_add]
      have hsplit : (fun t => (s₁ + s₂) t * f t)
          = fun t => s₁ t * f t + s₂ t * f t := by
        funext t; rw [congrFun hcoe t]; ring
      have hAdd : pvmBorelOp E (⇑(s₁ + s₂)) hmg hbg
          = pvmBorelOp E (⇑s₁) hm₁ hC₁ + pvmBorelOp E (⇑s₂) hm₂ hC₂ := by
        rw [pvmBorelOp_congr' E hcoe hmg hbg (hm₁.add hm₂)
          (fun t => by rw [← congrFun hcoe t]; exact hbg t)]
        exact pvmBorelOp_add E _ _ hm₁ hC₁ hm₂ hC₂ _ _
      rw [hAdd, ContinuousLinearMap.comp_add,
          ih₁ f hmf hbf hm₁ hC₁ hmp₁ hbp₁, ih₂ f hmf hbf hm₂ hC₂ hmp₂ hbp₂,
          pvmBorelOp_congr' E hsplit hmp hbp (hmp₁.add hmp₂)
            (fun t => by rw [← congrFun hsplit t]; exact hbp t)]
      exact (pvmBorelOp_add E _ _ hmp₁ hbp₁ hmp₂ hbp₂ _ _).symm


/-- **General multiplicativity of the constructed calculus** (road-001 U3a-3):

    (∫ f dE) ∘ (∫ g dE) = ∫ (g · f) dE

for all bounded measurable `f`, `g`. With `pvmBorelOp_add`, `pvmBorelOp_const_smul`,
`adjoint_pvmBorelOp` and `pvmBorelOp_one`, the calculus is now a unital `*`-homomorphism
from the bounded measurable symbols into `H →L[ℂ] H`.

**This is the one place in the whole reconstruction where an approximation argument is
used**, and it is worth being precise about why. Everything else — the sesquilinear
form, the operator, the indicator law, self-adjointness, positivity, commutation with
spectral projections, the sharp norm on real symbols, the Dirac evaluation — came from
algebraic identities among positive measures, with no limit except the one paragraph
buying `ℝ`-homogeneity. A product of two polarised integrals is not a polarised
integral, so the diagonal trick that carried every other property does not reach this
one, and something has to give.

The argument: the property holds for `g = c·1_S` (`pvmBorelOp_mul_const_indicator`),
hence for every simple `g` (`mulThrough_all`, by `SimpleFunc.induction`); Mathlib's
`SimpleFunc.approxOn` approximates a bounded measurable `g` pointwise by simple functions
bounded by `2‖g‖` (`norm_approxOn_y₀_le` with base point `0`); and
`pvmBorelOp_tendsto_weak` passes both sides to the limit — the left one after moving
`∫ f dE` into the other slot with `adjoint_pvmBorelOp`, since only the *right* slot
converges weakly.

Note the order on the right: `∫ (g · f) dE`, not `∫ (f · g) dE`. They are equal
(`ℂ` is commutative) but the proof produces the first, and the composition order
`f ∘ g` is the one that matches. -/
theorem pvmBorelOp_mul (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (pvmBorelOp E f hmf hbf).comp (pvmBorelOp E g hmg hbg)
      = pvmBorelOp E (fun t => g t * f t) hmp hbp := by
  have hCf : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hbf 0)
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants
  set sq : ℕ → MeasureTheory.SimpleFunc ℝ ℂ :=
    fun n => MeasureTheory.SimpleFunc.approxOn g hmg Set.univ 0 (Set.mem_univ 0) n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ 2 * Cg := by
    intro n t
    have h := MeasureTheory.SimpleFunc.norm_approxOn_y₀_le hmg (Set.mem_univ (0 : ℂ)) t n
    simp only [sub_zero] at h
    calc ‖(sq n) t‖ ≤ ‖g t‖ + ‖g t‖ := h
      _ ≤ Cg + Cg := by gcongr <;> exact hbg t
      _ = 2 * Cg := by ring
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) := by
    intro t
    exact MeasureTheory.SimpleFunc.tendsto_approxOn hmg (Set.mem_univ (0 : ℂ)) (by simp)
  -- the products
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ (2 * Cg) * Cf := by
    intro n t
    exact mul_bound (by positivity) (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  -- conj f, for moving T_f to the left slot
  -- widened bounds so the limit theorem sees one constant
  have hbg2 : ∀ t, ‖g t‖ ≤ 2 * Cg := fun t => le_trans (hbg t) (by linarith)
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ (2 * Cg) * Cf := mul_bound (by positivity) hbg2 hbf
  set Tf := pvmBorelOp E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the n-th identity, from the simple-function case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((pvmBorelOp E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((pvmBorelOp E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThrough_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge
  have hL := pvmBorelOp_tendsto_weak E hs_meas hs_bdd hmg hbg2 hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := pvmBorelOp_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [pvmBorelOp_congr' E rfl hmg hbg hmg hbg2,
      pvmBorelOp_congr' E rfl hmp hbp hmp hbp2, hadj, hlimeq]

/-! ### The sharp constant, unconditionally (road-001 U3a-3, s902)

With multiplicativity in hand the factor of two disappears for every symbol, not just
real ones: `‖T x‖² = ⟪x, (T* T) x⟫ = ∫ |f|² dμ_x ≤ C²‖x‖²`.

Three norm bounds now coexist and all three are kept deliberately.
`norm_pvmBorelOp_le` (`2C`) is what the polarisation gives before homogeneity exists,
and the continuity argument that buys homogeneity consumes it — deleting it would make
the development circular. `norm_pvmBorelOp_le_of_real` (`C`, real symbols) goes through
the numerical radius and is independent of multiplicativity. This one is unconditional.
Two independent proofs of the same constant on the overlap is a check, not clutter. -/

/-- **The sharp norm bound, for every bounded measurable symbol**: `‖(∫ f dE) x‖ ≤ C‖x‖`.

Multiplicativity closes the last gap between the reconstruction and the carrier it
replaces. `‖T x‖² = ⟪T x, T x⟫ = ⟪x, (T* T) x⟫`, and `T* T = ∫ (f · conj f) dE` by
`adjoint_pvmBorelOp` and `pvmBorelOp_mul`, so the left side is `∫ |f|² dμ_x`, capped by
`C² μ_x(ℝ) = C²‖x‖²`.

This supersedes `norm_pvmBorelOp_le_of_real`, which got the same constant for real
symbols only. That proof is kept: it runs through the numerical radius rather than
through multiplicativity, so it survives independently of this section, and the two
routes agreeing is a check on both.

`norm_pvmBorelOp_le` (the `2C` version) is also kept — it is the bound available before
homogeneity, and the continuity argument that buys homogeneity consumes it. Removing it
would make this file's own development circular. -/
theorem norm_pvmBorelOp_apply_le_sharp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    ‖(pvmBorelOp E f hm hb) x‖ ≤ C * ‖x‖ := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hb 0)
  have hmc : Measurable (fun t => (starRingEnd ℂ) (f t)) :=
    continuous_star.measurable.comp hm
  have hbc : ∀ t, ‖(starRingEnd ℂ) (f t)‖ ≤ C := by
    intro t; rw [RCLike.norm_conj]; exact hb t
  have hmp : Measurable (fun t => f t * (starRingEnd ℂ) (f t)) := hm.mul hmc
  have hbp : ∀ t, ‖f t * (starRingEnd ℂ) (f t)‖ ≤ C * C := by
    intro t
    rw [norm_mul]
    exact mul_le_mul (hb t) (hbc t) (norm_nonneg _) hC
  set T := pvmBorelOp E f hm hb with hT
  have hadj : ContinuousLinearMap.adjoint T = pvmBorelOp E (fun t => (starRingEnd ℂ) (f t)) hmc hbc :=
    adjoint_pvmBorelOp E f hm hb hmc hbc
  have hmul := pvmBorelOp_mul E (fun t => (starRingEnd ℂ) (f t)) f hmc hbc hm hb hmp hbp
  have hstep : @inner ℂ H _ (T x) (T x)
      = ∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E x) := by
    rw [← ContinuousLinearMap.adjoint_inner_right T x (T x), hadj]
    have : (pvmBorelOp E (fun t => (starRingEnd ℂ) (f t)) hmc hbc) (T x)
        = (pvmBorelOp E (fun t => f t * (starRingEnd ℂ) (f t)) hmp hbp) x := by
      rw [← hmul]; rfl
    rw [this, inner_pvmBorelOp_self]
  have hnormsq : ‖T x‖ ^ 2 = ‖(∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E x))‖ := by
    rw [← hstep, inner_self_eq_norm_sq_to_K]
    simp
  have hle : ‖(∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E x))‖ ≤ (C * C) * ‖x‖ ^ 2 :=
    norm_integral_scalarPVMMeasure_le E x hbp
  have hfinal : ‖T x‖ ^ 2 ≤ (C * ‖x‖) ^ 2 := by
    rw [hnormsq]
    calc ‖(∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E x))‖
        ≤ (C * C) * ‖x‖ ^ 2 := hle
      _ = (C * ‖x‖) ^ 2 := by ring
  nlinarith [norm_nonneg (T x), norm_nonneg x, mul_nonneg hC (norm_nonneg x)]

/-- The operator-norm form: `‖∫ f dE‖ ≤ C`, no hypothesis on the symbol beyond bounded
and measurable. This is `norm_integralBounded_le` (deleted s905, road-001 step B)
exactly, and the reconstruction now
meets it clause for clause on every symbol rather than only on real ones. -/
theorem norm_pvmBorelOp_le_sharp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    ‖pvmBorelOp E f hm hb‖ ≤ C :=
  ContinuousLinearMap.opNorm_le_bound _ (le_trans (norm_nonneg (f 0)) (hb 0))
    (fun x => norm_pvmBorelOp_apply_le_sharp E f hm hb x)


/-! ### The isometry identity (road-001, s902)

The bound `‖(∫ f dE) x‖ ≤ ‖f‖_∞ ‖x‖` is an inequality. The same computation gives an
*equality*, and the equality is what the unbounded calculus needs. -/

/-- **`‖(∫ f dE) x‖² = ∫ ‖f‖² dμ_x`.**

Exactly the computation behind `norm_pvmBorelOp_apply_le_sharp`, stopped one step
earlier: `⟪Tx, Tx⟫ = ⟪x, (T*T) x⟫ = ∫ f·conj f dμ_x = ∫ ‖f‖² dμ_x`, with the last step
`Complex.mul_conj` and `integral_ofReal`. Discarding the cap and keeping the identity
costs nothing and buys much more.

**Why it matters for `U4`.** The predicate migration needs an *unbounded* calculus built
on `pvmBorelOp` — `∫ λ dE` on the domain where it makes sense — and the standard
construction defines it as the limit of the truncations `∫ (tfc f n) dE`. That the
truncations form a Cauchy sequence at `x` is exactly

  `‖(∫ tfc f n dE) x − (∫ tfc f m dE) x‖² = ∫ ‖tfc f n − tfc f m‖² dμ_x → 0`

for `x` with `∫ ‖f‖² dμ_x < ∞`, which is this identity plus dominated convergence. It is
also why multiplicativity was a prerequisite for `U4` rather than a nicety: without
`T*T = ∫ |f|² dE` there is no such formula, only an inequality, and an inequality does
not make a sequence Cauchy. -/
theorem norm_pvmBorelOp_apply_sq (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    ‖(pvmBorelOp E f hm hb) x‖ ^ 2 = ∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
  have hC : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hb 0)
  have hmc : Measurable (fun t => (starRingEnd ℂ) (f t)) :=
    continuous_star.measurable.comp hm
  have hbc : ∀ t, ‖(starRingEnd ℂ) (f t)‖ ≤ C := by
    intro t; rw [RCLike.norm_conj]; exact hb t
  have hmp : Measurable (fun t => f t * (starRingEnd ℂ) (f t)) := hm.mul hmc
  have hbp : ∀ t, ‖f t * (starRingEnd ℂ) (f t)‖ ≤ C * C := by
    intro t
    rw [norm_mul]
    exact mul_le_mul (hb t) (hbc t) (norm_nonneg _) hC
  set T := pvmBorelOp E f hm hb with hT
  have hadj : ContinuousLinearMap.adjoint T
      = pvmBorelOp E (fun t => (starRingEnd ℂ) (f t)) hmc hbc :=
    adjoint_pvmBorelOp E f hm hb hmc hbc
  have hmul := pvmBorelOp_mul E (fun t => (starRingEnd ℂ) (f t)) f hmc hbc hm hb hmp hbp
  have hstep : @inner ℂ H _ (T x) (T x)
      = ∫ t, f t * (starRingEnd ℂ) (f t) ∂(scalarPVMMeasure E x) := by
    rw [← ContinuousLinearMap.adjoint_inner_right T x (T x), hadj]
    have hcomp : (pvmBorelOp E (fun t => (starRingEnd ℂ) (f t)) hmc hbc) (T x)
        = (pvmBorelOp E (fun t => f t * (starRingEnd ℂ) (f t)) hmp hbp) x := by
      rw [← hmul]; rfl
    rw [hcomp, inner_pvmBorelOp_self]
  have hmodulus : (fun t => f t * (starRingEnd ℂ) (f t))
      = fun t => ((‖f t‖ ^ 2 : ℝ) : ℂ) := by
    funext t
    rw [Complex.mul_conj]
    norm_cast
    rw [Complex.normSq_eq_norm_sq]
  rw [hmodulus] at hstep
  have hof : (∫ t, ((‖f t‖ ^ 2 : ℝ) : ℂ) ∂(scalarPVMMeasure E x))
      = ((∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasure E x) : ℝ) : ℂ) := integral_ofReal
  rw [hof] at hstep
  have hlhs : @inner ℂ H _ (T x) (T x) = ((‖T x‖ ^ 2 : ℝ) : ℂ) := by
    rw [inner_self_eq_norm_sq_to_K]
    norm_cast
  rw [hlhs] at hstep
  exact_mod_cast hstep

/-! ### Toward the unbounded calculus: the truncations are Cauchy (road-001 U4, s902)

`U4`, the predicate migration, needs an *unbounded* calculus built on `pvmBorelOp` —
`PVMRepresents` (deleted s905) quantified over `integralUnbounded` (also deleted s905), which was built from
`integralBounded`, so the contamination sits in the **type** and no proof-level repair
reaches it. The standard construction defines the unbounded calculus as the limit of the
truncations `∫ (symTrunc f n) dE`, and this section proves that limit exists.

The whole content is `norm_pvmBorelOp_apply_sq` — the *equality*
`‖(∫ g dE) x‖² = ∫ ‖g‖² dμ_x` — plus a tail estimate. Two truncations above level `N`
differ only where `‖f‖ > N`, and by at most `‖f‖` there, so the squared distance between
them is at most `∫_{‖f‖>N} ‖f‖² dμ_x`, which vanishes by dominated convergence whenever
`‖f‖²` is `μ_x`-integrable.

This is why multiplicativity was a prerequisite for `U4` rather than a convenience:
without `T*T = ∫|f|² dE` there is only an inequality for `‖T x‖`, and an inequality does
not make a sequence Cauchy.

What is **not** here: the domain as a submodule, the operator itself, its closedness and
self-adjointness, and the restatement of `PVMRepresents` (done: `PVMRepresentsBorel`,
s902; the original deleted s905). Those were the rest of `U4`.
Charter Layer 1. -/

/-- Hard truncation of a symbol at level `n`: keep `f` where `‖f‖ ≤ n`, zero elsewhere. -/
noncomputable def symTrunc (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0

theorem symTrunc_measurable {f : ℝ → ℂ} (hf : Measurable f) (n : ℕ) :
    Measurable (symTrunc f n) := by
  unfold symTrunc
  exact Measurable.ite (measurableSet_le hf.norm measurable_const) hf measurable_const

theorem symTrunc_norm_le (f : ℝ → ℂ) (n : ℕ) (t : ℝ) : ‖symTrunc f n t‖ ≤ (n : ℝ) := by
  unfold symTrunc
  split_ifs with h
  · exact h
  · simp

theorem symTrunc_eq_of_le {f : ℝ → ℂ} {n : ℕ} {t : ℝ} (h : ‖f t‖ ≤ (n : ℝ)) :
    symTrunc f n t = f t := if_pos h

/-- The truncations converge pointwise to the symbol: past `n ≥ ‖f t‖` they *are* the
symbol at `t`. Nothing analytic — a hard truncation is eventually the identity at each
point, unlike a domain sampling, which is never exactly the symbol anywhere. -/
theorem symTrunc_tendsto (f : ℝ → ℂ) (t : ℝ) :
    Filter.Tendsto (fun n => symTrunc f n t) Filter.atTop (nhds (f t)) := by
  obtain ⟨N, hN⟩ := exists_nat_ge ‖f t‖
  refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hn => ?_)
  exact symTrunc_eq_of_le (le_trans hN (Nat.cast_le.mpr hn))

/-- Subtraction in the symbol. -/
theorem pvmBorelOp_sub (E : ProjectionValuedMeasure H) (f g : ℝ → ℂ) {Cf Cg Cs : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hms : Measurable (fun t => f t - g t)) (hbs : ∀ t, ‖f t - g t‖ ≤ Cs) :
    pvmBorelOp E (fun t => f t - g t) hms hbs
      = pvmBorelOp E f hmf hbf - pvmBorelOp E g hmg hbg := by
  ext y
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, offDiagIntegral_sub_of_bounded E f g x y hmf hmg hbf hbg,
      ContinuousLinearMap.sub_apply, inner_sub_right, inner_pvmBorelOp, inner_pvmBorelOp]

/-- The tail integral of `‖f‖²` above level `N` vanishes, when `‖f‖²` is integrable. -/
theorem tendsto_tail_integral (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasure E x)) :
    Filter.Tendsto
      (fun N : ℕ => ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t
        ∂(scalarPVMMeasure E x))
      Filter.atTop (nhds 0) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  have hAE : ∀ N : ℕ, AEStronglyMeasurable
      (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      (scalarPVMMeasure E x) := fun N =>
    ((hf.norm.pow_const 2).indicator (hmeasN N)).aestronglyMeasurable
  have hdom : ∀ N : ℕ, ∀ᵐ t ∂(scalarPVMMeasure E x),
      ‖({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t‖ ≤ ‖f t‖ ^ 2 := by
    intro N
    refine Filter.Eventually.of_forall (fun t => ?_)
    by_cases h : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
    · rw [Set.indicator_of_mem h]
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    · rw [Set.indicator_of_notMem h, norm_zero]
      positivity
  have hlim : ∀ᵐ t ∂(scalarPVMMeasure E x), Filter.Tendsto
      (fun N : ℕ => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      Filter.atTop (nhds 0) := by
    refine Filter.Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖f t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have : t ∉ {s : ℝ | (N : ℝ) < ‖f s‖} := by
      simp only [Set.mem_setOf_eq, not_lt]
      exact le_trans hN₀ (Nat.cast_le.mpr hN)
    rw [Set.indicator_of_notMem this]
  have := tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2) hAE hint hdom hlim
  simpa using this


/-- The uniform tail bound: for `n, m ≥ N` the two truncations differ only where
`‖f‖ > N`, and there by at most `‖f‖`. -/
theorem norm_symTrunc_sub_le_of_ge (f : ℝ → ℂ) {N n m : ℕ} (hn : N ≤ n) (hm : N ≤ m)
    (t : ℝ) :
    ‖symTrunc f n t - symTrunc f m t‖
      ≤ {s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖) t := by
  by_cases hN : ‖f t‖ ≤ (N : ℝ)
  · have h1 : ‖f t‖ ≤ (n : ℝ) := le_trans hN (Nat.cast_le.mpr hn)
    have h2 : ‖f t‖ ≤ (m : ℝ) := le_trans hN (Nat.cast_le.mpr hm)
    rw [symTrunc_eq_of_le h1, symTrunc_eq_of_le h2, sub_self, norm_zero]
    exact Set.indicator_apply_nonneg (fun _ => norm_nonneg _)
  · rw [not_le] at hN
    rw [Set.indicator_of_mem (show t ∈ {s : ℝ | (N : ℝ) < ‖f s‖} from hN)]
    unfold symTrunc
    split_ifs <;> simp

/-- **The truncations of any symbol are Cauchy at every state of finite `∫‖f‖² dμ_x`.**

This is the convergence the unbounded calculus is built on, and it is
`norm_pvmBorelOp_apply_sq` plus a tail estimate: the difference of two truncations above
level `N` lives on `{‖f‖ > N}` and is bounded there by `‖f‖`, so its squared norm is at
most the tail integral, which vanishes by dominated convergence. -/
theorem cauchySeq_pvmBorelOp_symTrunc (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasure E x)) :
    CauchySeq (fun n : ℕ => (pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  set tail : ℕ → ℝ := fun N =>
    ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t
      ∂(scalarPVMMeasure E x) with htail
  have htail0 : Filter.Tendsto tail Filter.atTop (nhds 0) :=
    tendsto_tail_integral E f hf x hint
  have htail_nonneg : ∀ N, 0 ≤ tail N := by
    intro N
    refine integral_nonneg (fun t => ?_)
    exact Set.indicator_apply_nonneg (fun _ => by positivity)
  refine cauchySeq_of_le_tendsto_0 (fun N => Real.sqrt (tail N)) (fun n m N hn hm => ?_) ?_
  · -- distance bound
    set Tn := pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
    set Tm := pvmBorelOp E (symTrunc f m) (symTrunc_measurable hf m) (symTrunc_norm_le f m)
    have hmd : Measurable (fun t => symTrunc f n t - symTrunc f m t) :=
      (symTrunc_measurable hf n).sub (symTrunc_measurable hf m)
    have hbd : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ≤ (n : ℝ) + (m : ℝ) := by
      intro t
      calc ‖symTrunc f n t - symTrunc f m t‖
          ≤ ‖symTrunc f n t‖ + ‖symTrunc f m t‖ := norm_sub_le _ _
        _ ≤ (n : ℝ) + (m : ℝ) := by
            gcongr
            · exact symTrunc_norm_le f n t
            · exact symTrunc_norm_le f m t
    have hsub := pvmBorelOp_sub E (symTrunc f n) (symTrunc f m)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)
      (symTrunc_measurable hf m) (symTrunc_norm_le f m) hmd hbd
    have hsq : ‖Tn x - Tm x‖ ^ 2
        = ∫ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
      have := norm_pvmBorelOp_apply_sq E (fun t => symTrunc f n t - symTrunc f m t) hmd hbd x
      rw [← this, hsub]
      rfl
    -- pointwise bound, squared
    have hptwise : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2
        ≤ ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t := by
      intro t
      have h := norm_symTrunc_sub_le_of_ge f hn hm t
      by_cases hmem : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
      · rw [Set.indicator_of_mem hmem] at h ⊢
        exact pow_le_pow_left₀ (norm_nonneg _) h 2
      · rw [Set.indicator_of_notMem hmem] at h ⊢
        have : ‖symTrunc f n t - symTrunc f m t‖ = 0 := le_antisymm h (norm_nonneg _)
        rw [this]; norm_num
    have hint1 : Integrable (fun t => ‖symTrunc f n t - symTrunc f m t‖ ^ 2)
        (scalarPVMMeasure E x) := by
      refine (integrable_const (((n : ℝ) + m) ^ 2)).mono'
        ((hmd.norm.pow_const 2).aestronglyMeasurable)
        (Filter.Eventually.of_forall (fun t => ?_))
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbd t) 2
    have hint2 : Integrable
        (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
        (scalarPVMMeasure E x) := hint.indicator (hmeasN N)
    have hle : ‖Tn x - Tm x‖ ^ 2 ≤ tail N := by
      rw [hsq, htail]
      exact integral_mono hint1 hint2 hptwise
    rw [dist_eq_norm]
    calc ‖Tn x - Tm x‖ = Real.sqrt (‖Tn x - Tm x‖ ^ 2) := (Real.sqrt_sq (norm_nonneg _)).symm
      _ ≤ Real.sqrt (tail N) := Real.sqrt_le_sqrt hle
  · have : Filter.Tendsto (fun N => Real.sqrt (tail N)) Filter.atTop (nhds (Real.sqrt 0)) :=
      (Real.continuous_sqrt.tendsto 0).comp htail0
    simpa using this

/-! ### The unbounded calculus (road-001 U4, s902)

`∫ f dE` for a symbol that need not be bounded, defined on the states where it makes
sense. Three pieces, and each is short because the previous section did the work:

- **the domain** `{x | ∫ ‖f‖² dμ_x < ∞}` is a submodule, because `μ_{x+y} ≤ 2(μ_x + μ_y)`
  (the parallelogram law with the `μ_{x−y}` term dropped — legitimate because these are
  positive measures) and `μ_{c x} = ‖c‖² μ_x`;
- **the operator** is the limit of the truncations, which exists by
  `cauchySeq_pvmBorelOp_symTrunc` and completeness;
- **it extends the bounded calculus**: for a bounded symbol the truncation sequence is
  eventually *constant*, because past `n ≥ C` the truncation IS the symbol.

That last point is the consistency check the construction needed, and it is also the
sharpest statement of what went wrong with `stepApprox`: a hard truncation converges by
becoming its target, a domain sampling never is its target anywhere.

Self-adjointness of this operator for a real measurable symbol is proved in
`BorelGradeUnbounded.lean` (`pvmUnbOperator_isSelfAdjoint`, s913), by transfer from the
Borel-grade `BorelPVM.unbOperatorB_isSelfAdjoint` through `pvmUnbOperator_eq_unbOperatorB`;
closedness follows as a corollary (`UnboundedOperator.IsSelfAdjoint.isClosed`,
`Adjoint.lean`) and is not a separate named theorem. For a non-real symbol neither is stated
anywhere. The restatement of `PVMRepresents` over this operator is `PVMRepresentsBorel`
(s902; the original deleted s905), and since s913 it is one predicate with the clamp tie
`PVMRepresentsC` (`pvmRepresentsC_iff_pvmRepresentsBorel`). Charter Layer 1. -/

/-- `μ_{x+y} ≤ 2(μ_x + μ_y)` — the parallelogram law with the `μ_{x−y}` term dropped,
which is legitimate exactly because these are *positive* measures. This is what makes
the domain below a submodule. -/
theorem scalarPVMMeasure_add_le (E : ProjectionValuedMeasure H) (x y : H) :
    scalarPVMMeasure E (x + y) ≤ (2 : ENNReal) • (scalarPVMMeasure E x + scalarPVMMeasure E y) := by
  rw [← scalarPVMMeasure_parallelogram_measure E x y]
  exact MeasureTheory.Measure.le_add_right le_rfl

/-- **The domain of the unbounded calculus**: the states against whose spectral measure
`‖f‖²` is integrable. -/
noncomputable def pvmUnbDomain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) :
    Submodule ℂ H where
  carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasure E x)}
  zero_mem' := by
    show Integrable _ (scalarPVMMeasure E 0)
    rw [scalarPVMMeasure_zero]
    exact integrable_zero_measure
  add_mem' := by
    intro x y hx hy
    show Integrable _ (scalarPVMMeasure E (x + y))
    refine Integrable.mono_measure ?_ (scalarPVMMeasure_add_le E x y)
    exact ((hx.add_measure hy)).smul_measure (by simp)
  smul_mem' := by
    intro c x hx
    show Integrable _ (scalarPVMMeasure E (c • x))
    rw [scalarPVMMeasure_smul_measure]
    exact hx.smul_measure ENNReal.ofReal_ne_top

theorem mem_pvmUnbDomain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x : H) :
    x ∈ pvmUnbDomain E f ↔ Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasure E x) :=
  Iff.rfl

/-- On the domain the truncation limit exists: Cauchy plus completeness of `H`. -/
theorem exists_tendsto_pvmBorelOp_symTrunc (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ pvmUnbDomain E f) :
    ∃ l : H, Filter.Tendsto
      (fun n : ℕ => (pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) Filter.atTop (nhds l) :=
  cauchySeq_tendsto_of_complete (cauchySeq_pvmBorelOp_symTrunc E f hf x hx)


/-- **The unbounded calculus**: `∫ f dE` at a state, as the limit of its truncations.
Junk (`limUnder` of a non-convergent sequence) off the domain, as usual. -/
noncomputable def pvmUnbOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H) : H :=
  Filter.limUnder Filter.atTop (fun n : ℕ => (pvmBorelOp E (symTrunc f n)
    (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x)

/-- `pvmUnbOp` is the limit it is defined to be, on the domain. -/
theorem tendsto_pvmUnbOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ pvmUnbDomain E f) :
    Filter.Tendsto (fun n : ℕ => (pvmBorelOp E (symTrunc f n)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x) Filter.atTop
      (nhds (pvmUnbOp E f hf x)) := by
  obtain ⟨l, hl⟩ := exists_tendsto_pvmBorelOp_symTrunc E f hf hx
  rw [pvmUnbOp, hl.limUnder_eq]
  exact hl

/-- Additivity on the domain: a limit of additive maps. -/
theorem pvmUnbOp_add (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ pvmUnbDomain E f) (hy : y ∈ pvmUnbDomain E f) :
    pvmUnbOp E f hf (x + y) = pvmUnbOp E f hf x + pvmUnbOp E f hf y := by
  have hxy : x + y ∈ pvmUnbDomain E f := (pvmUnbDomain E f).add_mem hx hy
  refine tendsto_nhds_unique (tendsto_pvmUnbOp E f hf hxy) ?_
  have := (tendsto_pvmUnbOp E f hf hx).add (tendsto_pvmUnbOp E f hf hy)
  simpa using this

/-- Homogeneity on the domain. -/
theorem pvmUnbOp_smul (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (hf : Measurable f)
    (c : ℂ) {x : H} (hx : x ∈ pvmUnbDomain E f) :
    pvmUnbOp E f hf (c • x) = c • pvmUnbOp E f hf x := by
  have hcx : c • x ∈ pvmUnbDomain E f := (pvmUnbDomain E f).smul_mem c hx
  refine tendsto_nhds_unique (tendsto_pvmUnbOp E f hf hcx) ?_
  have := (tendsto_pvmUnbOp E f hf hx).const_smul c
  simpa using this

/-- Every state is in the domain of a bounded symbol. -/
theorem mem_pvmUnbDomain_of_bounded (E : ProjectionValuedMeasure H) {f : ℝ → ℂ} {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) : x ∈ pvmUnbDomain E f := by
  refine (integrable_const (C ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable
    (Filter.Eventually.of_forall (fun t => ?_))
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (hb t) 2

/-- **The unbounded calculus extends the bounded one.** For a bounded symbol the
truncation sequence is eventually constant — past `n ≥ C` the truncation IS the symbol —
so the limit is the bounded operator itself. -/
theorem pvmUnbOp_eq_pvmBorelOp (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    pvmUnbOp E f hf x = (pvmBorelOp E f hf hb) x := by
  obtain ⟨N, hN⟩ := exists_nat_ge C
  refine tendsto_nhds_unique
    (tendsto_pvmUnbOp E f hf (mem_pvmUnbDomain_of_bounded E hf hb x)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hn => ?_)
  have heq : symTrunc f n = f := by
    funext t
    exact symTrunc_eq_of_le (le_trans (hb t) (le_trans hN (Nat.cast_le.mpr hn)))
  rw [pvmBorelOp_congr' E heq (symTrunc_measurable hf n) (symTrunc_norm_le f n) hf hb]

/-! ### The Born rule for the unbounded calculus (road-001 U4, s902)

`⟪x, (∫ f dE) x⟫ = ∫ f dμ_x` on the domain — the identity that makes the unbounded
operator a physical object, and the one every mass-gap statement is an instance of.

The only new ingredient is that `f` is `μ_x`-integrable on the domain, which follows
from `‖a‖ ≤ 1 + ‖a‖²` and the finiteness of `μ_x` — no `Lᵖ` interpolation. After that it
is `inner_pvmBorelOp_self` at each truncation, dominated convergence with `‖f‖` as the
dominating function, and uniqueness of limits. Charter Layer 1. -/

/-- A truncation never exceeds the symbol it truncates. -/
theorem norm_symTrunc_le (f : ℝ → ℂ) (n : ℕ) (t : ℝ) : ‖symTrunc f n t‖ ≤ ‖f t‖ := by
  unfold symTrunc
  split_ifs
  · exact le_rfl
  · simp

/-- On the domain, `f` itself is integrable against `μ_x` — from `‖f‖ ≤ 1 + ‖f‖²` and
the finiteness of `μ_x`, with no Lp interpolation needed. -/
theorem integrable_of_mem_pvmUnbDomain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ pvmUnbDomain E f) :
    Integrable f (scalarPVMMeasure E x) := by
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasure E x) := hx
  have hdom : Integrable (fun t => 1 + ‖f t‖ ^ 2) (scalarPVMMeasure E x) :=
    (integrable_const (1 : ℝ)).add hsq
  have hnorm : Integrable (fun t => ‖f t‖) (scalarPVMMeasure E x) := by
    refine hdom.mono' hf.norm.aestronglyMeasurable
      (Filter.Eventually.of_forall (fun t => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _)]
    nlinarith [norm_nonneg (f t), sq_nonneg (‖f t‖ - 1)]
  exact (integrable_norm_iff hf.aestronglyMeasurable).mp hnorm

/-- **The Born-rule identity for the unbounded calculus**:
`⟪x, (∫ f dE) x⟫ = ∫ f dμ_x` for every state in the domain. -/
theorem inner_pvmUnbOp_self (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ pvmUnbDomain E f) :
    @inner ℂ H _ x (pvmUnbOp E f hf x) = ∫ t, f t ∂(scalarPVMMeasure E x) := by
  have hint : Integrable f (scalarPVMMeasure E x) :=
    integrable_of_mem_pvmUnbDomain E f hf hx
  have hL : Filter.Tendsto (fun n : ℕ => @inner ℂ H _ x
      ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x)) Filter.atTop
      (nhds (@inner ℂ H _ x (pvmUnbOp E f hf x))) :=
    tendsto_const_nhds.inner (tendsto_pvmUnbOp E f hf hx)
  have hR : Filter.Tendsto (fun n : ℕ =>
      ∫ t, symTrunc f n t ∂(scalarPVMMeasure E x)) Filter.atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasure E x))) := by
    refine tendsto_integral_of_dominated_convergence (fun t => ‖f t‖)
      (fun n => (symTrunc_measurable hf n).aestronglyMeasurable)
      ((integrable_norm_iff hf.aestronglyMeasurable).mpr hint)
      (fun n => Filter.Eventually.of_forall (fun t => norm_symTrunc_le f n t))
      (Filter.Eventually.of_forall (fun t => symTrunc_tendsto f t))
  refine tendsto_nhds_unique hL ?_
  have hEq : ∀ n : ℕ, @inner ℂ H _ x
      ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) = ∫ t, symTrunc f n t ∂(scalarPVMMeasure E x) :=
    fun n => inner_pvmBorelOp_self E _ _ _ x
  simpa only [hEq] using hR

/-! ### Symmetry and positivity of the unbounded calculus (road-001 U4, s902)

The two structural properties the spectral consumers actually cite, both obtained by
taking limits of the corresponding bounded statements along the truncations.

A caveat stated rather than glossed: `pvmUnbOp_symmetric` is **symmetry**, not
self-adjointness in the unbounded sense. The latter additionally requires the adjoint's
domain to be no larger than the operator's, which is a genuine further theorem and is not
proved here; it is proved at Borel grade in `BorelGradeUnbounded.lean`
(`BorelPVM.mem_unbDomainB_of_adjoint` + `BorelPVM.unbOperatorB_isSelfAdjoint`, s913) and
transferred to this operator as `pvmUnbOperator_isSelfAdjoint`. Charter Layer 1. -/

/-- Truncating a real symbol leaves it real. -/
theorem symTrunc_conj {f : ℝ → ℂ} (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) (n : ℕ)
    (t : ℝ) : (starRingEnd ℂ) (symTrunc f n t) = symTrunc f n t := by
  unfold symTrunc
  split_ifs
  · exact hreal t
  · simp

/-- **The unbounded calculus is symmetric on a real symbol**:
`⟪(∫ f dE) x, y⟫ = ⟪x, (∫ f dE) y⟫` for `x, y` in the domain.

Each truncation is self-adjoint (`pvmBorelOp_isSelfAdjoint`, since truncating a real
symbol leaves it real), and both sides converge because both states are in the domain.
Symmetry is what the spectral consumers cite; *self-adjointness* in the unbounded sense
additionally requires the adjoint's domain to be no larger, which is not proved in this
file — it is `pvmUnbOperator_isSelfAdjoint` in `BorelGradeUnbounded.lean` (s913). -/
theorem pvmUnbOp_symmetric (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t)
    {x y : H} (hx : x ∈ pvmUnbDomain E f) (hy : y ∈ pvmUnbDomain E f) :
    @inner ℂ H _ (pvmUnbOp E f hf x) y = @inner ℂ H _ x (pvmUnbOp E f hf y) := by
  have hstep : ∀ n : ℕ,
      @inner ℂ H _ ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y
      = @inner ℂ H _ x ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) y) := by
    intro n
    have hsa : IsSelfAdjoint (pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) :=
      pvmBorelOp_isSelfAdjoint E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (symTrunc_conj hreal n)
    have := ContinuousLinearMap.adjoint_inner_left
      (pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) y x
    rw [ContinuousLinearMap.isSelfAdjoint_iff'.mp hsa] at this
    exact this
  have hA : Filter.Tendsto (fun n : ℕ => @inner ℂ H _
      ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) Filter.atTop
      (nhds (@inner ℂ H _ (pvmUnbOp E f hf x) y)) :=
    (tendsto_pvmUnbOp E f hf hx).inner tendsto_const_nhds
  have hB : Filter.Tendsto (fun n : ℕ => @inner ℂ H _
      ((pvmBorelOp E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) Filter.atTop
      (nhds (@inner ℂ H _ x (pvmUnbOp E f hf y))) := by
    simpa only [hstep] using tendsto_const_nhds.inner (tendsto_pvmUnbOp E f hf hy)
  exact tendsto_nhds_unique hA hB


/-- **Positivity of the unbounded calculus on a nonnegative symbol.**

`0 ≤ Re ⟪x, (∫ g dE) x⟫` whenever `g` is real and nonnegative and `x` is in the domain.
This is the shape of every mass-gap inequality, and by `inner_pvmUnbOp_self` it is
`integral_nonneg` and nothing more. -/
theorem inner_pvmUnbOp_self_nonneg (E : ProjectionValuedMeasure H) (g : ℝ → ℝ)
    (hg : Measurable (fun t => ((g t : ℝ) : ℂ))) (hpos : ∀ t, 0 ≤ g t)
    {x : H} (hx : x ∈ pvmUnbDomain E (fun t => ((g t : ℝ) : ℂ))) :
    0 ≤ (@inner ℂ H _ x (pvmUnbOp E (fun t => ((g t : ℝ) : ℂ)) hg x)).re := by
  rw [inner_pvmUnbOp_self E _ hg hx]
  have hof : (∫ t, ((g t : ℝ) : ℂ) ∂(scalarPVMMeasure E x))
      = ((∫ t, g t ∂(scalarPVMMeasure E x) : ℝ) : ℂ) := integral_ofReal
  rw [hof, Complex.ofReal_re]
  exact integral_nonneg hpos

/-! ### The unbounded calculus as a first-class operator (road-001 U4, s902)

`UnboundedOperator H` wants three things: a domain submodule, a proof it is dense, and a
linear action. The first and third are already here; the second is this section.

Density is the sublevel-set argument: `E({‖f‖ ≤ n}) x` lies in the domain, because
projecting the *state* restricts the *measure* (`scalarPVMMeasure_proj`) and `‖f‖² ≤ n²`
on that set, so the integral is finite for the crudest possible reason. Those sets
increase to `ℝ`, and a PVM is continuous from below, so every `x` is a limit of domain
elements.

The result, `pvmUnbOperator`, is the object `PVMRepresents` was restated over
(`PVMRepresentsBorel`, s902; the original deleted s905).
`integralUnbounded` (deleted s905) was built from `integralBounded` and therefore carried
the refuted axiom into the **type** of every predicate quantifying over it — which is why no
proof-level repair ever reached the three `_unconditional` companions (s901). This one
is built from `pvmBorelOp` and is pure kernel.

**What that does and does not accomplish.** The destination now exists in the right type.
The restatement of `PVMRepresents` (s902) and the migration of the six `StonesTheorem`
sites and the `SpectralTheorem` site (s904) followed, and the originals were deleted at
s905 (road-001 step A) — which is where the carrier count actually moved. Charter
Layer 1. -/

/-- The sublevel set `{t | ‖f t‖ ≤ n}` of a symbol. -/
def symBddSet (f : ℝ → ℂ) (n : ℕ) : Set ℝ := {t : ℝ | ‖f t‖ ≤ (n : ℝ)}

theorem symBddSet_measurable {f : ℝ → ℂ} (hf : Measurable f) (n : ℕ) :
    MeasurableSet (symBddSet f n) :=
  measurableSet_le hf.norm measurable_const

theorem symBddSet_monotone (f : ℝ → ℂ) : Monotone (symBddSet f) := by
  intro n m hnm t ht
  simp only [symBddSet, Set.mem_setOf_eq] at ht ⊢
  exact le_trans ht (Nat.cast_le.mpr hnm)

theorem symBddSet_iUnion (f : ℝ → ℂ) : (⋃ n : ℕ, symBddSet f n) = Set.univ := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_univ, iff_true, symBddSet, Set.mem_setOf_eq]
  exact exists_nat_ge ‖f t‖

/-- Projecting onto a sublevel set lands in the domain: there `‖f‖² ≤ n²`, and the
restricted measure is finite. -/
theorem proj_mem_pvmUnbDomain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (n : ℕ) (x : H) :
    (E.proj (symBddSet f n)).toClm x ∈ pvmUnbDomain E f := by
  show Integrable _ (scalarPVMMeasure E ((E.proj (symBddSet f n)).toClm x))
  rw [scalarPVMMeasure_proj E (symBddSet_measurable hf n) x]
  refine (integrable_const ((n : ℝ) ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable ?_
  refine (ae_restrict_iff' (symBddSet_measurable hf n)).mpr ?_
  refine Filter.Eventually.of_forall (fun t ht => ?_)
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) ht 2

/-- **The domain is dense.** Every state is the limit of its projections onto the
sublevel sets `{‖f‖ ≤ n}`, which lie in the domain, and those sets increase to `ℝ`. -/
theorem pvmUnbDomain_dense (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) : Dense ((pvmUnbDomain E f : Submodule ℂ H) : Set H) := by
  intro x
  have hlim : Filter.Tendsto (fun n : ℕ => (E.proj (symBddSet f n)).toClm x)
      Filter.atTop (nhds x) := by
    have h := tendsto_proj_iUnion_of_monotone E (symBddSet_monotone f) x
    rw [symBddSet_iUnion, E.proj_univ] at h
    simpa [OrthogonalProjection.id] using h
  have hmem : ∀ᶠ n : ℕ in Filter.atTop,
      (E.proj (symBddSet f n)).toClm x ∈ ((pvmUnbDomain E f : Submodule ℂ H) : Set H) :=
    Filter.Eventually.of_forall (fun n => proj_mem_pvmUnbDomain E f hf n x)
  exact mem_closure_of_tendsto hlim hmem


/-- **The unbounded functional calculus as a first-class `UnboundedOperator`.**

`∫ f dE` packaged with its dense domain and its linear action, in the project's own
type. This is the object `PVMRepresents` was restated over (`PVMRepresentsBorel`): it is built from
`pvmBorelOp` and is pure kernel, where `integralUnbounded` (deleted s905) was built from
`integralBounded` and carried the refuted axiom into the *type* of every predicate that
quantified over it. -/
noncomputable def pvmUnbOperator (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) : UnboundedOperator H where
  domain := pvmUnbDomain E f
  domain_dense := pvmUnbDomain_dense E f hf
  toFun :=
    { toFun := fun x => pvmUnbOp E f hf (x : H)
      map_add' := fun x y => pvmUnbOp_add E f hf x.2 y.2
      map_smul' := fun c x => pvmUnbOp_smul E f hf c x.2 }

@[simp] theorem pvmUnbOperator_domain (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) : (pvmUnbOperator E f hf).domain = pvmUnbDomain E f := rfl

@[simp] theorem pvmUnbOperator_apply (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : (pvmUnbOperator E f hf).domain) :
    (pvmUnbOperator E f hf).toFun x = pvmUnbOp E f hf (x : H) := rfl

/-! ### Where the old construction sits inside the new one (road-001 U3a-2, s902)

`stepApprox E f n` is a finite combination of projections. So is `∫ s dE` for a finite
indicator combination `s`, by linearity and the indicator law. They are the *same*
combination — which makes `stepApprox` not a rival construction but a **value of the new
one**, at the symbol `stepSymbol f n`.

That is worth stating plainly, because it sharpens what s900 refuted. The old
construction was never wrong about what it computes at each level. It was wrong about
the claim that the sequence converges for every bounded measurable `f`
(`stepApprox_convergence_refuted`), and about the indicator law that the limit was
supposed to satisfy (`integralBounded_not_indicatorCalculus`). The levels were fine; the
limit was not.

This is also the first half of the `U3a-2` bridge to `integralBoundedContinuous`. The
second half — that `stepSymbol f n → f` pointwise for continuous `f`, which is the dyadic
grid bookkeeping — is not here. Charter Layer 1. -/

/-- A finite combination of indicators, as a symbol. -/
noncomputable def simpleSymbol {ι : Type*} (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ) :
    ℝ → ℂ :=
  fun t => ∑ i ∈ s, c i * (S i).indicator (fun _ => (1 : ℂ)) t

theorem simpleSymbol_measurable {ι : Type*} (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ)
    (hS : ∀ i, MeasurableSet (S i)) : Measurable (simpleSymbol s c S) := by
  unfold simpleSymbol
  exact Finset.measurable_sum s (fun i _ => measurable_const.mul
    (measurable_const.indicator (hS i)))

theorem simpleSymbol_norm_le {ι : Type*} (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ)
    (t : ℝ) : ‖simpleSymbol s c S t‖ ≤ ∑ i ∈ s, ‖c i‖ := by
  unfold simpleSymbol
  refine le_trans (norm_sum_le _ _) (Finset.sum_le_sum (fun i _ => ?_))
  rw [norm_mul]
  by_cases h : t ∈ S i
  · simp [Set.indicator_of_mem, h]
  · simp [Set.indicator_of_notMem, h]

/-- **The calculus at a finite indicator combination is the corresponding finite
combination of projections.** -/
theorem pvmBorelOp_simpleSymbol {ι : Type*} [DecidableEq ι] (E : ProjectionValuedMeasure H)
    (s : Finset ι) (c : ι → ℂ) (S : ι → Set ℝ) (hS : ∀ i, MeasurableSet (S i)) :
    pvmBorelOp E (simpleSymbol s c S) (simpleSymbol_measurable s c S hS)
        (simpleSymbol_norm_le s c S)
      = ∑ i ∈ s, c i • (E.proj (S i)).toClm := by
  classical
  induction s using Finset.induction with
  | empty =>
      simp only [Finset.sum_empty]
      have hz : simpleSymbol (∅ : Finset ι) c S = fun _ => (0 : ℂ) := by
        funext t; simp [simpleSymbol]
      rw [pvmBorelOp_congr' E hz _ _ (measurable_const)
        (fun t => by simp : ∀ t : ℝ, ‖(0 : ℂ)‖ ≤ (0 : ℝ))]
      -- ∫ 0 dE = 0
      ext y
      refine ext_inner_left ℂ (fun x => ?_)
      rw [inner_pvmBorelOp]
      have : offDiagIntegral E (fun _ => (0 : ℂ)) x y = 0 := offDiagIntegral_zero E x y
      rw [this]
      simp
  | insert a s ha ih =>
      have hmI : Measurable (fun t => (S a).indicator (fun _ => (1 : ℂ)) t) :=
        measurable_const.indicator (hS a)
      have hbI : ∀ t : ℝ, ‖(S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := by
        intro t
        by_cases h : t ∈ S a <;> simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]
      have hm1 : Measurable (fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t) :=
        measurable_const.mul hmI
      have hb1 : ∀ t : ℝ, ‖c a * (S a).indicator (fun _ => (1 : ℂ)) t‖ ≤ ‖c a‖ := by
        intro t
        rw [norm_mul]
        by_cases h : t ∈ S a <;>
          simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]
      have hsplit : simpleSymbol (insert a s) c S
          = fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t := by
        funext t
        simp [simpleSymbol, Finset.sum_insert ha]
      have hone : pvmBorelOp E (fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t) hm1 hb1
          = c a • (E.proj (S a)).toClm := by
        have hsm : (fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t)
            = fun t => c a • ((S a).indicator (fun _ => (1 : ℂ)) t) := by
          funext t; rw [smul_eq_mul]
        rw [pvmBorelOp_congr' E hsm hm1 hb1 (hmI.const_smul (c a))
          (fun t => by rw [← congrFun hsm t]; exact hb1 t)]
        rw [pvmBorelOp_const_smul E (c a) _ hmI hbI, pvmBorelOp_indicator E (hS a) hmI hbI]
      have hmS : Measurable (simpleSymbol s c S) := simpleSymbol_measurable s c S hS
      have hbS := simpleSymbol_norm_le s c S
      have hmSum : Measurable (fun t =>
          c a * (S a).indicator (fun _ => (1 : ℂ)) t + simpleSymbol s c S t) := hm1.add hmS
      have hbSum : ∀ t : ℝ, ‖c a * (S a).indicator (fun _ => (1 : ℂ)) t
          + simpleSymbol s c S t‖ ≤ ‖c a‖ + ∑ i ∈ s, ‖c i‖ := fun t =>
        le_trans (norm_add_le _ _) (add_le_add (hb1 t) (hbS t))
      calc pvmBorelOp E (simpleSymbol (insert a s) c S)
              (simpleSymbol_measurable (insert a s) c S hS)
              (simpleSymbol_norm_le (insert a s) c S)
          = pvmBorelOp E (fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t
              + simpleSymbol s c S t) hmSum hbSum :=
            pvmBorelOp_congr' E hsplit _ _ hmSum hbSum
        _ = pvmBorelOp E (fun t => c a * (S a).indicator (fun _ => (1 : ℂ)) t) hm1 hb1
              + pvmBorelOp E (simpleSymbol s c S) hmS hbS :=
            pvmBorelOp_add E _ _ hm1 hb1 hmS hbS hmSum hbSum
        _ = c a • (E.proj (S a)).toClm + ∑ i ∈ s, c i • (E.proj (S i)).toClm := by
            rw [hone, ih]
        _ = ∑ i ∈ insert a s, c i • (E.proj (S i)).toClm :=
            (Finset.sum_insert (f := fun i => c i • (E.proj (S i)).toClm) ha).symm


/-- The symbol whose calculus is `stepApprox`: the dyadic step function of `f` at
level `n`, written as a finite indicator combination. -/
noncomputable def stepSymbol (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  simpleSymbol (Finset.range (2 * n * 2 ^ n))
    (fun k => f (((-(n : ℤ) * 2 ^ n + k : ℤ) : ℝ) / (2 ^ n : ℕ)))
    (fun k => Set.Ico (((-(n : ℤ) * 2 ^ n + k : ℤ) : ℝ) / (2 ^ n : ℕ))
      ((((-(n : ℤ) * 2 ^ n + k : ℤ) : ℝ) / (2 ^ n : ℕ)) + 1 / (2 ^ n : ℕ)))

/-- **`stepApprox` IS the new calculus, at the step symbol.**

The old construction was never wrong about what it computes at each level: at level
`n` it is `∫ (stepSymbol f n) dE`, exactly. What was wrong was the claim that the
sequence converges for every bounded measurable `f`, which
`stepApprox_convergence_refuted` (s900) settles.

This lemma locates the old object inside the new one, and is the first half of the
bridge to `integralBoundedContinuous`. -/
theorem pvmBorelOp_stepSymbol (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) :
    pvmBorelOp E (stepSymbol f n)
        (simpleSymbol_measurable _ _ _ (fun _ => measurableSet_Ico))
        (simpleSymbol_norm_le _ _ _)
      = stepApprox E f n := by
  exact (pvmBorelOp_simpleSymbol E _ _ _ (fun _ => measurableSet_Ico)).trans rfl

/-! ### The step symbol converges to a continuous symbol (road-001 U3a-2, s902)

The second half of the bridge. `stepSymbol f n → f` pointwise whenever `f` is
continuous, with a bound uniform in `n`.

The bound is worth a remark: `simpleSymbol_norm_le` gives only `∑ₖ ‖f(cellₖ)‖`, which
grows with the level and is useless for passing to a limit. The right bound comes from
noticing that **at each point at most one cell is active**, so the step symbol never
exceeds `f`'s own bound. Disjointness of the cells is doing the work in both places —
there to collapse the sum to a single term, here to bound it.

Convergence itself is then ordinary: for `n > |t|` the point lies in some level-`n`
cell, the step symbol there is `f` at that cell's left endpoint, which is within `2⁻ⁿ`
of `t`, and continuity at `t` finishes. Note what is *not* needed: uniform continuity,
or any control of `f` away from `t`. Charter Layer 1. -/

/-- Left endpoint of the `k`-th dyadic cell at level `n`. -/
noncomputable def cellL (n : ℕ) (k : ℕ) : ℝ :=
  (((-(n : ℤ) * 2 ^ n + k : ℤ) : ℝ)) / (2 ^ n : ℕ)

theorem stepSymbol_apply (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    stepSymbol f n t = ∑ k ∈ Finset.range (2 * n * 2 ^ n),
        f (cellL n k) * (Set.Ico (cellL n k) (cellL n k + 1 / (2 ^ n : ℕ))).indicator
          (fun _ => (1 : ℂ)) t := rfl

/-- The cells at a fixed level are pairwise disjoint. -/
theorem cell_disjoint (n : ℕ) {j k : ℕ} (hjk : j ≠ k) :
    Disjoint (Set.Ico (cellL n j) (cellL n j + 1 / (2 ^ n : ℕ)))
             (Set.Ico (cellL n k) (cellL n k + 1 / (2 ^ n : ℕ))) := by
  have hpow : ((2 ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  have hrw : ∀ m : ℕ, Set.Ico (cellL n m) (cellL n m + 1 / (2 ^ n : ℕ))
      = Set.Ico (((-(n : ℤ) * 2 ^ n + m : ℤ) : ℝ) / (2 : ℝ) ^ n)
                ((((-(n : ℤ) * 2 ^ n + m : ℤ) : ℝ) + 1) / (2 : ℝ) ^ n) := by
    intro m
    have hend : cellL n m + 1 / (2 ^ n : ℕ)
        = (((-(n : ℤ) * 2 ^ n + m : ℤ) : ℝ) + 1) / (2 : ℝ) ^ n := by
      rw [cellL, hpow]
      field_simp
    rw [hend, cellL, hpow]
  rw [hrw j, hrw k]
  have hne : ((-(n : ℤ) * 2 ^ n + j : ℤ)) ≠ ((-(n : ℤ) * 2 ^ n + k : ℤ)) := by
    intro h
    exact hjk (by omega)
  exact ico_dyadic_disjoint n _ _ hne

/-- On a cell, the step symbol is the value of `f` at that cell's left endpoint. -/
theorem stepSymbol_eq_of_mem (f : ℝ → ℂ) (n : ℕ) {k : ℕ}
    (hk : k ∈ Finset.range (2 * n * 2 ^ n)) {t : ℝ}
    (ht : t ∈ Set.Ico (cellL n k) (cellL n k + 1 / (2 ^ n : ℕ))) :
    stepSymbol f n t = f (cellL n k) := by
  rw [stepSymbol_apply, Finset.sum_eq_single_of_mem k hk]
  · rw [Set.indicator_of_mem ht, mul_one]
  · intro j _ hjk
    have hnot : t ∉ Set.Ico (cellL n j) (cellL n j + 1 / (2 ^ n : ℕ)) := by
      intro hmem
      exact (Set.disjoint_left.mp (cell_disjoint n hjk)) hmem ht
    rw [Set.indicator_of_notMem hnot, mul_zero]


/-- Every point of `[-n, n)` lies in one of the level-`n` cells. -/
theorem exists_cell (n : ℕ) {t : ℝ} (ht : t ∈ Set.Ico (-(n : ℝ)) (n : ℝ)) :
    ∃ k ∈ Finset.range (2 * n * 2 ^ n),
      t ∈ Set.Ico (cellL n k) (cellL n k + 1 / (2 ^ n : ℕ)) := by
  have hpow : (0 : ℝ) < (2 : ℝ) ^ n := pow_pos two_pos n
  have hcast : ((2 ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  set u : ℝ := (t + (n : ℝ)) * (2 : ℝ) ^ n with hu
  have hu0 : 0 ≤ u := by
    have : 0 ≤ t + (n : ℝ) := by linarith [ht.1]
    positivity
  have hulr : u < 2 * (n : ℝ) * (2 : ℝ) ^ n := by
    rw [hu]
    have h1 : t + (n : ℝ) < 2 * (n : ℝ) := by linarith [ht.2]
    calc (t + (n : ℝ)) * (2 : ℝ) ^ n < (2 * (n : ℝ)) * (2 : ℝ) ^ n := by
          exact mul_lt_mul_of_pos_right h1 hpow
      _ = 2 * (n : ℝ) * (2 : ℝ) ^ n := by ring
  refine ⟨⌊u⌋₊, ?_, ?_, ?_⟩
  · rw [Finset.mem_range]
    have := (Nat.floor_lt hu0).mpr (by push_cast; exact hulr :
      u < ((2 * n * 2 ^ n : ℕ) : ℝ))
    exact this
  · -- cellL n ⌊u⌋₊ ≤ t
    rw [cellL, hcast, div_le_iff₀ hpow]
    have hfl : (⌊u⌋₊ : ℝ) ≤ u := Nat.floor_le hu0
    push_cast
    rw [hu] at hfl
    nlinarith [hfl]
  · -- t < cellL n ⌊u⌋₊ + 1/2^n
    rw [cellL, hcast, ← add_div, lt_div_iff₀ hpow]
    have hfl : u < (⌊u⌋₊ : ℝ) + 1 := Nat.lt_floor_add_one u
    push_cast
    rw [hu] at hfl
    nlinarith [hfl]

/-- **The step symbol converges pointwise to a continuous symbol.**

For `n > |t|` the point `t` lies in some level-`n` cell, where the step symbol is `f`
evaluated at that cell's left endpoint — within `2⁻ⁿ` of `t`. Continuity at `t` does the
rest. -/
theorem stepSymbol_tendsto (f : ℝ → ℂ) (hc : Continuous f) (t : ℝ) :
    Filter.Tendsto (fun n => stepSymbol f n t) Filter.atTop (nhds (f t)) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨δ, hδ, hcont⟩ :=
    Metric.continuousAt_iff.mp (hc.continuousAt (x := t)) ε hε
  obtain ⟨N₁, hN₁⟩ := exists_nat_gt (|t| + 1)
  obtain ⟨N₂, hN₂⟩ := pow_unbounded_of_one_lt (1 / δ) (by norm_num : (1 : ℝ) < 2)
  refine ⟨max N₁ N₂, fun n hn => ?_⟩
  have hnN₁ : N₁ ≤ n := le_trans (le_max_left _ _) hn
  have hnN₂ : N₂ ≤ n := le_trans (le_max_right _ _) hn
  have hpow : (0 : ℝ) < (2 : ℝ) ^ n := pow_pos two_pos n
  have hcast : ((2 ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  have htn : t ∈ Set.Ico (-(n : ℝ)) (n : ℝ) := by
    have h1 : |t| + 1 < (n : ℝ) := lt_of_lt_of_le hN₁ (Nat.cast_le.mpr hnN₁)
    constructor
    · linarith [neg_abs_le t]
    · linarith [le_abs_self t]
  obtain ⟨k, hk, hmem⟩ := exists_cell n htn
  rw [stepSymbol_eq_of_mem f n hk hmem]
  have hd : |cellL n k - t| < δ := by
    rw [abs_lt]
    have h1 := hmem.1
    have h2 := hmem.2
    rw [hcast] at h2
    have hsmall : (1 : ℝ) / (2 : ℝ) ^ n < δ := by
      have hmono : (2 : ℝ) ^ N₂ ≤ (2 : ℝ) ^ n :=
        pow_le_pow_right₀ (by norm_num) hnN₂
      have hlt : (1 : ℝ) / δ < (2 : ℝ) ^ n := lt_of_lt_of_le hN₂ hmono
      rw [div_lt_iff₀ hδ] at hlt
      rw [div_lt_iff₀ hpow]
      linarith
    constructor <;> [linarith; linarith]
  exact hcont (show dist (cellL n k) t < δ by rw [Real.dist_eq]; exact hd)


/-- **A uniform bound for the step symbol**: at each point at most one cell is active,
so the step symbol never exceeds the symbol's own bound. `simpleSymbol_norm_le` gives
only `∑ₖ ‖f(cellₖ)‖`, which grows with the level and is useless for a limit. -/
theorem stepSymbol_norm_le {f : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C) (hb : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (t : ℝ) : ‖stepSymbol f n t‖ ≤ C := by
  by_cases h : ∃ k ∈ Finset.range (2 * n * 2 ^ n),
      t ∈ Set.Ico (cellL n k) (cellL n k + 1 / (2 ^ n : ℕ))
  · obtain ⟨k, hk, hmem⟩ := h
    rw [stepSymbol_eq_of_mem f n hk hmem]
    exact hb _
  · push_neg at h
    have hz : stepSymbol f n t = 0 := by
      rw [stepSymbol_apply]
      refine Finset.sum_eq_zero (fun k hk => ?_)
      rw [Set.indicator_of_notMem (h k hk), mul_zero]
    rw [hz, norm_zero]
    exact hC

theorem sum_norm_sq_proj_mono (E : ProjectionValuedMeasure H)
    (n m : ℕ) (hnm : n ≤ m) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖^2) ≤
    Finset.sum (Finset.range (2 * m * 2^m))
      (fun k => let ik := (-(m : ℤ) * 2^m + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^m) ((ik + 1 : ℝ) / 2^m)
                ‖(E.proj int).toClm x‖^2) := by
  -- Convert ^2 to * form for compatibility with existing lemmas
  simp_rw [sq]
  -- LHS = ‖E([-n,n))x‖² by sum_norm_sq_eq_proj_norm_sq
  rw [sum_norm_sq_eq_proj_norm_sq E n x]
  -- RHS = ‖E([-m,m))x‖² by sum_norm_sq_eq_proj_norm_sq
  rw [sum_norm_sq_eq_proj_norm_sq E m x]
  -- Monotonicity: ‖E([-n,n))x‖² ≤ ‖E([-m,m))x‖²
  exact mul_le_mul (norm_proj_Ico_mono E n m hnm x) (norm_proj_Ico_mono E n m hnm x)
    (norm_nonneg _) (norm_nonneg _)

/-- stepApprox E f n factors through E([-n,n)): stepApprox f n x = stepApprox f n (E([-n,n))x).
This is because each dyadic interval I_k ⊆ [-n,n), so E(I_k) = E(I_k) ∘ E([-n,n)). -/
theorem stepApprox_factored (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) (x : H) :
    (stepApprox E f n) x =
    (stepApprox E f n) ((E.proj (Ico (-(n : ℝ)) n)).toClm x) := by
  -- stepApprox = ∑ f(val_k) • E(I_k) applied to argument
  -- For each k in range, I_k ⊂ [-n,n), so E(I_k) = E(I_k) ∘ E([-n,n)) by proj_subset
  -- Therefore E(I_k)(x) = E(I_k)(E([-n,n))x) for each summand
  have hfact : ∀ (S : Set ℝ), S ⊆ Ico (-(n : ℝ)) n →
      (E.proj S).toClm x = (E.proj S).toClm ((E.proj (Ico (-(n : ℝ)) n)).toClm x) := by
    intro S hS
    have hcomp := proj_subset E S (Ico (-(n : ℝ)) n) hS
    rw [show (E.proj S).toClm ((E.proj (Ico (-(n : ℝ)) n)).toClm x) =
        ((E.proj S).toClm.comp (E.proj (Ico (-(n : ℝ)) n)).toClm) x from rfl, hcomp]
  simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  congr 1
  apply hfact
  -- I_k ⊂ [-n,n)
  show Ico _ _ ⊆ Ico (-(n : ℝ)) n
  have h2n : (0 : ℝ) < ↑(2^n : ℕ) := by positivity
  intro t ⟨ht_lo, ht_hi⟩
  refine ⟨?_, ?_⟩
  · -- Lower bound: -n ≤ t
    have hle : (-(n : ℤ) * ↑(2^n : ℕ) : ℤ) ≤ (-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) := by omega
    have : -(n : ℝ) ≤ ↑(-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) / ↑(2^n : ℕ) := by
      rw [le_div_iff₀ h2n]
      calc -(n : ℝ) * ↑(2^n : ℕ) = ↑(-(n : ℤ) * ↑(2^n : ℕ) : ℤ) := by push_cast; ring
        _ ≤ ↑(-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) := by exact_mod_cast hle
    linarith
  · -- Upper bound: t < n
    have hle : (-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) + 1 ≤ (n : ℤ) * ↑(2^n : ℕ) := by
      have : (k : ℤ) + 1 ≤ 2 * (n : ℤ) * ↑(2^n : ℕ) := by exact_mod_cast hk
      linarith
    have hup : ↑(-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) / ↑(2^n : ℕ) + 1 / ↑(2^n : ℕ) ≤ (n : ℝ) := by
      rw [← add_div, div_le_iff₀ h2n]
      calc (↑(-(n : ℤ) * ↑(2^n : ℕ) + k : ℤ) + 1 : ℝ)
          = ↑((-(n : ℤ) * ↑(2^n : ℕ) + k + 1 : ℤ)) := by push_cast; ring
        _ ≤ ↑((n : ℤ) * ↑(2^n : ℕ) : ℤ) := by exact_mod_cast hle
        _ = (n : ℝ) * ↑(2^n : ℕ) := by push_cast; ring
    linarith

/-- The outer contribution: stepApprox f m applied to the annular projection.
For n ≤ m, stepApprox f m x - stepApprox f m (E([-n,n))x) is the contribution from outside [-n,n).
Its norm is bounded by C * ‖(E([-m,m)) - E([-n,n)))x‖. -/
theorem norm_stepApprox_outer_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (n m : ℕ) (x : H) :
    ‖(stepApprox E f m) x - (stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x)‖ ≤
    C * ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖ := by
  -- By linearity: LHS = ‖stepApprox f m (x - E([-n,n))x)‖
  rw [← map_sub]
  exact norm_stepApprox_le E f C hC hf m _

/-- Decomposition of the step approximation difference into outer and inner parts.

For n ≤ m, the difference T_m x - T_n x decomposes as:
  (outer part) T_m(x) - T_m(E_n x)  — contribution from outside [-n,n)
  (inner part) T_m(E_n x) - T_n(x) — refinement within [-n,n)

The outer part is bounded by C * ‖x - E_n x‖ (via norm_stepApprox_outer_le).
The inner part depends on how much f changes at finer resolution within [-n,n).
For continuous f, the inner part → 0 by uniform continuity (used by cauchySeq_stepApprox).

## History
The original `norm_sq_stepApprox_diff_le` (sessions 141, 152) claimed:
  ‖T_m x - T_n x‖² ≤ 4C²(‖E_m x‖² - ‖E_n x‖²)
This was FALSE: the RHS only bounds the annular (outer) contribution, but the
LHS includes the inner refinement term proportional to ‖E_n x‖².
Replaced in session 153 with the correct outer+inner triangle inequality decomposition. -/
theorem norm_stepApprox_diff_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n m : ℕ) (x : H) :
    ‖(stepApprox E f m) x - (stepApprox E f n) x‖ ≤
    C * ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖ +
    ‖(stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x) -
     (stepApprox E f n) x‖ := by
  -- Decompose: T_m x - T_n x = (T_m x - T_m(E_n x)) + (T_m(E_n x) - T_n x)
  have hdecomp : (stepApprox E f m) x - (stepApprox E f n) x =
      ((stepApprox E f m) x -
       (stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x)) +
      ((stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x) -
       (stepApprox E f n) x) := by
    abel
  rw [hdecomp]
  calc ‖_ + _‖
      ≤ ‖(stepApprox E f m) x -
         (stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x)‖ +
        ‖(stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x) -
         (stepApprox E f n) x‖ := norm_add_le _ _
    _ ≤ C * ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖ +
        ‖(stepApprox E f m) ((E.proj (Ico (-(n : ℝ)) n)).toClm x) -
         (stepApprox E f n) x‖ := by
      gcongr
      exact norm_stepApprox_outer_le E f C hC hf n m x

-- cauchySeq_stepApprox_fixed and cauchySeq_stepApprox are defined after
-- tendsto_proj_Ico_to_id (which they depend on). See below.


end ProjectionValuedMeasure

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry OrthogonalProjection.apply_apply
assert_no_sorry OrthogonalProjection.norm_apply_le
assert_no_sorry OrthogonalProjection.opNorm_le_one
assert_no_sorry ProjectionValuedMeasure.ico_dyadic_disjoint
assert_no_sorry ProjectionValuedMeasure.inner_proj_disjoint
assert_no_sorry ProjectionValuedMeasure.norm_stepApprox_le
assert_no_sorry ProjectionValuedMeasure.sum_norm_sq_proj_le
assert_no_sorry ProjectionValuedMeasure.proj_subset
assert_no_sorry ProjectionValuedMeasure.proj_commute
assert_no_sorry ProjectionValuedMeasure.proj_pair_add
assert_no_sorry ProjectionValuedMeasure.proj_compl
assert_no_sorry ProjectionValuedMeasure.proj_subset_zero
assert_no_sorry ProjectionValuedMeasure.norm_proj_mono
assert_no_sorry ProjectionValuedMeasure.norm_proj_Ico_mono
assert_no_sorry ProjectionValuedMeasure.norm_sq_proj_Ico_mono
assert_no_sorry ProjectionValuedMeasure.proj_finite_sum
assert_no_sorry ProjectionValuedMeasure.norm_sq_proj_eq_sum
assert_no_sorry ProjectionValuedMeasure.sum_norm_sq_eq_proj_norm_sq
assert_no_sorry ProjectionValuedMeasure.stepApprox_factored
assert_no_sorry ProjectionValuedMeasure.norm_stepApprox_outer_le
assert_no_sorry ProjectionValuedMeasure.norm_stepApprox_diff_le
assert_no_sorry ProjectionValuedMeasure.sum_norm_sq_proj_mono
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_eq_re_inner
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_smul
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_parallelogram
assert_no_sorry ProjectionValuedMeasure.inner_proj_collapse
assert_no_sorry ProjectionValuedMeasure.inner_proj_eq_polarization
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_polarization
assert_no_sorry ProjectionValuedMeasure.inner_proj_conj_symm
assert_no_sorry ProjectionValuedMeasure.inner_proj_pair_add
assert_no_sorry ProjectionValuedMeasure.hasSum_inner_proj
assert_no_sorry ProjectionValuedMeasure.offDiagComplexMeasure
assert_no_sorry ProjectionValuedMeasure.offDiagComplexMeasure_apply
assert_no_sorry ProjectionValuedMeasure.offDiagComplexMeasure_apply_eq_scalarMeasure
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_eq_measure
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_smul
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_zero
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_add_right
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_smul_right
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_conj_symm
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_smul_measure
assert_no_sorry ProjectionValuedMeasure.integral_scalarPVMMeasure_smul
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_add
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_sub
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_add_left
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_indicator_smul_left
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_integrable_of_bounded
assert_no_sorry ProjectionValuedMeasure.scalarPVMMeasure_parallelogram_measure
assert_no_sorry ProjectionValuedMeasure.integral_scalarPVMMeasure_parallelogram
assert_no_sorry ProjectionValuedMeasure.integral_scalarPVMMeasure_parallelogram_of_bounded
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_add_of_bounded
assert_no_sorry ProjectionValuedMeasure.offDiagIntegral_sub_of_bounded
assert_no_sorry ProjectionValuedMeasure.diagMass_empty
assert_no_sorry ProjectionValuedMeasure.diagMass_univ
assert_no_sorry ProjectionValuedMeasure.diagMass_nonneg
assert_no_sorry ProjectionValuedMeasure.diagMass_tendsto_of_disjoint

-- s902 (road-001 U3a): the general-symbol additive skeleton. `assert_no_sorry` is
-- not the interesting guard here -- `assert_pure_kernel` is. The whole point of this
-- block is that the off-diagonal functional calculus can be built WITHOUT
-- `weighted_stepFun_L2_convergence`, the axiom `integralBounded` carries and that
-- `stepApprox_convergence_refuted` (s900) showed to be false. If any of these ever
-- starts resting on a project axiom, the build says so here rather than in a docstring.
-- (The named `assert_not_axiom` pins the road's non-degeneracy clause asks for live
-- DOWNSTREAM, in PVMIntegration.lean, because that is where the refuted axiom is
-- declared -- this module is above it and cannot name it. `assert_pure_kernel` is the
-- stronger statement in any case: it excludes every project axiom, not one.)
assert_pure_kernel ProjectionValuedMeasure.norm_sq_polarization_add
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_neg
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_hexagon
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_shift_add
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_add_right_of_bounded
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_add_left_of_bounded
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_zero_right
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_zero_left
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_neg_right
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_neg_left
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_I_smul_right
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_real_univ
assert_pure_kernel ProjectionValuedMeasure.norm_integral_scalarPVMMeasure_le
assert_pure_kernel ProjectionValuedMeasure.norm_offDiagIntegral_le
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_add_right_indicator_agrees
assert_pure_kernel ProjectionValuedMeasure.offDiagRightHom
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_nsmul_right
assert_pure_kernel ProjectionValuedMeasure.norm_offDiagIntegral_le_of_norm_le_inv
assert_pure_kernel ProjectionValuedMeasure.continuous_offDiagIntegral_right
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_real_smul_right
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_smul_right_of_bounded
assert_pure_kernel ProjectionValuedMeasure.norm_offDiagIntegral_le_mul
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_I_smul
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_I_smul_left
assert_pure_kernel ProjectionValuedMeasure.offDiagLeftHom
assert_pure_kernel ProjectionValuedMeasure.norm_offDiagIntegral_left_le_of_norm_le_inv
assert_pure_kernel ProjectionValuedMeasure.continuous_offDiagIntegral_left
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_real_smul_left
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_conj_smul_left
assert_pure_kernel ProjectionValuedMeasure.offDiagRightCLM
assert_pure_kernel ProjectionValuedMeasure.offDiagSesq
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp
assert_pure_kernel ProjectionValuedMeasure.inner_pvmBorelOp
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_apply_le
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_le
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOpB
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_indicator
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_zero
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_self
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_smul_of_norm_one
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_conj_swap
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_one
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_one
assert_pure_kernel ProjectionValuedMeasure.adjoint_pvmBorelOp
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_isSelfAdjoint
assert_pure_kernel ProjectionValuedMeasure.inner_pvmBorelOp_self
assert_pure_kernel ProjectionValuedMeasure.inner_pvmBorelOp_self_ofReal
assert_pure_kernel ProjectionValuedMeasure.inner_pvmBorelOp_self_nonneg
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_add
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_const_smul
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_proj
assert_pure_kernel ProjectionValuedMeasure.indicator_mul_eq
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_proj_sandwich
assert_pure_kernel ProjectionValuedMeasure.proj_mul_compl
assert_pure_kernel ProjectionValuedMeasure.proj_idem
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_congr
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_proj_left
assert_pure_kernel ProjectionValuedMeasure.proj_compl_mul
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_proj_right
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_commutes_proj
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_le_of_real
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_apply_le_of_real
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_mul_indicator
assert_pure_kernel ProjectionValuedMeasure.integral_scalarPVMMeasure_tendsto_of_dominated
assert_pure_kernel ProjectionValuedMeasure.offDiagIntegral_tendsto_of_dominated
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_tendsto_weak
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_proj_right_of
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_proj_left_of
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_congr'
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_mul_const_indicator
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_mul
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_apply_le_sharp
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_le_sharp
assert_pure_kernel ProjectionValuedMeasure.norm_pvmBorelOp_apply_sq
assert_pure_kernel ProjectionValuedMeasure.symTrunc
assert_pure_kernel ProjectionValuedMeasure.symTrunc_measurable
assert_pure_kernel ProjectionValuedMeasure.symTrunc_norm_le
assert_pure_kernel ProjectionValuedMeasure.symTrunc_tendsto
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_sub
assert_pure_kernel ProjectionValuedMeasure.tendsto_tail_integral
assert_pure_kernel ProjectionValuedMeasure.norm_symTrunc_sub_le_of_ge
assert_pure_kernel ProjectionValuedMeasure.cauchySeq_pvmBorelOp_symTrunc
assert_pure_kernel ProjectionValuedMeasure.scalarPVMMeasure_add_le
assert_pure_kernel ProjectionValuedMeasure.pvmUnbDomain
assert_pure_kernel ProjectionValuedMeasure.exists_tendsto_pvmBorelOp_symTrunc
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOp
assert_pure_kernel ProjectionValuedMeasure.tendsto_pvmUnbOp
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOp_add
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOp_smul
assert_pure_kernel ProjectionValuedMeasure.mem_pvmUnbDomain_of_bounded
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOp_eq_pvmBorelOp
assert_pure_kernel ProjectionValuedMeasure.norm_symTrunc_le
assert_pure_kernel ProjectionValuedMeasure.integrable_of_mem_pvmUnbDomain
assert_pure_kernel ProjectionValuedMeasure.inner_pvmUnbOp_self
assert_pure_kernel ProjectionValuedMeasure.symTrunc_conj
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOp_symmetric
assert_pure_kernel ProjectionValuedMeasure.inner_pvmUnbOp_self_nonneg
assert_pure_kernel ProjectionValuedMeasure.symBddSet
assert_pure_kernel ProjectionValuedMeasure.symBddSet_measurable
assert_pure_kernel ProjectionValuedMeasure.symBddSet_monotone
assert_pure_kernel ProjectionValuedMeasure.symBddSet_iUnion
assert_pure_kernel ProjectionValuedMeasure.proj_mem_pvmUnbDomain
assert_pure_kernel ProjectionValuedMeasure.pvmUnbDomain_dense
assert_pure_kernel ProjectionValuedMeasure.pvmUnbOperator
assert_pure_kernel ProjectionValuedMeasure.simpleSymbol
assert_pure_kernel ProjectionValuedMeasure.simpleSymbol_measurable
assert_pure_kernel ProjectionValuedMeasure.simpleSymbol_norm_le
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_simpleSymbol
assert_pure_kernel ProjectionValuedMeasure.stepSymbol
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_stepSymbol
assert_pure_kernel ProjectionValuedMeasure.cellL
assert_pure_kernel ProjectionValuedMeasure.stepSymbol_apply
assert_pure_kernel ProjectionValuedMeasure.cell_disjoint
assert_pure_kernel ProjectionValuedMeasure.stepSymbol_eq_of_mem
assert_pure_kernel ProjectionValuedMeasure.exists_cell
assert_pure_kernel ProjectionValuedMeasure.stepSymbol_tendsto
assert_pure_kernel ProjectionValuedMeasure.stepSymbol_norm_le
end PhysProof
-- ============================================================
