# Session 408 — 2026-05-06

## Goal

Iter-8 of the autonomous loop. Iter-7 (session 407 closing) had parked
on the SignedRiesz scaffolding with the candidate-set framework + 3
sorry-free lemmas (`bddPosPartSet_zero_mem`, `bddPosPartSet_nonempty`,
`bddPosPartSet_bddAbove`). Heartbeat 153 named the iteration's task as
"pick up exactly where iter-7 parked" — extend the positive-part
construction toward the four-property cone characterization (nonneg,
bounded, monotone, scalar-homogeneous, additive).

This session tackles the first four. Additivity is reserved for a
future iteration because the splitting lemma (write `h ≤ f + g` as
`h = h₁ + h₂` with `h₁ ≤ f` and `h₂ ≤ g`) is structurally larger
than the rest of the cone properties combined.

## What we landed

`PhysProof/Analysis/Measure/SignedRiesz.lean` — four sorry-free lemmas
extending iter-7's framework. ~108 LOC, three atomic commits:

1. **`bddPosPart_nonneg`** (commit `1716bfe6`, 4 LOC).
   `0 ≤ φ⁺(f)` for `f ≥ 0`. Immediate from `le_csSup` applied to the
   `bddPosPartSet_zero_mem` witness (g = 0 is admissible, φ 0 = 0).

2. **`bddPosPart_le_opNorm_mul_norm`** (same commit, ~25 LOC).
   `φ⁺(f) ≤ ‖φ‖ · ‖f‖`. Uses `csSup_le` with the per-element
   operator-norm bound that iter-7 had already proved inside
   `bddPosPartSet_bddAbove`. The shared bound makes the sSup version
   essentially a re-quote.

3. **`bddPosPart_mono`** (commit `4da49ca2`, ~9 LOC). If `0 ≤ f ≤ g`
   pointwise, then `φ⁺(f) ≤ φ⁺(g)`. Pure subset argument:
   `bddPosPartSet φ f ⊆ bddPosPartSet φ g` (every admissible h for f
   is also admissible for g), and `csSup_le_csSup` closes.

4. **`bddPosPart_smul_nonneg`** (commit `dda65283`, ~70 LOC).
   `φ⁺(c • f) = c · φ⁺(f)` for `c ≥ 0`, `f ≥ 0`. The capstone of the
   iteration. Proof structure (`le_antisymm`):

   - **(≤) direction.** Take admissible g with `0 ≤ g ≤ c • f`.
     - `c = 0` case: `c • f = 0` forces `g = 0` pointwise (le_antisymm
       on `0 ≤ g x ≤ 0`), so `φ g = 0 = 0 · X`.
     - `c > 0` case: rescale by `c⁻¹`. Set `h := c⁻¹ • g`. Then
       `0 ≤ h ≤ f` (using `c⁻¹ * (c * f x) = f x` via `field_simp`),
       so `φ h ≤ φ⁺(f)`. Combine with `φ g = c · φ h` (linearity)
       and multiply through.
   - **(≥) direction.** Show `c · φ⁺(f) ≤ φ⁺(c • f)`.
     - `c = 0` case: use `subst hc0` to substitute `c := 0` in both
       goal and hypothesis; then `0 = 0 · X ≤ φ⁺(0 • f)` follows
       from `bddPosPart_nonneg`. The `subst` was load-bearing here —
       my first attempt used `rw [hc0]` which only rewrites the goal,
       not the hypothesis `h_cf_nn`, and the build flagged the
       mismatch immediately.
     - `c > 0` case: divide both sides by `c` (allowed since `c > 0`),
       reduce to `φ⁺(f) ≤ φ⁺(c • f) / c`. For each admissible h ≤ f,
       `c • h` is admissible for `c • f` and `φ(c • h) = c · φ h`,
       so `c · φ h ∈ bddPosPartSet φ (c • f)`. Take csSup.

## What we did NOT prove

