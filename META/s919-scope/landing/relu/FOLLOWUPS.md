# relu landing — follow-ups (s919)

Target: `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean`
Patch: `META/s919-scope/landing/relu/relu.patch` (+256 / -69; `git apply --check` clean from repo root)
Retired: `PhysProof.CybenkoLemma1.relu_discriminatory_axiom`. It is now a `theorem` with the same name,
the same binders and the same statement. `#check @…` output is identical in the pristine and patched
copies, and the binder text is byte-identical apart from `axiom` becoming `theorem` and the added `:= by`.

## 1. Root pins to add in `PhysProof.lean`

Add these after the Nelson block, which ends at PhysProof.lean:776 with
`assert_pure_kernel PhysProof.UnboundedOperator.numberOperator_isEssSelfAdjoint`.
The pins follow the same pattern as that block.

```lean
-- ============================================================
-- The ReLU discriminatory property is proved (session 919)
-- ============================================================
-- `relu_discriminatory_axiom` (Foundations/ComputableAnalysis/CybenkoLemma1.lean)
-- was a principled named axiom from s421 to s918. s919 proved it under the same
-- name and statement. Steep ramp differences converge to half-space indicators
-- (dominated convergence), so the two Jordan parts give every half-space the
-- same mass; `Measure.ext_of_charFunDual` then makes the parts equal, and mutual
-- singularity makes both zero. Its only carrier was itself, so no consumer's
-- closure changes.
assert_axiom_retired "PhysProof.CybenkoLemma1.relu_discriminatory_axiom"
assert_no_sorry PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.jordan_parts_eq_on_halfspace
```

Negated control for `assert_axiom_retired`. Each copy below adds
`import PhysProof.Util.AxiomCarriers` plus the pin line to a full copy of the file:
- `CybenkoLemma1RetiredPinPristine.lean` FAILS, as it should, with
  "an axiom matching 'PhysProof.CybenkoLemma1.relu_discriminatory_axiom' IS declared". Output is in `retiredpin-Pristine.out`.
- `CybenkoLemma1RetiredPinPatched.lean` PASSES. Output is in `retiredpin-Patched.out`.

The in-file `assert_no_sorry` / `assert_pure_kernel` gates were also controlled.
`CybenkoLemma1Mutant.lean` replaces the theorem body with `sorry`, and both gates fire.
Output is in `mutant.out`.

## 2. Ledger entry to remove: `PhysProof/Axioms/MathLibDebt.lean`

The entry is at MathLibDebt.lean:1158-1160 inside `mathlibDebtItems`. Exact text:

```lean
    "relu_discriminatory_axiom",
      -- Foundations/ComputableAnalysis/CybenkoLemma1.lean. ReLU is
      -- discriminatory in Cybenko's sense. ~150 LOC.
```

Suggested replacement. It follows the s906 `REMOVED` comment convention a few lines above, at :1129.

```lean
      -- REMOVED 2026-10-06 (s919): "relu_discriminatory_axiom". The build is
      -- DONE: the axiom is now a theorem of the same name and statement in
      -- Foundations/ComputableAnalysis/CybenkoLemma1.lean, pure kernel. The
      -- route is half-space indicators by dominated convergence, then
      -- Measure.ext_of_charFunDual, then mutual singularity. Priced ~150 LOC
      -- here; the landed proof is about 220 lines with docstrings.
```

This makes `mathlibDebtCount` (= `mathlibDebtItems.length`) go down by 1. Nothing in Lean consumes that
count. `scripts/axiom-stratification.py` re-reads the list through `scripts/_ledger_lists.py`.

There is related stale text in the same file:
- MathLibDebt.lean:235-240, inside the `multivariate_continuous_to_shallow_relu_uat_axiom` entry. It reads
  "`PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean` (NEW, ~150 LOC, charter Layer 4-bridge):
  the ReLU discriminatory property …", which describes it as not yet built. Now it is built and proved.
  If the parallel UAT landing (ShallowReluUAT, which does not use this route) removes that entry, this
  text goes with it. If not, the bullet should say the prerequisite is proved (s919).
- MathLibDebt.lean:746-749 is inside the commented-out `-- | --` Nelson block: "Mirrors the s421
  `relu_discriminatory_axiom` pattern … (named axiom + retirement plan + sanity checks; future-session
  discharge to a theorem)". This is historically accurate, and both are now discharged. No edit is
  needed; one could optionally add "(both discharged: Nelson s918, ReLU s919)".

## 3. Stale prose outside the target file

