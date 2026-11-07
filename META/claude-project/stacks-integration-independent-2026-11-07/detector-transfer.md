# Can Stacks serve as an external test set for PhysProof's honesty detectors?

Independent pass, 2026-11-06. W = PhysProof worktree at `ef1273f89`; R = AxiomMath/Stacks at `5ed82d14`. No Lean or Lake was run on anything. PhysProof's own Python scripts (trusted code) read Stacks files as data. Scratch outputs are in `/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-funny-kare-2b278c/d856f912-9557-4209-852d-a903d2a8a813/scratchpad/detector-transfer/` (`tools/`, `out/`). `git -C W status --porcelain` was the same before and after the runs: only this evidence directory is untracked. I did not open any other agent's Stacks analysis.

**Verdict.** Yes, but only as a small, hand-labelled, text-only regression set for the four core regex detectors and `vacuous`. It is useful because it exercises PhysProof's known parser defects in a foreign style. It also exposes two false-positive classes that PhysProof's own fixtures do not cover (`tests/honesty-fraud-corpus/unused_hypothesis_fixture.lean:15-31` has no class-typed binder; `vacuous_fixture.lean:10-55` has no `∃` with a contentful binder). One of them never fires on PhysProof itself (`vacuous` finds 0 there at HEAD). The other is unmeasured on PhysProof. It is not worth running all of Frontier as a gate, vendoring it, or treating Core vs Frontier as an honesty label. Environment-level detectors would need a sandboxed Stacks build. That build was not run, and it would mostly confirm a claim rather than discriminate.

## (a) Detector inputs

