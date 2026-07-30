/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The momentum operator and its spectrum: `σ(P) = ℝ`, purely continuous (s646)

The second canonical observable of quantum mechanics, built the way Reed-Simon build it:
**momentum is the Fourier conjugate of position**,

    P  =  F⁻¹ Q F,

with `F` the Fourier transform on `L²(ℝ)` — which Mathlib carries as a unitary
(`MeasureTheory.Lp.fourierTransformₗᵢ`, Plancherel). The in-house unitary-conjugation
transport (`UnitaryConjugation.lean`, s646) then carries every spectral fact across from
the position operator (`PositionOperatorSpectrum.lean`, s636–s644):

* `momentumOperator_spectrum`             — `σ(P) = ℝ`,
* `momentumOperator_pointSpectrum_empty`  — no eigenvectors (no plane-wave `|p⟩` in `L²`),
* `momentumOperator_isClosed`, `momentumOperator_isSelfAdjoint`,
* `momentumOperator_continuousSpectrum`   — `σ_c(P) = ℝ`: **purely continuous spectrum**,
* `momentumOperator_spectrum_eq_positionOperator_spectrum` — `σ(P) = σ(Q)`, the unitary
  equivalence of the two observables made literal.

**Honesty note (units and the derivative characterization).** Under Mathlib's Fourier
convention (kernel `e^{-2πi x ξ}`), the operator `F⁻¹ Q F` is multiplication by the
frequency variable in Fourier space, i.e. the physicist's momentum in the normalization
`ℏ = 1/(2π)` (equivalently, the wavenumber observable `ν̂ = p̂/(2πℏ)`). What is proved
here is the *spectral* content — self-adjointness, `σ(P) = ℝ` purely continuous, unitary
equivalence with `Q` — which is normalization-independent. What is **not** proved here is
the derivative characterization `P = (2πi)⁻¹ d/dx` on the Sobolev domain `H¹(ℝ)`
(`𝓕(f')(ξ) = 2πiξ·𝓕f(ξ)`): that identity needs the Fourier–derivative exchange on a
dense core and is genuine future work (charter Layer 2, `FourierTransformDeriv` exists
in Mathlib at the Schwartz level — the `L²`-domain identification is the open piece).
Reed-Simon take the Fourier-conjugate form as the *definition* (Methods I, VIII.3); we
follow them, and say so.

Charter Layer 1 — the canonical-observable pair completed: position (s636) and momentum
(s646), unitarily equivalent, both with purely continuous spectrum `ℝ`.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 — the momentum operator
  defined as the Fourier conjugate of the position operator; unitary equivalence.
* M. Doll, *Schwartz functions in Lean* (arXiv:2510.24060) — the Mathlib Schwartz-space
  and `L²`-Fourier infrastructure this file's `fourierTransformₗᵢ` rests on.
-/

/- @dashboard
id: momentum_operator_spectrum
label: Momentum operator spectrum (MomentumOperatorSpectrum)
phase: 1
difficulty: easy
blocks:
blockedBy: position_operator_spectrum, unitary_conjugation
desc: Defines the momentum operator P on L²(ℝ) as the Fourier conjugate of position, P = F⁻¹QF with F the Plancherel unitary, and transports the full spectral picture: σ(P) = ℝ purely continuous, self-adjoint, closed, empty point spectrum, and σ(P) = σ(Q).
relevance: Completes the canonical-observable pair of Charter Layer 1 (position s636, momentum s646) via the in-house unitary-conjugation transport — every theorem is a one-line rewrite through conjugate_spectrum and friends. Honesty note baked into the module: the Fourier-conjugate form is taken as the definition (Reed–Simon VIII.3); the derivative characterization P = (2πi)⁻¹ d dx on H¹(ℝ) is stated as genuine future work, not claimed. Key theorems: momentumOperator_spectrum, momentumOperator_continuousSpectrum, momentumOperator_spectrum_eq_positionOperator_spectrum.
ref: PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean, PhysProof/Analysis/UnboundedOperator/UnitaryConjugation.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Fourier transform (Wikipedia) | https://en.wikipedia.org/wiki/Fourier_transform | wiki
  - Doll 2025: Formalizing Schwartz Functions and Tempered Distributions | https://arxiv.org/abs/2510.24060 | paper
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
---
# The momentum operator: σ(P) = ℝ, purely continuous

Momentum built the Reed–Simon way: P = F⁻¹QF through Mathlib's L² Fourier transform, with
every spectral fact (spectrum ℝ, no eigenvectors, self-adjoint, closed, purely continuous)
transported from the position operator by unitary conjugation. Sorry-free. What is proved
is the normalization-independent spectral content; the derivative characterization of P on
the Sobolev domain is explicitly deferred, not smuggled in.
-/
/- PLAIN
Momentum is defined here as position seen through a perfect prism: the **Fourier transform** rewrites any signal as its pure frequencies, losing nothing. Because the prism is lossless and reversible, momentum inherits position's entire portrait — every real value is possible, yet no finite-energy state achieves one exactly (a perfectly pure tone would have to ring forever), and the two observables share one and the same spectrum.
confidence: 85
breaks: ringing forever is a heuristic for the plane wave failing square-integrability, and the prism image does not show that the derivative formula for momentum is left open
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M8 30 q6 -12 12 0 t12 0 t12 0 t12 0 t12 0" stroke="var(--text2)"/>
  <text x="10" y="16" font-size="7" fill="var(--text3)" stroke="none">plane waves at every pitch</text>
  <line x1="8" y1="56" x2="72" y2="56" stroke="var(--green)" stroke-width="2.6"/>
  <path d="M12 53 L8 56 L12 59" stroke="var(--green)"/>
  <path d="M68 53 L72 56 L68 59" stroke="var(--green)"/>
  <text x="18" y="68" font-size="7" fill="var(--green)" stroke="none">spectrum: the whole line</text>
  <text x="8" y="78" font-size="6" fill="var(--text3)" stroke="none">no pitch is forbidden - no gap here</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.PositionOperatorSpectrum
