/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Countable real sets as diagonal point spectra + the zeta-ordinate operator (s711)

Two bricks on top of the s583-s634 diagonal spectral arc:

1. **General realization lemma.** Every countable set `S ⊆ ℝ` embeds in the
   point spectrum of a self-adjoint diagonal operator on `ℓ²(ℕ, ℂ)`: choose an
   enumeration `lam : ℕ → ℝ` with `S ⊆ range lam`
   (`Set.countable_iff_exists_subset_range`) and take the maximal diagonal
   operator `diagOpMax lam` (s596), which is self-adjoint
   (`diagOpMax_isSelfAdjoint`, s593/s596) and has every `lam k` as an
   eigenvalue (`diagOpMax_lam_mem_pointSpectrum`, s594/s596).

2. **The zeta-ordinate diagonal operator.** The zero set of the Riemann zeta
   function is discrete (`isDiscrete_riemannZetaZeros`, Mathlib) hence
   countable (ℂ is second-countable, so every subset is Lindelöf, and a
   Lindelöf discrete set is countable). Its image under `Complex.im` — the
   set of *ordinates* of the zeta zeros — is therefore countable, so brick 1
   applies: `zetaDiagonalOperator` is a self-adjoint unbounded operator on
   `ℓ²(ℕ, ℂ)` whose point spectrum contains the ordinate of every zero of
   zeta (`zetaZero_im_mem_pointSpectrum`).

## What this does and does not say (honesty)

`zetaDiagonalOperator` realizes the *one-directional* inclusion
`{ordinates of zeta zeros} ⊆ σₚ(T)` for a self-adjoint `T`. This is the
direction encoded by the `zerosAreEigenvalues` field of
`BerryKeatingOperator` (`Targets/RiemannHypothesis.lean`), and it is
**unconditionally realizable** — no Riemann Hypothesis, no Berry-Keating
construction, no number-theoretic input beyond countability of the zero set.
The mathematical content of the Hilbert-Polya / Berry-Keating program lies
entirely in the *converse* direction (every eigenvalue is an ordinate of a
zero, arising from a *natural* operator such as a quantization of `H = xp`)
together with the critical-line reconstruction `s = 1/2 + i·t`. Neither is
provided here, and neither is claimed. See the diagonal-instantiation
section of `Targets/RiemannHypothesis.lean` for the full statement-strength
discussion.

The enumeration `zetaOrdinateEnum` is produced by `Classical.choose` from
the countability witness — it is noncomputable and non-canonical (no
ordering or growth information is claimed). This is acceptable and
intentional: only the *set* `range zetaOrdinateEnum ⊇ {ordinates}` matters
for the point-spectrum inclusion.

## Axiom dependencies

* None. Until s808 `diagOpMax_isSelfAdjoint` inherited
  `nelson_analytic_vector_ess_self_adjoint_axiom` (AnalyticVector.lean) via
  the closure route `D_max = D̄`. It no longer does: the maximal
  multiplication operator is self-adjoint by the direct Riesz computation
  (`diagOpMax_isSelfAdjoint_direct`, DiagonalOperatorMaximal.lean), so this
  module's self-adjointness results are pure kernel.
* No new axioms are introduced by this module; the countability chain is
  pure Mathlib.

## References

* Berry & Keating, "H = xp and the Riemann zeros", Nonlinearity 12 (1999)
  295-301 (for what the diagonal operator does *not* achieve).
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3
  (multiplication operators, maximal domains).
* Mathlib `Mathlib.NumberTheory.LSeries.ZetaZeros` (discreteness of the
  zeta zero set, Huanyu Zheng 2026).
-/

