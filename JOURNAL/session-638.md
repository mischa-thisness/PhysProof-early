# Session 638 — 2026-06-07

> **Autonomous 24h loop, iteration 25.** Resolved s637's carried-forward open question (for `Q`):
> **the position operator has no eigenvectors — `pointSpectrum Q = ∅`, PROVEN, axiom-clean.** The
> rigorous "there is no eigenstate of position in `L²`"; `σ(Q) = ℝ` is *all* approximate eigenvectors.

**Act 1 — What happened**

## Goal

s636 gave `σ(Q) = ℝ`; s637 closed with an open question about point spectrum — is the bottom of a
multiplication operator's spectrum a genuine eigenvalue, or only approached? For the position
operator the answer is the famous one: *no* eigenvectors at all. Goal: prove `pointSpectrum Q = ∅`
via a reusable general lemma about eigenvalues of multiplication operators.

## What we proved (closed — sorry-free, axiom-clean)

Added to `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean`:

- **`unbdMulUO_pointSpectrum_subset`** — `pointSpectrum (M_φ) ⊆ {z | μ {x | φ x = z} ≠ 0}`:
  eigenvalues are *atoms* of the symbol's distribution. An eigenvector `x` satisfies `(φ − z)·x = 0`
  a.e.; off the level set `{φ = z}` the factor `φ − z` is nonzero, so `x = 0` there; a nonzero `x`
  therefore forces `μ{φ = z} > 0`.
- **`positionOperator_pointSpectrum_empty`** — `pointSpectrum Q = ∅`: every level set
  `{x | (x:ℂ) = z}` is a null singleton (real `z`) or empty (non-real `z`) under Lebesgue, so no `z`
  is an eigenvalue.

Both `assert_no_sorry`-guarded; `positionOperator_pointSpectrum_empty` axiom-clean
`[propext, Classical.choice, Quot.sound]` (`#print axioms`). Full `lake build` green (8599 jobs).
Open count unchanged.

## An honest correction to heartbeat 329

Heartbeat 329 (last hour) speculated that the gapped operator's bottom value `0` "might be continuous
spectrum too" because `{x ≤ 0}` has infinite Lebesgue measure, so `1_{x≤0} ∉ L²`. That worry was
half-right and the conclusion was **wrong**: a *finite* sub-piece `1_{[-1,0]} ∈ L²` is a genuine
eigenvector at `0` (`φ · 1_{[-1,0]} = 0` a.e.), so `0 ∈ pointSpectrum(gapped)` — the gapped operator
has a real eigenvalue (a "ground state") at `0`. The general lemma here proves only the *position*
case (`pointSpectrum Q = ∅`, all level sets null); the gapped `0`-eigenvalue is the ⊇ direction, which
I did **not** prove this session — carried forward, explicitly, as the correction to record.

**Act 2 — How it was done**

## How it was done

The general lemma is the eigenvector-vanishing argument: `shiftByScalar z x = 0 ⟹ (φ−z)·x =ᵐ 0`
(via `unbdMulUO_shiftByScalar_coeFn` + `⇑0 =ᵐ 0`); `μ{φ=z} = 0 ⟹ φ−z ≠ 0 a.e.` (`ae_iff` +
`sub_eq_zero`); `mul_eq_zero` then forces `x =ᵐ 0`, contradicting `x ≠ 0` (`Lp.eq_zero_iff_ae_eq_zero`
+ `Subtype.ext`). The position instance is a two-case level-set computation (`Real.volume_singleton`
/ `measure_empty`).

## What worked / what didn't

- **Worked: the general `⊆` lemma is the reusable half.** "Eigenvalues are atoms" holds for any
  measurable symbol; the position result is one corollary, the gapped `0`-eigenvalue another.
- **Worked: the eigenvector-vanishing argument reused the s635 shift-unfolding lemma directly.**
- **Didn't: `Set.eq_empty_iff_forall_not_mem` was renamed.** Mathlib's `not_mem → notMem` sweep —
  `Set.eq_empty_iff_forall_notMem`. (Same family as the `infDist_pos_iff_notMem_closure` from s637.)

## Proof patterns discovered (reusable)

- **Eigenvalues of a multiplication operator are atoms of the pushforward.** `pointSpectrum (M_φ) ⊆
  {z | μ{φ=z} ≠ 0}` — point spectrum is carried entirely by positive-measure level sets; under a
  non-atomic measure (Lebesgue) the point spectrum is empty.
- **`shift = 0 ⟹ symbol·x =ᵐ 0` then `mul_eq_zero` a.e.** The standard way to extract pointwise
  vanishing from an operator equation, given the a.e. shift action.

