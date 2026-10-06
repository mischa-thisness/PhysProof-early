# s919 repair: cameron-martin (`[SecondCountableTopology H]`), follow-ups for the orchestrator

Approved repair: add `[SecondCountableTopology H]` to `cameron_martin_withDensity_axiom` and to its
two theorems (`cameron_martin_withDensity`, `cameron_martin`), local to
`PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean`.

## Artifacts (all in META/s919-scope/repair/cameron-martin/)

| file | what | compile |
|---|---|---|
| `cameron-martin.patch` | unified diff, header `a/ b/PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean` | `git apply --check` from repo root: **passes** (rc 0) |
| `GaussianMeasure.pristine.lean` | byte-identical copy of the tree file (`cmp` clean) | rc 0, 0 errors, 14 warnings (`pristine.out`) |
| `work/GaussianMeasure.lean` | patched file exactly as the patch produces it | (the patch target) |
| `GaussianMeasure.patched.lean` | patched file + appended `#print axioms` block + vacuity `example` | rc 0, 0 errors, warnings identical to pristine (diff of warning lists empty) (`patched.out`) |
| `CameronMartinNonseparable.lean` | META evidence record: countermodel over the PRE-s919 statements | rc 0, 0 errors, 6 `unusedSectionVars` warnings in the verbatim-copied construction (`CameronMartinNonseparable.out`) |
| `PreLandingTie.lean` | record + ties to the current tree olean (pre-repair) | rc 0, 0 errors (`PreLandingTie.out`) |
| `PostLandingCheck.lean` | patched file + record body + ties to the repaired decls + 3 `#check_failure` | rc 0, 0 errors (`PostLandingCheck.out`) |
| `BeforeClosures.lean` | `#check`/`#print axioms` against the tree olean | rc 0 (`before.out`) |

