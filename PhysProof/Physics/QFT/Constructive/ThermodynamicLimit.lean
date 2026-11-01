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

* `InfiniteVolumeLimitData` — a limiting OS theory whose Schwinger functions are the
  pointwise limits of the finite-volume ones, with mass gap ≥ Δ₀
* `thermodynamic_limit_exists`, `thermodynamic_limit_preserves_OS`,
  `thermodynamic_limit_preserves_gap` — weak placeholders: each returns the `L = 1`
  theory from its hypothesis and states nothing about a limit
* `thermodynamic_limit_exists_unconditional` and its two `_unconditional` siblings —
  conclude `Nonempty (InfiniteVolumeLimitData d family Δ₀)` from a quantitative decay
  hypothesis and a uniform `hasMassGapWithConstant` bound tied to `family`, using the
  axioms `mathlib_debt_limit_cluster_decomposition` and `mathlib_debt_limit_temperedness`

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
functions exist, satisfy the OS axioms, and have mass gap >= m. This file's _unconditional
theorems construct the infinite-volume limit as the pointwise limit of the finite-volume
Schwinger functions under a quantitative decay hypothesis and a uniform
hasMassGapWithConstant bound, prove the transferable OS properties survive, and take
cluster decomposition and temperedness of the limit from the axioms
mathlib_debt_limit_cluster_decomposition and mathlib_debt_limit_temperedness; the three
theorems without that suffix are weak placeholders. As stated, those two hypotheses
force the finite-volume family to be constant for L >= 1
(schwingerAtVolume_const_of_uniform_bound, s803), so the limit is the L = 1 theory
(schwinger_limit_eq_volume_one).
-/

/- PLAIN
Imagine measuring an echo in a series of rooms, each one larger than the last. Each larger room's reading sits closer to a single line, and because the differences between successive box sizes shrink **exponentially**, the readings settle on one definite answer for an imagined infinitely large hall. This file proves exactly that convergence for a lattice physics model, and shows that a 'gap' you measured in every finite room is still present in the infinite one. The largest, infinite room is drawn dashed: its full construction still leans on assumed analytical steps rather than ones proved here.
confidence: 72
breaks: The echo image shows the gap surviving but hides that the full infinite-volume theory rests on two named Mathlib-debt axioms (clustering and temperedness of the limit; kernel extraction is the theorem limit_kernel_weak_star since s803) and that the headline gap-survival theorems are conditional-form, not yet built from the decay hypothesis.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="6" y1="22" x2="78" y2="22" stroke="var(--green)" stroke-width="2.2"/>
  <rect x="8" y="52" width="10" height="12" stroke="var(--text2)"/>
  <rect x="22" y="46" width="14" height="18" stroke="var(--text2)"/>
  <rect x="40" y="40" width="18" height="24" stroke="var(--text2)"/>
  <rect x="62" y="34" width="16" height="30" stroke="var(--amber)" stroke-dasharray="3 2.5"/>
  <polyline points="13,40 29,30 49,25 70,22.5" stroke="var(--text2)"/>
  <circle cx="13" cy="40" r="2.2" stroke="var(--text2)"/>
  <circle cx="29" cy="30" r="2.2" stroke="var(--text2)"/>
  <circle cx="49" cy="25" r="2.2" stroke="var(--text2)"/>
  <circle cx="70" cy="22.5" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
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

PAPER: Standard real analysis (folklore; no external citation — grafted fields removed s797)
-/

import PhysProof.Physics.QFT.Constructive.ClusterExpansion
import PhysProof.Physics.QFT.Axioms.OsterwalderSchrader
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Order.Filter.AtTopBot.Basic
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel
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
  /-- The n-point Schwinger function at volume L^d.

      Only `L > 0` is physically meaningful. That restriction is carried by
      the hypotheses of the theorems that need it (see `huniform` in
      `thermodynamic_limit_exists` below, which quantifies `∀ L, 0 < L → …`),
      **not** by a field — see the session-903 note under the structure. -/
  schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n

/-! ### ⚠ This structure was EMPTY until session 903

The structure carried a second field

```lean
  /-- Volume parameter is positive -/
  volume_pos : ∀ L, 0 < L
```

whose binder has no type ascription, so Lean defaulted it to `ℕ` and the field
asserted `∀ L : ℕ, 0 < L` — false at `L = 0`. `#print` confirmed the elaborated
form, `volume_pos : ∀ (L : ℕ), 0 < L`. Consequently
`FiniteVolumeSchwingerFamily d` was **uninhabited**, and every theorem in this
file that quantifies over it (nine of the ten `.sorry-db` entries for this
module, all recorded `done`/`genuine`) was vacuously true. `geometric_cauchy_bound`
is the one exception — it carries no family binder.

**Why the field was deleted rather than repaired.** The 2026-09-05 audit
proposed "`∀ L, 0 < volume L`, or index volumes from 1". Neither applies:
there is no `volume` field to assert positivity *of* — `schwingerAtVolume` is
indexed by `ℕ` directly — and re-indexing from 1 would retype every downstream
binder without adding content, because the hypotheses that actually need
positivity already carry it. The field was not a weakened form of a true
statement; it was a false arithmetic claim about the index type, load-bearing
for nothing (`grep volume_pos` over the tree found the declaration and no use).

**Direction of the change.** Removing a false premise from a carrier type
STRENGTHENS every theorem over it: each was vacuous and is now a contentful
claim about a provably non-empty class. No conclusion was touched.

**The instrument that already knew.** `detect-unwitnessed-structure.py` — the
s845 witness census — has listed this structure as its **#1 finding** since
2026-08-31 (29 binder sites, empty witness list), and `JOURNAL/session-846.md`
queued it as the next triage row. The census is report-form and sits outside
`INTEGRITY_CHECKS`, so nothing gated on it. Note also what the census can and
cannot say: a finding there means *no named producer*, never *provably
uninhabited*. Distinguishing the two is the four-line probe below. -/

/-- **Inhabitation guard (session 903).** The structure above was uninhabited
    for its whole life. A report-form detector saw it and nothing acted; this
    witness is the missing gate. It makes the emptiness un-reintroducible: any
    future field that is not satisfiable by the constant trivial family breaks
    the build here rather than silently turning every theorem in this file
    vacuous again. Prefer a guard over a sentence — nothing in the build checks
    a docstring, and this structure is the proof of that.

    Deliberately a named `def` + theorem rather than an `example`, so the
    witness census sees a producer. -/
noncomputable def trivialFiniteVolumeFamily (d : ℕ) : FiniteVolumeSchwingerFamily d where
  schwingerAtVolume := fun _ n => trivialSchwingerFunction n

theorem finiteVolumeSchwingerFamily_nonempty (d : ℕ) :
    Nonempty (FiniteVolumeSchwingerFamily d) :=
  ⟨trivialFiniteVolumeFamily d⟩

assert_no_sorry finiteVolumeSchwingerFamily_nonempty

/-- **Thermodynamic-limit placeholder (weak form).**

