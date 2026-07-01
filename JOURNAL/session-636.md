# Session 636 — 2026-06-07

> **Autonomous 24h loop, iteration 23.** The textbook payoff of s635's spectral theorem:
> the **position operator** `Q` on `L²(ℝ)` has spectrum **exactly the real line** —
> `σ(Q) = {z | z.im = 0} = ℝ`, PROVEN, axiom-clean, sorry-free. A direct instantiation of
> `σ(M_φ) = essRange φ` at the coordinate symbol.

**Act 1 — What happened**

## Goal

s635 proved the general unbounded spectral theorem `σ(M_φ) = essRange φ` and listed, as the top
carry-forward, the concrete instantiation: the position operator `Q = M_φ` with `φ(x) = (x:ℂ)`,
whose spectrum should be all of ℝ. The briefing's ranked #1 was again the known `haagKastler`
build-queue trap (3 prior physical-realism-blocked attempts — skipped per the masked-orphan rule),
so this session pursued the high-value continuation: instantiate s635 to `σ(Q) = ℝ`.

## What we proved (closed — sorry-free, axiom-clean)

New module `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean`:

- **`essRange_ofReal_volume`** — `essRange (x ↦ (x:ℂ)) volume = {z | z.im = 0}`. The geometric core:
  - a non-real `z` (`z.im ≠ 0`) is excluded — the near-level-set `{x | dist (x:ℂ) z < |z.im|}` is
    *empty*, because `‖(x:ℂ) − z‖ ≥ |((x:ℂ) − z).im| = |z.im|` always (`abs_im_le_norm`), so it has
    measure `0`;
  - every real `z` (`z.im = 0`) is included — `{x | dist (x:ℂ) z < ε}` equals the interval
    `(z.re − ε, z.re + ε)` (length `2ε > 0`, `Real.volume_Ioo`), positive for all `ε > 0`.
- **`positionOperator`** (def) — `Q = unbdMulUO Complex.measurable_ofReal` on `L²(ℝ, volume)`.
- **`positionOperator_spectrum`** — `σ(Q) = {z | z.im = 0}`, by `rw [unbdMulUO_spectrum,
  essRange_ofReal_volume]`. The position operator has *purely continuous* spectrum equal to all of
  ℝ; the point spectrum is empty (no eigenvectors under a non-atomic measure).

Both theorems `assert_no_sorry`-guarded; `positionOperator_spectrum` axiom-clean
`[propext, Classical.choice, Quot.sound]` (verified `#print axioms`). Full `lake build` green
(8598 jobs). Open count unchanged (no sorries added).

**Act 2 — How it was done**

## How it was done — instantiation, not invention

The general theorem did the heavy lifting: `positionOperator_spectrum` is a three-rewrite proof
(`unbdMulUO_spectrum` + `essRange_ofReal_volume`). The only genuinely new content was the essRange
computation — the dichotomy "every real value is attained on a positive-measure interval; no
non-real value is approached at all". Method: a probe file (`exact?` + `#check`) to nail the exact
Mathlib spellings before committing to the proof, then the two-direction `essRange` ext-proof.

## What worked / what didn't

- **Worked: the s635 abstraction paid off immediately.** A 1-million-prize-adjacent spectral theorem,
  reduced to a textbook QM headline in ~90 lines, most of which is the essRange geometry.
- **Worked: probe-first for API spelunking.** `exact?` surfaced `abs_im_le_norm` and `ofReal_sub`;
  a Mathlib grep located `Real.volume_Ioo` (in `namespace Real`) — the probe's earlier "unknown"
  was a missing `import Mathlib.MeasureTheory.Measure.Lebesgue.Basic`, not a wrong name.
- **Didn't: `Complex.norm_real` gives the *real norm*, not `abs`.** `‖(r:ℂ)‖ = ‖r‖` (not `|r|`), so
  `abs_sub_lt_iff` couldn't match; fixed with `Real.norm_eq_abs` then `abs_lt`. A coercion-norm trap.
- **Didn't: `rw [Set.mem_setOf_eq]` "pattern not found".** After `ext x`, set membership is already
  definitionally unfolded, so the `rw` had nothing to rewrite; `simp only [Set.mem_setOf_eq,
  Set.mem_Ioo]` is the robust normaliser.

## Proof patterns discovered (reusable)

- **Instantiate a general spectral theorem by computing `essRange` of the concrete symbol.** The
  spectrum of any concrete multiplication operator drops out of `unbdMulUO_spectrum` once you know
  `essRange φ` as a set — the analysis is all in the general theorem; the instance is geometry.
- **`essRange` of an injective real-into-complex symbol = the image's closure via the
  interval/empty-set dichotomy.** For `z` off the curve, exhibit a positive radius with an empty
  near-level-set (a norm lower bound); for `z` on it, exhibit a positive-measure interval. The two
  directions are `measure_empty` and `Real.volume_Ioo`.

## Difficulty calibration

