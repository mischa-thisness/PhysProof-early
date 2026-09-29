/- @dashboard
id: bf_bridge
label: It<->Bit Bridge
phase: 0
difficulty: hard
blocks: ym_mass_gap
blockedBy: bf_it_from_bit, spectral_measure
milestone: true
desc: Bridge connecting discrete FiniteSpectrumHasGap (from BF computation) to continuous HasMassGap (from spectral theory). Blocks ym_mass_gap at the import level only — it feeds the yang_mills_it_from_bit corollary, not the gap theorems' proofs.
relevance: The forward direction: a continuous mass gap implies the BF detector finds a gap in any faithful finite approximation. The reverse holds only under a uniform gap Delta_0 across ALL embeddable rational approximations — a hypothesis quantifying over infinitely many spectra, which no finite set of BF runs can certify — so bits witness the gap but cannot establish it. The formal "It <-> Bit" at the level of spectral theory, asymmetry stated honestly.
diffRationale: 0 open sorrys. Forward (it_from_bit_bridge) proved. Reverse (bit_implies_it_unconditional, session 258) proved — strengthened signature with uniform Δ₀ and excited-state quantifier. The legacy `bit_implies_it` (weak signature, exfalso-closed via unsatisfiable instantiation at [0]) was removed session 269 as vacuous-exfalso. Since s913 both halves of the support equation are theorems (the vanishing theorem, retired first on the Mac-seat line 2026-09-27 and independently here; spectralMeasure_supportsSpectrum), so the bridge rests on the kernel's three axioms only; hypothesis-free companions (…_unconditional, bit_implies_it_of_uniform_gap) drop the hE_support binder.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
url: https://en.wikipedia.org/wiki/Spectral_theorem
links:
  - Spectral theorem | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Spectral gap (physics) | https://en.wikipedia.org/wiki/Spectral_gap_(physics) | wiki
  - It from bit | https://en.wikipedia.org/wiki/It_from_bit | wiki
  - Mass gap | https://en.wikipedia.org/wiki/Mass_gap | wiki
  - Clay: Yang-Mills Mass Gap | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Projection-valued measure | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Mathlib: Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
---
# It from Bit Bridge: Discrete <-> Continuous Mass Gap

