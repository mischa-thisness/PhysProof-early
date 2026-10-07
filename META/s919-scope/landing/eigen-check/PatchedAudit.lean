/- @dashboard
id: neural_gap_detection
label: Neural Gap Detection Bridge
phase: 7
difficulty: hard
blocks:
blockedBy: neural_approx, neural_verification
desc: Unconditional construction of a ReLU MLP approximating the spectral gap on bounded Hermitian matrices — composes the multivariate UAT with Weyl's eigenvalue perturbation theorem (an axiom until s919, now proved in this file)
relevance: Closes `neural_extends_bf_gap_detection_unconditional` by composing (a) the session-250 multivariate UAT for ReLU MLPs on compact domains of ℝⁿ with (b) `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1), a Mathlib-debt axiom from s250 to s918 and since s919 a theorem proved in this file by Weyl's perturbation inequality (inertia argument). The target function is the symmetrization `v ↦ spectralGapMatrix ((unflatten v + unflatten v ᵀ) / 2)`, continuous on the compact cube `[-R, R]^(n*n)` and equal to `spectralGapMatrix H` on the Hermitian submanifold.
ref: Weyl (1912); Bhatia, Matrix Analysis, Thm VI.2.1; Cybenko (1989)
url: https://en.wikipedia.org/wiki/Weyl%27s_inequality
links:
  - Cybenko 1989: Approximation by superpositions of a sigmoidal function | https://doi.org/10.1007/BF02551274 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-21
---
# Neural Gap Detection Bridge

This file provides the unconditional proof of
`neural_extends_bf_gap_detection_unconditional`: for any `n ≥ 2`,
`ε > 0`, `R > 0`, there is a ReLU MLP that approximates the spectral
gap function to within `ε` on the compact set of Hermitian matrices
with entries bounded by `R`.

## Structure of the proof

1. **Symmetrization**: define
   `symmetrizeEntries : (Fin n → Fin n → ℝ) → Matrix (Fin n) (Fin n) ℝ`
   by `(M i j) ↦ (M i j + M j i) / 2`.
   This is continuous and always produces a Hermitian (symmetric) matrix.

2. **Target function**: `f : (Fin (n*n) → ℝ) → Fin 1 → ℝ`,
   `f v 0 := spectralGapMatrix (symmetrizeEntries (unflatten v)) <proof it's Hermitian>`.
   By Weyl's perturbation theorem (`hermitian_eigenvalues₀_continuous`,
   proved in this file; an axiom until session 919), `spectralGapMatrix` is
   continuous on the Hermitian subtype; pulled back through continuous
   symmetrization, it is continuous in `v`.

3. **Compact domain**: `K := Set.pi Set.univ (fun _ => Set.Icc (-R) R)`,
   the closed cube `[-R, R]^(n*n)`. Compact by Tychonoff.

4. **UAT application**: invoke
   `universal_approximation_certified_unconditional` on `f`, `K`, `ε`
   to obtain a `CertifiedNeuralApprox`.

5. **Hermitian agreement**: for a Hermitian `H` with `|H i j| ≤ R`,
   `flattenMatrix H ∈ K` and `symmetrizeEntries (unflatten (flatten H)) = H`
   because `H j i = H i j` for real Hermitian matrices. So
   `f (flattenMatrix H) 0 = spectralGapMatrix H hH`, and the UAT
   error bound translates directly.
-/

/- NARRATIVE
This module proves, unconditionally, that a ReLU neural network can approximate the spectral gap of any bounded Hermitian matrix to within ε — the capstone neural_extends_bf_gap_detection_unconditional — turning a hand-built Brainfuck gap detector into a learned, certified one and bridging "It from Bit" computation to spectral physics. The strategy extends the spectral gap from the Hermitian submanifold to all of ℝ^(n×n) by entry-wise symmetrization (symmetrizeMatrix, shown Hermitian, identity-on-Hermitian, and continuous), applies the multivariate Universal Approximation Theorem (Cybenko 1989) on the compact cube boundedCube via universal_approximation_certified_unconditional, then transfers the error bound back through gapExtended_of_isHermitian. Continuity of the gap rests on eigenvalue continuity (Weyl 1912 / Bhatia Thm VI.2.1). Crucially, sessions 344–347 retired SLICES of the supporting axiom by genuine proof: hermitian_smallest_eigenvalue_continuous and hermitian_largest_eigenvalue_continuous via Courant–Fischer Rayleigh iInf/iSup, hermitian_eigenvalues₀_continuous_n3_middle via trace decomposition, and hermitian_eigenvalues₀_continuous_n4_k1/k2 via Newton–Girard/Vieta plus the quadratic formula, yielding spectralGapMatrix_continuous_for_n_le_4. Formalization status: the file is sorry-free — zero real sorry proof-terms (every "sorry" token sits in a docstring or an assert_no_sorry regression guard). It carries no local axiom: hermitian_eigenvalues₀_continuous, the file's Mathlib-debt axiom from session 250, was proved in session 919 for every n by Weyl's perturbation inequality (an inertia, dimension-count argument over ℝ), so the n ≥ 5 branch of spectralGapMatrix_continuous_unconditional is pure-kernel too; the n ≤ 4 slice proofs remain as the elementary route.
-/

/- PLAIN
Imagine a machine that, shown the blueprint of any balanced see-saw, reads off the **gap between its two lowest resting positions** — and you want to prove a flexible, trainable gadget (a neural network) can learn to report that gap to any accuracy you demand. This file proves exactly that, leaning on the everyday fact that **nudging the see-saw a little only nudges its resting positions a little** (eigenvalues move smoothly when the matrix moves), so a smooth-enough target can always be matched by the network.
confidence: 72
breaks: A see-saw's 'resting positions' are not literally a matrix's eigenvalues; the mechanical-equilibrium picture is a loose stand-in for the Rayleigh-quotient spectrum, and the epsilon-tolerance and Weyl continuity are only suggested, not quantified.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="8" cy="30" r="2.6" stroke="var(--text2)"/>
  <circle cx="8" cy="50" r="2.6" stroke="var(--text2)"/>
  <line x1="10.3" y1="31" x2="19" y2="39" stroke="var(--text2)"/>
  <line x1="10.3" y1="49" x2="19" y2="41" stroke="var(--text2)"/>
  <circle cx="22" cy="40" r="3.2" stroke="var(--amber)"/>
  <line x1="25" y1="40" x2="41" y2="40" stroke="var(--text2)"/>
  <line x1="44" y1="14" x2="44" y2="66" stroke="var(--text2)"/>
  <line x1="44" y1="20" x2="53" y2="20" stroke="var(--text2)"/>
  <line x1="44" y1="32" x2="53" y2="32" stroke="var(--text2)"/>
  <line x1="44" y1="47" x2="58" y2="47" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="44" y1="60" x2="58" y2="60" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="64" y1="47" x2="64" y2="60" stroke="var(--green)"/>
  <polyline points="61,50 64,47 67,50" stroke="var(--green)"/>
  <polyline points="61,57 64,60 67,57" stroke="var(--green)"/>
  <line x1="44" y1="62.6" x2="55" y2="62.6" stroke="var(--amber)" stroke-dasharray="2 2"/>
</svg>
-/

/- REFERENCES
PAPER: Weyl 1912
  doi: 10.1007/BF01456804
  "Original proof of Weyl's inequality for Hermitian matrix eigenvalues."

PAPER: Bhatia 1997
  doi: 10.1007/978-1-4612-0653-8
  "Matrix Analysis. Theorem VI.2.1: |λᵢ(A) - λᵢ(B)| ≤ ‖A - B‖ for Hermitian A, B."

PAPER: Cybenko 1989
  url: https://doi.org/10.1007/BF02551274
  doi: 10.1007/bf02551274
  "Universal Approximation by Superpositions of a Sigmoidal Function."
-/

import PhysProof.Foundations.ComputableAnalysis.NeuralApproximation
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option relaxedAutoImplicit false
set_option linter.mathlibStandardSet true
set_option maxSynthPendingDepth 3
set_option maxHeartbeats 500000
set_option pp.unicode.fun true

set_option autoImplicit false

namespace PhysProof

/-! ## Weyl's eigenvalue continuity (an axiom until session 919)

The eigenvalues of a Hermitian matrix depend continuously on the matrix
entries. Formally: for each `k`, the map
`{H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian} → ℝ,
  p ↦ p.2.eigenvalues₀ k`
is continuous.

From session 250 to session 918 `hermitian_eigenvalues₀_continuous` was a
Mathlib-debt axiom. Sessions 344–346 proved slices of it below (the endpoints
`k = ⟨0⟩` and `k = ⟨n - 1⟩` through Rayleigh `iSup`/`iInf`, the middle indices
for `n = 3, 4` through trace and Newton–Girard identities), but no route for
general `n` was in hand. Session 919 proves it for every `n` and `k`, under the
same name and with the same statement, through **Weyl's perturbation
inequality** (Weyl 1912; Bhatia Thm VI.2.1)

  `|λₖ(B) − λₖ(A)| ≤ ‖toEuclideanCLM (B − A)‖`   (`WeylPerturbation.weyl`),

proved by the inertia (dimension-count) argument over `ℝ`:

* the span of the eigenvectors of `A` with eigenvalue `< t` has dimension
  `#{i | λᵢ(A) < t}`, and on it `⟪x, A x⟫ < t ‖x‖²`
  (`exists_isNeg_finrank_eq_count`);
* every such `t`-negative subspace has dimension at most `#{i | λᵢ(A) < t}`,
  because it meets the span of the eigenvectors with eigenvalue `≥ t` only in
  `0` (`finrank_le_count_of_isNeg`);
* if `⟪x, B x⟫ ≤ ⟪x, A x⟫ + δ ‖x‖²` for all `x`, a `t`-negative subspace for `A`
  is `(t + δ)`-negative for `B`, so `#{λᵢ(A) < t} ≤ #{λᵢ(B) < t + δ}`
  (`count_le_count`); transported to the antitone indexing of `eigenvalues₀`
  (`count_eq_count₀`, `antitone_lt_iff`) this is `eigenvalues₀_le`, and the two
  directions together are `weyl`.

The right side of `weyl` is continuous in `B` and vanishes at `B = A`, which
gives continuity on the Hermitian subtype with its subspace topology. The count
form never compares two eigenvalues, so the route needs neither continuity of
sorted polynomial roots nor stability of `Tuple.sort` nor an intermediate-`k`
Courant–Fischer formula.

The inertia lemmas are the real-scalar counterparts of those in
`PhysProof/Analysis/Hermitian/CauchyInterlacing.lean`. That file states them
over `ℂ`, for `Matrix (Fin m) (Fin m) ℂ`. Applying it to a real symmetric
matrix would need a complexification bridge (the eigenvalues of `A.map ofReal`
against those of `A`) that neither Mathlib nor this project has, so the
real-scalar versions are proved here.

Session 333's observation about Mathlib's Hermitian CFC still stands
(`continuous_cfcHomSuperset_left` and `continuousOn_cfc` give continuity of
`A ↦ cfc f A` for a fixed continuous `f`, not of `A ↦ λₖ(A)`). The route above
does not use the CFC.

**Consumers.** `spectralGapMatrix_continuous` (in
`Targets/NeuralVerification.lean`) takes eigenvalue continuity as a hypothesis.
`continuous_gapExtendedScalar`, `continuous_gapExtended` and the `n ≥ 5` branch
of `spectralGapMatrix_continuous_unconditional` discharge it with this theorem.
The gap continuity then feeds the multivariate UAT on the compact cube
`[-R, R]^(n*n)` in `neural_extends_bf_gap_detection_unconditional`. -/

namespace WeylPerturbation

open Matrix Finset

variable {n : ℕ}

/-- The quadratic form `⟪x, A x⟫` of a real square matrix on Euclidean space. -/
noncomputable def qf (A : Matrix (Fin n) (Fin n) ℝ) (x : EuclideanSpace ℝ (Fin n)) : ℝ :=
  inner ℝ x (Matrix.toEuclideanLin A x)

