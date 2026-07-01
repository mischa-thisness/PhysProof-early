# Session 639 — 2026-06-07

> **Autonomous 24h loop, iteration 26.** Closed the s637→s638→s639 correction loop:
> **`pointSpectrum(gapped) = {0}` — the gapped operator has exactly one eigenvalue, a ground state
> at `0`**, PROVEN, axiom-clean. The gapped toy model is now fully spectrally decomposed:
> point spectrum `{0}` (ground state) ⊔ continuous `[Δ, ∞)`.

**Act 1 — What happened**

## Goal

s638 proved `pointSpectrum Q = ∅` and recorded a correction-in-waiting: heartbeat 329 had speculated
the gapped operator's bottom value `0` might be continuous (worried `1_{x≤0} ∉ L²`); s638 noticed a
*finite* sub-piece is an `L²` eigenvector but did **not** prove it. Goal: prove
`pointSpectrum(gapped) = {0}`, turning the informal correction into a theorem.

## What we proved (closed — sorry-free, axiom-clean)

Added to `MassGapToyModel.lean` (now importing `PositionOperatorSpectrum` for the general
`unbdMulUO_pointSpectrum_subset`):

- **`gappedOperator_zero_mem_pointSpectrum`** — `0 ∈ pointSpectrum`: `1_{(-1,0)}` is an `L²`
  eigenvector (the symbol vanishes on `(-1, 0)`, so `φ · 1_{(-1,0)} = 0`), nonzero
  (`‖1_{(-1,0)}‖ = 1`), and in the domain.
- **`gappedOperator_pointSpectrum_subset_zero`** — `pointSpectrum ⊆ {0}`: for `z ≠ 0` the level set
  `{x | g(x) = z}` is null (empty for non-real `z`; contained in the single point `{z.re − Δ}` for
  real `z ≠ 0`), so by `unbdMulUO_pointSpectrum_subset` no nonzero `z` is an eigenvalue.
- **`gappedOperator_pointSpectrum`** — `pointSpectrum = {0}`.

All `assert_no_sorry`-guarded; `gappedOperator_pointSpectrum` axiom-clean
`[propext, Classical.choice, Quot.sound]` (`#print axioms`). Full `lake build` green (8599 jobs).
Open count unchanged.

## The correction loop, closed

heartbeat 329 (s637): *speculated* `0` might be continuous → heartbeat 330 (s638): *informally
corrected* (a finite sub-piece is in `L²`) → s639: *formally proved* `0 ∈ pointSpectrum`. The
speculation was logged as a question, never a claim, so each step was an answer, not a retraction.
The gapped toy model now has a complete spectral decomposition: a **ground state** (point spectrum
`{0}`) separated by `Δ` from a **continuum** (`[Δ, ∞)`, no atoms).

**Act 2 — How it was done**

## How it was done

`⊇` (the ground state): `indicatorConstLp` on `(-1, 0)` — the standard finite-measure eigenvector,
with `φ · 1_S =ᵐ 0` (symbol zero on `S`), domain membership via `memLp_congr_ae … MemLp.zero`, and
`shift 0 = 0` from the s635 shift-unfolding lemma. `⊆`: the general `unbdMulUO_pointSpectrum_subset`
(eigenvalues are atoms) reduces it to "for `z ≠ 0`, `{g = z}` is null", a one-point/empty level set.

## What worked / what didn't

- **Worked: the finite-sub-piece insight.** Heartbeat 329's worry was about `1_{x≤0}` (infinite
  measure, not `L²`); the fix is that *any* finite sub-interval of `{x ≤ 0}` is an eigenvector — the
  eigenvalue only needs a *positive-measure*, not full-measure, level set.
- **Worked: the general "eigenvalues are atoms" lemma carried the `⊆` direction** for free.
- **Didn't: `gappedOperator` is a `def`, so the `unbdMulUO_*` lemmas didn't syntactically match** the
  goal until I `change`d it to the unfolded `unbdMulUO (gapSymbol_measurable Δ)` form.
- **Didn't: `measure_mono_null` has no `s₂` argument name** — extracted the subset as a `have` and
  applied positionally (`measure_mono_null hsub Real.volume_singleton`).
- **Cleaned: `hΔ` is genuinely unused in `essRange_gapSymbol`** (the essential range is `{0}∪[Δ,∞)`
  for *any* `Δ`; only the gap *interpretation* needs `Δ > 0`) — renamed to `_hΔ`.

## Proof patterns discovered (reusable)

- **A multiplication operator's eigenvalue needs only a positive-measure level set, not full.** The
  eigenvector is `1_S` for any finite-measure `S ⊆ {φ = z}`; this is why atoms of `φ_*μ` (not
  full-measure values) are exactly the point spectrum.
- **`change` to the `unbdMulUO` form before applying the general `unbdMulUO_*` lemmas** to a concrete
  operator defined as `unbdMulUO …` — the `def` blocks syntactic matching.

## Difficulty calibration

