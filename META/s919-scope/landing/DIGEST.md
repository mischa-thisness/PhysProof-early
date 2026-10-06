
######## fock  compiles=True  CHECK ok=False exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/fock/fock.patch
--git_apply_check: OK. `git apply --check META/s919-scope/landing/fock/fock.patch`, run from the repo root, exits 0. The patch touches one file, PhysProof/Physics/QFT/FreeField/FockSpace.lean, with +198/-69 lines. That file is unmodified against HEAD. Applying the patch to a scratch copy gives a result byte-identical to META/s919-scope/landing/fock/FockSpace.new.lean. The companion ledger patch, mathlibdebt-ledger.patch (removes 48 lines from PhysProof/Axioms/MathLibDebt.lean), also passes `git apply --check`.
--new_warnings: None. Both copies were compiled with the lakefile options replicated, including linter.mathlibStandardSet; FockSpacePristine.lean has 170 warnings and FockSpacePatched.lean has 170. warndiff.py keys each warning by (message, source-line text), with the module name normalised, and the two multisets are identical. Both copies have 0 errors and exit 0. No added line is longer than 100 characters.
--closures: IN-FILE (compiled copies, run_cmd collectAxioms over every constant the module adds):
- Pristine: 236 of 588 constants carry a non-kernel axiom. By axiom: fermionDualMapExt 153, _add 140, _ιMulti 139, _smul 138, bosonGramPerm_cons_laplace 83.
- Patched: 0 of 601 constants carry one.

#print axioms in the patched copy: all 22 measured names are exactly [propext, Classical.choice, Quot.sound]. Pristine closures beyond the kernel three:
- FermiFockSpace, FermiFockSpace.car, .pauli_exclusion, .creation, .annihilation, .vacuum and FermionNParticleSpace: the fermion quartet.
- BoseFockSpace.ccr, .creation_adjoint, .annihilationComponent_adjoint, DomainEscaper.exists_creation_domain_escaper and .segalFn_not_additive: bosonGramPerm_cons_laplace.
- BoseFockSpace and vacuum_norm: none (already kernel three).
- The 5 retired names, the new public permSum_cons_laplace, fermionExteriorInner and fermionSectorCore are kernel three in the patched copy.

LIBRARY-WIDE (FockCarrierCensus.lean, measured on the pristine built oleans by importing PhysProof):
- 28,926 constants scanned; 262 carry at least one of the five. The positive control found all 5 axioms present.
- Derived post-retirement closure (present closure minus the five, which is sound because each becomes kernel three): 250 become pure kernel and 12 keep other axioms, all freeScalarField_*.
- By module: FockSpace 236/236 (matches the in-file scan); ScalarField 23 carriers, 14 become pure (segalFieldFn*, creation/annihilation_smul_full, freeScalarField_fieldMap_map_smul_axiom, freeScalarField_fieldMap_map_add_yields_false); Reconstruction, SchrodingerEquation and YangMillsMassGap 1 each, none become pure.

ROOT PINS:
- Negated control: on the pristine olean, all 5 assert_axiom_retired lines and the 4 consumer assert_pure_kernel lines fail (9/9 errors).
- Positive side: in the patched copy the 5 pins pass (0 errors).

LEDGER: mathlibDebtCount was measured at 53; after the ledger patch it is 50.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/fock/FOLLOWUPS.md
--notes: The patch combines both retirements into one patch for FockSpace.lean. Names and statements are unchanged: `private axiom` becomes `private theorem`, or `private def` for fermionDualMapExt. No consumer is edited. No sorry, admit or native_decide is used.

Deviations from the verified sweep material, each re-verified by the full-copy compile:
- The boson helper permSum_cons_laplace_s919 is now the public PhysProof.permSum_cons_laplace, generic over CommSemiring. No name collision was found in PhysProof or Mathlib.
- The fermion helper fermionDualAlt is renamed fermionDualMapAlt, to match the name the file's "Construction strategy" step 4 already used. FermionConjTarget, its 2 instances and fermionDualMapAlt stay private (used only here).
- Added `import PhysProof.Util.AssertPureKernel`. It imports only Lean modules, and 182 modules already import it.

In-file guards (existing guard section):
- assert_no_sorry plus assert_pure_kernel for permSum_cons_laplace, bosonGramPerm_cons_laplace and the 4 fermionDualMapExt names.
- assert_pure_kernel for 4 headline consumers: BoseFockSpace.creation_adjoint, BoseFockSpace.ccr, FermiFockSpace.car and FermiFockSpace.pauli_exclusion. These make the module header's new kernel-three claim a build invariant.

Prose updated in FockSpace.lean:
- Module header (2 places): now "zero axiom declarations". The measured figure of 236 previous carriers is quoted.
- The boson docstring, with the proof described.
- The fermion section docstring: reframed as history plus the construction. The s803 audit is kept as a record.
- The construction-strategy item 5, and the stale "re_inner_nonneg/definite are sorry'd" bullet in the same list.
- fermionExteriorInner_ιMulti doc and its "[by axiom]" comment; fermionDualMapExt_zero doc; fermionSectorCore doc.
- annihilationComponent_adjoint and bosonGramPerm_g_cons docs.
- DomainEscaper section: it no longer says the closure carries bosonGramPerm_cons_laplace.

Left alone and listed in FOLLOWUPS: the unrelated stale "Mathlib debt axiom exterior_gramDet_quadForm_definite" prose (pristine lines 2189, 2249, 2278; that has been a theorem since s333).

Caveats:
- The library-wide post-state closures (ScalarField and others) are derived, not compiled. Confirm them with make axiom-carriers after the landing build. ScalarField's assert_no_sorry guards at 1654-1664 can then be upgraded to assert_pure_kernel, and its prose at 1067-1070, 1330-1333 and 1660-1661 is stale.
- The patched docstring cites META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualConstruct.lean (uniqueness theorem eq_fermionDualMapExt'_of_spec). That directory is currently untracked and should be committed with the landing.

Nothing was committed or built, and no tracked file was modified; all outputs are under META/s919-scope/landing/fock/.
--CHECK ISSUES: The fock landing fails only check (4): one prose phrase the patch adds is false. Every Lean check passed. A one-phrase corrected patch is ready, applies cleanly and compiles clean.

BLOCKING (false claim, check 4). Patched FockSpace.lean line 1654, in the "Construction strategy" item 5, now reads "It was axiomatized (never sorry'd) until session 919".
- Git history says otherwise. Commit 8e0824337 (2026-04-16) introduced `private noncomputable def fermionDualMapExt ... := sorry`.
- Commit 35d123351, the same day, is titled "PART A: axiomatize fermionDualMapExt" and its message says "Replace sorry'd def with four axioms".
- The old line ("This is sorry'd because...") was accurate when written. The patch's "(never sorry'd)" is wrong.
- Fix: drop the parenthetical, or use the corrected text. That text is in META/s919-scope/landing/fock-check/fock-check.fixed.patch: "It was briefly a sorry'd def, then axiomatized the same day (2026-04-16), and it stayed an axiom until session 919 ...". All lines are 100 characters or fewer.
- The fixed patch passes `git apply --check`. Its compiled copy, FockSpacePatchedFixed.lean, gives rc=0 with 0 errors. Its warnings are identical to pristine's (170/170). It has 0 carriers, and its declaration types are alpha-equal to the originals.