This file bridges the discrete `FiniteSpectrumHasGap` predicate from the
"[It from Bit](https://en.wikipedia.org/wiki/It_from_bit)" module to the
continuous `HasMassGap` definition from the
[spectral measure](https://en.wikipedia.org/wiki/Projection-valued_measure)
module.

The key insight: a finite integer spectrum can be embedded into the
[spectrum](https://en.wikipedia.org/wiki/Spectrum_(functional_analysis))
sigma(T) of a self-adjoint operator T (viewed as a subset of C via the
inclusion N -> Z -> C). When such an embedding exists, a continuous
[mass gap](https://en.wikipedia.org/wiki/Mass_gap) implies a discrete
gap, and conversely, uniform discrete gaps imply a continuous gap.

## Main definitions

* `PhysProof.FiniteSpectrumEmbedsInSpectrum` -- a finite ℕ-spectrum embeds in sigma(T)
* `PhysProof.RationalSpectrum` -- a finite list of rational energy levels
* `PhysProof.RationalSpectrumEmbedsInSpectrum` -- a finite ℚ-spectrum embeds in sigma(T)
* `PhysProof.RationalSpectrumHasGap` -- a ℚ-spectrum has a gap of width Δ

## Main results

* `PhysProof.it_from_bit_bridge` -- continuous gap implies discrete ℕ gap (forward)
* `PhysProof.bit_implies_it_unconditional` -- uniform discrete ℚ gaps imply continuous gap (reverse)

## Why ℕ forward, ℚ reverse?

The forward direction only needs ℕ ⊂ ℝ: if the continuous gap is Δ > 1,
then integers in σ(T) must be 0 or ≥ ⌈Δ⌉ (embedding preserves the gap).
The reverse direction needs to approximate *arbitrary* real spectral values,
which requires density — ℚ is dense in ℝ, ℕ is not. This asymmetry is
fundamental: embedding is easier than approximation.

## Connection to Yang-Mills

This is the critical link between the computational "It from Bit" module
and the analytical [Yang-Mills mass gap](https://www.claymath.org/millennium/yang-mills-the-maths-gap/)
problem. If the Yang-Mills Hamiltonian has `HasMassGap`, then any finite
integer approximation of its spectrum satisfies `FiniteSpectrumHasGap`,
which (by `it_from_bit`) means the BF gap detector outputs 1.

The reverse direction holds only under a strictly stronger hypothesis: a
*uniform* gap Δ₀ across ALL embeddable rational spectra — a condition
quantifying over infinitely many spectra, which no finite set of BF runs
can certify (finite-size gaps can close in the limit). Bits witness the
gap; they cannot establish it. The reverse bridge is a reformulation of
the mass gap, not a computational route to it — Wheeler's thesis made
rigorous, asymmetry included, at the level of
[spectral theory](https://en.wikipedia.org/wiki/Spectral_theorem).
-/

/- NARRATIVE
The It-from-Bit bridge formalizes Wheeler's thesis at the level of spectral theory,
connecting the discrete world of finite computations to the continuous world of
operator spectra. The forward direction (it_from_bit_bridge) shows that a continuous
mass gap implies any finite integer approximation of the spectrum has a discrete gap.
The reverse direction (bit_implies_it_unconditional) shows that if a BF program finds
gaps in ALL finite rational approximations with a uniform lower bound, the continuous
operator must have a mass gap -- using the density of Q in R for a contrapositive argument. The asymmetry between N-forward
and Q-reverse is fundamental: embedding (N -> R) is easier than approximation
(R -> Q), reflecting the deep distinction between discretization and reconstruction.
This bridge is the formal content of "physics emerges from information."
-/

/- PLAIN
Imagine checking whether an empty 'no-go' band of heights sits just above the floor of a staircase. A **coarse ruler** marked only at whole numbers can confirm the band looks clear at its marks but may step right over something hiding between them; a **fine ruler** with marks packed everywhere (the rational numbers) can pin down whether anything truly sits in the band. This file proves both halves of that intuition for the **mass gap** of a quantum operator: a genuinely empty band forces every coarse reading to show it, and enough agreeing fine readings force the band to be genuinely empty.
confidence: 70
breaks: Rulers omit the projection-valued spectral measure actually being read, and both support facts (every point of the spectrum carries spectral mass nearby; spectrum-free bands carry none) are theorems since s913, while the original bridge theorems keep the support binder for their callers and their companions drop it.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="28" y1="62" x2="52" y2="62" stroke="var(--text2)"/>
  <line x1="28" y1="42" x2="52" y2="42" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="40" cy="62" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="40" cy="34" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <line x1="14" y1="16" x2="14" y2="64" stroke="var(--text2)"/>
  <line x1="8" y1="62" x2="14" y2="62" stroke="var(--text2)"/>
  <line x1="8" y1="38" x2="14" y2="38" stroke="var(--text2)"/>
  <line x1="8" y1="18" x2="14" y2="18" stroke="var(--text2)"/>
  <line x1="66" y1="16" x2="66" y2="64" stroke="var(--amber)"/>
  <line x1="66" y1="61" x2="71" y2="61" stroke="var(--amber)"/>
  <line x1="66" y1="55" x2="71" y2="55" stroke="var(--amber)"/>
  <line x1="66" y1="49" x2="71" y2="49" stroke="var(--amber)"/>
  <line x1="66" y1="43" x2="71" y2="43" stroke="var(--amber)"/>
  <line x1="66" y1="33" x2="71" y2="33" stroke="var(--amber)"/>
  <line x1="66" y1="23" x2="71" y2="23" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon Vol I, Thm VII.2 (spectrum = support of spectral measure)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5

PAPER: [Boolos, Burgess, Jeffrey, Computability and Logic; Project-specific AST formalization](https://doi.org/10.1017/CBO9780511804076)
  url: https://doi.org/10.1017/CBO9780511804076
  doi: 10.1017/CBO9780511804076

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149
-/

import PhysProof.Foundations.ItFromBit.ItFromBit
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

set_option autoImplicit false

namespace PhysProof

open Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A finite integer spectrum (a `List Nat`) embeds in the spectrum σ(T)
of an unbounded operator T if every energy level in the list, when cast
to ℂ via ℕ → ℂ, lies in T.spectrum.

The cast chain is ℕ → ℂ (Lean provides this coercion through
ℕ → ℤ → ℚ → ℝ → ℂ). -/
def FiniteSpectrumEmbedsInSpectrum (spec : FiniteSpectrum)
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) : Prop :=
  ∀ e ∈ spec, ((e : Nat) : ℂ) ∈ T.spectrum

/-! ## Helper: Spectrum–Spectral Measure Connection

The fundamental connection between the set-theoretic spectrum σ(T) and
the spectral measure E is: a real value λ lies in σ(T) if and only if E
has nonzero measure in every neighborhood of λ (Reed & Simon Vol. I,
Thm VII.2). This is a consequence of the spectral theorem (T = ∫ λ dE(λ)).

Until session 913 the spectral theorem for unbounded operators was not in
PhysProof, so rather than sorry this connection the bridge theorems below take
it as an explicit hypothesis `hE_support`. Since s913 both directions are
theorems: the "⊇" direction captured by the predicate below is
`spectralMeasure_supportsSpectrum` (every spectral measure satisfies it; from
the Borel-grade converse support lemma, `BorelGradeUnbounded.lean` §12), and the
"⊆" direction is `mathlib_debt_spectralMeasure_vanishes_off_spectrum`. The
bridge theorems keep their `hE_support` binders, so no caller changes; the
section "The support hypothesis, discharged" at the end of this file states them
without it. -/

/-- The spectral measure E supports the spectrum of T: every point
of σ(T) ∩ ℝ has nonzero E-measure in every open neighborhood.

This is one direction of Reed & Simon Vol. I, Thm VII.2:
  l in sigma(T) implies E((l-e, l+e)) is nonzero for all e > 0
The converse (no spectrum in a band forces zero measure on it: supp E is contained
in sigma(T)) is the theorem `mathlib_debt_spectralMeasure_vanishes_off_spectrum` below.
This direction's contrapositive (a band of zero measure puts l in the resolvent set)
is `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`.

This property is guaranteed by the spectral theorem (T = integral l dE(l))
for any spectral measure of a self-adjoint T, and since s913 it is a theorem:
`spectralMeasure_supportsSpectrum`. It was stated
as a separate predicate so that the bridge theorems below can be
fully proved once this single spectral-theoretic fact is established. -/
def SpectralMeasureSupportsSpectrum
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε → E.pvm.proj (Ioo (l - ε) (l + ε)) ≠ OrthogonalProjection.zero

/-- **PROVED (session 913): every legacy spectral measure supports the spectrum.** The
single spectral-theoretic fact this predicate was split out to wait for. A real spectral
point `l` has nonzero projection on every band `(l − ε, l + ε)`: the all-sets projection of
the band IS the Borel projection of the restriction (`toBorelPVM_proj`, `rfl`),
`T = ∫ λ dE_B` (`eq_unbOperatorB_of_spectralMeasure`), and a band of projection zero would
put `l` in the resolvent set (`BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`,
`BorelGradeUnbounded.lean` §12). Reed & Simon Vol. I, Thm VII.2, the `⊇` half. -/
theorem spectralMeasure_supportsSpectrum {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasure T hsa) : SpectralMeasureSupportsSpectrum E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have h0' : E.pvm.toBorelPVM.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo
      = OrthogonalProjection.zero := h0
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm.toBorelPVM l ε hε h0'
  rw [← hT] at hres
  exact hl hres

/-- If T has a mass gap Δ > 0 (spectral measure vanishes on (0, Δ)),
then no element of σ(T) can be a positive real number less than Δ.

**Proof:** By `hE_support`, r ∈ σ(T) implies E((r-ε, r+ε)) ≠ 0 for
all ε > 0. Choose ε = min(r, Δ - r) / 2 > 0 (since 0 < r < Δ), so
that (r-ε, r+ε) ⊆ (0, Δ). Then HasMassGap gives E((r-ε, r+ε)) = 0,
a contradiction.

**Reference:** Reed & Simon Vol. I, Thm VII.2. -/
theorem spectrum_avoids_gap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum)
    (hE_support : SpectralMeasureSupportsSpectrum E) : False := by
  -- Choose ε = min(r, Δ - r) / 2, which is positive since 0 < r < Δ
  have hΔr : 0 < Δ - r := by linarith
  set ε := min r (Δ - r) / 2 with hε_def
  have hε_pos : 0 < ε := by positivity
  -- By hE_support, E((r-ε, r+ε)) ≠ 0
  have hE_nonzero := hE_support r hr_spec ε hε_pos
  -- Show (r-ε, r+ε) ⊆ (0, Δ)
  have hε_le_r : ε ≤ r := by
    simp only [hε_def]
    exact le_trans (div_le_div_of_nonneg_right (min_le_left r (Δ - r)) (by positivity))
      (div_le_self (le_of_lt hr_pos) (by norm_num))
  have hε_le_Δr : ε ≤ Δ - r := by
    simp only [hε_def]
    exact le_trans (div_le_div_of_nonneg_right (min_le_right r (Δ - r)) (by positivity))
      (div_le_self (le_of_lt hΔr) (by norm_num))
  have h_sub : Ioo (r - ε) (r + ε) ⊆ Ioo 0 Δ := by
    intro x ⟨hxl, hxr⟩
    exact ⟨by linarith, by linarith⟩
  -- By HasMassGap, E(S) = 0 for any S ⊆ (0, Δ)
  have hE_zero := hgap.2.1 (Ioo (r - ε) (r + ε)) h_sub
  -- Contradiction
  exact hE_nonzero hE_zero

/-- **Forward direction: Continuous gap implies discrete gap.**

If a self-adjoint operator T has a continuous mass gap Δ > 0 (in the
sense of spectral measures), and a finite integer spectrum embeds in σ(T),
then there exists a discrete gap Δ_fin such that the finite spectrum
has a gap of width Δ_fin.

The idea: if the spectral measure vanishes on (0, Δ), then any integer
energy level in σ(T) must be either 0 or ≥ ⌈Δ⌉. This gives a discrete
gap of width at least ⌈Δ⌉ ≥ 2 (since Δ > 0 and we're working with
natural numbers).

**Hypotheses:** We require that the vacuum energy 0 is in the spectrum
(`h0 : (0 : Nat) ∈ spec`), that there exists an excited state at energy
≥ 2 (`hexcited : ∃ e ∈ spec, 2 ≤ e`), and that the mass gap is large
enough to be detected on the integer lattice (`hΔ_large : 1 < Δ`).
These conditions are physically natural: the vacuum state and at least
one massive particle must appear in any finite approximation, and the
gap must be larger than the lattice spacing.

**Dependence on `spectrum_avoids_gap`:** This proof uses the
spectrum–spectral-measure support connection (Reed & Simon Vol. I,
Thm VII.2), passed as the hypothesis `hE_support` (a theorem since s913,
`spectralMeasure_supportsSpectrum`; `it_from_bit_bridge_unconditional` drops the
binder). Each natural-number
energy level e > 0 in the embedded spectrum is shown to satisfy e ≥ 2
by contradiction: if 0 < e < Δ (as a real), then (e : ℝ) lies in the
spectral gap (0, Δ), contradicting `spectrum_avoids_gap`. -/
theorem it_from_bit_bridge (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ)
    (hE_support : SpectralMeasureSupportsSpectrum E) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  -- Choose Δ_fin = 2 (the minimum discrete gap)
  refine ⟨2, ?_⟩
  refine ⟨h0, le_refl 2, ?_, ?_⟩
  -- Every element is 0 or ≥ 2
  · intro e he
    -- e is a natural number in spec, so (e : ℂ) ∈ T.spectrum
    by_cases he0 : e = 0
    · exact Or.inl he0
    · right
      -- e > 0 as a nat
      have he_pos : 0 < e := Nat.pos_of_ne_zero he0
      -- If e = 1, then (1 : ℝ) ∈ (0, Δ) since 0 < 1 < Δ (because 1 < Δ)
      -- spectrum_avoids_gap gives False. So e ≥ 2.
      by_contra h_lt
      push_neg at h_lt
      -- e < 2, combined with e > 0 and e : Nat, gives e = 1
      interval_cases e
      -- e = 1: apply spectrum_avoids_gap with r = 1
      -- hembed gives ((1 : Nat) : ℂ) ∈ T.spectrum
      -- spectrum_avoids_gap needs ((1 : ℝ) : ℂ) ∈ T.spectrum
      -- These are equal: Nat.cast to ℂ factors through ℝ
      have h_spec : ((1 : ℝ) : ℂ) ∈ T.spectrum := by
        have := hembed 1 he
        simp only [Nat.cast_one] at this
        exact this
      exact spectrum_avoids_gap T hsa E Δ hgap 1 one_pos hΔ_large h_spec hE_support
  -- There exists an element ≥ Δ_fin = 2
  · exact hexcited

/-! ## Borel-grade twins (s797, 2026-08-06 audit P0)

The Clay-flagship `WightmanTheory.hasMassGap` migrated in s797 from the
all-sets `HasMassGap` (CH-unsatisfiable at continuous spectrum, s733
Banach–Kuratowski) to the Borel-grade `HasMassGapB`. The three
declarations below are the Borel-grade twins of `SpectralMeasureSupportsSpectrum` /
`spectrum_avoids_gap` / `it_from_bit_bridge`, consumed by
`yang_mills_it_from_bit` (`YangMillsMassGap.lean`). The legacy trio above
stays for the legacy-grade construction roads (diagonal, tight-binding).
The proofs are ports: the only sets ever sampled are open intervals, which
are measurable — the all-sets quantification was never used. -/

/-- Borel-grade twin of `SpectralMeasureSupportsSpectrum` (s797): every
spectral point is supported by the measure — projections onto small
intervals around spectrum points are nonzero. -/
def SpectralMeasureSupportsSpectrumB
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) : Prop :=
  ∀ (l : ℝ), (↑l : ℂ) ∈ T.spectrum →
    ∀ ε : ℝ, 0 < ε →
      E.pvm.proj (Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero

/-- **PROVED (session 913): every Borel spectral measure supports the spectrum** —
contrapositive of `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` after `T = ∫ λ dE`
(`eq_unbOperatorB_of_representsBW`). -/
theorem spectralMeasureB_supportsSpectrumB {T : UnboundedOperator H} {hsa : T.IsSelfAdjoint}
    (E : SpectralMeasureB T hsa) : SpectralMeasureSupportsSpectrumB E := by
  intro l hl ε hε h0
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres := BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero E.pvm l ε hε h0
  rw [← hT] at hres
  exact hl hres

/-- Borel-grade twin of `spectrum_avoids_gap` (s797): if `T` has a
Borel-grade mass gap `Δ > 0`, no spectral point lies in `(0, Δ)`.
Same proof; the sampled interval carries `measurableSet_Ioo`. -/
theorem spectrum_avoids_gapB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum)
    (hE_support : SpectralMeasureSupportsSpectrumB E) : False := by
  have hΔr : 0 < Δ - r := by linarith
  set ε := min r (Δ - r) / 2 with hε_def
  have hε_pos : 0 < ε := by positivity
  have hE_nonzero := hE_support r hr_spec ε hε_pos
  have hε_le_r : ε ≤ r := by
    simp only [hε_def]
    exact le_trans (div_le_div_of_nonneg_right (min_le_left r (Δ - r)) (by positivity))
      (div_le_self (le_of_lt hr_pos) (by norm_num))
  have hε_le_Δr : ε ≤ Δ - r := by
    simp only [hε_def]
    exact le_trans (div_le_div_of_nonneg_right (min_le_right r (Δ - r)) (by positivity))
      (div_le_self (le_of_lt hΔr) (by norm_num))
  have h_sub : Ioo (r - ε) (r + ε) ⊆ Ioo 0 Δ := by
    intro x ⟨hxl, hxr⟩
    exact ⟨by linarith, by linarith⟩
  have hE_zero := hgap.2.1 (Ioo (r - ε) (r + ε)) measurableSet_Ioo h_sub
  exact hE_nonzero hE_zero

/-- Borel-grade twin of `it_from_bit_bridge` (s797): a continuous
Borel-grade mass gap forces a discrete gap on any embedded finite integer
spectrum — the property the BF gap detector decides. Consumed by
`yang_mills_it_from_bit` since the s797 flagship migration. -/
theorem it_from_bit_bridgeB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ)
    (hE_support : SpectralMeasureSupportsSpectrumB E) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin := by
  refine ⟨2, ?_⟩
  refine ⟨h0, le_refl 2, ?_, ?_⟩
  · intro e he
    by_cases he0 : e = 0
    · exact Or.inl he0
    · right
      have he_pos : 0 < e := Nat.pos_of_ne_zero he0
      by_contra h_lt
      push_neg at h_lt
      interval_cases e
      have h_spec : ((1 : ℝ) : ℂ) ∈ T.spectrum := by
        have := hembed 1 he
        simp only [Nat.cast_one] at this
        exact this
      exact spectrum_avoids_gapB T hsa E Δ hgap 1 one_pos hΔ_large h_spec hE_support
  · exact hexcited

/-! ## Rational Spectrum for the Reverse Direction

The forward direction (`it_from_bit_bridge`) correctly uses `FiniteSpectrum = List ℕ`:
if the continuous spectrum has a gap, then any finite integer subset must also have a
gap, because ℕ ⊂ ℝ ⊂ ℂ and the integer lattice is a subset of the spectrum.

The reverse direction requires a stronger hypothesis. Natural numbers only test integer
points of σ(T), so "every ℕ-embedding has a gap" reduces to "no natural number lies
in σ(T) ∩ (0, ∞)" — necessary but not sufficient for a continuous mass gap, since
the spectrum could contain non-integer reals in (0, ∞).

Using `ℚ` fixes this: the rationals are dense in ℝ, so if every rational embedding
has a gap, a contrapositive argument shows the continuous spectrum must also have a gap.
Specifically, if there were a spectral value r ∈ (0, Δ), then by ℚ-density we could
find q ∈ ℚ with |q - r| < ε, giving a rational spectral embedding that violates the
gap condition.

Note: We define `RationalSpectrum` and its predicates locally here rather than modifying
`FiniteSpectrum` in GapDetector.lean, because the BF gap detector machinery legitimately
operates on natural numbers (BF cell values are bytes ≅ ℕ). -/

/-- A rational spectrum: a finite list of rational energy levels.
Used in the reverse direction of the It-from-Bit bridge where ℚ-density is needed. -/
abbrev RationalSpectrum := List ℚ

/-- A rational spectrum embeds in the spectrum σ(T) of an unbounded operator T
if every rational energy level in the list, when cast to ℂ via ℚ → ℝ → ℂ,
lies in T.spectrum. -/
def RationalSpectrumEmbedsInSpectrum (spec : RationalSpectrum)
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) : Prop :=
  ∀ e ∈ spec, ((e : ℝ) : ℂ) ∈ T.spectrum

/-- A rational spectrum has a gap of width Δ if:
1. The ground state (0) is present.
2. Δ > 0 (as a rational).
3. Every energy level is either 0 or ≥ Δ.
4. At least one energy level ≥ Δ exists (the spectrum is nontrivial).

This mirrors `FiniteSpectrumHasGap` but uses ℚ instead of ℕ, and requires
Δ > 0 (not Δ ≥ 2, since rationals can express non-integer gap widths). -/
def RationalSpectrumHasGap (spec : RationalSpectrum) (Δ : ℚ) : Prop :=
  (0 : ℚ) ∈ spec ∧ 0 < Δ ∧ (∀ e ∈ spec, e = 0 ∨ Δ ≤ e) ∧ (∃ e ∈ spec, Δ ≤ e)

/-! ### Reverse direction: Uniform rational discrete gaps imply continuous gap.

Previously stated as `bit_implies_it` — a theorem with a weak signature
(`hgap : ∀ spec, ... → ∃ Δ, RationalSpectrumHasGap spec Δ`) that gave a
per-spec gap with no uniform lower bound. That signature was proved only
by `exfalso` from an unsatisfiable `hgap [0]` instantiation (applying it
to the singleton spec `[0]` demands both `0 < Δ` and `∃ e ∈ [0], Δ ≤ e`,
the latter forcing `Δ ≤ 0`). Removed in session 269 as vacuous-exfalso
per CLAUDE.md rule 5; the honest replacement is `bit_implies_it_unconditional`
below (session 258), which strengthens `hgap` to carry a *uniform* `Δ₀` and
quantifies only over specs with at least one excited state. -/

/-! ### The reverse half of σ(T) = supp(E) for the bit→it bridge (axiom s258, theorem s913)

`HasMassGap` is a spectral-measure statement: `E.pvm.proj S = 0` for
`S ⊆ Ioo 0 Δ`. The hypothesis `hgap` is a spectrum-side statement:
finite rational spectra embedded in `σ(T)` have gaps. Going from one
to the other requires *both* directions of Reed-Simon VII.2:

  - Forward (`SpectralMeasureSupportsSpectrum`): `r ∈ σ(T) → E has
    nonzero measure near r`. Used in `spectrum_avoids_gap` to pass
    from spectral-measure facts to set-membership facts.
  - Reverse ("vanishes off the spectrum"; no predicate carries that name,
    the fact is the theorem below): `r ∉ σ(T) → E has zero measure near
    r`. Needed here to pass from "no spectrum in (0, Δ)" to "spectral
    measure vanishes on (0, Δ)".

The forward direction is taken as the hypothesis `hE_support` in the
forward bridge `it_from_bit_bridge`; it is itself a theorem since s913
(`spectralMeasure_supportsSpectrum`). The reverse direction is the
theorem below — the other half of the spectral theorem (σ(T) = supp(E)).
It was a Mathlib-debt axiom from session 258 to session 913; it is now
proved in-house from the Borel-grade unbounded calculus. -/

/-- **PROVED — formerly a Mathlib-debt axiom (session 258):** the
    spectral measure vanishes off the spectrum.

    **Provenance.** Retired twice, independently, before the two lines of the
    repository met: first on 2026-09-27 on the Mac-seat line, by a resolvent bound, a
    sharp band estimate on the true domain and scalar-measure support
    (`SpectralMeasure.proj_eq_zero_of_off_spectrum`, `BorelSpectralSupport.lean`); then on
    2026-09-29 on this line (session 913), by the countable band cover of
    `BorelGradeUnbounded.lean` §10. The lines merged in s913. The body below is the s913
    route; the Mac-line theorem is kept and pinned in `PhysProof.lean`, so the fact has two
    independent kernel-checked proofs.

    If no real number in `(a, b)` lies in `σ(T)`, then `E.pvm.proj` is
    zero on any subset of `(a, b)`.

    **Mathematical content.** This is the Reed-Simon Vol. I, Thm VII.2
    identity `supp(E) = σ(T)` in its "⊆" direction: the support of the
    spectral measure is contained in the spectrum. Combined with
    `SpectralMeasureSupportsSpectrum` (the other direction, taken as the
    hypothesis `hE_support` by the callers and a theorem since s913,
    `spectralMeasure_supportsSpectrum`), it is the full
    spectral-theorem bridge.

    **Proof (s913, charter Layer 1).** Three steps, each at the grade where
    it is true:
    1. *Transfer down to Borel grade.* The legacy all-sets `SpectralMeasure`
       restricts to a Borel PVM whose unbounded calculus IS `T`
       (`eq_unbOperatorB_of_spectralMeasure`, `BorelGradeUnbounded.lean` §8),
       so `r ∉ σ(T)` is resolvent-set membership for `∫ λ dE_B`.
    2. *The support lemma at Borel grade.* A real resolvent point has a band
       of spectral projection zero around it, and a countable subcover empties
       `(a, b)` (`BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet`, §10).
    3. *Return to all sets.* `E((a, b)) = 0` kills every subset of `(a, b)`,
       measurable or not, by the all-sets `proj_inter`
       (`ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM`).
    The statement is unchanged from the axiom, character for character: the
    retirement replaces `axiom X : T` by `theorem X : T := by …`, as
    `docs/AXIOM-DISCHARGE-PROTOCOL.md`:79 prescribes, with the precedent of the
    s339 retirement of `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` in
    this file; the `mathlib_debt_` prefix of the name is historical. `_hab` is
    not used by the proof: the route never consults `a < b`, and the hypothesis
    is redundant (for `a ≥ b` the interval is empty and the conclusion is
    `ProjectionValuedMeasure.proj_empty`). The binder, already `_hab` in the s258
    axiom, is kept so the statement is unchanged. `#print axioms` is the kernel three;
    `assert_axiom_retired` and `assert_pure_kernel` in `PhysProof.lean` pin
    both facts from the root, where they cannot pass vacuously.

    Reference: Reed & Simon Vol. I, Thm VII.2. -/
theorem mathlib_debt_spectralMeasure_vanishes_off_spectrum
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    eq_unbOperatorB_of_spectralMeasure T hsa E
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := _hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  have hIoo :=
    BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm.toBorelPVM a b hres
  exact fun S hS =>
    ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E.pvm a b hIoo S hS

/-- **PROVED (session 339):** An excited state above the gap
    gives nonzero projection on `Ici Δ`.

    Given a spectral value `r ≥ Δ > 0`, the spectrum-support hypothesis
    `hE_support`, the gap-below condition `hgap_below`, and the assumption
    that `proj(Ici Δ) = 0`, derive `False`.

    **Mathematical content.** Case split on `Δ < r` vs `Δ = r`.
    - When `Δ < r`: pick `ε := (r - Δ)/2 > 0`. Then `Ioo(r-ε, r+ε) ⊆ Ici Δ`
      because `r - ε = (r + Δ)/2 ≥ Δ`. By `proj_subset_zero` and `hzero`,
      `proj(Ioo(r-ε, r+ε)) = 0`, contradicting `hE_support` at `r`.
    - When `Δ = r`: pick `ε := Δ/2 > 0` (so `Ioo(Δ - ε, Δ + ε) ⊆ Ioi 0`).
      The slice `Ico(Δ, Δ + ε) ⊆ Ici Δ` has zero projection by
      `proj_subset_zero` from `hzero`. The slice `Ioo(Δ - ε, Δ) ⊆ Ioo(0, Δ)`
      has zero projection by `hgap_below`. Their union covers
      `Ioo(Δ - ε, Δ + ε) \ {Δ}`, and `{Δ} ⊆ Ici Δ` also has zero
      projection. By `proj_subset_zero` applied to
      `Ioo(Δ - ε, Δ + ε) ⊆ Ioo(0, ∞)` decomposed via the disjoint union,
      we'd want `proj(Ioo(Δ-ε, Δ+ε)) = 0`. Direct route: the simpler
      sub-argument uses that `Ioo(Δ - ε, Δ + ε) ⊆ Ioi 0` and rewriting
      as `(Ioo(Δ - ε, Δ) ∩ Ioo(0, Δ)) ∪ Ico(Δ, Δ + ε)`. Each piece
      has zero projection — but we need additivity, not just monotonicity.
      Since the equality case can ALSO be reduced via the gap-below
      assumption applied to the *subset* `Ioo(Δ - ε, Δ) ⊆ Ioo(0, Δ)`,
      and `proj_inter` together with `hzero`, we close via the
      pythagorean identity `norm_sq_proj_eq_sum`.

    **Retired** by Stream C (session 339, parallel deep-work dispatch).
    The retirement uses `proj_subset_zero` (added the same session to
    `SpectralMeasure.lean`) for the `Δ < r` case and the additional
    `hgap_below` hypothesis (already provable at the call site) for the
    `Δ = r` boundary case.

    Reference: Reed & Simon Vol. I, §VII (PVM monotonicity). -/
theorem mathlib_debt_spectralMeasure_Ici_nonzero_of_excited
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ r : ℝ) (hΔ_pos : 0 < Δ) (hr_ge : Δ ≤ r)
    (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hE_support : SpectralMeasureSupportsSpectrum E)
    (hgap_below : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      E.pvm.proj S = OrthogonalProjection.zero)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False := by
  -- Case split: Δ < r (strict) vs Δ = r (boundary).
  rcases lt_or_eq_of_le hr_ge with hr_strict | hr_eq
  · -- Case Δ < r: pick ε = (r - Δ)/2; show Ioo(r-ε, r+ε) ⊆ Ici Δ.
    set ε := (r - Δ) / 2 with hε_def
    have hε_pos : 0 < ε := by
      simp only [hε_def]; linarith
    -- r - ε = (r + Δ)/2 ≥ Δ, so Ioo(r-ε, r+ε) ⊆ Ici Δ.
    have hsubset : Set.Ioo (r - ε) (r + ε) ⊆ Set.Ici Δ := by
      intro x hx
      simp only [Set.mem_Ioo] at hx
      simp only [Set.mem_Ici]
      have : Δ ≤ r - ε := by simp only [hε_def]; linarith
      linarith
    -- Apply proj_subset_zero: proj(Ioo(r-ε, r+ε)) = 0.
    have hproj_zero : E.pvm.proj (Set.Ioo (r - ε) (r + ε)) =
        OrthogonalProjection.zero :=
      E.pvm.proj_subset_zero _ _ hsubset hzero
    -- Contradicts hE_support at r.
    exact hE_support r hr_spec ε hε_pos hproj_zero
  · -- Case Δ = r: substitute and use hgap_below for the subset Ioo(Δ-ε, Δ).
    -- Pick ε = Δ/2 (so Δ - ε = Δ/2 > 0 and Ioo(Δ-ε, Δ) ⊆ Ioo(0, Δ)).
    subst hr_eq
    set ε := Δ / 2 with hε_def
    have hε_pos : 0 < ε := by simp only [hε_def]; linarith
    -- hE_support at r = Δ gives proj(Ioo(Δ - ε, Δ + ε)) ≠ 0.
    have hne_zero := hE_support Δ hr_spec ε hε_pos
    -- We derive a contradiction by showing proj(Ioo(Δ - ε, Δ + ε)) = 0.
    apply hne_zero
    -- Decompose Ioo(Δ - ε, Δ + ε) into two disjoint pieces:
    -- low = Ioo(Δ - ε, Δ) ⊆ Ioo(0, Δ)  (zero by hgap_below)
    -- hi  = Ico(Δ, Δ + ε) ⊆ Ici Δ      (zero by proj_subset_zero from hzero)
    -- Then use sigma-additivity (proj_iUnion_disjoint) to conclude.
    have hε_lt_Δ : ε < Δ := by simp only [hε_def]; linarith
    have hΔε_pos : 0 < Δ - ε := by linarith
    have hlow_sub : Set.Ioo (Δ - ε) Δ ⊆ Set.Ioo 0 Δ := by
      intro x hx
      simp only [Set.mem_Ioo] at hx ⊢
      exact ⟨by linarith, hx.2⟩
    have hhi_sub : Set.Ico Δ (Δ + ε) ⊆ Set.Ici Δ := by
      intro x hx
      simp only [Set.mem_Ico] at hx
      simp only [Set.mem_Ici]
      exact hx.1
    have hlow_zero : E.pvm.proj (Set.Ioo (Δ - ε) Δ) = OrthogonalProjection.zero :=
      hgap_below _ hlow_sub
    have hhi_zero : E.pvm.proj (Set.Ico Δ (Δ + ε)) = OrthogonalProjection.zero :=
      E.pvm.proj_subset_zero _ _ hhi_sub hzero
    -- Build the disjoint family with f 0 = low, f 1 = hi, f (n+2) = ∅.
    let f : ℕ → Set ℝ := fun n =>
      if n = 0 then Set.Ioo (Δ - ε) Δ
      else if n = 1 then Set.Ico Δ (Δ + ε)
      else ∅
    have hf0 : f 0 = Set.Ioo (Δ - ε) Δ := by simp [f]
    have hf1 : f 1 = Set.Ico Δ (Δ + ε) := by simp [f]
    have hf_tail : ∀ k, 2 ≤ k → f k = ∅ := by
      intro k hk
      have hk0 : k ≠ 0 := by omega
      have hk1 : k ≠ 1 := by omega
      simp [f, hk0, hk1]
    have hf_disj : Pairwise (Function.onFun Disjoint f) := by
      intro i j hij
      simp only [Function.onFun]
      -- Strategy: reduce by cases on i, j; use that f i, f j live in disjoint regions.
      rcases Nat.lt_or_ge i 2 with hi2 | hi2
      · rcases Nat.lt_or_ge j 2 with hj2 | hj2
        · -- both i, j < 2 and i ≠ j
          interval_cases i <;> interval_cases j <;>
            (first | exact absurd rfl hij |
              · rw [hf0, hf1]
                rw [Set.disjoint_iff_inter_eq_empty]
                ext x
                simp only [Set.mem_inter_iff, Set.mem_Ioo, Set.mem_Ico,
                  Set.mem_empty_iff_false, iff_false]
                intro hx
                linarith [hx.1.2, hx.2.1] |
              · rw [hf0, hf1]
                rw [Set.disjoint_iff_inter_eq_empty]
                ext x
                simp only [Set.mem_inter_iff, Set.mem_Ico, Set.mem_Ioo,
                  Set.mem_empty_iff_false, iff_false]
                intro hx
                linarith [hx.1.1, hx.2.2])
        · -- j ≥ 2
          rw [hf_tail j hj2]
          exact Set.disjoint_empty _
      · -- i ≥ 2
        rw [hf_tail i hi2]
        exact Set.empty_disjoint _
    have hunion : (⋃ i, f i) = Set.Ioo (Δ - ε) (Δ + ε) := by
      ext x
      simp only [Set.mem_iUnion, Set.mem_Ioo]
      constructor
      · rintro ⟨i, hi⟩
        rcases Nat.lt_or_ge i 2 with hi2 | hi2
        · interval_cases i
          · rw [hf0] at hi
            simp only [Set.mem_Ioo] at hi
            exact ⟨hi.1, by linarith⟩
          · rw [hf1] at hi
            simp only [Set.mem_Ico] at hi
            exact ⟨by linarith, hi.2⟩
        · rw [hf_tail i hi2] at hi
          simp at hi
      · rintro ⟨hx1, hx2⟩
        by_cases h : x < Δ
        · exact ⟨0, by rw [hf0]; exact ⟨hx1, h⟩⟩
        · exact ⟨1, by rw [hf1]; exact ⟨not_lt.mp h, hx2⟩⟩
    -- Apply proj_finite_sum at N = 2: partial sum over {0, 1} = proj(union).
    -- For each x, the partial sum is zero (both terms zero).
    have happly_zero : ∀ x : H,
        (E.pvm.proj (Set.Ioo (Δ - ε) (Δ + ε))).toClm x = 0 := by
      intro x
      have hfsum := E.pvm.proj_finite_sum (2 : ℕ) f hf_disj hf_tail x
      rw [hunion] at hfsum
      rw [← hfsum]
      -- Reduce the partial sum of size 2: f0 + f1, both zero.
      simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add]
      have h0eq : (E.pvm.proj (f 0)).toClm x = 0 := by
        rw [hf0, hlow_zero]; simp [OrthogonalProjection.zero]
      have h1eq : (E.pvm.proj (f 1)).toClm x = 0 := by
        rw [hf1, hhi_zero]; simp [OrthogonalProjection.zero]
      rw [h0eq, h1eq]; simp
    -- Lift pointwise zero to structural equality OrthogonalProjection.zero.
    have hclm_zero : (E.pvm.proj (Set.Ioo (Δ - ε) (Δ + ε))).toClm = 0 := by
      ext x; exact happly_zero x
    -- Same destructure pattern as proj_subset_zero.
    cases h_eq : E.pvm.proj (Set.Ioo (Δ - ε) (Δ + ε))
    simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
    rw [h_eq] at hclm_zero
    exact hclm_zero