import PhysProof.Analysis.UnboundedOperator.UnitaryConjugation
import Mathlib.Analysis.Fourier.LpSpace

open MeasureTheory

namespace PhysProof

namespace UnboundedOperator

/-! ### The momentum operator -/

/-- **The momentum operator `P` on `L²(ℝ)`** — the Fourier conjugate of the position
operator, `P = F⁻¹ Q F`, with `F = fourierTransformₗᵢ` the `L²` Fourier transform
(Plancherel unitary). This is Reed-Simon's definition of momentum (Methods I, VIII.3);
under Mathlib's `e^{-2πi x ξ}` convention it is the physicist's `p̂` in `ℏ = 1/(2π)`
normalization. -/
noncomputable def momentumOperator : UnboundedOperator (Lp ℂ 2 (volume : Measure ℝ)) :=
  conjugate (Lp.fourierTransformₗᵢ ℝ ℂ).symm positionOperator

/-- `P = F⁻¹ Q F` holds by definition — recorded as a theorem so the construction is
citable. -/
theorem momentumOperator_def :
    momentumOperator = conjugate (Lp.fourierTransformₗᵢ ℝ ℂ).symm positionOperator := rfl

/-! ### The spectrum of momentum -/

/-- **The spectrum of the momentum operator is the whole real line** — `σ(P) = ℝ`.
Pure unitary transport (`conjugate_spectrum`) from `σ(Q) = ℝ`
(`positionOperator_spectrum`). Every real momentum value is attained in the spectrum;
no complex value is. -/
theorem momentumOperator_spectrum :
    momentumOperator.spectrum = {z : ℂ | z.im = 0} := by
  rw [momentumOperator, conjugate_spectrum, positionOperator_spectrum]

/-- **The momentum operator has no eigenvectors** — `σₚ(P) = ∅`. The physicist's
plane wave `e^{2πipx}` is not square-integrable, exactly as the position eigenstate
`|x⟩` is not: the point spectrum transports (`conjugate_pointSpectrum`) from
`σₚ(Q) = ∅`. -/
theorem momentumOperator_pointSpectrum_empty :
    momentumOperator.pointSpectrum = ∅ := by
  rw [momentumOperator, conjugate_pointSpectrum, positionOperator_pointSpectrum_empty]

/-- **The momentum operator is closed** — transported from the closedness of `Q`. -/
theorem momentumOperator_isClosed : momentumOperator.IsClosed :=
  (conjugate_isClosed_iff _ _).mpr positionOperator_isClosed

/-- **The momentum operator is self-adjoint** — `P = P†`, transported from the
self-adjointness of `Q` through the unitary `F` (`conjugate_isSelfAdjoint`). The
canonical conjugate pair of quantum observables are both genuine observables. -/
theorem momentumOperator_isSelfAdjoint : momentumOperator.IsSelfAdjoint :=
  conjugate_isSelfAdjoint _ _ positionOperator_isSelfAdjoint

/-- **The momentum operator has purely continuous spectrum equal to all of ℝ** —
`σ_c(P) = ℝ`. The full spectral decomposition transports component-by-component
(`conjugate_continuousSpectrum`) from `σ_c(Q) = ℝ`
(`positionOperator_continuousSpectrum`): every real momentum is witnessed by
approximate (never exact) plane waves — wave packets of sharpening momentum. -/
theorem momentumOperator_continuousSpectrum :
    momentumOperator.continuousSpectrum = {z : ℂ | z.im = 0} := by
  rw [momentumOperator, conjugate_continuousSpectrum, positionOperator_continuousSpectrum]

/-! ### Unitary equivalence of position and momentum -/

/-- **Position and momentum have the same spectrum** — `σ(P) = σ(Q)`. The two
observables are unitarily equivalent (by construction, through the Fourier transform),
and the spectrum is a unitary invariant. The Fourier transform is the change of
representation between the position picture and the momentum picture. -/
theorem momentumOperator_spectrum_eq_positionOperator_spectrum :
    momentumOperator.spectrum = positionOperator.spectrum := by
  rw [momentumOperator, conjugate_spectrum]

#check @momentumOperator
#check @momentumOperator_spectrum
#check @momentumOperator_pointSpectrum_empty
#check @momentumOperator_isClosed
#check @momentumOperator_isSelfAdjoint
#check @momentumOperator_continuousSpectrum
#check @momentumOperator_spectrum_eq_positionOperator_spectrum

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s646): the momentum operator's full spectral picture
-- (σ(P) = ℝ purely continuous, self-adjoint, closed, no eigenvectors) is sorry-free,
-- transported from the position operator through the in-house unitary conjugation.
namespace PhysProof
assert_no_sorry UnboundedOperator.momentumOperator
assert_no_sorry UnboundedOperator.momentumOperator_spectrum
assert_no_sorry UnboundedOperator.momentumOperator_pointSpectrum_empty
assert_no_sorry UnboundedOperator.momentumOperator_isClosed
assert_no_sorry UnboundedOperator.momentumOperator_isSelfAdjoint
assert_no_sorry UnboundedOperator.momentumOperator_continuousSpectrum
assert_no_sorry UnboundedOperator.momentumOperator_spectrum_eq_positionOperator_spectrum
end PhysProof
-- ============================================================