- **`bddPosPart_additive`**. The next Folland §7.3 step. Requires the
  splitting lemma: for `h ≤ f + g`, construct `h₁ = h ⊓ f` and
  `h₂ = h - h₁` so that `h₁ ≤ f`, `h₂ ≤ g`, and `h = h₁ + h₂`. The
  `⊓` (pointwise min) on `C(K, ℝ)` is in
  `Mathlib.Topology.ContinuousMap.Lattice`; the construction is
  standard but ~80-120 LOC alone.

- **`signed_riesz_representation`** itself. Still the multi-iteration
  capstone. After additivity lands, the next steps are
  `bddPosPart_extend_to_linear` (`f = f⁺ - f⁻`), then defining the
  negative-part functional and pulling back to a SignedMeasure via
  `RealRMK.rieszMeasure` on each component.

## Calibration

Predicted: 3 lemmas (nonneg, le_norm, homogeneous). Actual: 4
(monotone added between le_norm and homogeneous as a structurally
simpler stepping stone, useful downstream for additivity).

`bddPosPart_smul_nonneg` was MEDIUM, ~70 LOC, ~25 minutes including
two iteration cycles to fix linter style warnings (`show` →
`change` per Lean's `linter.style.show`) and one type-mismatch
fixup (`rw [hc0]` → `subst hc0`). Calibration on target — the
iteration's content matches what a MEDIUM Folland-style positive-
functional homogeneity argument needs.

The pattern that paid off: prove `bddPosPart_nonneg` first (4 LOC,
trivial), then `bddPosPart_mono` (9 LOC), then the heavy lemma
(~70 LOC). Each easy lemma was a probe that confirmed the framework
held; landing the heavy lemma after didn't surprise. Iter-7's
3-lemma audit-then-code pattern carried into iter-8 cleanly.

## Session audit

- `lake build PhysProof.Analysis.Measure.SignedRiesz`: clean (2470
  jobs, ~1.6s incremental).
- 0 errors. 2 expected `sorry` warnings on the two scaffolding
  theorems (unchanged from iter-7).
- 2 pre-existing iter-7 unused-section-var warnings on
  `bddPosPartSet_zero_mem` / `bddPosPartSet_bddAbove`. The new
  iter-8 lemmas (`_nonneg`, `_le_opNorm_mul_norm`, `_mono`,
  `_smul_nonneg`) consume all type-class assumptions and don't
  trigger that linter.
- Net effect on open-sorry count: 0 change (still 5 open: 2
  attackable in SignedRiesz + 3 permanent in HonestGaps).
- Net effect on done count: +4 genuine.

## Literature

- Folland, G.B. *Real Analysis*. Wiley, 2nd ed., 1999. §7.3 (signed
  measures, Hahn decomposition, Riesz representation for `C(K)*`).
  Today's lemmas correspond to the §7.3 step 1 sub-properties of
  the φ⁺ construction.
- Rudin, W. *Functional Analysis*. McGraw-Hill, 2nd ed., 1991. §6
  (Riesz–Markov–Kakutani for bounded linear functionals). Rudin's
  account treats positive homogeneity as a one-line corollary of
  the supremum's bilinear scaling — the in-house formalization
  needed ~70 LOC for the same statement, which is the standard
  cost of explicit case-splitting on `c = 0` vs `c > 0`.
- Mathlib v4.30:
  - `Mathlib.Order.ConditionallyCompleteLattice.Basic`:
    `csSup_le`, `le_csSup`, `csSup_le_csSup`. Used throughout.
  - `Mathlib.Algebra.Order.Field.Basic`: `le_div_iff₀` (the
    division-into-multiplication move in the c > 0 (≥) branch).
  - `Mathlib.Topology.ContinuousMap.Algebra`: `ContinuousMap.smul`,
    `ContinuousMap.zero_apply`, `ContinuousMap.smul_apply` (for
    the pointwise-scalar-action equalities `(c • f) x = c * f x`).

## In plain language
Think of the functional as a scoring meter, and for each target profile f (a non-negative height curve) build its best-from-below score by fitting every shorter non-negative shape that stays under f — like sand poured beneath a lid — and keeping the highest meter reading any such shape earns. This session nails down four common-sense rules for that best-from-below score: it is never negative (the empty shape always fits and reads zero, so you can never do worse), it can never exceed the meter's sensitivity times how tall f is, raising the lid to a taller profile only admits more shapes so the best score can only climb, and stretching the lid to c times its height stretches the best score by the same factor c. Proving that two lids side by side add up — that the best score under f + g equals the best under f plus the best under g — was left for a later session, because it needs a trickier way to slice one shape cleanly into two pieces.
Analogy confidence: 82/100

## Open questions

- **The splitting lemma for additivity.** For `0 ≤ h ≤ f + g` (with
  `f, g ≥ 0`), set `h₁ := h ⊓ f`, `h₂ := h - h₁`. Then `0 ≤ h₁ ≤ f`
  is immediate; `0 ≤ h₂` requires `h₁ ≤ h` (from `min_le_left` ish),
  and `h₂ ≤ g` requires `h - (h ⊓ f) ≤ g` i.e. `h ≤ g + h ⊓ f`. The
  last inequality holds because `h ≤ f + g` and `h ⊓ f` matches `h`
  whenever `h ≤ f` (so the slack `f - h ⊓ f = (f - h)⁺` is what `h`
  exceeds at points where `h > f`). The full pointwise argument is
  ~10 lines; encoding it in `C(K, ℝ)`'s lattice structure is the
  question.

- **Bridge between `(c • f) x = c • (f x)` (smul-on-codomain) and
  `c * f x` (multiplication).** I used `change 0 ≤ c * f x` to
  unfold the smul; once unfolded, `mul_nonneg` closes. The cleaner
  approach would name a `simp` lemma or use `ContinuousMap.smul_apply`
  directly. Worth noting if the same pattern recurs for additivity.

- **The c = 0 branch of `bddPosPart_smul_nonneg` (≥) direction took
  one debug cycle.** `rw [hc0]` only rewrites the goal, not the
  hypothesis `h_cf_nn` that `bddPosPart_nonneg` needs. `subst hc0`
  substitutes `c := 0` everywhere, fixing both. Worth recording as
  a pattern: when a case-split needs the substituted variable in
  later hypothesis arguments, prefer `subst` over `rw`.

## Strategic carry-forward

1. **Iter-9: `bddPosPart_additive`.** The splitting lemma is the
   structural barrier; once it lands, the additive equality follows
   by `le_antisymm` similar to homogeneous (forward: split, sum two
   sup bounds; backward: add admissible halves, take sup of sum).
   Estimated ~80-120 LOC for splitting + ~40 LOC for the assembly.
   This is the next iteration's headline.

2. **Iter-10: extend φ⁺ to all `C(K, ℝ)`** via the standard
   `f = f⁺ - f⁻` decomposition (using `Mathlib.Topology.ContinuousMap.Lattice`'s
   pos/neg-part operators). Define `bddNegPart φ := bddPosPart φ - φ`,
   verify positivity (the Hahn-Jordan-of-functional payoff).

3. **Iter-11+: bridge to Mathlib `RealRMK.rieszMeasure`** to obtain
   the positive Borel measures, combine via
   `JordanDecomposition.toSignedMeasure_sub`. After this, the
   `signed_riesz_representation` body is a routine assembly.

4. **Active pillar remains `riemann`** — SignedRiesz is the Track A
   in-house Mathlib-debt build for the riemann pillar's
   spectral-bridge surface. Pillar rotation deferred until at least
   `bddPosPart_extend_to_linear` lands (the structural pivot point).

5. **Heartbeat candidate.** Worth a heartbeat note that "the audit-
   then-code pattern from iter-7 generalized into the cone-property
   ladder for iter-8: 1 trivial → 1 medium-easy → 1 medium → 1 hard
   = 4 sorry-free lemmas in one iteration." The pattern: prove the
   trivial framework lemmas first, even if you "know" they hold —
   they're probe attempts that confirm the type signatures hold
   under the project's type-class environment, and they build
   muscle memory for the heavy lemma's tactic vocabulary.