/- @dashboard
id: diagonal_point_spectrum
label: Countable Sets as Point Spectra + Zeta-Ordinate Operator (DiagonalPointSpectrum)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Proves every countable S ⊆ ℝ embeds in the point spectrum of a self-adjoint diagonal operator on ℓ²(ℕ, ℂ), then instantiates it on the ordinates of the Riemann zeta zeros (countable via Mathlib discreteness + Lindelöf), giving zetaDiagonalOperator with every zeta-zero ordinate an eigenvalue.
relevance: Realizes unconditionally the one-directional inclusion {zeta-zero ordinates} ⊆ σₚ(T) encoded by the zerosAreEigenvalues field of BerryKeatingOperator in Targets/RiemannHypothesis.lean — no RH, no Berry-Keating construction needed. The in-file honesty section is load-bearing: the operator is a choice-produced witness with no naturality, and the entire Hilbert-Polya content lies in the unclaimed converse direction. Key theorems: exists_selfAdjoint_diag_pointSpectrum_superset, zetaZero_im_mem_pointSpectrum.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean, PhysProof/Targets/RiemannHypothesis.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
---
# Countable real sets as diagonal point spectra

Two s711 bricks: (1) every countable `S ⊆ ℝ` sits inside the point spectrum of
a self-adjoint `diagOpMax lam` via brute-force enumeration; (2) applied to the
countable set of Riemann-zeta-zero ordinates, `zetaDiagonalOperator` has every
ordinate as an eigenvalue. This is a *witness*, not a Hilbert–Polya operator —
the converse direction (every eigenvalue is an ordinate, from a natural
operator) is explicitly not claimed. Sorry-free, no new axioms. The
self-adjointness statement is pure kernel: until s808 it inherited the Nelson
axiom through the closure route, s808 removed that dependency (see Axiom
dependencies above), and s918 proved Nelson's theorem itself.
-/
/- PLAIN
Given any countable list of numbers, you can build a custom wind chime with one tube per entry so that every listed number rings; this file does exactly that for the heights of the Riemann zeta zeros. It is a made-to-order **witness**, and the file says so: the famous open dream (Hilbert-Polya) runs the other way — a naturally occurring instrument whose tones are precisely those heights and nothing extra — and that is explicitly not built here.
confidence: 82
breaks: the chime may also ring tones not on the list (the enumeration's range can be strictly larger), and self-adjointness has no chime counterpart
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="50" x2="72" y2="50" stroke="var(--text3)"/>
  <circle cx="20" cy="50" r="2.6" fill="var(--green)" stroke="none"/>
  <circle cx="34" cy="50" r="2.6" fill="var(--green)" stroke="none"/>
  <circle cx="48" cy="50" r="2.6" fill="var(--green)" stroke="none"/>
  <circle cx="62" cy="50" r="2.6" fill="var(--green)" stroke="none"/>
  <line x1="20" y1="38" x2="20" y2="26" stroke="var(--green)" stroke-width="2"/>
  <line x1="34" y1="38" x2="34" y2="22" stroke="var(--green)" stroke-width="2"/>
  <line x1="48" y1="38" x2="48" y2="30" stroke="var(--green)" stroke-width="2"/>
  <line x1="62" y1="38" x2="62" y2="26" stroke="var(--green)" stroke-width="2"/>
  <text x="8" y="66" font-size="7" fill="var(--green)" stroke="none">each dot owns a genuine eigenvector</text>
  <text x="8" y="76" font-size="7" fill="var(--text3)" stroke="none">point spectrum, exactly the atoms</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
import Mathlib.NumberTheory.LSeries.ZetaZeros
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

namespace UnboundedOperator

/-! ### Brick 1 — every countable `S ⊆ ℝ` is inside a self-adjoint diagonal
point spectrum -/

/-- **Countable real sets embed in self-adjoint diagonal point spectra.**
For every countable `S ⊆ ℝ` there is an eigenvalue sequence `lam : ℕ → ℝ`
whose maximal diagonal operator `diagOpMax lam` on `ℓ²(ℕ, ℂ)` is
self-adjoint and has every `t ∈ S` (as a real point on the complex line)
in its point spectrum.

Math context: this is the elementary converse-free half of spectral
realization — a countable set can always be *placed inside* a point
spectrum by brute-force enumeration; no structure of `S` beyond
countability is used, and the operator has no naturality. The point
spectrum of `diagOpMax lam` is exactly `range (lam ·  : ℂ)`
(`diagOpMax_pointSpectrum`), which may strictly contain `S`'s copy. -/
theorem exists_selfAdjoint_diag_pointSpectrum_superset (S : Set ℝ)
    (hS : S.Countable) :
    ∃ lam : ℕ → ℝ, (diagOpMax lam).IsSelfAdjoint ∧
      ∀ t ∈ S, (t : ℂ) ∈ (diagOpMax lam).pointSpectrum := by
  obtain ⟨lam, hsub⟩ := Set.countable_iff_exists_subset_range.mp hS
  refine ⟨lam, diagOpMax_isSelfAdjoint lam, fun t ht => ?_⟩
  obtain ⟨k, rfl⟩ := hsub ht
  exact diagOpMax_lam_mem_pointSpectrum lam k

/-- Corollary form quantifying over the operator rather than the eigenvalue
sequence: every countable `S ⊆ ℝ` sits inside the point spectrum of *some*
self-adjoint unbounded operator on `ℓ²(ℕ, ℂ)`. -/
theorem exists_selfAdjoint_pointSpectrum_superset (S : Set ℝ)
    (hS : S.Countable) :
    ∃ T : UnboundedOperator DiagH, T.IsSelfAdjoint ∧
      ∀ t ∈ S, (t : ℂ) ∈ T.pointSpectrum := by
  obtain ⟨lam, hsa, hmem⟩ := exists_selfAdjoint_diag_pointSpectrum_superset S hS
  exact ⟨diagOpMax lam, hsa, hmem⟩

/-! ### Brick 2 — countability of the zeta zero set and its ordinates -/

/-- **The zero set of the Riemann zeta function is countable.**
Mathlib provides discreteness (`isDiscrete_riemannZetaZeros`); ℂ is
second-countable, hence hereditarily Lindelöf, and a Lindelöf discrete
set is countable. -/
theorem countable_riemannZetaZeros : riemannZetaZeros.Countable :=
  (HereditarilyLindelofSpace.isLindelof riemannZetaZeros).countable_of_isDiscrete
    isDiscrete_riemannZetaZeros

/-- **The ordinates (imaginary parts) of the zeta zeros form a countable
subset of ℝ** — the image of the countable zero set under `Complex.im`. -/
theorem countable_im_riemannZetaZeros :
    (Complex.im '' riemannZetaZeros).Countable :=
  countable_riemannZetaZeros.image Complex.im

/-- **A (choice-produced) enumeration of the zeta-zero ordinates.**
`Classical.choose` applied to the countability witness: a sequence
`ℕ → ℝ` whose range contains every ordinate of every zeta zero.

NOTE: non-canonical — no ordering, growth, or multiplicity information is
claimed, and the range may strictly contain the ordinate set (this is
harmless: only the ⊇-direction is consumed downstream). The ordinates of
the *trivial* zeros (all `0`, since the trivial zeros `-2, -4, …` are
real) are included; again harmless for the one-directional inclusion. -/
noncomputable def zetaOrdinateEnum : ℕ → ℝ :=
  Classical.choose
    (Set.countable_iff_exists_subset_range.mp countable_im_riemannZetaZeros)

/-- The defining property of `zetaOrdinateEnum`: its range covers every
ordinate of every zeta zero. -/
theorem zetaOrdinateEnum_covers :
    Complex.im '' riemannZetaZeros ⊆ Set.range zetaOrdinateEnum :=
  Classical.choose_spec
    (Set.countable_iff_exists_subset_range.mp countable_im_riemannZetaZeros)

/-! ### The zeta-ordinate diagonal operator -/

/-- **The zeta-ordinate diagonal operator** — the maximal diagonal operator
on `ℓ²(ℕ, ℂ)` whose eigenvalue sequence enumerates the ordinates of the
Riemann zeta zeros.

This is a *witness*, not a Hilbert-Polya operator: it is self-adjoint and
its point spectrum contains every zeta-zero ordinate
(`zetaZero_im_mem_pointSpectrum`), but it carries no converse (its
eigenvalues need not all be ordinates of nontrivial zeros — e.g. the
trivial-zero ordinate `0` is present) and no naturality (it is built from
a choice-produced enumeration, not from a quantization of `H = xp`). -/
noncomputable def zetaDiagonalOperator : UnboundedOperator DiagH :=
  diagOpMax zetaOrdinateEnum

/-- **The zeta-ordinate diagonal operator is self-adjoint** — immediate
from `diagOpMax_isSelfAdjoint`, which is pure kernel since s808 (the Nelson
analytic-vector dependency it used to inherit through the closure route is
gone; see the module docstring). -/
theorem zetaDiagonalOperator_isSelfAdjoint :
    zetaDiagonalOperator.IsSelfAdjoint :=
  diagOpMax_isSelfAdjoint zetaOrdinateEnum

/-- **Every zeta-zero ordinate is an eigenvalue of the zeta-ordinate
diagonal operator.** For every `s : ℂ` with `riemannZeta s = 0`, the
ordinate `s.im` (as a complex number on the real line) lies in the point
spectrum of `zetaDiagonalOperator`.

This is the unconditional one-directional inclusion consumed by the
`zerosAreEigenvalues` field of `BerryKeatingOperator`
(`Targets/RiemannHypothesis.lean`). -/
theorem zetaZero_im_mem_pointSpectrum {s : ℂ} (hs : riemannZeta s = 0) :
    (s.im : ℂ) ∈ zetaDiagonalOperator.pointSpectrum := by
  have hmem : s.im ∈ Complex.im '' riemannZetaZeros :=
    ⟨s, mem_riemannZetaZeros.mpr hs, rfl⟩
  obtain ⟨k, hk⟩ := zetaOrdinateEnum_covers hmem
  rw [← hk]
  exact diagOpMax_lam_mem_pointSpectrum zetaOrdinateEnum k

-- ============================================================
-- INLINE VALIDATION
-- ============================================================

#check @exists_selfAdjoint_diag_pointSpectrum_superset
#check @exists_selfAdjoint_pointSpectrum_superset
#check @countable_riemannZetaZeros
#check @countable_im_riemannZetaZeros
#check @zetaOrdinateEnum_covers
#check @zetaDiagonalOperator_isSelfAdjoint
#check @zetaZero_im_mem_pointSpectrum

-- Brick 1 instantiated on a concrete countable set: the natural numbers in ℝ.
example : ∃ T : UnboundedOperator DiagH, T.IsSelfAdjoint ∧
    ∀ t ∈ Set.range (fun n : ℕ => (n : ℝ)), (t : ℂ) ∈ T.pointSpectrum :=
  exists_selfAdjoint_pointSpectrum_superset _ (Set.countable_range _)

-- Brick 1 instantiated on the empty set (degenerate but well-typed).
example : ∃ lam : ℕ → ℝ, (diagOpMax lam).IsSelfAdjoint ∧
    ∀ t ∈ (∅ : Set ℝ), (t : ℂ) ∈ (diagOpMax lam).pointSpectrum :=
  exists_selfAdjoint_diag_pointSpectrum_superset ∅ Set.countable_empty

-- Axiom hygiene: the countability chain and the point-spectrum membership
-- are standard-axioms-only (point-spectrum membership never invokes
-- self-adjointness). The self-adjointness statement is standard-axioms-only
-- too: before s808 it inherited the Nelson axiom through the closure route,
-- and since s918 Nelson's theorem is itself a theorem (AnalyticVector.lean).
#print axioms countable_im_riemannZetaZeros
#print axioms zetaZero_im_mem_pointSpectrum
#print axioms zetaDiagonalOperator_isSelfAdjoint

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof.UnboundedOperator
assert_no_sorry exists_selfAdjoint_diag_pointSpectrum_superset
assert_no_sorry exists_selfAdjoint_pointSpectrum_superset
assert_no_sorry countable_riemannZetaZeros
assert_no_sorry countable_im_riemannZetaZeros
assert_no_sorry zetaZero_im_mem_pointSpectrum
end PhysProof.UnboundedOperator
-- ============================================================