- `positionOperator_spectrum`: rated TRIVIAL (it's an instantiation), actually TRIVIAL — three
  rewrites once `essRange_ofReal_volume` exists.
- `essRange_ofReal_volume`: rated EASY, actually EASY-MEDIUM — the maths is a one-line dichotomy but
  the Lean needed the `norm_real`-gives-real-norm fix and the `simp`-not-`rw` membership normaliser.
- (API hunt): rated "Mathlib surely has these", actually it did — `abs_im_le_norm`, `ofReal_sub`,
  `Real.volume_Ioo`, `Real.norm_eq_abs` — the only cost was a missing import and one coercion trap.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VIII.3 — the position operator
  `(Qψ)(x) = xψ(x)` is the model unbounded self-adjoint operator; `σ(Q) = ℝ`, purely continuous,
  no eigenvectors. This session is that fact, machine-checked.
- Standard QM (Hall, *Quantum Theory for Mathematicians*, ch. 9–10) — position and momentum have
  continuous spectrum ℝ; the absence of eigenvectors is why "eigenstates of position" are
  distributions, not `L²` functions. The `essRange` mechanism (approximate eigenvectors) is the
  rigorous replacement.

## Formalization insights

- A general theorem whose statement is "spectrum = a set-valued invariant of the data" turns every
  concrete spectrum into a *measure-theory exercise about that invariant*, with zero operator theory
  re-done. The cost of the s635 abstraction is amortised across every instance from here on.

## In plain language
Think of the position operator as an endless tape measure laid along a number line: asking "where is the particle?" can return any real reading at all, with no skipped marks and no specially favored ones. The proof works by checking which readings the tape genuinely covers — pour ink along the line and every real number sits inside its own little inked stretch (so it counts as reachable), while any point sitting even slightly off the line stays a fixed distance away and never gets inked (so it is excluded). The result is one perfectly unbroken band of allowed readings — the exact opposite of a ruler with only a few notched positions and gaps between them.
Analogy confidence: 85/100

## How this connects to the mass gap

`σ(Q) = ℝ` is the **gapless extreme** — a continuous spectrum filling all of ℝ, the opposite of a
mass gap. The same machinery, fed a symbol whose essential range is `{0} ∪ [Δ, ∞)`, would produce a
multiplication operator with *exactly* a mass gap `Δ` — a clean toy model of the Yang–Mills
Hamiltonian's gapped spectrum. The position operator and the gapped toy model are two instantiations
of one theorem; the gap is entirely in the symbol's essential range.

## What should happen next

- **The gapped toy model** — a multiplication operator with symbol essential range `{0} ∪ [Δ, ∞)`,
  giving `σ = {0} ∪ [Δ, ∞)` directly: the cleanest formal statement of "a spectral gap", via the
  same `essRange` instantiation. The natural bridge from this arc toward the YM gap picture.
- **The momentum operator** `P` — Fourier-conjugate to `Q`, also `σ(P) = ℝ`; needs the `L²` Fourier
  transform as a unitary intertwiner (`P = F⁻¹ Q F`), a larger build.
- **Or branch for variety** — a `Validation/` frontier channel.

## Open questions

- Can `σ(Q) = ℝ` be upgraded to "purely continuous spectrum" *formally* — i.e. `pointSpectrum Q = ∅`
  and `continuousSpectrum Q = ℝ` in the in-house `spectrum_eq_union` decomposition? That needs `Q`
  closed (`ofLinearPMap` + a closedness lemma) and the atom analysis of `volume`.

## Sorry status changes

**±0 open** — no sorries added; the module is born sorry-free. Open count unchanged; two new genuine
theorems added to the done set.

## Session audit

- Build: green; new module builds with **zero sorries** and zero own warnings (long-line nits
  cleaned); both theorems `assert_no_sorry`-guarded; `positionOperator_spectrum` axiom-clean
  `[propext, Classical.choice, Quot.sound]` (`#print axioms`). Full `lake build` 8598 jobs.
- Honesty: genuine set-equality conclusion `σ(Q) = {z | z.im = 0}` — not vacuous/conditional-form;
  the `essRange` computation has real content (both inclusions exhibited concretely).
- Budget: `ok · full speed`; authored inline (instantiation + one essRange lemma, fast leaf builds).
- Commit: f372e5bd2 (Lean proof + PhysProof.lean wiring).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean` (new; the essRange-of-the-
  coordinate-symbol lemma + the position operator + `σ(Q) = ℝ`)
- `PhysProof.lean` (+1 import wiring the new module into the build root)

## Activity log highlights

`positionOperator_spectrum` **PROVEN** axiom-clean (f372e5bd2) — `σ(Q) = ℝ`, the position operator's
spectrum is exactly the real line, a direct instantiation of s635's `σ(M_φ) = essRange φ` at the
coordinate symbol under Lebesgue measure. Purely continuous, no eigenvectors. The gapless extreme of
the spectral picture. Live-feed: proved emitted. Next: the gapped toy model (symbol essRange
`{0} ∪ [Δ,∞)`) as the cleanest formal "mass gap".