## Difficulty calibration

- `unbdMulUO_pointSpectrum_subset`: rated EASY-MEDIUM, actually EASY — the shift-unfolding + a.e.
  `mul_eq_zero` did it; the only care was the final `Subtype.ext` against the `Lp` zero.
- `positionOperator_pointSpectrum_empty`: rated TRIVIAL, actually TRIVIAL — two null level sets.
- (gotcha): rated "names are stable", actually one rename (`notMem`) — the recurring `not_mem→notMem`
  sweep, exactly the family that bit in s637.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VII–VIII — multiplication operators
  under a non-atomic measure have empty point spectrum; the spectrum is purely continuous. The
  position operator is the canonical example.
- Standard QM (Hall, *Quantum Theory for Mathematicians*, ch. 9) — "position eigenstates" `|x⟩` are
  distributions, not `L²` vectors; this session is the formal statement of their non-existence in the
  Hilbert space.

## Formalization insights

- A spectral *type* (point vs continuous) is, for multiplication operators, a property of the
  measure's atoms relative to the symbol — a measure-theoretic fact, not an operator-analytic one.
  The whole point/continuous/residual decomposition for `M_φ` should reduce to atom analysis of `φ_*μ`.

## In plain language
For an exact value to be a genuine resting state of a measurement (an eigenvalue), a whole chunk of the system carrying positive weight has to share that one value — like a loaded die, each of whose faces holds real probability. The position operator instead labels every point of a continuous line by its coordinate, and any single exact coordinate is an infinitely thin slice with zero weight, so no one position can ever hold a resting state. The upshot: a particle has no "sits exactly here" state at all — the smooth, weightless opposite of the discrete, weighted rungs a ground state or mass gap would live on.
Analogy confidence: 83/100

## How this connects to the mass gap

Point spectrum is where *bound states* (and the vacuum) live; continuous spectrum is scattering. The
gapped toy model's eigenvalue at `0` (carried forward) is a *ground state*; the YM mass gap is exactly
the assertion that the vacuum (a point-spectrum value, `0`) is separated by `Δ` from the rest of the
spectrum. Distinguishing point from continuous spectrum is the structural vocabulary the gap is stated
in — `pointSpectrum Q = ∅` (no bound states, pure scattering) is the opposite extreme.

## What should happen next

- **`pointSpectrum(gapped) = {0}`** — prove the ⊇ direction (the `1_{[-1,0]}` eigenvector), recording
  the s637/s638 correction: the gapped operator has a ground-state eigenvalue at `0`, continuous
  spectrum on `[Δ, ∞)`. A clean, on-theme next step.
- **The full `spectrum_eq_union` decomposition** for these operators (needs the operator closed).
- **Or branch for variety** — a `Validation/` frontier channel.

## Open questions

- For the gapped operator, is `(Δ, ∞)` purely continuous (no atoms, since each `{g = λ} = {λ − Δ}` is
  a null singleton for `λ > Δ`)? Almost certainly yes by the same atom argument — worth confirming
  alongside the `0`-eigenvalue.

## Sorry status changes

**±0 open** — no sorries added; both theorems born sorry-free. Open count unchanged; two new genuine
theorems added to the done set.

## Session audit

- Build: green; the extended module builds with **zero sorries** and zero own warnings; both new
  theorems `assert_no_sorry`-guarded; `positionOperator_pointSpectrum_empty` axiom-clean
  (`#print axioms`). Full `lake build` 8599 jobs.
- Honesty: genuine `∅` / `⊆` conclusions (no vacuity); the heartbeat-329 correction is recorded
  explicitly (the gapped `0`-eigenvalue is NOT yet proved — carried forward, not claimed).
- Budget: `ok · full speed`; authored inline (general lemma + instance, one extended file).
- Commit: b524dde60.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/PositionOperatorSpectrum.lean` (+ `unbdMulUO_pointSpectrum_subset`
  general lemma + `positionOperator_pointSpectrum_empty` instance + 2 `assert_no_sorry` guards)

## Activity log highlights

`positionOperator_pointSpectrum_empty` **PROVEN** axiom-clean (b524dde60) — the position operator has
no eigenvectors, `pointSpectrum Q = ∅`; eigenvalues of `M_φ` are atoms of the symbol's distribution,
and Lebesgue has none. The rigorous "no `|x⟩` in `L²`". Recorded a correction to heartbeat 329: the
gapped operator's `0` IS an eigenvalue (`1_{[-1,0]} ∈ L²`), carried forward to prove. Live-feed:
discovery emitted. Next: `pointSpectrum(gapped) = {0}` (the ground-state correction).