All compiles were run as `bash META/s919-scope/axiom-sweep/probe.sh -DautoImplicit=false
-DrelaxedAutoImplicit=false -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3 [-Dweak.linter.mathlibStandardSet=true] <file>`
(the lakefile's `leanOptions`, which `lake env lean` does not apply on its own).

The `#check_failure` control was checked first: it reports `error: unexpected success` on a term that
elaborates. In `PostLandingCheck.lean` all three old ties fail, each with
`failed to synthesize ... SecondCountableTopology H`.

## What the patch changes

1. Signature: `[SecondCountableTopology H]` inserted after `[BorelSpace H]` (the order the file already uses
   for `cameronMartinDensity_measurable`) in the axiom (patched line 848), `cameron_martin_withDensity` (873)
   and `cameron_martin` (907). Nothing else in any signature changes, and no proof body changes.
2. Docstrings:
   - The axiom gets a new **Separability hypothesis (session 919)** paragraph: why the hypothesis is there,
     the countermodel, the kernel-checked consequence, and a pointer to the record.
   - "Bogachev proves it in full generality" now reads "for Radon Gaussian measures". The countermodel
     refutes the "full generality" claim.
   - Each of the two theorems gets a short paragraph on the separability requirement.
3. The file's `/- NARRATIVE` block gets one appended sentence on separable `H`, and the line stays the same
   single line. That line was already over 100 characters in the pristine copy (warning at line 153), so the
   warning set does not change.

## Importers (grep, repo-wide, excluding .lake)

- Library importers of the module: `PhysProof/Analysis/Measure/Cylindrical.lean`,
  `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean` and `PhysProof.lean`.
- None of the three mentions `cameron_martin`, `cameron_martin_withDensity` or the axiom. Across all `.lean`
  files outside the target, those names appear only in:
  - `PhysProof/Axioms/MathLibDebt.lean:1117`, as a string literal in the ledger.
  - META records (see the stale-prose list below).
- So no consumer needs the new instance, and nothing was fixed or needs fixing. The changed declarations carry
  no attributes (`simp`, `instance` and so on), so the importers cannot depend on them implicitly.
- These importers were NOT recompiled against a patched olean. Patch mode forbids tree edits, and
  `lake env lean` reads the tree oleans. A `lake build` after landing is the confirming check.

## Root pins to add to PhysProof.lean

- **Required: none.** The axiom is restated, not retired, so `assert_axiom_retired` does not apply. The patch
  adds no new library declaration, so there is nothing new for `assert_pure_kernel`.
- Optional: `assert_no_sorry PhysProof.cameron_martin`. The in-file guard is commented out at patched
  `GaussianMeasure.lean:933` (pristine :894) with the stale reason "skip: transitive sorry via
  cameron_martin_withDensity". Its measured closure contains no `sorryAx` (see below). That guard region is
  auto-generated from `.sorry-db`, so the patch leaves it alone.

## MathLibDebt.lean ledger edit

`PhysProof/Axioms/MathLibDebt.lean:1117-1119` currently reads:

```
    "cameron_martin_withDensity_axiom",
      -- Charter Layer 3 (measure theory on infinite-dimensional spaces).
      -- Cameron-Martin quasi-invariance for Gaussian measures. ~800 LOC.
```

Replace with:

```
    "cameron_martin_withDensity_axiom",
      -- Charter Layer 3 (measure theory on infinite-dimensional spaces).
      -- Cameron-Martin quasi-invariance for Gaussian measures. ~800 LOC.
      -- RESTATED s919: `[SecondCountableTopology H]` added (axiom and both
      -- theorems). The unrestricted statement implies that no type carries a
      -- diffuse probability measure on all of its subsets (no real-valued-
      -- measurable cardinal; pure-kernel hypothesis form `cm_statement_forbids_rvm`,
      -- META/s919-scope/repair/cameron-martin/CameronMartinNonseparable.lean),
      -- so ZFC does not prove it if measurable cardinals are consistent. The
      -- separable statement is the textbook one; retirement price unchanged
      -- (route: bivariate law of (<k,.>, <xi,.>) from the charFunction field,
      -- tilted char function, `Measure.ext_of_charFun`).
```

(The `<k,.>` form avoids a literal comment-open sequence. The ledger entry is a list of string literals with
`--` comments, so this edit only adds comments.)

## .refuted-axioms.json

**Not applicable, so add no entry.** The axiom is not kernel-refuted, either before or after the repair:

- Before: the old statement is unprovable relative to a measurable cardinal, but no kernel refutation exists.
  It holds in models without a real-valued-measurable cardinal, by the scout's informal argument
  (Marczewski-Sikorski plus the separable theorem), which is not kernel-checked.
- After: the new statement is the textbook separable theorem.

The registry's contract ("False is derivable from the axiom as stated") does not cover "independent", so the
evidence lives in the META record and in the axiom's docstring.

## Measured `#print axioms` closures

Before (tree olean, `before.out`):
- `_private.PhysProof.Analysis.FunctionalIntegral.GaussianMeasure.0.PhysProof.cameron_martin_withDensity_axiom`:
  [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]
- `PhysProof.cameron_martin_withDensity`: [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]
- `PhysProof.cameron_martin`: [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]

After (patched copy, `patched.out`): the same three closures, with the same axiom name. Only the axiom's
type changes, gaining the instance binder:
- axiom: [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]
- `PhysProof.cameron_martin_withDensity`: [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]
- `PhysProof.cameron_martin`: [propext, Classical.choice, Quot.sound, cameron_martin_withDensity_axiom]
- unchanged controls: `cameronMartinDensity_integral_one` and `gaussianMeasure_nonempty` are
  [propext, Classical.choice, Quot.sound]

Signatures before (`#check`, tree olean): `... [MeasurableSpace H] [BorelSpace H] [MeasurableAdd H] ...`.
After: `... [BorelSpace H] [SecondCountableTopology H] [MeasurableAdd H] ...`.

Vacuity check: the patched copy elaborates `cameron_martin_withDensity (trivialGaussianMeasure (0 : EuclideanSpace ℝ (Fin 2))) k`,
so the strengthened hypotheses are satisfiable by a concrete separable space.

META record (`CameronMartinNonseparable.out`; the same closures inside `PostLandingCheck.out`, against the
patched module):
- `S919CM.cm_statement_forbids_diffuse_discrete_measure`: [propext, Classical.choice, Quot.sound]
- `S919CM.cm_statement_forbids_rvm`: [propext, Classical.choice, Quot.sound]
- `S919CM.cm_ac_statement_forbids_diffuse_discrete_measure`: [propext, Classical.choice, Quot.sound]
- `S919CM.cm_ac_statement_forbids_rvm`: [propext, Classical.choice, Quot.sound]
- `S919CM.countermodel_space_not_secondCountable`: [propext, Classical.choice, Quot.sound]. If `κ` carries a
  diffuse probability, `ℓ²(Option κ)` is not second countable. So the new hypothesis excludes exactly the
  countermodel.
- `S919CM.cmStatement_imp_sep`: [propext, Classical.choice, Quot.sound]. This is a one-line specialisation
  (old implies new) with no content.
- Pre-landing only (`PreLandingTie.out`): `S919CM.live_axiom_forbids_rvm` is
  [propext, Classical.choice, Quot.sound, PhysProof.cameron_martin_withDensity_axiom]. It stops elaborating once
  the repair lands, which is intended.

The record ties `CMStatement` and `CMACStatement` to the pre-s919 declarations exactly
(`example : CMStatement := fun μ k => cameron_martin_withDensity_axiom μ k`, and so on, in `PreLandingTie.lean`).
It ties `CMStatementSep` to the repaired axiom and theorem in `PostLandingCheck.lean`.

## Stale prose outside the patched file

- `Papers/modules/PhysProof_Analysis_FunctionalIntegral_GaussianMeasure.html`:
  - `:201`: "For a Gaussian measure $\mu$ on a Hilbert space $H$" should read "on a separable Hilbert space $H$".
    The page should also mention the s919 hypothesis.
  - `:204`: "with the full Hilbert-space generality in Bogachev (Thm 2.6.1)". The countermodel refutes "full
    generality" (Bogachev's setting is Radon Gaussian measures).
  - `:205`: approach (ii) "Uniqueness of measures with equal characteristic functions then closes the gap".
    This holds only on separable `H` (`Measure.ext_of_charFun`), which is now assumed.
  - `.papers-db` may carry the same text. It is a dot-file, so it is left to the orchestrator.
- `docs/YANG-MILLS-CONSTRUCTION.md:222-224`: "Cameron-Martin theorem in the Hilbert-space Gaussian case (we use a
  general statement; ...)". The statement is now restricted to separable Hilbert spaces.