Lean sources:
- `PhysProof/Analysis/Measure/SignedRiesz.lean:15` (dashboard `relevance:`) says "CybenkoLemma1.lean
  consumes the corollary." That is FALSE both before and after this landing.
  `CybenkoLemma1.lean` does not import SignedRiesz, and no Lean file outside SignedRiesz.lean uses
  `signed_riesz_nonzero_measure`.
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1312-1313` says "combined with the ReLU discriminatory
  property (`CybenkoLemma1` to be built)". It is built and proved now; the name to cite is
  `CybenkoLemma1.relu_discriminatory_axiom`.
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:180-181` says "following the s421
  `relu_discriminatory_axiom` pattern". This is historical and accurate. Optional: add "(itself proved in s919)".
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean:657-661`, in the UAT axiom's module
  docstring: step 3 says "signed Riesz-Markov-Kakutani (Mathlib gap)" and step 4 describes the
  discriminatory property as pending. Both are proved in-house: SignedRiesz s419 and this file s919.
  The same goes for :683-688 and :744-748 ("none of these in Mathlib v4.30 yet"). These lines belong
  to the UAT landing's key; flag them to it rather than editing them here.

Dashboard and papers (dated or published; revising them is a paper or dashboard decision):
- `dashboard/src/html/glossary.js:1514` says "The supporting `NeuralApproximation.lean` and
  `CybenkoLemma1.lean` are still in progress".
- `Papers/theorem-shorts/signed-riesz/index.html:336, 341, 369`. These say "in build, scaffolded in
  session 421, target ~150 LOC", "ReLU discriminatory is in scaffold" and "The ReLU discriminatory
  property is still open … carries the standing axiom", all "at the present commit". The same text is
  in `draft.tex:684-704, 813-816, 862-863`, in `CHAPTER-PLAN.md:33, 125-126`, and in the bundled copy
  `dashboard/src/assets/signed-riesz-paper.js`.
- `Papers/yang-mills/index.html:1200`, `Papers/yang-mills/drafts/07-axioms.tex:279` and
  `Papers/yang-mills/predrafting/03-axiom-use-counts.md:123` (plus the bundle
  `dashboard/src/assets/yang-mills-paper.js`) list `relu_discriminatory_axiom` in the axiom-use-count
  table (0 uses). That is a dated snapshot.
- `heartbeats.md:20837, 20972` and `JOURNAL/session-4xx.md` are historical records. Leave them.

Generated state, to be regenerated by the lifecycle (`make axiom-carriers` etc.), not hand-edited:
`.axiom-closure-census.json`, `.axiom-stratification.json`, `.axiom-dependency-matrix.json`,
`.sorry-db` (module header body/desc at :44862/:44871), `.file-confidence.json` and
`.module-import-graph.json`. The last one changes because the file gains 4 imports:
`Mathlib.MeasureTheory.Integral.DominatedConvergence`,
`Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic`, `Mathlib.Util.AssertNoSorry` and
`PhysProof.Util.AssertPureKernel`. The only importer of CybenkoLemma1 is the root `PhysProof.lean`.

## 4. Measured closure changes

- `#print axioms PhysProof.CybenkoLemma1.relu_discriminatory_axiom`:
  - pristine copy: `[propext, Classical.choice, Quot.sound, PhysProof.CybenkoLemma1.relu_discriminatory_axiom]`
  - patched copy: `[propext, Classical.choice, Quot.sound]`
  - `ConstantInfo` kind in the patched environment: `theorem`
- New public helpers. All eight were measured with `#print axioms` in the patched copy, and each is
  exactly `[propext, Classical.choice, Quot.sound]`: `relu_succ_sub_relu_of_nonneg`,
  `relu_succ_sub_relu_of_add_one_nonpos`, `abs_relu_succ_sub_relu_le_one`, `strongDual_apply_eq_sum`,
  `relu_ramp_diff_eq_reluRamp_sub`, `tendsto_relu_ramp_diff_indicator`,
  `integrable_reluRamp_of_compact_support` and `jordan_parts_eq_on_halfspace`. The existing
  `reluRamp_continuous` and `reluRamp_zero` are unchanged and also pure kernel.
- Consumers: NONE. The census `.axiom-closure-census.json` (generated 2026-10-06T22:20:50Z, scanned
  21782) lists the axiom's carriers as exactly `[PhysProof.CybenkoLemma1.relu_discriminatory_axiom]`.
  No Lean file uses the name outside docstrings. So no headline or capstone closure changes; the
  universal-approximation axiom never depended on it.
- Expected census delta from this landing alone: the module `…ComputableAnalysis.CybenkoLemma1` goes
  from impure 1 to 0 (pure 3 becomes 3 + 8 helpers + the theorem). Library `impure_count` goes from
  734 to 733, and this axiom's `carriers` row disappears. Concurrent s919 landings will move these
  numbers further, so re-measure after merging.
- Node trust: `.axiom-stratification.json`'s node `cybenko_lemma1` (trust_level 6) lists axioms from
  the module IMPORT closure (`compact_simple_classification`, the placeholders, an open sorry). It will
  still list them after this landing, because none of them is in the kernel closure of any
  CybenkoLemma1 declaration. This bears on the open `s918-node-trust-kernel-census` question.

## 5. Verification artifacts (all in this directory)

- `CybenkoLemma1.lean.new` is the exact in-tree replacement content: applying `relu.patch` to the
  real file reproduces it byte for byte (checked in a scratch git repo).
- `CybenkoLemma1Pristine.lean` and `CybenkoLemma1Patched.lean` are full copies. Each adds a scratch
  header after the imports (`autoImplicit false`, `relaxedAutoImplicit false`,
  `linter.mathlibStandardSet true`, `maxSynthPendingDepth 3`; maxHeartbeats is left at the stricter
  default 200000) and a trailer of `#check` / `#print axioms`.
  `diff CybenkoLemma1Patched.lean CybenkoLemma1.lean.new` shows only those lines.
- Compile results: `pristine.out` has 0 errors and 7 warnings. `patched.out` has 0 errors and 7
  warnings. The warnings correspond one to one and are all `linter.style.longLine` on the same header
  lines that already exceeded 100 characters (dashboard `desc` / `relevance` / `ref`, the PLAIN
  paragraph, `breaks:`, and the SVG open and close lines). No new warning was introduced, and no code
  line exceeds 100 characters.
