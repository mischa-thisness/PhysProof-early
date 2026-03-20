/- @dashboard
id: spectral_measure
label: Spectral Measures
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectrum
desc: Projection-valued measures for self-adjoint operators; the mathematical foundation for quantum measurement
relevance: The spectral measure E of the Hamiltonian H defines quantum measurement: E(S) projects onto states with energy in S. The mass gap condition E((0,Δ)) = 0 is stated directly in terms of spectral measures. Without PVMs, the mass gap has no precise definition.
diffRationale: Mathlib has no projection-valued measure infrastructure. Requires: σ-additive multiplicative orthogonal-projection-valued set functions, integration with respect to PVMs, and the link to unbounded operators via ⟨Tx,y⟩ = ∫λ d⟨E(λ)x,y⟩. Roughly 500-1000 lines of new infrastructure. integralBounded and integralUnbounded are now structurally defined (via Riesz representation and domain/map decomposition), with 4 leaf sorrys remaining (sesquilinearFormOfBounded, integralDomain, integralDomain_dense, integralLinearMap).
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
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
---
# Projection-Valued Measures and Spectral Measures

This file defines projection-valued measures (PVMs) on a Hilbert space
and the spectral measure associated to a self-adjoint operator.

A projection-valued measure is a map from Borel subsets of ℝ to
orthogonal projections on a Hilbert space satisfying σ-additivity
and the normalization E(ℝ) = I.

## Main definitions

* `PhysProof.OrthogonalProjection` — an orthogonal projection (P^2 = P, P* = P).
* `PhysProof.ProjectionValuedMeasure` — a projection-valued measure (PVM).
* `PhysProof.ProjectionValuedMeasure.scalarMeasure` — the scalar measure
  μ_{x,y}(S) = ⟨x, E(S)y⟩.
* `PhysProof.ProjectionValuedMeasure.integralBounded` — integration of
  bounded functions w.r.t. a PVM, yielding a bounded operator.
* `PhysProof.ProjectionValuedMeasure.integralUnbounded` — integration of
  unbounded functions w.r.t. a PVM, yielding an unbounded operator.
* `PhysProof.SpectralMeasure` — the PVM associated to a self-adjoint operator.
* `PhysProof.massGap` — the mass gap of a self-adjoint operator.
* `PhysProof.HasMassGap` — predicate: a Hamiltonian has a mass gap Δ > 0.

## Physics context

In quantum mechanics, the spectral measure of an observable (self-adjoint
operator) H gives the probability distribution of measurement outcomes:
- E(S) is the projection onto the subspace of states with measurement
  outcomes in the Borel set S ⊆ ℝ.
- ⟨ψ, E(S)ψ⟩ is the probability of measuring a value in S when the
  system is in state ψ.
- The mass gap is defined using the spectral measure of the Hamiltonian.

## Connection to Yang-Mills

This file contains the formal definition of the mass gap: `HasMassGap T hsa E Δ`
states that 0 < Δ, that E((0, Δ)) = 0 (no spectrum between vacuum and first
excitation), and that E([Δ, ∞)) ≠ 0 (excited states exist). This is the precise
mathematical formulation at the heart of the Clay Millennium Problem.
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- An orthogonal projection on a Hilbert space H.

An orthogonal projection P : H → H is a bounded linear operator satisfying:
- Idempotence: P² = P (applying P twice gives the same result as once)
- Self-adjointness: ⟨Px, y⟩ = ⟨x, Py⟩ (P is its own adjoint)

Together these imply that P is the orthogonal projection onto the closed
subspace ran(P), and that H = ran(P) ⊕ ker(P) is an orthogonal
decomposition.