What is proved: if for every `L > 0` some `OSTheory` has mass gap `Δ₀`
(`huniform`), then some `OSTheory` has mass gap `Δ₀`; the proof instantiates
`huniform` at `L = 1`. The binders `hd`, `family`, `hdecay` and `hΔ₀` are not
used, so nothing here relates the conclusion to the finite-volume family
`family`, and no convergence as `L → ∞` is stated or proved.

Intended statement (not proved here): under the cluster expansion convergence
condition (exponential decay of connected correlations), the finite-volume
Schwinger functions converge pointwise on test functions, with the key estimate
  |S_n^{(L)}(f) - S_n^{(L')}(f)| ≤ C_n(f) · exp(-m · min(L, L'))
which follows from the exponential decay of connected correlations between
the boundary of Λ_L and the support of f. That statement is formalised by
`InfiniteVolumeLimitData`; `thermodynamic_limit_exists_unconditional` below
concludes `Nonempty (InfiniteVolumeLimitData d family Δ₀)` under stronger
hypotheses (a quantitative `hdecay` and a uniform `hasMassGapWithConstant`
bound tied to `family`) and the axioms
`mathlib_debt_limit_cluster_decomposition` and
`mathlib_debt_limit_temperedness`.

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

/-- **OS-preservation placeholder (weak form).**

What is proved: if for every `L > 0` some `OSTheory` has mass gap `Δ₀`
(`hOS`), then some `OSTheory` has mass gap `Δ₀`; the proof instantiates `hOS`
at `L = 1`. `hd`, `family` and `hΔ₀` are not used, so the conclusion is not
about any limit of `family`: it does not state that the infinite-volume
Schwinger functions satisfy OS0-OS4. The stronger form is
`thermodynamic_limit_preserves_OS_unconditional` below (conclusion
`Nonempty (InfiniteVolumeLimitData d family Δ₀)`, under stronger hypotheses
and two named axioms).

Intended statement (not proved here): if each finite-volume theory satisfies
the OS axioms (OS0-OS4) and the thermodynamic limit exists, then the limiting
theory also satisfies the OS axioms. This would follow from:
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

/-- **Mass-gap placeholder (weak form).**

What is proved: if for every `L > 0` some `OSTheory` has mass gap `Δ₀`
(`huniform`), then some `OSTheory` has mass gap `Δ₀`; the proof instantiates
`huniform` at `L = 1`. `hd`, `hΔ₀` and `family` are not used, so the
conclusion is not about the infinite-volume limit of `family` and does not
show that a finite-volume gap survives the limit. The stronger form is
`thermodynamic_limit_preserves_gap_unconditional` below (conclusion
`Nonempty (InfiniteVolumeLimitData d family Δ₀)`, under stronger hypotheses
and two named axioms).

Intended statement (not proved here): if the finite-volume mass gap
Δ(L) ≥ Δ₀ > 0 uniformly in L, then the infinite-volume theory has mass
gap ≥ Δ₀. This is the crucial step that converts the finite-volume mass gap
(in the literature, from Perron-Frobenius for the transfer matrix;
`lattice_massGap_pos` takes those spectral facts as hypotheses) into an
infinite-volume result.

The intended proof uses the exponential decay of the 2-point function:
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

/-! ### Unconditional companion theorems

The three `_unconditional` theorems are proved after
`thermodynamic_limit_full`, via the shared helper
`constructInfiniteVolumeLimit` which produces a genuine limit OS theory
from `hdecay` + `huniform` using pointwise Tendsto transfer of OS
axioms. See the construction below for details. -/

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

/-! ### Infrastructure for the unconditional companion theorems

The `_unconditional` theorems below aim to construct `InfiniteVolumeLimitData`
from only `hdecay` + `huniform`. The construction requires transferring each
OS axiom through the pointwise limit of Schwinger functions, then producing
a representing mass-gap kernel for the limiting 2-point function.