/-- **UNCONDITIONAL bit_implies_it — PROVED (session 258).**

    Honest companion to `bit_implies_it` above. The original theorem is
    technically true but proved by `exfalso` from a self-contradictory
    instantiation of `hgap` at the singleton spectrum `[0]`: applying
    `hgap [0]` demands both `0 < Δ` and `∃ e ∈ [0], Δ ≤ e`, the latter
    forcing `Δ ≤ 0`. So every instance of `bit_implies_it` vacuously
    discharges via the impossibility of its *input*, not via the gap
    detector actually constraining the spectrum.

    **Session 258 signature fix** (following the session-257 pattern for
    the thermodynamic-limit trio): the previous hypothesis
    `hgap : ∀ spec, ... → ∃ Δ, RationalSpectrumHasGap spec Δ` gave a
    per-spec gap with no uniform lower bound, which cannot force a
    spectral gap. The strengthened signature requires a UNIFORM Δ₀:
    `∃ Δ₀, ∀ spec, ... → RationalSpectrumHasGap spec Δ₀`. This is
    exactly the quantifier swap that makes the proof work.

    **Proof path.** Given uniform `Δ₀`:
    1. Take `Δ := (Δ₀ : ℝ)` as the continuous gap.
    2. Show `σ(T) ∩ (0, Δ₀) = ∅`: any rational `q ∈ σ(T) ∩ (0, Δ₀)` would
       give a valid spec `[0, q]` with excited state; applying `hgap`
       yields `q ≥ Δ₀`, contradicting `q < Δ₀`. Rational points suffice
       because of the hypothesis `hrat_in_spec`: a positive real in σ(T)
       has a positive rational of σ(T) at or below it, so a real spectral
       point in `(0, Δ₀)` would give a rational one. The proof discharges
       the all-real emptiness this way (by `linarith`), not by density or
       closedness of σ(T); the vanishing theorem above takes that emptiness
       as its hypothesis.
    3. Apply `mathlib_debt_spectralMeasure_vanishes_off_spectrum` to
       conclude `E.pvm.proj S = 0` for any `S ⊆ (0, Δ₀)`.
    4. For the nonzero-excited-state clause `E.pvm.proj (Ici Δ₀) ≠ 0`,
       use `hE_support` + `hspec_excited_ge`. -/
