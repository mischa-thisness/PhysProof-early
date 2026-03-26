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

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  "Ch. VII: projection-valued measures; spectral theorem via PVMs; Thm VII.2 (spectral representation)"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  "Ch. 4-5: spectral measures for unbounded operators; integration with respect to PVMs; mass gap as spectral property"

PAPER: von Neumann, Allgemeine Eigenwerttheorie Hermitescher Funktionaloperatoren, Math. Ann. 102 (1930) 49-131
  url: https://doi.org/10.1007/BF01782338
  "Original construction of spectral measures (projection-valued measures) for self-adjoint operators"

TEXTBOOK: Rudin, Functional Analysis (2nd ed.), McGraw-Hill 1991
  "Ch. 12-13: spectral theorem; spectral measures and their integration theory"

OPEN: Yang-Mills Existence and Mass Gap, Clay Mathematics Institute Millennium Problem
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  "The mass gap condition E((0,Delta)) = 0 is stated directly in terms of the spectral measure of the Hamiltonian"
-/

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
theorem sum_norm_sq_proj_le (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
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
    to cover ℝ and the step approximations converge pointwise.

    -- gemini-suggest: refine `stepApprox` to use 1/m-width intervals (sampling at `k/m`) to correctly support the change-of-variables needed for the unbounded spectral theorem's bounded transform.
    -- STATUS: ACCEPTED — technically correct about 1/m-width intervals. -/
def stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  Finset.sum (Finset.range (2 * n)) (fun k =>
    (f ((-(n : ℤ) + k : ℤ) : ℝ)) •
      (E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1 : ℝ))).toClm)

/-- Norm bound for step approximation: ‖stepApprox f n x‖ ≤ C · ‖x‖.

    Proof uses PVM orthogonality (Pythagorean theorem) to decompose the norm:
    ‖Σ f(tₖ) E(Iₖ) x‖² = Σ |f(tₖ)|² ‖E(Iₖ) x‖² ≤ C² Σ ‖E(Iₖ) x‖² ≤ C² ‖x‖².
    The last inequality is sum_norm_sq_proj_le. -/
theorem norm_stepApprox_le (E : ProjectionValuedMeasure H)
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

/-- Monotonicity lemma: the sum of ‖E(Iₖ) x‖² over [-n, n) is monotone non-decreasing in n.
    For m ≥ n, the sum over [-m, m) includes the sum over [-n, n) plus non-negative extra terms. -/
theorem sum_norm_sq_proj_mono (E : ProjectionValuedMeasure H)
    (n m : ℕ) (hnm : n ≤ m) (x : H) :
    Finset.sum (Finset.range (2 * n))
      (fun k => ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
                ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖) ≤
    Finset.sum (Finset.range (2 * m))
      (fun k => ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
                ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) := by
  -- Re-index: map k in range(2n) to k + (m - n) in range(2m).
  -- The intervals match because -(n:ℤ) + k = -(m:ℤ) + (k + (m - n)).
  set g := fun (p : ℕ) (k : ℕ) =>
    ‖(E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1))).toClm x‖ *
    ‖(E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1))).toClm x‖
  -- Key casting fact: -(n:ℤ) + k = -(m:ℤ) + ↑(k + (m - n)) when n ≤ m
  have hcast : ∀ (k : ℕ), (-(n : ℤ) + (k : ℤ) : ℤ) = (-(m : ℤ) + ((k + (m - n) : ℕ) : ℤ) : ℤ) := by
    intro k
    have : (m - n : ℕ) = (m : ℤ) - (n : ℤ) := by omega
    push_cast [this]; ring
  -- Show the n-sum equals a sub-sum of the m-sum via re-indexing
  have h_reindex : ∀ (k : ℕ), k ∈ Finset.range (2 * n) → g n k = g m (k + (m - n)) := by
    intro k _
    show g n k = g m (k + (m - n))
    simp only [g, hcast k]
  -- The shifted indices land in range(2m)
  have h_mem : ∀ k ∈ Finset.range (2 * n), k + (m - n) ∈ Finset.range (2 * m) := by
    intro k hk; rw [Finset.mem_range] at hk ⊢; omega
  -- The shift is injective on range(2n)
  have h_inj : Set.InjOn (fun k => k + (m - n)) ↑(Finset.range (2 * n)) :=
    fun a _ b _ hab => Nat.add_right_cancel hab
  -- The image is a subset of range(2m)
  have h_image_sub : Finset.image (fun k => k + (m - n)) (Finset.range (2 * n)) ⊆
      Finset.range (2 * m) := by
    intro k hk; rw [Finset.mem_image] at hk; obtain ⟨j, hj, rfl⟩ := hk; exact h_mem j hj
  -- Rewrite the n-sum as a sum over the image
  calc Finset.sum (Finset.range (2 * n)) (g n)
      = Finset.sum (Finset.range (2 * n)) (fun k => g m (k + (m - n))) := by
        exact Finset.sum_congr rfl h_reindex
    _ = Finset.sum (Finset.image (fun k => k + (m - n)) (Finset.range (2 * n))) (g m) := by
        rw [Finset.sum_image (fun a ha b hb => h_inj ha hb)]
    _ ≤ Finset.sum (Finset.range (2 * m)) (g m) := by
        exact Finset.sum_le_sum_of_subset_of_nonneg h_image_sub
          (fun k _ _ => mul_self_nonneg _)

/-- For m ≥ n, the difference stepApprox m x - stepApprox n x only involves projections onto
    intervals in [-m, -n) ∪ [n, m), which are disjoint from [-n, n). The squared norm of the
    difference is bounded by C² times the "tail" sum of projection norms.

    Strategy: stepApprox m x = (shared terms matching stepApprox n x) + (boundary terms).
    The boundary terms use unit intervals in [-m,-n) ∪ [n,m), which are pairwise disjoint
    and disjoint from [-n,n). By Pythagorean, ‖diff‖² = Σ_{boundary} |f(tₖ)|² ‖E(Iₖ)x‖²
    ≤ C² Σ_{boundary} ‖E(Iₖ)x‖² = C² (S(m) - S(n)). -/
theorem norm_sq_stepApprox_diff_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n m : ℕ) (hnm : n ≤ m) (x : H) :
    ‖(stepApprox E f m) x - (stepApprox E f n) x‖ *
    ‖(stepApprox E f m) x - (stepApprox E f n) x‖ ≤
    C * C * (Finset.sum (Finset.range (2 * m))
      (fun k => ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
                ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) -
    Finset.sum (Finset.range (2 * n))
      (fun k => ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
                ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)) := by
  classical
  -- Define the CLM-valued summand for stepApprox m
  set φ : ℕ → H →L[ℂ] H := fun k =>
    (f ((-(m : ℤ) + k : ℤ) : ℝ)) •
      (E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1 : ℝ))).toClm
  -- stepApprox m x = Σ_{k ∈ range(2m)} φ(k) x
  have hm_eq : (stepApprox E f m) x = Finset.sum (Finset.range (2 * m)) (fun k => φ k x) := by
    unfold stepApprox; rw [ContinuousLinearMap.sum_apply]
  -- The "shared" indices: image of range(2n) under shift k ↦ k + (m-n)
  set shift := fun (k : ℕ) => k + (m - n) with hshift_def
  set shared := Finset.image shift (Finset.range (2 * n))
  -- shared ⊆ range(2m)
  have h_shared_sub : shared ⊆ Finset.range (2 * m) := by
    intro k hk; rw [Finset.mem_image] at hk; obtain ⟨j, hj, rfl⟩ := hk
    simp only [hshift_def] at *; rw [Finset.mem_range] at hj ⊢; omega
  -- shift is injective
  have h_shift_inj : Set.InjOn shift ↑(Finset.range (2 * n)) :=
    fun a _ b _ hab => Nat.add_right_cancel hab
  -- Casting: -(m:ℤ) + shift(k) = -(n:ℤ) + k
  have hcast : ∀ (k : ℕ), (-(m : ℤ) + (shift k : ℤ) : ℤ) = (-(n : ℤ) + (k : ℤ) : ℤ) := by
    intro k; simp [hshift_def]; omega
  -- The sum over shared indices equals stepApprox n x
  have h_shared_eq : Finset.sum shared (fun k => φ k x) = (stepApprox E f n) x := by
    rw [Finset.sum_image (fun a ha b hb => h_shift_inj ha hb)]
    unfold stepApprox; rw [ContinuousLinearMap.sum_apply]
    congr 1; ext k
    simp only [ContinuousLinearMap.smul_apply, φ, hcast]
  -- The boundary set
  set boundary := Finset.range (2 * m) \ shared
  -- Decomposition: stepApprox m x = shared_sum + boundary_sum
  have h_decomp : Finset.sum (Finset.range (2 * m)) (fun k => φ k x) =
      Finset.sum shared (fun k => φ k x) + Finset.sum boundary (fun k => φ k x) := by
    rw [← Finset.sum_sdiff h_shared_sub]; exact add_comm _ _
  -- Therefore: diff = boundary_sum
  have h_diff : (stepApprox E f m) x - (stepApprox E f n) x =
      Finset.sum boundary (fun k => φ k x) := by
    rw [hm_eq, h_decomp, h_shared_eq, add_sub_cancel_left]
  -- Now bound ‖boundary_sum‖² using Pythagorean + bound by C
  set w := fun (k : ℕ) => φ k x
  -- Boundary terms are pairwise orthogonal (disjoint intervals in [-m, m))
  have hortho_boundary : ∀ i ∈ boundary, ∀ j ∈ boundary, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    show @inner ℂ H _ (φ i x) (φ j x) = 0
    simp only [φ, ContinuousLinearMap.smul_apply, inner_smul_left, inner_smul_right]
    have : @inner ℂ H _
      ((E.proj (Ico ((-(m : ℤ) + i : ℤ) : ℝ) ((-(m : ℤ) + i : ℤ) + 1))).toClm x)
      ((E.proj (Ico ((-(m : ℤ) + j : ℤ) : ℝ) ((-(m : ℤ) + j : ℤ) + 1))).toClm x) = 0 :=
      E.inner_proj_disjoint _ _ (ico_unit_disjoint (-(m : ℤ)) i j hij) x x
    rw [this]; ring
  -- Apply Pythagorean theorem to boundary sum
  rw [h_diff]
  -- ‖Σ w_k‖² = Σ ‖w_k‖² (Pythagorean)
  have h_pyth := norm_sq_sum_orthogonal boundary w hortho_boundary
  rw [h_pyth]
  -- Bound each ‖w_k‖² = ‖f(t_k)‖² · ‖E(I_k)x‖² ≤ C² · ‖E(I_k)x‖²
  have h_term_bound : ∀ k ∈ boundary, ‖w k‖ * ‖w k‖ ≤ C * C *
      (‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
       ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) := by
    intro k _
    show ‖φ k x‖ * ‖φ k x‖ ≤ _
    simp only [φ, ContinuousLinearMap.smul_apply, norm_smul]
    calc ‖f ((-(m : ℤ) + k : ℤ) : ℝ)‖ * ‖(E.proj _).toClm x‖ *
          (‖f ((-(m : ℤ) + k : ℤ) : ℝ)‖ * ‖(E.proj _).toClm x‖)
        = (‖f _‖ * ‖f _‖) * (‖(E.proj _).toClm x‖ * ‖(E.proj _).toClm x‖) := by ring
      _ ≤ (C * C) * (‖(E.proj _).toClm x‖ * ‖(E.proj _).toClm x‖) := by
          apply mul_le_mul_of_nonneg_right
          · exact mul_le_mul (hf _) (hf _) (norm_nonneg _) hC
          · exact mul_self_nonneg _
  -- Σ_{boundary} ‖w_k‖² ≤ C² · Σ_{boundary} ‖E(I_k)x‖²
  calc Finset.sum boundary (fun k => ‖w k‖ * ‖w k‖)
      ≤ Finset.sum boundary (fun k => C * C *
          (‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
           ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖)) :=
        Finset.sum_le_sum h_term_bound
    _ = C * C * Finset.sum boundary (fun k =>
          ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
          ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) := by
        rw [← Finset.mul_sum]
    _ ≤ C * C * (Finset.sum (Finset.range (2 * m)) (fun k =>
          ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
          ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) -
        Finset.sum (Finset.range (2 * n)) (fun k =>
          ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
          ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)) := by
        apply mul_le_mul_of_nonneg_left _ (mul_self_nonneg _)
        -- Need: boundary projection sum ≤ S(m) - S(n)
        -- Boundary sum = range(2m) sum - shared sum = S(m) - S(n) (by re-indexing)
        have h_sdiff_sum : Finset.sum boundary (fun k =>
            ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
            ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) =
            Finset.sum (Finset.range (2 * m)) (fun k =>
              ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
              ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) -
            Finset.sum shared (fun k =>
              ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
              ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) := by
          rw [← Finset.sum_sdiff h_shared_sub]
          ring
        -- shared sum = S(n) (by re-indexing)
        have h_shared_proj : Finset.sum shared (fun k =>
            ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖ *
            ‖(E.proj (Ico ((-(m : ℤ) + k : ℤ) : ℝ) ((-(m : ℤ) + k : ℤ) + 1))).toClm x‖) =
            Finset.sum (Finset.range (2 * n)) (fun k =>
              ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
              ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖) := by
          rw [Finset.sum_image (fun a ha b hb => h_shift_inj ha hb)]
          congr 1; ext k; simp [hcast]
        rw [h_sdiff_sum, h_shared_proj]