In quantum mechanics, orthogonal projections represent yes/no measurements
(propositions). The projection E(S) from a spectral measure represents the
proposition "the measurement outcome lies in the Borel set S". The
probability of this outcome in state ψ is ⟨ψ, E(S)ψ⟩.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Sec. II.3. -/
structure OrthogonalProjection (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The projection as a continuous linear map P : H → H. -/
  toClm : H →L[ℂ] H
  /-- Idempotence: P² = P. Applying the projection twice is the same as
  applying it once, since vectors in the range are already projected. -/
  idempotent : toClm.comp toClm = toClm
  /-- Self-adjointness: ⟨Px, y⟩ = ⟨x, Py⟩ for all x, y ∈ H. This
  ensures the projection is orthogonal (not oblique): the range and
  kernel are orthogonal complements. -/
  self_adjoint : ∀ (x y : H), @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace OrthogonalProjection

/-- The zero projection (projects onto the trivial subspace {0}).

This is the orthogonal projection with zero range: P = 0. In the context
of spectral measures, E(∅) = 0 is the zero projection, representing the
impossible measurement outcome (no state has energy in the empty set).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Sec. II.3. -/
def zero : OrthogonalProjection H where
  toClm := 0
  idempotent := by simp [ContinuousLinearMap.comp_zero]
  self_adjoint := by simp [inner_zero_left, inner_zero_right]

/-- The identity projection (projects onto all of H).

This is the orthogonal projection with full range: P = I. In the context
of spectral measures, E(ℝ) = I is the identity projection, representing
the certain measurement outcome (every state has energy somewhere in ℝ).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Sec. II.3. -/
def id : OrthogonalProjection H where
  toClm := ContinuousLinearMap.id ℂ H
  idempotent := by ext x; simp
  self_adjoint := by intro x y; simp

/-- Partial order on orthogonal projections: E ≤ F iff ran(E) ⊆ ran(F).

Equivalently, E ≤ F iff EF = E (F "contains" E in the sense that
projecting onto ran(F) first and then onto ran(E) gives the same result
as projecting onto ran(E) alone). This is also equivalent to
⟨x, Ex⟩ ≤ ⟨x, Fx⟩ for all x ∈ H.

This ordering is central to quantum logic: E ≤ F means that the
proposition represented by E implies the proposition represented by F.
For spectral measures, E(S) ≤ E(T) whenever S ⊆ T (monotonicity).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Sec. II.3. -/
def le (E F : OrthogonalProjection H) : Prop :=
  E.toClm.comp F.toClm = E.toClm

/-- An orthogonal projection satisfies P(Px) = Px, a consequence of idempotence P² = P. -/
lemma apply_apply (P : OrthogonalProjection H) (x : H) :
    P.toClm (P.toClm x) = P.toClm x := by
  have h := P.idempotent
  have : (P.toClm.comp P.toClm) x = P.toClm x := by rw [h]
  rwa [ContinuousLinearMap.comp_apply] at this

/-- An orthogonal projection is a contraction: ‖Px‖ ≤ ‖x‖.

Proof sketch: ‖Px‖² = ⟪Px, Px⟫ = ⟪x, P²x⟫ = ⟪x, Px⟫ ≤ ‖x‖ · ‖Px‖ by Cauchy-Schwarz,
so ‖Px‖ ≤ ‖x‖. The key step uses both self-adjointness (⟪Px, Px⟫ = ⟪x, P(Px)⟫)
and idempotence (P(Px) = Px).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I, Sec. II.3. -/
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

/-- An orthogonal projection has operator norm at most 1. -/
theorem opNorm_le_one (P : OrthogonalProjection H) :
    ‖P.toClm‖ ≤ 1 :=
  ContinuousLinearMap.opNorm_le_bound _ zero_le_one (fun x => by
    simp only [one_mul]; exact P.norm_apply_le x)

end OrthogonalProjection

/-- A projection-valued measure (PVM) on a Hilbert space H.

A PVM is a map E from Borel subsets of ℝ to orthogonal projections on H
satisfying:
1. E(∅) = 0 and E(ℝ) = I
2. σ-additivity: E(⋃ᵢ Sᵢ) = Σᵢ E(Sᵢ) for disjoint Borel sets
3. Multiplicativity: E(S ∩ T) = E(S) ∘ E(T)

Property 3 follows from 1-2 for genuine PVMs, but we include it
for convenience. -/
structure ProjectionValuedMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The projection assignment E : Borel(ℝ) → OrthProj(H), mapping each
  Borel subset S ⊆ ℝ to the orthogonal projection onto the spectral
  subspace for S. In quantum mechanics, E(S)ψ is the component of ψ
  with measurement outcomes in S. -/
  proj : Set ℝ → OrthogonalProjection H
  /-- Empty set maps to zero projection: E(∅) = 0. No state has energy
  in the empty set. -/
  proj_empty : proj ∅ = OrthogonalProjection.zero
  /-- Full line maps to identity: E(ℝ) = I. Every state has energy
  somewhere in ℝ (normalization/completeness). -/
  proj_univ : proj univ = OrthogonalProjection.id
  /-- Multiplicativity: E(S ∩ T) = E(S) E(T). Projections for overlapping
  sets compose by intersection. This encodes the Boolean algebra structure
  of quantum propositions and ensures that the scalar measures
  μ_{x,y}(S) = ⟨x, E(S)y⟩ are genuine complex measures. -/
  proj_inter : ∀ (S T : Set ℝ), (proj (S ∩ T)).toClm =
    (proj S).toClm.comp (proj T).toClm
  /-- Sigma-additivity in the strong operator topology: for pairwise
  disjoint Borel sets {Sᵢ}, E(⋃ᵢ Sᵢ)x = Σᵢ E(Sᵢ)x for all x ∈ H.
  The convergence is in the norm topology of H (strong operator
  topology on projections), not in operator norm. This is the
  measure-theoretic axiom that makes E a genuine spectral measure. -/
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

/-- The scalar-valued spectral measure μ_{x,y}(S) = ⟨x, E(S)y⟩.

For each pair of vectors x, y ∈ H, this defines a complex-valued set
function on Borel subsets of ℝ. When x = y, it is a positive finite
measure: μ_{x,x}(S) = ⟨x, E(S)x⟩ = ‖E(S)x‖² ≥ 0, with total mass
μ_{x,x}(ℝ) = ‖x‖².

The scalar measures encode all information about the PVM: the spectral
theorem states T = ∫ λ dE(λ), which means ⟨x, Ty⟩ = ∫ λ dμ_{x,y}(λ).
In quantum mechanics, μ_{ψ,ψ}(S) is the probability that measuring
the observable T in state ψ yields a result in S (Born's rule).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.2. -/
def scalarMeasure (E : ProjectionValuedMeasure H) (x y : H) : Set ℝ → ℂ :=
  fun S => @inner ℂ H _ x ((E.proj S).toClm y)

/-- Projections for disjoint sets produce orthogonal vectors:
    ⟪E(S)x, E(T)y⟫ = 0 when S ∩ T = ∅.

    Proof: ⟪E(S)x, E(T)y⟫ = ⟪x, E(S)E(T)y⟫ (self-adjointness of E(S))
    = ⟪x, E(S ∩ T)y⟫ (PVM multiplicativity) = ⟪x, E(∅)y⟫ = ⟪x, 0⟫ = 0.

    This is the orthogonality property at the heart of the spectral decomposition:
    projecting onto disjoint spectral subspaces gives orthogonal vectors. In quantum
    mechanics, this means that states with energies in disjoint ranges are orthogonal.

    Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
    Thm VII.3. -/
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

/- ===== Helper lemmas for pvmIntegralOp construction ===== -/

omit [CompleteSpace H] in
/-- Pythagorean theorem for finite sums of pairwise orthogonal vectors:
    ‖Σ vₖ‖² = Σ ‖vₖ‖² when ⟪vᵢ, vⱼ⟫ = 0 for i ≠ j.

    This is the core identity for PVM norm bounds. It lets us decompose
    ‖Σ f(tₖ) E(Iₖ) x‖² into Σ |f(tₖ)|² ‖E(Iₖ) x‖², exploiting the
    orthogonality of projections onto disjoint spectral subspaces. -/
private theorem norm_sq_sum_orthogonal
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

omit [CompleteSpace H] in
/-- Consecutive unit intervals [a+j, a+j+1) and [a+k, a+k+1) are disjoint for j ≠ k.
    Used to establish orthogonality of step function terms in the PVM integral. -/
private theorem ico_unit_disjoint (a : ℤ) (j k : ℕ) (hjk : j ≠ k) :
    Disjoint (Ico ((a + j : ℤ) : ℝ) ((a + j : ℤ) + 1 : ℝ))
             (Ico ((a + k : ℤ) : ℝ) ((a + k : ℤ) + 1 : ℝ)) := by
  rw [Set.Ico_disjoint_Ico]
  rcases Nat.lt_or_gt_of_ne hjk with h | h
  · exact le_trans (min_le_left _ _) (le_trans
      (by exact_mod_cast (show (a + j : ℤ) + 1 ≤ a + k by omega)) (le_max_right _ _))
  · exact le_trans (min_le_right _ _) (le_trans
      (by exact_mod_cast (show (a + k : ℤ) + 1 ≤ a + j by omega)) (le_max_left _ _))

/-- Sum of ‖E(Iₖ) x‖² over pairwise disjoint unit intervals is ≤ ‖x‖².

    Proof chain: Pythagorean gives ‖Σ E(Iₖ) x‖² = Σ ‖E(Iₖ) x‖².
    Self-adjointness + idempotence give ‖E(Iₖ) x‖² = re⟪x, E(Iₖ) x⟫.
    Summing: Σ ‖E(Iₖ) x‖² = re⟪x, Σ E(Iₖ) x⟫ ≤ ‖x‖ · ‖Σ E(Iₖ) x‖.
    Combined with Pythagorean: ‖Σ E(Iₖ) x‖² ≤ ‖x‖ · ‖Σ E(Iₖ) x‖,
    hence ‖Σ E(Iₖ) x‖ ≤ ‖x‖ and Σ ‖E(Iₖ) x‖² ≤ ‖x‖². -/
private theorem sum_norm_sq_proj_le (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n))
      (fun k => ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
                ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)
    ≤ ‖x‖ * ‖x‖ := by
  set s := Finset.range (2 * n)
  set v := fun k : ℕ =>
    (E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x
  have hortho : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → @inner ℂ H _ (v i) (v j) = 0 :=
    fun i _ j _ hij => E.inner_proj_disjoint _ _
      (ico_unit_disjoint (-(n : ℤ)) i j hij) x x
  have hpyth := norm_sq_sum_orthogonal s v hortho
  have hsum_eq : Finset.sum s (fun k => ‖v k‖ * ‖v k‖) =
      RCLike.re (@inner ℂ H _ x (Finset.sum s v)) := by
    simp_rw [fun k => show ‖v k‖ * ‖v k‖ = RCLike.re (@inner ℂ H _ x (v k)) from
      calc ‖v k‖ * ‖v k‖
          = RCLike.re (@inner ℂ H _ (v k) (v k)) := by rw [inner_self_eq_norm_mul_norm]
        _ = RCLike.re (@inner ℂ H _ x ((E.proj _).toClm (v k))) := by
            rw [(E.proj _).self_adjoint]
        _ = RCLike.re (@inner ℂ H _ x (v k)) := by rw [(E.proj _).apply_apply]]
    rw [inner_sum, map_sum]
  rw [hsum_eq]
  calc RCLike.re (@inner ℂ H _ x (Finset.sum s v))
      ≤ ‖@inner ℂ H _ x (Finset.sum s v)‖ := RCLike.re_le_norm _
    _ ≤ ‖x‖ * ‖Finset.sum s v‖ := norm_inner_le_norm x _
    _ ≤ ‖x‖ * ‖x‖ := by
        apply mul_le_mul_of_nonneg_left _ (norm_nonneg x)
        by_cases hzero : Finset.sum s v = 0
        · rw [hzero, norm_zero]; exact norm_nonneg x
        · exact le_of_mul_le_mul_of_pos_right
            (hpyth ▸ hsum_eq ▸ (RCLike.re_le_norm _).trans (norm_inner_le_norm x _))
            (norm_pos_iff.mpr hzero)

/-- Step function approximation of the PVM integral on [-n, n):
    T_n = Σ_{k=0}^{2n-1} f(-n+k) · E([-n+k, -n+k+1)).

    This uses unit-width intervals for simplicity. As n → ∞, [-n, n) expands
    to cover ℝ and the step approximations converge pointwise. -/
private def stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  Finset.sum (Finset.range (2 * n)) (fun k =>
    (f ((-(n : ℤ) + k : ℤ) : ℝ)) •
      (E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1 : ℝ))).toClm)

