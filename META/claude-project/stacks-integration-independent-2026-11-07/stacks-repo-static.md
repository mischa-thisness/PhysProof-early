# Static audit of AxiomMath/Stacks @ 5ed82d14 (text only; nothing executed)

Source: R = PhysProof-scratch/claude-stacks-independent-2026-11-07/Stacks, HEAD 5ed82d14634e8d9576bb844c7bd4e3da66d450e7. No Lean, Lake or Stacks script was run. Every count below comes from a comment- and string-aware Python scanner (`lexmask.py` + `scan.py`, run with `python3 -I`, in the session scratchpad `.../scratchpad/static/`; outputs in `out/*.jsonl`). The scanner blanks `--` and nested `/- -/` comments (docstrings included). It blanks string and char literal contents too, but keeps them for the tag-comment parse. Unit check: a doc comment holding `@[stacks 0001] sorry` and a string holding `-- sorry` both came out masked. The scratchpad is RAM tmpfs, so copy the scripts out if they are needed later.

**Process incident (mine).** I ran `git log -- Mathlib/Tactic/CrossRefAttribute.lean` inside M by mistake. M is a treeless partial clone, so the command fetched objects into it. The likely result is `M/.git/objects/pack/pack-f8b147fc…{pack,idx,rev,promisor}` (368,270 B, 21:42:40) and an orphan `tmp_pack_qrxpHH` (90,111 B, 21:44:28), left behind when I stopped the command. I deleted nothing, because the rules forbid writes. The tmp pack is fetch debris that `git gc` would remove. I did not open any of the forbidden paths.

## (a) Structure

| tier | files | lines | bytes |
|---|---|---|---|
| StacksCore | 445 | 37,374 | 1,824,425 |
| StacksFrontier | 62,527 | 18,018,676 | 1,002,780,264 |

- **Size spread.** Frontier: median file 222 lines, p90 573, p99 1,148, 50 files over 2,000 lines. The largest is `AlgebraicGeometry/Spaces/Limits/FinitePresentationDescent.lean` (9,255 lines); the next are 4,948 / 4,803 / 4,324.
- **Every file is a module.** All 62,972 files have `module` as their first non-comment line.
- **Organization follows Mathlib's directories, not Stacks chapters.**
  - Core: CategoryTheory 117 files / 13,241 lines, Algebra 97 / 12,405, RingTheory 73 / 5,107, Topology 67, FieldTheory 36, LinearAlgebra 26; the rest is small.
  - Frontier: AlgebraicGeometry 43,974 files / 12.23M lines (68% of lines), RingTheory 4,189 / 1.48M, CategoryTheory 5,339 / 1.40M, Algebra 3,218 / 0.99M, Deformation 1,601 / 0.60M, Topology 2,082 / 0.59M, Homology 1,034 / 0.37M, Cotangent 426 / 0.14M.
  - Inside AlgebraicGeometry: Spaces 9,759 files / 2.82M lines, EtaleCohomology 4,228 / 1.07M, Stacks 2,699 / 0.77M, Chow 2,048 / 0.64M, Quot 1,636 / 0.43M.
- **Declarations** (masked text, line-start keyword):
  - Core: theorem 731, lemma 1,151, def 416, instance 262, abbrev 94, structure 16, class 15.
  - Frontier: theorem 446,857, lemma 75,307, def 147,398, abbrev 38,019, instance 33,055, structure 3,962, class 132, inductive 106, example 274, opaque 1, **axiom 0**.