PASSED:
(1) Names and statements.
- The five keep their exact names. They stay private, with level parameters [u]. Kinds: `axiom` becomes `theorem` for bosonGramPerm_cons_laplace, _ιMulti, _add and _smul; `axiom` becomes `def` for fermionDualMapExt.
- I serialized the full Expr types: constants with the private prefix stripped, levels, binder infos and every instance term. All five types are alpha-equal (identical up to binder names) to the ORIGINAL axioms read from the built olean of the real module (OrigTypes.lean).
- The private defs those types reference (bosonGramPerm; also fermionExteriorInner and fermionGramDet) have alpha-equal type and value.
- Verbatim copies of the five original statements, written as `example`s, are proved by the new declarations. dump-hashes.tsv records the 4-way hash agreement.
(2) No sorry, admit or native_decide is added. The module has 0 sorryAx carriers. The in-file assert_no_sorry and assert_pure_kernel guards pass.
(3) The diff has 15 hunks, +198/-69. All of them are the retirement or prose about it. No consumer code changed. `git apply --check` passes on the preparer's fock.patch. My fock-check.patch is hunk-identical to it.
(4) Every other claim is true:
- zero axiom declarations (the local-axiom scan returns []);
- every declaration in the file is kernel-three (601 constants, 0 carriers);
- 236 carriers before the patch;
- ccr, car and pauli_exclusion show only the kernel three;
- session 235 provenance, confirmed by commit 5d7d73a08;
- the construction is about 40 lines (measured 45 code lines);
- uniqueness theorem eq_fermionDualMapExt'_of_spec: I recompiled a copy, and it is pure kernel;
- the pinned Mathlib Permanent.lean has no Laplace expansion.
(5) Closures match the preparer exactly.
- The pristine copy has 236/588 carriers, split 153/140/139/138/83. The patched copy has 0/601.
- My #print axioms values for all 22 names plus creation, annihilation and bosonSectorCore match.
- I measured the library-wide census independently, with a memoised getUsedConstants DFS rather than collectAxioms: 28,926 constants scanned, 262 carriers. Per module: FockSpace 236/236, ScalarField 23/14, and 1/0 each in Reconstruction, SchrodingerEquation and YangMillsMassGap. The same 12 keep other axioms.
- Root pins: the negated control on the pristine olean gives exactly 9 errors. The patched copy with AxiomCarriers, the 5 assert_axiom_retired lines and an assert_pure_kernel on permSum_cons_laplace gives 0 errors.

NON-BLOCKING:
(a) The permSum_cons_laplace docstring calls it the analogue of `Matrix.det_succ_column_zero`. The statement is a row-0 expansion, so its statement analogue is `det_succ_row_zero`. The proof does mirror det_succ_column_zero, because Mathlib's det_apply uses A (σ i) i, so this is a nit.
(b) The patched docstring cites META/s919-scope/axiom-sweep/fock-fermion-dual/FermionDualConstruct.lean, which is untracked. It must be committed with the landing; the preparer already flagged this.
(c) FOLLOWUPS misses some unrelated stale in-file prose (pristine line numbers):
- 1350, 1387 and 1415 call symMap_descent_injective a "Mathlib debt axiom", but it is a theorem (MathLibDebt.lean:1484);
- 7586 heads the `car` docstring "Mathlib debt axiom (session 239)", but `car` has been a theorem since s654.
(d) Compiling at the default maxHeartbeats of 200000 times out at the same boson declaration in both pristine and patched. This is not a regression: the lakefile's 500000 covers it.

No tracked file was modified. Artifacts are in /home/mischa/projects/PhysProof/META/s919-scope/landing/fock-check/: fock-check.patch, fock-check.fixed.patch, the compile copies and *.out logs, OrigTypes.lean, FockCensusIndependent.lean, dump-hashes.tsv, warndiff2.py and cmpdump.py.

######## ssa  compiles=True  CHECK ok=True exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/ssa/ssa.patch
--git_apply_check: Clean: `git apply --check META/s919-scope/landing/ssa/ssa.patch`, run from the repo root, returns rc 0. The patch has a/ and b/ headers on PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean. Applying it with `patch -p1 -o` reproduces DensityOperatorPatched.lean byte for byte. The tracked file is unchanged: it is byte-identical to DensityOperatorPristine.lean.
--new_warnings: None.
- Default probe: the pristine and patched copies both compile with rc 0, 0 errors and 0 warnings.
- Library options: I also compiled `*Lint.lean` variants that insert the lakefile's leanOptions after the imports (autoImplicit=false, relaxedAutoImplicit=false, linter.mathlibStandardSet=true, maxSynthPendingDepth 3, maxHeartbeats 500000). Both copies give the same 5 pre-existing warnings, and the diff of the sorted warning lists is empty. The 5 are:
  - 2 `show`-linter warnings at pristine lines 237 and 862;
  - 1 flexible `simp` at line 853;
  - 1 longLine in the REFERENCES block;
  - 1 "Unscoped option maxHeartbeats", which comes from the inserted option itself.
- The first patched lint run raised 7 `show`-linter warnings in the new bridge code. I fixed them by turning the goal-changing `show`s into `change`.
- No new line in the patch is over 100 characters.
--closures: `#print axioms` results:
- Before (pristine; `strongSubadditivity_axiom` is axiomInfo):
  - `strongSubadditivity_axiom`: [propext, Classical.choice, Quot.sound, PhysProof.QuantumDarwinism.strongSubadditivity_axiom]
  - `strongSubadditivity`: the same four.
- After (patched; `strongSubadditivity_axiom` is thmInfo):
  - `strongSubadditivity_axiom` and `strongSubadditivity`: [propext, Classical.choice, Quot.sound].
  - `toMState`, `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_traceRight`, `toMState_traceLeft`, `toMState_BC` and `subadditivity_from_strongSubadditivity`: kernel three only.

Statement identity:
- The kernel type dump has levelParams [u_4,u_5,u_6] and Expr hash 177778111 in both copies.
- The printed types are identical once the hygienic binder-name module prefix is normalized.

The root pin `assert_axiom_retired "PhysProof.QuantumDarwinism.strongSubadditivity_axiom"`:
- passes in the patched environment;
- fails in the pristine one with "an axiom matching ... IS declared" (the negative control).

Mutation control: deleting `open scoped ComplexOrder` breaks `toMState`, and the new in-file guards then fail (`contains sorry`; `assert_pure_kernel` reports [sorryAx]).

Census (.axiom-closure-census.json):
- The axiom's carriers are exactly [strongSubadditivity, strongSubadditivity_axiom], and both are now pure kernel.
- The DensityOperator module is impure 2 → expected 0.
- Global impure_count is 734 → expected 732.
- No other Lean declaration in the tree uses either name.

Module-level matrix (.axiom-dependency-matrix.json):
- 5 experiments list this axiom.
- dkf_dense_null_accuracy and dkf_sparse_code_accuracy list it as their only required axiom, so they should drop to zero.

Node-level trust (.trust-factors.json): 21 declarations cite it as the "weakest axiom in node closure".

None of these generated caches were regenerated here.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/ssa/FOLLOWUPS.md
--notes: `strongSubadditivity_axiom` is now a theorem with the same name and the same binder and statement text. The proof is the verified scout bridge, moved into DensityOperator.lean:
- 9 public helpers in `section SSABridge` (patched lines 1126-1243): `toMatrix_onb_apply`, `toMState`, `toMState_m_apply`, `vonNeumannEntropy_eq_roots`, `Sᵥₙ_eq_roots`, `vonNeumannEntropy_eq_Sᵥₙ`, `toMState_traceRight`, `toMState_traceLeft`, `toMState_BC`.
- The section opens `ComplexOrder`, which is needed (tested).
- The marginal lemmas use the file's own `H_A H_B` section variables.
- The theorem itself is at patched line 1282.
- The consumer `strongSubadditivity` keeps its body `strongSubadditivity_axiom t`.

All in-file prose that called it an axiom or priced the work at "~500 lines" was updated: the PLAIN line and its `breaks` field, the `ρ_BC_eq` docstring, the inhabitation-guard count, the Bridge section docstring, the axiom docstring (the 2026-08-06 repair history is kept), the `strongSubadditivity` docstring, the guard comment and the `#check` list.

The end-of-file guard section gains `assert_no_sorry` on `strongSubadditivity_axiom`, plus `assert_pure_kernel` on `strongSubadditivity_axiom`, `strongSubadditivity`, `vonNeumannEntropy_eq_Sᵥₙ` and the three `toMState_*` marginal lemmas.

FOLLOWUPS.md covers:
- the root pins for PhysProof.lean (`assert_axiom_retired`, `assert_no_sorry` and 7 `assert_pure_kernel` lines), placed after the Stone block at line 983;
- that there is no entry to remove from MathLibDebt.lean (0 grep hits);
- stale prose at exact file:line in 8 Lean files (QuantumInfoBridge 287-297 is the main one), docs/AXIOM-LEDGER.md:70-71, two Papers/modules pages (DensityOperator.html 236-249 and the QuantumInfoBridge.html 154-162 open-problem box, which is now solved), the published objectivity-geometry paper (236-240, plus its dashboard embed; this needs an owner decision), glossary.js:1159/1163, the file-confidence shard B.md, and the dead classifier pattern at scripts/axiom-stratification.py:461.

The mislabelled `subadditivity_from_strongSubadditivity` (lines 1067-1083) is reported, not fixed. It takes SSA as hypothesis `hSSA` and returns it rearranged by `linarith`; it never mentions S(A) and never sets C trivial. The 2026-09-03 audit (U34__audit-003) already confirmed this. Genuine subadditivity and the one-way Araki–Lieb inequality for DensityOperator now follow in 4 tactic lines each from the public bridge. Both compile in DensityOperatorCorollaryCheck.lean (rc 0), which is not part of the patch.