/-- `toEuclideanLin A` maps each eigenvector to its eigenvalue multiple. -/
theorem toEuclideanLin_eigenvectorBasis {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (i : Fin n) :
    Matrix.toEuclideanLin A (hA.eigenvectorBasis i)
      = hA.eigenvalues i • hA.eigenvectorBasis i := by
  rw [Matrix.toLpLin_apply, hA.mulVec_eigenvectorBasis i]
  apply WithLp.ofLp_injective
  ext j
  simp

/-- The `i`-th eigen-coordinate of `A x` is `λᵢ` times the `i`-th eigen-coordinate
    of `x`. -/
theorem inner_eigenvectorBasis_toEuclideanLin {A : Matrix (Fin n) (Fin n) ℝ}
    (hA : A.IsHermitian) (x : EuclideanSpace ℝ (Fin n)) (i : Fin n) :
    inner ℝ (hA.eigenvectorBasis i) (Matrix.toEuclideanLin A x)
      = hA.eigenvalues i * inner ℝ (hA.eigenvectorBasis i) x := by
  have hsym : (Matrix.toEuclideanLin A).IsSymmetric :=
    Matrix.isSymmetric_toEuclideanLin_iff.mpr hA
  rw [← hsym (hA.eigenvectorBasis i) x, toEuclideanLin_eigenvectorBasis hA i,
    real_inner_smul_left]

/-- The quadratic form in eigen-coordinates: `⟪x, A x⟫ = ∑ᵢ λᵢ ⟪eᵢ, x⟫²`. -/
theorem qf_eq_sum {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (x : EuclideanSpace ℝ (Fin n)) :
    qf A x = ∑ i, hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  unfold qf
  have h := hA.eigenvectorBasis.sum_inner_mul_inner x (Matrix.toEuclideanLin A x)
  have h' : ∀ i, inner ℝ x (hA.eigenvectorBasis i)
      * inner ℝ (hA.eigenvectorBasis i) (Matrix.toEuclideanLin A x)
      = hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
    intro i
    rw [inner_eigenvectorBasis_toEuclideanLin hA x i,
      real_inner_comm (hA.eigenvectorBasis i) x]
    ring
  rw [← Finset.sum_congr rfl (fun i _ => h' i)]
  exact h.symm

/-- Parseval in eigen-coordinates: `‖x‖² = ∑ᵢ ⟪eᵢ, x⟫²`. -/
theorem norm_sq_eq_sum {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (x : EuclideanSpace ℝ (Fin n)) :
    ‖x‖ ^ 2 = ∑ i, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  have h := hA.eigenvectorBasis.sum_sq_norm_inner_right x
  simp only [Real.norm_eq_abs, sq_abs] at h
  exact h.symm

/-- The span of the eigenvectors indexed by `s`. -/
noncomputable def espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (s : Finset (Fin n)) : Submodule ℝ (EuclideanSpace ℝ (Fin n)) :=
  Submodule.span ℝ
    ((fun i => (hA.eigenvectorBasis i : EuclideanSpace ℝ (Fin n))) '' (s : Set (Fin n)))

/-- The span of `#s` orthonormal eigenvectors has dimension `#s`. -/
theorem finrank_espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (s : Finset (Fin n)) :
    Module.finrank ℝ (espan hA s) = s.card := by
  have hli : LinearIndependent ℝ
      (fun i : ((s : Set (Fin n))) =>
        (hA.eigenvectorBasis (i : Fin n) : EuclideanSpace ℝ (Fin n))) :=
    (hA.eigenvectorBasis.orthonormal.comp (Subtype.val) Subtype.val_injective).linearIndependent
  have hr : ((fun i => (hA.eigenvectorBasis i : EuclideanSpace ℝ (Fin n))) '' (s : Set (Fin n)))
      = Set.range (fun i : ((s : Set (Fin n))) =>
        (hA.eigenvectorBasis (i : Fin n) : EuclideanSpace ℝ (Fin n))) :=
    Set.image_eq_range _ _
  unfold espan
  rw [hr, finrank_span_eq_card hli]
  simp

/-- A vector in the span of the eigenvectors indexed by `s` has zero coordinate
    along every eigenvector outside `s`. -/
theorem inner_eq_zero_of_mem_espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    {s : Finset (Fin n)} {j : Fin n} (hj : j ∉ s) {x : EuclideanSpace ℝ (Fin n)}
    (hx : x ∈ espan hA s) :
    inner ℝ (hA.eigenvectorBasis j) x = 0 := by
  have hle : espan hA s
      ≤ LinearMap.ker ((innerSL ℝ (hA.eigenvectorBasis j)) : _ →L[ℝ] ℝ).toLinearMap := by
    unfold espan
    rw [Submodule.span_le]
    rintro y ⟨i, hi, rfl⟩
    have hne : j ≠ i := by rintro rfl; exact hj (by simpa using hi)
    simpa using hA.eigenvectorBasis.inner_eq_zero hne
  simpa using hle hx

/-- `qf_eq_sum`, restricted to the eigen-span of `s`. -/
theorem qf_eq_sum_on {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    {s : Finset (Fin n)} {x : EuclideanSpace ℝ (Fin n)} (hx : x ∈ espan hA s) :
    qf A x = ∑ i ∈ s, hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  rw [qf_eq_sum hA x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_espan hA hj hx]
  simp

/-- `norm_sq_eq_sum`, restricted to the eigen-span of `s`. -/
theorem norm_sq_eq_sum_on {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    {s : Finset (Fin n)} {x : EuclideanSpace ℝ (Fin n)} (hx : x ∈ espan hA s) :
    ‖x‖ ^ 2 = ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  rw [norm_sq_eq_sum hA x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_espan hA hj hx]
  simp

/-- `W` is `t`-negative for `A`: `⟪x, A x⟫ < t ‖x‖²` on `W \ {0}`. -/
def IsNeg (A : Matrix (Fin n) (Fin n) ℝ) (t : ℝ)
    (W : Submodule ℝ (EuclideanSpace ℝ (Fin n))) : Prop :=
  ∀ x ∈ W, x ≠ 0 → qf A x < t * ‖x‖ ^ 2

/-- Inertia, upper bound: a `t`-negative subspace has dimension at most the
    number of eigenvalues below `t`. -/
theorem finrank_le_count_of_isNeg {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (t : ℝ) (W : Submodule ℝ (EuclideanSpace ℝ (Fin n))) (hW : IsNeg A t W) :
    Module.finrank ℝ W ≤ (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card := by
  set sc : Finset (Fin n) := Finset.univ.filter (fun i => ¬ hA.eigenvalues i < t) with hsc
  set P := espan hA sc with hP
  have hinf : W ⊓ P = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro x hx
    obtain ⟨hxW, hxP⟩ := Submodule.mem_inf.mp hx
    by_contra hx0
    have h1 : qf A x < t * ‖x‖ ^ 2 := hW x hxW hx0
    have h2 := qf_eq_sum_on hA hxP
    have h3 := norm_sq_eq_sum_on hA hxP
    have h4 : t * ‖x‖ ^ 2 ≤ qf A x := by
      rw [h2, h3, Finset.mul_sum]
      refine Finset.sum_le_sum fun i hi => ?_
      exact mul_le_mul_of_nonneg_right (not_lt.mp (Finset.mem_filter.mp hi).2) (by positivity)
    exact absurd h1 (not_lt.mpr h4)
  have hdim := Submodule.finrank_sup_add_finrank_inf_eq W P
  have hPcard : Module.finrank ℝ P = sc.card := finrank_espan hA sc
  rw [hinf, finrank_bot, hPcard, Nat.add_zero] at hdim
  have hle : Module.finrank ℝ (W ⊔ P : Submodule ℝ (EuclideanSpace ℝ (Fin n))) ≤ n := by
    have h := Submodule.finrank_le (W ⊔ P)
    simpa using h
  have hcard : (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card + sc.card = n := by
    have h := Finset.card_filter_add_card_filter_not
      (s := (Finset.univ : Finset (Fin n))) (fun i => hA.eigenvalues i < t)
    simpa [hsc] using h
  omega

/-- Inertia, attainment: the eigen-span of the eigenvalues below `t` is
    `t`-negative and has exactly that dimension. -/
theorem exists_isNeg_finrank_eq_count {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (t : ℝ) :
    ∃ W : Submodule ℝ (EuclideanSpace ℝ (Fin n)),
      Module.finrank ℝ W = (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card
        ∧ IsNeg A t W := by
  set s : Finset (Fin n) := Finset.univ.filter (fun i => hA.eigenvalues i < t) with hs
  refine ⟨espan hA s, finrank_espan hA s, ?_⟩
  intro x hx hx0
  have h2 := qf_eq_sum_on hA hx
  have h3 := norm_sq_eq_sum_on hA hx
  have hxpos : (0 : ℝ) < ‖x‖ ^ 2 := pow_pos (norm_pos_iff.mpr hx0) 2
  have hsumpos : (0 : ℝ) < ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := h3 ▸ hxpos
  obtain ⟨i₀, hi₀, hc₀⟩ :
      ∃ i ∈ s, (0 : ℝ) < (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
    by_contra hcon
    have hz : ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 = 0 :=
      Finset.sum_eq_zero fun i hi => by
        by_contra hne
        exact hcon ⟨i, hi, lt_of_le_of_ne (by positivity) (Ne.symm hne)⟩
    exact absurd hz (ne_of_gt hsumpos)
  rw [h2, h3, Finset.mul_sum]
  refine Finset.sum_lt_sum (fun i hi => ?_) ⟨i₀, hi₀, ?_⟩
  · exact mul_le_mul_of_nonneg_right (le_of_lt (Finset.mem_filter.mp hi).2) (by positivity)
  · exact mul_lt_mul_of_pos_right (Finset.mem_filter.mp hi₀).2 hc₀

/-- Weyl, count form: if `⟪x, B x⟫ ≤ ⟪x, A x⟫ + δ ‖x‖²` for all `x`, then
    `#{λᵢ(A) < t} ≤ #{λᵢ(B) < t + δ}`. -/
theorem count_le_count {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (hB : B.IsHermitian) (δ t : ℝ) (h : ∀ x, qf B x ≤ qf A x + δ * ‖x‖ ^ 2) :
    (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => hB.eigenvalues i < t + δ)).card := by
  obtain ⟨W, hWdim, hWneg⟩ := exists_isNeg_finrank_eq_count hA t
  rw [← hWdim]
  apply finrank_le_count_of_isNeg hB (t + δ) W
  intro x hx hx0
  have h1 := hWneg x hx hx0
  have h2 := h x
  rw [add_mul]
  linarith

/-- Transport the count from `eigenvalues` (indexed by `Fin n`) to `eigenvalues₀`. -/
theorem count_eq_count₀ {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i : Fin n => hA.eigenvalues i < t)).card
      = (Finset.univ.filter
          (fun j : Fin (Fintype.card (Fin n)) => hA.eigenvalues₀ j < t)).card := by
  refine Finset.card_equiv (Fintype.equivOfCardEq (Fintype.card_fin _)).symm ?_
  intro i
  simp [Matrix.IsHermitian.eigenvalues]

/-- For an antitone sequence, `α k < t` iff at least `m - k` terms are below `t`. -/
theorem antitone_lt_iff {m : ℕ} (α : Fin m → ℝ) (hα : Antitone α) (k : Fin m) (t : ℝ) :
    α k < t ↔ m - k ≤ (Finset.univ.filter (fun i => α i < t)).card := by
  constructor
  · intro hk
    have hsub : Finset.Ici k ⊆ Finset.univ.filter (fun i => α i < t) := by
      intro i hi
      simp only [Finset.mem_Ici] at hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and]
      exact lt_of_le_of_lt (hα hi) hk
    have := Finset.card_le_card hsub
    simpa using this
  · intro hc
    by_contra hk
    push Not at hk
    have hsub : Finset.univ.filter (fun i => α i < t) ⊆ Finset.Ioi k := by
      intro i hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi
      simp only [Finset.mem_Ioi]
      by_contra hik
      push Not at hik
      have := hα hik
      linarith
    have h1 := Finset.card_le_card hsub
    simp only [Fin.card_Ioi] at h1
    have hkm : (k : ℕ) < m := k.2
    omega

/-- One-sided Weyl for the sorted eigenvalues: under
    `⟪x, B x⟫ ≤ ⟪x, A x⟫ + δ ‖x‖²`, `λₖ(B) ≤ λₖ(A) + δ`. -/
theorem eigenvalues₀_le {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (hB : B.IsHermitian) (δ : ℝ) (h : ∀ x, qf B x ≤ qf A x + δ * ‖x‖ ^ 2)
    (k : Fin (Fintype.card (Fin n))) :
    hB.eigenvalues₀ k ≤ hA.eigenvalues₀ k + δ := by
  by_contra hlt
  push Not at hlt
  set t := hB.eigenvalues₀ k - δ with ht
  have hAk : hA.eigenvalues₀ k < t := by rw [ht]; linarith
  have h1 := (antitone_lt_iff _ hA.eigenvalues₀_antitone k t).mp hAk
  have h2 := count_le_count hA hB δ t h
  rw [count_eq_count₀ hA, count_eq_count₀ hB] at h2
  have h3 : Fintype.card (Fin n) - (k : ℕ) ≤ (Finset.univ.filter
      (fun j : Fin (Fintype.card (Fin n)) => hB.eigenvalues₀ j < t + δ)).card := le_trans h1 h2
  have h4 := (antitone_lt_iff _ hB.eigenvalues₀_antitone k (t + δ)).mpr h3
  rw [ht] at h4
  linarith

/-- The perturbation size bounds the change of the quadratic form:
    `⟪x, B x⟫ ≤ ⟪x, A x⟫ + ‖toEuclideanCLM (B - A)‖ ‖x‖²`. -/
theorem qf_sub_le (A B : Matrix (Fin n) (Fin n) ℝ) (x : EuclideanSpace ℝ (Fin n)) :
    qf B x ≤ qf A x + ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ * ‖x‖ ^ 2 := by
  have hdiff : qf B x - qf A x
      = inner ℝ x (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x) := by
    unfold qf
    rw [map_sub, ContinuousLinearMap.sub_apply, inner_sub_right]
    rfl
  have h1 : inner ℝ x (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x)
      ≤ ‖x‖ * ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x‖ :=
    real_inner_le_norm _ _
  have h2 := (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)).le_opNorm x
  have h3 : ‖x‖ * ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x‖
      ≤ ‖x‖ * (‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ * ‖x‖) :=
    mul_le_mul_of_nonneg_left h2 (norm_nonneg x)
  nlinarith [hdiff, h1, h3]

/-- **Weyl's perturbation inequality** for the sorted eigenvalues of real
    symmetric matrices: `|λₖ(B) - λₖ(A)| ≤ ‖toEuclideanCLM (B - A)‖`
    (Weyl 1912; Bhatia Thm VI.2.1). -/
theorem weyl {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (hB : B.IsHermitian)
    (k : Fin (Fintype.card (Fin n))) :
    |hB.eigenvalues₀ k - hA.eigenvalues₀ k|
      ≤ ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ := by
  have hBA := eigenvalues₀_le hA hB _ (qf_sub_le A B) k
  have hAB := eigenvalues₀_le hB hA _ (qf_sub_le B A) k
  have hsym : ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (A - B)‖
      = ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ := by
    rw [← neg_sub B A, map_neg, norm_neg]
  rw [hsym] at hAB
  rw [abs_le]
  constructor <;> linarith

/-- The matrix-to-operator map is continuous (it is linear on a
    finite-dimensional space). -/
theorem continuous_toEuclideanCLM :
    Continuous (fun M : Matrix (Fin n) (Fin n) ℝ =>
      Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) M) := by
  let L : Matrix (Fin n) (Fin n) ℝ →ₗ[ℝ]
      (EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n)) :=
    { toFun := fun M => Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) M
      map_add' := fun M N => map_add _ M N
      map_smul' := fun c M => map_smul _ c M }
  exact L.continuous_of_finiteDimensional

end WeylPerturbation

/-- **Weyl's eigenvalue continuity**: each sorted eigenvalue
    `p ↦ p.2.eigenvalues₀ k` is continuous on the Hermitian subtype.

    An axiom (Mathlib debt) from session 250 until session 919, now a theorem
    with the same name and statement. Proof: `WeylPerturbation.weyl` bounds
    `|λₖ(q) - λₖ(p)|` by `‖toEuclideanCLM (q - p)‖`, which is continuous in `q`
    (`WeylPerturbation.continuous_toEuclideanCLM`) and vanishes at `q = p`. -/
theorem hermitian_eigenvalues₀_continuous (n : ℕ)
    (k : Fin (Fintype.card (Fin n))) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ k) := by
  rw [Metric.continuous_iff']
  intro p ε hε
  have hg : Continuous (fun q : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } =>
      ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (q.1 - p.1)‖) :=
    (WeylPerturbation.continuous_toEuclideanCLM.comp
      (continuous_subtype_val.sub continuous_const)).norm
  have hev : ∀ᶠ q in nhds p,
      ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (q.1 - p.1)‖ < ε := by
    have ht := hg.tendsto p
    have h0 : ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (p.1 - p.1)‖ = 0 := by
      rw [sub_self, map_zero, norm_zero]
    rw [h0] at ht
    exact ht.eventually (gt_mem_nhds hε)
  filter_upwards [hev] with q hq
  rw [Real.dist_eq]
  exact lt_of_le_of_lt (WeylPerturbation.weyl p.2 q.2 k) hq

/-! ## Bridge lemma: Rayleigh-quotient infimum on sphere = on nonzero vectors

This is a thin specialization of Mathlib's
`ContinuousLinearMap.iInf_rayleigh_eq_iInf_rayleigh_sphere`
(`Mathlib/Analysis/InnerProductSpace/Rayleigh.lean:105`) at radius `r = 1`,
combined with `Eq.symm` to flip the direction.

It is used to bridge between two parameterizations of the smallest
eigenvalue of a continuous self-adjoint operator on `EuclideanSpace ℝ`:
the unit-sphere parameterization (the "min on sphere" form) and the
nonzero-vector parameterization (the "homogeneity-quotient" form).
Future Lemmas A and B in the eigenvalue continuity ladder will consume
it on either side of the equality. -/
lemma iInf_sphere_eq_iInf_nonzero_rayleigh
    {n : ℕ} (T : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n)) :
    ⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), T.rayleighQuotient x.val =
      ⨅ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 }, T.rayleighQuotient x.val :=
  (ContinuousLinearMap.iInf_rayleigh_eq_iInf_rayleigh_sphere T (one_pos)).symm

/-! ## Berge-style continuity for parametric infimum on the unit sphere

A jointly continuous family `f : α → EuclideanSpace ℝ (Fin n) → ℝ` yields a
continuous parametric infimum `a ↦ ⨅ x ∈ sphere 0 1, f a x`. The unit sphere
in finite-dimensional Euclidean space is compact (proper-space sphere), and
the extreme-value theorem promotes joint continuity into continuity of the
parametric infimum (Mathlib's `IsCompact.continuous_sInf`). The empty case
(`n = 0`, sphere is empty) is handled uniformly: the infimum is the constant
`sInf ∅`, which is trivially continuous, so the `0 < n` hypothesis is
preserved as documentation but not consumed by the proof.
-/

/-- Berge-style continuity: if `f` is jointly continuous on
    `α × EuclideanSpace ℝ (Fin n)`, then the parametric infimum over the
    closed unit sphere is continuous in the parameter.

    Proof sketch: convert `⨅ x : sphere, f a x.val` into
    `sInf (f a '' sphere)` via `Set.image_eq_range`, then invoke
    `IsCompact.continuous_sInf` (Mathlib's parametric extreme-value
    theorem) using compactness of the sphere in finite-dimensional
    real Euclidean space (`isCompact_sphere`). -/
lemma continuous_iInf_sphere_of_jointly_continuous
    {α : Type*} [TopologicalSpace α] {n : ℕ}
    (f : α → EuclideanSpace ℝ (Fin n) → ℝ)
    (hf : Continuous (Function.uncurry f)) (_hn : 0 < n) :
    Continuous (fun a => ⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
      f a x.val) := by
  -- Step 1. The unit sphere is compact (finite-dim ⇒ proper space).
  have hSphCompact : IsCompact (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1) :=
    isCompact_sphere _ _
  -- Step 2. Rewrite `⨅ x : sphere, f a x.val` as `sInf (f a '' sphere)`.
  have h_eq :
      (fun a => ⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f a x.val)
        = (fun a => sInf (f a '' (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1))) := by
    funext a
    rw [Set.image_eq_range]
    rfl
  rw [h_eq]
  -- Step 3. Apply `IsCompact.continuous_sInf` with joint continuity of `f`.
  exact IsCompact.continuous_sInf hSphCompact hf

/-! ## Smallest eigenvalue as iInf of Rayleigh quotient

A reusable Mathlib-shape lemma: for a Hermitian real matrix `A` of size
`n ≥ 1`, the smallest eigenvalue (i.e. `eigenvalues₀ ⟨n-1, _⟩`, since
`eigenvalues₀` is antitone) equals the infimum of the Rayleigh quotient
of the associated continuous linear map over nonzero vectors.

This is the variational/Courant–Fischer characterization of the smallest
eigenvalue, restricted to the lowest index. The proof composes:
* `LinearMap.IsSymmetric.hasEigenvalue_iInf_of_finiteDimensional`
  (Mathlib `Analysis/InnerProductSpace/Rayleigh.lean`):
  the iInf of the Rayleigh quotient is an eigenvalue of `T`.
* `LinearMap.IsSymmetric.exists_eigenvalues_eq` (Mathlib
  `Analysis/InnerProductSpace/Spectrum.lean:281`):
  every eigenvalue equals `eigenvalues hT hn j` for some index `j`.
* `Matrix.IsHermitian.eigenvalues₀_antitone` (Mathlib
  `Analysis/Matrix/Spectrum.lean:61`):
  `eigenvalues₀` is antitone, so `eigenvalues₀ ⟨n-1, _⟩` is the minimum.
* `LinearMap.IsSymmetric.apply_eigenvectorBasis` for the reverse bound
  via the eigenvector at index `⟨n-1, _⟩`.

Note: `Matrix.toEuclideanLin A` returns a `LinearMap`; we promote it to a
`ContinuousLinearMap` via `LinearMap.toContinuousLinearMap` (available on
finite-dimensional spaces, `Mathlib/Topology/Algebra/Module/FiniteDimension.lean:297`),
then apply `ContinuousLinearMap.rayleighQuotient`. -/

/-- The smallest eigenvalue of a real Hermitian matrix equals the iInf of
    its Rayleigh quotient over nonzero vectors of `EuclideanSpace ℝ (Fin n)`.

    Reference: Reed–Simon I §VIII.4 / Bhatia *Matrix Analysis* Thm III.1.2
    (Courant–Fischer min-max). -/
lemma hermitian_eigenvalues₀_last_eq_iInf_rayleigh
    {n : ℕ} (hn : 1 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.IsHermitian) :
    hA.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩ =
      ⨅ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
        (LinearMap.toContinuousLinearMap
          (Matrix.toEuclideanLin A)).rayleighQuotient x.val := by
  -- Nontriviality of the underlying Euclidean space.
  haveI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  haveI : Nontrivial (EuclideanSpace ℝ (Fin n)) :=
    inferInstanceAs (Nontrivial (WithLp 2 (Fin n → ℝ)))
  -- Setup: T is the Hermitian operator, hT its symmetry, hfr the finrank fact.
  set T : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] EuclideanSpace ℝ (Fin n) :=
    Matrix.toEuclideanLin A with hT_def
  have hT : T.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr hA
  have hfr : Module.finrank ℝ (EuclideanSpace ℝ (Fin n)) =
      Fintype.card (Fin n) := finrank_euclideanSpace
  -- The continuous version Tcl.
  set Tcl : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n) :=
    LinearMap.toContinuousLinearMap T with hTcl_def
  -- The iInf value we're trying to compute.
  set μ : ℝ := ⨅ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
    Tcl.rayleighQuotient x.val with hμ_def
  -- Tcl's rayleighQuotient x equals the form used in Mathlib's eigenvalue theorem
  -- (rayleighQuotient by definition = reApplyInnerSelf / ‖·‖² = re ⟪T x, x⟫ / ‖x‖²).
  have hRay : ∀ x : EuclideanSpace ℝ (Fin n),
      Tcl.rayleighQuotient x =
        (RCLike.re (inner ℝ (T x) x : ℝ) : ℝ) / ‖x‖ ^ 2 := by
    intro x
    rfl
  -- Bridge: μ equals the iInf form used in Mathlib's eigenvalue theorem.
  have hμ_eq :
      μ = ⨅ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
            (RCLike.re (inner ℝ (T x.val) x.val : ℝ) : ℝ) / ‖x.val‖ ^ 2 := by
    simp only [hμ_def, hRay]
  -- Key fact: μ IS an eigenvalue of T (Mathlib's iInf eigenvalue theorem).
  have hEig_μ : Module.End.HasEigenvalue T μ := by
    rw [hμ_eq]
    exact hT.hasEigenvalue_iInf_of_finiteDimensional
  -- So there's an index j with `hT.eigenvalues hfr j = μ`.
  obtain ⟨j, hj⟩ := hT.exists_eigenvalues_eq hfr hEig_μ
  -- And `hA.eigenvalues₀ = hT.eigenvalues hfr` by definition.
  have h_eigvals_eq : hA.eigenvalues₀ = hT.eigenvalues hfr := rfl
  -- Boundedness-below of the rayleighQuotient (needed for ciInf_le_of_le).
  have hBdd :
      BddBelow (Set.range (fun x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 } =>
        Tcl.rayleighQuotient x.val)) := by
    refine ⟨-‖Tcl‖, ?_⟩
    rintro a ⟨x, rfl⟩
    have h := Tcl.rayleighQuotient_le_norm x.val
    have := abs_le.mp h
    linarith [this.1]
  -- Convert hj from a 𝕜-equality (RCLike.ofReal) to an ℝ-equality.
  have hj_real : hT.eigenvalues hfr j = μ := by
    have := hj
    -- hj : (↑(hT.eigenvalues hfr j) : ℝ) = μ
    -- For 𝕜 = ℝ, the coercion RCLike.ofReal : ℝ → ℝ is identity.
    exact_mod_cast hj
  -- Two-sided bound:
  refine le_antisymm ?_ ?_
  · -- ≤ direction: hA.eigenvalues₀ ⟨n-1⟩ ≤ μ.
    -- Since μ = hT.eigenvalues hfr j by hj_real, and hA.eigenvalues₀ is antitone with
    -- ⟨n-1⟩ as the largest index → smallest value, the result follows.
    rw [h_eigvals_eq, ← hj_real]
    apply hA.eigenvalues₀_antitone
    -- Goal: ⟨n - 1, _⟩ ≥ j, i.e., j.val ≤ n-1.
    have hj_lt : j.val < n := by
      have h1 : j.val < Fintype.card (Fin n) := j.isLt
      simpa [Fintype.card_fin] using h1
    change j.val ≤ n - 1
    omega
  · -- ≥ direction: μ ≤ hA.eigenvalues₀ ⟨n-1⟩.
    -- Use the eigenvector at index ⟨n-1⟩: its rayleigh quotient equals the eigenvalue,
    -- and the eigenvector is nonzero.
    let k : Fin (Fintype.card (Fin n)) :=
      ⟨n - 1, by rw [Fintype.card_fin]; omega⟩
    let e : EuclideanSpace ℝ (Fin n) := hT.eigenvectorBasis hfr k
    have he_norm : ‖e‖ = 1 := (hT.eigenvectorBasis hfr).orthonormal.1 k
    have he_ne : e ≠ 0 := by
      intro h
      have : ‖e‖ = 0 := by rw [h]; exact norm_zero
      rw [he_norm] at this
      norm_num at this
    have hTe : T e = (hT.eigenvalues hfr k : ℝ) • e :=
      hT.apply_eigenvectorBasis hfr k
    -- Compute the rayleigh quotient at e.
    have hRay_e : Tcl.rayleighQuotient e = hT.eigenvalues hfr k := by
      -- rayleighQuotient e = re ⟪Tcl e, e⟫ / ‖e‖² = re (λ • ⟪e, e⟫) / ‖e‖² = λ
      change Tcl.reApplyInnerSelf e / ‖e‖ ^ 2 = _
      rw [ContinuousLinearMap.reApplyInnerSelf_apply]
      change (RCLike.re (inner ℝ (T e) e : ℝ) : ℝ) / ‖e‖ ^ 2 = _
      rw [hTe, inner_smul_left]
      simp [inner_self_eq_norm_sq, he_norm]
    -- Now apply ciInf_le_of_le with witness ⟨e, he_ne⟩.
    have hμ_le : μ ≤ Tcl.rayleighQuotient e := by
      rw [hμ_def]
      exact ciInf_le hBdd ⟨e, he_ne⟩
    rw [h_eigvals_eq]
    calc μ ≤ Tcl.rayleighQuotient e := hμ_le
      _ = hT.eigenvalues hfr k := hRay_e

/-! ## Smallest-eigenvalue continuity from the Rayleigh-iInf composition

Composing the three sub-lemmas above (Lemma A: Courant–Fischer for the
smallest eigenvalue; Lemma B: Berge-style continuity of a parametric
infimum on the unit sphere; Lemma C: bridge between the sphere and
nonzero parameterizations of the Rayleigh-quotient infimum) yields
unconditional continuity of the smallest eigenvalue of a Hermitian
matrix in the matrix entries — a SLICE of
`hermitian_eigenvalues₀_continuous` (specifically `k = ⟨n - 1, _⟩`), proved
in session 344 while the general statement was still a Mathlib-debt axiom.

The joint-continuity step (in `(p, x)`) avoids the `‖x‖²` denominator
by working with the unnormalized form `re ⟪T_p x, x⟫`, which agrees
with the Rayleigh quotient on the unit sphere (where `‖x‖² = 1`) and
is jointly continuous everywhere via continuity of:
  * `(p, x) ↦ p.1 *ᵥ ofLp x` (Mathlib's `Continuous.matrix_mulVec`),
  * `(p, x) ↦ toEuclideanLin p.1 x = toLp (p.1 *ᵥ ofLp x)`
    (post-composition with `PiLp.continuous_toLp`),
  * `(u, v) ↦ ⟪u, v⟫` (Mathlib's `continuous_inner`),
  * `re : ℝ → ℝ` (identity on ℝ).
-/

/-- Joint continuity of the unnormalized Rayleigh form
    `(p, x) ↦ re ⟪toEuclideanLin p.1 x, x⟫` over the Hermitian-matrix
    subtype paired with `EuclideanSpace ℝ (Fin n)`. -/
private lemma continuous_uncurry_unnormalized_rayleigh (n : ℕ) :
    Continuous (Function.uncurry
      (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian })
           (x : EuclideanSpace ℝ (Fin n)) =>
        (RCLike.re (inner ℝ
          ((LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin p.1)) x) x : ℝ) : ℝ))) := by
  -- Step 1. `(p, x) ↦ p.1` is continuous (subtype projection on first factor).
  have h_p1 : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        pq.1.1) := by
    exact continuous_subtype_val.comp continuous_fst
  -- Step 2. `(p, x) ↦ x` is continuous.
  have h_x : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        pq.2) := continuous_snd
  -- Step 3. `(p, x) ↦ ofLp x` is continuous (composition with `PiLp.continuous_ofLp`).
  have h_ofLp : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        WithLp.ofLp pq.2) := (PiLp.continuous_ofLp 2 _).comp h_x
  -- Step 4. `(p, x) ↦ p.1 *ᵥ ofLp x` is continuous (`Continuous.matrix_mulVec`).
  have h_mulVec : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        Matrix.mulVec (pq.1.1) (WithLp.ofLp pq.2)) := h_p1.matrix_mulVec h_ofLp
  -- Step 5. `(p, x) ↦ toLp (p.1 *ᵥ ofLp x) = toEuclideanLin p.1 x` is continuous.
  have h_toLp : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        (LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin pq.1.1)) pq.2) := by
    -- toEuclideanLin pq.1.1 pq.2 = toLp 2 (pq.1.1 *ᵥ ofLp pq.2)
    -- since LinearMap.toContinuousLinearMap is the identity on coercion
    convert (PiLp.continuous_toLp 2 _).comp h_mulVec using 1
  -- Step 6. Joint continuity of inner product `(u, v) ↦ ⟪u, v⟫`.
  have h_inner : Continuous
      (fun pq : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } ×
                EuclideanSpace ℝ (Fin n) =>
        (inner ℝ
          ((LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin pq.1.1)) pq.2)
          pq.2 : ℝ)) := by
    exact continuous_inner.comp (h_toLp.prodMk h_x)
  -- Step 7. `re : ℝ → ℝ` is continuous (identity in ℝ).
  exact (RCLike.continuous_re).comp h_inner