- **Special directories:**
  - `StacksFrontier/MathlibRegistrations` (49 files, 2,878 lines): files `Ch04…Ch96` plus `StacksXXXX`. It contains only 702 `add_to_stacks`, 5 `add_to_ega`, 8 `add_to_sga` and 11 `example`s. Some files exist only to re-export a module; for example, `Stacks02Y5.lean` records that an earlier routing onto `CategoricalPullback` "was incorrect".
  - `StacksFrontier/EgaSgaIndex` (35 files, 20,664 lines; EGA0–IV, SGA1–7, SGA4½): 6,841 `add_to_ega` and 8,340 `add_to_sga` on declarations "not tagged where they are declared", for example `add_to_ega "IV 4.3.1" "special case" IsPurelyInseparable` (EGAIV/DimensionDepthLimits.lean:166). It declares nothing.
  - `StacksFrontier/Exercises` (14 files, 1,174 lines; 5 of them under `NonExercises/`): 9 `@[stacks]`, 31 `add_to_stacks`, 16 theorems. formalization.yaml declares exercises out of scope.
  - `StacksFrontier/Examples` (174 files, 68,720 lines): 2,077 theorems, 1,030 defs, 160 `@[stacks]`. These are counterexample-style files (for example `FormallyEtaleNotFlat`, `NonFpqcDescent`).
  - `StacksCore/Counterexamples` (2 files, 97 lines: LocalHom 0H70, TensorProduct): 2 `@[stacks]`, 3 theorems.

## (b) Tag inventory, with comments and docstrings excluded

**Rows.**
- Core: `@[stacks]` 462, `@[stacks_fixed]` 1, `add_to_stacks` 693.
- Frontier: `@[stacks]` 38,210, `attribute [stacks …]` 11, `@[stacks_fixed]` 81 (+4 as `attribute [...]`), `add_to_stacks` 2,910.
- Total Stacks rows: **42,372**, against the parent's 44,463. The difference is prose mentions inside docstrings and comments, plus `add_to_stacks` lines whose identifier is on the next line or whose comment uses a `\`-newline string gap; I had to fix my own regex for that case.
- Only 2 attribute entries failed to parse, and no tag was malformed.
- EGA/SGA rows: Core 7 / 12 attributes and 3 / 12 commands; Frontier 9,428 / 10,939 attributes and 7,566 / 9,116 commands.

**Distinct Stacks tags:**
- **16,443** in total: 15,380 carried by attributes and 1,719 by `add_to_stacks`.
- Core 507, Frontier 15,960, shared by both tiers 24.
- **Tags carried only by `add_to_stacks`** (no attribute anywhere in R): **1,063** (Core 295, Frontier 782). For **626** of them, every target name resolves to a Mathlib declaration and to none in R, using a static name index (M 243,873 names, R 737,672). The other 437 are mixed or unresolved: auto-generated instance and projection names, or targets that are Stacks declarations. Frontier often registers its own declarations with `add_to_stacks` (1,049 of 2,910 rows).
- `add_to_stacks` targets: Core 499 Mathlib, 3 Stacks, 191 unresolved; Frontier 1,375 Mathlib, 1,049 Stacks, 486 unresolved.

**Rows with a partial-coverage comment:**
- Attributes: Core 347 / 463, Frontier 28,868 / 38,306 (75%).
- `add_to_stacks`: Core 464 / 693, Frontier 2,608 / 2,910.
- Most frequent comments: "part (2)" 388, "part (1)" 380, "(2)" 303, "(1)" 283.
- Frontier comments that mention a restricted base (Noetherian, affine, field, finite type): 2,157 matches.

**What is tagged.** Frontier tag rows sit on: theorem 27,651, def 6,875, abbrev 1,376, instance 948, lemma 767, structure 528, class 81. About 9,800 rows tag definitional content, not theorems.

**Mathlib overlap.** M itself carries 401 distinct `@[stacks]` tags in code. 175 of them also occur in R; **226 occur nowhere in R**. Those 226 would add to coverage if PhysProof imported both. I did not check whether they are present at Stacks' pinned Mathlib v4.35.0 (UNVERIFIED).