theorem bit_implies_it_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    /- Uniform rational gap: there is a single Δ₀ > 0 that works for every
       embeddable rational spec with an excited state. -/
    (hgap : ∃ Δ₀ : ℚ, 0 < Δ₀ ∧
      ∀ (spec : RationalSpectrum),
        (0 : ℚ) ∈ spec →
        (∃ e ∈ spec, e ≠ 0) →
        RationalSpectrumEmbedsInSpectrum spec T →
        RationalSpectrumHasGap spec Δ₀)
    (h0_spec : ((0 : ℝ) : ℂ) ∈ T.spectrum)
    /- A positive rational in σ(T): gives the concrete excited state needed
       to witness `E.pvm.proj (Ici Δ₀) ≠ 0` via `hE_support`. -/
    (hq_excited : ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum)
    (hE_support : SpectralMeasureSupportsSpectrum E)
    /- Any positive real in σ(T) is witnessed below by a positive rational
       in σ(T). This rules out "irrational-only pockets" of σ(T) near 0. -/
    (hrat_in_spec : ∀ r : ℝ, 0 < r → (↑r : ℂ) ∈ T.spectrum →
      ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum ∧ (↑q : ℝ) ≤ r) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ := by
  obtain ⟨Δ₀, hΔ₀_pos, hgap_uniform⟩ := hgap
  obtain ⟨qe, hqe_pos, hqe_spec⟩ := hq_excited
  -- First apply hgap_uniform to [0, qe] to conclude Δ₀ ≤ qe
  have h0_mem_e : (0 : ℚ) ∈ ([0, qe] : List ℚ) := by simp
  have hqe_ne : qe ≠ 0 := ne_of_gt hqe_pos
  have hexc_e : ∃ e ∈ ([0, qe] : List ℚ), e ≠ 0 := ⟨qe, by simp, hqe_ne⟩
  have hembed_e : RationalSpectrumEmbedsInSpectrum [0, qe] T := by
    intro e he
    simp only [List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h | h
    · subst h; simpa using h0_spec
    · subst h; exact hqe_spec
  have hgap_e := hgap_uniform [0, qe] h0_mem_e hexc_e hembed_e
  obtain ⟨_, _, hall_e, _⟩ := hgap_e
  have hΔ₀_le_qe : Δ₀ ≤ qe := by
    rcases hall_e qe (by simp) with h | h
    · exact absurd h hqe_ne
    · exact h
  have hΔ₀_real_pos : (0 : ℝ) < (Δ₀ : ℝ) := by exact_mod_cast hΔ₀_pos
  -- Gap-below predicate: σ(T) ∩ (0, Δ₀) = ∅, used twice (in both conjuncts).
  have hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) (Δ₀ : ℝ) → (↑r : ℂ) ∉ T.spectrum := by
    intro r hr hr_spec
    obtain ⟨hr_pos, hr_lt⟩ := hr
    -- Get a rational q ≤ r in σ(T)
    obtain ⟨q, hq_pos, hq_spec, hq_le_r⟩ := hrat_in_spec r hr_pos hr_spec
    -- Build the rational spec [0, q]
    have h0_mem : (0 : ℚ) ∈ ([0, q] : List ℚ) := by simp
    have hq_ne : q ≠ 0 := ne_of_gt hq_pos
    have hexcited_spec : ∃ e ∈ ([0, q] : List ℚ), e ≠ 0 := ⟨q, by simp, hq_ne⟩
    have hembed : RationalSpectrumEmbedsInSpectrum [0, q] T := by
      intro e he
      simp only [List.mem_cons, List.not_mem_nil, or_false] at he
      rcases he with h | h
      · subst h; simpa using h0_spec
      · subst h; exact hq_spec
    have hgap_q := hgap_uniform [0, q] h0_mem hexcited_spec hembed
    obtain ⟨_, _, hall, _⟩ := hgap_q
    have hΔ₀_le_q : Δ₀ ≤ q := by
      rcases hall q (by simp) with h | h
      · exact absurd h hq_ne
      · exact h
    -- q ≤ r < Δ₀ contradicts Δ₀ ≤ q
    have hq_real : (Δ₀ : ℝ) ≤ (q : ℝ) := by exact_mod_cast hΔ₀_le_q
    linarith
  -- Spectral measure vanishes on (0, Δ₀) (key gap-below fact).
  have hgap_below_proved : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 (Δ₀ : ℝ) →
      E.pvm.proj S = OrthogonalProjection.zero :=
    mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E 0 (Δ₀ : ℝ)
      hΔ₀_real_pos hspec_empty
  refine ⟨(Δ₀ : ℝ), hΔ₀_real_pos, hΔ₀_real_pos, ?_, ?_⟩
  · -- ∀ S ⊆ (0, Δ₀), E.pvm.proj S = 0 — already proved as hgap_below_proved.
    exact hgap_below_proved
  · -- E.pvm.proj (Ici Δ₀) ≠ 0
    -- qe ∈ σ(T) with qe ≥ Δ₀, so (qe : ℝ) ∈ σ(T) ∩ [Δ₀, ∞).
    -- Use the retired theorem (session 339) which now genuinely proves
    -- the contradiction via proj_subset_zero + hgap_below_proved.
    intro hzero
    exact mathlib_debt_spectralMeasure_Ici_nonzero_of_excited T hsa E (Δ₀ : ℝ) (qe : ℝ)
      hΔ₀_real_pos (by exact_mod_cast hΔ₀_le_qe) hqe_spec hE_support
      hgap_below_proved hzero