/-- The smallest eigenvalue of a Hermitian matrix depends continuously
    on the matrix entries. This proves a SLICE of
    `hermitian_eigenvalues₀_continuous` (an axiom when this slice was proved
    in session 344, a theorem since session 919) — specifically the case
    `k = ⟨n - 1, _⟩` (smallest in antitone-sorted order).

    Proof sketch (composition of the three sub-lemmas above):
    1. Define `f p x := re ⟪toEuclideanLin p.1 x, x⟫`. This is jointly
       continuous on `{H // H.IsHermitian} × EuclideanSpace ℝ (Fin n)`
       (auxiliary `continuous_uncurry_unnormalized_rayleigh`).
    2. By Lemma B (`continuous_iInf_sphere_of_jointly_continuous`),
       `p ↦ ⨅ x : sphere, f p x.val` is continuous.
    3. On the unit sphere `‖x‖ = 1`, `f p x = T_p.rayleighQuotient x`,
       so `⨅ x : sphere, f p x.val = ⨅ x : sphere, T_p.rayleighQuotient x.val`.
    4. By Lemma C (`iInf_sphere_eq_iInf_nonzero_rayleigh`), this iInf
       on the sphere equals the iInf on nonzero vectors.
    5. By Lemma A (`hermitian_eigenvalues₀_last_eq_iInf_rayleigh`),
       this iInf on nonzero vectors equals
       `p.2.eigenvalues₀ ⟨n - 1, _⟩`. -/
theorem hermitian_smallest_eigenvalue_continuous {n : ℕ} (hn : 1 ≤ n) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩) := by
  -- Step 1. The unnormalized Rayleigh form `f p x := re ⟪T_p x, x⟫`
  -- is jointly continuous (auxiliary lemma above).
  set f :
    { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } →
      EuclideanSpace ℝ (Fin n) → ℝ :=
    fun p x => (RCLike.re (inner ℝ
      ((LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin p.1)) x) x : ℝ) : ℝ)
    with hf_def
  have hf_cont : Continuous (Function.uncurry f) :=
    continuous_uncurry_unnormalized_rayleigh n
  -- Step 2. By Lemma B, the parametric iInf on the sphere is continuous.
  have h_iInf_cont :
      Continuous (fun p =>
        ⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f p x.val) :=
    continuous_iInf_sphere_of_jointly_continuous f hf_cont (by omega)
  -- Step 3. Show this iInf equals `p.2.eigenvalues₀ ⟨n-1, _⟩` for each `p`,
  -- then apply `Continuous.congr`.
  apply h_iInf_cont.congr
  intro p
  -- Goal: `⨅ x : sphere, f p x.val = p.2.eigenvalues₀ ⟨n-1, _⟩`.
  -- Set up the continuous-linear-map version.
  set Tcl : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n) :=
    LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin p.1) with hTcl_def
  -- On the sphere `‖x‖ = 1`, `f p x = Tcl.rayleighQuotient x`.
  have h_sphere_eq : ∀ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
      f p x.val = Tcl.rayleighQuotient x.val := by
    intro x
    have hx : ‖x.val‖ = 1 := mem_sphere_zero_iff_norm.mp x.property
    -- `rayleighQuotient = re ⟪Tcl x, x⟫ / ‖x‖² = re ⟪Tcl x, x⟫ / 1 = re ⟪Tcl x, x⟫ = f p x`.
    show (RCLike.re (inner ℝ (Tcl x.val) x.val : ℝ) : ℝ) =
      Tcl.reApplyInnerSelf x.val / ‖x.val‖ ^ 2
    rw [ContinuousLinearMap.reApplyInnerSelf_apply, hx]
    ring
  -- Substitute the sphere equality in the iInf.
  have h_iInf_eq :
      (⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f p x.val) =
        ⨅ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
          Tcl.rayleighQuotient x.val := by
    apply iInf_congr
    intro x
    exact h_sphere_eq x
  rw [h_iInf_eq]
  -- Apply Lemma C to bridge sphere ↔ nonzero.
  rw [iInf_sphere_eq_iInf_nonzero_rayleigh Tcl]
  -- Apply Lemma A to identify the iInf with the smallest eigenvalue.
  rw [← hermitian_eigenvalues₀_last_eq_iInf_rayleigh hn p.1 p.2]

/-! ## iSup mirror of the smallest-eigenvalue ladder (session 345)

Three sub-lemmas mirroring `iInf_sphere_eq_iInf_nonzero_rayleigh`,
`continuous_iInf_sphere_of_jointly_continuous`, and
`hermitian_eigenvalues₀_last_eq_iInf_rayleigh`, plus the main theorem
`hermitian_largest_eigenvalue_continuous`. The auxiliary
`continuous_uncurry_unnormalized_rayleigh` is reused unchanged.

Mathlib mirrors used:
* `ContinuousLinearMap.iSup_rayleigh_eq_iSup_rayleigh_sphere`
  (`Mathlib/Analysis/InnerProductSpace/Rayleigh.lean:98`)
* `IsCompact.continuous_sSup`
  (`Mathlib/Topology/Order/Compact.lean:477`)