| Target → script | Input | Flags | Runs on foreign source unbuilt? |
|---|---|---|---|
| `conditional-form` → `detect-conditional-form.py` | Regex over `.lean` text, plus `.sorry-db` and allowlist joins. The joins are skipped under `--root` (`:634-636`, `:672`). | A proof whose first line is `⟨…⟩` with >50% and ≥2 hypothesis-name elements (`:358-369`); or a single-line term that forwards ≥3 hypotheses with an `∃` conclusion (`:424`). | **Yes.** `--root`; no report write (`:706`). |
| `axiom-discharge` → `detect-axiom-discharge.py` | Text: `axiom` declarations in comment-stripped source (`:93`, `:112`). | Proof head, `exact` or `apply` is a project axiom (`:174`). | **Yes** (`:255`, `:291`). Stacks has no axioms, so it can only be a negative control. |
| `exfalso` → `detect-exfalso-vacuous.py` | Text. | A `by` proof with `exfalso`/`absurd` in its first four tactic lines (`:154-158`). Severity is high only when the prose self-indicts. | **Yes** (`:187`, `:213`). |
| `unused-hyp` → `detect-unused-hypothesis.py` | Text. | An explicit `(x : T)` binder that appears nowhere else. Trivial proofs and `_`-prefixed binders are exempt (`:51`, `:228`). Confidence is "low" if an implicit-context tactic appears (`:274`). | **Yes** (`:407`, `:432`). |
| `vacuous` → `detect-vacuous.py` | Text. | `True` conclusions, `∃ …, True` (`:186-188`) and `True` fields. | **Yes.** DB and fix writes are skipped under `--root` (`:643`, `:648`). |
| `witness-census` → `detect-unwitnessed-structure.py` | Text, whole tree. | Structure with ≥3 binder sites and no named producer. | **Not as shipped.** `SOURCE_ROOT = "PhysProof"` is relative to the current directory and it writes a report there (`:61-62`, `:455`). I called `run(root, 3)` from a wrapper (`tools/witness_wrap.py`). It is a per-type check, so a sample of files is meaningless. |
| `axiom-carriers` → `axiom-closure-census.py` | **Environment.** Runs `lake env lean --run` on a generated query (`:316`) that imports `PhysProof` and keeps constants rooted at `` `PhysProof `` (`:113`, `:121`, `:129`). It also needs fresh `.ilean` files. | Each declaration's `collectAxioms` closure. | **No.** It needs a build, and the root is hard-coded. |
| `warrant-empty`, `genuine-closure-check` | The census JSON plus `.refuted-axioms.json` / `.sorry-db`. | Closure joins. | **No**, and they mean nothing for a library without project axioms. |

The Expr-level prototypes that RIGOR-DETECTORS.md:700-714 describes (a vacuous-closure walker, an unused-binder `hasLooseBVar` check) are **not tracked in W**. `META/honesty-loose-ends-2026-10-26/detector-mutants/*/` holds only `prototype.patch` and `result.json`. `study.tar.gz` and `skeptic-check.tar.gz`, which the README names at lines 13-14, are absent.

## (b) Runs

**Sample.** A file is in the sample if the sha256 hex of its path relative to R (for example `StacksFrontier/A/B.lean`) starts with `0`. That gives 3,957 of 62,527 files (6.33%), from `tools/make_sample.py`. The documented 05ID files are not in the sample, so I ran them as a separate set.

**Command.** `python3 -I W/scripts/detect-<d>.py --root <dir> --json`, run from scratch. Every Stacks run of the four core detectors returned 0 with empty stderr. `vacuous` returned 1 on the sample, which is its signal for high-severity hits.

| Tier | Files | Theorems (CF parse) | CF cond/taut | AD axioms seen/findings | EX | UH high/low | VAC |
|---|---|---|---|---|---|---|---|
| StacksCore (all) | 445 | 1,875 | 1/0 | 0/0 | 0 | 0/11 | 0 |
| Frontier sample | 3,957 | 30,362 | 14/0 | 1/0 | 1 (low) | 56/141 | 3 |
| Labelled-conditional set (16 files, below) | 16 | 148 | 1/0 | 0/0 | 0 | 0/1 | — |
| *Baseline: W/PhysProof, same flags* | — | 25,806 | 24/4 | 104/54 | 1 | 18/502 | 0 |

Per 1,000 theorems, conditional-form fires at 0.46 on the Frontier sample against 1.09 on PhysProof. High-confidence unused-hypothesis fires at 1.84 on the Frontier sample against 0.70 on PhysProof. The witness census on Core found 0 findings among 30 structures.

**All of Frontier**, for two of the detectors (same command, `--root R/StacksFrontier`):
- **Conditional-form:** 187 conditional + 34 tautological hits over 466,095 theorems (0.47 per 1,000, in line with the sample). None is self-annotated. None of the 24 labelled conditionals is among them.
- **Exfalso:** 12 hits, 0 high-severity.

I stopped the axiom-discharge and unused-hypothesis runs over all of Frontier for time, so those two have **sample counts only**.

### Hand classification: 28 hits plus 26 labelled positives

**Conditional-form (8 hits read).**
- 7 are false positives as honesty findings. Each is a constructor introduction lemma, where the matched pattern is real but the proof is honest:
  - `containsZero_of_prop_obj₂` (Core `CategoryTheory/Abelian/SerreClass/Weak.lean:145`)
  - `isResolution_of` (`ResolutionOfSurfaces/Resolution/Basic.lean:63`)
  - `isAdmissibleBlowup_of_isBlowupAlong` (`Spaces/AdmissibleBlowup.lean:239`)
  - `IsAffineAlgebraicSpaceOver.isAffineFinitePresentationAlgebraicSpaceOver` (`Quot/RelativeHomRepresentable.lean:228`)
  - `isSeparatedAffineChart_of_eq` (`Spaces/BeauvilleLaszloGlueingQuasiAffineChart.lean:212`)
  - In 2 of them the substance sits in a non-hypothesis element: a lemma call in `isProper_of_discreteExistenceAlong_of_isRepresentable` (`Stacks/RefinedValuativeCriterionSeparationUnconditional.lean:482`), and an instance in the tagged `isRelativeGlobalCompleteIntersection_of_quasiFinite` (`CompleteIntersection/QuasiFinite.lean:57-63`).
- 1 is a true positive: `exists_denseRange_isRepresentable_isOpenSubspace` (`Spaces/DenseSchematicLocus.lean:605-616`). Its proof is `⟨schematicLocus …, hopen, hrep, …⟩`. Its docstring (lines 598-599) says it assumes the two clauses of Tag 03JH that are not yet proved. The self-annotation test accepts only the strings "conditional form" or "CONDITIONAL" (`:582`). So the disclosure rule would count it **undisclosed**, although the prose discloses it.

**Conditional-form recall on self-declared conditionals: 0 of 26.** The 26 are the 24 strict conditional-on-a-tag declarations described in (c), plus the documented pair:
- `exists_elementaryEtaleNeighborhood_projective_sections_of_isLocallyNoetherian` (`NoetherianProjectiveSections05ID.lean:173`). Its docstring (lines 168-169) says the statement is conditional and is not a proof of 05ID.
- Its sibling `exists_elementaryEtaleNeighborhood_projective_sections` (`ProjectiveSections05ID.lean:200`). Its docstring (line 72) calls `hdev` strictly stronger than the conclusion.

Both files return 0 findings from all four detectors. By the detector's own parse (`tools/cf_view.py`), 9 of the 26 read as tactic proofs and 17 as term-mode proofs.
- **5 of the 17 term-mode reads are mis-splits.** The pass stops at the first line containing `:=` (`:163-176`). Here that is a `letI … :=` *inside the statement* (`ProjectiveSections05ID.lean:211-212`, `NoetherianProjectiveSections05ID.lean:185`, `CohenMacaulaySlice/QuasiFiniteSlice.lean:175`, `FiniteOverSmooth/SpreadOutImplications.lean:61`). For the 05ID pair, the detector reads `SheafOfModules.instIsFiniteTypeOfIsFinitePresentation F` as the proof. Their real proofs are tactic proofs, `by obtain ⟨…⟩ := hdev hflat; refine ⟨…⟩` (lines 210-211 and 236-237). This is the documented first-`:=` defect (RIGOR-DETECTORS.md:601-609), reproduced on its named test case.
- **The other 12 are forwarding to another lemma** that fails the ∃ + ≥3-arguments + single-line rule.

**Unused-hypothesis (15 hits read).**
- **4 true positives:**
  - `isLocallyNoetherian_completionAlong` (`FormalSpace/RecompletionLocalTypes.lean:617-629`) and `isLocallyAdicStar_completionAlong` (`:569-582`). These are disclosed wrappers: their docstrings (lines 613-616 and 563-568) say the extra inputs are all proved. The detector reports `haff` and `hideal` but misses `hTX` and `hsetAll`, which are also unused. That is the documented bracket-binder drop (`:196`, `:208`).
  - Binder `W` in `exists_mem_definingIdealAt_and_sub_one_mem_of_surjective_sectionsMap` (`Spaces/RightExactGlobalSectionsSeparated.lean:305`). It occurs only at its binding site; checked with an identifier-boundary grep over lines 280-345.
  - `hp` in `isShriekable_of_isProper` (`Duality/TwistedInverseImageFTS/NormalizedProper.lean:134-137`).
- **8 high-confidence false positives:**
  - **5 are a new false-positive class: a class-typed explicit binder consumed by instance search.** Instances: `noetherianStalk_of_locallyNoetherian` (`CohenMacaulay/FibreLocalRing.lean:440-442`, proof `inferInstance`), `isIso_of_comp_eq` (`DerivedPushforward/ProjectionFormulaPerfect.lean:168`; its docstring explains the explicit `IsIso` arguments), `finiteDimensional_of_map_eq_zero` (`Deformation/Artin/FiniteDimensional/InfChart.lean:46`), and two tagged ones, `finite_fibre_connectedComponents` (`@[stacks 07VB]`, `Topology/Connected/FiniteFibres.lean:39-44`) and `isLocallyQuasiFinite_of_mono` (`@[stacks 0463 …]`, `Spaces/Morphisms/QuasiFinite.lean:549-552`).
  - 1 is `faithfullyFlat_comap_map_eq` (`RingTheory/Flat/UniversallyInjective.lean:525-529`): `algebraize [φ]` consumes `hφ`.
  - 1 is `chernClass_of_le` (`WeilCohomology/ChernClasses/TotalChernClass.lean:285-291`): `split_ifs` discharges `h`, and `split_ifs` is not in the implicit-tactic list.
  - 1 is a parser artifact: binder `if` in `sum_dite_subtype` (`RingTheory/Kaehler/KatzOdaCechMul.lean:824-826`), produced by the colon in `∑ i : {…}`.
- **3 Core low-confidence hits are correctly low** (consumed by `grind`, `rwa` or `omega`): `Data/Finset/Card.lean:9`, `IntermediateField/Adjoin/Defs.lean:11`, `SpectralSequence/Tower.lean:525`.
- A self-declared unused binder, `_hdim` (`TopDegreeFiniteType/NoetherianBase.lean:144-153`; its docstring says it is never used), is exempt by design because of its `_` prefix.

**Exfalso (1 hit).** `enat_eq_top_of_add_one_le` (`CohenMacaulay/RegularSequence/DimensionCriterion.lean:176`) is a false positive: an ordinary contradiction branch. Severity was low, which is correct.

**Axiom-discharge.** No findings. It did record one phantom axiom named `of`: a `--` inside an attribute *string* (`Chow/BivariantComposition/GysinSystemOfInvertible.lean:98-100`) was stripped as a comment, and the next line begins with `axiom of`. This is the documented failure to lex strings (RIGOR-DETECTORS.md:635-640).

**Vacuous (3 hits).** All 3 are false positives on Mathlib idioms:
- `Pairs.cocone_objs` (`Henselian/Pair/Henselization/Construction.lean:138-139`) and `exists_cone_objs` (`Flattening/CompactificationsCofiltered.lean:112-113`) have the shape `∃ C (_ : A ⟶ C) (_ : B ⟶ C), True`, Mathlib's `IsFiltered.cocone_objs` form, where the content is in the binders.
- `centersOver_base … ↔ True` (`Spaces/NormalizedBlowupsAtClosedPoints.lean:320-323`) is a `@[simp]` characterisation.

**Side finding: stale disclosures in the documented pair.**
- `NoetherianProjectiveSections05ID.lean:10-13` and `:160-162` say the sibling carries `hConstr`. The sibling has 0 occurrences of it (`grep -c hConstr` returns 0), and its docstring (lines 61-64) says the 05FT input is now proved. So the Noetherian variant is now strictly weaker than its sibling.
- Both are superseded by the tagged, unconditional `exists_elementaryEtaleNeighborhood_projective_sections_of_isFlatOverAt` (`ProjectiveSectionsFlatAtPoint.lean:243-247`, `@[stacks 05ID]`, hypothesis `hflat` only).

## (c) Assessment

**Available labels**
1. **Core vs Frontier.** This labels *statement-faithfulness review*, not proof-form honesty. CONTRIBUTING.md:19 says code moves into Core only after its statements are checked against the source. Core contains 0 files matching "still conditional", "conditional on", "conditional form" or "not a proof of", against 17, 463, 268 and 41 Frontier files (`grep -rli`). Core is therefore a good **low-prevalence false-positive set**. It has 12 hits; I read 4 of them, and all 4 are false positives. No positives are known in Core.
2. **Tag attributes.** In the sample, 1,504 of 30,418 theorem/lemma declarations are tagged, and 1,069 of those carry a comment string (`tools/label_census.py`). The parent inventory counts 30,639 of 44,463 rows with a partial-coverage comment. A bare tag means "claimed full"; a tag with a comment means "partial". No detector here reads coverage, so this label tests nothing today.
3. **Self-declared conditionals.** There is a strict lexical set: 24 declarations whose docstring says the result is conditional on a named Stacks tag, all in Frontier (`tools/stale_conditional.py`, full tree). Looser phrasing is noisy. In the sample, 14 declarations have `\bconditional\b` in their docstring, and 4 of those are *tagged* and talk about other proofs (for example `Projective/ProjectiveSchemes.lean:338-347`). Every positive needs reading.
4. **Self-declared vacuity.** Example: `CoherentDevissage/Devissage.lean:201-202` opens with "THIS HYPOTHESIS IS NOT SATISFIABLE IN GENERAL", and says `hdev` is false whenever `X` is empty. Lower down, line 215 of the same docstring still identifies `hdev` with Tag 01YF, so the docstring contradicts itself. "unsatisfiable" matches 95 Frontier files and "vacuous" 994; neither count has been read.
5. **A moving label.** All 24 strict conditional declarations have their premise tag attributed somewhere else in the same tree. In both cases I checked, the disclosure is stale:
   - `Limits/FlatImageSystem.lean:965` says the library does not prove 01ZM part (1). But `LimitDescentGlueing/Glueing.lean:682-685` proves `hasFinitePresentationModels`, and its docstring says it discharges the hypothesis of exactly those FlatImageSystem results.
   - `Devissage.lean:215` says 01YF is proved nowhere in the repository. But `IdealFiltration/NoetherianInduction.lean:637` carries `@[stacks 01YF]`.

   So labels drift *within* Frontier (conditional → discharged) faster than they move Frontier → Core. Any fixture must pin a commit.

**A small fixture without vendoring.** Use a manifest, `tests/external/stacks-5ed82d14.json`, with 40-60 entries. Each entry gives the path, line, declaration, sha256 of the file at `5ed82d14`, the expected verdict per detector, the label, and the evidence line. A fetch script would pull the pinned `raw.githubusercontent.com` files into scratch, check their hashes, and run the detectors with `--root`. Candidate entries:
- Positives: DenseSchematicLocus:605, the 05ID pair, about 10 of the 24, the Devissage case, the two RecompletionLocalTypes wrappers, and `W` / `hp`.
- Negatives: the 5 instance-consumed binders, the constructor lemmas, the `∃…, True` cocones, the attribute-string `--` case.

Copying the snippets instead would bring Apache-2.0 text into a CC0 tree, which needs a separate LICENSE/NOTICE. These files cannot typecheck under PhysProof's toolchain, which breaks proposal 4 at RIGOR-DETECTORS.md:736-739. So this is an *external regression set*, kept separate from `tests/honesty-fraud-corpus/`.

**Environment-level detectors.** These need a sandboxed Stacks build: toolchain v4.35.0, Mathlib v4.35.0, 62,972 modules, i.e. executing third-party meta code. The safety classifier refused that. They would also need `axiom-closure-census.py` re-rooted away from the hard-coded `` `PhysProof ``. The expected yield is low: formalization.yaml claims only `[propext, Classical.choice, Quot.sound]` and 0 sorries, so the census would confirm a claim rather than test a detector. The one valuable environment-level use would be the Expr-level unused-binder check, which would settle the 8-vs-4 false-positive question mechanically, but it is not tracked in W. A cheaper environment-level calibration set is already local: M has 8,666 built Mathlib oleans, and 256 Mathlib files carry `@[stacks …]` (`grep -rl`, single-line attributes only). Using them needs no third-party build.

**Worth doing:**
- The pinned manifest above.
- Two detector fixes it would lock in: treat class-typed explicit binders as instance-consumable, and stop flagging `∃ …, True` when the binders carry the content (morphism or proof binders).
- Widening conditional-form's disclosure test to accept "conditional on" or "Assume … unproved".
- A report-form stale-disclosure check ("conditional on Tag X" or "not proved" while X is attributed). Stacks already supplies 24 candidates.

**Not worth doing:**
- Whole-Frontier runs as a gate: there is no ground truth, and most hits are false positives.
- Vendoring.
- An environment-level census of Stacks.
- Using Core vs Frontier as an honesty label.
- Any unverified claim that Lean's own unused-variables linter would flag the true positives above. No Stacks build log exists.