**Coverage against the Stacks Project: UNVERIFIED.** WebFetch shows that `tags/tags` at a5811b23 is 967,818 characters of `tag,label` lines, but returned only the first 100,000. I did not download the file, because downloads need the user's approval. To compute coverage: fetch the file, drop `#` lines, exclude section and exercise labels, and intersect with `out/tagsets.json` (U = 16,443).

## (c) Trust scan (comments and strings masked)

**Zero code hits** in either tier for: `sorry`, `admit`, `sorryAx`, `native_decide`, `decide +native`, `bv_decide`, `axiom`, `implemented_by`, `extern`, `unsafe*`, `csimp`, `set_option debug.*` / `debug.*`, `skipKernelTC`, `ofReduceBool` / `reduceBool` / `ofReduceNat` / `trustCompiler`, `addDeclWithoutChecking` / `addDeclCore` / `unsafeCast` / `Kernel.Environment`, `#exit`, `#eval`.

For contrast, a raw grep counts 13 `sorry` lines, 2,738 `axiom` lines and 976 `admit` lines; all are prose. The parent's one "axiom" row is a line inside a multi-line attribute string (GysinSystemOfInvertible.lean:100).

Real hits:

| item | count | where | effect |
|---|---|---|---|
| `decide +kernel` | 3 | SemistableReduction/…/ChainEndpoint.lean:126; FiberedCategory/SplittingCounterexample.lean:215, :278 | kernel reduction; no extra axiom |
| `set_option maxHeartbeats 0 in` | 12 | 10 in `Spaces/RelativeProjInvertibleSpaceClauseOne*`, Quot/Helpers/…:82, RingTheory/Branches/MinimalPrimes.lean:482 | elaborator budget only; reproducibility and run-time risk |
| `opaque` | 1 | RingTheory/GradedAlgebra/Proj/StandardOpenBaseChange.lean:1014 | `noncomputable opaque` with a kernel-checked value whose type is a property-carrying structure; sound |
| `allowUnsafeReducibility` | 4 | Core DegreewiseSplit.lean:116, :191; ShiftSequence.lean:145; Frontier MilnorPatching/Algebras.lean:111 | local reducibility changes; elaborator only |
| `run_tac` / `run_meta` | 2 | Crystalline/ExplicitDividedPower/Formula.lean:532 calls `Mathlib.Tactic.Module.matchScalars`; Descent/Scheme/PulledBackDatum.lean:1098 empties `Lean.Meta.auxLemmasExt` "to generate their own auxiliary pullback proofs" | environment-cache surgery: brittle, not a kernel bypass |
| `backward.isDefEq.respectTransparency false` | 1,600 (+98 `.types`) | Frontier | elaborator option; M uses it in 1,448 files |

**Meta code outside the Tactic directories (Frontier):**
- 1,138 `local notation`, 15 local `notation3`, 38 local and 2 scoped macros.
- Global definitions: tactic `elab`s `kernel_rfl` / `kernel_hrfl` (DeRham/SmoothGradedPieceStepSquareAbove.lean:35, :47), `heq_congr_deep` (Spaces/ChartQuadrupleComparison.lean:750, which also has `public meta import Lean`:9), term `elab` `binder_type_of%` (Spaces/RelativeProjInvertibleSpaceSiteSlotsF1.lean:40), tactic macros `opens_eq` / `opens_le` (Cube/KunnethOneCocycle.lean:679, :686) and `simp_fixesSections`, `syntax "fixes_sections_atom"`, and a **global `infixr:65 " ⋆ "`** (Triangulated/OperationsOnFullSubcategories.lean:760). Mathlib's `scoped[Convolution]` ` ⋆ ` and 22 PhysProof files use `⋆` (ambiguity risk UNVERIFIED).
- 48 files contain `public meta import StacksFrontier.Tactic.*`.

