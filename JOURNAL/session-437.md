# Session 437 — 2026-05-08

## Goal

Continue the autonomous-loop arc on AnalyticVector.lean. After
s434–s436's substantial work (15 sorry-free lemmas/defs across the
continuity surface, first-derivative-at-0, and shifted-orbit
construction), this session's small target was a `@[simp]` lemma
streamlining downstream rewrites involving the shifted orbit's
evolution at zero.

## What we landed

One iteration · 1 sorry-free `@[simp]` lemma · ~3 LOC.

### Iter-1 (~3 LOC)

- **`AnalyticOrbit.shift_expOrbit_zero`** (`@[simp]`):
    `(o.shift).expOrbit 0 = o.seq 1`
  Specialization of `expOrbit_zero` to the shifted orbit. The proof
  is one line: apply `expOrbit_zero` to `o.shift` (whose defining `x`
  is `o.seq 1`).

## What we did NOT prove

Same as s436 — the major outstanding target is the general-`t`
derivative `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t` for
`‖t‖ < o.radius / 2`. Multi-iteration arc, deferred.

## What we proved

- `AnalyticOrbit.shift_expOrbit_zero` (`@[simp]`, ~3 LOC).

## Difficulty calibration

`shift_expOrbit_zero`: rated trivial, actual 3 lines, build clean.

## What worked

- **`@[simp]` lemmas for derived-orbit identities**: marking
  `shift_expOrbit_zero` as `@[simp]` lets future proofs that work
  with `(o.shift).expOrbit 0` in any subterm get the rewrite
  automatically. Small lemmas with simp tags compound into smoother
  larger proofs.

## Proof patterns discovered

- **Simp-tag derived-instance restatements**: when a structural lemma
  (`o.expOrbit_zero`) applies to derived orbits (`o.shift`), creating
  an explicit named simp lemma `shift_expOrbit_zero` makes the
  composition discoverable to `simp`. Pattern: `(o.shift).expOrbit 0`
  doesn't auto-simp via `expOrbit_zero` because of how Lean unfolds
  the structure projection — the explicit named lemma bridges that.

## In plain language
Picture a flipbook whose frames are the terms of a sequence: reading it "at the very start" shows the first picture. The "shifted" flipbook is the same book with the cover torn off so it now opens on the second picture, so reading the shifted book at its very start just hands you the original's second frame. This session proved exactly that one-line fact and pinned it to the workbench as a pre-filled lookup slip (a `@[simp]` tag), so every later calculation that stumbles onto "the shifted book's opening frame" instantly swaps in "the second frame of the original" without re-deriving it.
Analogy confidence: 82/100

## How this connects to the mass gap

Same as s434/s435/s436 — charter Layer 1 in-house Yang-Mills
construction, building toward Nelson's analytic-vector criterion
for essential self-adjointness of the Yang-Mills Hamiltonian.

## Sorry status changes

None. Open count unchanged at 3 (paper-§8 permanent admissions).
Axiom count unchanged at 123. +1 sorry-free `@[simp]` lemma; 0 new axioms.

## Literature

Continues the analytic-vector framework from Reed & Simon Vol. II
Theorem X.39 (Nelson 1959).

## Audit

Build clean. Honesty self-test 5/5 detectors pass.

## Session audit

Smallest session of the s434→s437 arc. The iterations are getting
shorter as the obvious structural lemmas get picked. The next major
work is general-`t` derivative which is multi-iteration (~150-300 LOC).
The cumulative s434→s437 contribution is ~16 sorry-free lemmas/defs
and ~605 LOC, all in `AnalyticVector.lean`.

## What should happen next

General-`t` derivative or an iterated-derivative step. The shifted
orbit + simp lemmas are now in place, so the next big proof can
focus on the bound argument without notational overhead.