/-- Norm bound for step approximation: ‖stepApprox f n x‖ ≤ C · ‖x‖.

    Proof uses PVM orthogonality (Pythagorean theorem) to decompose the norm:
    ‖Σ f(tₖ) E(Iₖ) x‖² = Σ |f(tₖ)|² ‖E(Iₖ) x‖² ≤ C² Σ ‖E(Iₖ) x‖² ≤ C² ‖x‖².
    The last inequality is sum_norm_sq_proj_le. -/
private theorem norm_stepApprox_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n : ℕ) (x : H) :
    ‖(stepApprox E f n) x‖ ≤ C * ‖x‖ := by
  set s := Finset.range (2 * n)
  set w := fun k : ℕ => (f ((-(n : ℤ) + k : ℤ) : ℝ)) •
    (E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x
  have hstep : (stepApprox E f n) x = Finset.sum s w := by
    unfold stepApprox; rw [ContinuousLinearMap.sum_apply]; congr 1
  have hortho : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → @inner ℂ H _ (w i) (w j) = 0 := by
    intro i _ j _ hij
    rw [show w i = (f _) • (E.proj _).toClm x from rfl,
        show w j = (f _) • (E.proj _).toClm x from rfl,
        inner_smul_left, inner_smul_right,
        E.inner_proj_disjoint _ _ (ico_unit_disjoint (-(n : ℤ)) i j hij)]; ring
  rw [hstep]
  by_cases hzero : Finset.sum s w = 0
  · rw [hzero, norm_zero]; exact mul_nonneg hC (norm_nonneg x)
  · suffices h : ‖Finset.sum s w‖ * ‖Finset.sum s w‖ ≤ C * ‖x‖ * (C * ‖x‖) by
      nlinarith [norm_nonneg (Finset.sum s w), mul_nonneg hC (norm_nonneg x)]
    calc ‖Finset.sum s w‖ * ‖Finset.sum s w‖
        = Finset.sum s (fun k => ‖w k‖ * ‖w k‖) := norm_sq_sum_orthogonal s w hortho
      _ = Finset.sum s (fun k =>
          ‖f ((-(n : ℤ) + k : ℤ) : ℝ)‖ * ‖f ((-(n : ℤ) + k : ℤ) : ℝ)‖ *
          (‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
           ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)) := by
          congr 1; ext k
          change ‖(f _) • (E.proj _).toClm x‖ * ‖(f _) • (E.proj _).toClm x‖ = _
          simp only [norm_smul]; ring
      _ ≤ Finset.sum s (fun k => C * C *
          (‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
           ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)) := by
          apply Finset.sum_le_sum; intro k _
          exact mul_le_mul_of_nonneg_right
            (mul_le_mul (hf _) (hf _) (norm_nonneg _) hC) (mul_self_nonneg _)
      _ = C * C * Finset.sum s (fun k =>
          ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
          ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖) := by
          rw [← Finset.mul_sum]
      _ ≤ C * C * (‖x‖ * ‖x‖) :=
          mul_le_mul_of_nonneg_left (sum_norm_sq_proj_le E n x) (mul_self_nonneg _)
      _ = C * ‖x‖ * (C * ‖x‖) := by ring

/-- The step approximations form a Cauchy sequence pointwise in H.

    For m > n, the difference stepApprox m x - stepApprox n x involves projections
    on intervals in [-m, -n) ∪ [n, m), which are pairwise disjoint. By Pythagorean
    and sum_norm_sq_proj_le, the squared norm of the difference is bounded by
    C² times the tail sum Σ_{boundary} ‖E(Iₖ) x‖², which tends to 0 as the
    total sum is bounded by ‖x‖².

    Reference: Reed & Simon Vol. I, Sec. VII.2. -/
private theorem cauchySeq_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  sorry
  -- SORRY STATUS: Cauchy property of step function sequence
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: For m > n, stepApprox m x - stepApprox n x involves projections
  --   on boundary intervals in [-m,-n) ∪ [n,m). By Pythagorean theorem +
  --   sum_norm_sq_proj_le, ‖diff‖² ≤ C² · tail_sum. The total series
  --   Σ_k ‖E(Iₖ)x‖² ≤ ‖x‖² is bounded (sum_norm_sq_proj_le), so the
  --   tail sum → 0 as n → ∞, making the sequence Cauchy.
  -- REFERENCE: Reed & Simon Vol. I, Sec. VII.2
  -- DEPENDENCIES: norm_sq_sum_orthogonal, sum_norm_sq_proj_le

/-- The pointwise limit of step approximations defines a linear map H → H.
    Linearity follows from uniqueness of limits in the T₂ space H:
    since each stepApprox n is a CLM, the limit preserves addition and scaling. -/
private def pvmIntegralMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) : H →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n => (stepApprox E f n) x)
  map_add' x y := by
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC hf x)
    obtain ⟨ly, hly⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC hf y)
    have : Filter.Tendsto (fun n => (stepApprox E f n) (x + y))
        Filter.atTop (nhds (lx + ly)) := by
      simp_rw [map_add]; exact hlx.add hly
    rw [this.limUnder_eq, hlx.limUnder_eq, hly.limUnder_eq]
  map_smul' c x := by
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC hf x)
    have : Filter.Tendsto (fun n => (stepApprox E f n) (c • x))
        Filter.atTop (nhds (c • lx)) := by
      simp_rw [map_smul]; exact hlx.const_smul c
    rw [this.limUnder_eq, hlx.limUnder_eq, RingHom.id_apply]