**The five Tactic files** (288 lines in Core, 633 in Frontier; I read all of them):
- `StacksCore/Tactic/StacksAttribute.lean`: `@[stacks_fixed TAG "c"]` re-implements Mathlib's attribute with `applicationTime := .afterTypeChecking`, so that it works on `structure`s. `add_to_stacks TAG "c" decl` resolves the constant, warns on a duplicate and calls Mathlib's `addTagEntry`. `#stacks_tags?` lists the tags added in the current file. It only edits docstrings and writes to Mathlib's `tagExt`. The API it uses exists in M: `tagExt` at CrossRefAttribute.lean:133, `addTagEntry` :140, `stacksTagParser` :188, `getStacksTag` :383.
- `EgaSgaAttribute.lean`: its own `refExt` extension; `@[ega "IV 5.8.6" "(ii)"]` and `@[sga …]` with format validation and a comment limit of 24 characters or fewer; `add_to_ega` / `add_to_sga`; `#ega_sga_tags?`. Metadata only.
- `KernelApply.lean`: `kernel_apply f h…`, `kernel_have h := f h…` and `kernel_congr` read implicit arguments by structural matching (`matchAssign`) and close equality or HEq goals with congruence proofs (`mkHCongrWithArity`, `eq_of_heq`, `proof_irrel_heq`, plus the file's own theorem `Stacks.KernelApply.eq_of_heq_of_eq_of_heq`, proved at :40-42). They **assign proof terms without elaborator defeq checks**; the docstring at :31-33 says the kernel checks them when the declaration is added.
- `HEqCongr.lean`: `heq_congr`, `heq_congr_full` (with caches) and `heq_split_map_comp`, built the same way.
- `DefinitionArguments.lean`: term elaborators `unfold_arg%`, `arg_of%` and `pull_app%` / `pull_app_until%`. They `unfoldDefinition?` a definition and reuse the arguments in its body, so the kernel compares `_proof_i` auxiliary lemmas by name. This depends on definition bodies being exposed.

**Verdict on (c):** none of this can weaken kernel checking or the axiom report. No axiom, `implemented_by`, `extern`, `unsafe`, kernel-skip option or raw `addDecl` appears. Every produced term still passes the kernel's `addDecl`, and `#print axioms` traces the final terms. The real costs are fragility and kernel load: definitional work is moved into the kernel, errors surface late, and some terms depend on unfolding definition bodies.

Usage in code: `heq_congr` 250 times in 44 files, `heq_congr_full` 19 in 6, `kernel_have` 4 in 1, `kernel_congr` 2 in 1, `unfold_arg%` / `arg_of%` 9 each in 1, `pull_app%` 5 in 1, `kernel_apply` **0**.

All the Lean APIs used (`addDocStringCore`, `realizeGlobalConstWithInfos`, `mkHCongrWithArity`, `unfoldDefinition?`, `auxLemmasExt`, `getFunInfoNArgs`, `mkExpectedTypeHint`) exist in the v4.36.0-rc2 toolchain sources. I checked names only, not signatures.

**Token hygiene.** Leading atoms of `tactic` and `attr` syntax are made non-reserved (Lean/Elab/Syntax.lean:269-272; `attr` is `.symbol` per Lean/Parser/Attr.lean:20). PhysProof's own `theorem kernel_apply` (PhysProof/Analysis/Measure/GaussianTimeLocalization.lean:28, used at :35) should therefore not clash; this is UNVERIFIED without a build. Command and term atoms do become reserved words in importing files: `add_to_stacks`, `add_to_ega`, `add_to_sga`, `unfold_arg%`, `arg_of%`, `pull_app%`, `binder_type_of%`. PhysProof uses none of them (grep: 0 files).

## (d) Conditional, deferred and restricted statements

Self-descriptions in Frontier comments, by keyword. These are prose counts, so they are noisy.

| keyword | files | of which carry ≥1 `@[stacks]` |
|---|---|---|
| "conditional" | 800 (1,324 hits) | 311 |
| "defer*" | 88 | 40 |
| "special case" | 821 | 369 |
| "weak(er/en…)" | 2,419 | 1,065 |
| "<X> case" (Noetherian / affine / field …) | 1,909 | 774 |
| "extra / additional hypothesis" | 461 | 199 |
| any of these qualifiers | 5,707 (9.1%) | — |

- **Explicit "this declaration is not tagged" statements:** 2,177 files, from a grep for "no `@[stacks…]` attribute", "carries no `@[stacks`", "no declaration in this file carries", "deliberately untagged". All 6 of a hashed sample were true positives, and 182 of these files still tag other declarations.
- 416 declaration names contain `unconditional`, the suffix for the general versions.
- **Tagging is not uniform.** 346 tagged rows (250 distinct tags, 261 files) have a comment saying the result is conditional, "granted … hypotheses", "taken as an explicit input" or "not proved". So the 16,443-tag inventory includes conditional results.

Examples:
1. `AlgebraicGeometry/Etale/ElementaryNeighborhood/NoetherianProjectiveSections05ID.lean:33-46`: still conditional on `hdev` and restricted to a locally Noetherian base, which is "a hypothesis the tag does not have". The file is **deliberately untagged**.
2. `AlgebraicGeometry/Duality/CechLocalCohomology.lean:83`: `extendedCechIsoLocalCohomology` for a Noetherian `A`, with the comment "NO `@[stacks 0956]` ATTRIBUTE HERE, DELIBERATELY".
3. `AlgebraicGeometry/DerivedAffineMorphism/AffineProjectionFormulaDerived.lean:518`: "carries NO `@[stacks 08I9]` … the affine case over a spectrum". The general version is `…isIso_pullbackPushforwardTensorMap_unconditional`.
4. **Tagged while conditional:** `AlgebraicGeometry/Flatness/WeaklyAssociatedTensorPullbackGlobal.lean:135` has `@[stacks 05IJ "…conditional on the formula of Tag 05II, carried here by the hypothesis `WeaklyAssociatedPrimesTensorFormula`, which this library does not prove"]`.
5. **Tagged while conditional:** `AlgebraicGeometry/Spaces/Perfect/ProperSupportCoherentPushforward.lean:188` has `@[stacks 08GC "granted three named hypotheses…"]`. One of them, `h08AR`, is Stacks 08AR itself, "which has no presence in this library".
6. **Restated statement:** `AlgebraicGeometry/BundleRoute/Basic.lean:8-30` says Tag 01W8's predicate "as spelled in the statement" is `sorry`-contaminated through Tag 01OB's `Proj`. It replaces that predicate with `Stacks.Tag087SBundle.IsProjective`. ChartBasis/Basic.lean:23 likewise calls Tag 01NR's twists "a `sorry` **definition**". Both refer to an external statement corpus that is not in this repository, since the code here has 0 `sorry`.

## (e) Parallel definitions

**Sample.** Frontier files whose `sha256("StacksFrontier/…")` starts with `00`: 241 files, 74,141 lines. They hold **836 new def / abbrev / structure** declarations (683 / 137 / 16; no class or inductive) in 157 files, next to 1,875 theorems.

**Hand-judged subsample: 61 items** (all 16 structures plus 45 defs whose `sha256(fullname)[0]=='0'`), each checked by name and concept search in M:
- **Clear re-definitions: 4 / 61 (6.6%)**
  - `Stacks.GradedModule.intEquivResidue : Fin d × ℤ ≃ ℤ` (ProjCoherentII/ShiftComposition.lean:174) is `Int.divModEquiv` up to symm and swap (M Logic/Equiv/Fin/Basic.lean:372).
  - `BrauerScheme.coverInter` (EtaleCohomology/BrauerGroupScheme/AlgebraSheaf.lean:641) says in its own docstring that `ZeroHypercover.inter` "is the same construction" (M CategoryTheory/Sites/Hypercover/Zero.lean:184).
  - `TensorStalkRingedSpace.ringGerm` := `(X.presheaf.germ U x h).hom` (TensorStalkRingedSpace.lean:135).
  - `RingFilteredColimits.img` := `(d.ι.app k).hom.range` (ModuleLimits/Algebra.lean:79).
- **Borderline: 1.** `AlgebraicGeometry.baseRingMap` (DegreeTwoComplete.lean:104); M has `Algebra R Γ(X, ⊤)` only for affine `X` (Group/Affine.lean:310).
- **New Stacks notions with no counterpart found in M: about 11** (for example `BoundedCohomologicalDimension`, `BrauerScheme.IsSimilar`, `Drinfeld.Lattice.IsHeckeSublattice`, `SchemeMorphismFamily` for 0E3T, `IsCoordinateDual`).
- **Proof-internal maps, isos and situation bundles: about 45.**
- One false positive was found and removed: a line inside a multi-line string that starts with "structure on …".

**Systemic parallel infrastructure.** Frontier models Stacks' set-theoretic sites with its own types: `BigEtaleSite` (Topologies/Etale.lean:80, `@[stacks 021A]`, a cardinal cutoff), `BigFppfSite` / `BigFppfOver` (Topologies/Fppf.lean:110, :232) and `Space.SmallEtale`. 17,222 Frontier files mention these, against 1,983 that mention Mathlib's `Scheme.Etale` / `smallEtaleTopology` (M Sites/Etale.lean:50). This reflects Stacks' own set-theoretic setup, but results stated on these sites do not transfer to Mathlib's étale or fpqc sites without bridges. I found no `RingedTopos` in M.

## (f) Module system

- **PhysProof:** 0 of 1,201 `W/PhysProof/**/*.lean` files start with `module`; 1,200 start with `import` and one with `namespace`.
- **Mathlib (M):** 8,666 of 8,667 files are modules. The exception is a stray, untracked-looking `Mathlib/FredenhagenNet.lean` dated 2026-11-06 20:05.
- **R:** 100% modules; `@[expose] public section` in 391 / 445 Core and 61,560 / 62,527 Frontier files; 523 Core and 20,069 Frontier plain (private) `import` lines.

**Implications:**
1. PhysProof's non-module files already import module files (Mathlib, 684 PhysProof files with `import Mathlib…`), so `import StacksCore.X` works the same way. Stacks tactics and attributes come along as meta code.
2. The reverse does not work. Under the Lean module rules a `module` file cannot import non-module files (UNVERIFIED from source), so a PhysProof file cannot feed into a Stacks module unless PhysProof moves to modules.
3. Visibility follows `public` / `@[expose]`. `private` Stacks declarations are not usable. Private `import`s, such as Core's `import StacksCore.Tactic.StacksAttribute`, are not re-exported, so a PhysProof file needs its own import to use `add_to_stacks`. The exact non-module-importer semantics are UNVERIFIED.
4. Compatibility is unproven. StacksCore was written against Mathlib v4.35.0, and M is 357 commits ahead. Static API spot-checks pass, but no build exists.

---

## Correction note (2026-11-07, added by the parent after the adversarial review)

- **§(f) implication 3 is wrong for a non-module importer, which every PhysProof file is.** When the importing file is not a `module`, Lean imports at the private level and loads the full private data of the whole transitive closure, ignoring public/private import markers and `@[expose]` (toolchain v4.36.0-rc2: `src/lean/Lean/Elab/Import.lean:150-155`; `Lean/Environment.lean:2486, 2547, 2803-2806`). Private imports are therefore visible and `add_to_stacks` would be in scope without its own import; only name-mangled `private` declarations stay unreachable by name. Importing one Stacks module brings in its whole private closure, notation included.
- **§(f) implication 2 is confirmed:** a `module` file cannot import a non-module file (`Lean/Environment.lean:2480-2484`).
- **Process incident (top of this file):** the pack attribution remains "likely"; the files' timestamps (21:42 and 21:44) match the agent's run.