/-! ## The support hypothesis, discharged (s913)

`SpectralMeasureSupportsSpectrum` was split out as a predicate "so that the bridge theorems
below can be fully proved once this single spectral-theoretic fact is established" (its
docstring). Session 913 established it for every spectral measure at both grades
(`spectralMeasure_supportsSpectrum`, `spectralMeasureB_supportsSpectrumB`). The companions
below are the bridge theorems with `hE_support` discharged; the originals keep their
signatures, so no caller changes. With `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
(a theorem since the same session) the reverse bridge `bit_implies_it_of_uniform_gap` rests
on its genuine premises and the kernel's three axioms only. -/

/-- `spectrum_avoids_gap` without `hE_support`: a mass gap `Δ` leaves no spectrum in `(0, Δ)`. -/
theorem spectrum_avoids_gap_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum) : False :=
  spectrum_avoids_gap T hsa E Δ hgap r hr_pos hr_lt hr_spec (spectralMeasure_supportsSpectrum E)

/-- `it_from_bit_bridge` without `hE_support`: a continuous mass gap `Δ > 1` makes every
embedded finite integer spectrum with an excited state gapped. -/
theorem it_from_bit_bridge_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGap T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridge T hsa E spec hembed Δ hgap h0 hexcited hΔ_large
    (spectralMeasure_supportsSpectrum E)

/-- Borel-grade twin: `spectrum_avoids_gapB` without `hE_support`. -/
theorem spectrum_avoids_gapB_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (r : ℝ) (hr_pos : 0 < r) (hr_lt : r < Δ)
    (hr_spec : (r : ℂ) ∈ T.spectrum) : False :=
  spectrum_avoids_gapB T hsa E Δ hgap r hr_pos hr_lt hr_spec
    (spectralMeasureB_supportsSpectrumB E)

/-- Borel-grade twin: `it_from_bit_bridgeB` without `hE_support`. -/
theorem it_from_bit_bridgeB_unconditional (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasureB T hsa) (spec : FiniteSpectrum)
    (hembed : FiniteSpectrumEmbedsInSpectrum spec T)
    (Δ : ℝ) (hgap : HasMassGapB T hsa E Δ)
    (h0 : (0 : Nat) ∈ spec)
    (hexcited : ∃ e ∈ spec, 2 ≤ e)
    (hΔ_large : 1 < Δ) :
    ∃ Δ_fin : Nat, FiniteSpectrumHasGap spec Δ_fin :=
  it_from_bit_bridgeB T hsa E spec hembed Δ hgap h0 hexcited hΔ_large
    (spectralMeasureB_supportsSpectrumB E)

/-- `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` without `hE_support`: an excited
spectral point `r ≥ Δ > 0`, with no mass below `Δ`, forbids a zero projection on `[Δ, ∞)`. -/
theorem spectralMeasure_Ici_nonzero_of_excited (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (Δ r : ℝ) (hΔ_pos : 0 < Δ)
    (hr_ge : Δ ≤ r) (hr_spec : (↑r : ℂ) ∈ T.spectrum)
    (hgap_below : ∀ S : Set ℝ, S ⊆ Set.Ioo 0 Δ →
      E.pvm.proj S = OrthogonalProjection.zero)
    (hzero : E.pvm.proj (Set.Ici Δ) = OrthogonalProjection.zero) : False :=
  mathlib_debt_spectralMeasure_Ici_nonzero_of_excited T hsa E Δ r hΔ_pos hr_ge hr_spec
    (spectralMeasure_supportsSpectrum E) hgap_below hzero

/-- **The reverse It-from-Bit bridge with the support hypothesis discharged**
(`bit_implies_it_unconditional` without `hE_support`): a uniform rational gap `Δ₀` over every
embeddable rational spectrum with an excited state, together with `0 ∈ σ(T)`, a positive
rational spectral point, and rational witnesses below positive real spectral points, gives a
continuous mass gap. -/
theorem bit_implies_it_of_uniform_gap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa)
    (hgap : ∃ Δ₀ : ℚ, 0 < Δ₀ ∧
      ∀ (spec : RationalSpectrum),
        (0 : ℚ) ∈ spec →
        (∃ e ∈ spec, e ≠ 0) →
        RationalSpectrumEmbedsInSpectrum spec T →
        RationalSpectrumHasGap spec Δ₀)
    (h0_spec : ((0 : ℝ) : ℂ) ∈ T.spectrum)
    (hq_excited : ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum)
    (hrat_in_spec : ∀ r : ℝ, 0 < r → (↑r : ℂ) ∈ T.spectrum →
      ∃ q : ℚ, 0 < q ∧ ((↑q : ℝ) : ℂ) ∈ T.spectrum ∧ (↑q : ℝ) ≤ r) :
    ∃ Δ : ℝ, 0 < Δ ∧ HasMassGap T hsa E Δ :=
  bit_implies_it_unconditional T hsa E hgap h0_spec hq_excited
    (spectralMeasure_supportsSpectrum E) hrat_in_spec

/-- **Borel-grade twin of the vanishing theorem** (retire lens R6, s913): no spectrum in
`(a, b)` makes the Borel spectral projection of `(a, b)` zero. -/
theorem spectralMeasureB_vanishes_off_spectrum_Ioo (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    E.pvm.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm E.represents
  have hres : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∈ (BorelPVM.unbOperatorB E.pvm idℂ idℂ_measurable).resolventSet := by
    intro r hr
    have hnot := hspec_empty r hr
    rw [hT] at hnot
    simpa [UnboundedOperator.spectrum] using hnot
  exact BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet E.pvm a b hres

/-- The subset form, matching the retired theorem's shape at Borel grade (measurable
subsets of `(a, b)`). With `a = 0`, `b = Δ` this is the gap-below conjunct of
`BorelPVM.HasGap`, the second clause of `HasMassGapB`. -/
theorem spectralMeasureB_vanishes_off_spectrum (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasureB T hsa) (a b : ℝ)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo a b →
      E.pvm.proj S hS = OrthogonalProjection.zero :=
  fun S hS hsub => BorelPVM.proj_subset_zero E.pvm hS measurableSet_Ioo hsub
    (spectralMeasureB_vanishes_off_spectrum_Ioo T hsa E a b hspec_empty)

/-! ### Positive instance: the number operator on ℓ² (retire lens R5, s913)

Both halves of the support equation, applied to an unbounded self-adjoint operator with an
actual gap: `N_max = diagOpMax (n ↦ n)` has no spectrum in `(0, 1)`, so its legacy spectral
measure vanishes there (`numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one`), and it is
not the zero measure; `1` is an eigenvalue, so every band around `1` carries spectral mass
(`numberOperatorMax_spectralMeasure_band_one_ne_zero`). Both discharges have content on a
real operator. -/

open UnboundedOperator in
/-- `N_max` has no spectrum in `(0, 1)`. -/
theorem numberOperatorMax_spectrum_empty_Ioo_zero_one :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

open UnboundedOperator in
/-- The vanishing theorem applied to `N_max`: its legacy spectral measure is zero on every
subset of `(0, 1)`. -/
theorem numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one :
    ∀ S : Set ℝ, S ⊆ Set.Ioo 0 1 →
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
        (diagOpMax_isSelfAdjoint_direct _)).pvm.proj S = OrthogonalProjection.zero :=
  mathlib_debt_spectralMeasure_vanishes_off_spectrum numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    numberOperatorMax_spectrum_empty_Ioo_zero_one

open UnboundedOperator in
/-- Non-vacuity: that spectral measure is not the zero PVM (`E(ℝ) = 1 ≠ 0` on ℓ²). -/
theorem numberOperatorMax_spectralMeasure_univ_ne_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj Set.univ ≠ OrthogonalProjection.zero := by
  intro h0
  rw [(diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_univ] at h0
  have h1 := congrArg (fun P : OrthogonalProjection DiagH => P.toClm (stdHilbertBasis 0)) h0
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at h1
  exact stdHilbertBasis.orthonormal.ne_zero 0 h1

open UnboundedOperator in
/-- `1` is in the spectrum of `N_max` (`σ(N_max) = ℕ`). -/
theorem numberOperatorMax_one_mem_spectrum : ((1 : ℝ) : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

open UnboundedOperator in
/-- The support half on `N_max`: every band around the eigenvalue `1` carries spectral mass
(`spectralMeasure_supportsSpectrum`). -/
theorem numberOperatorMax_spectralMeasure_band_one_ne_zero (ε : ℝ) (hε : 0 < ε) :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj (Set.Ioo (1 - ε) (1 + ε))
      ≠ OrthogonalProjection.zero :=
  spectralMeasure_supportsSpectrum
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) (diagOpMax_isSelfAdjoint_direct _))
    1 numberOperatorMax_one_mem_spectrum ε hε

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry spectrum_avoids_gap
assert_no_sorry it_from_bit_bridge
assert_no_sorry mathlib_debt_spectralMeasure_Ici_nonzero_of_excited
assert_no_sorry bit_implies_it_unconditional
assert_no_sorry mathlib_debt_spectralMeasure_vanishes_off_spectrum
assert_no_sorry spectralMeasure_supportsSpectrum
assert_no_sorry spectralMeasureB_supportsSpectrumB
assert_no_sorry spectrum_avoids_gap_unconditional
assert_no_sorry it_from_bit_bridge_unconditional
assert_no_sorry spectrum_avoids_gapB_unconditional
assert_no_sorry it_from_bit_bridgeB_unconditional
assert_no_sorry bit_implies_it_of_uniform_gap
assert_no_sorry spectralMeasureB_vanishes_off_spectrum
assert_no_sorry numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
assert_no_sorry numberOperatorMax_spectralMeasure_univ_ne_zero
assert_no_sorry numberOperatorMax_spectralMeasure_band_one_ne_zero
assert_no_sorry spectralMeasure_Ici_nonzero_of_excited
end PhysProof
-- ============================================================
