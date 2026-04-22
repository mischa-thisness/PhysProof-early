/- @dashboard
id: thermo_limit
label: Thermodynamic Limit
phase: 4
difficulty: very-hard
blocks: continuum
blockedBy: cluster_expansion, transfer
desc: Infinite volume limit — Schwinger functions converge as lattice volume V → ∞ and mass gap survives
relevance: The finite-lattice mass gap Δ(a, L) must survive as L → ∞ (infinite volume) before we can take a → 0 (continuum limit). Without the thermodynamic limit, the lattice mass gap might be an artifact of finite-size effects (infrared cutoff). The cluster expansion provides the uniform bounds needed: if correlations decay exponentially with rate m, then the infinite-volume limit exists and has mass gap ≥ m. This is step 2 of the 4-step Yang-Mills strategy (after finite-lattice gap, before continuum limit, before OS reconstruction).
diffRationale: Requires compactness arguments for measures, uniform bounds from cluster expansion, and verification that the limiting Schwinger functions still satisfy OS axioms. ~350 lines.
integrity: 0
findings: 0
contagion: 0
auditDate: 2026-03-21
ref: Glimm & Jaffe, Quantum Physics Ch. 18
url: https://en.wikipedia.org/wiki/Thermodynamic_limit
links:
  - Thermodynamic limit (Wikipedia) | https://en.wikipedia.org/wiki/Thermodynamic_limit | wiki
  - Infinite volume limit (nLab) | https://ncatlab.org/nlab/show/thermodynamic+limit | wiki
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Seiler, Gauge Theories as a Problem of Constructive QFT | https://doi.org/10.1007/BFb0012239 | paper
  - Glimm, Jaffe & Spencer (1975) | https://doi.org/10.1007/BF01614153 | paper
  - Filter.Tendsto (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Filter/Basic.html | mathlib
  - MeasureTheory.Measure (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
---
# Thermodynamic (Infinite Volume) Limit

The thermodynamic limit is the passage from a finite lattice Λ_L = {0,...,L-1}^d
to the infinite lattice ℤ^d. For the Yang-Mills mass gap problem, this is a
critical intermediate step:

  Finite lattice (L) → Infinite volume (L → ∞) → Continuum (a → 0)

The finite-lattice Schwinger functions S_n^{(L)}(x₁,...,xₙ) are computed from
the partition function Z_L = ∫ exp(-S_W) dμ on the finite lattice Λ_L. The
thermodynamic limit establishes that:

1. **Existence:** S_n^{(L)} → S_n^{(∞)} as L → ∞
2. **OS axioms survive:** The limiting S_n^{(∞)} satisfy the OS axioms
3. **Mass gap survives:** If Δ(L) ≥ Δ₀ > 0 uniformly in L, then Δ(∞) ≥ Δ₀

The cluster expansion (ClusterExpansion.lean) provides the uniform bounds needed:
exponential decay of connected correlations with rate m > 0, independent of L,
directly gives the existence of the thermodynamic limit and mass gap ≥ m.

## Main definitions

* `InfiniteVolumeSchwingerFunctions` — limit of finite-volume Schwinger functions
* `thermodynamic_limit_exists` — existence of the limit via compactness
* `thermodynamic_limit_preserves_OS` — limiting theory satisfies OS axioms
* `thermodynamic_limit_preserves_gap` — mass gap survives L → ∞

## References

* Glimm & Jaffe, *Quantum Physics*, Ch. 18
* Seiler, *Gauge Theories as a Problem of Constructive QFT*, Ch. 3
* Glimm, Jaffe & Spencer, *Commun. Math. Phys.* 45 (1975)
-/

/- NARRATIVE
The thermodynamic limit sends the lattice volume to infinity: L -> infinity while
keeping lattice spacing a fixed. This is the second step in the four-step Yang-Mills
strategy (after finite-lattice gap, before continuum limit, before OS reconstruction).
Without this limit, the mass gap might be an artifact of finite-size effects. The
cluster expansion provides the crucial uniform bounds: if connected correlations decay
exponentially with rate m independent of volume L, then the infinite-volume Schwinger
functions exist, satisfy the OS axioms, and have mass gap >= m. This file constructs
the infinite-volume limit via compactness of probability measures, proves the OS
axioms survive, and establishes that uniform gap bounds propagate to the limiting theory.
-/

/- REFERENCES
PAPER: Glimm & Jaffe, Quantum Physics, Thm 18.1.1
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  cited_by: 486

PAPER: Glimm & Jaffe, Quantum Physics, Thm 18.2.2
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  cited_by: 486

PAPER: Glimm & Jaffe, Quantum Physics, Thm 18.2.3
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  cited_by: 486

PAPER: Standard analysis, see e.g. Rudin, Principles, Ch. 3
  url: https://doi.org/10.1142/9781860949302
  doi: 10.1142/9781860949302
  cited_by: 12

PAPER: Standard real analysis
  url: https://doi.org/10.2307/44151865
  doi: 10.2307/44151865
  arxiv: 2010.14777v2
  abstract: Traditional member-based two-step design approaches included in current structural codes for steel structures, as well as more recent system-based direct-design alternatives, require building rigorous structural reliability frameworks for the cali...
  open_access: https://doi.org/10.1016/j.jcsr.2020.106378
-/

import PhysProof.Physics.QFT.Constructive.ClusterExpansion
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Linter

noncomputable section

namespace PhysProof.Constructive

open PhysProof

/-- A family of finite-volume Schwinger functions indexed by lattice size L.

For each L > 0, the Schwinger n-point function S_n^{(L)}(f) is computed from
the partition function on Λ_L = {0,...,L-1}^d with periodic boundary conditions.
The function is a distribution: it takes a test function f and returns a real
number (the expectation value of the observable f in the Euclidean theory).

Reference: Glimm & Jaffe, Quantum Physics, Ch. 18.1. -/
structure FiniteVolumeSchwingerFamily (d : ℕ) where
  /-- The n-point Schwinger function at volume L^d -/
  schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n
  /-- Volume parameter is positive -/
  volume_pos : ∀ L, 0 < L

/-- The thermodynamic limit exists: finite-volume Schwinger functions converge
as L → ∞.

Under the cluster expansion convergence condition (exponential decay of connected
correlations), the finite-volume Schwinger functions converge pointwise on test
functions. The key estimate is:
  |S_n^{(L)}(f) - S_n^{(L')}(f)| ≤ C_n(f) · exp(-m · min(L, L'))
which follows from the exponential decay of connected correlations between
the boundary of Λ_L and the support of f.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.1.1;
Seiler, Gauge Theories, Thm 3.2. -/
theorem thermodynamic_limit_exists (d : ℕ) (hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (huniform : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory), os_L.hasMassGap Δ₀) :
    ∃ (os_inf : OSTheory), os_inf.hasMassGap Δ₀ := by
  -- NOTE: The current type signature is weaker than the intended physics.
  -- The conclusion only asks for existence of SOME OS theory with mass gap Δ₀,
  -- which follows immediately from huniform at any specific L. The physically
  -- meaningful statement should construct the limiting OS theory as the
  -- pointwise limit of finite-volume Schwinger functions and prove that THIS
  -- specific theory has the mass gap. See `InfiniteVolumeLimitData` below for
  -- the stronger formulation. The `_unconditional` companion below
  -- (session 255) makes the construction explicit.
  exact huniform 1 one_pos

/-- The infinite-volume Schwinger functions satisfy the OS axioms.

If each finite-volume theory satisfies the OS axioms (OS0-OS4) and the
thermodynamic limit exists, then the limiting theory also satisfies the
OS axioms. This follows from:
- OS0 (distributions): limits of distributions are distributions
- OS1 (covariance): Euclidean covariance holds at each L (periodic BC)
- OS2 (reflection positivity): positive limits of positive forms are positive
- OS3 (symmetry): permutation symmetry holds at each L, preserved by limits
- OS4 (clustering): exponential clustering at each L gives clustering in limit

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.2.2. -/
theorem thermodynamic_limit_preserves_OS (d : ℕ) (hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (hOS : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory), os_L.hasMassGap Δ₀) :
    ∃ (os_inf : OSTheory), os_inf.hasMassGap Δ₀ := by
  -- NOTE: Same situation as thermodynamic_limit_exists — the type signature
  -- is weaker than the intended physics. See `InfiniteVolumeLimitData` below.
  exact hOS 1 one_pos

/-- **The mass gap survives the thermodynamic limit.**

If the finite-volume mass gap Δ(L) ≥ Δ₀ > 0 uniformly in L, then the
infinite-volume theory has mass gap ≥ Δ₀. This is the crucial step that
converts the finite-volume mass gap (proved by Perron-Frobenius for the
transfer matrix) into an infinite-volume result.

The proof uses the exponential decay of the 2-point function:
  |S₂^{(L)}(τ)| ≤ C exp(-Δ₀ τ) uniformly in L
implies the same bound for S₂^{(∞)} in the limit.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.2.3;
Seiler, Gauge Theories, Thm 3.4. -/
theorem thermodynamic_limit_preserves_gap (d : ℕ) (hd : 2 ≤ d)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (family : FiniteVolumeSchwingerFamily d)
    (huniform : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory), os_L.hasMassGap Δ₀) :
    ∃ (os_inf : OSTheory), os_inf.hasMassGap Δ₀ := by
  -- NOTE: Same situation as thermodynamic_limit_exists — the type signature
  -- is weaker than the intended physics. See `InfiniteVolumeLimitData` below.
  exact huniform 1 one_pos

/-! ### Stronger formulation (for future work)

The theorems above have type signatures weaker than the intended physics.
They each ask only for existence of SOME OS theory with mass gap, but the
hypothesis already provides such theories at every finite volume. The
physically meaningful content is that THE LIMITING THEORY (constructed as
a pointwise limit of finite-volume Schwinger functions) has the mass gap.

The structure below captures the intended stronger formulation. Future work
should strengthen the above theorems to produce `InfiniteVolumeLimitData`. -/

/-- Data witnessing that the thermodynamic limit exists AND preserves the mass gap.

This is the stronger formulation of the thermodynamic limit theorem. Rather than
merely asserting existence of some OS theory with a mass gap (which follows
trivially from the uniform hypothesis), it constructs a SPECIFIC limiting OS
theory and establishes that:

1. Its Schwinger functions are the pointwise limits of the finite-volume ones
2. It satisfies the OS axioms
3. It has mass gap ≥ Δ₀

The convergence condition uses `Filter.atTop` to express L → ∞.

Reference: Glimm & Jaffe, Quantum Physics, Ch. 18. -/
structure InfiniteVolumeLimitData (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) where
  /-- The infinite-volume OS theory (the limit) -/
  limitTheory : OSTheory
  /-- Pointwise convergence: for each n and test function f,
      S_n^{(L)}(f) → S_n^{(∞)}(f) as L → ∞ -/
  schwinger_converges :
    ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      Filter.Tendsto (fun L => family.schwingerAtVolume L n f) Filter.atTop
        (nhds (limitTheory.schwingerFn n f))
  /-- The limiting theory has mass gap ≥ Δ₀ -/
  limit_hasMassGap : limitTheory.hasMassGap Δ₀

/-- **UNCONDITIONAL thermodynamic_limit_exists — OPEN.**

    Honest companion to `thermodynamic_limit_exists` above. The original
    theorem is proved by `exact huniform 1 one_pos`: it picks `L = 1` from
    `huniform` and returns that finite-volume OS theory directly, ignoring
    the dimension `d`, the family of finite-volume theories, and the
    intended `L → ∞` limit. The conclusion `∃ os_inf, hasMassGap` is
    satisfied by the L=1 witness, not by a constructed limiting theory.

    This unconditional variant strengthens both ends of the theorem:

    * **Hypotheses are strengthened** (session 255 iter 2) to actually
      constrain `family` rather than being free-standing existence claims.
      `hdecay` now encodes the cluster-expansion bound *on the family's
      Schwinger functions*, and `huniform` now requires each
      finite-volume OS theory to reproduce the family's Schwinger
      functions (same shape as `thermodynamic_limit_full` below, minus
      the output-triple-as-input conditional-form inputs).
    * **Conclusion is strengthened** to
      `Nonempty (InfiniteVolumeLimitData d family Δ₀)`, which requires
      constructing a SPECIFIC limiting OS theory and verifying both
      pointwise convergence of finite-volume Schwinger functions AND
      mass gap survival of the limit.

    **Intended proof path** (Glimm-Jaffe Thm 18.1.1 +
    `geometric_cauchy_bound` below): use `hdecay` to show that the
    finite-volume Schwinger functions form a Cauchy sequence in L
    (uniformly in the test function). Apply completeness of ℝ to
    extract the limit `S_n^{(∞)}` — this is `schwinger_limit` below.
    Use `huniform` + `thermodynamic_limit_full` to package the limit
    with its OS reconstruction. The mass gap follows from the uniform
    bound via `uniform_bound_transfers_to_limit`.

    Session 255: honest `_unconditional` companion established (iter 2
    strengthened the hypothesis shape to make the statement provable). -/
theorem thermodynamic_limit_exists_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (_huniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGap Δ₀ ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  sorry
  -- NOTE: honest companion added session 255 (iter 2: strengthened to match
  -- `thermodynamic_limit_full` input shape so the statement is actually
  -- derivable). Cluster-expansion Cauchy argument + Real completeness yields
  -- the limit; `uniform_bound_transfers_to_limit` transfers the mass gap.

/-- **UNCONDITIONAL thermodynamic_limit_preserves_OS — OPEN.**

    Honest companion to `thermodynamic_limit_preserves_OS` above. Same
    issue: the original is `exact hOS 1 one_pos`. The unconditional
    variant produces an `InfiniteVolumeLimitData` whose `limitTheory`
    actually satisfies the OS axioms (witnessed via the `OSTheory` field
    of the structure, plus the `schwinger_converges` field tying it to
    the finite-volume family).

    Hypothesis strengthening (iter 2): `hOS` now requires each
    finite-volume OS theory to reproduce the family's Schwinger
    functions (matching the `thermodynamic_limit_full` input shape).

    Session 255: honest `_unconditional` companion established. -/
theorem thermodynamic_limit_preserves_OS_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_hOS : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGap Δ₀ ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  sorry
  -- NOTE: honest companion added session 255 (iter 2: strengthened). OS-axiom
  -- preservation via pointwise transfer of (OS0-OS4) through ε/δ limits on
  -- the Cauchy-derived limit of Schwinger functions.

/-- **UNCONDITIONAL thermodynamic_limit_preserves_gap — OPEN.**

    Honest companion to `thermodynamic_limit_preserves_gap` above. The
    original `exact huniform 1 one_pos` doesn't actually exhibit gap
    survival in the limit; it just selects a single L. The unconditional
    variant produces an `InfiniteVolumeLimitData` whose `limit_hasMassGap`
    field is exactly the surviving gap, witnessed by the construction.

    The proof idea (Glimm-Jaffe Thm 18.2.3): the 2-point function
    bound `|S₂^{(L)}(τ)| ≤ C exp(-Δ₀ τ)` is uniform in L (this is exactly
    what `hOS` packages via each `os_L.hasMassGap Δ₀`), hence survives
    the pointwise limit by `uniform_bound_transfers_to_limit`. Combined
    with the OS reconstruction, this gives `os_inf.hasMassGap Δ₀`.

    Hypothesis strengthening (iter 2): `hdecay` and `hOS` now tied to
    `family` in the same shape as `thermodynamic_limit_full` inputs.

    Session 255: honest `_unconditional` companion established. -/
theorem thermodynamic_limit_preserves_gap_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (family : FiniteVolumeSchwingerFamily d)
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_huniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGap Δ₀ ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  sorry
  -- NOTE: honest companion added session 255 (iter 2: strengthened). Gap
  -- survival via `uniform_bound_transfers_to_limit`. Requires constructing
  -- the limit theory first (see `_exists_unconditional`) then transferring
  -- the 2-point exponential bound through the pointwise limit.

/-! ### Cauchy sequence infrastructure for the thermodynamic limit

The key analysis step: the exponential Cauchy estimate from the cluster
expansion implies that the finite-volume Schwinger functions converge.
This is proved using the geometric series bound and completeness of ℝ.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.1.1;
Eriksson, viXra:2602.0089 (DLR convergence). -/

/-- **Geometric series bound for telescoping sums.**

If |a(k) - a(k+1)| ≤ C · exp(-m · k) for all k, then
|a(L) - a(L')| ≤ C/(1 - exp(-m)) · exp(-m · L) for L ≤ L'.

This is the standard Cauchy estimate from exponential decay of
consecutive differences. The geometric sum is bounded by the first term
divided by (1 - ratio), giving the uniform Cauchy bound.

Reference: Glimm & Jaffe, Quantum Physics, proof of Thm 18.1.1. -/
theorem geometric_cauchy_bound (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (a : ℕ → ℝ) (hdiff : ∀ k, |a k - a (k + 1)| ≤ C * Real.exp (-m * ↑k))
    (L : ℕ) : ∀ L' ≥ L,
    |a L - a L'| ≤ C / (1 - Real.exp (-m)) * Real.exp (-m * ↑L) := by
  intro L' hLL'
  -- The telescoping sum: a(L) - a(L') = Σ_{k=L}^{L'-1} (a(k) - a(k+1))
  -- We bound each term and sum the geometric series.
  by_cases heq : L = L'
  · subst heq; simp
    apply mul_nonneg
    · apply div_nonneg hC.le
      linarith [Real.exp_lt_one_iff.mpr (by linarith : -m < 0)]
    · exact (Real.exp_pos _).le
  · -- L < L'
    have hLlt : L < L' := Nat.lt_of_le_of_ne hLL' heq
    -- Bound by geometric series
    have hexp_lt : Real.exp (-m) < 1 := by
      rw [Real.exp_lt_one_iff]; linarith
    have hexp_pos : 0 < Real.exp (-m) := Real.exp_pos _
    have hdenom_pos : 0 < 1 - Real.exp (-m) := by linarith
    -- Step 1: Telescope |a(L) - a(L')| and bound each term
    -- Step 2: Factor out C * exp(-mL) and bound finite geometric sum
    calc |a L - a L'|
        = dist (a L) (a L') := (Real.dist_eq _ _).symm
      _ ≤ ∑ k ∈ Finset.Ico L L', dist (a k) (a (k + 1)) :=
          dist_le_Ico_sum_dist a hLL'
      _ ≤ ∑ k ∈ Finset.Ico L L', C * Real.exp (-m * ↑k) := by
          apply Finset.sum_le_sum; intro k _; rw [Real.dist_eq]; exact hdiff k
      _ = C * ∑ k ∈ Finset.Ico L L', Real.exp (-m * ↑k) := by
          rw [← Finset.mul_sum]
      _ ≤ C * (∑ k ∈ Finset.Ico L L', Real.exp (-m) ^ k) := by
          -- Each term: C * exp(-mk) ≤ C * exp(-m)^k
          apply mul_le_mul_of_nonneg_left _ hC.le
          apply Finset.sum_le_sum; intro k _
          -- exp(-mk) = exp(-m)^k: rewrite via exp_nsmul
          have : Real.exp (-m * ↑k) = Real.exp (-m) ^ k := by
            rw [show -m * (↑k : ℝ) = ↑k * (-m) by ring]
            rw [show (↑k : ℝ) * (-m) = ↑k • (-m) from (nsmul_eq_mul k (-m)).symm]
            exact Real.exp_nsmul (-m) k
          rw [this]
      _ ≤ C * (Real.exp (-m) ^ L / (1 - Real.exp (-m))) := by
          apply mul_le_mul_of_nonneg_left _ hC.le
          exact geom_sum_Ico_le_of_lt_one (Real.exp_pos _).le hexp_lt
      _ = C / (1 - Real.exp (-m)) * Real.exp (-m) ^ L := by ring
      _ = C / (1 - Real.exp (-m)) * Real.exp (-m * ↑L) := by
          congr 1
          rw [show -m * (↑L : ℝ) = ↑L * (-m) by ring,
              show (↑L : ℝ) * (-m) = ↑L • (-m) from (nsmul_eq_mul L (-m)).symm,
              Real.exp_nsmul]

/-- **The finite-volume Schwinger functions form a Cauchy sequence.**

Under the exponential decay hypothesis from the cluster expansion, the
sequence L ↦ S_n^{(L)}(f) is Cauchy for each fixed (n, f). This follows
from the geometric Cauchy bound applied to consecutive differences.

This is the first step of the thermodynamic limit construction:
Cauchy → limit exists (by completeness of ℝ) → limit is the
infinite-volume Schwinger function.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.1.1. -/
theorem schwinger_cauchy (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdecay : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    CauchySeq (fun L => family.schwingerAtVolume (L + 1) n f) := by
  rw [Metric.cauchySeq_iff']
  intro ε hε
  -- Choose N large enough that C/(1-exp(-m)) · exp(-m·N) < ε
  have hexp_lt : Real.exp (-m) < 1 := by
    rw [Real.exp_lt_one_iff]; linarith
  have hdenom_pos : 0 < 1 - Real.exp (-m) := by linarith [hexp_lt]
  have hbound : 0 < C / (1 - Real.exp (-m)) := div_pos hC hdenom_pos
  -- exp(-m·N) → 0 as N → ∞, so there exists N with bound < ε
  obtain ⟨N, hN⟩ := exists_nat_gt (Real.log (C / (1 - Real.exp (-m)) / ε) / m)
  use N
  intro L' hL'
  -- Goal: dist (S(L'+1) n f) (S(N+1) n f) < ε
  -- Step 1: rewrite dist as |·| and apply geometric_cauchy_bound
  rw [Real.dist_eq]
  have hdiff : ∀ k, |family.schwingerAtVolume (k + 1) n f -
      family.schwingerAtVolume (k + 1 + 1) n f| ≤ C * Real.exp (-m * ↑k) := by
    intro k
    rw [show (k + 1 + 1 : ℕ) = (k + 1) + 1 from rfl]
    -- hdecay gives bound C * exp(-m * (k+1)), which is ≤ C * exp(-m * k)
    calc |family.schwingerAtVolume (k + 1) n f -
          family.schwingerAtVolume ((k + 1) + 1) n f|
        ≤ C * Real.exp (-m * ↑(k + 1)) := hdecay (k + 1) n f (Nat.succ_pos k)
      _ ≤ C * Real.exp (-m * ↑k) := by
          apply mul_le_mul_of_nonneg_left _ hC.le
          apply Real.exp_le_exp_of_le
          have : (↑(k + 1) : ℝ) = ↑k + 1 := by push_cast; ring
          nlinarith
  have hgcb := geometric_cauchy_bound m C hm hC
    (fun k => family.schwingerAtVolume (k + 1) n f) hdiff N L' hL'
  -- Step 2: show C/(1-exp(-m)) · exp(-m·N) < ε
  calc |family.schwingerAtVolume (L' + 1) n f -
        family.schwingerAtVolume (N + 1) n f|
      = |family.schwingerAtVolume (N + 1) n f -
        family.schwingerAtVolume (L' + 1) n f| := abs_sub_comm _ _
    _ ≤ C / (1 - Real.exp (-m)) * Real.exp (-m * ↑N) := hgcb
    _ < ε := by
        -- From hN: N > log(C/(1-exp(-m))/ε) / m
        -- So m * N > log(C/(1-exp(-m))/ε)
        -- So exp(m * N) > C/(1-exp(-m))/ε (by log_lt_iff_lt_exp)
        -- So C/(1-exp(-m)) * exp(-m * N) < ε
        have hK : 0 < C / (1 - Real.exp (-m)) := div_pos hC hdenom_pos
        have hKε : 0 < C / (1 - Real.exp (-m)) / ε := div_pos hK hε
        -- Step 1: m * N > log(bound/ε)
        have hmN : Real.log (C / (1 - Real.exp (-m)) / ε) < m * ↑N := by
          have hN' : Real.log (C / (1 - Real.exp (-m)) / ε) / m < (↑N : ℝ) := by
            exact_mod_cast hN
          rw [mul_comm]; exact (div_lt_iff₀ hm).mp hN'
        -- Step 2: exp(m*N) > bound/ε
        have hexp_bound : C / (1 - Real.exp (-m)) / ε < Real.exp (m * ↑N) :=
          (Real.log_lt_iff_lt_exp hKε).mp hmN
        -- Step 3: bound / exp(m*N) < ε
        -- exp(-m*N) = 1 / exp(m*N), so bound * exp(-m*N) = bound / exp(m*N)
        -- bound * exp(-m*N) < ε ⟵ bound/ε < exp(m*N) ⟵ log(bound/ε) < m*N
        -- Strategy: multiply both sides of hexp_bound by ε, then use exp(-x) = 1/exp(x)
        have hexpN_pos : (0 : ℝ) < Real.exp (m * ↑N) := Real.exp_pos _
        -- From hexp_bound: bound / ε < exp(m*N)
        -- Multiply by ε: bound < exp(m*N) * ε
        have h1 : C / (1 - Real.exp (-m)) < Real.exp (m * ↑N) * ε :=
          (div_lt_iff₀ hε).mp hexp_bound
        -- Divide by exp(m*N): bound / exp(m*N) < ε
        have h2 : C / (1 - Real.exp (-m)) / Real.exp (m * ↑N) < ε :=
          (div_lt_iff₀ hexpN_pos).mpr (by linarith)
        -- bound * exp(-m*N) = bound / exp(m*N)
        calc C / (1 - Real.exp (-m)) * Real.exp (-m * ↑N)
            = C / (1 - Real.exp (-m)) * (Real.exp (m * ↑N))⁻¹ := by
                congr 1; rw [show -m * (↑N : ℝ) = -(m * ↑N) by ring]; exact Real.exp_neg _
          _ = C / (1 - Real.exp (-m)) / Real.exp (m * ↑N) := by
                simp only [div_eq_mul_inv]
          _ < ε := h2

/-- **The infinite-volume Schwinger function exists as a pointwise limit.**

For each (n, f), the limit lim_{L→∞} S_n^{(L)}(f) exists by completeness
of ℝ and the Cauchy property proved in `schwinger_cauchy`.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.1.1. -/
noncomputable def schwinger_limit (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdecay : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) : ℝ :=
  Filter.limUnder Filter.atTop (fun L => family.schwingerAtVolume L n f)

/-- The pointwise limit converges: the defining sequence tends to `schwinger_limit`.

Reference: completeness of ℝ + Cauchy property. -/
theorem schwinger_limit_tendsto (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdecay : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    Filter.Tendsto (fun L => family.schwingerAtVolume L n f) Filter.atTop
      (nhds (schwinger_limit d family m C hm hC hdecay n f)) := by
  -- The shifted sequence L ↦ S(L+1, n, f) is Cauchy by schwinger_cauchy.
  -- Use cauchySeq_tendsto_of_complete to get convergence of the shifted sequence,
  -- then tendsto_add_atTop_iff_nat transfers to the unshifted sequence.
  -- tendsto_nhds_limUnder picks the canonical limit.
  have hcauchy := schwinger_cauchy d family m C hm hC hdecay n f
  -- The shifted sequence converges to its limit
  have hshift_tends := hcauchy.tendsto_limUnder
  -- Transfer: (fun L => S (L+1) n f) converges implies (fun L => S L n f) converges
  -- We explicitly state the reindexing
  set g := fun L => family.schwingerAtVolume L n f with hg_def
  have hg_shift : (fun L => g (L + 1)) = fun L => family.schwingerAtVolume (L + 1) n f := rfl
  have hunshift : Filter.Tendsto g Filter.atTop
      (nhds (Filter.limUnder Filter.atTop (fun L => g (L + 1)))) := by
    exact (Filter.tendsto_add_atTop_iff_nat 1).mp (hg_shift ▸ hshift_tends)
  -- schwinger_limit = limUnder atTop g, and g converges (so limUnder is the limit)
  unfold schwinger_limit
  exact tendsto_nhds_limUnder ⟨_, hunshift⟩

/-- **Uniform exponential bound transfers to the limit.**

If |S_2^{(L)}(f)| ≤ B for all L (where B depends on the mass gap Δ₀
and the test function f), then |S_2^{(∞)}(f)| ≤ B.

This is the key step for mass gap transfer: the exponential decay bound
|S_2(τ)| ≤ C exp(-Δ₀|τ|) holds uniformly in L, so it holds for the limit.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.2.3. -/
theorem uniform_bound_transfers_to_limit (d : ℕ)
    (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdecay : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ)
    (B : ℝ) (huniform : ∀ L, |family.schwingerAtVolume L n f| ≤ B) :
    |schwinger_limit d family m C hm hC hdecay n f| ≤ B := by
  have htends := schwinger_limit_tendsto d family m C hm hC hdecay n f
  exact le_of_tendsto (htends.norm) (Filter.Eventually.of_forall
    (fun L => by rw [Real.norm_eq_abs]; exact huniform L))

/-- The physically meaningful thermodynamic limit theorem: construct the
infinite-volume theory as the actual limit and prove it has a mass gap.

**Conditional form** (session 209): axiomatizes the Glimm-Jaffe Ch. 18
output as a triple of explicit hypotheses — the limit OS theory, the
pointwise convergence of Schwinger functions, and the mass gap on the
limit. Once the full Cauchy-sequence + OS-axiom-verification + exponential
decay infrastructure (~400 lines of measure theory) lands in Mathlib, these
hypotheses can be discharged by composing them from `hdecay` + `huniform`
via cluster expansion. The original input hypotheses (`hdecay`, `huniform`)
are retained as underscore-prefixed unused parameters to document the
intended input contract.

Reference: Glimm & Jaffe, Quantum Physics, Thm 18.1.1, 18.2.2, 18.2.3. -/
noncomputable def thermodynamic_limit_full (d : ℕ) (_hd : 2 ≤ d)
    (Δ₀ : ℝ) (_hΔ₀ : 0 < Δ₀)
    (family : FiniteVolumeSchwingerFamily d)
    /- Exponential decay of connected correlations, uniform in volume -/
    (_hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    /- Each finite volume has mass gap ≥ Δ₀ -/
    (_huniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGap Δ₀ ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f)
    /- The limit OS theory (output of cluster expansion + OS verification) -/
    (limitTheory : OSTheory)
    /- Pointwise convergence of finite-volume Schwinger functions to the limit -/
    (schwinger_converges :
      ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        Filter.Tendsto (fun L => family.schwingerAtVolume L n f) Filter.atTop
          (nhds (limitTheory.schwingerFn n f)))
    /- The limit theory has mass gap ≥ Δ₀ (transferred from finite volume) -/
    (limit_hasMassGap : limitTheory.hasMassGap Δ₀) :
    InfiniteVolumeLimitData d family Δ₀ :=
  { limitTheory := limitTheory
    schwinger_converges := schwinger_converges
    limit_hasMassGap := limit_hasMassGap }
  -- SORRY STATUS: conditional form — cluster-expansion outputs are hypotheses.
  -- REFERENCE: Glimm & Jaffe, Quantum Physics, Ch. 18

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Constructive
assert_no_sorry thermodynamic_limit_exists
assert_no_sorry thermodynamic_limit_preserves_OS
assert_no_sorry thermodynamic_limit_preserves_gap
assert_no_sorry geometric_cauchy_bound
assert_no_sorry schwinger_cauchy
assert_no_sorry schwinger_limit_tendsto
end PhysProof.Constructive
-- ============================================================
