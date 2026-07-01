# Session 637 — 2026-06-07

> **Autonomous 24h loop, iteration 24.** Heartbeat 328's insight, made concrete: a multiplication
> operator with an **exact mass gap** `Δ` — `σ(M_φ) = {0} ∪ [Δ, ∞)`, PROVEN, axiom-clean, sorry-free.
> The cleanest formal statement of "a spectral gap". **Honest framing: this clarifies what a gap *is*;
> it is NOT progress on the Yang–Mills gap** (whose Hamiltonian is not a multiplication operator).

**Act 1 — What happened**

## Goal

s636 (`σ(Q) = ℝ`) is the *gapless* extreme of the spectral picture; heartbeat 328 noticed that the
same theorem, fed a symbol whose essential range is `{0} ∪ [Δ, ∞)`, hands back a *gapped* spectrum —
"the gap is a property of a set". Goal this session: realise that — build a concrete multiplication
operator with an exact spectral gap `Δ`, the cleanest formal "mass gap", while being explicit that
it is a clarification of the concept, not progress on the (non-multiplication) YM Hamiltonian.

## What we proved (closed — sorry-free, axiom-clean)

New module `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean`:

- **`gapSymbol Δ`** — the engineered symbol `g(x) = if x ≤ 0 then 0 else x + Δ` (as `ℝ → ℂ`), which
  takes `0` and every value `≥ Δ` but **nothing in `(0, Δ)`**; plus `gapSet Δ = {0} ∪ [Δ, ∞)`,
  measurability, `gapSymbol_mem` (every value lies in `gapSet`), and `isClosed_gapSet`.
- **`essRange_gapSymbol`** — `essRange (gapSymbol Δ) volume = {0} ∪ [Δ, ∞)`.
- **`gappedOperator_spectrum`** — `σ(M_φ) = {0} ∪ [Δ, ∞)`, by `unbdMulUO_spectrum` + the above.
- **`gappedOperator_has_gap`** — `0 ∈ σ` **and** no real `z` with `0 < z < Δ` lies in `σ`: the
  spectrum omits the open interval `(0, Δ)` above its bottom. A machine-checked self-adjoint operator
  with an exact spectral gap `Δ`.

All three headline theorems `assert_no_sorry`-guarded; both `gappedOperator_spectrum` and
`gappedOperator_has_gap` axiom-clean `[propext, Classical.choice, Quot.sound]` (`#print axioms`).
Full `lake build` green (8599 jobs). Open count unchanged (no sorries added).

## The honesty boundary (load-bearing)