Residual gaps:
- Downstream modules were not recompiled, because `lake build` is forbidden. The only risk is a name clash, and grep -w finds 0 occurrences of the new names in PhysProof, QuantumInfo or Mathlib.
- The root pins were compiled in a DensityOperator environment that imports AxiomCarriers, not in the root itself.

No tracked file was modified; all work is under META/s919-scope/landing/ssa/. The probe outputs (*.out) and the variant files (Lint, Print, Type, Retired, CorollaryCheck) are kept there as evidence.
--CHECK ISSUES: The landing passes. I found no blocking issues, only three minor ones (end of this note). All evidence is in /home/mischa/projects/PhysProof/META/s919-scope/landing/ssa-check/. No tracked file was modified: the real DensityOperator.lean still matches the pristine copy byte for byte (cmp), and git status for it is clean.

**Patch applies cleanly**
- Applying ssa/ssa.patch with `patch -p1` to a fresh copy of the real file reproduces the preparer's DensityOperatorPatched.lean byte for byte.
- I regenerated the diff (`diff -u` against the real path) into ssa-check/ssa-check.patch. It is identical to ssa.patch (cmp).
- `git apply --check` from the repo root returns rc 0.

**Compiles, no new warnings (probe.sh)**
- Pristine and patched copies both compile with rc 0, no errors and no warnings.
- I also compiled both with the lakefile's leanOptions passed as `-D` flags (autoImplicit, relaxedAutoImplicit, weak.linter.mathlibStandardSet, maxSynthPendingDepth=3, maxHeartbeats=500000). Both give rc 0 with the same 3 pre-existing warnings (`show` at 237 and 862, flexible `simp` at 853). The sorted warning lists diff empty.

**(1) Name and statement preserved**
- In the patched environment I read the ORIGINAL constant from the built olean with `readModuleData`. The olean (Sep 18 19:20) is newer than the source (13:24).
- `PhysProof.QuantumDarwinism.strongSubadditivity_axiom` was an axiom and is now a theorem. Its level params `[u_4,u_5,u_6]` are unchanged.
- The type is alpha-equivalent (`==` true). With binder names normalised by `eraseMacroScopes`, `Expr.equal` is also true, and that comparison checks binder info. The raw strict comparison is false only because the instance binder names carry the hygienic module prefix `inst._@.<Module>._hyg.N`.
- Negative control: the original axiom's type compared with `strongSubadditivity`'s type gives false.
- Verbatim-copy examples work in both directions: the original statement text is closed by the new theorem, and the patched statement text (literally the same text) is closed by the original axiom in the real module.
- All other 114 constants of the original module are unchanged in the patched environment (kind, level params, type and value all equal, 0 mismatches). This also rules out unrelated kernel-level changes.
- The 16 new constants are the 9 named bridge declarations plus `toMState._proof_1..7`.

**(2) No sorry, admit or native_decide**
- The module declares no local axioms and no local constant references `sorryAx`.
- No closure contains `Lean.ofReduceBool`.
- Grepping the added lines finds only the names `assert_no_sorry` and prose.
- Mutation control: with `exact h` replaced by `sorry`, the new in-file guards fail ("contains sorry" and `assert_pure_kernel` reporting [sorryAx]), so the guards are load-bearing.

**(3) No unrelated changes**
I read the whole diff. Every hunk is related to the retirement:
- the PLAIN line and `breaks:`;
- the `ρ_BC_eq` docstring;
- the inhabitation-guard count "four theorems" changed to "the theorems". The old count of four included the axiom, and `toMState_BC` now adds a fifth.
- the Bridge section docstring;
- the new `section SSABridge`, the axiom turned theorem, and its docstring;
- the `strongSubadditivity` docstring;
- the `#check` lines and the guards.

No attributes, instances or `set_option`s were added. None of the 9 new names occurs anywhere else in the tree, in .lake/packages or in Mathlib (`grep -w`), so no clash or ambiguity downstream. The only other mentions of `strongSubadditivity` are comments.

**(4) Docstring claims are true**
- `densityOperator_equiv_MState` is the same `LinearMap.toMatrix` construction, restricted to `EuclideanSpace`, so "generalises" is accurate.
- `partialTraceRight`/`partialTraceLeft` do use `stdOrthonormalBasis`.
- `nelson_analytic_vector_ess_self_adjoint_axiom` is a theorem, retired in s918 under its `_axiom` name.
- `Sᵥₙ_strong_subadditivity`'s closure is the three kernel axioms.
- The proof outline in the docstring matches the code, and the proof uses `ρ_BC_eq` through `toMState_BC`.
- "about 110 lines" is right: the section is 118 lines, 107 non-blank.

**(5) Closures are as the preparer says**
- Real-module olean: `strongSubadditivity` depends on [propext, Classical.choice, Quot.sound, strongSubadditivity_axiom].
- Patched copy: `strongSubadditivity_axiom`, `strongSubadditivity`, `subadditivity_from_strongSubadditivity`, `strongSubadditivity_iff_conditionalEntropy_mono` and all 9 helpers have exactly [propext, Classical.choice, Quot.sound].
- Module-wide, the impure declarations go from 2 (the axiom and `strongSubadditivity`) out of 69 to 0 out of 78.
- `assert_axiom_retired "PhysProof.QuantumDarwinism.strongSubadditivity_axiom"` (with AxiomCarriers imported) passes on the patched copy and fails on the pristine one.
- The census cache agrees: the axiom's carriers are exactly those two declarations and DensityOperator is pure 67 / impure 2, so 734 → 732 globally is consistent.
- The dependency matrix lists 5 experiments, and the 2 `dkf_*` ones require only this axiom.
- `.trust-factors.json` has 21 evidence strings plus 1 `base_reason` naming the axiom.

**Minor issues (not blocking)**
- (a) The new docstring says the bridge is "about 110 lines over Mathlib and this file's `inner_partialTrace*_general` lemmas". It leaves out that the bridge also uses Lean-QuantumInfo's MState and HermitianMat API (`MState.ext_m`, `HermitianMat.zero_le_iff`, `HermitianMat.trace_eq_re_trace`). This is a wording nit, not a false claim about proof status.
- (b) The preparer's claim that "No new line in the patch is over 100 characters" is literally false for the two edited PLAIN-block prose lines (the body and `breaks:`). Those lines were already over 100 characters in the pristine file, sit in a comment before the imports, and the file sets `linter.style.longLine false`, so no warning results.
- (c) The new `assert_pure_kernel` lines sit inside the "auto-generated from .sorry-db" guard block. `scripts/generate-guards.py` only inserts into that block and does not rewrite it, so the lines survive regeneration.

**Not verified (both need a build, which this task forbids)**
- Downstream modules were not recompiled. The only plausible risk is a name clash, which the grep above excludes.
- The root pins were not compiled in PhysProof.lean itself.