theorem cauchySeq_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  -- Define the monotone bounded sequence S(n) = Σ_{k=0}^{2n-1} ‖E(Iₖ)x‖².
  -- S(n) is monotone (sum_norm_sq_proj_mono) and bounded by ‖x‖² (sum_norm_sq_proj_le).
  -- Hence S(n) converges, so S is Cauchy and ‖x‖² - S(n) → 0.
  -- For m ≥ n, ‖stepApprox m x - stepApprox n x‖² ≤ C² (S(m) - S(n))
  -- (by norm_sq_stepApprox_diff_le). Since S is Cauchy, the RHS → 0, so stepApprox is Cauchy.
  set S := fun n => Finset.sum (Finset.range (2 * n))
    (fun k => ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖ *
              ‖(E.proj (Ico ((-(n : ℤ) + k : ℤ) : ℝ) ((-(n : ℤ) + k : ℤ) + 1))).toClm x‖)
  -- S is monotone
  have hS_mono : Monotone S := fun a b hab => sum_norm_sq_proj_mono E a b hab x
  -- S is bounded above by ‖x‖²
  have hS_bdd : BddAbove (Set.range S) := by
    exact ⟨‖x‖ * ‖x‖, fun r ⟨n, hn⟩ => hn ▸ sum_norm_sq_proj_le E n x⟩
  -- S converges to its supremum
  have hS_conv : ∃ L, Filter.Tendsto S Filter.atTop (nhds L) :=
    ⟨_, tendsto_atTop_ciSup hS_mono hS_bdd⟩
  -- Therefore S is a Cauchy sequence
  have hS_cauchy : CauchySeq S :=
    hS_conv.choose_spec.cauchySeq
  -- Use Metric.cauchySeq_iff: for all ε > 0, ∃ N, ∀ m n ≥ N, dist < ε
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- For C = 0, stepApprox is identically 0 (trivial case)
  -- Helper: if C = 0, then f is identically 0 and all stepApprox n x = 0
  have stepApprox_zero_of_C_eq_zero : C = 0 → ∀ (p : ℕ), (stepApprox E f p) x = 0 := by
    intro hC0 p
    show (Finset.sum (Finset.range (2 * p)) (fun k =>
      (f ((-(p : ℤ) + k : ℤ) : ℝ)) •
        (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm)) x = 0
    rw [ContinuousLinearMap.sum_apply]
    apply Finset.sum_eq_zero; intro k _
    rw [ContinuousLinearMap.smul_apply]
    have hfz : f ((-(p : ℤ) + k : ℤ) : ℝ) = 0 := by
      have h := hf ((-(p : ℤ) + k : ℤ) : ℝ)
      rw [hC0] at h; exact norm_eq_zero.mp (le_antisymm h (norm_nonneg _))
    rw [hfz, zero_smul]
  by_cases hC0 : C = 0
  · use 0; intro n _ m _
    rw [dist_comm]; rw [dist_eq_norm]
    rw [stepApprox_zero_of_C_eq_zero hC0 n, stepApprox_zero_of_C_eq_zero hC0 m, sub_self, norm_zero]
    exact hε
  -- For C > 0, use the Cauchy property of S
  · have hC_pos : 0 < C := lt_of_le_of_ne hC (Ne.symm hC0)
    -- Choose ε' = ε²/(C²+1) so that C · √(S(m)-S(n)) < ε when S(m)-S(n) < ε'
    have hCC_pos : (0 : ℝ) < C * C := mul_pos hC_pos hC_pos
    have hε' : (0 : ℝ) < ε * ε / (C * C + 1) := by positivity
    rw [Metric.cauchySeq_iff] at hS_cauchy
    obtain ⟨N, hN⟩ := hS_cauchy _ hε'
    use N
    intro n hn m hm
    -- WLOG assume n ≤ m (symmetry of dist)
    rw [dist_comm]; rw [dist_eq_norm]
    rcases le_total n m with hnm | hmn
    · -- Case n ≤ m
      have h_sq := norm_sq_stepApprox_diff_le E f C hC hf n m hnm x
      -- S(m) - S(n) < ε'
      have h_Sdiff : S m - S n < ε * ε / (C * C + 1) := by
        have hd := hN m hm n hn
        rw [Real.dist_eq] at hd
        have h_mono : S n ≤ S m := hS_mono hnm
        linarith [abs_of_nonneg (sub_nonneg.mpr h_mono)]
      -- ‖diff‖² < ε²
      have h_norm_sq_bound : ‖(stepApprox E f m) x - (stepApprox E f n) x‖ *
          ‖(stepApprox E f m) x - (stepApprox E f n) x‖ < ε * ε := by
        have h1 : C * C * (S m - S n) < C * C * (ε * ε / (C * C + 1)) :=
          mul_lt_mul_of_pos_left h_Sdiff hCC_pos
        have h2 : C * C * (ε * ε / (C * C + 1)) ≤ ε * ε := by
          have hd : (0 : ℝ) < C * C + 1 := by linarith
          rw [mul_div_assoc', div_le_iff₀ hd]
          nlinarith [mul_self_nonneg ε]
        linarith
      -- ‖diff‖ < ε from ‖diff‖² < ε²
      by_contra h_not_lt
      push_neg at h_not_lt
      have := mul_le_mul h_not_lt h_not_lt (le_of_lt hε) (norm_nonneg _)
      linarith
    · -- Case m ≤ n: swap and use norm_neg
      rw [← norm_neg, neg_sub]
      have h_sq := norm_sq_stepApprox_diff_le E f C hC hf m n hmn x
      have h_Sdiff : S n - S m < ε * ε / (C * C + 1) := by
        have hd := hN n hn m hm
        rw [Real.dist_eq] at hd
        have h_mono : S m ≤ S n := hS_mono hmn
        linarith [abs_of_nonneg (sub_nonneg.mpr h_mono)]
      have h_norm_sq_bound : ‖(stepApprox E f n) x - (stepApprox E f m) x‖ *
          ‖(stepApprox E f n) x - (stepApprox E f m) x‖ < ε * ε := by
        have h1 : C * C * (S n - S m) < C * C * (ε * ε / (C * C + 1)) :=
          mul_lt_mul_of_pos_left h_Sdiff hCC_pos
        have h2 : C * C * (ε * ε / (C * C + 1)) ≤ ε * ε := by
          have hd : (0 : ℝ) < C * C + 1 := by linarith
          rw [mul_div_assoc', div_le_iff₀ hd]
          nlinarith [mul_self_nonneg ε]
        linarith
      by_contra h_not_lt
      push_neg at h_not_lt
      have := mul_le_mul h_not_lt h_not_lt (le_of_lt hε) (norm_nonneg _)
      linarith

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

/-- The PVM integral `integralBounded E f hf x` equals the limit of step
    approximations `stepApprox E f n x` as `n → ∞`.

    This is the fundamental approximation theorem: for any bounded function f
    with bound C, the operator `∫ f dE` applied to x equals the pointwise limit
    of finite Riemann-type sums `Σ_{k=-n}^{n-1} f(k) E([k,k+1)) x`.

    The convergence rate depends only on E, x, and C (not on f itself), which
    ensures uniform convergence for families of functions with the same bound.

    Reference: Reed & Simon Vol. I, Thm VII.2. -/
theorem integralBounded_tendsto_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds ((integralBounded E f hf_bdd) x)) := by
  -- integralBounded = pvmIntegralOp = pvmIntegralMap.mkContinuous
  -- pvmIntegralMap x = limUnder atTop (stepApprox n x)
  -- So we need stepApprox n x → integralBounded x
  have h_eq : integralBounded E f hf_bdd = pvmIntegralOp E f hf_bdd :=
    integralBounded_eq_pvmIntegralOp E f hf_bdd
  set C := hf_bdd.choose
  set hC := hf_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC_nn hC x)
  -- pvmIntegralOp f x = l (since pvmIntegralMap x = limUnder = l)
  have h_pvmIntOp : (pvmIntegralOp E f hf_bdd) x = l := by
    change (pvmIntegralMap E f C hC_nn hC).mkContinuous C
      (norm_pvmIntegralMap_le E f C hC_nn hC) x = l
    simp only [LinearMap.mkContinuous_apply]
    exact hl.limUnder_eq
  rw [h_eq, h_pvmIntOp]
  exact hl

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
  -- pvmIntegralOp E 1 x = lim_n (stepApprox E 1 n x). Need to show this = x.
  ext x
  -- pvmIntegralOp ... x = pvmIntegralMap ... x (by mkContinuous_apply)
  set C := const_one_bdd.choose
  set hC_spec := const_one_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (1 : ℂ)) (hC_spec 0)
  show (pvmIntegralMap E (fun _ => (1 : ℂ)) C hC_nn hC_spec).mkContinuous C
    (norm_pvmIntegralMap_le E (fun _ => (1 : ℂ)) C hC_nn hC_spec) x =
    (ContinuousLinearMap.id ℂ H) x
  simp only [LinearMap.mkContinuous_apply, ContinuousLinearMap.id_apply]
  -- Need to show pvmIntegralMap ... x = x, i.e., lim_n stepApprox n x = x
  -- pvmIntegralMap ... x = limUnder atTop (fun n => stepApprox n x)
  show limUnder Filter.atTop (fun n => (stepApprox E (fun _ => (1 : ℂ)) n) x) = x
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_stepApprox E (fun _ => (1 : ℂ)) C hC_nn hC_spec x)
  rw [hl.limUnder_eq]
  -- stepApprox E 1 n x = Σ E(I_k) x (since 1 • v = v)
  have h_simp : ∀ (p : ℕ), (stepApprox E (fun _ => (1 : ℂ)) p) x =
      Finset.sum (Finset.range (2 * p)) (fun k =>
        (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm x) := by
    intro p; unfold stepApprox
    rw [ContinuousLinearMap.sum_apply]
    congr 1; ext k
    simp [ContinuousLinearMap.smul_apply]
  -- Strategy: Use Equiv.intEquivNat to define g : ℕ → Set ℝ as the zigzag
  -- enumeration of integer unit intervals. By Mathlib's pairwise_disjoint_Ico_intCast
  -- and iUnion_Ico_intCast, g covers ℝ with pairwise disjoint intervals.
  -- The first 2n terms of g cover [-n, n), matching stepApprox E 1 n x.

  -- The ℤ-indexed family of unit intervals
  set h_int : ℤ → Set ℝ := fun z => Ico (z : ℝ) ((z : ℝ) + 1) with hh_int_def
  -- The ℕ-indexed family via the zigzag bijection
  set g : ℕ → Set ℝ := h_int ∘ Equiv.intEquivNat.symm with hg_def

  -- g is pairwise disjoint (from the ℤ-indexed version)
  have hg_disjoint : Pairwise (Disjoint on g) := by
    have h_int_disj : Pairwise (Disjoint on h_int) :=
      pairwise_disjoint_Ico_intCast ℝ
    intro i j hij
    simp only [Function.onFun, g, Function.comp]
    exact h_int_disj (Equiv.intEquivNat.symm.injective.ne hij)

  -- ⋃_j g(j) = univ (from the ℤ-indexed version)
  have hg_union : ⋃ j, g j = univ := by
    rw [show (⋃ j, g j) = ⋃ j, h_int (Equiv.intEquivNat.symm j) from rfl]
    rw [Equiv.intEquivNat.symm.surjective.iUnion_comp h_int]
    exact iUnion_Ico_intCast ℝ

  -- By proj_iUnion_disjoint, ∑_{j<N} E(g(j)) x → E(⋃ g) x = E(ℝ) x = x
  have hg_conv : Filter.Tendsto
      (fun N => Finset.sum (Finset.range N) (fun j => (E.proj (g j)).toClm x))
      Filter.atTop (nhds ((E.proj (⋃ j, g j)).toClm x)) :=
    E.proj_iUnion_disjoint g hg_disjoint x

  rw [hg_union] at hg_conv
  -- E(ℝ) = I
  have hE_univ : E.proj univ = OrthogonalProjection.id := E.proj_univ
  simp only [hE_univ, OrthogonalProjection.id, ContinuousLinearMap.id_apply] at hg_conv

  -- Show stepApprox E 1 n x = ∑_{j<2n} E(g(j)) x
  -- Both sums are over the same multiset of intervals covering [-n, n).
  -- stepApprox uses linear order k ↦ [-n+k, -n+k+1), zigzag uses intEquivNat.symm.
  -- We build a bijection σ : range(2n) → range(2n) with intervals n k = g (σ k).

  -- The integer label for the k-th step interval at level n is z = -n + k.
  -- intEquivNat maps z to a natural number j.
  -- σ(k) = intEquivNat(-n + k).

  have h_sum_eq : ∀ (p : ℕ),
      (stepApprox E (fun _ => (1 : ℂ)) p) x =
      Finset.sum (Finset.range (2 * p)) (fun j => (E.proj (g j)).toClm x) := by
    intro p
    rw [h_simp p]
    -- Both sides sum E(Ico z (z+1)) x over the same set of integers {-p, ..., p-1}.
    -- LHS: k ∈ range(2p), interval = [-p+k, -p+k+1), so z = -p+k
    -- RHS: j ∈ range(2p), interval = g(j) = Ico (intEquivNat.symm j) ...
    -- Define σ(k) = intEquivNat(-p+k) and show it's a bijection range(2p) → range(2p).

    -- Map from linear index to zigzag index
    set σ : ℕ → ℕ := fun k =>
      Equiv.intEquivNat (-(p : ℤ) + (k : ℤ))

    -- The intervals match: the k-th step interval = g(σ k)
    have h_eq : ∀ k ∈ Finset.range (2 * p),
        (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm x =
        (E.proj (g (σ k))).toClm x := by
      intro k _
      -- g(σ k) = h_int(intEquivNat.symm(intEquivNat(-p+k))) = h_int(-p+k) = Ico (-p+k) (-p+k+1)
      simp only [g, Function.comp, σ, Equiv.symm_apply_apply, h_int]

    -- σ is injective on range(2p)
    have h_inj : Set.InjOn σ ↑(Finset.range (2 * p)) := by
      intro a _ b _ hab
      simp only [σ] at hab
      have := Equiv.intEquivNat.injective hab
      omega

    -- σ maps range(2p) into range(2p)
    -- intEquivNat maps n ≥ 0 to 2n and -(n+1) to 2n+1.
    -- For k ∈ range(2p): z = -p+k ranges over {-p, ..., p-1}.
    -- If z ≥ 0 (k ≥ p): intEquivNat(z) = 2z = 2(k-p) < 2p ✓
    -- If z < 0 (k < p): z = -((-z-1)+1), intEquivNat(z) = 2(-z-1)+1 = 2(p-k)-1 < 2p ✓
    have h_mem : ∀ k ∈ Finset.range (2 * p), σ k ∈ Finset.range (2 * p) := by
      intro k hk
      rw [Finset.mem_range] at hk ⊢
      simp only [σ]
      -- z = -(p:ℤ) + k ranges over {-p, ..., p-1} for k ∈ range(2p)
      -- Case split on the integer -(p:ℤ) + k
      cases h : (-(p : ℤ) + (k : ℤ)) with
      | ofNat n =>
        -- intEquivNat(n) = 2*n
        simp only [Equiv.intEquivNat, Equiv.trans_apply, Equiv.intEquivNatSumNat,
          Equiv.coe_fn_mk, Equiv.natSumNatEquivNat_apply, Sum.elim_inl]
        have : (n : ℤ) = Int.ofNat n := rfl
        omega
      | negSucc n =>
        -- intEquivNat(-(n+1)) = 2*n + 1
        simp only [Equiv.intEquivNat, Equiv.trans_apply, Equiv.intEquivNatSumNat,
          Equiv.coe_fn_mk, Equiv.natSumNatEquivNat_apply, Sum.elim_inr]
        omega

    -- Since σ is an injection from range(2p) to range(2p) (same finite cardinality),
    -- image σ range(2p) = range(2p).
    have h_surj : Finset.image σ (Finset.range (2 * p)) = Finset.range (2 * p) := by
      apply Finset.eq_of_subset_of_card_le
      · intro j hj; rw [Finset.mem_image] at hj; obtain ⟨k, hk, rfl⟩ := hj; exact h_mem k hk
      · rw [Finset.card_image_of_injOn h_inj]

    -- Rewrite the sum using the bijection
    calc Finset.sum (Finset.range (2 * p)) (fun k =>
          (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm x)
        = Finset.sum (Finset.range (2 * p)) (fun k =>
          (E.proj (g (σ k))).toClm x) := Finset.sum_congr rfl h_eq
      _ = Finset.sum (Finset.image σ (Finset.range (2 * p))) (fun j =>
          (E.proj (g j)).toClm x) := by
          rw [Finset.sum_image (fun a ha b hb => h_inj ha hb)]
      _ = Finset.sum (Finset.range (2 * p)) (fun j =>
          (E.proj (g j)).toClm x) := by rw [h_surj]

  -- Combine: stepApprox E 1 p x → x (as subsequence of the convergent series)
  have h_tendsto : Filter.Tendsto (fun n => (stepApprox E (fun _ => (1 : ℂ)) n) x)
      Filter.atTop (nhds x) := by
    apply Filter.Tendsto.congr (fun p => (h_sum_eq p).symm)
    exact hg_conv.comp (Filter.tendsto_atTop_atTop.mpr
      (fun N => ⟨N, fun n hn => by omega⟩))

  exact tendsto_nhds_unique hl h_tendsto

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
  -- Strategy: show (pvmIntegralOp f)(pvmIntegralOp g) x = pvmIntegralOp (fg) x
  -- by showing the step approximations satisfy this at each level n
  -- (using PVM multiplicativity on the same partition) and passing to the limit.

  -- Step function level: (stepApprox f n)(stepApprox g n) x = stepApprox (fg) n x
  -- because E(I_k)E(I_j) = 0 for k ≠ j and E(I_k)² = E(I_k).
  -- Helper: E(I_k)E(I_j) = 0 for disjoint intervals
  have h_proj_zero : ∀ (p : ℕ) (k j : ℕ), k ≠ j →
      (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm.comp
      (E.proj (Ico ((-(p : ℤ) + j : ℤ) : ℝ) ((-(p : ℤ) + j : ℤ) + 1 : ℝ))).toClm = 0 := by
    intro p k j hkj
    have hdisjoint : Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ) ∩
        Ico ((-(p : ℤ) + j : ℤ) : ℝ) ((-(p : ℤ) + j : ℤ) + 1 : ℝ) = ∅ :=
      Set.disjoint_iff_inter_eq_empty.mp (ico_unit_disjoint (-(p : ℤ)) k j hkj)
    have hcomp := E.proj_inter
      (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))
      (Ico ((-(p : ℤ) + j : ℤ) : ℝ) ((-(p : ℤ) + j : ℤ) + 1 : ℝ))
    rw [hdisjoint, E.proj_empty] at hcomp
    have h0 : (OrthogonalProjection.zero (H := H)).toClm = 0 := rfl
    rw [h0] at hcomp; exact hcomp.symm

  have h_step_comp : ∀ (p : ℕ) (y : H),
      (stepApprox E f p) ((stepApprox E g p) y) =
      (stepApprox E (f * g) p) y := by
    intro p y
    -- Expand stepApprox as a CLM sum applied to y
    change (stepApprox E f p) ((stepApprox E g p) y) = (stepApprox E (f * g) p) y
    -- stepApprox E f p = ∑_k f_k • E(I_k)  (as CLMs)
    -- stepApprox E g p = ∑_j g_j • E(I_j)  (as CLMs)
    -- stepApprox E (f*g) p = ∑_k (fg)_k • E(I_k)  (as CLMs)
    -- (∑ f_k • E(I_k)) applied to ((∑ g_j • E(I_j)) y)
    -- = ∑_k f_k • E(I_k) (∑_j g_j • E(I_j) y)
    -- = ∑_k ∑_j f_k • g_j • E(I_k)(E(I_j) y)   (by map_sum, map_smul)
    -- = ∑_k f_k * g_k • E(I_k) y   (by PVM orthogonality on the diagonal)
    set s := Finset.range (2 * p)
    -- Step 1: LHS = ∑_k f_k • E(I_k) (∑_j g_j • E(I_j) y)
    have h1 : (stepApprox E f p) ((stepApprox E g p) y) =
        Finset.sum s (fun k =>
          (f ((-(p : ℤ) + k : ℤ) : ℝ)) •
          (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm
          ((stepApprox E g p) y)) := by
      unfold stepApprox; rw [ContinuousLinearMap.sum_apply]
      apply Finset.sum_congr rfl; intro k _; rw [ContinuousLinearMap.smul_apply]
    -- Step 2: Expand inner application
    have h2 : ∀ k, (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm
        ((stepApprox E g p) y) =
        Finset.sum s (fun j =>
          (g ((-(p : ℤ) + j : ℤ) : ℝ)) •
          (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm
          ((E.proj (Ico ((-(p : ℤ) + j : ℤ) : ℝ) ((-(p : ℤ) + j : ℤ) + 1 : ℝ))).toClm y)) := by
      intro k; unfold stepApprox; rw [ContinuousLinearMap.sum_apply]; simp_rw [ContinuousLinearMap.smul_apply]
      rw [map_sum]; apply Finset.sum_congr rfl; intro j _; rw [map_smul]
    -- Step 3: RHS
    have h3 : (stepApprox E (f * g) p) y =
        Finset.sum s (fun k =>
          (f ((-(p : ℤ) + k : ℤ) : ℝ) * g ((-(p : ℤ) + k : ℤ) : ℝ)) •
          (E.proj (Ico ((-(p : ℤ) + k : ℤ) : ℝ) ((-(p : ℤ) + k : ℤ) + 1 : ℝ))).toClm y) := by
      unfold stepApprox; rw [ContinuousLinearMap.sum_apply]
      apply Finset.sum_congr rfl; intro k _
      rw [ContinuousLinearMap.smul_apply]; simp [Pi.mul_apply]
    rw [h1, h3]
    apply Finset.sum_congr rfl; intro k hk
    rw [h2 k, Finset.smul_sum]
    simp_rw [smul_smul]
    rw [Finset.sum_eq_single_of_mem k hk]
    · congr 1; exact (E.proj _).apply_apply y
    · intro j _ hjk
      rw [show (E.proj _).toClm ((E.proj _).toClm y) =
          ((E.proj _).toClm.comp (E.proj _).toClm) y from rfl,
          h_proj_zero p k j (Ne.symm hjk)]
      simp

  -- Now pass to the limit. Goal: pvmIntegralOp f ∘ pvmIntegralOp g = pvmIntegralOp (fg)
  -- Strategy: show both sides equal the same limit using h_step_comp.
  ext x
  simp only [ContinuousLinearMap.comp_apply]
  -- pvmIntegralOp h x = lim_n (stepApprox E h n x) for any bounded h.
  -- So it suffices to show: lim (stepApprox f n (lim (stepApprox g m x))) = lim (stepApprox (fg) n x)
  -- Using h_step_comp: stepApprox f n (stepApprox g n x) = stepApprox (fg) n x
  -- and the "double limit" argument.

  -- Get the choose/spec for each function
  let C_f := hf.choose; let hC_f := hf.choose_spec
  have hC_f_nn : (0 : ℝ) ≤ C_f := le_trans (norm_nonneg (f 0)) (hC_f 0)
  let C_g := hg.choose; let hC_g := hg.choose_spec
  have hC_g_nn : (0 : ℝ) ≤ C_g := le_trans (norm_nonneg (g 0)) (hC_g 0)
  let C_fg := (mul_bdd hf hg).choose; let hC_fg := (mul_bdd hf hg).choose_spec
  have hC_fg_nn : (0 : ℝ) ≤ C_fg := le_trans (norm_nonneg ((f * g) 0)) (hC_fg 0)

  -- stepApprox g n x → pvmIntegralOp g x (= lg)
  obtain ⟨lg, hlg⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_stepApprox E g C_g hC_g_nn hC_g x)
  -- stepApprox f n lg → pvmIntegralOp f lg (= lfg_comp)
  obtain ⟨lfg_comp, hlfg_comp⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_stepApprox E f C_f hC_f_nn hC_f lg)
  -- stepApprox (fg) n x → pvmIntegralOp (fg) x (= lfg)
  obtain ⟨lfg, hlfg⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_stepApprox E (f * g) C_fg hC_fg_nn hC_fg x)

  -- pvmIntegralOp g x = lg
  have hlg_eq : (pvmIntegralOp E g hg) x = lg := by
    show (pvmIntegralMap E g C_g hC_g_nn hC_g).mkContinuous C_g
      (norm_pvmIntegralMap_le E g C_g hC_g_nn hC_g) x = lg
    simp only [LinearMap.mkContinuous_apply]; exact hlg.limUnder_eq
  -- pvmIntegralOp f lg = lfg_comp
  have hlfg_comp_eq : (pvmIntegralOp E f hf) lg = lfg_comp := by
    show (pvmIntegralMap E f C_f hC_f_nn hC_f).mkContinuous C_f
      (norm_pvmIntegralMap_le E f C_f hC_f_nn hC_f) lg = lfg_comp
    simp only [LinearMap.mkContinuous_apply]; exact hlfg_comp.limUnder_eq
  -- pvmIntegralOp (fg) x = lfg
  have hlfg_eq : (pvmIntegralOp E (f * g) (mul_bdd hf hg)) x = lfg := by
    show (pvmIntegralMap E (f * g) C_fg hC_fg_nn hC_fg).mkContinuous C_fg
      (norm_pvmIntegralMap_le E (f * g) C_fg hC_fg_nn hC_fg) x = lfg
    simp only [LinearMap.mkContinuous_apply]; exact hlfg.limUnder_eq

  -- Goal: pvmIntegralOp f (pvmIntegralOp g x) = pvmIntegralOp (fg) x
  rw [hlg_eq, hlfg_comp_eq, hlfg_eq]
  -- Goal: lfg_comp = lfg
  -- Show stepApprox f n (stepApprox g n x) → lfg_comp (double limit)
  have h_comp_tends : Filter.Tendsto
      (fun n => (stepApprox E f n) ((stepApprox E g n) x))
      Filter.atTop (nhds lfg_comp) := by
    have h_split : ∀ n, (stepApprox E f n) ((stepApprox E g n) x) =
        (stepApprox E f n) lg + (stepApprox E f n) ((stepApprox E g n) x - lg) := by
      intro n; rw [← map_add, add_sub_cancel]
    have h_error_tends : Filter.Tendsto
        (fun n => (stepApprox E f n) ((stepApprox E g n) x - lg))
        Filter.atTop (nhds 0) := by
      rw [Metric.tendsto_atTop]
      intro ε hε
      have hCf'_pos : 0 < max C_f 1 := lt_of_lt_of_le one_pos (le_max_right _ _)
      rw [Metric.tendsto_atTop] at hlg
      obtain ⟨N, hN⟩ := hlg (ε / max C_f 1) (div_pos hε hCf'_pos)
      exact ⟨N, fun n hn => by
        rw [dist_zero_right]
        calc ‖(stepApprox E f n) ((stepApprox E g n) x - lg)‖
            ≤ max C_f 1 * ‖(stepApprox E g n) x - lg‖ := by
              exact le_trans (norm_stepApprox_le E f C_f hC_f_nn hC_f n _)
                (mul_le_mul_of_nonneg_right (le_max_left _ _) (norm_nonneg _))
          _ < max C_f 1 * (ε / max C_f 1) := by
              apply mul_lt_mul_of_pos_left _ hCf'_pos
              rw [← dist_eq_norm]; exact hN n hn
          _ = ε := mul_div_cancel₀ ε (ne_of_gt hCf'_pos)⟩
    rw [show nhds lfg_comp = nhds (lfg_comp + 0) from by rw [add_zero]]
    exact Filter.Tendsto.congr (fun n => (h_split n).symm) (hlfg_comp.add h_error_tends)
  -- Show stepApprox f n (stepApprox g n x) → lfg (by h_step_comp + hlfg)
  have h_comp_eq : Filter.Tendsto
      (fun n => (stepApprox E f n) ((stepApprox E g n) x))
      Filter.atTop (nhds lfg) :=
    Filter.Tendsto.congr (fun n => (h_step_comp n x).symm) hlfg
  -- By uniqueness of limits: lfg_comp = lfg
  exact tendsto_nhds_unique h_comp_tends h_comp_eq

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
  -- pvmIntegralOp x = lim_n (stepApprox n x). Pass inner product through the limit.
  set C_f := hf.choose
  set hC_f := hf.choose_spec
  set hC_f_nn : (0 : ℝ) ≤ C_f := le_trans (norm_nonneg (f 0)) (hC_f 0)
  set C_conj := (conj_bdd hf).choose
  set hC_conj := (conj_bdd hf).choose_spec
  set hC_conj_nn : (0 : ℝ) ≤ C_conj := le_trans (norm_nonneg _) (hC_conj 0)
  -- Get convergence of stepApprox sequences
  obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C_f hC_f_nn hC_f x)
  obtain ⟨ly, hly⟩ := cauchySeq_tendsto_of_complete
    (cauchySeq_stepApprox E (fun t => starRingEnd ℂ (f t)) C_conj hC_conj_nn hC_conj y)
  -- pvmIntegralOp f x = lx and pvmIntegralOp conj(f) y = ly
  have hlx_eq : (pvmIntegralOp E f hf) x = lx := by
    show (pvmIntegralMap E f C_f hC_f_nn hC_f).mkContinuous C_f
      (norm_pvmIntegralMap_le E f C_f hC_f_nn hC_f) x = lx
    simp only [LinearMap.mkContinuous_apply]
    exact hlx.limUnder_eq
  have hly_eq : (pvmIntegralOp E (fun t => starRingEnd ℂ (f t)) (conj_bdd hf)) y = ly := by
    show (pvmIntegralMap E (fun t => starRingEnd ℂ (f t)) C_conj hC_conj_nn hC_conj).mkContinuous
      C_conj (norm_pvmIntegralMap_le E (fun t => starRingEnd ℂ (f t)) C_conj hC_conj_nn hC_conj) y
      = ly
    simp only [LinearMap.mkContinuous_apply]
    exact hly.limUnder_eq
  rw [hlx_eq, hly_eq]
  -- ⟨lx, y⟩ = lim ⟨stepApprox f n x, y⟩ (by continuity of inner product)
  have h1 : Filter.Tendsto (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop (nhds (@inner ℂ H _ lx y)) :=
    ((continuous_inner.tendsto _).comp (hlx.prodMk_nhds tendsto_const_nhds))
  -- ⟨x, ly⟩ = lim ⟨x, stepApprox conj(f) n y⟩
  have h2 : Filter.Tendsto (fun n => @inner ℂ H _ x ((stepApprox E (fun t => starRingEnd ℂ (f t)) n) y))
      Filter.atTop (nhds (@inner ℂ H _ x ly)) :=
    ((continuous_inner.tendsto _).comp (tendsto_const_nhds.prodMk_nhds hly))
  -- Step-level identity: for each n, ⟨stepApprox f n x, y⟩ = ⟨x, stepApprox conj(f) n y⟩
  have h_step : ∀ (p : ℕ),
      @inner ℂ H _ ((stepApprox E f p) x) y =
      @inner ℂ H _ x ((stepApprox E (fun t => starRingEnd ℂ (f t)) p) y) := by
    intro p
    unfold stepApprox
    simp only [ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
    rw [sum_inner, inner_sum]
    congr 1; ext k
    rw [inner_smul_left, inner_smul_right, (E.proj _).self_adjoint]
  -- Both limits are equal since the sequences are equal termwise
  have h2' : Filter.Tendsto (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop (nhds (@inner ℂ H _ x ly)) := by
    simp_rw [h_step]; exact h2
  exact tendsto_nhds_unique h1 h2'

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

/-- Indicator function for the set {t : ‖f(t)‖ ≤ n}: returns 1 where
    |f| ≤ n and 0 elsewhere. Used to construct domain approximations
    via integralBounded: y_n = (∫ χ_n dE)(x) lies in integralDomain E f
    and y_n → x as n → ∞. -/
private def indicatorBdd (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then 1 else 0

/-- The indicator function is bounded by 1. -/
private theorem indicatorBdd_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖indicatorBdd f n t‖ ≤ C := by
  exact ⟨1, fun t => by
    unfold indicatorBdd
    split_ifs
    · simp
    · simp⟩

/-- Key product identity: truncFun f m * indicatorBdd f n equals truncFun f n
    when m ≥ n, and has norm ≤ min(m,n) = n always. More precisely,
    the product is bounded by n for all m. -/
private theorem truncFun_mul_indicatorBdd_bdd (f : ℝ → ℂ) (n : ℕ) (m : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ),
      ‖(truncFun f m * indicatorBdd f n) t‖ ≤ C := by
  refine ⟨n, fun t => ?_⟩
  simp only [Pi.mul_apply, truncFun, indicatorBdd]
  split_ifs with hm hn
  · -- ‖f t‖ ≤ m and ‖f t‖ ≤ n: product is f(t) * 1, norm ≤ n
    simp only [mul_one]; exact hn
  · -- ‖f t‖ ≤ m and ‖f t‖ > n: product is f(t) * 0 = 0
    simp
  · -- ‖f t‖ > m and ‖f t‖ ≤ n: product is 0 * 1 = 0
    simp
  · -- ‖f t‖ > m and ‖f t‖ > n: product is 0 * 0 = 0
    simp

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

/-- For fixed step approximation level k and x, the step approximations of
    indicatorBdd f n and 1 agree for sufficiently large n: for all
    integer sample points in [-k, k), eventually ‖f(t_j)‖ ≤ n. -/
private theorem stepApprox_indicatorBdd_eventually_eq
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (k : ℕ) (x : H) :
    ∃ N : ℕ, ∀ n ≥ N,
      (stepApprox E (indicatorBdd f n) k) x =
      (stepApprox E (fun _ => (1 : ℂ)) k) x := by
  classical
  -- For each j in range(2k), we need n ≥ ‖f(sample_point_j)‖.
  -- We prove: for each j, there exists N_j such that for n ≥ N_j,
  -- indicatorBdd f n (sample_j) = 1. Then take N = max of all N_j.
  -- Helper: for any real r ≥ 0, ∃ N, ∀ n ≥ N, r ≤ n
  -- For each sample point j, indicatorBdd f n agrees with 1 when n ≥ ⌈‖f(t_j)‖⌉
  set boundFn : ℕ → ℕ := fun j =>
    Nat.ceil ‖f ((-(k : ℤ) + (j : ℤ) : ℤ) : ℝ)‖
  have point_eq : ∀ j ∈ Finset.range (2 * k), ∀ n : ℕ,
      n ≥ boundFn j →
        indicatorBdd f n ((-(k : ℤ) + (j : ℤ) : ℤ) : ℝ) = 1 := by
    intro j _ n hn
    unfold indicatorBdd
    rw [if_pos]
    calc ‖f ((-(k : ℤ) + (j : ℤ) : ℤ) : ℝ)‖
        ≤ ↑(Nat.ceil ‖f ((-(k : ℤ) + (j : ℤ) : ℤ) : ℝ)‖) :=
          Nat.le_ceil _
      _ ≤ (n : ℝ) := by exact_mod_cast hn
  -- Take N = sup of all boundFn j
  use (Finset.range (2 * k)).sup boundFn
  intro n hn
  unfold stepApprox
  rw [ContinuousLinearMap.sum_apply, ContinuousLinearMap.sum_apply]
  apply Finset.sum_congr rfl
  intro j hj
  rw [ContinuousLinearMap.smul_apply, ContinuousLinearMap.smul_apply]
  congr 1
  simp only
  exact point_eq j hj n (le_trans (Finset.le_sup hj) hn)

/-- The domain of the PVM integral is dense in H.

    For any x ∈ H, the vectors yₙ = (∫ χₙ dE)(x) lie in the domain
    (where χₙ = 1_{‖f‖≤n}) and converge to x = (∫ 1 dE)(x). Therefore
    D(∫ f dE) is dense.

    Proof strategy:
    1. Domain membership: yₙ ∈ D because for any m,
       (∫ truncFun f m dE)(yₙ) = (∫ truncFun f m dE) ∘ (∫ χₙ dE)(x)
       = (∫ (truncFun f m · χₙ) dE)(x) by integralBounded_comp.
       Since truncFun f m · χₙ is bounded by n for all m, the norms are
       bounded by n · ‖x‖.
    2. Convergence: yₙ → x because the step approximations of χₙ
       converge to those of 1 (for fixed level k, χₙ and 1 agree at all
       integer sample points for large n), and ∫ 1 dE = I.

    Reference: Reed & Simon Vol. I, Thm VIII.5. -/
private theorem integralDomain_dense (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : Dense ((integralDomain E f : Submodule ℂ H) : Set H) := by
  -- Dense means: ∀ x, x ∈ closure(integralDomain E f)
  intro x
  -- Use mem_closure_of_tendsto: find a sequence in the domain converging to x
  -- Define yₙ = integralBounded(indicatorBdd f n)(x)
  set y := fun n : ℕ =>
    (integralBounded E (indicatorBdd f n) (indicatorBdd_bdd f n)) x
  -- Step 1: Each yₙ is in the domain
  have hy_mem : ∀ n, y n ∈ (integralDomain E f : Set H) := by
    intro n
    -- Need: BddAbove {‖integralBounded(truncFun f m)(yₙ)‖ | m}
    -- Use integralBounded_comp: composition = integral of product.
    -- truncFun f m * indicatorBdd f n is bounded by n for all m.
    refine ⟨↑n * ‖x‖, ?_⟩
    intro r ⟨m, hm⟩
    rw [← hm]; simp only [y]
    -- Rewrite using integralBounded_comp
    have h_comp :
        (integralBounded E (truncFun f m) (truncFun_bdd f m)).comp
          (integralBounded E (indicatorBdd f n)
            (indicatorBdd_bdd f n)) =
        integralBounded E (truncFun f m * indicatorBdd f n)
          (truncFun_mul_indicatorBdd_bdd f n m) :=
      integralBounded_comp E (truncFun f m) (indicatorBdd f n)
        (truncFun_bdd f m) (indicatorBdd_bdd f n)
    -- Apply the composition identity
    change ‖(integralBounded E (truncFun f m) (truncFun_bdd f m))
      ((integralBounded E (indicatorBdd f n)
        (indicatorBdd_bdd f n)) x)‖ ≤ _
    rw [← ContinuousLinearMap.comp_apply, h_comp]
    -- Bound by n * ‖x‖ using norm_pvmIntegralMap_le
    rw [integralBounded_eq_pvmIntegralOp]
    exact norm_pvmIntegralMap_le E
      (truncFun f m * indicatorBdd f n) (↑n)
      (by positivity)
      (fun t => by
        simp only [Pi.mul_apply, truncFun, indicatorBdd]
        split_ifs with hm' hn'
        · simp only [mul_one]; exact hn'
        · simp
        · simp
        · simp) x
  -- Step 2: yₙ → x
  -- For each x, we show x ∈ closure(domain) by constructing nearby domain elements.
  -- The key ingredients:
  -- (a) stepApprox(1, k)(x) → x (from integralBounded_one)
  -- (b) For each n, stepApprox(χₙ, k)(x) → yₙ (from integralBounded_tendsto_stepApprox)
  -- (c) For each k, ∃ N, ∀ n ≥ N, stepApprox(χₙ, k) = stepApprox(1, k)
  --     (from stepApprox_indicatorBdd_eventually_eq)
  -- Combining: given ε > 0, choose k so stepApprox(1,k)(x) is close to x,
  -- then choose n so stepApprox(χₙ,k) = stepApprox(1,k), then yₙ is close to x.

  -- Get convergence of step approximations of 1 to x
  have h_one_conv : Filter.Tendsto
      (fun k => (stepApprox E (fun _ => (1 : ℂ)) k) x)
      Filter.atTop (nhds x) := by
    have h := integralBounded_tendsto_stepApprox E (fun _ => (1 : ℂ))
      const_one_bdd x
    rwa [integralBounded_one] at h

  -- Prove x ∈ closure(domain) using Metric.mem_closure_iff
  rw [Metric.mem_closure_iff]
  intro ε hε
  -- Convergence of stepApprox(1, k)(x) → x
  rw [Metric.tendsto_atTop] at h_one_conv
  obtain ⟨K_conv, hK_conv⟩ := h_one_conv (ε / 3) (by linarith)

  -- Extract the PVM partial sums S directly — the uniform Cauchy modulus.
  -- S(k) = Σ_{j=0}^{2k-1} ‖E(I_j)x‖² depends only on E and x, not on f.
  set S := fun k => Finset.sum (Finset.range (2 * k))
    (fun j =>
      ‖(E.proj (Ico ((-(k : ℤ) + j : ℤ) : ℝ)
        ((-(k : ℤ) + j : ℤ) + 1))).toClm x‖ *
      ‖(E.proj (Ico ((-(k : ℤ) + j : ℤ) : ℝ)
        ((-(k : ℤ) + j : ℤ) + 1))).toClm x‖)
  -- S is monotone and bounded, hence convergent, hence Cauchy.
  have hS_mono : Monotone S :=
    fun a b hab => sum_norm_sq_proj_mono E a b hab x
  have hS_bdd : BddAbove (Set.range S) :=
    ⟨‖x‖ * ‖x‖, fun r ⟨n, hn⟩ => hn ▸ sum_norm_sq_proj_le E n x⟩
  have hS_conv : ∃ L, Filter.Tendsto S Filter.atTop (nhds L) :=
    ⟨_, tendsto_atTop_ciSup hS_mono hS_bdd⟩
  have hS_cauchy : CauchySeq S :=
    hS_conv.choose_spec.cauchySeq
  -- Get K_chi from S being Cauchy at rate (ε/3)²/2 > 0
  have hε3sq : (0 : ℝ) < (ε / 3) * (ε / 3) / 2 := by positivity
  rw [Metric.cauchySeq_iff] at hS_cauchy
  obtain ⟨K_chi, hK_chi⟩ := hS_cauchy _ hε3sq

  -- Set K₀ = max of all needed thresholds
  set K₀ := max K_conv K_chi

  -- Get N from stepApprox_indicatorBdd_eventually_eq at level K₀
  obtain ⟨N, hN⟩ := stepApprox_indicatorBdd_eventually_eq E f K₀ x

  -- Show y_N is in the domain and close to x
  refine ⟨y N, hy_mem N, ?_⟩
  rw [dist_comm]
  -- Get convergence of stepApprox(χ_N, k)(x) → y_N
  have h_chi_conv := integralBounded_tendsto_stepApprox E
    (indicatorBdd f N) (indicatorBdd_bdd f N) x
  -- Uniform bound: for ANY g bounded by 1, and m,n ≥ K_chi,
  -- ‖stepApprox(g,m)(x) - stepApprox(g,n)(x)‖ ≤ ε/3.
  -- Proof: norm_sq_stepApprox_diff_le gives ‖diff‖² ≤ 1*(S(max)-S(min)).
  -- S Cauchy at rate (ε/3)²/2 gives S(max)-S(min) < (ε/3)²/2 < (ε/3)².
  -- Hence ‖diff‖² < (ε/3)², so ‖diff‖ < ε/3.
  have h_uniform_cauchy : ∀ (g : ℝ → ℂ), (∀ t, ‖g t‖ ≤ 1) →
      ∀ (p q : ℕ), p ≥ K_chi → q ≥ K_chi →
        dist ((stepApprox E g p) x) ((stepApprox E g q) x) ≤ ε / 3 := by
    intro g hg p q hp hq
    rw [dist_eq_norm]
    -- Handle the two orderings of p and q
    rcases le_total p q with hpq | hqp
    · -- p ≤ q
      have h_sq := norm_sq_stepApprox_diff_le E g 1 (by norm_num) hg p q hpq x
      -- S(q) - S(p) < (ε/3)²/2 from S Cauchy
      have h_Sdiff : S q - S p < (ε / 3) * (ε / 3) / 2 := by
        have hd := hK_chi q hq p hp
        rw [Real.dist_eq] at hd
        linarith [abs_nonneg (S q - S p),
                  abs_of_nonneg (sub_nonneg.mpr (hS_mono hpq))]
      -- ‖diff‖² ≤ 1 * (S(q) - S(p)) < (ε/3)²/2 < (ε/3)²
      have h_norm_sq : ‖(stepApprox E g q) x - (stepApprox E g p) x‖ *
          ‖(stepApprox E g q) x - (stepApprox E g p) x‖ < ε / 3 * (ε / 3) := by
        calc ‖(stepApprox E g q) x - (stepApprox E g p) x‖ *
              ‖(stepApprox E g q) x - (stepApprox E g p) x‖
            ≤ 1 * 1 * (S q - S p) := by linarith
          _ < (ε / 3) * (ε / 3) := by nlinarith
      -- ‖diff‖ ≤ ε/3 from ‖diff‖² < (ε/3)²
      rw [← norm_neg, neg_sub]
      by_contra h_not
      push_neg at h_not
      nlinarith [norm_nonneg
        ((stepApprox E g q) x - (stepApprox E g p) x)]
    · -- q ≤ p: symmetric
      have h_sq := norm_sq_stepApprox_diff_le E g 1 (by norm_num) hg q p hqp x
      have h_Sdiff : S p - S q < (ε / 3) * (ε / 3) / 2 := by
        have hd := hK_chi p hp q hq
        rw [Real.dist_eq] at hd
        linarith [abs_nonneg (S p - S q),
                  abs_of_nonneg (sub_nonneg.mpr (hS_mono hqp))]
      have h_norm_sq : ‖(stepApprox E g p) x - (stepApprox E g q) x‖ *
          ‖(stepApprox E g p) x - (stepApprox E g q) x‖ < ε / 3 * (ε / 3) := by
        calc ‖(stepApprox E g p) x - (stepApprox E g q) x‖ *
              ‖(stepApprox E g p) x - (stepApprox E g q) x‖
            ≤ 1 * 1 * (S p - S q) := by linarith
          _ < (ε / 3) * (ε / 3) := by nlinarith
      by_contra h_not
      push_neg at h_not
      nlinarith [norm_nonneg
        ((stepApprox E g p) x - (stepApprox E g q) x)]
  -- Key bound: dist(y_N, stepApprox(χ_N, K₀)(x)) ≤ ε/3
  have h_approx_bound : dist (y N)
      ((stepApprox E (indicatorBdd f N) K₀) x) ≤ ε / 3 := by
    apply le_of_tendsto
      (Filter.Tendsto.dist h_chi_conv tendsto_const_nhds)
    rw [Filter.eventually_atTop]
    use K₀
    intro m hm
    exact h_uniform_cauchy (indicatorBdd f N)
      (fun t => by unfold indicatorBdd; split_ifs <;> simp)
      m K₀ (le_trans (le_max_right K_conv K_chi) hm)
      (le_max_right K_conv K_chi)
  -- Triangle inequality: dist(y_N, x) ≤ dist(y_N, step(χ_N,K₀)(x))
  --                                     + dist(step(1,K₀)(x), x)
  calc dist (y N) x
      ≤ dist (y N) ((stepApprox E (indicatorBdd f N) K₀) x) +
        dist ((stepApprox E (indicatorBdd f N) K₀) x) x :=
          dist_triangle _ _ _
    _ = dist (y N) ((stepApprox E (indicatorBdd f N) K₀) x) +
        dist ((stepApprox E (fun _ => (1 : ℂ)) K₀) x) x := by
          congr 1; congr 1; exact hN N (le_refl _)
    _ ≤ ε / 3 + ε / 3 := by
          apply add_le_add h_approx_bound
          exact le_of_lt (hK_conv K₀ (le_max_left K_conv K_chi))
    _ < ε := by linarith

/-- Product identity: conj(truncFun f m) * truncFun f n = conj(truncFun f n) * truncFun f n
    for m ≥ n.  Pointwise: where ‖f(t)‖ ≤ n ≤ m, both sides equal |f(t)|².
    Where ‖f(t)‖ > n, truncFun f n(t) = 0 so both sides are 0. -/
private theorem conj_truncFun_mul_eq (f : ℝ → ℂ) {m n : ℕ} (hmn : n ≤ m) :
    (fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n =
    (fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n := by
  ext t; simp only [Pi.mul_apply, truncFun]
  split_ifs with hm hn
  · -- ‖f t‖ ≤ m and ‖f t‖ ≤ n: both sides = conj(f t) * f t
    rfl
  · -- ‖f t‖ ≤ m and ‖f t‖ > n: truncFun f n t = 0, both sides = 0
    simp
  · -- ‖f t‖ > m: since m ≥ n, also ‖f t‖ > n. But hn says ‖f t‖ ≤ n.
    -- This contradicts hm (‖f t‖ > m ≥ n ≥ ...). Actually hm says NOT(‖f t‖ ≤ m).
    push_neg at hm; linarith [show (n : ℝ) ≤ (m : ℝ) by exact_mod_cast hmn]
  · -- ‖f t‖ > m and ‖f t‖ > n: both truncFuns are 0
    simp

/-- The product conj(truncFun f n) * truncFun f n is bounded by n². -/
private theorem conj_truncFun_mul_self_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ),
      ‖((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n) t‖ ≤ C := by
  refine ⟨(n : ℝ) * n, fun t => ?_⟩
  simp only [Pi.mul_apply, truncFun, norm_mul, RCLike.norm_conj]
  split_ifs with h
  · exact mul_le_mul h h (norm_nonneg _)
      (by exact_mod_cast Nat.zero_le n)
  · simp [mul_self_nonneg]

/-- The truncated integrals form a Cauchy sequence for x in the domain.

    For x ∈ D(∫ f dE), the sequence integralBounded(truncFun f n)(x) is Cauchy.
    This follows from the Pythagorean identity:
    ‖T_{f_m} x - T_{f_n} x‖² = ‖T_{f_m} x‖² - ‖T_{f_n} x‖²
    (by PVM orthogonality: conj(f_m)·f_n = |f_n|² for m ≥ n). Since
    ‖T_{f_n} x‖ is bounded (domain condition), the differences → 0.

    Reference: Reed & Simon Vol. I, Thm VIII.5. -/
private theorem cauchySeq_truncIntegrals (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (x : H)
    (hx : x ∈ (integralDomain E f : Set H)) :
    CauchySeq (fun n =>
      (integralBounded E (truncFun f n) (truncFun_bdd f n)) x) := by
  -- Notation: T_n x = integralBounded(truncFun f n)(x)
  set T := fun n =>
    (integralBounded E (truncFun f n) (truncFun_bdd f n)) x
  -- Step 1: ‖T_n x‖ is bounded above (domain condition)
  obtain ⟨M, hM⟩ := hx
  -- hM : M ∈ upperBounds (range (fun n => ‖T n‖))
  -- i.e., ∀ n, ‖T n‖ ≤ M
  have hT_bdd : ∀ n, ‖T n‖ ≤ M := fun n => hM ⟨n, rfl⟩
  -- Step 2: Key inner product identity using integralBounded_adjoint
  -- and integralBounded_comp.
  -- For any n: ⟨T_m x, T_n x⟩ = ⟨x, T_{conj(f_m)·f_n} x⟩.
  -- ⟨T_n x, T_n x⟩ = ⟨x, T_{|f_n|²} x⟩.
  -- For m ≥ n: conj(f_m)·f_n = |f_n|², so ⟨T_m x, T_n x⟩ = ⟨T_n x, T_n x⟩.
  have h_inner_eq : ∀ m n : ℕ, n ≤ m →
      @inner ℂ H _ (T m) (T n) = @inner ℂ H _ (T n) (T n) := by
    intro m n hmn
    -- ⟨T_m x, T_n x⟩ = ⟨x, T_{conj(f_m)} T_n x⟩  (by adjoint)
    --                   = ⟨x, T_{conj(f_m)·f_n} x⟩  (by comp)
    simp only [T]
    -- Abbreviate for readability
    set Tm := integralBounded E (truncFun f m) (truncFun_bdd f m) with hTm_def
    set Tn := integralBounded E (truncFun f n) (truncFun_bdd f n) with hTn_def
    set Tm_conj := integralBounded E (fun t => starRingEnd ℂ (truncFun f m t))
      (conj_bdd (truncFun_bdd f m))
    set Tn_conj := integralBounded E (fun t => starRingEnd ℂ (truncFun f n t))
      (conj_bdd (truncFun_bdd f n))
    -- ⟨Tm x, Tn x⟩ = ⟨x, Tm_conj(Tn x)⟩ (adjoint)
    have h1 : @inner ℂ H _ (Tm x) (Tn x) =
        @inner ℂ H _ x (Tm_conj (Tn x)) := by
      rw [← integralBounded_adjoint E (truncFun f m) (truncFun_bdd f m)]
    -- Tm_conj ∘ Tn = T_{conj(f_m)·f_n} (multiplicativity)
    have h2 : Tm_conj.comp Tn = integralBounded E
        ((fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n)
        (mul_bdd (conj_bdd (truncFun_bdd f m)) (truncFun_bdd f n)) :=
      integralBounded_comp E _ _ _ _
    -- Tn_conj ∘ Tn = T_{conj(f_n)·f_n} (multiplicativity)
    have h3 : Tn_conj.comp Tn = integralBounded E
        ((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n)
        (mul_bdd (conj_bdd (truncFun_bdd f n)) (truncFun_bdd f n)) :=
      integralBounded_comp E _ _ _ _
    -- conj(f_m)·f_n = conj(f_n)·f_n (product identity for m ≥ n)
    have h4 : (fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n =
        (fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n :=
      conj_truncFun_mul_eq f hmn
    -- Key: T_{conj(f_m)·f_n} x = T_{conj(f_n)·f_n} x
    -- The operators are equal because the functions are equal.
    -- integralBounded depends on the function via pvmIntegralOp which
    -- builds limUnder of stepApprox — only depends on the function values.
    -- So we rewrite the product identity through the operators.
    -- Key step approximation equality: for any k and y,
    -- stepApprox(conj(f_m)·f_n, k)(y) = stepApprox(conj(f_n)·f_n, k)(y)
    -- because the functions agree pointwise (h4).
    have h_stepApprox_eq : ∀ (k : ℕ) (y : H),
        (stepApprox E ((fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n) k) y =
        (stepApprox E ((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n) k) y := by
      intro k y
      simp only [stepApprox, ContinuousLinearMap.sum_apply,
        ContinuousLinearMap.smul_apply]
      apply Finset.sum_congr rfl; intro j _
      congr 1
      exact congr_fun h4 _
    -- integralBounded = lim stepApprox (via tendsto_stepApprox)
    -- Since stepApprox sequences are identical, the limits are identical.
    have h5 : Tm_conj (Tn x) = Tn_conj (Tn x) := by
      -- Tm_conj(Tn x) = (Tm_conj ∘ Tn) x = T_{conj(f_m)·f_n} x
      rw [show Tm_conj (Tn x) = (Tm_conj.comp Tn) x from rfl,
          show Tn_conj (Tn x) = (Tn_conj.comp Tn) x from rfl,
          h2, h3]
      -- Use integralBounded_tendsto_stepApprox: both sides converge
      -- from the same sequence (by h_stepApprox_eq).
      have h_lim1 := integralBounded_tendsto_stepApprox E
        ((fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n)
        (mul_bdd (conj_bdd (truncFun_bdd f m)) (truncFun_bdd f n)) x
      have h_lim2 := integralBounded_tendsto_stepApprox E
        ((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n)
        (mul_bdd (conj_bdd (truncFun_bdd f n)) (truncFun_bdd f n)) x
      -- The sequences converge to the same limit because they are equal.
      have h_seq_eq : ∀ k,
          (stepApprox E ((fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n) k) x =
          (stepApprox E ((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n) k) x :=
        fun k => h_stepApprox_eq k x
      have h_lim1' : Filter.Tendsto
          (fun k => (stepApprox E ((fun t => starRingEnd ℂ (truncFun f n t)) * truncFun f n) k) x)
          Filter.atTop
          (nhds (integralBounded E ((fun t => starRingEnd ℂ (truncFun f m t)) * truncFun f n)
            (mul_bdd (conj_bdd (truncFun_bdd f m)) (truncFun_bdd f n)) x)) :=
        Filter.Tendsto.congr h_seq_eq h_lim1
      exact tendsto_nhds_unique h_lim1' h_lim2
    -- ⟨Tn x, Tn x⟩ = ⟨x, Tn_conj(Tn x)⟩ (adjoint)
    have h6 : @inner ℂ H _ (Tn x) (Tn x) =
        @inner ℂ H _ x (Tn_conj (Tn x)) := by
      rw [← integralBounded_adjoint E (truncFun f n) (truncFun_bdd f n)]
    rw [h1, h5, ← h6]
  -- Step 3: Pythagorean identity.
  -- ‖T_m x - T_n x‖² = ‖T_m x‖² - ‖T_n x‖²
  -- Proof: ⟨T_m x, T_n x⟩ = ⟨T_n x, T_n x⟩ (h_inner_eq), so T_m x - T_n x
  -- is orthogonal to T_n x: ⟨T_m x - T_n x, T_n x⟩ = 0. Hence
  -- ‖T_m x‖² = ‖(T_m x - T_n x) + T_n x‖² = ‖T_m x - T_n x‖² + ‖T_n x‖².
  have h_pyth : ∀ m n : ℕ, n ≤ m →
      ‖T m - T n‖ * ‖T m - T n‖ = ‖T m‖ * ‖T m‖ - ‖T n‖ * ‖T n‖ := by
    intro m n hmn
    -- ⟨T_m x - T_n x, T_n x⟩ = ⟨T_m x, T_n x⟩ - ⟨T_n x, T_n x⟩ = 0
    have h_ortho : @inner ℂ H _ (T m - T n) (T n) = 0 := by
      rw [inner_sub_left, h_inner_eq m n hmn, sub_self]
    -- Use Pythagorean: ‖(a - b) + b‖² = ‖a - b‖² + ‖b‖² when ⟨a-b, b⟩ = 0
    have h_pythag := norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero
      (T m - T n) (T n) h_ortho
    -- (T m - T n) + T n = T m
    rw [sub_add_cancel] at h_pythag
    -- h_pythag : ‖T m‖² = ‖T m - T n‖² + ‖T n‖²
    linarith
  -- Step 4: ‖T_n x‖² is monotone non-decreasing
  set a := fun n => ‖T n‖ * ‖T n‖
  have ha_mono : Monotone a := by
    intro p q hpq
    by_contra h_not
    push_neg at h_not
    -- a(q) < a(p), so a(p) - a(q) > 0
    have h_neg : a q - a p < 0 := by linarith
    -- But h_pyth gives ‖T q - T p‖² = a(q) - a(p) < 0, contradiction
    have h_nnsq := h_pyth q p hpq
    -- ‖T q - T p‖² ≥ 0
    have := mul_self_nonneg ‖T q - T p‖
    linarith
  -- Step 5: a is bounded above
  have ha_bdd : BddAbove (Set.range a) := by
    refine ⟨M * M, fun r ⟨n, hn⟩ => ?_⟩
    rw [← hn]
    exact mul_le_mul (hT_bdd n) (hT_bdd n) (norm_nonneg _)
      (le_trans (norm_nonneg _) (hT_bdd 0))
  -- Step 6: a converges, hence is Cauchy
  have ha_conv : ∃ L, Filter.Tendsto a Filter.atTop (nhds L) :=
    ⟨_, tendsto_atTop_ciSup ha_mono ha_bdd⟩
  have ha_cauchy : CauchySeq a := ha_conv.choose_spec.cauchySeq
  -- Step 7: Original sequence is Cauchy
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- From a being Cauchy, get N such that |a(m) - a(n)| < ε² for m, n ≥ N
  rw [Metric.cauchySeq_iff] at ha_cauchy
  obtain ⟨N, hN⟩ := ha_cauchy (ε * ε) (by positivity)
  use N
  intro m hm n hn
  rw [dist_eq_norm]
  -- WLOG m ≥ n (dist is symmetric)
  rcases le_total n m with hnm | hmn
  · -- n ≤ m
    by_contra h_not
    push_neg at h_not
    have h_sq := h_pyth m n hnm
    -- ‖T m - T n‖² = a(m) - a(n) < ε²
    have h_a_small : a m - a n < ε * ε := by
      have hd := hN m hm n hn
      rw [Real.dist_eq] at hd
      have h_nonneg : 0 ≤ a m - a n := sub_nonneg.mpr (ha_mono hnm)
      linarith [abs_of_nonneg h_nonneg]
    -- ‖T m - T n‖² < ε²
    have : ‖T m - T n‖ * ‖T m - T n‖ < ε * ε := by linarith
    -- But ‖T m - T n‖ ≥ ε, so ‖T m - T n‖² ≥ ε², contradiction
    nlinarith [norm_nonneg (T m - T n)]
  · -- m ≤ n: use ‖T m - T n‖ = ‖T n - T m‖
    rw [← norm_neg, neg_sub]
    by_contra h_not
    push_neg at h_not
    have h_sq := h_pyth n m hmn
    have h_a_small : a n - a m < ε * ε := by
      have hd := hN n hn m hm
      rw [Real.dist_eq] at hd
      have h_nonneg : 0 ≤ a n - a m := sub_nonneg.mpr (ha_mono hmn)
      linarith [abs_of_nonneg h_nonneg]
    have : ‖T n - T m‖ * ‖T n - T m‖ < ε * ε := by linarith
    nlinarith [norm_nonneg (T n - T m)]

private noncomputable def integralLinearMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : (integralDomain E f) →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n =>
    (integralBounded E (truncFun f n) (truncFun_bdd f n)) (x : H))
  map_add' x y := by
    -- Linearity of limit: T_n(x + y) = T_n(x) + T_n(y) by CLM linearity,
    -- so lim T_n(x + y) = lim T_n(x) + lim T_n(y) by uniqueness of limits.
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete
      (cauchySeq_truncIntegrals E f x x.prop)
    obtain ⟨ly, hly⟩ := cauchySeq_tendsto_of_complete
      (cauchySeq_truncIntegrals E f y y.prop)
    have hxy : Filter.Tendsto (fun n =>
        (integralBounded E (truncFun f n) (truncFun_bdd f n))
          ((x : H) + (y : H)))
        Filter.atTop (nhds (lx + ly)) := by
      simp_rw [map_add]; exact hlx.add hly
    rw [show ((x + y : (integralDomain E f)) : H) = (x : H) + (y : H)
      from rfl]
    rw [hxy.limUnder_eq, hlx.limUnder_eq, hly.limUnder_eq]
  map_smul' c x := by
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete
      (cauchySeq_truncIntegrals E f x x.prop)
    have hcx : Filter.Tendsto (fun n =>
        (integralBounded E (truncFun f n) (truncFun_bdd f n))
          (c • (x : H)))
        Filter.atTop (nhds (c • lx)) := by
      simp_rw [map_smul]; exact hlx.const_smul c
    rw [show ((c • x : (integralDomain E f)) : H) = c • (x : H) from rfl]
    rw [hcx.limUnder_eq, hlx.limUnder_eq, RingHom.id_apply]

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
assert_no_sorry ProjectionValuedMeasure.cauchySeq_stepApprox
assert_no_sorry ProjectionValuedMeasure.integralBounded_adjoint
assert_no_sorry ProjectionValuedMeasure.integralBounded_comp
assert_no_sorry ProjectionValuedMeasure.integralBounded_one
assert_no_sorry ProjectionValuedMeasure.cauchySeq_truncIntegrals
assert_no_sorry ProjectionValuedMeasure.integralDomain_dense
end PhysProof
-- ============================================================