* `LinearMap.IsSymmetric.hasEigenvalue_iSup_of_finiteDimensional`
  (`Mathlib/Analysis/InnerProductSpace/Rayleigh.lean:325`)
* `Matrix.IsHermitian.eigenvalues₀_antitone`
  (`Mathlib/Analysis/Matrix/Spectrum.lean:61`).

Index logic. `eigenvalues₀` is antitone in the index, so the LARGEST
eigenvalue lives at index `⟨0, _⟩` (zero is the smallest index, and
antitone takes smallest index to largest value).
-/

/-- Bridge between sphere and nonzero parameterizations of the Rayleigh-quotient
    SUPREMUM. Mirror of `iInf_sphere_eq_iInf_nonzero_rayleigh`. -/
lemma iSup_sphere_eq_iSup_nonzero_rayleigh
    {n : ℕ} (T : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n)) :
    ⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), T.rayleighQuotient x.val =
      ⨆ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 }, T.rayleighQuotient x.val :=
  (ContinuousLinearMap.iSup_rayleigh_eq_iSup_rayleigh_sphere T (one_pos)).symm

/-- Berge-style continuity for the parametric SUPREMUM on the unit sphere.
    Mirror of `continuous_iInf_sphere_of_jointly_continuous`. -/
lemma continuous_iSup_sphere_of_jointly_continuous
    {α : Type*} [TopologicalSpace α] {n : ℕ}
    (f : α → EuclideanSpace ℝ (Fin n) → ℝ)
    (hf : Continuous (Function.uncurry f)) (_hn : 0 < n) :
    Continuous (fun a => ⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
      f a x.val) := by
  -- Step 1. The unit sphere is compact (finite-dim ⇒ proper space).
  have hSphCompact : IsCompact (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1) :=
    isCompact_sphere _ _
  -- Step 2. Rewrite `⨆ x : sphere, f a x.val` as `sSup (f a '' sphere)`.
  have h_eq :
      (fun a => ⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f a x.val)
        = (fun a => sSup (f a '' (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1))) := by
    funext a
    rw [Set.image_eq_range]
    rfl
  rw [h_eq]
  -- Step 3. Apply `IsCompact.continuous_sSup` with joint continuity of `f`.
  exact IsCompact.continuous_sSup hSphCompact hf

/-- The largest eigenvalue of a real Hermitian matrix equals the iSup of
    its Rayleigh quotient over nonzero vectors of `EuclideanSpace ℝ (Fin n)`.

    Mirror of `hermitian_eigenvalues₀_last_eq_iInf_rayleigh`. The largest
    eigenvalue lives at index `⟨0, _⟩` because `eigenvalues₀` is antitone.

    Reference: Reed–Simon I §VIII.4 / Bhatia *Matrix Analysis* Thm III.1.2
    (Courant–Fischer min-max). -/
lemma hermitian_eigenvalues₀_first_eq_iSup_rayleigh
    {n : ℕ} (hn : 1 ≤ n)
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.IsHermitian) :
    hA.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩ =
      ⨆ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
        (LinearMap.toContinuousLinearMap
          (Matrix.toEuclideanLin A)).rayleighQuotient x.val := by
  -- Nontriviality of the underlying Euclidean space.
  haveI : Nonempty (Fin n) := ⟨⟨0, hn⟩⟩
  haveI : Nontrivial (EuclideanSpace ℝ (Fin n)) :=
    inferInstanceAs (Nontrivial (WithLp 2 (Fin n → ℝ)))
  -- Setup: T is the Hermitian operator, hT its symmetry, hfr the finrank fact.
  set T : EuclideanSpace ℝ (Fin n) →ₗ[ℝ] EuclideanSpace ℝ (Fin n) :=
    Matrix.toEuclideanLin A with hT_def
  have hT : T.IsSymmetric := Matrix.isSymmetric_toEuclideanLin_iff.mpr hA
  have hfr : Module.finrank ℝ (EuclideanSpace ℝ (Fin n)) =
      Fintype.card (Fin n) := finrank_euclideanSpace
  -- The continuous version Tcl.
  set Tcl : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n) :=
    LinearMap.toContinuousLinearMap T with hTcl_def
  -- The iSup value we're trying to compute.
  set μ : ℝ := ⨆ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
    Tcl.rayleighQuotient x.val with hμ_def
  -- Tcl's rayleighQuotient x equals the form used in Mathlib's eigenvalue theorem.
  have hRay : ∀ x : EuclideanSpace ℝ (Fin n),
      Tcl.rayleighQuotient x =
        (RCLike.re (inner ℝ (T x) x : ℝ) : ℝ) / ‖x‖ ^ 2 := by
    intro x
    rfl
  -- Bridge: μ equals the iSup form used in Mathlib's eigenvalue theorem.
  have hμ_eq :
      μ = ⨆ x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 },
            (RCLike.re (inner ℝ (T x.val) x.val : ℝ) : ℝ) / ‖x.val‖ ^ 2 := by
    simp only [hμ_def, hRay]
  -- Key fact: μ IS an eigenvalue of T (Mathlib's iSup eigenvalue theorem).
  have hEig_μ : Module.End.HasEigenvalue T μ := by
    rw [hμ_eq]
    exact hT.hasEigenvalue_iSup_of_finiteDimensional
  -- So there's an index j with `hT.eigenvalues hfr j = μ`.
  obtain ⟨j, hj⟩ := hT.exists_eigenvalues_eq hfr hEig_μ
  -- And `hA.eigenvalues₀ = hT.eigenvalues hfr` by definition.
  have h_eigvals_eq : hA.eigenvalues₀ = hT.eigenvalues hfr := rfl
  -- Boundedness-above of the rayleighQuotient (needed for ciSup_le).
  have hBdd :
      BddAbove (Set.range (fun x : { x : EuclideanSpace ℝ (Fin n) // x ≠ 0 } =>
        Tcl.rayleighQuotient x.val)) := by
    refine ⟨‖Tcl‖, ?_⟩
    rintro a ⟨x, rfl⟩
    have h := Tcl.rayleighQuotient_le_norm x.val
    have := abs_le.mp h
    linarith [this.2]
  -- Convert hj from a 𝕜-equality (RCLike.ofReal) to an ℝ-equality.
  have hj_real : hT.eigenvalues hfr j = μ := by
    exact_mod_cast hj
  -- Two-sided bound:
  refine le_antisymm ?_ ?_
  · -- ≤ direction: hA.eigenvalues₀ ⟨0⟩ ≤ μ.
    -- Use the eigenvector at index ⟨0⟩: its rayleigh quotient equals the eigenvalue,
    -- and the eigenvector is nonzero.
    let k : Fin (Fintype.card (Fin n)) :=
      ⟨0, by rw [Fintype.card_fin]; omega⟩
    let e : EuclideanSpace ℝ (Fin n) := hT.eigenvectorBasis hfr k
    have he_norm : ‖e‖ = 1 := (hT.eigenvectorBasis hfr).orthonormal.1 k
    have he_ne : e ≠ 0 := by
      intro h
      have : ‖e‖ = 0 := by rw [h]; exact norm_zero
      rw [he_norm] at this
      norm_num at this
    have hTe : T e = (hT.eigenvalues hfr k : ℝ) • e :=
      hT.apply_eigenvectorBasis hfr k
    -- Compute the rayleigh quotient at e.
    have hRay_e : Tcl.rayleighQuotient e = hT.eigenvalues hfr k := by
      change Tcl.reApplyInnerSelf e / ‖e‖ ^ 2 = _
      rw [ContinuousLinearMap.reApplyInnerSelf_apply]
      change (RCLike.re (inner ℝ (T e) e : ℝ) : ℝ) / ‖e‖ ^ 2 = _
      rw [hTe, inner_smul_left]
      simp [inner_self_eq_norm_sq, he_norm]
    -- Apply le_ciSup with witness ⟨e, he_ne⟩ to bound from below by μ.
    have hμ_ge : Tcl.rayleighQuotient e ≤ μ := by
      rw [hμ_def]
      exact le_ciSup hBdd ⟨e, he_ne⟩
    rw [h_eigvals_eq]
    calc hT.eigenvalues hfr k = Tcl.rayleighQuotient e := hRay_e.symm
      _ ≤ μ := hμ_ge
  · -- ≥ direction: μ ≤ hA.eigenvalues₀ ⟨0⟩.
    -- Since μ = hT.eigenvalues hfr j by hj_real, and hA.eigenvalues₀ is antitone with
    -- ⟨0⟩ as the smallest index → largest value, the result follows.
    rw [h_eigvals_eq, ← hj_real]
    apply hA.eigenvalues₀_antitone
    -- Goal: ⟨0, _⟩ ≤ j (so that antitone gives `eigenvalues₀ j ≤ eigenvalues₀ ⟨0⟩`).
    change (0 : ℕ) ≤ j.val
    exact Nat.zero_le _

/-- The largest eigenvalue of a Hermitian matrix depends continuously
    on the matrix entries. This proves a SLICE of
    `hermitian_eigenvalues₀_continuous` (an axiom when this slice was proved
    in session 345, a theorem since session 919) — specifically the case
    `k = ⟨0, _⟩` (largest in antitone-sorted order).

    Mirror of `hermitian_smallest_eigenvalue_continuous`. Composes the
    three iSup sub-lemmas above with the reused auxiliary
    `continuous_uncurry_unnormalized_rayleigh`. -/
theorem hermitian_largest_eigenvalue_continuous {n : ℕ} (hn : 1 ≤ n) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩) := by
  -- Step 1. The unnormalized Rayleigh form `f p x := re ⟪T_p x, x⟫`
  -- is jointly continuous (auxiliary lemma above, reused unchanged).
  set f :
    { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } →
      EuclideanSpace ℝ (Fin n) → ℝ :=
    fun p x => (RCLike.re (inner ℝ
      ((LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin p.1)) x) x : ℝ) : ℝ)
    with hf_def
  have hf_cont : Continuous (Function.uncurry f) :=
    continuous_uncurry_unnormalized_rayleigh n
  -- Step 2. By Lemma B', the parametric iSup on the sphere is continuous.
  have h_iSup_cont :
      Continuous (fun p =>
        ⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f p x.val) :=
    continuous_iSup_sphere_of_jointly_continuous f hf_cont (by omega)
  -- Step 3. Show this iSup equals `p.2.eigenvalues₀ ⟨0, _⟩` for each `p`,
  -- then apply `Continuous.congr`.
  apply h_iSup_cont.congr
  intro p
  -- Goal: `⨆ x : sphere, f p x.val = p.2.eigenvalues₀ ⟨0, _⟩`.
  set Tcl : EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n) :=
    LinearMap.toContinuousLinearMap (Matrix.toEuclideanLin p.1) with hTcl_def
  -- On the sphere `‖x‖ = 1`, `f p x = Tcl.rayleighQuotient x`.
  have h_sphere_eq : ∀ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
      f p x.val = Tcl.rayleighQuotient x.val := by
    intro x
    have hx : ‖x.val‖ = 1 := mem_sphere_zero_iff_norm.mp x.property
    show (RCLike.re (inner ℝ (Tcl x.val) x.val : ℝ) : ℝ) =
      Tcl.reApplyInnerSelf x.val / ‖x.val‖ ^ 2
    rw [ContinuousLinearMap.reApplyInnerSelf_apply, hx]
    ring
  -- Substitute the sphere equality in the iSup.
  have h_iSup_eq :
      (⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1), f p x.val) =
        ⨆ x : (Metric.sphere (0 : EuclideanSpace ℝ (Fin n)) 1),
          Tcl.rayleighQuotient x.val := by
    apply iSup_congr
    intro x
    exact h_sphere_eq x
  rw [h_iSup_eq]
  -- Apply Lemma C' to bridge sphere ↔ nonzero.
  rw [iSup_sphere_eq_iSup_nonzero_rayleigh Tcl]
  -- Apply Lemma A' to identify the iSup with the largest eigenvalue.
  rw [← hermitian_eigenvalues₀_first_eq_iSup_rayleigh hn p.1 p.2]

/-! ## Trace decomposition: middle eigenvalue for `n = 3` (session 346)

The smallest (`eigenvalues₀ ⟨n-1⟩`) and largest (`eigenvalues₀ ⟨0⟩`)
eigenvalue continuity slices were closed in sessions 344 and 345 via
`iInf` / `iSup` Rayleigh-quotient characterizations. Mid-index slices
remain Mathlib-blocked on Courant–Fischer min-max with subspace
constraints — for general `n ≥ 4`, no `iInf`/`iSup` characterization
is reachable from the Mathlib v4.30 API.

For the **specific case `n = 3, k = 1`** (the second-smallest slice
when the matrix is `3 × 3`), there is a third route that does NOT
require Courant–Fischer at all:

    eigenvalues₀ ⟨0⟩ + eigenvalues₀ ⟨1⟩ + eigenvalues₀ ⟨2⟩ = trace(A)

so

    eigenvalues₀ ⟨1⟩ = trace(A) − eigenvalues₀ ⟨0⟩ − eigenvalues₀ ⟨2⟩

with three continuous summands on the right-hand side: trace via
`Continuous.matrix_trace`, smallest/largest via the s344/s345
sub-lemmas. Hence `eigenvalues₀ ⟨1⟩` is continuous as a function of
the matrix entries on the Hermitian subtype, with `n = 3`.

This is a SLICE of `hermitian_eigenvalues₀_continuous` (then a
Mathlib-debt axiom, a theorem since session 919) proved directly: the
**mid-index slice for `n = 3, k = 1`**. Combined
with the s344 (`k = ⟨n − 1⟩`, smallest) and s345
(`k = ⟨0⟩`, largest) slices, this proves *full*
eigenvalue continuity for `n = 3` Hermitian matrices, hence full
spectral-gap continuity for `n = 3`.

For `n ≥ 4` the trace decomposition only yields continuity of the
SUM `eigenvalues₀ ⟨1⟩ + … + eigenvalues₀ ⟨n − 2⟩` (the middle band),
not of the individual eigenvalues. Individual mid-indices
`1 ≤ k ≤ n − 2` with `n ≥ 4` were open when this was written: `n = 4`
followed by Newton–Girard below (s346 iter 12), and every `n` by Weyl's
perturbation inequality (`hermitian_eigenvalues₀_continuous`, session 919).

Mathlib referent: `Matrix.IsHermitian.trace_eq_sum_eigenvalues`
(`Mathlib/Analysis/Matrix/Spectrum.lean:240`) — uses the
`n`-indexed `eigenvalues`, not the `Fin`-indexed `eigenvalues₀`.
The bridging is via `Fintype.sum_equiv` along
`Fintype.equivOfCardEq (Fintype.card_fin n)`.

References: Newton's identity for elementary symmetric functions /
Vieta's relations; sum of roots of a real polynomial = − coefficient
of next-to-leading term, which for the characteristic polynomial of
a Hermitian matrix is `trace`. -/

/-- Bridging lemma: the trace of a Hermitian real matrix equals the sum
    of its `eigenvalues₀` entries (the `Fin (Fintype.card (Fin n))`-
    indexed antitone-sorted eigenvalues).

    Proof: combines Mathlib's `Matrix.IsHermitian.trace_eq_sum_eigenvalues`
    (which uses the `n`-indexed `eigenvalues`) with `Fintype.sum_equiv`
    along the canonical bijection `Fin n ≃ Fin (Fintype.card (Fin n))`
    given by `Fintype.equivOfCardEq (Fintype.card_fin n)`. -/
lemma trace_eq_sum_eigenvalues₀ {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.IsHermitian) :
    A.trace = ∑ i : Fin (Fintype.card (Fin n)), hA.eigenvalues₀ i := by
  -- Mathlib gives `A.trace = ∑ i : Fin n, hA.eigenvalues i`.
  rw [hA.trace_eq_sum_eigenvalues]
  -- The 𝕜-coercion is real-to-real, so it disappears.
  -- Goal shape: `∑ i, (hA.eigenvalues i : ℝ) = ∑ j : Fin (...), hA.eigenvalues₀ j`.
  -- Definitional unfold: `eigenvalues i = eigenvalues₀ ((equivOfCardEq).symm i)`.
  -- Bridge via `Fintype.sum_equiv` along `(equivOfCardEq).symm`.
  set e : Fin n ≃ Fin (Fintype.card (Fin n)) :=
    (Fintype.equivOfCardEq (Fintype.card_fin _)).symm with he_def
  symm
  -- ∑ j, eigenvalues₀ j = ∑ i, eigenvalues₀ (e i) = ∑ i, eigenvalues i
  refine (Fintype.sum_equiv e _ _ ?_).symm
  intro i
  -- Goal: hA.eigenvalues₀ (e i) = hA.eigenvalues i
  show hA.eigenvalues₀ ((Fintype.equivOfCardEq (Fintype.card_fin _)).symm i) =
       hA.eigenvalues i
  rfl

