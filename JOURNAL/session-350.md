# Session 350 — 2026-04-29 (loop iter 3)

## Goal

Iter 3 of the autonomous loop. Iter 2 (s349) closed 9 numeric-drift
findings but its post-mortem flagged a "regression to investigate":
0 → 1 L5 placeholder. The s348 close had no L5; s349 freshness sweep
showed 1. Plan: identify the L5 entry, classify correctly. If
properly L5, document why; if mis-classified, fix.

**Outcome:** the L5 entry was `pathVelocity_coords_property`, added
in s346 iter 18 (today). Inspection of its docstring + git history +
the stratification rule revealed it has a NAMED Mathlib referent
(`Mathlib.Geometry.Manifold.MFDeriv` + `SmoothManifoldWithCorners`),
making it pure Mathlib-debt — not a vacuous placeholder. The hard-coded
rule at `scripts/axiom-stratification.py:316` was the wrong tool — it
denied L2 promotion to *any* `pathVelocity*`-named axiom, regardless
of whether it had a real referent. **Promoted to L2** by listing
`pathVelocity_coords_property` in `mathlibDebtItems` and replacing
the hard-coded rule with a comment. L5 count 1 → 0; L2 count 28 → 29.

Also lifted a structural helper for cleaner future Yarotsky `_kN`
partials: `reluMLP_apply_1d_1d`. Three commits in iter 3.

## What we advanced

* **`PhysProof/Axioms/MathLibDebt.lean` `mathlibDebtItems`** — added
  `"pathVelocity_coords_property"` with a 9-line comment citing the
  Mathlib referent (MFDeriv + SmoothManifoldWithCorners) + Kobayashi
  & Nomizu Vol I as the canonical reference. The classification rule
  at `axiom-stratification.py:240` (`name in MATHLIB_DEBT_NAMES →
  return 2`) now fires before the placeholder rules can return L5.

* **`scripts/axiom-stratification.py:316`** — replaced the hard-coded
  `if 'pathVelocity' in name: return 5` rule with a comment explaining
  why the rule moved (the rule was overly broad — denied L2 by name
  pattern instead of by referent presence). Future `pathVelocity*`-
  named placeholders not listed in `mathlibDebtItems` still fall
  through to the generic placeholder rules below — defensive default
  preserved.

* **`CLAUDE.md` L447** — refreshed the stratification breakdown to the
  new state (28 → 29 at L2, 1 → 0 at L5) + added the s348 retirement
  to the historical narrative.

* **`PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`** —
  added the `reluMLP_apply_1d_1d` lemma between `_k1` and `_k2`. It
  states the unfolding of a 1D-input/1D-output reluMLP application
  to its closed-form `(∑ i, W₂[0,i] · relu(W₁[i,0] · x + b₁[i])) +
  b₂[0]`. This is the pattern that's been inlined in `_k1`, `_k2`,
  and `_k3` (each requiring a manual chain of `Finset.sum_insert` +
  index pattern matches — about 30 LOC per partial). Future `_kN` and
  the eventual general PL-to-2-layer encoding will use this helper to
  skip the manual unfolding.

## What we noticed

* **The audit moved the rule.** The L5 audit ratchet from s340-s342
  was meant to keep the placeholder count at 0, but a single new
  axiom in s346 slipped past it because the s346 author wrote the
  axiom without listing it in `mathlibDebtItems` and the
  stratification rule for `pathVelocity*` names was hard-coded L5.
  This is a load-bearing audit failure mode: a hard-coded "deny by
  name pattern" rule that wasn't updated when a name with a real
  referent appeared. The fix isn't to relax the rule — it's to use
  `mathlibDebtItems` as the actual data source and let pattern rules
  be defensive defaults.

* **`reluMLP_apply_1d_1d` is a tiny lift but it compounds.** Each
  `_kN` proof from s346 onward has spent ~30 lines on the inline
  Finset-sum unfolding. Lifting the unfolding to a single named lemma
  removes that boilerplate from every future use. It also exposes
  the structural fact that `reluMLP` is, at root, a sum-of-relus —
  which is the exact form needed for the general PL-to-2-layer
  encoding.

* **The autonomous loop's iteration shape is settling.** Iter 1 was
  proof work (concrete +1 partial). Iter 2 was housekeeping (doc
  freshness). Iter 3 was audit hygiene (one classification rule
  moved, one helper lifted). Each iteration is mostly atomic and
  takes 10-20 minutes. The total budget across 3 iterations: 1
  partial proved + 1 helper lifted + 1 axiom promoted L5→L2 +
  9 doc-drift findings closed + 1 build-fix in StonesTheorem. This
  is roughly the cadence the autonomous loop is calibrated to
  produce.

## In plain language
Imagine a mailroom that auto-sorts parcels into bins by scanning the label. One overly broad rule dumped every parcel whose label started with a certain word straight into the "no return address, probably junk" bin — but this particular parcel actually carried a real return address (a citation to a known reference book). The session moved that parcel into the proper "legitimate order, awaiting supplier" bin and rewrote the sorting rule to read the actual address list instead of guessing from the label prefix. As a bonus, it took a fiddly paragraph of assembly instructions that three earlier kits had each copied out by hand and printed it once on a reusable instruction card, so future kits just point to the card.
Analogy confidence: 85/100

## What should happen next

1. **Continue the relu_squaring path with the helper.** Either
   `_k4` (now ~30 LOC shorter thanks to `reluMLP_apply_1d_1d`)
   or — preferably — the general PL-to-2-layer encoding lemma.
   The encoding lemma would close the headline `relu_squaring_of_yarotsky`
   in one stroke.

2. **Retro-apply `reluMLP_apply_1d_1d` to `_k1`/`_k2`/`_k3`.** Each
   currently has ~30 LOC of inline unfolding that the helper
   replaces in 1-2 lines. Optional cleanup; not urgent.

3. **Audit other hard-coded classification rules.** The
   `pathVelocity*` rule isn't unique — `axiom-stratification.py`
   has similar hard-coded rules for `horizontalLift_ode_*`,
   `hermiteFunction*`, `weighted_stepFun*`, etc. Most are correct
   today but could become stale the same way pathVelocity did.
   A 30-minute audit could surface any others sliding into the
   wrong bucket.

4. **Surface proposal-queue hygiene** to Mischa. 7 open proposals,
   at least one (`prop-2026-04-25-003`) is materially closed. The
   queue script doesn't have a clean `implemented` resolution;
   either extend the script or surface the gap explicitly.

## Reference

* `scripts/axiom-stratification.py:240` — the `MATHLIB_DEBT_NAMES`
  rule that now classifies `pathVelocity_coords_property` as L2.
* `scripts/axiom-stratification.py:316` — the comment replacing the
  old hard-coded L5 rule.
* `PhysProof/Axioms/MathLibDebt.lean` `mathlibDebtItems` — the data
  source listing all axioms with named Mathlib referents.
* `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`
  `reluMLP_apply_1d_1d` (new) — the structural helper that flattens
  the 1D MLP application to its closed-form sum.
* `PhysProof/Geometry/FiberBundle/Connection.lean:636` — the
  `pathVelocity_coords_property` axiom + its docstring naming the
  Mathlib referent.