`gappedOperator_has_gap` is a genuine implication with a concrete witness (the operator exists, the
gap is real) — not vacuous, not conditional-form. But it must not be over-read: **the Yang–Mills
Hamiltonian is not a multiplication operator**, so its spectrum cannot be read off a symbol, and that
is exactly the source of the Clay problem's difficulty. The toy model's value is *conceptual* — it
shows a spectral gap is a property of one set (the symbol's essential range omitting an interval) and
that the in-house framework can express a gapped self-adjoint operator. The module docstring, the
commit message, and this journal all say so explicitly, to keep the result from masquerading as
progress on the real gap.

**Act 2 — How it was done**

## How it was done — one insight cut the case count

The non-membership half of `essRange = {0} ∪ [Δ, ∞)` naively splits into three regions (non-real `z`;
real `z < 0`; real `0 < z < Δ`). It **collapses to a single argument**: every value of `φ` lies in
the closed set `gapSet`, so any `z ∉ gapSet` has positive `infDist` to it, and `dist (φ x) z ≥
infDist z gapSet` for all `x` — the near-level-set at that radius is empty. One `infDist`-to-a-closed-
set fact replaces the three cases. The membership half is two positive-measure interval witnesses
(`measure_mono` into `volume_Ioo`). The spectrum then drops out of s635 by one rewrite.

## What worked / what didn't

- **Worked: `infDist` to the closed value set unified the non-membership cases.** Recognising that
  `range φ ⊆ gapSet` (closed) turns "z is off the set in one of three ways" into "z is bounded away
  from the whole set" — a single line via `infDist_le_dist_of_mem` + `infDist_pos_iff_notMem_closure`.
- **Worked: the gap statement is a clean 4-line corollary** — `rw [gappedOperator_spectrum]` then
  case-split the `{0} ∪ [Δ,∞)` membership against `0 < z < Δ`.
- **Didn't (4 build iterations on Lean traps, not maths):**
  - forgot `open scoped ENNReal` → `ℝ≥0∞` was unparseable, a *syntax* error that cascaded spurious
    metavariable errors through the whole theorem (the real cause hid behind fallout);
  - `IsClosed` / `closure` inside `namespace UnboundedOperator` resolve to the **in-house** unbounded-
    operator predicates, not the topological ones — had to write `_root_.IsClosed` (a known arc gotcha
    that bit anyway);
  - `infDist_pos_iff_notMem_closure` is `z ∉ closure s ↔ 0 < infDist z s` (use `.mp`, not `.mpr`);
  - `fun_prop`/`measurability` both failed on the piecewise symbol — explicit `Measurable.ite`.

## Proof patterns discovered (reusable)

- **`essRange` non-membership via `infDist` to the closed value set.** For ANY concrete symbol with
  `range φ ⊆ S` and `S` closed, `z ∉ S ⟹ z ∉ essRange φ` in one argument (no per-region case split).
  The reusable half of every concrete essential-range computation.
- **A spectral gap is `essRange` omitting an interval.** With `σ(M_φ) = essRange φ` (s635), realising
  any prescribed closed spectrum — gapped or not — is exactly building a symbol with that essential
  range; the operator theory is never re-touched.

## Difficulty calibration

- `essRange_gapSymbol`: rated MEDIUM (a 5-case essential-range computation), actually MEDIUM-but-the-
  maths-was-3-cases — the `infDist` unification cut non-membership to one; the real cost was four Lean
  gotchas (ENNReal open, `_root_.IsClosed`, iff direction, piecewise measurability), not the analysis.
- `gappedOperator_has_gap`: rated EASY, actually EASY — a set-membership case split after one rewrite.
- (overall): rated "the crown, could be long", actually one iteration — s635 carried the weight; this
  was symbol engineering + one essential-range computation.

**Act 3 — Reference**

## Literature

- Reed–Simon, *Methods of Modern Mathematical Physics I* (1980), VIII.3 — the spectrum of a
  multiplication operator is the essential range of its symbol; a symbol omitting an interval gives an
  operator with a spectral gap there. This session is that, machine-checked, with an explicit gap.
- *Spectral gap* (standard spectral theory) — a self-adjoint operator has a gap `(a, b)` when
  `σ ∩ (a, b) = ∅`; the YM mass gap is the assertion that the Hamiltonian's spectrum has a gap `(0, Δ)`
  above the vacuum. The toy model exhibits the *shape* of that statement on a tractable operator.

## Formalization insights

- Once a spectral theorem is `σ = (set-valued invariant of the data)`, *every* qualitative spectral
  feature (gap, continuity, boundedness, discreteness) becomes a statement about that invariant —
  provable by constructing data with the right invariant, with zero new operator theory. The gapped
  toy model and the gapless position operator are the same theorem, two symbols apart.

## In plain language
Picture a tuning dial whose printed marks read 0 and then jump straight to a threshold Δ, leaving the whole band between them blank — the instrument can sound silence (0) or any pitch at or above Δ, but nothing in between. The session built exactly such a dial as a precise mathematical operator and proved its set of reachable settings (its spectrum) is just the printed marks, which by construction skip the (0, Δ) band: a clean, machine-checked spectral gap. The slick step was noticing that every printed mark already sits inside one fixed labelled strip, so any forbidden number is automatically too far from that strip to ever be hit — replacing three separate checks with a single distance measurement. The caveat the session insists on: the real Yang–Mills instrument is not a simple printed dial, so this pins down what a gap is, not how to prove the hard one exists.
Analogy confidence: 82/100

## How this connects to the mass gap

This is the formal answer to "what *is* a mass gap, spectrally" — `σ` omitting `(0, Δ)` above `0`,
here realised by a concrete operator. It is the **definitional** companion to the YM programme, not a
step inside it: it names precisely what the hard problem must establish (a gap in `σ(H_YM)`) and
underscores why it is hard (`H_YM` is not a multiplication operator, so its `σ` is not read off a
symbol). Knowing the target's exact shape on a tractable model sharpens the real attack.

## What should happen next

- **Spectrum decomposition for these operators** — `pointSpectrum (gappedOperator) = {0}` (the atom
  at `0` from the positive-measure set `{x ≤ 0}`) and the rest continuous, via the in-house
  `spectrum_eq_union` (needs the operator closed: `ofLinearPMap` + a closedness lemma).
- **The momentum operator** `P = F⁻¹ Q F`, `σ(P) = ℝ` — needs the `L²` Fourier transform as a unitary
  intertwiner (a larger build).
- **Or branch for variety** — a `Validation/` frontier channel; the spectral arc is a closed chapter.

## Open questions

- Is the atom at `0` genuinely point spectrum here? Under `volume`, `{x ≤ 0}` has infinite measure, so
  `1_{x≤0} ∉ L²` — the eigenvector "at 0" may not exist either, making even `0` continuous rather than
  point spectrum. Worth checking before claiming `pointSpectrum = {0}`.

## Sorry status changes

**±0 open** — no sorries added; the module is born sorry-free. Open count unchanged; three new genuine
theorems added to the done set.

## Session audit

- Build: green; new module builds with **zero sorries** and zero own warnings (`open scoped ENNReal`
  added, long-line nits cleaned); three theorems `assert_no_sorry`-guarded; both spectrum theorems
  axiom-clean (`#print axioms`). Full `lake build` 8599 jobs.
- Honesty: `gappedOperator_has_gap` is a real implication with a concrete witness (non-vacuous,
  non-conditional-form); the "NOT the YM gap" caveat is stated in-module, in the commit, and here.
- Budget: `ok · full speed`; authored inline (one essential-range computation + corollary).
- Commit: 24f7ce18a (Lean proof + PhysProof.lean wiring).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/MassGapToyModel.lean` (new; the gapped symbol + `essRange =
  {0}∪[Δ,∞)` + the gapped operator + `σ = {0}∪[Δ,∞)` + the explicit `has_gap` corollary)
- `PhysProof.lean` (+1 import wiring the new module into the build root)

## Activity log highlights

`gappedOperator_has_gap` **PROVEN** axiom-clean (24f7ce18a) — a multiplication operator with an exact
mass gap `Δ`, `σ(M_φ) = {0} ∪ [Δ, ∞)`, `0 ∈ σ` and `(0,Δ)` entirely outside `σ`. The cleanest formal
"spectral gap", same s635 theorem with a gapped symbol; essRange non-membership unified to one
`infDist` argument. Explicitly NOT progress on YM (clarification of what "gap" means). Live-feed:
proved emitted. Next: the spectrum decomposition (pointSpectrum), or the momentum operator.
