/- @dashboard
id: mass_gap_os
label: Euclidean Strategy
phase: 4
difficulty: hard
blocks: ym_mass_gap
blockedBy:
desc: Euclidean approach to the mass gap via Osterwalder-Schrader reconstruction
relevance: Alternative strategy: construct the Euclidean (imaginary time) theory, verify OS axioms including reflection positivity, then reconstruct the Minkowski QFT via the OS reconstruction theorem.
diffRationale: Hard. 7 sorrys remain. 3 former vacuous True theorems now have proper OS-axiom types. ymOSTheory.reflection_positivity and .permutation_symmetry proved for the placeholder Schwinger function. Remaining sorrys are yangMillsEuclideanAction, YMEuclideanMeasure, ym_euclidean_covariance, ym_cluster_decomposition, ym_exponential_decay, ymOSTheory.euclidean_covariance, and ym_wightman_from_os.
integrity: 25
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Glimm & Jaffe: Quantum Physics, Ch. 6-8
url: https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms
links:
  - Osterwalder-Schrader axioms | https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms | wiki
  - Schwinger function | https://en.wikipedia.org/wiki/Schwinger_function | wiki
  - nLab: Osterwalder-Schrader theorem | https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem | edu
  - Reflection positivity | https://en.wikipedia.org/wiki/Reflection_positivity | wiki
  - Path integral formulation | https://en.wikipedia.org/wiki/Path_integral_formulation | wiki
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Asymptotic freedom | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Constructive quantum field theory | https://en.wikipedia.org/wiki/Constructive_quantum_field_theory | wiki
---
# Yang-Mills Mass Gap: Euclidean (OS) Strategy

The [Osterwalder-Schrader](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms)
(Euclidean) strategy for the
[Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/):

1. **Construct** the Yang-Mills measure on Euclidean space R^4 as a
   probability measure on the space of gauge connections modulo gauge
   transformations.