/-- Trace continuity on the Hermitian-subtype.

    Auxiliary: `(p : { H // H.IsHermitian }) ↦ trace p.1` is continuous in
    the entries. Pulled back through subtype projection from
    `Continuous.matrix_trace`. -/
private lemma continuous_trace_hermitian_subtype (n : ℕ) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.1.trace) :=
  Continuous.matrix_trace continuous_subtype_val

/-- For the specific case `n = 3` and `k = 1` (the middle, second-smallest
    eigenvalue), the mid-index slice of `hermitian_eigenvalues₀_continuous`
    is provable via trace decomposition: the middle eigenvalue equals
    `trace − largest − smallest`, and all three terms are continuous.

    This is a SLICE of `hermitian_eigenvalues₀_continuous` (an axiom when
    this slice was proved in session 346, a theorem since session 919),
    proved directly — specifically the mid-index `n = 3, k = 1`
    case. For `n = 3`, this is also the consumer-relevant slice:
    `spectralGapMatrix` consumes `k = n − 2 = 1` for the second-smallest
    eigenvalue.

    Proof: composition of `continuous_trace_hermitian_subtype`,
    `hermitian_largest_eigenvalue_continuous`, and
    `hermitian_smallest_eigenvalue_continuous`, with the algebraic
    identity `λ₁ = trace − λ₀ − λ₂` derived from Vieta's relation
    `trace = ∑ eigenvalues₀ i` (Lemma `trace_eq_sum_eigenvalues₀`). -/
theorem hermitian_eigenvalues₀_continuous_n3_middle :
    Continuous (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨1, by rw [Fintype.card_fin]; omega⟩) := by
  -- Step 1: name the three continuous functions we will combine.
  have h_trace : Continuous
      (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
        p.1.trace) :=
    continuous_trace_hermitian_subtype 3
  have h_largest : Continuous
      (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩) :=
    hermitian_largest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 3)
  have h_smallest : Continuous
      (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨3 - 1, by rw [Fintype.card_fin]; omega⟩) :=
    hermitian_smallest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 3)
  -- Step 2: pointwise identity `eigenvalues₀ ⟨1⟩ = trace − eigenvalues₀ ⟨0⟩ − eigenvalues₀ ⟨2⟩`.
  -- Apply Continuous.congr after subtracting the largest+smallest from trace.
  have h_combined : Continuous
      (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
        p.1.trace
          - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
          - p.2.eigenvalues₀ ⟨3 - 1, by rw [Fintype.card_fin]; omega⟩) :=
    (h_trace.sub h_largest).sub h_smallest
  apply h_combined.congr
  intro p
  -- Goal: trace − eigenvalues₀ ⟨0⟩ − eigenvalues₀ ⟨3-1⟩ = eigenvalues₀ ⟨1⟩.
  -- Strategy: avoid the `(0 : Fin 3)` literal vs `⟨0, _⟩` distinction by
  -- using ONE canonical Fin-mk form throughout. Specifically, build h_sum
  -- in the `⟨0, _⟩`/`⟨1, _⟩`/`⟨3 - 1, _⟩` shape that matches the goal.
  have h_sum := trace_eq_sum_eigenvalues₀ p.1 p.2
  -- Canonical Fin elements with the proofs that match the goal/hypothesis shape.
  set i0 : Fin (Fintype.card (Fin 3)) := ⟨0, by rw [Fintype.card_fin]; omega⟩
    with hi0_def
  set i1 : Fin (Fintype.card (Fin 3)) := ⟨1, by rw [Fintype.card_fin]; omega⟩
    with hi1_def
  set i2 : Fin (Fintype.card (Fin 3)) := ⟨3 - 1, by rw [Fintype.card_fin]; omega⟩
    with hi2_def
  -- Sum-expansion in the named-index form. Use `Finset.sum_insert` /
  -- enumerate `Fin (Fintype.card (Fin 3))` as `{i0, i1, i2}` directly.
  have h_three : (∑ i : Fin (Fintype.card (Fin 3)), p.2.eigenvalues₀ i) =
      p.2.eigenvalues₀ i0 + p.2.eigenvalues₀ i1 + p.2.eigenvalues₀ i2 := by
    -- The carrier is Fin 3 (definitionally, since Fintype.card (Fin 3) = 3).
    -- Use Fin.sum_univ_three on the Fin 3 reading.
    show ∑ i : Fin 3, p.2.eigenvalues₀ i =
        p.2.eigenvalues₀ i0 + p.2.eigenvalues₀ i1 + p.2.eigenvalues₀ i2
    -- The `(0 : Fin 3)` from `Fin.sum_univ_three` is definitionally `i0`,
    -- and similarly for `1`, `2`. After the rewrite, the goal reduces to
    -- `eigenvalues₀ 0 + eigenvalues₀ 1 + eigenvalues₀ 2 = eigenvalues₀ i0 + ...`,
    -- and `congr 1` (followed by closing each subgoal) establishes the index
    -- equalities via `Fin.ext rfl` since the underlying `.val`s match.
    rw [Fin.sum_univ_three]
    congr 1
  rw [h_three] at h_sum
  -- h_sum : trace = eigenvalues₀ i0 + eigenvalues₀ i1 + eigenvalues₀ i2.
  -- Goal: trace - eigenvalues₀ i0 - eigenvalues₀ i2 = eigenvalues₀ i1.
  -- Direct linear algebra now that h_sum and goal use the same `i0/i1/i2`.
  linarith [h_sum]

/-- Trace-band continuity (general `n`): for any `n ≥ 2`, the SUM of the
    middle band of eigenvalues — `eigenvalues₀ ⟨1⟩ + … + eigenvalues₀ ⟨n − 2⟩` —
    is continuous in the matrix entries, equal to
    `trace − eigenvalues₀ ⟨0⟩ − eigenvalues₀ ⟨n − 1⟩`.

    For `n = 2` the band is empty (sum is 0). For `n = 3` the band is a
    single eigenvalue (`⟨1⟩`), so this is exactly
    `hermitian_eigenvalues₀_continuous_n3_middle`. For `n ≥ 4` the
    individual mid-indices are NOT separable by trace alone — only the
    sum is. -/
theorem hermitian_middle_eigenvalues_sum_continuous {n : ℕ} (_hn : 2 ≤ n) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.1.trace
        - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
        - p.2.eigenvalues₀ ⟨n - 1, by rw [Fintype.card_fin]; omega⟩) := by
  have h_trace : Continuous
      (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        p.1.trace) :=
    continuous_trace_hermitian_subtype n
  have h_largest := hermitian_largest_eigenvalue_continuous (by omega : 1 ≤ n)
  have h_smallest := hermitian_smallest_eigenvalue_continuous (by omega : 1 ≤ n)
  exact (h_trace.sub h_largest).sub h_smallest

/-! ## Newton-Girard / Vieta extension to n = 4 (session 346 iter 12)

For `n = 4` Hermitian matrices, the s346 iter-11 trace-decomposition is
not enough on its own — `λ₁ + λ₂ = trace − λ₀ − λ₃` is continuous, but
this single sum does not separate the two middle eigenvalues. To recover
each individually we add a SECOND continuous symmetric invariant: the
elementary symmetric polynomial `e₂ = ∑_{i<j} λᵢλⱼ`.

By Newton-Girard,
  `e₂(λ) = (e₁(λ)² − p₂(λ))/2 = (trace² − trace(A²))/2`
where `p₂ = ∑ λᵢ² = trace(A²)` for Hermitian `A` (proof via
spectral_theorem). Both `trace` and `trace(A²)` are continuous in matrix
entries by `Continuous.matrix_trace` and `Continuous.matrix_mul`, so
`e₂ ∘ eigenvalues₀` is continuous on the Hermitian subtype.

With `e₂` in hand, the Vieta identity for n = 4 gives
  `λ₁ · λ₂ = e₂ − (λ₀ + λ₃) · (λ₁ + λ₂) − λ₀ · λ₃`
where `λ₁ + λ₂ = trace − λ₀ − λ₃`. Both `λ₁ + λ₂` (sum) and `λ₁ · λ₂`
(product) are then continuous functions of matrix entries.

Since `λ₁ ≥ λ₂` are the two real roots of `x² − sx + p = 0` (with
`s = λ₁ + λ₂`, `p = λ₁ · λ₂`), and the discriminant
`Δ = s² − 4p = (λ₁ − λ₂)² ≥ 0` is also continuous, the quadratic formula
gives
  `λ₁ = (s + √Δ) / 2`,    `λ₂ = (s − √Δ) / 2`,
both continuous on the Hermitian subtype via `Real.continuous_sqrt`.

This closes the mid-index slices `k ∈ {1, 2}` of
`hermitian_eigenvalues₀_continuous` for `n = 4`, matching the s346 iter-11
result for `n = 3, k = 1`.
-/

/-- Spectral identity: for a Hermitian real matrix `A`, the trace of `A · A`
    equals the sum of squares of its `eigenvalues₀`.

    Proof: pulls back `(A * A).trace = ∑ ((A * A).eigenvalues i)` (Mathlib's
    `trace_eq_sum_eigenvalues` for the Hermitian `A * A`) via the spectral
    decomposition `A * A = U · diag (λ²) · star U` derived from
    Mathlib's `spectral_theorem` and `diagonal_mul_diagonal`. The
    Fin (Fintype.card (Fin n)) re-indexing follows the same pattern as
    `trace_eq_sum_eigenvalues₀` from session 346 iter 11. -/
lemma trace_sq_eq_sum_sq_eigenvalues₀ {n : ℕ}
    (A : Matrix (Fin n) (Fin n) ℝ) (hA : A.IsHermitian) :
    (A * A).trace = ∑ i : Fin (Fintype.card (Fin n)),
      (hA.eigenvalues₀ i) ^ 2 := by
  classical
  -- We prove the Fin-n form `(A * A).trace = ∑ i, (hA.eigenvalues i)^2`,
  -- then bridge to Fin (Fintype.card (Fin n)) via the same equiv used in
  -- `trace_eq_sum_eigenvalues₀`.
  -- Use `open Unitary` namespace pattern from `Matrix/PosDef.lean:54`.
  have h_trace_eq :
      (A * A).trace = ∑ i, (hA.eigenvalues i) ^ 2 := by
    -- Rewrite A via spectral_theorem and apply conjStarAlgAut.
    -- A = U * diag (RCLike.ofReal ∘ λ) * star U.
    conv_lhs => rw [show A = _ from hA.spectral_theorem]
    rw [Unitary.conjStarAlgAut_apply]
    -- Goal: trace ((U * diag(λ) * starU) * (U * diag(λ) * starU)) =
    --       ∑ (hA.eigenvalues i)^2
    -- Set up the U / D / V abbreviations.
    set U : Matrix (Fin n) (Fin n) ℝ :=
      ((Matrix.IsHermitian.eigenvectorUnitary hA) : Matrix (Fin n) (Fin n) ℝ)
      with hU_def
    set D : Matrix (Fin n) (Fin n) ℝ :=
      Matrix.diagonal (RCLike.ofReal ∘ hA.eigenvalues) with hD_def
    set V : Matrix (Fin n) (Fin n) ℝ :=
      ((star (Matrix.IsHermitian.eigenvectorUnitary hA)) :
        Matrix (Fin n) (Fin n) ℝ) with hV_def
    -- Use noncommutative associativity to reshape:
    -- (U·D·V)·(U·D·V) = U·D·(V·U)·D·V.
    have h_assoc : (U * D * V) * (U * D * V) = U * D * (V * U) * D * V := by
      simp [Matrix.mul_assoc]
    rw [h_assoc]
    -- Now reduce V * U = star U * U = 1.
    have h_star_mul_self : V * U = 1 := by
      simpa [hU_def, hV_def]
        using (Unitary.coe_star_mul_self (Matrix.IsHermitian.eigenvectorUnitary hA))
    rw [h_star_mul_self, Matrix.mul_one]
    -- Goal: trace (U * D * D * V) = ∑ ...
    -- Reduce trace (U * D * D * V) directly by manipulating the whole expression.
    -- Step: trace (U * D * D * V) = trace (D * D * V * U) [trace_mul_cycle]
    --     = trace (D * D * (V * U)) [associativity]
    --     = trace (D * D * 1) [h_star_mul_self]
    --     = trace (D * D)
    --     = trace (diagonal (λ * λ)) [diagonal_mul_diagonal]
    --     = ∑ λᵢ² [trace_diagonal].
    -- Use a `calc`-like reduction via `show` + `simp` for cleanliness.
    have h_lhs_reduce : (U * D * D * V).trace =
        (D * D).trace := by
      calc (U * D * D * V).trace
          = ((U * D * D) * V).trace := by rfl
        _ = (V * (U * D * D)).trace := by rw [Matrix.trace_mul_comm]
        _ = ((V * U) * D * D).trace := by rw [show V * (U * D * D) = (V * U) * D * D from by
                                                simp [Matrix.mul_assoc]]
        _ = (1 * D * D).trace := by rw [h_star_mul_self]
        _ = (D * D).trace := by rw [Matrix.one_mul]
    rw [h_lhs_reduce, hD_def, Matrix.diagonal_mul_diagonal, Matrix.trace_diagonal]
    -- Goal: ∑ i, (RCLike.ofReal ∘ hA.eigenvalues) i * (RCLike.ofReal ∘ hA.eigenvalues) i =
    --       ∑ i, (hA.eigenvalues i) ^ 2
    apply Finset.sum_congr rfl
    intro i _
    -- (RCLike.ofReal ∘ hA.eigenvalues) i = hA.eigenvalues i for 𝕜 = ℝ.
    show (RCLike.ofReal ∘ hA.eigenvalues) i * (RCLike.ofReal ∘ hA.eigenvalues) i =
         (hA.eigenvalues i) ^ 2
    show (hA.eigenvalues i : ℝ) * (hA.eigenvalues i : ℝ) = (hA.eigenvalues i) ^ 2
    ring
  -- Step 2. Bridge from `eigenvalues` (over Fin n) to `eigenvalues₀`
  -- (over Fin (Fintype.card (Fin n))) via the canonical bijection.
  rw [h_trace_eq]
  set e : Fin n ≃ Fin (Fintype.card (Fin n)) :=
    (Fintype.equivOfCardEq (Fintype.card_fin _)).symm with he_def
  symm
  refine (Fintype.sum_equiv e _ _ ?_).symm
  intro i
  -- Goal: (hA.eigenvalues₀ (e i)) ^ 2 = (hA.eigenvalues i) ^ 2
  show (hA.eigenvalues₀ ((Fintype.equivOfCardEq (Fintype.card_fin _)).symm i)) ^ 2 =
       (hA.eigenvalues i) ^ 2
  rfl

/-- Trace-of-square continuity on the Hermitian subtype.

    Auxiliary: `(p : { H // H.IsHermitian }) ↦ trace (p.1 * p.1)` is
    continuous. Pulled back through subtype projection from
    `Continuous.matrix_mul` and `Continuous.matrix_trace`. -/
private lemma continuous_trace_sq_hermitian_subtype (n : ℕ) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      (p.1 * p.1).trace) :=
  Continuous.matrix_trace (Continuous.matrix_mul continuous_subtype_val
    continuous_subtype_val)

/-- Continuity of the second elementary symmetric polynomial of the
    `eigenvalues₀` of a Hermitian matrix, in the matrix entries.

    Specifically, the function
    `e₂(p) := (trace p.1)² − trace (p.1 * p.1)` is continuous (via
    Mathlib's `Continuous.matrix_trace`/`Continuous.matrix_mul`). By the
    Newton-Girard identity `2 · e₂(λ) = (∑λ)² − ∑λ²` with the spectral
    identity `trace(A²) = ∑λᵢ²` (Lemma `trace_sq_eq_sum_sq_eigenvalues₀`),
    this equals `2 · ∑_{i<j} λᵢ λⱼ` evaluated at the matrix's eigenvalues.
    The factor of 2 is left in to avoid division (we work with the
    "twice-e₂" form throughout). -/
private lemma continuous_twice_e2_hermitian_subtype (n : ℕ) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      (p.1.trace) ^ 2 - (p.1 * p.1).trace) := by
  have h_trace : Continuous
      (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        p.1.trace) :=
    continuous_trace_hermitian_subtype n
  have h_trace_sq := continuous_trace_sq_hermitian_subtype n
  exact (h_trace.pow 2).sub h_trace_sq

/-! ## Mid-index continuity for n = 4 via Vieta + quadratic formula -/

