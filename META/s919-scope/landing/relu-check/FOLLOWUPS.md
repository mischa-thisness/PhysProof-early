# relu landing — independent check and follow-ups (s919)

Target: `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean` (unmodified; `git diff` empty).
Checked patch: `META/s919-scope/landing/relu/relu.patch`.
Check patch: `META/s919-scope/landing/relu-check/relu-check.patch`. It was regenerated here with
`diff -u` from the real path and has a/ b/ headers. Its hunks are byte-identical to the preparer's,
and `git apply --check` from the repo root gives rc=0.
Retired: `PhysProof.CybenkoLemma1.relu_discriminatory_axiom` (axiom -> theorem, same name, same namespace).

## Verdict per check

1. **Name and statement.** `CybenkoLemma1TypeCompare.lean` imports the BUILT original module. The olean
   is dated 2026-10-05, and the source has been unchanged since 2026-08-07. The file re-elaborates the
   patched body under `PhysProof.CybenkoLemma1P` and maps `CybenkoLemma1P.reluRamp` to
   `CybenkoLemma1.reluRamp`. The patched type then gives `Expr.equal` true (binder names and infos
   included), `Expr.eqv` true and `isDefEq` true against the original axiom's type. Both levelParams
   are `[]`. The `reluRamp` type and value are `Expr.equal`. The original constant is `axiomInfo`, and
   the patched one is `thmInfo`. A verbatim copy of the original statement is closed by the patched
   theorem. The binder text is byte-identical.
2. **No sorry, admit or native_decide** in the patched file (grep). The mutant with the body set to
   `sorry` trips both in-file guards: `assert_no_sorry` reports "contains sorry", and
   `assert_pure_kernel` reports `[sorryAx]`.
3. **Diff scope.** Every hunk belongs to the retirement:
   - the prose describing the axiom;
   - 4 imports;
   - `open … Filter Topology`, which does not change the statement (point 1);
   - the 8 new public helpers;
   - the two sanity lemmas, moved above the helpers and byte-identical;
   - the theorem;
   - the guard block.
4. **Docstring claims.** All checked claims are true:
   - "both prerequisites are now proved": `signed_riesz_nonzero_measure` measures pure kernel.
   - "about 220 lines": from the proof-section header to the end of the theorem is 219 lines.
   - The closure claims match the measured closure.
   - The step names (`Measure.ext_of_Ici`, `ext_of_charFunDual`, `charFunDual_eq_charFun_map_one`,
     `MutuallySingular.self_iff`) are the ones used.
   - The Cybenko Lemma 1 summary is accurate: half-space limits, then Fourier uniqueness.

   Minor nit, not blocking: the PLAIN gloss says the readers "pin down the credits and the debits
   separately". The proof only gets *equal* half-space masses, then P = N. The `breaks:` line covers
   this.
5. **Closures** (measured). In the pristine copy, `#print axioms relu_discriminatory_axiom` gives
   `[propext, Classical.choice, Quot.sound, PhysProof.CybenkoLemma1.relu_discriminatory_axiom]`. In the
   patched copy it gives `[propext, Classical.choice, Quot.sound]`. The 8 new helpers,
   `reluRamp_continuous` and `reluRamp_zero` all measure exactly `[propext, Classical.choice,
   Quot.sound]`.
   - Consumers: none. The only Lean mentions outside the file are prose: MathLibDebt.lean:746 and :1158,
     and AnalyticVector.lean:180. `.axiom-closure-census.json` (2026-10-06T22:20:50Z) has carriers equal
     to itself only. The module totals go from `{pure 3, impure 1}` to `{pure 13, impure 0}`, and
     `impure_count` goes from 734 to 733 before the other s919 landings.

Warnings: pristine has 0 errors and 7 warnings, and patched has 0 errors and 7 warnings. All of them
are `longLine` on the same dashboard/PLAIN header lines (14, 15, 16, PLAIN paragraph, breaks, svg open,
svg close), so there are no new warnings. No code line exceeds 100 characters, and there are no
unused-variable warnings. Both copies were compiled with an emulated lakefile header
(autoImplicit/relaxedAutoImplicit false, mathlibStandardSet, maxSynthPendingDepth 3) at the default
maxHeartbeats 200000, which is stricter than the lakefile's 500000.

## 1. Root pins for `PhysProof.lean` (insert after :776, the end of the Nelson block)

```lean
assert_axiom_retired "PhysProof.CybenkoLemma1.relu_discriminatory_axiom"
assert_no_sorry PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1.jordan_parts_eq_on_halfspace
```

Negated control, measured here:
- `CybenkoLemma1RetiredPinPristine.lean` fails with "an axiom matching
  'PhysProof.CybenkoLemma1.relu_discriminatory_axiom' IS declared".
- `CybenkoLemma1RetiredPinPatched.lean` passes (rc=0).

## 2. Ledger entry to remove: `PhysProof/Axioms/MathLibDebt.lean:1158-1160` (in `mathlibDebtItems`)

```lean
    "relu_discriminatory_axiom",
      -- Foundations/ComputableAnalysis/CybenkoLemma1.lean. ReLU is
      -- discriminatory in Cybenko's sense. ~150 LOC.
```

No Lean code checks that a ledger name is an axiom, so landing the patch before the ledger edit
does not break the build. `scripts/axiom-stratification.py`, `scripts/_ledger_lists.py` and
`scripts/detect-refuted-called-debt.py` read this list.

## 3. Stale prose outside the target file

- `PhysProof/Axioms/MathLibDebt.lean:235-240`: the UAT entry describes `CybenkoLemma1.lean` as
  "(NEW, ~150 LOC …)", which means not yet built.
- `PhysProof/Analysis/Measure/SignedRiesz.lean:15`: "CybenkoLemma1.lean consumes the corollary". This is
  false before and after the patch, because no Lean file outside SignedRiesz uses
  `signed_riesz_nonzero_measure`.
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1313`: "(`CybenkoLemma1` to be built)".
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean`: 657 ("signed
  Riesz-Markov-Kakutani (Mathlib gap)"), 683-687 and 746-748 ("none of these in Mathlib v4.30 yet").
  These belong to the UAT landing.
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean:180` is historical and accurate. An
  optional note "(proved s919)" could be added.
- `dashboard/src/html/glossary.js:1514`: "`CybenkoLemma1.lean` are still in progress".
- `Papers/theorem-shorts/signed-riesz/index.html:336, 341, 369` (plus draft.tex and the bundled
  `dashboard/src/assets/signed-riesz-paper.js`) and `Papers/yang-mills/index.html:1200` are dated or
  published. Revising them is the user's decision.
- Generated state to regenerate, not hand-edit: `.axiom-closure-census.json`,
  `.axiom-stratification.json`, `.axiom-dependency-matrix.json`, `.file-confidence.json`, `.sorry-db`
  and `.module-import-graph.json` (+4 imports).

## Artifacts (this directory)

- `CybenkoLemma1.applied.lean` is the patch applied in a scratch git repo. It is byte-identical to
  `../relu/CybenkoLemma1.lean.new`.
- `CybenkoLemma1Patched.lean` and `patched.out`; `CybenkoLemma1Pristine.lean` and `pristine.out`.
- `CybenkoLemma1TypeCompare.lean` and `typecompare.out`.
- `CybenkoLemma1Mutant.lean` and `mutant.out`.
- `CybenkoLemma1RetiredPin{Patched,Pristine}.lean` and `retiredpin-*.out`.
- `SignedRieszClosureCheck.lean` and `signedriesz.out`.