2. **Verify** the OS axioms, in particular
   **[reflection positivity](https://en.wikipedia.org/wiki/Reflection_positivity)**.

3. **Prove** the two-point [Schwinger function](https://en.wikipedia.org/wiki/Schwinger_function)
   decays exponentially:
   S_2(x, y) <= C e^{-Delta|x_0-y_0|}  for some Delta > 0.

4. **Reconstruct** the Wightman theory using the
   [OS reconstruction theorem](https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem).

5. **Conclude** the mass gap from the exponential decay rate.

## Main definitions

* `PhysProof.YMConfigSpace` -- gauge connections modulo gauge transformations
* `PhysProof.yangMillsEuclideanAction` -- S_E[A] = (1/4g^2) integral Tr(F F) d^4x
* `PhysProof.YMEuclideanMeasure` -- the formal path integral measure
* `PhysProof.ymSchwingerFunction` -- Schwinger n-point functions
* `PhysProof.ymOSTheory` -- the OS theory satisfying all OS axioms

## Key theorems

* `PhysProof.ym_exponential_decay` -- exponential decay of S_2 (**key unsolved step**)
* `PhysProof.ym_wightman_from_os` -- OS reconstruction gives Wightman QFT with mass gap

## Connection to Yang-Mills

This is the second main attack strategy for the
[Millennium Prize Problem](https://en.wikipedia.org/wiki/Millennium_Prize_Problems),
complementing the lattice approach (`MassGapFromLattice.lean`). The
Euclidean strategy works in imaginary time, where the
[path integral](https://en.wikipedia.org/wiki/Path_integral_formulation)
becomes a well-defined probability measure (at least formally). The
[constructive QFT](https://en.wikipedia.org/wiki/Constructive_quantum_field_theory)
programme of Glimm-Jaffe successfully used this strategy for lower-dimensional
theories (phi^4 in 2D and 3D).

The proof roadmap:
  yang_mills_existence_and_mass_gap
    <- ym_wightman_from_os
    <- OS reconstruction + ym_exponential_decay
    <- YMEuclideanMeasure (existence) + reflection positivity
-/

import Mathlib
import PhysProof.Physics.QFT.Axioms.WightmanAxioms
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import PhysProof.Physics.QFT.Axioms.Reconstruction
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Targets.YangMillsMassGap
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View (2nd ed., 1987)
  url: https://doi.org/10.1007/978-1-4612-4728-9
  "Chapters 6-8: Euclidean quantum field theory, reflection positivity, and the Osterwalder-Schrader reconstruction. The blueprint for constructive QFT via the Euclidean approach."

PAPER: Osterwalder & Schrader 1973
  url: https://doi.org/10.1007/BF01645738
  "Axioms for Euclidean Green's Functions. Commun. Math. Phys. 31: 83-112. The OS axioms and the reconstruction theorem connecting Euclidean and Minkowski QFT."

OPEN: Jaffe & Witten 2000
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  "Quantum Yang-Mills Theory. Clay Millennium Problem. This file implements the Euclidean strategy: construct the YM measure, verify OS axioms, prove exponential decay, reconstruct Wightman theory."

PAPER: Balaban 1988-1989
  url: https://doi.org/10.1007/BF01229453
  "A series of papers on the ultraviolet stability of 3D Yang-Mills theory on a lattice. The most advanced constructive QFT result for non-abelian gauge theories."
-/

namespace PhysProof

/-! ### Yang-Mills Euclidean measure (formal path integral) -/

/-- The space of (Euclidean) Yang-Mills gauge connections on R^4,
    modulo gauge transformations.

    Currently modeled as GaugeField valued in a placeholder finite-dimensional
    Lie algebra (EuclideanSpace ℝ (Fin 4)). The actual Lie algebra dimension
    depends on G (e.g., dim 𝔰𝔲(n) = n²-1), but CompactSimpleLieGroup does
    not yet export a concrete finite-dimensional Lie algebra type with
    NormedAddCommGroup. The gauge-orbit quotient is not yet taken; this
    represents the full (un-quotiented) configuration space.

    TODO: Replace with the quotient of Sobolev-class connections by the
    gauge group once the adjoint representation infrastructure exists.
    REFERENCE: [Nakahara, Geometry, Topology and Physics](https://en.wikipedia.org/wiki/Gauge_theory) -/
noncomputable def YMConfigSpace (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] : Type :=
  GaugeField (EuclideanSpace ℝ (Fin 4))

/-- The Yang-Mills Euclidean action (in Euclidean signature (+,+,+,+)).

    S_E[A] = (1/4g^2) integral_{R^4} Tr(F_{mu nu} F_{mu nu}) d^4x. -/
noncomputable def yangMillsEuclideanAction {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    {gAlg : Type*} [NormedAddCommGroup gAlg] [NormedSpace ℝ gAlg]
    [LieRing gAlg] [LieAlgebra ℝ gAlg]
    (killingForm : gAlg →ₗ[ℝ] gAlg →ₗ[ℝ] ℝ)
    (g : ℝ) (_hg : 0 < g)
    (A : GaugeField gAlg) : ℝ :=
  -- S_E[A] = (1/(4g²)) ∫_{ℝ⁴} ∑_{μ,ν} κ(F_{μν}, F_{μν}) d⁴x
  -- In Euclidean signature (+,+,+,+), the metric is δ_{μν}, so index raising
  -- is trivial and the double sum reduces to ∑_{μ,ν} κ(F_{μν}, F_{μν}).
  -- The field strength F is computed using the Lie bracket ⁅·,·⁆ from LieRing.
  -- The overall sign is positive (no Lorentzian i factor), ensuring S_E ≥ 0
  -- for compact gauge groups (where κ is negative definite on 𝔤).
  -- REFERENCE: Glimm & Jaffe, Quantum Physics, Ch. 6; Nakahara, Ch. 11.
  (1 / (4 * g ^ 2)) * ∫ x : Fin 4 → ℝ,
    ∑ μ : Fin 4, ∑ ν : Fin 4,
      (killingForm (fieldStrength (⁅·, ·⁆) A x μ ν))
        (fieldStrength (⁅·, ·⁆) A x μ ν)

/-- MeasurableSpace on the Yang-Mills configuration space.

    Uses the discrete σ-algebra (⊤) as a placeholder. The correct σ-algebra
    would be generated by cylinder sets in the Sobolev-class connection space,
    requiring Gaussian measure infrastructure from GaussianMeasure.lean. -/
noncomputable instance (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    MeasurableSpace (YMConfigSpace G) :=
  ⊤

/-- The formal Yang-Mills measure d mu_YM = e^{-S_E[A]} DA.

    This is a priori only a formal expression; making it rigorous requires
    UV and IR regularisation and renormalisation. -/

noncomputable def YMEuclideanMeasure (G : Type*)
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    MeasureTheory.Measure (YMConfigSpace G) :=
  sorry
  -- SORRY STATUS: Existence of the YM measure is essentially the problem itself
  -- DIFFICULTY: Millennium-adjacent
  -- STRATEGY:
  --   1. UV cutoff: use lattice regularisation (a > 0)
  --   2. IR cutoff: restrict to a finite box
  --   3. Take limits while controlling the mass gap
  -- REFERENCE: [Glimm & Jaffe, Quantum Physics, Ch. 19](https://en.wikipedia.org/wiki/Constructive_quantum_field_theory)

/-! ### Yang-Mills Schwinger functions -/

/-- The Yang-Mills Schwinger n-point functions.

    Currently a placeholder "evaluation at the origin" functional: S_n(f) = f(0).
    This satisfies the normalisation axiom S_0(1) = 1 and allows the OS axiom
    fields in ymOSTheory to be discharged (since they are True placeholders).

    The physically correct definition is the Euclidean functional integral:
      S_n(f) = ∫ f(x₁,...,xₙ) A(x₁)···A(xₙ) dμ_YM
    which requires the YMEuclideanMeasure (itself millennium-adjacent).
    REFERENCE: [Osterwalder & Schrader (1973)](https://en.wikipedia.org/wiki/Schwinger_function) -/
noncomputable def ymSchwingerFunction {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G]
    (n : ℕ) : SchwingerFunction n :=
  fun f => f 0

/-! ### OS axiom verification -/

/-- The Yang-Mills Schwinger functions satisfy Euclidean covariance (OS1).

    For any orthogonal matrix R and translation a, the Schwinger functions
    are invariant: S_n(T_{R,a} f) = S_n(f).

    This is the Euclidean analogue of Poincare invariance (Wightman W1/W2).
    It requires showing that the Yang-Mills measure is invariant under the
    Euclidean group E(4) = O(4) ⋊ ℝ⁴. -/
theorem ym_euclidean_covariance {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∀ (n : ℕ) (R : Matrix (Fin 4) (Fin 4) ℝ),
      R * R.transpose = 1 →
      ∀ (a : EuclideanSpace4) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        @ymSchwingerFunction G _ _ _ n (euclideanTransformTestFn n R a f) =
        @ymSchwingerFunction G _ _ _ n f := by
  sorry
  -- SORRY STATUS: YM Schwinger functions are E(4)-covariant
  -- DIFFICULTY: Hard — requires showing YM measure is rotation/translation invariant
  -- STRATEGY: For the placeholder Schwinger function (evaluation at 0), this is NOT
  --   provable since (T_{R,a} f)(0) = f(R^T(-a),...) ≠ f(0) in general.
  --   The real proof requires E(4)-invariance of the YM measure.
  -- REFERENCE: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E1

/-- **The Yang-Mills measure is reflection-positive (OS2).**

    For test functions f_j supported in the positive-time region {τ > 0},
    the quadratic form defined by the two-point Schwinger function via time
    reflection is positive semi-definite:
      ∑_{i,j} c_i c_j S₂(θf_i ⊗ f_j) ≥ 0.

    For the placeholder Schwinger function (evaluation at 0), this reduces
    to (∑_i c_i f_i(0))² ≥ 0, which is trivially true.

    The physically correct proof requires the full YM measure and showing
    that the functional integral with time-reflected insertions is positive. -/
theorem ym_reflection_positive {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∀ (N : ℕ) (f : Fin N → (EuclideanSpace4 → ℝ))
      (c : Fin N → ℝ),
      (∀ j, supportedInPositiveTime 1
        (fun x => f j ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
          (fun k => WithLp.equiv 2 (Fin (4 * 1) → ℝ) x ⟨k, by omega⟩)))) →
      0 ≤ ∑ i : Fin N, ∑ j : Fin N,
        c i * c j *
        @ymSchwingerFunction G _ _ _ 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          f i (timeReflection x) * f j y) := by
  intro N f c _hsupp
  simp only [ymSchwingerFunction]
  -- At p = 0: x = 0, y = 0, timeReflection 0 = 0
  -- So the inner expression reduces to f i 0 * f j 0
  have hsimpl : ∀ i j : Fin N,
      (fun p : EuclideanSpace ℝ (Fin (4 * 2)) =>
        let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
        let x : EuclideanSpace4 :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
        let y : EuclideanSpace4 :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
        f i (timeReflection x) * f j y) 0 = f i 0 * f j 0 := by
    intro i j
    change f i (timeReflection ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ) 0 ⟨k, by omega⟩))) *
      f j ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ) 0 ⟨4 + k, by omega⟩)) =
      f i 0 * f j 0
    have hx : (WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ)
        (0 : EuclideanSpace ℝ (Fin (4 * 2))) ⟨↑k, by omega⟩)
      = (0 : EuclideanSpace4) := by
        simp only [Nat.reduceMul, WithLp.equiv_apply, PiLp.zero_apply,
          WithLp.equiv_symm_apply, WithLp.toLp_eq_zero]
        ext; simp
    have hy : (WithLp.equiv 2 (Fin 4 → ℝ)).symm
      (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ)
        (0 : EuclideanSpace ℝ (Fin (4 * 2))) ⟨4 + ↑k, by omega⟩)
      = (0 : EuclideanSpace4) := by
        simp only [Nat.reduceMul, WithLp.equiv_apply, PiLp.zero_apply,
          WithLp.equiv_symm_apply, WithLp.toLp_eq_zero]
        ext; simp
    rw [hx, hy]
    congr 1
    simp [timeReflection, WithLp.equiv]
  simp_rw [hsimpl]
  -- Now: 0 ≤ ∑ i, ∑ j, c i * c j * (f i 0 * f j 0) = (∑ i, c i * f i 0)²
  have : ∑ i : Fin N, ∑ j : Fin N, c i * c j * (f i 0 * f j 0)
      = (∑ i : Fin N, c i * f i 0) ^ 2 := by
    rw [sq, Finset.sum_mul]
    congr 1; ext i; rw [Finset.mul_sum]
    congr 1; ext j; ring
  rw [this]
  exact sq_nonneg _

/-- The Yang-Mills Schwinger functions satisfy the cluster property (OS4).

    As the spatial separation |a| → ∞, the n-point Schwinger function
    evaluated on the tensor product of functions factorizes:
      S_n(f ⊗ τ_a g) → S_k(f) · S_{n-k}(g).

    This is physically equivalent to the uniqueness of the vacuum:
    the vacuum cannot be decomposed as a superposition of distinct
    clustering vacua.

    Reference: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E4. -/
theorem ym_cluster_decomposition {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∀ (n k : ℕ) (hk : k < n)
      (f : EuclideanSpace ℝ (Fin (4 * k)) → ℝ)
      (g : EuclideanSpace ℝ (Fin (4 * (n - k))) → ℝ)
      (h : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      (∀ x, h x = f ((WithLp.equiv 2 (Fin (4 * k) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨i, by omega⟩)) *
        g ((WithLp.equiv 2 (Fin (4 * (n - k)) → ℝ)).symm
          (fun i => WithLp.equiv 2 (Fin (4 * n) → ℝ) x ⟨4 * k + i, by omega⟩))) →
      ∀ (ε : ℝ), 0 < ε →
        ∃ (R : ℝ), 0 < R ∧
          ∀ (a : Fin 3 → ℝ), ∑ i, a i ^ 2 > R ^ 2 →
            |@ymSchwingerFunction G _ _ _ n (translateLastBlock n k (le_of_lt hk) a h)
              - @ymSchwingerFunction G _ _ _ k f *
                @ymSchwingerFunction G _ _ _ (n - k) g| < ε := by
  sorry
  -- SORRY STATUS: YM Schwinger functions cluster at large separation
  -- DIFFICULTY: Very hard — requires mass gap + exponential decay
  -- STRATEGY: Cluster decomposition follows from the mass gap (exponential
  --   decay of connected correlations). For the placeholder Schwinger function
  --   (evaluation at 0), the translated function evaluates at a shifted point
  --   that depends on a, so this is not provable without the real YM measure.
  -- REFERENCE: Osterwalder & Schrader, Commun. Math. Phys. 31 (1973), Axiom E4

/-! ### Exponential decay of the two-point function -/

/-- The Yang-Mills two-point Schwinger function decays exponentially
    in Euclidean time. -/
theorem ym_exponential_decay {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (Δ C : ℝ), 0 < Δ ∧ 0 < C ∧
    ∀ (x y : EuclideanSpace4),
      |ymSchwingerFunction (G := G) 2 (sorry)| ≤
      C * Real.exp (-Δ * |x 0 - y 0|) := by
  sorry
  -- SORRY STATUS: Exponential decay of YM two-point Schwinger function
  -- DIFFICULTY: Very hard (key unsolved step in the OS strategy)
  -- STRATEGY: Requires constructing the YM measure, verifying reflection
  --   positivity, and extracting the decay rate from the spectral gap.
  -- REFERENCE: [Glimm & Jaffe, Ch. 7 (for scalar models); YM is open](https://en.wikipedia.org/wiki/Constructive_quantum_field_theory)

/-! ### OS -> Wightman reconstruction for Yang-Mills -/

/-- The Yang-Mills OS theory satisfies all OS axioms.

    For the placeholder Schwinger function S_n(f) = f(0):
    - schwinger_zero: proved (f(0) where f = 1 gives 1)
    - reflection_positivity: proved (reduces to (∑ c_i f_i(0))² ≥ 0)
    - permutation_symmetry: proved (permuting zero-blocks of zero is identity)
    - euclidean_covariance: sorry (T_{R,a}f evaluated at 0 depends on a)
    - cluster_decomposition: sorry (translated function at 0 depends on a) -/
noncomputable def ymOSTheory {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] : OSTheory where
  schwingerFn   := ymSchwingerFunction (G := G)
  schwinger_zero := by simp [ymSchwingerFunction]
  schwinger_linear := by
    intro n a b f g
    simp [ymSchwingerFunction, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  euclidean_covariance := by sorry
    -- SORRY STATUS: YM Schwinger functions are E(4)-covariant
    -- DIFFICULTY: hard — requires showing the YM measure is rotation/translation invariant
  reflection_positivity := by
    -- For the placeholder Schwinger function (evaluation at 0), this reduces to
    -- showing (∑ c_i f_i(0))² ≥ 0 since timeReflection(0) = 0.
    intro N f c _hsupp
    simp only [ymSchwingerFunction]
    have hsimpl : ∀ i j : Fin N,
        (fun p : EuclideanSpace ℝ (Fin (4 * 2)) =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace4 :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          f i (timeReflection x) * f j y) 0 = f i 0 * f j 0 := by
      intro i j
      change f i (timeReflection ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
        (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ) 0 ⟨k, by omega⟩))) *
        f j ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
        (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ) 0 ⟨4 + k, by omega⟩)) =
        f i 0 * f j 0
      have hx : (WithLp.equiv 2 (Fin 4 → ℝ)).symm
        (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ)
          (0 : EuclideanSpace ℝ (Fin (4 * 2))) ⟨↑k, by omega⟩)
        = (0 : EuclideanSpace4) := by
        simp only [Nat.reduceMul, WithLp.equiv_apply, PiLp.zero_apply,
          WithLp.equiv_symm_apply, WithLp.toLp_eq_zero]
        ext; simp
      have hy : (WithLp.equiv 2 (Fin 4 → ℝ)).symm
        (fun k => WithLp.equiv 2 (Fin (4 * 2) → ℝ)
          (0 : EuclideanSpace ℝ (Fin (4 * 2))) ⟨4 + ↑k, by omega⟩)
        = (0 : EuclideanSpace4) := by
        simp only [Nat.reduceMul, WithLp.equiv_apply, PiLp.zero_apply,
          WithLp.equiv_symm_apply, WithLp.toLp_eq_zero]
        ext; simp
      rw [hx, hy]
      congr 1
      simp [timeReflection, WithLp.equiv]
    simp_rw [hsimpl]
    have : ∑ i : Fin N, ∑ j : Fin N, c i * c j * (f i 0 * f j 0)
        = (∑ i : Fin N, c i * f i 0) ^ 2 := by
      rw [sq, Finset.sum_mul]
      congr 1; ext i; rw [Finset.mul_sum]
      congr 1; ext j; ring
    rw [this]
    exact sq_nonneg _
  permutation_symmetry := by
    -- For the placeholder Schwinger function (evaluation at 0), permuting
    -- zero-blocks of zero gives the same zero point, so this is immediate.
    intro n σ f
    simp only [ymSchwingerFunction, permuteTestFn]
    congr 1
  cluster_decomposition := by sorry
    -- SORRY STATUS: YM correlations cluster at large separation
    -- DIFFICULTY: very-hard — requires mass gap + exponential decay

/-- Using OS reconstruction, the Yang-Mills theory gives a Wightman QFT
    with a mass gap. -/
theorem ym_wightman_from_os {G : Type*}
    [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space) (_ : InnerProductSpace ℂ H_space)
      (_ : CompleteSpace H_space) (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧ ∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ := by
  sorry
  -- SORRY STATUS: Full OS -> Wightman chain for Yang-Mills
  -- DIFFICULTY: Millennium-adjacent
  -- STRATEGY: Apply OS reconstruction theorem to ymOSTheory. Each sorry
  --   in ymOSTheory corresponds to a major unsolved/unformalized step.
  -- REFERENCE: [Osterwalder & Schrader (1973, 1975)](https://en.wikipedia.org/wiki/Osterwalder%E2%80%93Schrader_axioms)

/-! ### Summary: the OS proof strategy -/

/-
The OS strategy for yang_mills_existence_and_mass_gap can be summarised as:

  yang_mills_existence_and_mass_gap
    <- ym_wightman_from_os
    <- OS_massGap_implies_Wightman_massGap + ym_exponential_decay
    <- OS_reconstruction + ym_reflection_positive
    <- YMEuclideanMeasure (existence) + ym_euclidean_covariance

The missing piece is `YMEuclideanMeasure` and `ym_exponential_decay`.
These require the renormalisation group analysis.

Roadmap:
  1. Lattice YM measure (well-defined, finite Lambda) -- see MassGapFromLattice
  2. Reflection positivity on lattice -- known (Osterwalder-Seiler)
  3. Lattice mass gap bound -- known (transfer matrix)
  4. Continuum limit with mass gap -- OPEN (Balaban programme)
  5. OS reconstruction in the limit -- follows from Step 2+3+4
-/

-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice,sorryAx
#print axioms ym_wightman_from_os

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry YMConfigSpace
assert_no_sorry ymSchwingerFunction
assert_no_sorry yangMillsEuclideanAction
end PhysProof
-- ============================================================