/-- For `n = 4`, the SUM of the two middle eigenvalues `λ₁ + λ₂` is
    continuous in matrix entries.

    Direct corollary of `hermitian_middle_eigenvalues_sum_continuous`
    specialized at `n = 4`: the sum equals `trace − λ₀ − λ₃`, which is a
    continuous combination of trace, largest, and smallest. -/
theorem hermitian_n4_middle_pair_sum_continuous :
    Continuous (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
      p.1.trace
        - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
        - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) :=
  hermitian_middle_eigenvalues_sum_continuous (by omega : (2 : ℕ) ≤ 4)

/-- Bridging identity: for a Hermitian `4 × 4` real matrix, the doubled
    elementary symmetric polynomial `2 · e₂(λ) = (trace)² − trace(A²)`
    decomposes via Vieta as
    `2 · (λ₀ + λ₃)(λ₁ + λ₂) + 2 · λ₀ λ₃ + 2 · λ₁ λ₂`,
    so
    `2 · λ₁ λ₂ = (trace)² − trace(A²) − 2 · (λ₀ + λ₃)(λ₁ + λ₂) − 2 · λ₀ λ₃`.

    All four right-hand side terms are continuous functions of matrix
    entries (trace via `Continuous.matrix_trace`; `λ₀, λ₃` via the s345
    and s344 sub-lemmas; products via `Continuous.mul`; `λ₁ + λ₂` via
    `hermitian_n4_middle_pair_sum_continuous`). Hence `2 · λ₁ λ₂` is
    continuous, and dividing by 2 gives `λ₁ λ₂` continuous. -/
theorem hermitian_n4_middle_pair_product_continuous :
    Continuous (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨1, by rw [Fintype.card_fin]; omega⟩ *
      p.2.eigenvalues₀ ⟨2, by rw [Fintype.card_fin]; omega⟩) := by
  -- Build the candidate continuous expression: `((trace² - trace(A²)) -
  -- 2(λ₀ + λ₃)(λ₁ + λ₂) - 2·λ₀·λ₃) / 2`.
  -- All ingredients are continuous (s344/s345/Newton-Girard).
  have h_largest : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩) :=
    hermitian_largest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 4)
  have h_smallest : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) :=
    hermitian_smallest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 4)
  have h_pair_sum : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        p.1.trace
          - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
          - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) :=
    hermitian_n4_middle_pair_sum_continuous
  have h_twice_e2 := continuous_twice_e2_hermitian_subtype 4
  -- Continuous combinator: 2 · λ₁ · λ₂ =
  --   (trace² - trace(A²)) - 2(λ₀+λ₃)(λ₁+λ₂) - 2·λ₀·λ₃
  -- so λ₁·λ₂ = ((trace² - trace(A²)) - 2(λ₀+λ₃)(λ₁+λ₂) - 2·λ₀·λ₃) / 2.
  -- Build the candidate continuous expression directly.
  have h_combined : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        ((p.1.trace) ^ 2 - (p.1 * p.1).trace
          - 2 * ((p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩) +
            (p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩)) *
            (p.1.trace
              - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
              - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩)
          - 2 * (p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩) *
            (p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩)) / 2) := by
    apply Continuous.div_const
    apply Continuous.sub
    · apply Continuous.sub
      · exact h_twice_e2
      · exact (continuous_const.mul (h_largest.add h_smallest)).mul h_pair_sum
    · exact (continuous_const.mul h_largest).mul h_smallest
  -- Now show this continuous combinator equals λ₁ · λ₂ pointwise.
  apply h_combined.congr
  intro p
  -- Goal: ((trace² − trace(A²)) − 2(λ₀+λ₃)(λ₁+λ₂) − 2·λ₀·λ₃) / 2 = λ₁·λ₂.
  -- Use the spectral identities trace = ∑λᵢ and trace(A²) = ∑λᵢ²,
  -- expand via Fin.sum_univ_four, and reduce algebraically.
  have h_trace_sum := trace_eq_sum_eigenvalues₀ p.1 p.2
  have h_trace_sq_sum := trace_sq_eq_sum_sq_eigenvalues₀ p.1 p.2
  -- Canonical Fin elements. `Fintype.card (Fin 4) = 4`.
  set i0 : Fin (Fintype.card (Fin 4)) := ⟨0, by rw [Fintype.card_fin]; omega⟩
  set i1 : Fin (Fintype.card (Fin 4)) := ⟨1, by rw [Fintype.card_fin]; omega⟩
  set i2 : Fin (Fintype.card (Fin 4)) := ⟨2, by rw [Fintype.card_fin]; omega⟩
  set i3 : Fin (Fintype.card (Fin 4)) := ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩
  -- Expand the Fin-(card 4) sums into 4-summand explicit sums.
  have h_expand : ∀ (f : Fin (Fintype.card (Fin 4)) → ℝ),
      ∑ i : Fin (Fintype.card (Fin 4)), f i = f i0 + f i1 + f i2 + f i3 := by
    intro f
    show ∑ i : Fin 4, f i = _
    rw [Fin.sum_univ_four]
    -- The literal Fin 4 elements `0, 1, 2, 3` match `i0, i1, i2, i3` modulo `Fin.ext rfl`.
    congr 1
  rw [h_expand] at h_trace_sum h_trace_sq_sum
  -- h_trace_sum : trace = λ₀ + λ₁ + λ₂ + λ₃
  -- h_trace_sq_sum : trace(A²) = λ₀² + λ₁² + λ₂² + λ₃²
  -- We need: ((trace² − trace(A²)) − 2(λ₀+λ₃)(λ₁+λ₂) − 2·λ₀·λ₃) / 2 = λ₁·λ₂
  -- Let s := λ₀ + λ₁ + λ₂ + λ₃, q := λ₀² + λ₁² + λ₂² + λ₃².
  -- Then s² − q = 2(λ₀λ₁ + λ₀λ₂ + λ₀λ₃ + λ₁λ₂ + λ₁λ₃ + λ₂λ₃) = 2·e₂.
  -- And e₂ = (λ₀+λ₃)(λ₁+λ₂) + λ₀λ₃ + λ₁λ₂.
  -- So 2·e₂ − 2(λ₀+λ₃)(λ₁+λ₂) − 2·λ₀·λ₃ = 2·λ₁·λ₂.
  -- Final: λ₁·λ₂ = (2·e₂ − 2(λ₀+λ₃)(λ₁+λ₂) − 2·λ₀·λ₃) / 2.
  set t : ℝ := p.1.trace
  set u : ℝ := (p.1 * p.1).trace
  set l0 : ℝ := p.2.eigenvalues₀ i0
  set l1 : ℝ := p.2.eigenvalues₀ i1
  set l2 : ℝ := p.2.eigenvalues₀ i2
  set l3 : ℝ := p.2.eigenvalues₀ i3
  -- h_trace_sum : t = l0 + l1 + l2 + l3
  -- h_trace_sq_sum : u = l0² + l1² + l2² + l3²
  -- Goal: ((t² - u) - 2*(l0 + l3)*(t - l0 - l3) - 2*l0*l3) / 2 = l1 * l2
  -- After substituting t and u, this is a polynomial identity.
  rw [h_trace_sum, h_trace_sq_sum]
  ring

/-- For `n = 4` and `k = 1` (the second-largest eigenvalue), the mid-index
    slice of `hermitian_eigenvalues₀_continuous` is provable via Vieta +
    quadratic formula: `λ₁` is the larger root of `x² − sx + p = 0` where
    `s = λ₁ + λ₂` and `p = λ₁ · λ₂` are continuous (the s346 iter-12
    `hermitian_n4_middle_pair_*_continuous` lemmas), and the quadratic
    formula `λ₁ = (s + √(s² − 4p)) / 2` is continuous via
    `Real.continuous_sqrt`.

    The discriminant `s² − 4p = (λ₁ − λ₂)² ≥ 0` is automatically
    nonnegative because the two middle eigenvalues are real. -/
theorem hermitian_eigenvalues₀_continuous_n4_k1 :
    Continuous (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨1, by rw [Fintype.card_fin]; omega⟩) := by
  -- Continuous building blocks: pair sum `s := λ₁ + λ₂`, pair product
  -- `p_prod := λ₁ · λ₂`, discriminant `s² − 4·p_prod`.
  have h_pair_sum := hermitian_n4_middle_pair_sum_continuous
  have h_pair_prod := hermitian_n4_middle_pair_product_continuous
  -- Build candidate (s + √(s² − 4p)) / 2 as a continuous function.
  have h_candidate : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        ((p.1.trace
            - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
            - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) +
          Real.sqrt
            ((p.1.trace
                - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
                - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) ^ 2 -
              4 * (p.2.eigenvalues₀ ⟨1, by rw [Fintype.card_fin]; omega⟩ *
                p.2.eigenvalues₀ ⟨2, by rw [Fintype.card_fin]; omega⟩))) / 2) := by
    apply Continuous.div_const
    refine Continuous.add h_pair_sum ?_
    apply Real.continuous_sqrt.comp
    refine Continuous.sub (h_pair_sum.pow 2) ?_
    exact continuous_const.mul h_pair_prod
  apply h_candidate.congr
  intro p
  -- Goal: ((s + √(s² − 4·p_prod)) / 2 = λ₁
  -- where s = trace − λ₀ − λ₃ = λ₁ + λ₂, p_prod = λ₁·λ₂.
  -- Algebraic identity: λ₁ = (s + |λ₁ − λ₂|) / 2 since λ₁ ≥ λ₂.
  -- And √(s² − 4·p_prod) = √((λ₁ − λ₂)²) = |λ₁ − λ₂| = λ₁ − λ₂ ≥ 0.
  -- Set up named values for clarity.
  set i0 : Fin (Fintype.card (Fin 4)) := ⟨0, by rw [Fintype.card_fin]; omega⟩
  set i1 : Fin (Fintype.card (Fin 4)) := ⟨1, by rw [Fintype.card_fin]; omega⟩
  set i2 : Fin (Fintype.card (Fin 4)) := ⟨2, by rw [Fintype.card_fin]; omega⟩
  set i3 : Fin (Fintype.card (Fin 4)) := ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩
  set l0 : ℝ := p.2.eigenvalues₀ i0
  set l1 : ℝ := p.2.eigenvalues₀ i1
  set l2 : ℝ := p.2.eigenvalues₀ i2
  set l3 : ℝ := p.2.eigenvalues₀ i3
  -- Sum identity: trace = l0 + l1 + l2 + l3.
  have h_trace_sum := trace_eq_sum_eigenvalues₀ p.1 p.2
  have h_expand : ∀ (f : Fin (Fintype.card (Fin 4)) → ℝ),
      ∑ i : Fin (Fintype.card (Fin 4)), f i = f i0 + f i1 + f i2 + f i3 := by
    intro f
    show ∑ i : Fin 4, f i = _
    rw [Fin.sum_univ_four]
    congr 1
  rw [h_expand] at h_trace_sum
  -- h_trace_sum : trace = l0 + l1 + l2 + l3
  -- Goal: ((trace - l0 - l3) + √((trace - l0 - l3)^2 - 4 * (l1 * l2))) / 2 = l1
  -- Substitute trace = l0 + l1 + l2 + l3:
  -- trace - l0 - l3 = l1 + l2
  -- (l1 + l2)^2 - 4 l1 l2 = (l1 - l2)^2
  -- √((l1-l2)²) = |l1 - l2| = l1 - l2 since l1 ≥ l2 (antitone).
  -- So ((l1+l2) + (l1-l2)) / 2 = l1.
  have h_anti : l2 ≤ l1 := by
    apply p.2.eigenvalues₀_antitone
    -- Goal: i1 ≤ i2 in Fin index order, i.e., i1.val ≤ i2.val.
    show (1 : ℕ) ≤ 2
    omega
  have h_disc_eq : (p.1.trace - l0 - l3) ^ 2 - 4 * (l1 * l2) = (l1 - l2) ^ 2 := by
    rw [h_trace_sum]
    ring
  rw [h_disc_eq]
  -- Goal: ((trace - l0 - l3) + √((l1 - l2)²)) / 2 = l1
  rw [Real.sqrt_sq (sub_nonneg.mpr h_anti)]
  -- Goal: ((trace - l0 - l3) + (l1 - l2)) / 2 = l1
  rw [h_trace_sum]
  ring

/-- For `n = 4` and `k = 2` (the second-smallest eigenvalue), the mid-index
    slice of `hermitian_eigenvalues₀_continuous` is provable via Vieta +
    quadratic formula. Mirror of `hermitian_eigenvalues₀_continuous_n4_k1`,
    using the smaller root `(s − √Δ)/2`. -/
theorem hermitian_eigenvalues₀_continuous_n4_k2 :
    Continuous (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ ⟨2, by rw [Fintype.card_fin]; omega⟩) := by
  have h_pair_sum := hermitian_n4_middle_pair_sum_continuous
  have h_pair_prod := hermitian_n4_middle_pair_product_continuous
  -- Build candidate (s − √(s² − 4p)) / 2 as a continuous function.
  have h_candidate : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        ((p.1.trace
            - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
            - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) -
          Real.sqrt
            ((p.1.trace
                - p.2.eigenvalues₀ ⟨0, by rw [Fintype.card_fin]; omega⟩
                - p.2.eigenvalues₀ ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩) ^ 2 -
              4 * (p.2.eigenvalues₀ ⟨1, by rw [Fintype.card_fin]; omega⟩ *
                p.2.eigenvalues₀ ⟨2, by rw [Fintype.card_fin]; omega⟩))) / 2) := by
    apply Continuous.div_const
    refine Continuous.sub h_pair_sum ?_
    apply Real.continuous_sqrt.comp
    refine Continuous.sub (h_pair_sum.pow 2) ?_
    exact continuous_const.mul h_pair_prod
  apply h_candidate.congr
  intro p
  -- Goal: ((trace - l0 - l3) - √(...)) / 2 = l2
  set i0 : Fin (Fintype.card (Fin 4)) := ⟨0, by rw [Fintype.card_fin]; omega⟩
  set i1 : Fin (Fintype.card (Fin 4)) := ⟨1, by rw [Fintype.card_fin]; omega⟩
  set i2 : Fin (Fintype.card (Fin 4)) := ⟨2, by rw [Fintype.card_fin]; omega⟩
  set i3 : Fin (Fintype.card (Fin 4)) := ⟨4 - 1, by rw [Fintype.card_fin]; omega⟩
  set l0 : ℝ := p.2.eigenvalues₀ i0
  set l1 : ℝ := p.2.eigenvalues₀ i1
  set l2 : ℝ := p.2.eigenvalues₀ i2
  set l3 : ℝ := p.2.eigenvalues₀ i3
  have h_trace_sum := trace_eq_sum_eigenvalues₀ p.1 p.2
  have h_expand : ∀ (f : Fin (Fintype.card (Fin 4)) → ℝ),
      ∑ i : Fin (Fintype.card (Fin 4)), f i = f i0 + f i1 + f i2 + f i3 := by
    intro f
    show ∑ i : Fin 4, f i = _
    rw [Fin.sum_univ_four]
    congr 1
  rw [h_expand] at h_trace_sum
  have h_anti : l2 ≤ l1 := by
    apply p.2.eigenvalues₀_antitone
    show (1 : ℕ) ≤ 2
    omega
  have h_disc_eq : (p.1.trace - l0 - l3) ^ 2 - 4 * (l1 * l2) = (l1 - l2) ^ 2 := by
    rw [h_trace_sum]
    ring
  rw [h_disc_eq, Real.sqrt_sq (sub_nonneg.mpr h_anti), h_trace_sum]
  ring

/-! ## Spectral-gap continuity for `n = 3`, unconditionally

For `n = 3`, `spectralGapMatrix_continuous_split` consumes
`eigenvalues₀ ⟨n − 2, _⟩ = eigenvalues₀ ⟨1, _⟩` and
`eigenvalues₀ ⟨n − 1, _⟩ = eigenvalues₀ ⟨2, _⟩`. With session 346's
`hermitian_eigenvalues₀_continuous_n3_middle` (the ⟨1⟩ slice via trace
decomposition) and session 344's `hermitian_smallest_eigenvalue_continuous`
(the ⟨n − 1⟩ slice via Courant-Fischer min-max for the smallest), both
hypotheses are discharged sorry-free. The result is the first
`n`-specific full-band closure of `spectralGapMatrix_continuous` without
`hermitian_eigenvalues₀_continuous` (then a Mathlib-debt axiom, a theorem
since session 919).
-/

