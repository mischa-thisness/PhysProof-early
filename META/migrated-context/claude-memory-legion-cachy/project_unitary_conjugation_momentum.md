---
name: project_unitary_conjugation_momentum
description: s646 — unitary-conjugation spectral transport for UnboundedOperator + momentum operator σ(P)=ℝ; comap-domain + involution-halving + choose-pinning patterns; over-estimation now 4-for-4
metadata: 
  node_type: memory
  type: project
  originSessionId: 4e8d9a8a-3c8d-4fc0-b46a-1ff8790ba693
---

**s646 (2026-06-10).** Two new sorry-free, axiom-clean modules close the carry-forward's ×5 "momentum operator" item:

- `Analysis/UnboundedOperator/UnitaryConjugation.lean` — `conjugate e T = eTe⁻¹` for a `LinearIsometryEquiv e`, with FULL spectral transport: σ, σₚ, σc, σr, IsClosed, IsSelfAdjoint, plus involution `conjugate e.symm (conjugate e T) = T`. Mathlib has `LinearEquiv.conj` only on `Module.End` — this is the unbounded sibling of s606's bounded `spectrum_conjL`.
- `Analysis/UnboundedOperator/MomentumOperatorSpectrum.lean` — `P := conjugate F⁻¹ Q` with `F = Lp.fourierTransformₗᵢ ℝ ℂ` (Reed-Simon VIII.3 definition). σ(P)=ℝ purely continuous, self-adjoint, closed, σₚ=∅, σ(P)=σ(Q). First-try build. **NOT claimed**: P=(2πi)⁻¹d/dx on H¹ (named future work in-module; Schwartz-level `FourierTransformDeriv` exists in Mathlib, the L²-domain identification is the open piece — predicted one focused session).

**Reusable patterns:**
- **Comap-domain conjugation**: define transported domain as `D(T).comap e.symm` (NOT `map e`) → membership is `Iff.rfl`, `⟨e.symm ↑x, x.2⟩` elaborates with zero glue. Pair with `conjugateMk` for the packing direction.
- **Involution-halving**: prove `C e.symm (C e T) = T` once at graph level (`UnboundedOperator.ext`), then every one-directional subset lemma (esp. the heavy bounded-resolvent transport) yields its reverse for free.
- **Choose-pinning by density, 3rd deployment** (s644 `ofLinearPMap_isSelfAdjoint` → s645 → s646): adjoint-action `Classical.choose` agreement = `Dense.eq_of_inner_left` vs `choose_spec` + symmetry. Portable across abstraction levels.

**Gotchas hit again:** `omit`/`open` must precede the docstring (s634 gotcha, 2nd hit); bare `simp` leaves residue on `Subtype.ext` coercion goals — term-mode `Subtype.ext (map_add e.symm _ _)` is defeq-clean; `omit T [CompleteSpace H] [CompleteSpace K] in` silences unusedSectionVars and documents sharpness.

**Over-estimation pattern now 4-for-4** (220→76, 150→55, multi-session→same-session ×2): narrated cost tracks UNKNOWNNESS (unverified lemma names/type matches), not math. The hb339 disprove-the-estimate probe (3 #checks before pricing) collapsed it again — make it the default first move. See [[project_diagonal_spectral_arc]], [[project_briefing_fatigued_as_attackable]] (haagKastler masked-phantom recurred a 3rd time; 4th attempt-log entry added, no swing).