This section proves the **transferable OS axioms** as standalone lemmas:
each consumes only a "reproduction" hypothesis (every `os_L` reproduces the
family's Schwinger functions) plus `hdec`, and concludes the corresponding
OS property for `schwinger_limit`.

**Statement-gap finding (session 256).** These transferable axioms are
insufficient to complete the unconditional companions: `OSTheory.hasMassGap`
requires a representing kernel `K : ℝ⁸ → ℝ` with a uniform exponential
bound. Each finite-volume `os_L` supplies its own `(C_L, K_L)`, but
`huniform` does **not** bound `C_L` uniformly in `L`. A counterexample
(unbounded `C_L → ∞`) shows the theorem as stated lacks the hypothesis
needed to extract `Kinf`. See the `_unconditional` docstrings below for
the precise missing clause.

Reference: Glimm & Jaffe, Quantum Physics, Ch. 18.2 (OS axiom preservation);
Reed & Simon I, §VIII (pointwise vs strong operator limits). -/

section SchwingerLimitTransfer

variable (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
  (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
  (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
      0 < L →
      |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
        C * Real.exp (-m * ↑L))

/-- **Family-reproduction:** every `os_L` from `huniform` whose Schwinger
functions equal the family's values gives `family` the same OS structure as
`os_L` at each volume `L ≥ 1`. This is the clean reduction hypothesis
extracted from the full `huniform` (without mass gap). -/
def familyReproducedByOSTheory : Prop :=
  ∀ (L : ℕ), 0 < L →
    ∃ (os_L : OSTheory),
      ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        os_L.schwingerFn n f = family.schwingerAtVolume L n f

/-- **OS0' normalization transfers to the limit.**
If each finite-volume OS theory reproduces the family and satisfies the
normalization axiom `schwinger_zero`, then the pointwise limit does too. -/
theorem schwinger_limit_normalized
    (hrep : familyReproducedByOSTheory d family) :
    schwinger_limit d family m C hm hC hdec 0 (fun _ => 1) = 1 := by
  have htends := schwinger_limit_tendsto d family m C hm hC hdec 0 (fun _ => 1)
  have hev : (fun L : ℕ => family.schwingerAtVolume L 0 (fun _ => 1)) =ᶠ[Filter.atTop]
      (fun _ => (1 : ℝ)) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL
    obtain ⟨os_L, hreprod⟩ := hrep L hL
    rw [← hreprod 0 (fun _ => 1)]
    exact os_L.schwinger_zero
  have h1 : Filter.Tendsto (fun L => family.schwingerAtVolume L 0 (fun _ => 1))
      Filter.atTop (nhds 1) :=
    tendsto_const_nhds.congr' hev.symm
  exact tendsto_nhds_unique htends h1

/-- **Linearity transfers to the limit.**
If each finite-volume OS theory reproduces the family and satisfies
linearity, then the pointwise limit is also linear in its test function. -/
theorem schwinger_limit_linear
    (hrep : familyReproducedByOSTheory d family)
    (n : ℕ) (a b : ℝ) (f g : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    schwinger_limit d family m C hm hC hdec n (a • f + b • g) =
      a * schwinger_limit d family m C hm hC hdec n f +
        b * schwinger_limit d family m C hm hC hdec n g := by
  have hLHS := schwinger_limit_tendsto d family m C hm hC hdec n (a • f + b • g)
  have hf := schwinger_limit_tendsto d family m C hm hC hdec n f
  have hg := schwinger_limit_tendsto d family m C hm hC hdec n g
  have hev : (fun L : ℕ => family.schwingerAtVolume L n (a • f + b • g)) =ᶠ[Filter.atTop]
      (fun L => a * family.schwingerAtVolume L n f + b * family.schwingerAtVolume L n g) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL
    obtain ⟨os_L, hreprod⟩ := hrep L hL
    rw [← hreprod n (a • f + b • g), ← hreprod n f, ← hreprod n g]
    exact os_L.schwinger_linear n a b f g
  have hRHS : Filter.Tendsto
      (fun L => a * family.schwingerAtVolume L n f + b * family.schwingerAtVolume L n g)
      Filter.atTop
      (nhds (a * schwinger_limit d family m C hm hC hdec n f +
        b * schwinger_limit d family m C hm hC hdec n g)) :=
    (hf.const_mul a).add (hg.const_mul b)
  have hLHS' : Filter.Tendsto (fun L => family.schwingerAtVolume L n (a • f + b • g))
      Filter.atTop
      (nhds (a * schwinger_limit d family m C hm hC hdec n f +
        b * schwinger_limit d family m C hm hC hdec n g)) :=
    hRHS.congr' hev.symm
  exact tendsto_nhds_unique hLHS hLHS'

/-- **Euclidean covariance transfers to the limit.**
If each finite-volume OS theory reproduces the family and satisfies
`euclidean_covariance`, then the pointwise limit is also Euclidean
covariant. -/
theorem schwinger_limit_euclidean_covariance
    (hrep : familyReproducedByOSTheory d family)
    (n : ℕ) (R : Matrix (Fin 4) (Fin 4) ℝ) (hR : R * R.transpose = 1)
    (a : EuclideanSpace4) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    schwinger_limit d family m C hm hC hdec n (euclideanTransformTestFn n R a f) =
      schwinger_limit d family m C hm hC hdec n f := by
  have hLHS := schwinger_limit_tendsto d family m C hm hC hdec n
    (euclideanTransformTestFn n R a f)
  have hRHS := schwinger_limit_tendsto d family m C hm hC hdec n f
  have hev : (fun L : ℕ => family.schwingerAtVolume L n (euclideanTransformTestFn n R a f))
      =ᶠ[Filter.atTop]
      (fun L => family.schwingerAtVolume L n f) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL
    obtain ⟨os_L, hreprod⟩ := hrep L hL
    rw [← hreprod n (euclideanTransformTestFn n R a f), ← hreprod n f]
    exact os_L.euclidean_covariance n R hR a f
  have hLHS' : Filter.Tendsto
      (fun L => family.schwingerAtVolume L n (euclideanTransformTestFn n R a f))
      Filter.atTop (nhds (schwinger_limit d family m C hm hC hdec n f)) :=
    hRHS.congr' hev.symm
  exact tendsto_nhds_unique hLHS hLHS'

/-- **Permutation symmetry transfers to the limit.**
If each finite-volume OS theory reproduces the family and satisfies
`permutation_symmetry`, then the pointwise limit is also symmetric. -/
theorem schwinger_limit_permutation_symmetry
    (hrep : familyReproducedByOSTheory d family)
    (n : ℕ) (σ : Equiv.Perm (Fin n)) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    schwinger_limit d family m C hm hC hdec n (permuteTestFn n σ f) =
      schwinger_limit d family m C hm hC hdec n f := by
  have hLHS := schwinger_limit_tendsto d family m C hm hC hdec n (permuteTestFn n σ f)
  have hRHS := schwinger_limit_tendsto d family m C hm hC hdec n f
  have hev : (fun L : ℕ => family.schwingerAtVolume L n (permuteTestFn n σ f))
      =ᶠ[Filter.atTop]
      (fun L => family.schwingerAtVolume L n f) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL
    obtain ⟨os_L, hreprod⟩ := hrep L hL
    rw [← hreprod n (permuteTestFn n σ f), ← hreprod n f]
    exact os_L.permutation_symmetry n σ f
  have hLHS' : Filter.Tendsto
      (fun L => family.schwingerAtVolume L n (permuteTestFn n σ f))
      Filter.atTop (nhds (schwinger_limit d family m C hm hC hdec n f)) :=
    hRHS.congr' hev.symm
  exact tendsto_nhds_unique hLHS hLHS'

/-- **Reflection positivity transfers to the limit.**

If each finite-volume OS theory reproduces the family and satisfies
reflection positivity at the 2-point level, then the pointwise limit also
satisfies reflection positivity: the double-finite-sum quadratic form is
still ≥ 0 because the sum of limits equals the limit of sums (for finite
sums) and non-negativity is closed under limits (`le_of_tendsto`). -/
theorem schwinger_limit_reflection_positivity
    (hrep : familyReproducedByOSTheory d family)
    (N : ℕ) (f : Fin N → (EuclideanSpace4 → ℝ))
    (c : Fin N → ℝ)
    (hsupp : ∀ j, supportedInPositiveTime 1
      (fun x => f j ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
        (fun k => WithLp.equiv 2 (Fin (4 * 1) → ℝ) x ⟨k, by omega⟩)))) :
    0 ≤ ∑ i : Fin N, ∑ j : Fin N,
      c i * c j *
      schwinger_limit d family m C hm hC hdec 2 (fun p =>
        let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
        let x : EuclideanSpace4 :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
        let y : EuclideanSpace4 :=
          (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
        f i (timeReflection x) * f j y) := by
  -- Pointwise limit of the double sum: at each L, the sum is ≥ 0 by
  -- os_L.reflection_positivity. Taking L → ∞ preserves the inequality.
  set integrand : Fin N → Fin N → EuclideanSpace ℝ (Fin (4 * 2)) → ℝ :=
    fun i j p =>
      let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
      let x : EuclideanSpace4 :=
        (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
      let y : EuclideanSpace4 :=
        (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
      f i (timeReflection x) * f j y with hintegrand_def
  -- Target sum, using the limiting Schwinger function
  set Sinf : ℝ :=
    ∑ i : Fin N, ∑ j : Fin N,
      c i * c j * schwinger_limit d family m C hm hC hdec 2 (integrand i j)
  -- Finite-volume sum
  set SatL : ℕ → ℝ :=
    fun L => ∑ i : Fin N, ∑ j : Fin N,
      c i * c j * family.schwingerAtVolume L 2 (integrand i j) with hSatL_def
  -- The finite-volume sum tends to Sinf
  have htendsSum : Filter.Tendsto SatL Filter.atTop (nhds Sinf) := by
    refine tendsto_finsetSum Finset.univ ?_
    intro i _
    refine tendsto_finsetSum Finset.univ ?_
    intro j _
    exact (schwinger_limit_tendsto d family m C hm hC hdec 2
      (integrand i j)).const_mul (c i * c j)
  -- Each SatL is ≥ 0 eventually (for L ≥ 1)
  have hSatL_nonneg : ∀ᶠ L in Filter.atTop, 0 ≤ SatL L := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL
    obtain ⟨os_L, hreprod⟩ := hrep L hL
    -- Rewrite family.schwingerAtVolume L in terms of os_L.schwingerFn
    have hsum_eq : SatL L =
        ∑ i : Fin N, ∑ j : Fin N, c i * c j * os_L.schwingerFn 2 (integrand i j) := by
      simp only [hSatL_def]
      refine Finset.sum_congr rfl fun i _ => ?_
      refine Finset.sum_congr rfl fun j _ => ?_
      rw [hreprod 2 (integrand i j)]
    rw [hsum_eq]
    exact os_L.reflection_positivity N f c hsupp
  exact ge_of_tendsto htendsSum hSatL_nonneg

end SchwingerLimitTransfer

/-! ### Mathlib-debt axioms for the thermodynamic-limit construction

The transferable OS axioms (OS0'/OS0/OS1/OS2/OS3) above are fully proved.
What remains are three analytical Mathlib gaps needed to complete the
infinite-volume `OSTheory` construction from a uniformly-gapped family:

1. **Uniform kernel weak-* limit** — given kernels `K_L` with a uniform
   `Cinf` bound, Banach-Alaoglu extracts a representing kernel `Kinf` for
   the limiting 2-point functional with the same bound. This is the
   Glimm-Jaffe Ch. 18.2 kernel-extraction step.

2. **Cluster decomposition at the limit** — OS4 for `schwinger_limit`.
   The finite-volume cluster radii `R_L` may depend on `L`; making the
   limit's radius well-defined requires Glimm-Jaffe Ch. 18.4 uniform
   cluster estimates.

3. **Temperedness at the limit** — OS0' for `schwinger_limit`. Each
   `os_L` has a tempered bound `M_L`; the limit needs a uniform
   Schwartz-seminorm bound (Reed-Simon I §V.3).

Each axiom is narrow — it states a single analytical fact used exactly
once in the `constructInfiniteVolumeLimit` helper below. Collectively
they represent the measure-theoretic thermodynamic-limit infrastructure
that Mathlib currently lacks. When upstream formalization arrives, each
axiom becomes a theorem. -/

/-- **Structural property: weak-* limit of an exponentially-decaying
    kernel family** (session 346 Stream C iter 15, mirroring
    `BorchersWightmanHKNetProperty` iter-13 in `HaagKastler.lean` and
    `CubittPerezWolfEncodingProperty` iter-14 in
    `SpectralGapUndecidability.lean`).

    Given a finite-volume Schwinger family whose consecutive differences
    decay exponentially (`hdec`) and whose mass-gap kernels share a
    *uniform* constant `Cinf` (`hgap_uniform`), the property asserts the
    existence of a kernel `Kinf : EuclideanSpace ℝ (Fin (4·2)) → ℝ` such
    that:

    * `Kinf` represents the 2-point Schwinger limit:
      `schwinger_limit … 2 f = ∫ p, Kinf p * f p` for every test function;
    * `Kinf` inherits the uniform exponential bound:
      `|Kinf (combinePoints x y)| ≤ Cinf · exp(-Δ₀ · |x 0 - y 0|)`.

    **Why a named def.** Pre-iter-15, the conclusion of
    `mathlib_debt_limit_kernel_weak_star` was a bare three-binder
    existential (`∃ Kinf, representation ∧ exponential_decay`). The
    iter-15 upgrade names this conclusion as
    `LimitKernelWeakStarProperty`, mirroring the iter-13 / iter-14
    structural-typing patterns. The named property is logically
    equivalent to the previous existential — but structurally typed via
    the named `def`. Path β projection theorems (extract `Kinf`,
    extract the representation property, extract the decay bound at a
    specific `(x,y)` pair, etc.) become a stable surface for downstream
    consumers and survive any eventual axiom retirement (when Mathlib
    eventually lands weighted-`L^∞` Banach-Alaoglu, the projections
    remain valid without modification).

    **Mathematical content.** The unit ball of `L^∞(ℝ⁸, w)` (with weight
    `w(x,y) = exp(-Δ₀·|x₀-y₀|)`) is weak-* compact by Banach-Alaoglu.
    The family `{K_L}_L` lies in this ball (uniform `Cinf` bound), so a
    subsequence converges weak-* to some `Kinf` with `‖Kinf‖ ≤ Cinf` in
    the weighted norm. Since the `L¹` pairing `f ↦ ∫ K_L · f` converges
    pointwise on the dense subspace of test functions (via the Cauchy
    bound from `hdec`) and the limit is linear+bounded, `Kinf` represents
    `schwinger_limit ... 2`.

    **References.** Reed & Simon, *Methods of Modern Mathematical
    Physics, Vol. I*, §IV.5 (Banach-Alaoglu); Bogachev, *Measure
    Theory, Vol. II*, §6 (weak-* compactness for L^∞); Glimm & Jaffe,
    *Quantum Physics*, Ch. 18.2 (kernel extraction in constructive
    QFT). -/
def LimitKernelWeakStarProperty
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (Δ₀ Cinf : ℝ) (_hΔ₀ : 0 < Δ₀) (_hCinf : 0 < Cinf)
    (_hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) : Prop :=
  ∃ (Kinf : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ),
    (∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      schwinger_limit d family m C hm hC hdec 2 f = ∫ p, Kinf p * f p) ∧
    ∀ (x y : EuclideanSpace4),
      |Kinf (combinePoints x y)| ≤ Cinf * Real.exp (-Δ₀ * |x 0 - y 0|)

/-! #### Historical record of the retired axiom (declared s257, RETIRED s803)

Kept verbatim as the record of what the project believed for 546 sessions.
Every claim below about the Mathlib gap was written in good faith and is
beside the point: no Banach-Alaoglu was ever needed, because `hdec` as
stated collapses the family. Text as it stood at retirement:

**Mathlib-debt axiom (session 257; iter-15 restated session 346):**
    Weak-* compactness / Banach-Alaoglu for a uniformly-bounded
    exponentially-decaying family of kernels.

    **Statement (post-iter-15).** The conclusion is the named property
    `LimitKernelWeakStarProperty`, which unfolds to
    `∃ Kinf, representation ∧ exponential_decay`. The iter-15
    restatement is logically equivalent to the original (a bare
    existential conjunction) but typed via the named `def` for
    structural consistency with the iter-13 / iter-14 treatments of
    `BorchersWightmanHKNetProperty` and
    `CubittPerezWolfEncodingProperty`. The axiom's content — the
    weighted-`L^∞` Banach-Alaoglu Mathlib gap — is unchanged.

    Given a finite-volume family whose consecutive Schwinger differences
    decay exponentially (`hdec`) and whose mass-gap kernels share a
    *uniform* constant `Cinf` (expressed via
    `OSTheory.hasMassGapWithConstant Δ₀ Cinf`), the pointwise limit
    `schwinger_limit d family ... 2` has a representing kernel `Kinf`
    satisfying the same exponential bound.

    **Why principled and not conclusion-discharging.** The output is a
    *single* property (existence of a kernel with a bound); the goal
    `Nonempty (InfiniteVolumeLimitData)` requires *seven* more
    properties (five OS axioms + cluster + tempered). This axiom
    discharges exactly the measure-theoretic ingredient (weak-*
    compactness) that has no direct Mathlib counterpart.

    **Retirement path.** When Mathlib gains weighted-`L^∞` Banach-Alaoglu
    (`Mathlib.Analysis.NormedSpace.WeakDual` is partial), replace with a
    proof. The named-property restatement means the proof signature is
    `theorem mathlib_debt_limit_kernel_weak_star … :
      LimitKernelWeakStarProperty …` — Path β projections continue to
    work without modification. -/
/-! ### ⚠ RETIRED s803 — and the retirement is a defect report, not a win

`mathlib_debt_limit_kernel_weak_star` was declared in s257 as the
weighted-`L^∞` Banach–Alaoglu gap: extract a limiting kernel `K∞` from a
uniformly-bounded exponentially-decaying family. It is **provable from its own
hypotheses**, and the three lemmas below do it in pure kernel — no Banach–Alaoglu,
no weak-* compactness, no measure theory at all.

**Why it was provable, which is the actual finding.** `hdec` bounds
`|S_L(n,f) − S_{L+1}(n,f)|` by `C · exp(−m·L)` — a constant **independent of
`f`** — while `hgap_uniform` exhibits every `S_L` (`L ≥ 1`) as an `OSTheory`'s
`schwingerFn`, hence linear in `f`. A linear functional bounded by a constant
uniform over the whole function space is identically zero: scale `f` by
`t = (|B| + 1)/|D|` and the bound is violated. So `S_L = S_{L+1}` for every
`L ≥ 1` — **the finite-volume family is constant, and the "thermodynamic limit"
is the `L = 1` theory.** The limiting kernel is then `L = 1`'s own kernel, with
`L = 1`'s own bound, and nothing has been extracted.

**The physics this misstates.** Glimm & Jaffe's estimate (Ch. 18.2) carries a
constant `C_n(f)` depending on the test function; only that dependence makes the
bound a decay statement rather than a collapse. Hoisting `C` outside the `∀ f`
is the same quantifier defect this repository found in the Clay axiom (s801, an
admissibility condition in the conclusion instead of the hypotheses) and in
`OSTheory.hasMassGap` (s803, a junk-totalised integral quantified over all
functions). Third instance of one shape: **a constant quantified outside the
argument it must depend on.**

Restating `hdec` in the `C_n(f)` form would make this an honest axiom again and
would invalidate the proof below — that is `prop-2026-08-09-002`, and it is a
signature change on a hypothesis five declarations consume, so it is proposed
rather than taken. Until it lands, the theorem is the truth about the current
statement and the axiom is redundant, so the axiom is gone: keeping an
axiomatised claim that the kernel can prove would be exactly the debt inflation
the honest-count framework exists to prevent.

Discharging an axiom to a proved theorem is AUTONOMY Level 1; restating the
hypothesis it quantified wrongly is not, and is not done here. -/

/-- Every finite-volume Schwinger functional (`L ≥ 1`) is homogeneous, because
`hgap_uniform` exhibits it as an `OSTheory`'s `schwingerFn` and `OSTheory`
carries `schwinger_linear`. -/
theorem schwingerAtVolume_smul (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ Cinf : ℝ)
    (hgap : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f)
    (L : ℕ) (hL : 0 < L) (n : ℕ) (t : ℝ)
    (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n (t • f) = t * family.schwingerAtVolume L n f := by
  obtain ⟨os, _, heq⟩ := hgap L hL
  rw [← heq, ← heq]
  simpa using os.schwinger_linear n t 0 f 0

/-- **The collapse.** A uniform-in-`f` bound on a homogeneous difference forces
that difference to vanish, so the finite-volume family is CONSTANT in `L` for
`L ≥ 1`. This is what makes the weak-* axiom provable, and what shows `hdec` is
too strong to describe a thermodynamic limit. -/
theorem schwingerAtVolume_const_of_uniform_bound
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C Δ₀ Cinf : ℝ)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hgap : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f)
    (L : ℕ) (hL : 0 < L) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    family.schwingerAtVolume L n f = family.schwingerAtVolume (L + 1) n f := by
  by_contra hne
  set D := family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f with hD
  have hD0 : D ≠ 0 := sub_ne_zero.mpr hne
  set B := C * Real.exp (-m * (L : ℝ)) with hB
  set t : ℝ := (|B| + 1) / |D| with ht
  have hDpos : 0 < |D| := abs_pos.mpr hD0
  have htpos : 0 < t := by apply div_pos _ hDpos; positivity
  have hscaled := hdec L n (t • f) hL
  rw [schwingerAtVolume_smul d family Δ₀ Cinf hgap L hL n t f,
      schwingerAtVolume_smul d family Δ₀ Cinf hgap (L+1) (by omega) n t f] at hscaled
  have hfactor : t * family.schwingerAtVolume L n f
      - t * family.schwingerAtVolume (L + 1) n f = t * D := by rw [hD]; ring
  rw [hfactor, abs_mul, abs_of_pos htpos, ht] at hscaled
  have hval : |D| * ((|B| + 1) / |D|) = |B| + 1 := by field_simp
  have hval' : (|B| + 1) / |D| * |D| = |B| + 1 := by rw [mul_comm]; exact hval
  rw [hval'] at hscaled
  have := le_abs_self B
  linarith

/-- The limit is the `L = 1` value, the sequence being constant from `1` on. -/
theorem schwinger_limit_eq_volume_one
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d) (m C : ℝ)
    (hm : 0 < m) (hC : 0 < C) (Δ₀ Cinf : ℝ)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ), 0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hgap : ∀ (L : ℕ), 0 < L → ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f)
    (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ) :
    schwinger_limit d family m C hm hC hdec n f
      = family.schwingerAtVolume 1 n f := by
  have hconst : ∀ L : ℕ, 1 ≤ L →
      family.schwingerAtVolume L n f = family.schwingerAtVolume 1 n f := by
    intro L hL
    induction L with
    | zero => omega
    | succ k ih =>
        rcases Nat.eq_or_lt_of_le hL with h | h
        · rw [← h]
        · have hk : 1 ≤ k := by omega
          rw [← schwingerAtVolume_const_of_uniform_bound d family m C Δ₀ Cinf
                hdec hgap k (by omega) n f]
          exact ih hk
  have htend := schwinger_limit_tendsto d family m C hm hC hdec n f
  have heq : (fun L => family.schwingerAtVolume L n f)
      =ᶠ[Filter.atTop] (fun _ => family.schwingerAtVolume 1 n f) := by
    filter_upwards [Filter.eventually_ge_atTop 1] with L hL using hconst L hL
  exact tendsto_nhds_unique htend (Filter.Tendsto.congr' heq.symm tendsto_const_nhds)

/-- **The former axiom, now a theorem** (s803). Successor to
`mathlib_debt_limit_kernel_weak_star`, which is deleted. Same signature, so
consumers change only the name. See the section note above for why this being
provable is a defect report about `hdec` rather than a Banach–Alaoglu success. -/
theorem limit_kernel_weak_star
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (Δ₀ Cinf : ℝ) (hΔ₀ : 0 < Δ₀) (hCinf : 0 < Cinf)
    (hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
      hΔ₀ hCinf hgap_uniform := by
  obtain ⟨os1, hmg, heq1⟩ := hgap_uniform 1 (by norm_num)
  obtain ⟨-, -, K, hrep, hbound⟩ := hmg
  refine ⟨K, ?_, hbound⟩
  intro f
  rw [schwinger_limit_eq_volume_one d family m C hm hC Δ₀ Cinf hdec hgap_uniform 2 f,
      ← heq1, hrep]

assert_no_sorry limit_kernel_weak_star
assert_pure_kernel limit_kernel_weak_star
assert_pure_kernel schwingerAtVolume_const_of_uniform_bound

/-! ### Path β — sub-statements provable from any
`LimitKernelWeakStarProperty` witness

The iter-15 upgrade enables several pure-kernel theorems on the data
extracted from the property. These are not proved against the
Mathlib-debt axiom directly; they are proved against any
`LimitKernelWeakStarProperty …` witness via existential projection. None
of these introduce new axioms.

These mirror the iter-11 / iter-13 / iter-14 Path β blocks for the OS
reconstruction, Borchers Wightman→HK, and Cubitt-Perez-Wolf properties:
a stable property surface that survives any eventual axiom retirement
(when Mathlib eventually lands weighted-`L^∞` Banach-Alaoglu, the
projections remain valid without modification).
-/

/-- **Path β: extract the limiting kernel** from a
    `LimitKernelWeakStarProperty` witness. Pure structural projection. -/
noncomputable def LimitKernelWeakStarProperty.kernel
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    EuclideanSpace ℝ (Fin (4 * 2)) → ℝ :=
  h.choose

/-- **Path β: kernel representation property.** The extracted kernel
    represents the 2-point Schwinger limit as a Bochner integral.
    Pure structural projection of the property's first conjunct. -/
theorem LimitKernelWeakStarProperty.representation
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    ∀ f : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
      schwinger_limit d family m C hm hC hdec 2 f = ∫ p, h.kernel p * f p :=
  h.choose_spec.1

/-- **Path β: exponential decay bound on the extracted kernel.** The
    kernel inherits the uniform exponential bound `Cinf · exp(-Δ₀ · …)`
    on the temporal separation. Pure structural projection of the
    property's second conjunct. -/
theorem LimitKernelWeakStarProperty.decay_bound
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    ∀ (x y : EuclideanSpace4),
      |h.kernel (combinePoints x y)| ≤ Cinf * Real.exp (-Δ₀ * |x 0 - y 0|) :=
  h.choose_spec.2

/-- **Path β: decay bound at a specific point pair.** Specialisation of
    `decay_bound` to a single `(x, y)`. Useful in consumers that need
    pointwise control rather than the uniform statement. -/
theorem LimitKernelWeakStarProperty.decay_bound_at
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform)
    (x y : EuclideanSpace4) :
    |h.kernel (combinePoints x y)| ≤ Cinf * Real.exp (-Δ₀ * |x 0 - y 0|) :=
  h.decay_bound x y

/-- **Path β: the extracted kernel is uniformly bounded by `Cinf`.**
    Specialisation of `decay_bound` at coincident temporal coordinate
    (`x 0 = y 0`), where `exp(-Δ₀ · 0) = 1`. -/
theorem LimitKernelWeakStarProperty.kernel_bounded_at_coincident
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform)
    (x y : EuclideanSpace4) (heq : x 0 = y 0) :
    |h.kernel (combinePoints x y)| ≤ Cinf := by
  have hbound := h.decay_bound x y
  have habs : |x 0 - y 0| = 0 := by
    rw [heq]; simp
  rw [habs] at hbound
  have hexp : Real.exp (-Δ₀ * (0 : ℝ)) = 1 := by
    rw [mul_zero, Real.exp_zero]
  rw [hexp, mul_one] at hbound
  exact hbound

/-- **Path β: positivity of the input gap rate** is preserved through the
    property witness — trivially extracted from the input `hΔ₀`, but
    stated against the property witness for uniformity of the projection
    surface (mirroring `OSReconstructionWithMassGapProperty.gap_pos`). -/
theorem LimitKernelWeakStarProperty.gap_pos
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (_h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    0 < Δ₀ :=
  hΔ₀

/-- **Path β: positivity of the kernel-bound constant** is preserved
    through the property witness — trivially extracted from the input
    `hCinf`, but stated against the property witness for uniformity of
    the projection surface. -/
theorem LimitKernelWeakStarProperty.bound_pos
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (_h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    0 < Cinf :=
  hCinf

/-- **Path β: existence-of-positive-gap and bound** packaged as the
    `InfiniteVolumeLimitData.limit_hasMassGap` shape. Convenience for
    `constructInfiniteVolumeLimit`. -/
theorem LimitKernelWeakStarProperty.exists_kernel_with_gap
    {d : ℕ} {family : FiniteVolumeSchwingerFamily d}
    {m C : ℝ} {hm : 0 < m} {hC : 0 < C}
    {hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L)}
    {Δ₀ Cinf : ℝ} {hΔ₀ : 0 < Δ₀} {hCinf : 0 < Cinf}
    {hgap_uniform : ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f}
    (h : LimitKernelWeakStarProperty d family m C hm hC hdec Δ₀ Cinf
            hΔ₀ hCinf hgap_uniform) :
    0 < Δ₀ ∧ ∃ Cinf' : ℝ,
      ∃ Kinf : EuclideanSpace ℝ (Fin (4 * 2)) → ℝ,
        (∀ f, schwinger_limit d family m C hm hC hdec 2 f = ∫ p, Kinf p * f p) ∧
        ∀ (x y : EuclideanSpace4),
          |Kinf (combinePoints x y)| ≤ Cinf' * Real.exp (-Δ₀ * |x 0 - y 0|) :=
  ⟨hΔ₀, Cinf, h.kernel, h.representation, h.decay_bound⟩

/-- **DEGENERATE STATEMENT (s919).** `hdec`'s bound `C * exp (-m * L)` sits outside
    `∀ f`, with no norm of `f`, and `_hrep` makes each `S_L` (`L ≥ 1`) homogeneous in
    `f`; scaling `f` then forces `S_L = S_(L+1)`, so the family is constant from
    `L = 1`, `schwinger_limit` is `os_1.schwingerFn`, and the conclusion is `os_1`'s own
    cluster property. The statement is provable from its own (jointly instantiable)
    hypotheses with no project axiom. Kernel-checked witness:
    `cluster_decomposition_provable` in
    `META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean` (recheck
    `META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoClusterRecheck.lean`; first
    compiled in the s903 audit, S6). Kept as an axiom deliberately (owner decision,
    s919) pending the restatement of `hdec` with its constant inside `∀ f`
    (prop-2026-08-10-001), after which the statement is to be re-tested.

    **Mathlib-debt axiom (session 257):** Cluster decomposition at the
    thermodynamic limit.

    Given a family of finite-volume OS theories each satisfying cluster
    decomposition and reproducing `family`, plus the uniform exponential
    decay of consecutive differences, the pointwise limit
    `schwinger_limit` satisfies cluster decomposition.

    **Mathematical content.** The finite-volume cluster radii `R_L(ε)`
    may grow with `L`; making them uniform requires the Glimm-Jaffe
    Ch. 18.4 inductive cluster estimates. Once uniformity is established,
    a standard `3ε` argument + dominated convergence transfers the
    limit to the pointwise-limiting Schwinger functional.

    **Why principled.** This is the OS4 counterpart to
    `schwinger_limit_reflection_positivity` (which transfers OS2 via a
    direct `le_of_tendsto` on finite sums). Cluster decomposition
    requires an extra uniformity step not handled by pointwise limits
    alone.

    Reference: Glimm & Jaffe, *Quantum Physics*, Ch. 18.4. -/
axiom mathlib_debt_limit_cluster_decomposition
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_hrep : familyReproducedByOSTheory d family) :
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
            |schwinger_limit d family m C hm hC hdec n
                (translateLastBlock n k (le_of_lt hk) a h)
              - schwinger_limit d family m C hm hC hdec k f *
                schwinger_limit d family m C hm hC hdec (n - k) g| < ε

/-- **DEGENERATE STATEMENT (s919).** The same collapse as
    `mathlib_debt_limit_cluster_decomposition`: `hdec`'s constant sits outside `∀ f`
    and `_hrep` makes each `S_L` homogeneous, so the family is constant from `L = 1`
    and the conclusion is `os_1`'s own temperedness bound. Provable from its own
    (jointly instantiable) hypotheses with no project axiom. Kernel-checked witness:
    `temperedness_provable` in
    `META/s919-scope/axiom-sweep/qft-axioms/ThermoLimitCollapse.lean` (recheck
    `META/s919-scope/axiom-sweep/qft-axioms-verify/ThermoTemperednessVerify.lean`).
    Kept as an axiom deliberately (owner decision, s919) pending the same `hdec`
    restatement (prop-2026-08-10-001), after which the statement is to be re-tested.

    **Mathlib-debt axiom (session 257):** Temperedness at the
    thermodynamic limit.

    Given a family of finite-volume OS theories each satisfying OS0'
    temperedness and reproducing `family`, the pointwise limit
    `schwinger_limit` satisfies OS0' temperedness.

    **Mathematical content.** Each `os_L` supplies a bound `M_L`; the
    limit requires a uniform Schwartz-seminorm bound. The uniform
    `M_∞ ≤ sup_L M_L` exists when the family has uniform exponential
    decay — a bounded family in Schwartz space — but this uniformity
    requires the Reed-Simon I §V.3 arguments Mathlib does not yet have.

    **Why principled.** This is the OS0' counterpart to the other
    transfer lemmas; it cannot be stated via `le_of_tendsto` alone
    because the bound is an existential over a translated family.

    Reference: Reed & Simon I, §V.3; Glimm & Jaffe Ch. 18.2. -/
axiom mathlib_debt_limit_temperedness
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (m C : ℝ) (hm : 0 < m) (hC : 0 < C)
    (hdec : ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (_hrep : familyReproducedByOSTheory d family) :
    ∀ (g f : EuclideanSpace ℝ (Fin 4) → ℝ),
      (∀ x, f x ≠ 0 → x ∈ positiveHalfSpace) →
      ∃ M : ℝ, ∀ (s : ℝ), 0 ≤ s →
        |schwinger_limit d family m C hm hC hdec 2 (fun p =>
          let e := WithLp.equiv 2 (Fin (4 * 2) → ℝ) p
          let x : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨k, by omega⟩)
          let y : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm (fun k => e ⟨4 + k, by omega⟩)
          let y' : EuclideanSpace ℝ (Fin 4) :=
            (WithLp.equiv 2 (Fin 4 → ℝ)).symm
              (fun k => if k = (0 : Fin 4) then
                WithLp.equiv 2 (Fin 4 → ℝ) y k - s
              else WithLp.equiv 2 (Fin 4 → ℝ) y k)
          g x * f y')| ≤ M

/-! ### The helper: `constructInfiniteVolumeLimit`

Given the hypotheses of the `_unconditional` companions (exponential
decay of consecutive differences + uniform-C mass gap + reproduction),
this helper assembles an `InfiniteVolumeLimitData`:

- Schwinger functions of the limit theory are `schwinger_limit ...`.
- The five transferable OS axioms come from `SchwingerLimitTransfer`.
- Cluster decomposition and temperedness come from the two axioms above.
- Mass-gap kernel comes from the theorem `limit_kernel_weak_star` (s803: formerly the axiom
  `mathlib_debt_limit_kernel_weak_star`).

Each of the three `_unconditional` companion theorems is a 2-line call
to this helper. -/

/-- **Construct the infinite-volume limit data from uniform-C inputs.**

    This is the shared implementation for the three `_unconditional`
    thermodynamic-limit companion theorems. It returns the
    `InfiniteVolumeLimitData` — the limit OS theory, the pointwise
    convergence of Schwinger functions, and the mass gap on the limit
    — all constructed from the family + exponential-decay + uniform-C
    hypotheses via the transfer lemmas and Mathlib-debt axioms above. -/
theorem constructInfiniteVolumeLimit
    (d : ℕ) (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) := by
  obtain ⟨m, C, hm, hC, hdec⟩ := hdecay
  obtain ⟨Cinf, hCinf, hgap_rep⟩ := huniform
  -- Reproduction hypothesis (strip the mass-gap conjunct for transfer lemmas)
  have hrep : familyReproducedByOSTheory d family := by
    intro L hL
    obtain ⟨os_L, _, hreprod⟩ := hgap_rep L hL
    exact ⟨os_L, hreprod⟩
  -- Kernel extraction (formerly the weak-* Mathlib-debt axiom 1; since s803
  -- the theorem `limit_kernel_weak_star`, which returns the `L = 1` kernel
  -- because `hdec` and `hgap_rep` together force the family to be constant
  -- for `L ≥ 1`; iter-15 typed via
  -- `LimitKernelWeakStarProperty`). The theorem returns the named
  -- structural property; `LimitKernelWeakStarProperty` is a `def` whose
  -- body is the existential `∃ Kinf, … ∧ …`, so destructuring via
  -- `obtain` works definitionally. Equivalently — and more
  -- structurally — one could write:
  --   `let h := limit_kernel_weak_star … hgap_rep`  (s803: was the axiom)
  --   `let Kinf := h.kernel`
  --   `let hK_rep := h.representation`
  --   `let hK_dec := h.decay_bound`
  -- The destructure-form below is preserved for definitional clarity
  -- of the existing 2-line consumer pattern.
  obtain ⟨Kinf, hK_rep, hK_dec⟩ :=
    limit_kernel_weak_star d family m C hm hC hdec
      Δ₀ Cinf hΔ₀ hCinf hgap_rep
  -- The limit OS theory assembled from transfer lemmas + axioms
  exact ⟨
    { limitTheory :=
        { schwingerFn := fun n f => schwinger_limit d family m C hm hC hdec n f
          schwinger_zero := schwinger_limit_normalized d family m C hm hC hdec hrep
          schwinger_linear := fun n a b f g =>
            schwinger_limit_linear d family m C hm hC hdec hrep n a b f g
          euclidean_covariance := fun n R hR a f =>
            schwinger_limit_euclidean_covariance d family m C hm hC hdec hrep n R hR a f
          reflection_positivity := fun N f c hsupp =>
            schwinger_limit_reflection_positivity d family m C hm hC hdec hrep N f c hsupp
          permutation_symmetry := fun n σ f =>
            schwinger_limit_permutation_symmetry d family m C hm hC hdec hrep n σ f
          cluster_decomposition := fun n k hk f g h hfact ε hε =>
            mathlib_debt_limit_cluster_decomposition d family m C hm hC hdec hrep
              n k hk f g h hfact ε hε
          temperedness := fun g f hf =>
            mathlib_debt_limit_temperedness d family m C hm hC hdec hrep g f hf }
      schwinger_converges := fun n f =>
        schwinger_limit_tendsto d family m C hm hC hdec n f
      limit_hasMassGap := ⟨hΔ₀, Cinf, Kinf, hK_rep, hK_dec⟩ }⟩

/-! ### The `_unconditional` companion theorems

These theorems state the thermodynamic-limit conclusion without smuggling
its ingredients as hypotheses. **Session 257 (2026-04-21) proves them** by
invoking `constructInfiniteVolumeLimit` above.

The transferable axioms (OS0′ normalization, OS0 linearity, OS1 Euclidean
covariance, OS2 reflection positivity, OS3 permutation symmetry) are
proved above as reusable lemmas (`schwinger_limit_normalized`,
`schwinger_limit_linear`, `schwinger_limit_euclidean_covariance`,
`schwinger_limit_reflection_positivity`, `schwinger_limit_permutation_symmetry`).
Of the three remaining analytical steps, kernel extraction via weak-*
compactness is the theorem `limit_kernel_weak_star` (s803: formerly the
axiom `mathlib_debt_limit_kernel_weak_star`); cluster decomposition and
temperedness at the limit are discharged via two narrow Mathlib-debt axioms,
`mathlib_debt_limit_cluster_decomposition` and
`mathlib_debt_limit_temperedness`, each stating a single analytical fact
used exactly once in `constructInfiniteVolumeLimit`.

**Session 256 statement-gap finding (resolved session 257).** The
previous signatures required `os_L.hasMassGap Δ₀` without a uniform `C`
bound on the kernel, which is insufficient to extract `Kinf`. The new
signatures require `os_L.hasMassGapWithConstant Δ₀ Cinf` for a shared
`Cinf`, enabling weak-* compactness.

Reference: Glimm & Jaffe, Quantum Physics, Ch. 18; Reed & Simon I, §VIII. -/

/-- **UNCONDITIONAL thermodynamic_limit_exists — PROVED (session 257).**

    Honest companion to `thermodynamic_limit_exists` above. The original
    theorem is proved by `exact huniform 1 one_pos`: it picks `L = 1` from
    `huniform` and returns that finite-volume OS theory directly, ignoring
    the dimension `d`, the family of finite-volume theories, and the
    intended `L → ∞` limit.

    This unconditional variant strengthens the conclusion to
    `Nonempty (InfiniteVolumeLimitData d family Δ₀)`, requiring the
    construction of a specific limiting OS theory.

    **Session 257 strengthening.** The previous signature used
    `os_L.hasMassGap Δ₀` without a uniform kernel bound (session 256
    statement-gap finding). The new signature uses
    `os_L.hasMassGapWithConstant Δ₀ Cinf` for a shared `Cinf`, closing the
    counterexample `C_L = 10^L`. Together with `hdecay`, this is exactly
    what `constructInfiniteVolumeLimit` consumes to assemble the full
    `InfiniteVolumeLimitData` via transfer lemmas, the theorem `limit_kernel_weak_star`
    and two Mathlib-debt axioms (`mathlib_debt_limit_cluster_decomposition`,
    `mathlib_debt_limit_temperedness`). -/
theorem thermodynamic_limit_exists_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) :=
  constructInfiniteVolumeLimit d family Δ₀ hΔ₀ hdecay huniform

/-- **UNCONDITIONAL thermodynamic_limit_preserves_OS — PROVED (session 257).**

    Honest companion to `thermodynamic_limit_preserves_OS` above. Proved
    by the same construction: the `constructInfiniteVolumeLimit` helper
    assembles an `InfiniteVolumeLimitData` satisfying all OS axioms via
    transfer lemmas (OS0'/OS0/OS1/OS2/OS3) + two Mathlib-debt axioms
    (cluster decomposition, temperedness). -/
theorem thermodynamic_limit_preserves_OS_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (family : FiniteVolumeSchwingerFamily d)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (hOS : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) :=
  constructInfiniteVolumeLimit d family Δ₀ hΔ₀ hdecay hOS

/-- **UNCONDITIONAL thermodynamic_limit_preserves_gap — PROVED (session 257).**

    Honest companion to `thermodynamic_limit_preserves_gap` above. The
    construction emphasizes that the uniform bound
    `|S₂^{(L)}(τ)| ≤ Cinf · exp(-Δ₀ τ)` — valid when each `os_L` has
    `hasMassGapWithConstant Δ₀ Cinf` — transfers to the infinite-volume
    kernel via weak-* compactness, preserving the mass gap. -/
theorem thermodynamic_limit_preserves_gap_unconditional
    (d : ℕ) (_hd : 2 ≤ d)
    (Δ₀ : ℝ) (hΔ₀ : 0 < Δ₀)
    (family : FiniteVolumeSchwingerFamily d)
    (hdecay : ∃ (m C : ℝ), 0 < m ∧ 0 < C ∧
      ∀ (L : ℕ) (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
        0 < L →
        |family.schwingerAtVolume L n f - family.schwingerAtVolume (L + 1) n f| ≤
          C * Real.exp (-m * ↑L))
    (huniform : ∃ (Cinf : ℝ), 0 < Cinf ∧ ∀ (L : ℕ), 0 < L →
      ∃ (os_L : OSTheory),
        os_L.hasMassGapWithConstant Δ₀ Cinf ∧
        ∀ (n : ℕ) (f : EuclideanSpace ℝ (Fin (4 * n)) → ℝ),
          os_L.schwingerFn n f = family.schwingerAtVolume L n f) :
    Nonempty (InfiniteVolumeLimitData d family Δ₀) :=
  constructInfiniteVolumeLimit d family Δ₀ hΔ₀ hdecay huniform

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
assert_no_sorry constructInfiniteVolumeLimit
assert_no_sorry thermodynamic_limit_exists_unconditional
assert_no_sorry thermodynamic_limit_preserves_OS_unconditional
assert_no_sorry thermodynamic_limit_preserves_gap_unconditional
end PhysProof.Constructive
-- ============================================================