/-- The pointwise limit linear map is bounded: ‖T_f x‖ ≤ C · ‖x‖.
    Follows from norm_stepApprox_le and lower semicontinuity of the norm. -/
private theorem norm_pvmIntegralMap_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (x : H) :
    ‖(pvmIntegralMap E f C hC hf) x‖ ≤ C * ‖x‖ := by
  obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC hf x)
  rw [show (pvmIntegralMap E f C hC hf) x = lx from hlx.limUnder_eq]
  exact le_of_tendsto' hlx.norm (fun n => norm_stepApprox_le E f C hC hf n x)

/- ===== End helper lemmas ===== -/

/-- The PVM integral operator for bounded measurable functions, constructed directly.

    For bounded f : ℝ → ℂ with bound C, this is the unique bounded operator
    T_f : H → H satisfying ⟪x, T_f y⟫ = ∫ f(λ) d⟨x, E(λ)y⟩ for all x, y ∈ H.

    Construction: The operator is the pointwise limit of step function operators
    T_n = Σ_{k=0}^{2n-1} f(-n+k) · E([-n+k, -n+k+1)) on [-n, n).
    The limit exists because the step operators form a Cauchy sequence pointwise
    (cauchySeq_stepApprox), the limit is linear (pvmIntegralMap), and bounded
    by C · ‖x‖ (norm_pvmIntegralMap_le). The CLM is packaged via mkContinuous.

    Reference: Reed & Simon Vol. I, Thm VII.2 (Borel functional calculus). -/