/-- The spectral-gap continuity for `n = 3` Hermitian matrices, unconditionally.

    Composes `spectralGapMatrix_continuous_split 3 (by omega)` with the
    s346 mid-index slice (`hermitian_eigenvalues₀_continuous_n3_middle`)
    and the s344 smallest-eigenvalue slice
    (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps, and
    independent of `hermitian_eigenvalues₀_continuous` (an axiom until
    session 919). -/
theorem spectralGapMatrix_n3_continuous_unconditional :
    Continuous (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  -- The n=3 ⟨n-2, _⟩ slice = ⟨1, _⟩ via the s346 trace-decomposition lemma.
  have h_eig_1 : Continuous
      (fun (p : { H : Matrix (Fin 3) (Fin 3) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨3 - 2, by rw [Fintype.card_fin]; omega⟩) := by
    -- ⟨3 - 2, _⟩ = ⟨1, _⟩ as Fin (Fintype.card (Fin 3)) elements.
    convert hermitian_eigenvalues₀_continuous_n3_middle using 2
  -- The n=3 ⟨n-1, _⟩ slice = ⟨2, _⟩ via the s344 smallest-eigenvalue lemma.
  have h_eig_2 := hermitian_smallest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 3)
  -- Compose via spectralGapMatrix_continuous_split.
  exact spectralGapMatrix_continuous_split 3 (by omega) h_eig_1 h_eig_2

/-- The spectral-gap continuity for `n = 4` Hermitian matrices, unconditionally.

    Composes `spectralGapMatrix_continuous_split 4 (by omega)` with the
    s346 iter-12 mid-index slice (`hermitian_eigenvalues₀_continuous_n4_k2`,
    via Newton-Girard + quadratic formula) and the s344 smallest-eigenvalue
    slice (`hermitian_smallest_eigenvalue_continuous`). Pure-kernel deps, and
    independent of `hermitian_eigenvalues₀_continuous` (an axiom until
    session 919). -/
theorem spectralGapMatrix_n4_continuous_unconditional :
    Continuous (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  -- The n=4 ⟨n-2, _⟩ slice = ⟨2, _⟩ via the s346 iter-12 lemma.
  have h_eig_2 : Continuous
      (fun (p : { H : Matrix (Fin 4) (Fin 4) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨4 - 2, by rw [Fintype.card_fin]; omega⟩) := by
    convert hermitian_eigenvalues₀_continuous_n4_k2 using 2
  -- The n=4 ⟨n-1, _⟩ slice = ⟨3, _⟩ via the s344 smallest-eigenvalue lemma.
  have h_eig_3 := hermitian_smallest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 4)
  exact spectralGapMatrix_continuous_split 4 (by omega) h_eig_2 h_eig_3

/-- The spectral-gap continuity for `n = 2` Hermitian matrices, unconditionally.

    For `n = 2` the spectral gap is `eigenvalues₀ ⟨0, _⟩ - eigenvalues₀ ⟨1, _⟩`,
    i.e. the *largest* minus the *smallest* eigenvalue (since `eigenvalues₀`
    is antitone and there are only two indices). Both endpoints are now
    proven sorry-free:

    * `⟨n-2, _⟩ = ⟨0, _⟩` via session 345's `hermitian_largest_eigenvalue_continuous`
    * `⟨n-1, _⟩ = ⟨1, _⟩` via session 344's `hermitian_smallest_eigenvalue_continuous`

    Pure-kernel deps, and independent of
    `hermitian_eigenvalues₀_continuous` (an axiom until session 919). -/
theorem spectralGapMatrix_n2_continuous_unconditional :
    Continuous (fun (p : { H : Matrix (Fin 2) (Fin 2) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  -- The n=2 ⟨n-2, _⟩ slice = ⟨0, _⟩ via the s345 largest-eigenvalue lemma.
  have h_eig_0 : Continuous
      (fun (p : { H : Matrix (Fin 2) (Fin 2) ℝ // H.IsHermitian }) =>
        p.2.eigenvalues₀ ⟨2 - 2, by rw [Fintype.card_fin]; omega⟩) := by
    convert hermitian_largest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 2) using 2
  -- The n=2 ⟨n-1, _⟩ slice = ⟨1, _⟩ via the s344 smallest-eigenvalue lemma.
  have h_eig_1 := hermitian_smallest_eigenvalue_continuous (by omega : (1 : ℕ) ≤ 2)
  exact spectralGapMatrix_continuous_split 2 (by omega) h_eig_0 h_eig_1

/-! ## Symmetrization

The entry-wise symmetrization of a square real matrix.
-/

/-- The entry-wise symmetrization of a real square matrix:
    `(symmetrize M) i j := (M i j + M j i) / 2`.

    This produces a Hermitian (symmetric) matrix that agrees with `M`
    when `M` is already Hermitian. -/
noncomputable def symmetrizeMatrix {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  fun i j => (M i j + M j i) / 2

/-- Symmetrization produces a Hermitian matrix. -/
lemma symmetrizeMatrix_isHermitian {n : ℕ} (M : Matrix (Fin n) (Fin n) ℝ) :
    (symmetrizeMatrix M).IsHermitian := by
  -- `A.IsHermitian` unfolds to `Aᴴ = A`.
  -- Over ℝ, `Aᴴ i j = star (A j i) = A j i`.
  -- `(symmetrize M) j i = (M j i + M i j) / 2 = (M i j + M j i) / 2 = (symmetrize M) i j`.
  funext i j
  show star ((symmetrizeMatrix M) j i) = (symmetrizeMatrix M) i j
  unfold symmetrizeMatrix
  show star ((M j i + M i j) / 2) = (M i j + M j i) / 2
  rw [star_trivial]
  ring

/-- Symmetrization is the identity on Hermitian matrices. -/
lemma symmetrizeMatrix_of_isHermitian {n : ℕ} {H : Matrix (Fin n) (Fin n) ℝ}
    (hH : H.IsHermitian) : symmetrizeMatrix H = H := by
  -- For real Hermitian H: `H j i = H i j`, so `(symmetrize H) i j = (H i j + H i j) / 2 = H i j`.
  funext i j
  have hji : H j i = H i j := by
    have := hH.apply i j   -- `star (H j i) = H i j` → for ℝ, `H j i = H i j`.
    simpa [star_trivial] using this
  unfold symmetrizeMatrix
  rw [hji]
  ring

/-- Symmetrization is continuous in the matrix entries. -/
lemma continuous_symmetrizeMatrix (n : ℕ) :
    Continuous (fun M : Matrix (Fin n) (Fin n) ℝ => symmetrizeMatrix M) := by
  apply continuous_matrix
  intro i j
  unfold symmetrizeMatrix
  exact ((continuous_apply_apply i j).add (continuous_apply_apply j i)).div_const 2

/-! ## Unflatten: inverse of flattenMatrix -/

/-- Unflatten a vector to a matrix — inverse of `flattenMatrix`. -/
def unflattenMatrix {n : ℕ} (v : Fin (n * n) → ℝ) :
    Matrix (Fin n) (Fin n) ℝ :=
  fun i j => v (finProdFinEquiv ⟨i, j⟩)

/-- Unflatten ∘ flatten = id. -/
lemma unflattenMatrix_flattenMatrix {n : ℕ} (H : Matrix (Fin n) (Fin n) ℝ) :
    unflattenMatrix (flattenMatrix H) = H := by
  funext i j
  unfold unflattenMatrix flattenMatrix
  simp [Equiv.symm_apply_apply]

/-- Unflatten is continuous. -/
lemma continuous_unflattenMatrix (n : ℕ) :
    Continuous (fun v : Fin (n * n) → ℝ => unflattenMatrix (n := n) v) := by
  apply continuous_matrix
  intro i j
  exact continuous_apply _

/-! ## The continuous extension of the spectral gap -/

/-- Target function: the spectral gap of the symmetrized unflatten.

    `gapExtended v := spectralGapMatrix (symmetrize (unflatten v)) (...)`.
    This is continuous in `v` (by composition) and agrees with
    `spectralGapMatrix H` on Hermitian `H = unflatten v`. -/
noncomputable def gapExtended (n : ℕ) (v : Fin (n * n) → ℝ) : Fin 1 → ℝ :=
  fun _ =>
    spectralGapMatrix (symmetrizeMatrix (unflattenMatrix v))
      (symmetrizeMatrix_isHermitian _)

/-- The Hermitian-subtype lift of `symmetrize ∘ unflatten`. -/
noncomputable def symmUnflatSubtype (n : ℕ)
    (v : Fin (n * n) → ℝ) :
    { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } :=
  ⟨symmetrizeMatrix (unflattenMatrix v),
   symmetrizeMatrix_isHermitian (unflattenMatrix v)⟩

lemma continuous_symmUnflatSubtype (n : ℕ) :
    Continuous (symmUnflatSubtype n) := by
  unfold symmUnflatSubtype
  exact ((continuous_symmetrizeMatrix n).comp
    (continuous_unflattenMatrix n)).subtype_mk _

/-- The scalar version of `gapExtended`: just the ℝ-valued spectral gap
    of the symmetrized unflatten. -/
noncomputable def gapExtendedScalar (n : ℕ) (v : Fin (n * n) → ℝ) : ℝ :=
  spectralGapMatrix (symmUnflatSubtype n v).1 (symmUnflatSubtype n v).2

lemma continuous_gapExtendedScalar (n : ℕ) : Continuous (gapExtendedScalar n) := by
  -- Migrated session 347: use `spectralGapMatrix_continuous_split` instead of
  -- the full `∀ k` form. Discharges the `n-1` (smallest) slice via the proven
  -- `hermitian_smallest_eigenvalue_continuous` (s344). The `n-2` (mid-index)
  -- slice comes from `hermitian_eigenvalues₀_continuous`, a Mathlib-debt
  -- axiom from s250 and a theorem since s919, so this lemma is pure-kernel.
  -- For `n ≤ 1` the gap is constantly 0.
  by_cases hn : 2 ≤ n
  · have h_eig_n_minus_2 := hermitian_eigenvalues₀_continuous n
      ⟨n - 2, by rw [Fintype.card_fin]; omega⟩
    have h_eig_n_minus_1 := hermitian_smallest_eigenvalue_continuous (by omega : 1 ≤ n)
    have h_weyl :=
      spectralGapMatrix_continuous_split n hn h_eig_n_minus_2 h_eig_n_minus_1
    exact h_weyl.comp (continuous_symmUnflatSubtype n)
  · -- `2 ≤ n` false: `spectralGapMatrix` returns 0 by definition.
    have h_const : gapExtendedScalar n = fun _ => 0 := by
      ext v
      unfold gapExtendedScalar
      simp only [spectralGapMatrix, hn, ↓reduceDIte]
    rw [h_const]
    exact continuous_const

/-- `gapExtended` is continuous. -/
lemma continuous_gapExtended (n : ℕ) : Continuous (gapExtended n) := by
  -- Migrated session 347: same shrinkage as `continuous_gapExtendedScalar`.
  apply continuous_pi
  intro _
  by_cases hn : 2 ≤ n
  · have h_eig_n_minus_2 := hermitian_eigenvalues₀_continuous n
      ⟨n - 2, by rw [Fintype.card_fin]; omega⟩
    have h_eig_n_minus_1 := hermitian_smallest_eigenvalue_continuous (by omega : 1 ≤ n)
    have h_weyl :
        Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
          spectralGapMatrix p.1 p.2) :=
      spectralGapMatrix_continuous_split n hn h_eig_n_minus_2 h_eig_n_minus_1
    have h_map :
        Continuous (fun v : Fin (n * n) → ℝ => symmUnflatSubtype n v) :=
      continuous_symmUnflatSubtype n
    have := h_weyl.comp h_map
    exact this
  · -- `2 ≤ n` false: each component of `gapExtended n v` is `0`.
    have h_const : (fun v : Fin (n * n) → ℝ =>
        spectralGapMatrix (symmUnflatSubtype n v).1 (symmUnflatSubtype n v).2) =
        fun _ => 0 := by
      ext v
      simp only [spectralGapMatrix, hn, ↓reduceDIte]
    rw [show (fun v : Fin (n * n) → ℝ => gapExtended n v _) =
          fun v => spectralGapMatrix (symmUnflatSubtype n v).1
            (symmUnflatSubtype n v).2 from rfl, h_const]
    exact continuous_const

/-! ## Active-surface shrinkage: small-n case-split (session 346 iter 13)

The original `continuous_gapExtended` and `continuous_gapExtendedScalar`
above are universally quantified over `n` and discharge the
`spectralGapMatrix_continuous` `∀ k` hypothesis with
`hermitian_eigenvalues₀_continuous`, which was a Mathlib-debt axiom when
this section was written. For `n ∈ {0, 1, 2, 3, 4}`
the axiom was structurally redundant — the relevant continuity is
provable via the iter-11/12 trace-decomposition + Newton-Girard +
quadratic-formula proofs combined with the s344/s345 endpoint
eigenvalue lemmas.

Below we add **case-split companions** that dispatch through the
proven small-n unconditional theorems for `n ≤ 4`, and either fall
back to the original consumers (then axiom-using) for `n ≥ 5` or restrict
the statement entirely to `n ≤ 4`. The `_for_n_le_4` versions are
**axiom-free for the practical use cases** of 1×1 to 4×4 matrices —
this is the active-surface shrinkage payload (axiom count
unchanged at 0; downstream pure-kernel consumer count significantly
positive).

Path A approach (non-breaking): keep `continuous_gapExtended` and
`continuous_gapExtendedScalar` intact, add new theorems alongside.
Existing API preserved.

**Session 919.** `hermitian_eigenvalues₀_continuous` is now a theorem
(Weyl's perturbation inequality, at the top of this file), so the original
consumers and the `n ≥ 5` branch below are pure-kernel as well. The
`_for_n_le_4` companions remain as the elementary route (trace,
Newton–Girard and the quadratic formula, no inertia argument).
-/

/-- Spectral-gap continuity, dispatched through proven small-n unconditional
    theorems for `n ≤ 4`. **Axiom-free** — does not consume
    `hermitian_eigenvalues₀_continuous`.

    For `n ∈ {0, 1}` the spectral gap is constantly `0`, so trivially
    continuous. For `n = 2` uses
    `spectralGapMatrix_n2_continuous_unconditional` (s346 iter 13). For
    `n = 3` uses `spectralGapMatrix_n3_continuous_unconditional`
    (s346 iter 11). For `n = 4` uses
    `spectralGapMatrix_n4_continuous_unconditional` (s346 iter 12).

    Companion to `spectralGapMatrix_continuous`, which takes eigenvalue
    continuity for general `n` as a hypothesis (discharged by
    `hermitian_eigenvalues₀_continuous`, a theorem since session 919).
    The `_le_4` restriction is the reach of the elementary slice proofs;
    the general case is `spectralGapMatrix_continuous_unconditional`. -/
theorem spectralGapMatrix_continuous_for_n_le_4 (n : ℕ) (hn : n ≤ 4) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  -- Case-split on `n` using `interval_cases`-style enumeration.
  match n, hn with
  | 0, _ =>
    -- `n = 0`: spectralGapMatrix returns 0 (since `¬ 2 ≤ 0`), constant continuous.
    have : (fun (p : { H : Matrix (Fin 0) (Fin 0) ℝ // H.IsHermitian }) =>
        spectralGapMatrix p.1 p.2) = fun _ => 0 := by
      ext p
      simp only [spectralGapMatrix, show ¬ (2 ≤ 0) from by omega, ↓reduceDIte]
    rw [this]
    exact continuous_const
  | 1, _ =>
    -- `n = 1`: spectralGapMatrix returns 0 (since `¬ 2 ≤ 1`), constant continuous.
    have : (fun (p : { H : Matrix (Fin 1) (Fin 1) ℝ // H.IsHermitian }) =>
        spectralGapMatrix p.1 p.2) = fun _ => 0 := by
      ext p
      simp only [spectralGapMatrix, show ¬ (2 ≤ 1) from by omega, ↓reduceDIte]
    rw [this]
    exact continuous_const
  | 2, _ =>
    exact spectralGapMatrix_n2_continuous_unconditional
  | 3, _ =>
    exact spectralGapMatrix_n3_continuous_unconditional
  | 4, _ =>
    exact spectralGapMatrix_n4_continuous_unconditional

/-- The scalar version of `gapExtended` is continuous, restricted to `n ≤ 4`,
    **axiom-free**.

    Companion to `continuous_gapExtendedScalar` (which consumes
    `hermitian_eigenvalues₀_continuous`, an axiom until session 919). For `n ≤ 4`,
    dispatches through `spectralGapMatrix_continuous_for_n_le_4`. -/
theorem continuous_gapExtendedScalar_for_n_le_4 (n : ℕ) (hn : n ≤ 4) :
    Continuous (gapExtendedScalar n) := by
  exact (spectralGapMatrix_continuous_for_n_le_4 n hn).comp
    (continuous_symmUnflatSubtype n)

/-- The vector version of `gapExtended` is continuous, restricted to `n ≤ 4`,
    **axiom-free**.

    Companion to `continuous_gapExtended` (which consumes
    `hermitian_eigenvalues₀_continuous`, an axiom until session 919). For `n ≤ 4`,
    dispatches through `spectralGapMatrix_continuous_for_n_le_4`. -/
theorem continuous_gapExtended_for_n_le_4 (n : ℕ) (hn : n ≤ 4) :
    Continuous (gapExtended n) := by
  apply continuous_pi
  intro _
  -- Mirror the original `continuous_gapExtended` shape: `have := … ; exact this`
  -- avoids the `isDefEq` heartbeat timeout that `exact h_weyl.comp h_map` triggers.
  have h_weyl :
      Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        spectralGapMatrix p.1 p.2) :=
    spectralGapMatrix_continuous_for_n_le_4 n hn
  have h_map :
      Continuous (fun v : Fin (n * n) → ℝ => symmUnflatSubtype n v) :=
    continuous_symmUnflatSubtype n
  have := h_weyl.comp h_map
  exact this

/-- Spectral-gap continuity, with `n` arbitrary. Case-splits on `n`:
    for `n ≤ 4` uses the proven unconditional theorems (pure-kernel
    deps); for `n ≥ 5` uses `spectralGapMatrix_continuous` with
    `hermitian_eigenvalues₀_continuous` (Weyl's perturbation inequality).

    Pure-kernel for every `n` since session 919, when that theorem replaced
    the Mathlib-debt axiom of the same name. Before then the `n ≥ 5` branch
    carried the axiom, and so did `#print axioms` of this theorem for every
    `n` (the closure counts both branches). -/
theorem spectralGapMatrix_continuous_unconditional (n : ℕ) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      spectralGapMatrix p.1 p.2) := by
  by_cases hn : n ≤ 4
  · exact spectralGapMatrix_continuous_for_n_le_4 n hn
  · -- n ≥ 5: the general Weyl continuity theorem (an axiom until s919).
    exact spectralGapMatrix_continuous n
      (fun k => hermitian_eigenvalues₀_continuous n k)

/-- The scalar `gapExtendedScalar` is continuous, with `n` arbitrary,
    via case-split on `n ≤ 4`. **Pure-kernel** (since session 919 also
    through the `n ≥ 5` branch). Companion to `continuous_gapExtendedScalar`
    above; same statement, refactored body. -/
theorem continuous_gapExtendedScalar_unconditional (n : ℕ) :
    Continuous (gapExtendedScalar n) := by
  exact (spectralGapMatrix_continuous_unconditional n).comp
    (continuous_symmUnflatSubtype n)

/-- The vector `gapExtended` is continuous, with `n` arbitrary,
    via case-split on `n ≤ 4`. **Pure-kernel** (since session 919 also
    through the `n ≥ 5` branch). Companion to `continuous_gapExtended`
    above; same statement, refactored body. -/
theorem continuous_gapExtended_unconditional (n : ℕ) :
    Continuous (gapExtended n) := by
  apply continuous_pi
  intro _
  -- Mirror the original `continuous_gapExtended` shape: `have := … ; exact this`
  -- avoids the `isDefEq` heartbeat timeout that `exact h_weyl.comp h_map` triggers.
  have h_weyl :
      Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
        spectralGapMatrix p.1 p.2) :=
    spectralGapMatrix_continuous_unconditional n
  have h_map :
      Continuous (fun v : Fin (n * n) → ℝ => symmUnflatSubtype n v) :=
    continuous_symmUnflatSubtype n
  have := h_weyl.comp h_map
  exact this

/-- Helper lemma: `spectralGapMatrix` is invariant under equal matrix inputs.

    This handles the dependent-argument issue: two different `IsHermitian`
    proofs of equal matrices yield equal spectral gaps by proof
    irrelevance. -/
lemma spectralGapMatrix_congr {n : ℕ}
    {H₁ H₂ : Matrix (Fin n) (Fin n) ℝ}
    (h_eq : H₁ = H₂) (hH₁ : H₁.IsHermitian) (hH₂ : H₂.IsHermitian) :
    spectralGapMatrix H₁ hH₁ = spectralGapMatrix H₂ hH₂ := by
  subst h_eq
  rfl

/-- On the Hermitian submanifold, `gapExtended` agrees with the spectral gap. -/
lemma gapExtended_of_isHermitian {n : ℕ}
    (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsHermitian) :
    gapExtended n (flattenMatrix H) 0 = spectralGapMatrix H hH := by
  unfold gapExtended
  -- We need:
  --   spectralGapMatrix (symmetrize (unflatten (flatten H))) (...)
  --     = spectralGapMatrix H hH
  -- The matrix argument equals H via:
  --   unflatten (flatten H) = H  (coordinate reindexing inverse)
  --   symmetrize H = H           (H is Hermitian)
  -- so use `spectralGapMatrix_congr` for the dependent substitution.
  apply spectralGapMatrix_congr
  rw [unflattenMatrix_flattenMatrix]
  exact symmetrizeMatrix_of_isHermitian hH

/-! ## Compact domain -/

/-- The closed cube `[-R, R]^(n*n)`. -/
def boundedCube (n : ℕ) (R : ℝ) : Set (Fin (n * n) → ℝ) :=
  Set.pi Set.univ (fun _ => Set.Icc (-R) R)

/-- The closed cube is compact (by Tychonoff). -/
lemma isCompact_boundedCube (n : ℕ) (R : ℝ) : IsCompact (boundedCube n R) :=
  isCompact_univ_pi (fun _ => isCompact_Icc)

/-- A flattened Hermitian matrix with bounded entries lies in the cube. -/
lemma flatten_mem_boundedCube {n : ℕ} (R : ℝ) (H : Matrix (Fin n) (Fin n) ℝ)
    (hHbd : ∀ i j, |H i j| ≤ R) :
    flattenMatrix H ∈ boundedCube n R := by
  intro k _
  unfold flattenMatrix
  constructor
  · -- -R ≤ H i j
    have := hHbd ((finProdFinEquiv.symm k).1) ((finProdFinEquiv.symm k).2)
    linarith [abs_le.mp this |>.1]
  · -- H i j ≤ R
    have := hHbd ((finProdFinEquiv.symm k).1) ((finProdFinEquiv.symm k).2)
    linarith [abs_le.mp this |>.2]

/-! ## Main theorem -/

/-- **UNCONDITIONAL neural gap detection extension.**

    For any `n ≥ 2`, `ε > 0`, and `R > 0`, there exists a ReLU MLP
    approximating the spectral gap function to within `ε` on the compact
    set of Hermitian matrices with entries bounded by `R`.

    Proof composes:
    * the multivariate UAT `universal_approximation_certified_unconditional`
      (Cybenko 1989 / Leshno-Lin-Pinkus 1993; `NeuralApproximation.lean`,
      whose closure carried the Mathlib-debt axiom
      `multivariate_continuous_to_shallow_relu_uat_axiom` when session 919
      measured it)
    * `hermitian_eigenvalues₀_continuous` (Weyl 1912 / Bhatia Thm VI.2.1;
      an axiom until session 919, now proved in this file)
    with entry-wise symmetrization providing a continuous extension of the
    spectral gap function from the Hermitian submanifold to the full
    ambient space.

    Companion to the conditional-form `neural_extends_bf_gap_detection`
    in `NeuralVerification.lean`. -/
theorem neural_extends_bf_gap_detection_unconditional
    (n : ℕ) (_hn : 2 ≤ n) (ε : ℝ) (_hε : 0 < ε) (R : ℝ) (_hR : 0 < R) :
    ∃ (m : ℕ)
      (W₁ : Matrix (Fin m) (Fin (n * n)) ℝ) (b₁ : Fin m → ℝ)
      (W₂ : Matrix (Fin 1) (Fin m) ℝ) (b₂ : Fin 1 → ℝ),
      ∀ (H : Matrix (Fin n) (Fin n) ℝ) (hH : H.IsHermitian),
        (∀ i j, |H i j| ≤ R) →
        |reluMLP W₁ b₁ W₂ b₂ (flattenMatrix H) 0 -
          spectralGapMatrix H hH| ≤ ε := by
  -- 1. Use the continuous extension f := gapExtended n.
  let f : (Fin (n * n) → ℝ) → Fin 1 → ℝ := gapExtended n
  have hf : Continuous f := continuous_gapExtended n
  -- 2. Compact domain K = [-R, R]^(n*n).
  let K : Set (Fin (n * n) → ℝ) := boundedCube n R
  have hK : IsCompact K := isCompact_boundedCube n R
  -- 3. Apply the multivariate UAT for CertifiedNeuralApprox.
  obtain ⟨approx, hε_bound⟩ :=
    universal_approximation_certified_unconditional (n * n) 1 f hf K hK ε _hε
  -- 4. Extract the MLP parameters.
  refine ⟨approx.hiddenDim, approx.W₁, approx.b₁, approx.W₂, approx.b₂, ?_⟩
  intro H hH hHbd
  -- 5. Show `flattenMatrix H ∈ K`.
  have hmem : flattenMatrix H ∈ K := flatten_mem_boundedCube R H hHbd
  -- 6. Use the approximation bound.
  have h_approx : |reluMLP approx.W₁ approx.b₁ approx.W₂ approx.b₂ (flattenMatrix H) 0
                  - f (flattenMatrix H) 0| ≤ approx.ε :=
    approx.approx_bound (flattenMatrix H) hmem 0
  -- 7. Use the fact that f (flattenMatrix H) 0 = spectralGapMatrix H hH.
  have h_agree : f (flattenMatrix H) 0 = spectralGapMatrix H hH :=
    gapExtended_of_isHermitian H hH
  -- 8. Chain: |MLP - spectralGap| ≤ approx.ε ≤ ε.
  rw [h_agree] at h_approx
  linarith [h_approx]

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry neural_extends_bf_gap_detection_unconditional
assert_no_sorry hermitian_smallest_eigenvalue_continuous
assert_no_sorry hermitian_largest_eigenvalue_continuous
assert_no_sorry hermitian_eigenvalues₀_continuous_n3_middle
assert_no_sorry hermitian_middle_eigenvalues_sum_continuous
assert_no_sorry spectralGapMatrix_n3_continuous_unconditional
assert_no_sorry trace_eq_sum_eigenvalues₀
-- session 346 iter 12 (Newton-Girard / Vieta + quadratic formula for n=4):
assert_no_sorry trace_sq_eq_sum_sq_eigenvalues₀
assert_no_sorry hermitian_n4_middle_pair_sum_continuous
assert_no_sorry hermitian_n4_middle_pair_product_continuous
assert_no_sorry hermitian_eigenvalues₀_continuous_n4_k1
assert_no_sorry hermitian_eigenvalues₀_continuous_n4_k2
assert_no_sorry spectralGapMatrix_n4_continuous_unconditional
-- session 346 iter 13 (consumer-side small-n case-split refactor):
assert_no_sorry spectralGapMatrix_n2_continuous_unconditional
assert_no_sorry spectralGapMatrix_continuous_for_n_le_4
assert_no_sorry continuous_gapExtendedScalar_for_n_le_4
assert_no_sorry continuous_gapExtended_for_n_le_4
assert_no_sorry spectralGapMatrix_continuous_unconditional
assert_no_sorry continuous_gapExtendedScalar_unconditional
assert_no_sorry continuous_gapExtended_unconditional
-- session 919: `hermitian_eigenvalues₀_continuous` is a theorem (Weyl's
-- perturbation inequality by the inertia argument). It, the inequality, and
-- the five consumers that carried the axiom are pinned to the kernel axioms.
assert_no_sorry hermitian_eigenvalues₀_continuous
assert_no_sorry WeylPerturbation.weyl
assert_pure_kernel hermitian_eigenvalues₀_continuous
assert_pure_kernel WeylPerturbation.weyl
assert_pure_kernel continuous_gapExtendedScalar
assert_pure_kernel continuous_gapExtended
assert_pure_kernel spectralGapMatrix_continuous_unconditional
assert_pure_kernel continuous_gapExtendedScalar_unconditional
assert_pure_kernel continuous_gapExtended_unconditional
end PhysProof
-- ============================================================

-- Axiom audit (session 919): the general theorem is pure-kernel.
#print axioms PhysProof.hermitian_eigenvalues₀_continuous
-- Session 346 trace-decomposition theorems are pure-kernel and independent
-- of `hermitian_eigenvalues₀_continuous` (an axiom until session 919).
#print axioms PhysProof.trace_eq_sum_eigenvalues₀
#print axioms PhysProof.hermitian_eigenvalues₀_continuous_n3_middle
#print axioms PhysProof.hermitian_middle_eigenvalues_sum_continuous
#print axioms PhysProof.spectralGapMatrix_n3_continuous_unconditional
-- session 346 iter 12 (Newton-Girard + quadratic formula): pure-kernel deps.
#print axioms PhysProof.trace_sq_eq_sum_sq_eigenvalues₀
#print axioms PhysProof.hermitian_n4_middle_pair_product_continuous
#print axioms PhysProof.hermitian_eigenvalues₀_continuous_n4_k1
#print axioms PhysProof.hermitian_eigenvalues₀_continuous_n4_k2
#print axioms PhysProof.spectralGapMatrix_n4_continuous_unconditional
-- session 346 iter 13 (small-n consumer case-split): the `_for_n_le_4`
-- variants are pure-kernel without `hermitian_eigenvalues₀_continuous`.
-- Until session 919 the `_unconditional` variants carried the axiom through
-- the n ≥ 5 branch; since then that branch is the theorem and all are
-- pure-kernel (pinned above by `assert_pure_kernel`).
#print axioms PhysProof.spectralGapMatrix_n2_continuous_unconditional
#print axioms PhysProof.spectralGapMatrix_continuous_for_n_le_4
#print axioms PhysProof.continuous_gapExtendedScalar_for_n_le_4
#print axioms PhysProof.continuous_gapExtended_for_n_le_4
#print axioms PhysProof.spectralGapMatrix_continuous_unconditional
#print axioms PhysProof.continuous_gapExtendedScalar_unconditional
#print axioms PhysProof.continuous_gapExtended_unconditional

-- ===== eigen-check independent audit (appended; patched) =====
open Lean Meta Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let nm := `PhysProof.hermitian_eigenvalues₀_continuous
  let some ci := env.find? nm | throwError "missing"
  let kind := match ci with
    | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | .defnInfo _ => "def"
    | .opaqueInfo _ => "opaque" | _ => "other"
  IO.FS.writeFile "META/s919-scope/landing/eigen-check/type-patched.repr" (reprStr ci.type)
  let valSorry := match ci.value? with | some v => toString v.hasSorry | none => "noValue"
  logInfo m!"TARGET KIND={kind} LPARAMS={ci.levelParams} TYPEHASH={ci.type.hash} \
    TYPESORRY={ci.type.hasSorry} VALUESORRY={valSorry} \
    ISUNSAFE={ci.isUnsafe}"
  -- table of every local declaration: name, kind, type hash
  let mut rows : Array String := #[]
  for (n, c) in env.constants.map₂.toList do
    let k := match c with
      | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | .defnInfo _ => "def"
      | .opaqueInfo _ => "opaque" | .inductInfo _ => "induct" | .ctorInfo _ => "ctor"
      | .recInfo _ => "rec" | .quotInfo _ => "quot"
    rows := rows.push s!"{n}\t{k}\t{c.type.hash}"
  let sorted := rows.qsort (· < ·)
  IO.FS.writeFile "META/s919-scope/landing/eigen-check/decls-patched.tsv"
    (String.intercalate "\n" sorted.toList ++ "\n")
  -- closures of every local declaration
  let mut crow : Array String := #[]
  for (n, _) in env.constants.map₂.toList do
    let axs ← collectAxioms n
    crow := crow.push s!"{n}\t{(axs.toList.map toString).toArray.qsort (· < ·) |>.toList}"
  IO.FS.writeFile "META/s919-scope/landing/eigen-check/closures-patched.tsv"
    (String.intercalate "\n" (crow.qsort (· < ·)).toList ++ "\n")

set_option pp.all true in
#check @PhysProof.hermitian_eigenvalues₀_continuous
#print axioms PhysProof.hermitian_eigenvalues₀_continuous
#print axioms PhysProof.continuous_gapExtendedScalar
#print axioms PhysProof.continuous_gapExtended
#print axioms PhysProof.spectralGapMatrix_continuous_unconditional
#print axioms PhysProof.continuous_gapExtendedScalar_unconditional
#print axioms PhysProof.continuous_gapExtended_unconditional
#print axioms PhysProof.neural_extends_bf_gap_detection_unconditional
#print axioms PhysProof.universal_approximation_certified_unconditional