######## eigen  compiles=True  CHECK ok=True exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/eigen/eigen.patch
--git_apply_check: OK. 'git apply --check META/s919-scope/landing/eigen/eigen.patch' passes from the repo root at HEAD aef777dde (target sha256 0b4b0ab3…610cb1, unmodified). Applying the patch to a copy reproduces staged/NeuralGapDetection.lean byte for byte. The patch touches only PhysProof/Foundations/ComputableAnalysis/NeuralGapDetection.lean (+469/-140 lines).
--new_warnings: None.
- Plain probe.sh: pristine 3 warnings, patched 3 warnings, identical (two unused-simp-arg, one simpa).
- With the lakefile options re-enabled in both copies (relaxedAutoImplicit false + linter.mathlibStandardSet true): 23 vs 23. The only difference is three pre-existing over-length header lines (dashboard desc/relevance, NARRATIVE) whose text changed.
- No new line over 100 chars (same 7 header lines in both), and no unused variables.
- Project linters (#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs): 0 errors in both.
- Mathlib #lint: pristine 2 (docBlame on the axiom, plus the pre-existing unusedArguments on gapExtended), patched 1 (the pre-existing one).
--closures: K3 means [propext, Classical.choice, Quot.sound]. Before/after from #print axioms (pristine-closure.out vs patched.out):
- hermitian_eigenvalues₀_continuous: axiom -> theorem, K3. The audit run_cmd confirms thmInfo, and no axiom of that name is left in the environment.
- Now pure K3 (each previously carried the axiom): continuous_gapExtendedScalar, continuous_gapExtended, spectralGapMatrix_continuous_unconditional, continuous_gapExtendedScalar_unconditional, continuous_gapExtended_unconditional.
- neural_extends_bf_gap_detection_unconditional: K3 + hermitian + multivariate_continuous_to_shallow_relu_uat_axiom -> K3 + multivariate_continuous_to_shallow_relu_uat_axiom only.
- New WeylPerturbation.weyl: K3.
These 7 declarations are exactly the carrier list for this axiom in .axiom-closure-census.json. After landing, 6 of the 7 become pure K3.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/eigen/FOLLOWUPS.md
--notes: Retirement: the declaration name is unchanged, and the signature lines are byte-identical to the axiom's (only 'axiom' -> 'theorem' and ' := by' differ). No sorry, admit or native_decide. Statement not weakened.

Placement: the proof is the verified real-scalar inertia/Weyl route, inlined above the theorem as 20 public helpers in a new namespace, PhysProof.WeylPerturbation. That namespace is unused elsewhere. A distinct sub-namespace avoids a root-level clash with PhysProof.Hermitian.* in CauchyInterlacing.lean.

CauchyInterlacing reuse was assessed but not done:
- There is no import cycle.
- Its lemmas are stated only for Matrix (Fin m) (Fin m) ℂ.
- Using them on a real matrix needs a complexification eigenvalue bridge (A.map ofReal vs A), which exists nowhere.

Other changes in the file:
- Explicit import PhysProof.Util.AssertPureKernel added (it was already transitive).
- In-file guards: assert_no_sorry for the theorem and for WeylPerturbation.weyl; assert_pure_kernel for those two and for the 5 consumers that carried the axiom.
- All in-file axiom/debt prose updated (dashboard header, module doc, NARRATIVE, slice docstrings, n≤4 section, the _unconditional docstrings, the main theorem docstring with its stale multivariate_UAT_relu_mlp_certified 'axiom', and #print comments).

Validated extras:
- The proposed PhysProof.lean root pins (assert_axiom_retired + assert_no_sorry + 7 assert_pure_kernel) compile against the patched module (PinsOnPatched.lean, rc 0).
- On the pristine module, 8 of those 9 pins error (negative control, PinsOnPristineNegControl.lean).

Followups that must happen at landing:
- META/sturm-interlace-s906/probe_retired_negcontrol3.lean is tracked and pinned to this axiom. After landing it will compile clean (vacuous). Re-point it to PhysProof.minlos_extension_axiom with import PhysProof.Analysis.Measure.Cylindrical. This is validated: RetiredNegControlRepointed.lean errors as required, rc 1. Also update the prose at AxiomCarriers.lean:592-595.
- NeuralGapAxiomAudit.lean's 3 assert_not_axiom pins become pins that can never fail. Suggest converting them to assert_pure_kernel.
- Remove the MathLibDebt.lean ledger entry at lines 247-265 (exact text is in FOLLOWUPS).
- Stale prose remains in NeuralVerification.lean (lines 1027, 1033-1034, 1133-1134, 1298, 1300), scripts/axiom-stratification.py (139-140, 396-397), dashboard glossary.js (738, 1514) and the Papers/modules HTML pages.

Nothing tracked was modified, and nothing was built or committed. All artifacts are under META/s919-scope/landing/eigen/: Pristine/Patched copies plus their lint variants and .out files, staged/ (clean patched file, section.lean, edits.py) and FOLLOWUPS.md.
--CHECK ISSUES: The landing passed independent checking with no blocking issues. All artifacts are in /home/mischa/projects/PhysProof/META/s919-scope/landing/eigen-check/. Nothing tracked was modified: the target's sha256 is still 0b4b0ab3…610cb1. Nothing was built or committed.

What was verified:
- The patch applies cleanly. The preparer's eigen.patch was applied to a copy of NeuralGapDetection.lean at HEAD aef777dde, and the result is byte-identical to the preparer's staged/NeuralGapDetection.lean. `git apply --check` and `git apply --check --whitespace=error` both pass. The re-derived eigen-check.patch has a body identical to eigen.patch.
- Name and statement are preserved. `reprStr` of the declaration type was dumped from three places: the built olean (kind=axiom), the pristine source (axiom) and the patched source (kind=theorem). All three are byte-identical (sha256 7024546…, hash 1144104814, no universe parameters), as is the pp.all output. The name is still PhysProof.hermitian_eigenvalues₀_continuous, and it is not private, either before or after.
- No sorry, admit or native_decide. The added lines contain none of these tokens, nor decide, unsafe or set_option. The collectAxioms output over every local declaration contains no sorryAx and no Lean.ofReduceBool.
- Compiles with no new warnings. Pristine and patched both compile with rc 0. With plain probe.sh the warnings are 3 vs 3, identical. With the lakefile options re-enabled (relaxedAutoImplicit, mathlibStandardSet, maxSynthPendingDepth 3, maxHeartbeats 500000) they are 25 vs 25, identical even when matched on message plus source-line text. The same 7 header lines run over 100 characters in both, and no new long line is added.
- Linters. The project `#lint only` set reports 0 issues on both copies. Mathlib `#lint` drops from 2 errors to 1 (the axiom's docBlame is gone, and gapExtended's pre-existing unusedArguments remains).
- No unrelated changes. I read the whole diff: every hunk is the retirement itself, the explicit AssertPureKernel import, the new WeylPerturbation section, guards, or axiom prose. A table of every local declaration (name, kind, type hash) differs between pristine and patched only in three ways:
  - the axiom becomes a theorem, with the same hash;
  - 29 new PhysProof.WeylPerturbation.* declarations, auxiliaries included;
  - the internal aux symmetrizeMatrix._proof_1 is deduplicated into the identical qf._proof_1, which is harmless.
- No other declaration's statement changed. The namespace WeylPerturbation is unused anywhere else in the tree.
- Closures match the preparer exactly. hermitian_eigenvalues₀_continuous, WeylPerturbation.weyl (and every other WeylPerturbation helper), continuous_gapExtendedScalar, continuous_gapExtended, spectralGapMatrix_continuous_unconditional, continuous_gapExtendedScalar_unconditional and continuous_gapExtended_unconditional are all exactly K3 (propext, Classical.choice, Quot.sound). neural_extends_bf_gap_detection_unconditional goes from K3 + the axiom + multivariate_continuous_to_shallow_relu_uat_axiom to K3 + the UAT axiom only. These are exactly the 7 carriers that .axiom-closure-census.json lists for this axiom.
- The proposed root pins work on the patched copy (PinsPatched/PinsPristine):
  - all 9 proposed pins and NeuralGapAxiomAudit's 3 `assert_not_axiom` pins pass;
  - the deliberate control (`assert_pure_kernel` on neural_extends) fails;
  - on pristine the expected 8 pins fail.
- Downstream landing risk is low. `assert_not_axiom` and MathLibDebt's mathlibDebtItems do not require the name to be an axiom, so NeuralGapAxiomAudit and MathLibDebt still compile. No `_matching` or confinement gate names this axiom.
- Docstring claims are true:
  - the axiom was introduced in session 250 (commit 809940985);
  - the slice sessions s344/s345/s346 (iter 11/12) are correct;
  - CauchyInterlacing is stated over ℂ;
  - multivariate_UAT_relu_mlp_certified is indeed a theorem, so the old "two Mathlib-debt axioms" was stale;
  - universal_approximation_certified_unconditional's closure carries multivariate_continuous_to_shallow_relu_uat_axiom.

Non-blocking nits:
- (a) The in-file guard comment says "the five consumers that carried the axiom", and FOLLOWUPS' root-pin comment has the same wording. In fact six consumers carried it: neural_extends_bf_gap_detection_unconditional did too, but it cannot be pinned while the UAT axiom remains. Suggested wording: "five of the six consumers".
- (b) The claim that no complexification bridge exists is true for the multiplicity-aware eigenvalue bridge. However, FiniteDimSpectral.lean:1168/1500 already has a spectrum-set-level real/complex bridge for RatHermitian (mem_spectrum_toComplexMatrix_iff, range_eigenvalues_eq_spectrum), and Mathlib has the ingredients (charpoly_eq, charpoly_map). Wording such as "no multiplicity-aware bridge" would be more precise.

FOLLOWUPS omissions (stale prose outside the file):
- PhysProof/Targets/NeuralVerification.lean:162 (NARRATIVE) still says "(pending a Mathlib Weyl-perturbation API)" and "depends on Mathlib-debt axioms". After landing only the UAT axiom remains.
- The bundled paper copies dashboard/src/assets/yang-mills-paper.js:5 and awareness-paper.js:7, plus reports/file-confidence-20260508.md:767/2876 and heartbeats.md. These are historical; leave them unless regenerated.

######## uat  compiles=True  CHECK ok=True exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/uat/uat.patch
--git_apply_check: OK. `git apply --check META/s919-scope/landing/uat/uat.patch` from the repo root exited 0. The headers are a/ and b/ PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean. Applying the patch with `patch -p1` to a copy of the tracked file produces a byte-identical copy of NeuralApproximation.lean.new. The tracked file itself is unmodified (git status is clean for PhysProof/ and PhysProof.lean).
--new_warnings: None. Both copies were compiled through probe.sh with the lakefile options added: autoImplicit=false, relaxedAutoImplicit=false, linter.mathlibStandardSet, maxSynthPendingDepth 3 and maxHeartbeats 500000. Both exited 0 with 0 errors. The pristine copy has 45 warnings and the patched copy 44, with no new messages. The one difference is one fewer longLine warning, because the old amber dashed SVG `<line>` in the PLAIN header block was removed. Lists are in pristine.warnings and patched.warnings.
--closures: Measured with `#print axioms` through probe.sh. "Before" is NeuralApproximationPristine.lean (pristine.out); "after" is NeuralApproximationPatched.lean (patched.out).
- multivariate_continuous_to_shallow_relu_uat_axiom: before it was an axiom, depending on itself; after it is a theorem with closure [propext, Classical.choice, Quot.sound].
- coordPolynomialFunction_uniform_relu_approximable: before, the kernel three plus the UAT axiom; after, [propext, Classical.choice, Quot.sound].
- multivariate_UAT_relu_mlp_certified: before, the kernel three plus the UAT axiom; after, the kernel three only.
- universal_approximation_certified_unconditional: before, the kernel three plus the UAT axiom; after, the kernel three only.
- ShallowRelu.approx_of_continuous (new): the kernel three only.
- Downstream neural_extends_bf_gap_detection_unconditional (NeuralGapDetection): measured by compiling the patched module with NeuralGapDetection's body concatenated (DownstreamGapDetection.lean, 0 errors). Before: the kernel three plus hermitian_eigenvalues₀_continuous plus the UAT axiom. After: the kernel three plus hermitian_eigenvalues₀_continuous.
- Census (.axiom-closure-census.json, 2026-10-06T22:20:50Z) lists 6 carriers of the UAT axiom. 5 of them should become pure; the gap-detection theorem stays impure because of the hermitian axiom. Predicted impure count 734 → 729 if nothing else lands; this needs re-measuring after the full build.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/uat/FOLLOWUPS.md
--notes: The retirement keeps the same name and the same statement. Diffed against the original, the statement text is byte-identical apart from the keyword `axiom` → `theorem` and ` :=`. It contains no sorry, admit or native_decide.

The proof comes from the verified probe ShallowReluUAT.lean and is placed just above the theorem as public helpers in namespace PhysProof.ShallowRelu (17 declarations). The theorem body is `ShallowRelu.approx_of_continuous f _hf K _hK ε _hε`. I changed three `show` to `change` to avoid the show linter.

No new imports are needed. universal_approximation_scalar_unconditional lives in PhysProof/Targets/NeuralVerification.lean, which the file already imports, and Mathlib StoneWeierstrass was already imported. There is no cycle.

Prose updated in the same file:
- The PLAIN block: text, breaks, confidence 74 → 72, and the SVG amber segment is now green.
- The s345 section, which gets a status note.
- The rewritten s348 section doc and the theorem docstring.
- coordPolynomialFunction_uniform_relu_approximable: docstring and proof comments.
- The Phase F section doc, and the value-level and n=1 docstrings.
- multivariate_UAT_relu_mlp_certified: docstring and comments.
- universal_approximation_certified_unconditional: its title said "OPEN" and now says "PROVED; axiom-free since s919". Its stale "via `sorry`" comment, the POSTMORTEM/NOTE comments, the `where` docstring and the subcase comments were also updated.
- The #print block comment.

Guards were added in the existing guard section: `assert_no_sorry` on the retired name, and `assert_pure_kernel` on the retired name, ShallowRelu.approx_of_continuous and the three consumers. PhysProof.Util.AssertPureKernel was already imported, and all of these passed in the patched compile.

Not done here, because I may not modify tracked files: the root pins in PhysProof.lean (assert_axiom_retired / assert_no_sorry / assert_pure_kernel), the MathLibDebt.lean:222-246 ledger removal (plus correcting the false "composes Hahn-Banach" lead-in at :220-221), and the stale prose in NeuralGapDetection, NeuralVerification, CybenkoLemma1, SignedRiesz, the glossary and the papers. FOLLOWUPS.md has exact file:line references and draft text for each.

Not run, because the lake build/make ban applies: the root `#lint` and a full `lake build`. All artifacts are in META/s919-scope/landing/uat/: the .new candidate, the Patched and Pristine copies, the .out logs, make_patched.py and the downstream check.
--CHECK ISSUES: Independent check passed. No blocking issues. Artifacts are in /home/mischa/projects/PhysProof/META/s919-scope/landing/uat-check/. No tracked file was modified: git status is clean for PhysProof/, PhysProof.lean and lakefile.toml.

Applying the patch:
- `patch` applied the preparer's uat.patch cleanly to a copy of the tracked NeuralApproximation.lean. The tracked file is unchanged since f3fa8b45a, and its olean (Oct 5) is newer than the source.
- The result is byte-identical to the preparer's NeuralApproximation.lean.new.
- I regenerated the diff as uat-check.patch. It is byte-identical to uat.patch, and `git apply --check` from the repo root exits 0.

(1) Name and statement. The kernel type of the patched `PhysProof.multivariate_continuous_to_shallow_relu_uat_axiom` is identical to the original axiom's type in the built olean. I compared:
- the raw Expr dump with binder names (TYPE_RAW lines identical),
- the Expr hash (2326294037 in both),
- the level params (`[]` in both).
The kind is axiom in the olean and theorem in the patched copy. As source text, the statement differs only in `axiom`→`theorem` and the trailing ` :=`. The theorem is public, as the axiom was.

(2) No sorry, admit or native_decide anywhere in the 252-line ShallowRelu namespace or the theorem body. The added lines contain no `decide` either.

(3) I read the whole 751-line diff. Every hunk concerns this retirement:
- the PLAIN gloss and SVG (the amber "trusted" segment is now green; confidence 74→72),
- an s345 status note and the rewritten s348 section doc,
- the 17 ShallowRelu helpers and the theorem docstring,
- the docstrings and comments of coordPolynomialFunction_uniform_relu_approximable, Phase F, the value-level theorem, n1, multivariate_UAT_relu_mlp_certified and universal_approximation_certified_unconditional (its "OPEN" title, its "via `sorry`" comment, POSTMORTEM, NOTE, the `where` docstring and the subcase comments),
- the `#print` block comment and the guards.
No unrelated code changes, and no new imports.

(4) The docstring claims hold:
- SignedRiesz.lean and CybenkoLemma1.lean exist and are what the docstring says they are.
- universal_approximation_scalar_unconditional is s249, and its closure is the kernel three.
- The ShallowRelu namespace is about 252 lines, matching "~250".
- The Phase F "~2000 lines" estimate was s348's.
- The separating-points arithmetic is correct: cos(1+π/2) = -sin 1 ≠ 0 = cos(π/2).
- Product-to-sum is correct.
- "Every case is proved" holds; all subcases are kernel-pure.
One minor citation imprecision is not introduced by this patch: "Hornik 1991, Theorem 2" assumes a bounded activation, so it does not strictly cover ReLU; Leshno et al. 1993 does. The citation was already in the file's references list.

(5) Closures match the preparer, measured with `#print axioms` (before from the current oleans, after from the patched copy through probe.sh):
- the retired name: axiom → [propext, Classical.choice, Quot.sound];
- coordPolynomialFunction_uniform_relu_approximable, multivariate_UAT_relu_mlp_certified, universal_approximation_certified_unconditional and its `_general` auxiliary: kernel three + the UAT axiom → kernel three;
- ShallowRelu.approx_of_continuous (new): kernel three;
- downstream neural_extends_bf_gap_detection_unconditional, measured by compiling my own concatenation of the patched copy with the NeuralGapDetection body (0 errors): kernel three + hermitian_eigenvalues₀_continuous + the UAT axiom → kernel three + hermitian_eigenvalues₀_continuous.

Compile and warnings. Both copies were compiled with the lakefile options set in-file, and both have 0 errors. The patched copy has 45 warnings and the pristine 46, each including one longLine from my appended check block. The multisets of warning messages match except that the pristine copy has one extra longLine: the old amber SVG `<line>` at line 67. There are no new warnings. The in-file assert_no_sorry and assert_pure_kernel guards all pass.

Extra lint check: I ran `#lint` with the root linter set (vacuousDecl, sorryInDef, barePropField, impossibleInstance, synTaut, checkUnivs) plus docBlame, unusedArguments and defLemma. The patched and pristine copies give the same single finding, a pre-existing unusedArguments on `yarotskyMLP_b₂`. The 17 new declarations are clean.

No name clashes: `ShallowRelu` appears nowhere else in the tree. No external guard references the retired name. Its only external references are the MathLibDebt.lean:222 ledger string and prose.

Non-blocking follow-up error in the preparer's FOLLOWUPS.md: the PhysProof.lean pin location is given as `:1029`/`:1031`. The correct lines are :1047 (`assert_no_sorry PhysProof.gaugeElement_inv_continuous_axiom_yields_false`) and :1049 (`-- Run PhysProof linters...`). The anchor text it quotes is correct. The correction is recorded in uat-check/FOLLOWUPS.md.

I spot-checked the other FOLLOWUPS line references and they are accurate:
- MathLibDebt.lean :220-221 (the false Hahn-Banach lead-in) and :222-246 (the entry and its comment block);
- NeuralGapDetection.lean :184-186 and :1748-1750;
- NeuralVerification.lean :1131-1134 and :1296-1299;
- glossary.js:1514.

Not run, because of the ban: a full `lake build` and the root `#lint` inside PhysProof.lean.

######## relu  compiles=True  CHECK ok=True exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/relu/relu.patch
--git_apply_check: OK. Ran `git apply --check META/s919-scope/landing/relu/relu.patch` from the repo root with exit 0. The patch has a/ and b/ headers on PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean, +256/-69. Applying it in a scratch git repo reproduces CybenkoLemma1.lean.new byte for byte. No tracked file was modified.
--new_warnings: None. Both copies were compiled with probe.sh under a scratch header that emulates the lakefile options (autoImplicit=false, relaxedAutoImplicit=false, linter.mathlibStandardSet=true, maxSynthPendingDepth=3; maxHeartbeats left at the stricter default). The pristine copy gives 0 errors and 7 warnings; the patched copy gives 0 errors and 7 warnings. The warnings match one to one, and every one is linter.style.longLine on a header line that was already over 100 characters: the dashboard desc, relevance and ref lines, the PLAIN paragraph, the breaks line, and the SVG open and close lines. No code line is over 100 characters, and there are no unused-variable warnings. During the work, one SVG line briefly reached 102 characters because the colour changed from red to green; I shortened its text so it stays at 100.
--closures: relu_discriminatory_axiom: pristine closure was [propext, Classical.choice, Quot.sound, PhysProof.CybenkoLemma1.relu_discriminatory_axiom]. Patched closure is [propext, Classical.choice, Quot.sound], and the ConstantInfo kind is now theorem. `#check @…` prints the same type in both copies, and the binder text is byte-identical apart from `axiom` becoming `theorem` and the added `:= by`.

All 8 new public helpers are pure kernel (measured): relu_succ_sub_relu_of_nonneg, relu_succ_sub_relu_of_add_one_nonpos, abs_relu_succ_sub_relu_le_one, strongDual_apply_eq_sum, relu_ramp_diff_eq_reluRamp_sub, tendsto_relu_ramp_diff_indicator, integrable_reluRamp_of_compact_support, jordan_parts_eq_on_halfspace.

The axiom has no consumers. .axiom-closure-census.json (2026-10-06T22:20:50Z) lists its carriers as only itself, and no Lean file uses the name outside docstrings. So no headline's closure changes. Expected census change from this landing alone: the CybenkoLemma1 module goes from impure 1 to 0, and impure_count from 734 to 733.

Controls:
- Mutant copy with the theorem body set to sorry: both the in-file assert_no_sorry and assert_pure_kernel fire.
- Root-pin control: assert_axiom_retired "PhysProof.CybenkoLemma1.relu_discriminatory_axiom" fails on the pristine copy and passes on the patched copy.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/relu/FOLLOWUPS.md
--notes: In-file changes:
- `axiom relu_discriminatory_axiom` becomes `theorem relu_discriminatory_axiom`, with the same name, namespace (PhysProof.CybenkoLemma1), binders and statement. The proof is the verified ReluDiscriminatory.lean route: steep ramp differences become half-space indicators by dominated convergence, which gives equal half-space masses for the Jordan parts; then Measure.ext_of_Ici, charFunDual_eq_charFun_map_one and Measure.ext_of_charFunDual give P = N, and P ⟂ N gives P = N = 0, so μ = 0.
- Helpers are public, explicitly bound (no section variables or include) and renamed to descriptive names. Two long lines were wrapped and unused `with` names dropped.
- The two sanity lemmas reluRamp_continuous and reluRamp_zero moved up, unchanged, because the helpers use reluRamp_continuous.
- Added imports: Mathlib.MeasureTheory.Integral.DominatedConvergence, Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic, Mathlib.Util.AssertNoSorry, PhysProof.Util.AssertPureKernel. The only importer of this file is PhysProof.lean.
- The file had no guard section, so I added one at the end: assert_no_sorry and assert_pure_kernel on the theorem and on jordan_parts_eq_on_halfspace.
- Prose updated in the same file: the dashboard desc and relevance, the header paragraph, the PLAIN block (now says proved, confidence 72, SVG recoloured), step 5 of "How it composes" (it named a nonexistent `relu_discriminatory`), the "Why ReLU is discriminatory" section (it claimed Wiener Tauberian or Fourier routes; it now walks through the actual proof and says neither is needed), the Cybenko reference note, the Status section (~150 LOC estimate against about 220 lines landed, with docstrings), and the theorem docstring's NOTE (replaced by a "theorem since session 919" paragraph). The "Statement repair (2026-08-06)" history is kept as is.

FOLLOWUPS.md lists:
- the root pin block for PhysProof.lean, placed after line 776 (assert_axiom_retired, assert_no_sorry and two assert_pure_kernel);
- the MathLibDebt.lean:1158-1160 ledger entry, with its exact text and a REMOVED-comment replacement;
- related stale text at MathLibDebt.lean:235-240 (inside the UAT entry) and :746-749 (historical);
- stale prose in SignedRiesz.lean:15 (which wrongly says CybenkoLemma1 consumes signed_riesz_nonzero_measure; that was false even before this patch) and :1312-1313;
- AnalyticVector.lean:180 (historical), and NeuralApproximation.lean:657-661, 683-688 and 744-748 (these belong to the UAT landing's key);
- glossary.js:1514, the signed-riesz and yang-mills paper files plus their dashboard bundles (dated or published, so revising them is the user's decision), and the generated JSON files to regenerate.

Artifacts are in META/s919-scope/landing/relu/: CybenkoLemma1.lean.new (the exact in-tree content), the Pristine, Patched, Mutant and RetiredPin* copies, and the *.out compile logs. No lake build or make was run, nothing was committed, and no file name contains "Probe".
--CHECK ISSUES: No blocking issues. All five checks passed and were measured independently in /home/mischa/projects/PhysProof/META/s919-scope/landing/relu-check/.

(0) Patch applies cleanly. `git apply --check META/s919-scope/landing/relu/relu.patch` from the repo root gives rc=0. Applied in a scratch git repo, it reproduces ../relu/CybenkoLemma1.lean.new byte for byte. relu-check.patch was regenerated here with `diff -u` from the real path (a/ b/ headers); its hunks are byte-identical to the preparer's (+256/-69), and its `git apply --check` also gives rc=0. The real file and all other tracked files are unmodified.

(1) Exact name and statement. CybenkoLemma1TypeCompare.lean imports the BUILT original module: the olean is dated 2026-10-05, and the source has not changed since 2026-08-07. It re-elaborates the patched body under the namespace PhysProof.CybenkoLemma1P and maps reluRamp back to the original. Against the original axiom's ConstantInfo type:
- `Expr.equal` (binder names and infos included) is true, `Expr.eqv` is true and `isDefEq` is true.
- levelParams are [] and [].
- reluRamp's type and value are `Expr.equal`.
- The original is axiomInfo and the patched one is thmInfo.
- A verbatim copy of the original statement is closed by the patched theorem.
- The binder text is byte-identical; only `axiom` changes to `theorem` and `:= by` is added.

(2) No sorry, admit or native_decide (grep). Mutant control: with the body set to sorry, the in-file `assert_no_sorry` and `assert_pure_kernel` (sorryAx) both fire.

(3) Every hunk of the diff belongs to the retirement:
- prose about the axiom;
- 4 imports;
- `open MeasureTheory Filter Topology`, which does not change the statement (shown by `Expr.equal`);
- the 8 public helpers;
- the two sanity lemmas, moved and byte-identical;
- the theorem body;
- the guard block.
There are no unrelated changes.

(4) The docstring claims hold:
- signed_riesz_nonzero_measure is pure kernel (measured), so "both prerequisites are now proved" is true.
- "about 220 lines" is right: the helper section plus the theorem is 219 lines.
- The closure claims match the measured closure.
- The step lemma names cited are the ones actually used.
- The Cybenko Lemma 1 summary (half-space limits, then Fourier uniqueness) is accurate.
Minor non-blocking nit: the PLAIN gloss says the ramps "pin down the credits and the debits separately". The proof only shows equal half-space masses and then P = N. The `breaks:` line partly covers this.

(5) Closures and compile results:
- Pristine: [propext, Classical.choice, Quot.sound, PhysProof.CybenkoLemma1.relu_discriminatory_axiom]. Patched: [propext, Classical.choice, Quot.sound].
- All 8 helpers, reluRamp_continuous and reluRamp_zero are pure kernel.
- No consumers. The census carriers list contains only the axiom itself; the module goes from impure 1 to 0, and impure_count from 734 to 733.
- Root-pin control: `assert_axiom_retired` fails on the pristine copy and passes on the patched copy.
- Both copies compile with 0 errors and the same 7 longLine warnings, all on header and PLAIN lines that were already over 100 characters. There are no new warnings and no unused-variable warnings. The compile header emulates the lakefile with maxHeartbeats at the stricter default.

Follow-ups are written to /home/mischa/projects/PhysProof/META/s919-scope/landing/relu-check/FOLLOWUPS.md:
- Root pins go after PhysProof.lean:776.
- The ledger entry to remove is MathLibDebt.lean:1158-1160. No Lean code checks the ledger, so landing order is safe.
- Stale prose to update: MathLibDebt.lean:235-240; SignedRiesz.lean:15 (a false "consumes" claim) and :1313; NeuralApproximation.lean:657, 683-687 and 746-748 (these belong to the UAT landing); glossary.js:1514; the papers.
- Coordinate with the UAT landing: if it retires multivariate_continuous_to_shallow_relu_uat_axiom, the new `relevance:` line that calls it "the universal-approximation axiom" goes stale.

######## freescalar-refute  compiles=True  CHECK ok=True exact=True
--patch_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/freescalar-refute/freescalar-refute.patch
--git_apply_check: exit 0. 'git apply --check' run from the repo root accepts the patch. It is a new-file diff that creates PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean (832 lines, byte-identical to META/s919-scope/landing/freescalar-refute/ScalarFieldSignDefect.lean). No tracked file was modified.
--new_warnings: None: 0 errors and 0 warnings.

How it was compiled: probe.sh on ScalarFieldSignDefectCheck.lean, which is the deliverable plus the lakefile options inserted after the imports (autoImplicit=false, relaxedAutoImplicit=false, linter.mathlibStandardSet=true, maxSynthPendingDepth=3).

- It also passes at the default maxHeartbeats of 200000, so the scout's 'set_option maxHeartbeats 1000000 in' was dropped.
- All 19 in-file assert_pure_kernel guards and all 9 in-file assert_no_sorry guards pass.

Lint fixes made against the scout's code:
- Long lines were wrapped.
- `show` became `change`.
- A flexible `simp` became `simp only`.
- The `first | ...` combinator, which gave unreachable-tactic warnings, became the single working branch `erw [integral_complex_ofReal]`.
- The unused lemma `nhdsNe_cg` was removed.
- The @dashboard YAML values were shortened to at most 100 characters; URL lines are exempt.
- The PLAIN `breaks:` line was kept to one line so plg_lib can parse it.

For reference, pristine ScalarField.lean compiled with the same options has 16 warnings: header long lines, one flexible simp, a push_neg deprecation, and the unscoped-option warning from the copy. The new module carries none of these.
--closures: Measured with compiled `#print axioms` (ScalarFieldSignDefectAxioms.out, 33 declarations). "Kernel three" means [propext, Classical.choice, Quot.sound].

New module:
- **Kernel three only (23):** massShellRestrictionFn_timeShift, poincareActTestFn_timeShift_apply, inner_timeShift_embed, vacuum_succ_zero, L2_norm_sq_eq_integral, memLp_two_integrable_sq, rMul_tg, memLp_K, Qm_continuous, Qm_bound, Qm_tendsto, Qm_sq_bound, Qm_sq_tendsto, sq_aesm, bound_integrable, integral_Qm_tendsto, L2_quot_tendsto, re_offDiag_id_nonneg, re_inner_K_neg, plus the defs timeShift, rMul, Qm, msrL.
- **Kernel three + bosonGramPerm_cons_laplace (5):** oneP, oneP_succ_succ, inner_oneP, norm_oneP_quot, and the hypothesis form free_scalar_spectral_sign_inconsistent. That axiom comes in through the Fock inner product; it is pure kernel once fock-boson-laplace lands.
- **free_scalar_axioms_derive_false:** kernel three + bosonGramPerm + 8 private axioms:
  - the five jointly inconsistent ones: vacuum_invariant, covariance, translations_generated, jointSpectralMeasure, spectralCondition
  - the three data axioms: poincareRep, energyMomentumOp, momentum_selfAdjoint
- **freeScalarField_wightman_derives_false:** kernel three + all 16 project axioms, because it goes through the structure value.
- **Attribution theorems:** each closure is kernel three + bosonGramPerm + 7 of those 8 and leaves out the axiom it refutes.
  - spectralCondition_stmt_refuted_by_rest leaves out spectralCondition.
  - covariance_stmt_refuted_by_rest leaves out covariance.
  - translations_generated_stmt_refuted_by_rest leaves out translations_generated.

Downstream, nothing changes, because nothing was retired. Every consumer below has the identical closure: kernel three + 16 project axioms, no sorryAx. The 16 are bosonGramPerm_cons_laplace and 15 freeScalarField_* axioms, the five inconsistent ones included.
- free_scalar_has_mass_gap
- OS_reconstruction_unconditional
- hydrogen_hamiltonian_selfadjoint_unconditional
- freeScalarField_isWightman
- freeScalarField_massGap
- freeScalarField_twoPoint
- freeScalarField

A whole-environment scan (ConsumerClosures.out: import PhysProof, 28926 PhysProof constants) finds exactly 9 constants that reach freeScalarField_spectralCondition_axiom: the axiom itself, the 7 above, and freeScalarField_isWightman.match_1_1. All 8 non-axiom constants carry all 5 inconsistent axioms. This matches the .axiom-closure-census.json carriers entry.
--followups_path: /home/mischa/projects/PhysProof/META/s919-scope/landing/freescalar-refute/FOLLOWUPS.md
--notes: **Deliverable.** META/s919-scope/landing/freescalar-refute/ScalarFieldSignDefect.lean, to be moved to PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean. ScalarField.lean is untouched, and no axiom is deleted or changed. The module docstring says so and names repairing, restating or deleting the family as an owner decision.

**Namespace.** Everything is in PhysProof.FreeScalarSignDefect so the generic helper names (oneP, Qm, rMul, timeShift, L2_* …) cannot collide in the PhysProof.lean root. All declarations are public.

**Header.** The module carries a @dashboard header (id free_scalar_sign_defect, blockedBy free_field, fock), a NARRATIVE block, and a PLAIN block (confidence 62, one-line breaks). Its `/-!` module doc follows the check-module-header template:
- One-line answer, Main definitions, Main results
- Mechanism, steps 1–5
- Why this matters
- Where it breaks: the joint attribution, the repair site at `def massShellRestrictionFn`, and "deletes and changes no axiom"
- Provenance

**Changes beyond the verified scout code** (all compiled, closures measured):
- (a) Three attribution theorems, `*_stmt_refuted_by_rest`, taken from the verifier's V3/V4/V4'. They make the joint attribution a kernel fact rather than prose. Three `example`s apply each one to the real axiom, which checks that the copied statements are the axioms' own.
- (b) `freeScalarField_wightman_derives_false` now reads covariance off the structure field `(freeScalarField m hm).covariance g α f ⟨x, hx⟩` instead of the private axiom. The scout's docstring said it used only the structure's fields, but its code used the private axiom.

The file uses `open private ... from PhysProof.Physics.QFT.FreeField.ScalarField`. If the sign in massShellRestrictionFn is repaired, the file stops compiling. That is intended and documented.

**FOLLOWUPS.md lists:**
- The import line to add to PhysProof.lean, after line 243.
- The root pins, after line 1047: assert_no_sorry on the hypothesis form, both live forms and the three attribution theorems; assert_pure_kernel on massShellRestrictionFn_timeShift, L2_quot_tendsto, re_offDiag_id_nonneg and re_inner_K_neg. There is no assert_axiom_retired, because nothing is retired.
- A conditional upgrade to assert_pure_kernel for 4 names once bosonGramPerm_cons_laplace is retired.
- **No MathLibDebt ledger removals.** Stale ledger prose is cited at :820-821, :867-900 (mass gap m vs 2πm at :898), :945-950 (covariance plan) and :961-973 (Stone-tie plan).
- **Stale prose outside the module** (file:line):
  - ScalarField.lean: :9, :474-481, :714-716, :767-783, the five axiom docstrings, :1180-1194, :1363-1366, :1444-1446, :1614-1619
  - YangMillsMassGap.lean: :27, :101, :832-834, :935-937
  - Reconstruction.lean: :1537, :1556-1561
  - SchrodingerEquation.lean: :442-445. Its "Axiom footprint" claims 2 axioms; the measured closure is 16.
  - AxiomCooccurrence.lean: :364-369
  - docs/AXIOM-LEDGER.md: :50
  - README.md: :535
- **.refuted-axioms.json** has no joint-set schema. Options: register the members with refutation_namespaces, or add joint_sets. Owner decision.
- **Optional pure-kernel re-witness** of hydrogen_hamiltonian_selfadjoint_unconditional via UnboundedOperator.idOp.

**Supporting files** (META/s919-scope/landing/freescalar-refute/; each .lean has a matching .out):
- ScalarFieldSignDefectCheck.lean: the compile copy
- ScalarFieldSignDefectAxioms.lean: per-declaration #print axioms
- ScalarFieldBaselineCheck.lean: the pristine ScalarField baseline. There is no Pristine/Patched pair, because the target file is not patched.
- ConsumerClosures.lean and ConsumerPrintAxioms.lean: the downstream census
- mkcheck.py: inserts the lakefile options into the compile copy

Nothing was committed; no lake build or make was run.
--CHECK ISSUES: **Verdict: ok.** The landing retires no axiom and edits no tracked file. It adds one new module, PhysProof/Physics/QFT/FreeField/ScalarFieldSignDefect.lean. So "name and statement preserved" means two things here:
- ScalarField.lean and every axiom in it are untouched (`git diff HEAD -- PhysProof/` is empty).
- Each statement the module copies from an axiom is syntactically that axiom's own statement. The meta-check in (2) confirms this.

All scratch files are in /home/mischa/projects/PhysProof/META/s919-scope/landing/freescalar-refute-check/.

**(1) Patch.** `git apply --check` exits 0 from the repo root.
- `patch -p1` into applied/ creates exactly one file.
- `cmp` shows that file is byte-identical to the preparer's ScalarFieldSignDefect.lean.
- The file ends with a newline and has no trailing whitespace or tabs.
- I read all 832 lines. There is no `sorry`, `admit`, `native_decide`, `decide`, `maxHeartbeats`, `unsafe`, `implemented_by` or `extern`. The only "sorry" tokens are `assert_no_sorry` guard names.

**(2) Compile and statement identity** (SignDefectIndependentCheck.lean / .out). I inserted the lakefile options after the imports myself, kept the default maxHeartbeats of 200000, and appended a meta appendix. Result: exit 0, 0 errors.
- The module part has 0 warnings. The only 3 warnings are long lines at lines 860, 878 and 881, all in my appendix (it starts at line 839).
- All 19 in-file `assert_pure_kernel` guards and all 9 `assert_no_sorry` guards pass.
- I compared each hypothesis of `free_scalar_spectral_sign_inconsistent` with the corresponding private axiom's type, taken from the built olean via `instantiateForall` and compared with `==`. Every binder is SYNTACTIC-EQ: U, P, hsa, JS, hvac, hcov, htrans and hspec. The conclusion is literally `False`.
- The negated proposition in each of the three `*_stmt_refuted_by_rest` theorems is SYNTACTIC-EQ to the statement of the axiom it names.

**(3) Linters** (SignDefectLintCheck.lean). `#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs` (the root set) and the default Batteries `#lint` (19 linters) both report 0 errors over 33 declarations.

**(4) Closures.** I re-measured every constant in the PhysProof.FreeScalarSignDefect namespace (38 including auxiliaries) and the results match the preparer exactly.
- 23 named declarations depend only on the kernel three.
- `oneP`, `oneP_succ_succ`, `inner_oneP`, `norm_oneP_quot` and `free_scalar_spectral_sign_inconsistent` add only `bosonGramPerm_cons_laplace`. The fock landing proves that axiom pure-kernel (fock/patched.axioms), so the hypothesis form is not vacuous because of it.
- `free_scalar_axioms_derive_false` adds `bosonGramPerm_cons_laplace` plus 8 free-scalar axioms.
- `freeScalarField_wightman_derives_false` adds all 16 project axioms. As claimed, it reads covariance off the structure field.
- Each attribution theorem carries 8 project axioms and leaves out exactly the axiom it refutes.

ConsumerCheck.lean / .out covers the consumers. All seven have the same closure: the kernel three, 16 project axioms, all five inconsistent axioms, and no `sorryAx`. The seven are:
- `free_scalar_has_mass_gap`
- `OS_reconstruction_unconditional`
- `hydrogen_hamiltonian_selfadjoint_unconditional`
- `freeScalarField_isWightman`
- `freeScalarField_massGap`
- `freeScalarField_twoPoint`
- `freeScalarField`

The carriers list for spectralCondition in .axiom-closure-census.json has the same 9 entries the preparer reported.

**(5) Attribution and overclaim.** The attribution is stated as joint throughout: the "What this is NOT" section, "Where it breaks", NARRATIVE, the PLAIN `breaks:` line, and the kernel-level attribution theorems.

I checked the mechanism against the in-tree definitions:
- The Stone generator is the limit of (it)⁻¹(U(t)x − x), so U(t) = e^{itA}.
- `IsExtensionOf` is graph inclusion.
- `RepresentsBW` is ⟨Tx, y⟩ = offDiagIntegralB(id) x y, the standard polarization identity.
- `forwardLightCone` is {p₀ ≥ 0, ⟨p,p⟩_L ≤ 0}, and `lorentzInner` has signature (−,+,+,+).

On these definitions the conflict really comes from the forward-shell Fourier sign. It is not an artefact of the definitions.

The two consistency models are explicitly labelled as paper-level and not built in-tree. My own check finds them plausible: the shell density 1/(2ω) is Lorentz-invariant, and the Euclidean transform composed with Λ⁻¹ gives f̂(Λᵀξ), which stays on the forward shell. The remark that `hasMassGap m` would remain satisfiable but not sharp after the repair is correct: the definition only requires vanishing on (0, m) and nonvanishing on [m, ∞).

FOLLOWUPS line citations I spot-checked are accurate:
- PhysProof.lean :10, :243 and :1047
- MathLibDebt :820, :898, :945-950 and :961-973
- SchrodingerEquation :442-445
- AXIOM-LEDGER :50
- README.md :535 in HEAD

**Non-blocking nits:**
- (a) The `@audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice` line lists only the kernel three. `bosonGramPerm_cons_laplace` is mentioned on a separate comment line below it. The house convention (ScalarField.lean:1614) puts "+ N named project axioms" on the same line, so a line-based parser would understate the closure.
- (b) The Provenance section cites META/s919-scope/axiom-sweep/... files that are not tracked in git (the files do exist). The reference will dangle unless those files are committed.
- (c) Wording: "That repair changes the elaborated statement of `freeScalarField_covariance_axiom`" is slightly imprecise. The axiom's elaborated Expr would stay the same; only its meaning changes, through the unfolding of `segalFieldFn` and `massShellRestrictionFn`.