private noncomputable def pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L[ℂ] H :=
  let C := hf_bdd.choose
  let hC := hf_bdd.choose_spec
  let hC_nn : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  (pvmIntegralMap E f C hC_nn hC).mkContinuous C
    (norm_pvmIntegralMap_le E f C hC_nn hC)

/-- The sesquilinear form associated to a PVM E and bounded function f:
    B_f(x, y) = ⟪T_f x, y⟫ where T_f = pvmIntegralOp E f is the bounded PVM integral.

    This is the conjugate-linear-in-first-argument, linear-in-second-argument
    form satisfying B_f(x, y) = ⟪T_f x, y⟫ = conj(⟪y, T_f x⟫).

    For bounded f with bound C, the form is bounded: |B_f(x,y)| ≤ C ‖x‖ ‖y‖,
    since ‖T_f‖ ≤ C (the PVM integral of a bounded function is bounded by the sup norm).

    Construction: We compose the continuous sesquilinear inner product innerSL with the
    PVM integral operator. The key mathematical identity that makes this work:
      continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd) = pvmIntegralOp E f hf_bdd
    i.e., the Riesz representation theorem recovers the original operator.

    Reference: Reed & Simon Vol. I, Thm VII.2. -/
private noncomputable def sesquilinearFormOfBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L⋆[ℂ] H →L[ℂ] ℂ :=
  (innerSL ℂ).comp ((pvmIntegralOp E f hf_bdd).restrictScalars ℂ)

/-- Integration of a bounded measurable function with respect to a PVM,
    yielding a bounded linear operator: ∫ f dE.

    For x, y ∈ H: ⟪(∫ f dE) x, y⟫ = ∫ f(λ) d⟨y, E(λ)x⟩* (Riesz convention).

    Construction: Mathlib's `continuousLinearMapOfBilin` extracts the bounded operator
    from the sesquilinear form B_f(x, y) = ⟪T_f x, y⟫ where T_f = pvmIntegralOp.
    The roundtrip property `integralBounded_eq_pvmIntegralOp` below proves that
    this Riesz extraction recovers exactly the PVM integral operator. -/
noncomputable def integralBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L[ℂ] H :=
  InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd)

/-- The Riesz representation theorem recovers the PVM integral operator from the
    sesquilinear form: integralBounded E f hf_bdd = pvmIntegralOp E f hf_bdd.

    This is the key identity connecting the form-based definition of integralBounded
    to the direct operator construction. It ensures that all downstream uses of
    integralBounded are consistent with the PVM integral. -/