- `gappedOperator_zero_mem_pointSpectrum`: rated MEDIUM (eigenvector construction), actually MEDIUM —
  the `indicatorConstLp` plumbing + the `def`-unfold `change` were the work; the maths was one line.
- `gappedOperator_pointSpectrum_subset_zero`: rated EASY-MEDIUM, actually EASY — the general lemma +
  a null level set; the only care was the `z ≠ 0` real/non-real split.
- (the correction): rated "would need the ⊇ construction I skipped in s638", actually exactly that —
  one focused iteration closed it.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VII–VIII — the point spectrum of a
  multiplication operator is the set of atoms of the symbol's distribution; eigenvectors are
  indicators of positive-measure level sets. This session is that, on the gapped symbol.
- Standard QM — a Hamiltonian with a ground state (discrete bottom eigenvalue) above which lies a
  continuum is the textbook picture of a gapped system; the gapped toy model realises exactly that
  spectral *shape*.

## Formalization insights

- The full point/continuous split of a multiplication operator is decided by *measure theory on the
  symbol*: atoms of `φ_*μ` are point spectrum, the non-atomic part is continuous. No operator
  analysis beyond the s635 spectrum theorem is needed — the decomposition is downstream of `essRange`
  plus atom analysis.

## In plain language
Picture a long strip painted with a continuum of shades, one shade at each position, where the operator's value at a spot is just whatever shade is painted there. A shade counts as a true "named color" of the strip only if a whole block of it — not a single hairline width — is painted that exact shade. This session proved the toy operator's strip is painted solid with one shade (call it "0") across a finite block, so that lone named color is the ground state, while every other shade above a threshold Δ shows up only at a single isolated point and so fails to qualify. The strip therefore has exactly one named color, then a clean empty gap of width Δ, then an unbroken gradient — the same vacuum-plus-gap-plus-continuum shape the mass gap asserts.
Analogy confidence: 85/100

## How this connects to the mass gap

The gapped operator is now a **fully decomposed** spectral model of the mass-gap *shape*: a vacuum
(ground state, point spectrum at `0`) separated by `Δ` from a scattering continuum (`[Δ, ∞)`). This
is the clearest toy of the structure the Yang–Mills gap asserts — vacuum + gap + continuum — while
remaining, honestly, a multiplication operator and not `H_YM`. The value is a precise, machine-checked
picture of *what the answer looks like*, against which the real construction can be measured.

## What should happen next

- **The continuous spectrum, formally** — `continuousSpectrum(gapped) = (Δ, ∞)` (or `[Δ,∞)`) via the
  in-house `spectrum_eq_union` (needs the operator *closed*: `ofLinearPMap` + a closedness lemma —
  the genuinely new ingredient, and the gateway to the residual-spectrum-empty result for self-adjoint
  operators).
- **The momentum operator** `P = F⁻¹ Q F` — needs the `L²` Fourier transform as a unitary intertwiner.
- **Or branch for variety** — a `Validation/` frontier channel; the spectral arc is a closed chapter.

## Open questions

- The cleanest path to `continuousSpectrum`: is the in-house `spectrum_eq_union` (point ⊔ continuous ⊔
  residual) the right tool, or is a direct "no atoms on `(Δ,∞)` + spectrum membership" argument
  simpler? `spectrum_eq_union` needs closedness, which the arc has not yet built for `unbdMulUO`.

## Sorry status changes

**±0 open** — no sorries added; all three theorems born sorry-free. Open count unchanged; three new
genuine theorems added to the done set.

## Session audit

- Build: green; the extended module builds with **zero sorries** and zero own warnings (`show`→`change`
  fixed, `hΔ`→`_hΔ`); all three new theorems `assert_no_sorry`-guarded; `gappedOperator_pointSpectrum`
  axiom-clean (`#print axioms`). Full `lake build` 8599 jobs.
- Honesty: the s637→s639 correction is fully closed — the `0`-eigenvalue is now *proved*, not claimed;
  genuine `= {0}` / `⊆` conclusions, no vacuity.
- Budget: `ok · full speed`; authored inline (eigenvector + ⊆ via the general lemma).
- Commit: 98d797a31.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` (+ import of `PositionOperatorSpectrum`
  for the general atom lemma; + the `0`-eigenvalue, the `⊆ {0}` bound, and `pointSpectrum = {0}`;
  + 2 `assert_no_sorry` guards; `hΔ → _hΔ` in `essRange_gapSymbol`)

## Activity log highlights

`gappedOperator_pointSpectrum` **PROVEN** axiom-clean (98d797a31) — `pointSpectrum(gapped) = {0}`, a
ground state at `0` (eigenvector `1_{(-1,0)}`), the rest `[Δ,∞)` continuous. Closes the s637→s638→s639
correction loop (heartbeat 329's speculation now a theorem). The gapped toy model is fully spectrally
decomposed: vacuum + gap `Δ` + continuum. Live-feed: proved emitted. Next: `continuousSpectrum` via
`spectrum_eq_union` (needs operator closedness — the new ingredient).