- `dashboard/src/html/glossary.js:634` (optional): "Cameron–Martin shift remain isolated in one named private axiom".
  This is still true; it could add "(separable H, s919)".
- `docs/MATHLIB-BLOCKERS-REPORT.md:268-301, :600`: a historical snapshot. Its `GaussianMeasure.lean:383` line
  reference is long stale. Add a banner only if the snapshot banners are being maintained.
- In the patched file but outside the approved scope, so left unedited:
  - `GaussianMeasure.lean:10`, dashboard front-matter `diffRationale: 2 sorrys (charFunction, cameron_martin)`.
    This was already stale before s919: the file has zero sorry tokens.
  - Patched `:933` (pristine `:894`), the guard comment "skip: transitive sorry via cameron_martin_withDensity".
    It is stale and auto-generated from `.sorry-db`.
- `META/s919-scope/axiom-sweep/analysis-debt/CameronMartinNonseparable.lean:45-51, :323-325`: the scout
  probe's `open private` ties and `live_axiom_forbids_rvm` quote the pre-s919 axiom. They will stop
  elaborating once the patch lands. The probe is a dated record superseded by
  `META/s919-scope/repair/cameron-martin/CameronMartinNonseparable.lean`. Optionally add a one-line header
  note there.
- The same applies to `META/s919-scope/axiom-sweep/analysis-debt/NOTES.md` (cameron section): optionally note
  "repaired s919, see repair/cameron-martin".

## Generated state the orchestrator will see move

- `.signature-registry` / `.signature-drift.json`: three signatures change. This is intended, so record it
  as approved drift.
- Axiom census files: the axiom name and closure sets do not change. Only the type of
  `cameron_martin_withDensity_axiom` changes.

## Optional promotion

The record (429 lines; its construction is about 280 lines) could become a library module, for example
`PhysProof/Analysis/FunctionalIntegral/CameronMartinNonseparable.lean`. It would need two extra Mathlib
imports (`Analysis.InnerProductSpace.l2Space`, `Probability.Distributions.Gaussian.Real`). Its theorems would
then be pinned with `assert_pure_kernel S919CM.cm_statement_forbids_rvm` and
`assert_pure_kernel S919CM.countermodel_space_not_secondCountable`, after renaming the namespace to a
`PhysProof.` one. It was kept in META per the task ("if it is long, put it in META and cite it"). It refers
to no axiom, so it compiles unchanged before and after the repair.