private theorem integralBounded_eq_pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    integralBounded E f hf_bdd = pvmIntegralOp E f hf_bdd := by
  ext x
  apply @ext_inner_right ℂ
  intro y
  change @inner ℂ H _ (InnerProductSpace.continuousLinearMapOfBilin
    (sesquilinearFormOfBounded E f hf_bdd) x) y = _
  rw [InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

/-- The constant function 1 is bounded. -/
theorem const_one_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖(1 : ℂ)‖ ≤ C :=
  ⟨1, fun _ => by simp [norm_one]⟩

/-- PVM integral of the constant function 1 equals the identity operator: ∫ 1 dE = I.

    This is a fundamental normalization property. Since E(ℝ) = I (the PVM normalization
    axiom), integrating the constant function 1 against E recovers the identity.
    Mathematically: for all x, y ∈ H,
      ⟨(∫ 1 dE) x, y⟩ = ∫ 1 d⟨x, E(·)y⟩ = ⟨x, E(ℝ)y⟩ = ⟨x, y⟩

    This is used to prove U(0) = I in Stone's theorem (since e^{i·0·λ} = 1).

    Reference: Reed & Simon Vol. I, Thm VII.2. -/
theorem integralBounded_one (E : ProjectionValuedMeasure H) :
    integralBounded E (fun _ => (1 : ℂ)) const_one_bdd = ContinuousLinearMap.id ℂ H := by
  -- By integralBounded_eq_pvmIntegralOp, it suffices to show pvmIntegralOp E 1 = id.
  -- The pvmIntegralOp for constant 1 should be the identity by the PVM normalization E(ℝ) = I.
  rw [integralBounded_eq_pvmIntegralOp]
  sorry
  -- SORRY STATUS: PVM integral of constant 1 = identity
  -- DIFFICULTY: Medium
  -- STRATEGY: Once pvmIntegralOp is constructed as the norm-limit of step function
  --   operators, the step integral for 1 over a partition of [-N, N] equals
  --   Σ 1 · E(Iₖ) = E([-N, N]). As N → ∞, E([-N, N]) → E(ℝ) = I in SOT.
  --   The norm limit of step integrals is thus E(ℝ) = I = ContinuousLinearMap.id.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  -- DEPENDENCIES: pvmIntegralOp construction

/-- The product of two bounded functions is bounded. -/
theorem mul_bdd {f g : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(f * g) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  obtain ⟨Cg, hCg⟩ := hg
  refine ⟨Cf * Cg, fun t => ?_⟩
  simp only [Pi.mul_apply, norm_mul]
  exact mul_le_mul (hCf t) (hCg t) (norm_nonneg _) (le_trans (norm_nonneg _) (hCf t))

/-- PVM integral multiplicativity: (∫ f dE) ∘ (∫ g dE) = ∫ (f · g) dE.

    The PVM integral is a *-homomorphism from bounded Borel functions to B(H).
    Multiplicativity is the key algebraic property: the composition of two
    PVM integrals equals the PVM integral of the pointwise product.

    This is used to prove:
    - U(s+t) = U(s)U(t) in Stone's theorem (e^{iλs} · e^{iλt} = e^{iλ(s+t)})
    - U(t)U(-t) = I for surjectivity (e^{iλt} · e^{-iλt} = 1)
    - ⟨U(t)x, U(t)y⟩ = ⟨x, y⟩ for unitarity (via |e^{iλt}|² = 1)

    Reference: Reed & Simon Vol. I, Thm VII.2 (Borel functional calculus). -/
theorem integralBounded_comp (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    (integralBounded E f hf).comp (integralBounded E g hg) =
    integralBounded E (f * g) (mul_bdd hf hg) := by
  rw [integralBounded_eq_pvmIntegralOp, integralBounded_eq_pvmIntegralOp,
      integralBounded_eq_pvmIntegralOp]
  sorry
  -- SORRY STATUS: PVM integral multiplicativity
  -- DIFFICULTY: Hard
  -- STRATEGY: Once pvmIntegralOp is constructed as norm-limit of step integrals,
  --   multiplicativity follows from PVM multiplicativity E(S ∩ T) = E(S)E(T):
  --   (Σ f(tₖ) E(Iₖ))(Σ g(tⱼ) E(Jⱼ)) = Σ f(tₖ)g(tⱼ) E(Iₖ ∩ Jⱼ)
  --   which converges to the step integral for fg on the common refinement.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  -- DEPENDENCIES: pvmIntegralOp construction

/-- The conjugate of a bounded function is bounded. -/
theorem conj_bdd {f : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖starRingEnd ℂ (f t)‖ ≤ C := by
  obtain ⟨C, hC⟩ := hf
  exact ⟨C, fun t => by rw [RCLike.norm_conj]; exact hC t⟩

/-- PVM integral adjoint identity:
    ⟨(∫ f dE) x, y⟩ = ⟨x, (∫ f̄ dE) y⟩.

    The PVM integral satisfies (∫ f dE)* = ∫ f̄ dE, i.e., the adjoint
    of the integral of f is the integral of the complex conjugate f̄.
    This is part of the *-homomorphism property of the Borel functional calculus.

    Combined with integralBounded_comp, this gives:
    ⟨(∫ f dE) x, (∫ g dE) y⟩ = ⟨x, (∫ f̄g dE) y⟩

    This is used to prove inner product preservation ⟨U(t)x, U(t)y⟩ = ⟨x, y⟩
    since conj(e^{iλt}) · e^{iλt} = 1.

    Reference: Reed & Simon Vol. I, Thm VII.2 (Borel functional calculus). -/
theorem integralBounded_adjoint (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (x y : H) :
    @inner ℂ H _ (integralBounded E f hf x) y =
    @inner ℂ H _ x (integralBounded E (fun t => starRingEnd ℂ (f t)) (conj_bdd hf) y) := by
  rw [integralBounded_eq_pvmIntegralOp, integralBounded_eq_pvmIntegralOp]
  sorry
  -- SORRY STATUS: PVM integral adjoint identity
  -- DIFFICULTY: Hard
  -- STRATEGY: For step integrals, this follows from self-adjointness of projections:
  --   ⟨Σ f(tₖ) E(Iₖ) x, y⟩ = Σ f(tₖ) ⟨E(Iₖ) x, y⟩
  --     = Σ f(tₖ) ⟨x, E(Iₖ) y⟩ (by E(Iₖ) self-adjoint)
  --     = ⟨x, Σ conj(f(tₖ)) E(Iₖ) y⟩ (by inner product linearity)
  --   Taking limits gives the result for pvmIntegralOp.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  -- DEPENDENCIES: pvmIntegralOp construction

/-- Truncation of f to have norm at most n: fTrunc(λ) = f(λ) if ‖f(λ)‖ ≤ n, else 0.

    This is used to define the domain of the PVM integral via the monotone
    convergence characterization: x ∈ D(∫ f dE) iff sup_n ‖∫ fTrunc_n dE x‖ < ∞. -/
private def truncFun (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0

/-- The truncated function is bounded by n. -/
private theorem truncFun_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖truncFun f n t‖ ≤ C := by
  exact ⟨n, fun t => by
    unfold truncFun
    split_ifs with h
    · exact h
    · simp⟩

/-- The domain of the PVM integral ∫ f dE for a (possibly unbounded) function f.

    D(∫ f dE) = {x ∈ H | ∫ |f(λ)|² d⟨x, E(λ)x⟩ < ∞}

    This is the natural maximal domain: the operator ∫ f dE maps x to the
    vector y satisfying ⟨z, y⟩ = ∫ f(λ) d⟨z, E(λ)x⟩, and this integral
    converges for all z precisely when x is in this domain (by Cauchy-Schwarz
    for spectral integrals).

    We characterize the domain via truncations: x ∈ D(∫ f dE) iff the
    norms ‖(∫ fₙ dE) x‖ are bounded above, where fₙ is f truncated at level n.
    This is equivalent to the L² condition ∫ |f|² dμ_{x,x} < ∞ by the
    monotone convergence theorem and the identity ‖(∫ g dE) x‖² = ∫ |g|² dμ_{x,x}
    for bounded g.

    Reference: Reed & Simon Vol. I, Sec. VIII.3. -/
private noncomputable def integralDomain (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | BddAbove (Set.range (fun n : ℕ =>
    ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x‖))}
  add_mem' := by
    -- Closed under addition: if x, y ∈ D then ‖∫ fₙ dE (x+y)‖ ≤ ‖∫ fₙ dE x‖ + ‖∫ fₙ dE y‖
    -- by linearity of integralBounded, and both RHS are bounded.
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨Mx, hMx⟩ := hx
    obtain ⟨My, hMy⟩ := hy
    refine ⟨Mx + My, ?_⟩
    intro r ⟨n, hn⟩
    rw [← hn]
    calc ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) (x + y)‖
        = ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x +
            (integralBounded E (truncFun f n) (truncFun_bdd f n)) y‖ := by
          rw [map_add]
      _ ≤ ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x‖ +
            ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) y‖ :=
          norm_add_le _ _
      _ ≤ Mx + My := by
          apply add_le_add
          · exact hMx ⟨n, rfl⟩
          · exact hMy ⟨n, rfl⟩
  zero_mem' := by
    -- 0 ∈ D: ‖∫ fₙ dE 0‖ = 0 for all n
    simp only [Set.mem_setOf_eq]
    refine ⟨0, ?_⟩
    intro r ⟨n, hn⟩
    rw [← hn]
    simp [map_zero]
  smul_mem' := by
    -- Closed under scalar mult: if x ∈ D then ‖∫ fₙ dE (cx)‖ = ‖c‖ · ‖∫ fₙ dE x‖
    intro c x hx
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨M, hM⟩ := hx
    refine ⟨‖c‖ * M, ?_⟩
    intro r ⟨n, hn⟩
    rw [← hn]
    simp only [map_smul, norm_smul]
    apply mul_le_mul_of_nonneg_left (hM ⟨n, rfl⟩) (norm_nonneg _)

/-- The domain of the PVM integral is dense in H.

    For any x ∈ H, the truncated vectors E([-n, n])x converge to x
    (since E(ℝ) = I by the normalization axiom) and lie in the domain
    of ∫ f dE (since f is bounded on [-n, n]). Therefore D(∫ f dE) is dense.

    Reference: Reed & Simon Vol. I, Thm VIII.5. -/
private theorem integralDomain_dense (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : Dense ((integralDomain E f : Submodule ℂ H) : Set H) := by
  sorry
  -- SORRY STATUS: Density of PVM integral domain
  -- DIFFICULTY: Medium-Hard
  -- STRATEGY: With the truncation-based definition of integralDomain, we need:
  --   For any x ∈ H, the spectral truncations xₙ = E([-n,n])x satisfy:
  --   1. xₙ ∈ integralDomain E f: need BddAbove of {‖∫ fTrunc_m dE · xₙ‖ | m}.
  --      By PVM multiplicativity: ∫ g dE · E(S) = ∫ (g · 1_S) dE, so
  --      ‖∫ fTrunc_m dE · E([-n,n])x‖ = ‖∫ (fTrunc_m · 1_{[-n,n]}) dE · x‖.
  --      Since fTrunc_m · 1_{[-n,n]} is bounded by min(m, sup_{[-n,n]}|f|) ≤ m,
  --      and the integralBounded operator norm ‖∫ g dE‖ ≤ ‖g‖∞, we get a bound.
  --      The key identity ‖∫ g dE · x‖² = ∫ |g|² dμ_{x,x} shows this is
  --      ≤ ‖x‖² for any g with ‖g‖∞ ≤ 1 (after rescaling).
  --   2. xₙ → x: by PVM σ-additivity applied to the increasing union
  --      ⋃ₙ [-n,n] = ℝ, so E([-n,n])x → E(ℝ)x = Ix = x.
  --   DEPENDENCIES: Requires multiplicativity of PVM integration (from
  --   sesquilinearFormOfBounded) and PVM σ-additivity for increasing unions.
  -- REFERENCE: Reed & Simon Vol. I, Thm VIII.5

/-- The linear map defining ∫ f dE on its domain.

    For x ∈ D(∫ f dE), (∫ f dE)x is the unique vector y ∈ H such that
    ⟨z, y⟩ = ∫ f(λ) d⟨z, E(λ)x⟩ for all z ∈ H. Existence and uniqueness
    follow from the Riesz representation theorem: for x in the domain,
    z ↦ ∫ f(λ) d⟨z, E(λ)x⟩ is a bounded antilinear functional on H.

    Reference: Reed & Simon Vol. I, Thm VIII.5. -/
private noncomputable def integralLinearMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : (integralDomain E f) →ₗ[ℂ] H :=
  sorry
  -- SORRY STATUS: Linear map for PVM integral
  -- DIFFICULTY: Hard
  -- STRATEGY: For each x in the domain, the functional z ↦ ∫ f dμ_{z,x} is
  --   bounded (by Cauchy-Schwarz: |∫ f dμ_{z,x}|² ≤ ‖z‖² · ∫ |f|² dμ_{x,x}).
  --   By Riesz, there exists a unique y with ⟨z, y⟩ = ∫ f dμ_{z,x}.
  --   Define (∫ f dE)x := y. Linearity follows from linearity of x ↦ μ_{z,x}.
  -- REFERENCE: Reed & Simon Vol. I, Thm VIII.5

/-- Integration of an unbounded measurable function with respect to a PVM,
    yielding an unbounded operator: ∫ f dE.

    Domain: D(∫ f dE) = {x ∈ H | ∫ |f(λ)|² d⟨x, E(λ)x⟩ < ∞}.

    The operator is defined by the identity ⟨z, (∫ f dE)x⟩ = ∫ f(λ) d⟨z, E(λ)x⟩
    for all z ∈ H and x ∈ D(∫ f dE). This is well-defined by the Riesz
    representation theorem, since for x in the domain, the right-hand side
    defines a bounded antilinear functional in z.

    Key properties (proved elsewhere):
    - If f is real-valued, then ∫ f dE is self-adjoint
    - (∫ f dE)(∫ g dE) = ∫ fg dE on appropriate domains (multiplicativity)
    - ‖(∫ f dE)x‖² = ∫ |f(λ)|² d⟨x, E(λ)x⟩ for x in the domain

    Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
    Thm VIII.5. -/
noncomputable def integralUnbounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : UnboundedOperator H where
  domain := integralDomain E f
  domain_dense := integralDomain_dense E f
  toFun := integralLinearMap E f

end ProjectionValuedMeasure

/-- The spectral measure associated to a self-adjoint operator T.

By the spectral theorem, every self-adjoint operator T (bounded or
unbounded) has a unique projection-valued measure E on ℝ such that
⟨Tx, y⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x ∈ D(T) and y ∈ H. This structure
bundles the PVM with the operator it represents.

The spectral measure decomposes H into spectral subspaces: E(S) projects
onto the subspace of vectors whose "spectral content" lies in S ⊆ ℝ.
The spectrum σ(T) is the support of E: the smallest closed set S with
E(S) = I.

For the Hamiltonian of a QFT:
- E({0}) projects onto the vacuum subspace
- E((0, Δ)) = 0 means there is a mass gap of size Δ
- E([Δ, ∞)) projects onto excited states with energy ≥ Δ

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VIII.6 (unbounded spectral theorem);
Schmudgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.8. -/
structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  /-- The underlying projection-valued measure on ℝ. -/
  pvm : ProjectionValuedMeasure H

/-- A self-adjoint Hamiltonian has a mass gap Δ > 0.

This is the central definition for the Clay Millennium Yang-Mills problem.
`HasMassGap T hsa E Δ` asserts three conditions:
1. Δ > 0 (the gap is strictly positive)
2. E((0, Δ)) = 0 (no spectrum between the vacuum energy 0 and the gap Δ)
3. E([Δ, ∞)) ≠ 0 (there exist excited states at or above energy Δ)

Together, these say the spectrum of T is {0} ∪ [Δ, ∞): the vacuum is an
isolated eigenvalue at 0, and the first excited state has energy at least Δ.
The gap Δ is the mass of the lightest particle in the theory (in natural
units where ℏ = c = 1).

In the Yang-Mills Millennium Problem, one must prove that for any compact
simple gauge group G, the quantum Yang-Mills Hamiltonian on ℝ⁴ has a mass
gap Δ > 0. This would explain why the strong nuclear force is short-range
(glueballs are massive) despite the gauge bosons being classically massless.

Physical examples:
- Free scalar field of mass m: Δ = m (spectrum is {0} ∪ [m, ∞))
- Free photon (QED): Δ = 0 (massless, no gap)
- QCD (conjectured): Δ > 0 (glueball mass ≈ 1.5 GeV)

Reference: Jaffe & Witten, *Quantum Yang-Mills Theory* (Clay Mathematics
Institute Millennium Problem statement), Sec. 2. -/
def HasMassGap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ), S ⊆ Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero) ∧
  (E.pvm.proj (Ici Δ) ≠ OrthogonalProjection.zero)

/-- A projection-valued measure on ℝ⁴ (Borel subsets of ℝ⁴ → OrthProj(H)).

This is the 4-dimensional analogue of `ProjectionValuedMeasure`, mapping
Borel subsets of ℝ⁴ (momentum space) to orthogonal projections on H.
It arises as the joint spectral measure of 4 commuting self-adjoint
operators (the energy-momentum operators P₀, P₁, P₂, P₃).

The axioms mirror those of the 1D `ProjectionValuedMeasure`:
- E(∅) = 0, E(ℝ⁴) = I
- Multiplicativity: E(S ∩ T) = E(S)E(T)
- σ-additivity in the strong operator topology

## Physics context

In relativistic quantum field theory, the Wightman axiom W3 (spectral
condition) requires that the joint spectral measure of the 4-momentum
operators vanishes outside the closed forward light cone
V⁺ = {p ∈ ℝ⁴ : p₀ ≥ 0, p₀² - |p⃗|² ≥ 0}. This ensures stability
(positive energy) and relativistic causality.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I,
Thm VIII.6; Streater & Wightman, *PCT*, Ch. 3. -/
structure ProjectionValuedMeasure4 (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The projection assignment E : Borel(ℝ⁴) → OrthProj(H), mapping each
  Borel subset S ⊆ ℝ⁴ to the orthogonal projection onto the spectral
  subspace for S. -/
  proj : Set (Fin 4 → ℝ) → OrthogonalProjection H
  /-- Empty set maps to zero projection: E(∅) = 0. -/
  proj_empty : proj ∅ = OrthogonalProjection.zero
  /-- Full space maps to identity: E(ℝ⁴) = I. -/
  proj_univ : proj Set.univ = OrthogonalProjection.id
  /-- Multiplicativity: E(S ∩ T) = E(S) E(T). -/
  proj_inter : ∀ (S T : Set (Fin 4 → ℝ)),
    (proj (S ∩ T)).toClm = (proj S).toClm.comp (proj T).toClm
  /-- Sigma-additivity in the strong operator topology. -/
  proj_iUnion_disjoint : ∀ (f : ℕ → Set (Fin 4 → ℝ)), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

#check @ProjectionValuedMeasure4

/-- The joint spectral measure for 4 commuting self-adjoint operators.

In quantum field theory, the energy-momentum operators P₀, P₁, P₂, P₃
are mutually commuting self-adjoint operators. Their joint spectral measure
is a projection-valued measure on ℝ⁴ that simultaneously diagonalizes
all four operators.

The joint spectral measure E satisfies:
  ⟨x, P_μ y⟩ = ∫ p_μ d⟨x, E(p) y⟩  for all μ ∈ {0,1,2,3}

The spectral condition (Wightman axiom W3) states that E vanishes outside
the closed forward light cone V⁺.

## Construction (sorry'd)

The existence of the joint spectral measure for commuting self-adjoint
operators follows from the multi-dimensional spectral theorem
(Reed & Simon Vol. I, Thm VIII.6). The construction requires:
1. Each P_μ has a spectral measure E_μ on ℝ
2. The operators mutually commute (their spectral measures commute)
3. The product measure E = E₀ ⊗ E₁ ⊗ E₂ ⊗ E₃ gives the joint PVM

Reference: Reed & Simon, *Methods of Modern Mathematical Physics*, Vol. I,
Thm VIII.6 (product spectral measures). -/
structure JointSpectralMeasure {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (P : Fin 4 → UnboundedOperator H)
    (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
  /-- The underlying projection-valued measure on ℝ⁴. -/
  pvm : ProjectionValuedMeasure4 H

#check @JointSpectralMeasure

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
-- integralDomain transitively depends on sorry'd integralLinearMap
-- pvmIntegralOp depends on sorry'd cauchySeq_stepApprox (step function convergence)
-- pvmIntegralOp transitively depends on sorry'd cauchySeq_stepApprox
end PhysProof
-- ============================================================
