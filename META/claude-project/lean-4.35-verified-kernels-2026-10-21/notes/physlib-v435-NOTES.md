# physlib v4.35.0 as a replacement for PhysProof's Lean-QuantumInfo fork — cost measurement

Work dir: .scratch/physlib-v435 (under W, gitignored `.scratch/`). Date 2026-10-19.
A separate v4.35.0 trial `lake build` (W/.scratch/lean435-trial/run3.sh) and a `lake check` run in W
throughout; they compete for CPU, so wall times here are upper-ish bounds. Nothing here writes under
MAIN, W/.lake, W/lean-toolchain, W/lakefile.toml, W/lake-manifest.json, W/PhysProof or W/.scratch/lean435-trial.

## Step 1 — physlib clone (measured)
- `git clone --branch v4.35.0 https://github.com/leanprover-community/physlib physlib` (log clone.log), rc 0.
- tag v4.35.0 -> commit af04d60bcd7618af849ff511e0a19d77f709937e (2026-10-15 12:01:47 +0000, "chore: bump to v4.35.0 (#1806)")
  (`git show-ref --tags v4.35.0` = same; lightweight tag pointing at the commit).
- lean-toolchain: leanprover/lean4:v4.35.0
- lakefile.toml: single direct require `mathlib` git mathlib4 rev "v4.35.0"; libs Physlib, PhyslibAlpha, QuantumInfo
  (all with moreLeanArgs `-Dwarn.sorry=false -Dweak.says.verify=true`); defaultTargets Physlib, QuantumInfo.
  enableArtifactCache=true / restoreAllArtifacts=true and a physlib R2 lake cache (lake-cache.toml) — NOT used here
  (physlib modules compiled locally, see step 3).
- lake-manifest mathlib rev 56a005855ea17e0b0958f73ec801ae140b0a1679 = W trial's mathlib rev (W/lake-manifest.json) => SAME Mathlib.
  Transitive pins identical to the trial/fork-port manifest: plausible dfa4f381, LeanSearchClient d6b4c7be, importGraph a41f0e9a,
  proofwidgets df72b022, aesop 4a174c49, Qq dce0ad79, batteries 66e46918, Cli c24fe607.
- Note: physlib has NO `ClassicalInfo` top-level library: lean_libs are Physlib, PhyslibAlpha, QuantumInfo only.

## Step 2 — fork declarations PhysProof uses (measured, MAIN v4.30.0-rc1 oleans read-only)
- Script scripts/UsedFork430.lean (imports Lean + PhysProof + all 844 PhysProof olean modules listed from
  MAIN/.lake/build/lib/lean, so modules not reachable from the PhysProof root are covered too); run with
  v4.30.0-rc1 `lean -DmaxHeartbeats=0`, LEAN_PATH = kernels-v430/LEAN_PATH.txt (MAIN build + MAIN packages incl.
  quantumInfo c5b75059d). No lake run in MAIN. Receipt step2/scan.{time,out,err}: exit 0, 440 s wall, 7.2 GB RSS.
- Edge relation: for every constant whose defining module starts with `PhysProof` (incl. internal/aux), the
  constants in its type and value (`Expr.getUsedConstants`; inductive -> type only; ctor/rec -> type). A dependency
  counts as "fork" when its defining module starts with QuantumInfo / ClassicalInfo / StatMech.
- Imported closure: 11,287 modules; 845 PhysProof modules (= root + 844); 52 fork modules (step2/fork-modules-in-closure.txt;
  same 52 as qi-fork-v435's closure count); 3,683 fork constants in that closure (step2/fork-closure-constants.tsv).
- PhysProof constants 48,822 (non-internal 34,840) — identical to the kernels-v430 scan counts.
- RESULT: 2,128 direct PhysProof->fork edges; **175 distinct fork constants used** (step2/used.tsv, used.jsonl with
  pretty-printed v4.30 types, docstrings and users); 461 PhysProof constants (408 non-internal) reference them.
  - by kind: 89 theorem, 79 def, 4 inductive (CPTPMap, Ket, MState, POVM), 3 ctor (Ket.mk, MState.mk, POVM.mk).
  - 15 of the 175 are compiler/elaborator auxiliaries reached by unfolding fork definitions inside PhysProof proofs:
    11 `._proof_N` (Ket.MES, MatrixMap.of_choi_matrix x2, MatrixMap.of_kraus x2, ProbDistribution.mk' x2, Qubit.H x2,
    Qubit.controllize x2), 2 `.match_1` (Ket.MES, Qubit.controllize), Ket.mk.congr_simp, MState.uniform.eq_1.
    => 160 source-level declarations.
  - by fork module: MState 28, HermitianMat.Basic 20, Braket 12, CPTPMap.MatrixMap 12, HermitianMat.Inner 11,
    ClassicalInfo.Distribution 11, CPTPMap.Bundled 10, Qubit.Basic 10, Entropy.VonNeumann 9, CPTPMap.CPTP 7,
    ForMathlib.Matrix 6, CPTPMap.Unbundled 6, POVM 6, HermitianMat.Order 5, HermitianMat.Trace 5, ClassicalInfo.Prob 5,
    Entropy.SSA 4, HermitianMat.CFC 3, ClassicalInfo.Entropy 2, Entanglement 2, IsMaximalSelfAdjoint 1 (21 fork modules).
- **34 PhysProof modules** reference fork constants directly (not only the 10 importers: 24 downstream modules such as
  Physics.Quantum.{AharonovBohm*, AttemptedMeasurementTrials, BinaryReadoutChannel, Grid*, HOMDetectionResponse,
  PageWoottersClockPOVM, RepeatedMeasurementWitness, ...}, Validation.QuantumInfo.*, Validation.Unified). Per-module
  counts in the step-2 summary below (python over step2/edges.tsv).

## Step 1b — fork module -> physlib module map (measured by declaration names, not file names)
scripts/module_map.py over step4/census-430.tsv (every constant of the fork's 52-module closure, v4.30) and
step4/census-435.tsv (every constant of physlib's QuantumInfo lib, v4.35). Full table: step3/module-map.txt.
Of the fork closure's 2,164 non-internal declarations, 2,048 (94.6%) exist under the same full name in physlib.
| fork module (PhysProof imports) | physlib module | non-internal decls found by name |
|---|---|---|
| QuantumInfo.Finite.MState | QuantumInfo.States.Mixed.MState (169; 2 moved to QuantumInfo.Entropy.SSA) | 171/175 |
| QuantumInfo.Finite.Entropy.VonNeumann | QuantumInfo.Entropy.VonNeumann | 26/26 |
| QuantumInfo.Finite.Entropy.SSA | QuantumInfo.Entropy.SSA | 56/58 |
| QuantumInfo.Finite.CPTPMap.Bundled | QuantumInfo.Channels.Bundled | 179/180 |
| QuantumInfo.Finite.CPTPMap.CPTP | QuantumInfo.Channels.CPTP | 71/74 |
| QuantumInfo.Finite.CPTPMap.Unbundled | QuantumInfo.Channels.Unbundled (65; 1 in Channels.MatrixMap) | 66/67 |
| QuantumInfo.Finite.POVM | QuantumInfo.Measurements.POVM | 26/26 |
| QuantumInfo.Finite.Qubit.Basic | QuantumInfo.States.Pure.Qubit | 42/42 |
| QuantumInfo.Finite.Entanglement | QuantumInfo.States.Entanglement | 27/29 |
Non-root fork modules holding used declarations: Braket -> States.Pure.Braket (89/89), CPTPMap.MatrixMap -> Channels.MatrixMap,
ClassicalInfo.{Prob,Distribution,Entropy} -> QuantumInfo.ClassicalInfo.{Prob,Distribution,Entropy}, ForMathlib.* -> same path.
Notable divergence: QuantumInfo.Finite.Entropy.DPI 3/41 (physlib rewrote DPI; not used by PhysProof).
physlib modules are Lean `module` files; 76/80 QuantumInfo files have `@[expose] public section` (the 4 without: Capacity_doc,
the HermitianMat re-export, States.Pure.BargmannInvariant, States.Pure.BlochSphere — none hold a used declaration), so
definition bodies PhysProof unfolds are visible to importers.

## Step 3 — build physlib + classify the 175 used declarations (measured)
### Build (v4.35.0 lake, PATH pinned to the v4.35.0 toolchain)
- `lake exe cache get` (cache-get.log): cloned the 9 deps at the manifest revs, "Decompressing 9030 already-cached file(s) ...
  No files to download ... Completed successfully"; rc 0, 86 s (incl. compiling Mathlib's `cache` exe).
- `lake build <9 mapped roots>` (build-roots.{log,err,time}): exit 0, 161 s wall, 915 s user, 1.9 GB peak RSS, 3313 jobs,
  "Build completed successfully". Compiled: 53 QuantumInfo.* + 1 Physlib.* (Physlib.Meta.TODO.Basic, imported by States.Pure.Qubit).
  Mathlib REPLAYED, not compiled: 0 "Built Mathlib*" lines in the log, and 0 of 8,643 Mathlib .olean files have mtime newer
  than cache-get.log (they were all written by the cache decompression before the build). No warnings/errors printed
  (but note physlib passes -Dwarn.sorry=false, so sorries would be silent; see step 4).
- `lake build QuantumInfo` (whole lib, build-qi.*): exit 0, 54 s, 3916 jobs, 28 more QuantumInfo + 2 more Physlib modules
  compiled, 0 warning/error lines. All 80 QuantumInfo/*.lean files have .oleans.
- Package oleans are byte-identical to W's trial packages (sha256 of 400 random Mathlib .oleans + every batteries/aesop/Qq/
  proofwidgets/importGraph/LeanSearchClient/plausible .olean: all identical) => physlib and the W trial share one Mathlib build.
### Classification (scripts/ForkSide430.lean on v4.30 fork-only env; scripts/PhyslibSide435QI.lean importing the 9 mapped roots
+ `import QuantumInfo`; outputs step3/fork-side.jsonl, step3/classify-qi.jsonl, step3/classification.tsv; summarize.py)
Method: (1) same full name present? (2) type text equality, 3 pretty-printer settings incl. `pp.all` (explicit args, universes,
instances); (3) the fork's v4.30 `pp.all` type text is parsed+elaborated in the physlib v4.35 env (universe names = fork's) and
compared with the physlib constant's type: Expr equality, isDefEq at reducible / instances / default transparency;
(4) rename search over physlib's 2,896 non-internal QuantumInfo/Physlib constants: same last name component or Levenshtein <= 2,
isDefEq against the elaborated fork type (candidates prefiltered by constant-set Jaccard >= 0.6), docstring token Jaccard >= 0.5.
Pretty-printed fork types are identical whether printed in the PhysProof env or the fork-only env (175/175).
RESULT for the 160 source-level declarations:
- 101 same name, IDENTICAL type (pp.all text equal across v4.30 fork and v4.35 physlib).
- 57 same name, same notation-level type; pp.all differs only in instance paths (Mathlib v4.30->v4.35 instance-graph changes,
  e.g. `ESeminormedAddCommMonoid.toAddCommMonoid ...` -> `Complex.instAddCommMonoid`, `NonAssocSemiring.toMulZeroOneClass` ->
  `instMulZeroOneClassOfSemiring`); the fork's v4.30 pp.all text elaborates in physlib and is defeq at `instances`
  transparency (54 directly; 3 — HermitianMat.inner_eq_re_trace, HermitianMat.trace_eq_re_trace, MState.tr — after substituting
  the renamed instance name below; scripts/Recheck435.lean, step3/recheck.out).
- 1 same name, CHANGED type: CPTPMap.of_kraus_CPTPMap — binder order only: `[DecidableEq dIn]` moved before `{κ} [Fintype κ]`;
  explicit arguments (M, hTP) unchanged. PhysProof calls it 6 times, all with explicit arguments only
  (AharonovBohmLocalMeasurement:107-109, AharonovBohmPhaseChannel:94,109,211) => no source edit expected.
- 1 RENAMED: instRCLike_IsMaximalSelfAdjoint -> instRCLikeIsMaximalSelfAdjoint (same module ForMathlib.IsMaximalSelfAdjoint;
  fork type text defeq at instances transparency). PhysProof source never names it (reached via instance resolution).
- 0 missing. 0 deprecated aliases hit.
Definition bodies (the 79 used defs): 38 pp.all-identical values; 37 same pp value, pp.all differs (instance paths);
3 pp differs, all cosmetic: Braket.instFunLikeKet (Mathlib DFunLike field `coe_injective'` -> `coe_injective`),
Qubit.H (aux proof `_proof_2` <-> `_proof_1` renumbered), CPTPMap.of_kraus_CPTPMap (binder order above); 1 = the renamed instance.
The 15 auxiliaries (not source-level; regenerated when PhysProof recompiles): 6 identical; Ket.mk.congr_simp same pp (pp.all text
not re-elaborable: Mathlib renamed `Monoid.toPow`, Monoid now extends `NPow`); 5 "changed" = aux renumbering / universe-name
permutation (MatrixMap.of_choi_matrix._proof_1/2, MatrixMap.of_kraus._proof_1/2: `{A : Type u_1} {B : Type u_3}` vs
`{A : Type u_3} {B : Type u_1}`; Qubit.H._proof_1 = fork's _proof_2); 2 absent (Ket.MES._proof_1, Qubit.controllize._proof_2).
Their presence shows PhysProof proofs unfold Ket.MES, Qubit.H, Qubit.controllize, MatrixMap.of_kraus, MatrixMap.of_choi_matrix,
ProbDistribution.mk', MState.uniform; those bodies are pp-identical in physlib (Qubit.H up to aux numbering).

---------------------------------------------------------------------------------------------------
## RUN 2 — 2026-10-21 (continuation by a second agent; run 1 above stopped after writing step 3 on 2026-10-19 11:04)
Run 1's outputs were re-checked before use, not trusted blindly:
- physlib clone intact: HEAD af04d60bcd7618af849ff511e0a19d77f709937e = tag v4.35.0, lean-toolchain v4.35.0,
  manifest mathlib 56a005855ea17e0b0958f73ec801ae140b0a1679 (= W trial's Mathlib rev); clean `git status`; .lake 7.5 GB, built oleans present.
- step-2 count re-derived from step2/edges.tsv with an independent python pass: 2,128 edges, 175 distinct fork constants,
  34 PhysProof modules — matches run 1 (and step2/scan.out).
- No lean/lake process was running at 16:05 MDT 2026-10-21 (the W trial build was idle); nothing here touches W/.lake etc.
Run-2 outputs live in run2/.

## Step 4 — census of physlib's closure (measured; run2/census-summary.out from scripts/census_summary.py over run 1's
step4/census-{430,435}.tsv, which record for EVERY constant of the env: direct sorryAx use, direct Lean.ofReduceBool/
trustCompiler use, and Lean.collectAxioms)
| scope | constants (non-internal) | direct sorryAx users | transitive sorryAx | declared axioms | native_decide/ofReduceBool |
|---|---|---|---|---|---|
| physlib v4.35.0, closure of the 9 mapped roots (54 modules) | 3,893 (2,250) | **0** | **0** | **0** | **0** |
| physlib v4.35.0, whole `QuantumInfo` lib (84 QuantumInfo/Physlib modules) | 5,381 (2,896) | 8 (4 non-int.) | 12 (8 non-int.) | 0 | 0 |
| fork c5b75059d, PhysProof's 52-module closure (v4.30.0-rc1) | 3,683 (2,164) | 19 | 89 (75 non-int.) | 1 (`sandwichedRenyiEntropy_DPI_ax`) | 0 |
- physlib's sorries are all outside PhysProof's closure: QuantumInfo.ClassicalInfo.Capacity (4: a BlockCode encoder/decoder),
  QuantumInfo.Capacity.Capacity (3), QuantumInfo.States.Mixed.Fidelity (1: MState.fidelity_channel_nondecreasing, tagged @[sorryful]).
  Source grep agrees (other axis): every other `sorry`/`admit` token in physlib/QuantumInfo is inside a /- -/ block comment
  (ForMathlib/Misc.lean:30,34; Entropy/SSA.lean:1306; HermitianMat/CFC.lean:337-354 are `--` comments).
  NB physlib's lakefile passes -Dwarn.sorry=false, so its build log is silent about these 8; only the census sees them.
- Axioms reached anywhere in physlib QuantumInfo: propext, Classical.choice, Quot.sound, sorryAx. No `axiom` declarations
  (grep hits in Physlib/Meta/* are docstrings/quoted syntax; the census confirms 0 axiom-kind constants in the env).
- The fork's 19 direct-sorry declarations in physlib (run2/fork-sorry-vs-physlib.out): 17 present and now standard-axioms-only
  (e.g. CPTPMap.piProd, MatrixMap.exists_kraus, sandwichedRenyiEntropy_DPI, qRelativeEnt_joint_convexity,
  HermitianMat.lieb_thirring_le_one, exists_sorting_equiv), 2 absent (opaque Module.Basis.piTensorProduct,
  Matrix.traceNorm_eq_max_tr_U). Of the fork's 75 non-internal transitively-sorried declarations: 70 present in physlib and
  sorry-free, 5 absent. Independent spot check with `#print axioms` in a fresh v4.35 lean (run2/AxCheck435.{lean,out}):
  6 of them print [propext, Classical.choice, Quot.sound]; control MState.fidelity_channel_nondecreasing prints sorryAx.
- None of the 175 used fork declarations reaches sorryAx or a non-standard axiom, in the fork (173 std; 2 are aux names absent
  in physlib) or in physlib (all present ones std). So for what PhysProof uses, the axiom footprint is unchanged (standard only).
- Build cleanliness: `lake build QuantumInfo` exit 0, 3,916 jobs, 0 lines matching warning|error in build-qi.log/build-roots.log;
  81 QuantumInfo + 3 Physlib modules compiled locally, 0 Mathlib modules compiled (replayed from `lake exe cache get`).

## Step 5 — trial compiles against physlib (measured; run2/trial, run2/overlay-*)
### Setup
- Olean compatibility check (full, not sampled): every .olean common to W's trial packages and physlib's packages has identical
  size and identical lake `.olean.hash` (mathlib 8,643 common, batteries 195, aesop 132, Qq 14, proofwidgets 13, importGraph 35,
  LeanSearchClient 4, plausible 13; 0 differing). W has 7 extra small oleans (4 Mathlib deprecated-module stubs e.g.
  Mathlib/Analysis/Matrix.olean, Batteries/Classes/Deprecated, 2 Aesop). => W's v4.35 PhysProof oleans load next to physlib's.
  The "different Mathlib checkout path" is irrelevant: oleans resolve by module name. Both Mathlib checkouts are at 56a005855ea1.
- Lean resolves a module root (`PhysProof`) in the FIRST LEAN_PATH entry that has that directory, so a plain extra dir does not
  overlay (first attempt: "object file .../out/PhysProof/Physics/Quantum/GridState.olean does not exist"). Fix: run2/overlay-out
  is a mirror of W/.lake/build/lib/lean/PhysProof (418 symlinks; the 1 symlink at a fork-dependent module, FiniteEnsembleWitness,
  removed); run2/compile1.sh refuses to write through a symlink. LEAN_PATH (run2/LEAN_PATH.overlay.txt) = overlay-out :
  physlib/.lake/build/lib/lean : W's packages (mathlib, batteries, aesop, Qq, proofwidgets, importGraph, LeanSearchClient, plausible).
  W's quantumInfo (fork port) is NOT on the path. Lean = v4.35.0 with -DautoImplicit=false -DrelaxedAutoImplicit=false
  -DmaxHeartbeats=500000 -DmaxSynthPendingDepth=3.
- Import rewrite (run2/importmap.sed): the 9 `import QuantumInfo.Finite.*` lines -> physlib paths (module map, step 1b).
### Single-file trial: GridEntropy.lean (W copy = 3aecebab5 = MAIN-built text; 162 lines)
- Import rename only (run2/trial/src): exit 1, 4.8 s, 3.95 GB: 1 core error, GridEntropy.lean:68:8 `rw [HermitianMat.trace_eq_re_trace]`
  "motive is not type-correct at `implicit` transparency" (the anonymous constructor ⟨reducedDensity Ω A, isHermitian⟩ elaborates
  at default transparency but v4.35's `rw` rechecks it at instances transparency) + 8 assert_pure_kernel cascades (error-recovery
  sorry). The fork-port trial (lean435-trial/errors3) reports the IDENTICAL core error at 68:8 => a toolchain/Mathlib port defect,
  not a physlib one.
- Plus a 2-line proof repair (run2/trial/src-fixed; `refine (HermitianMat.trace_eq_re_trace _).trans ?_` + `rw [hΩ, one_pow] at h;
  exact h`; two earlier repair attempts failed and are not used): exit 0, 3.9 s, 3.99 GB; all 8 `assert_pure_kernel` checks at
  lines 153-161 pass => those theorems are standard-axioms-only on physlib.
### Overlay compile of every fork-dependent module (run2/overlay_build.py, 4 workers; status run2/overlay-status.json;
### logs run2/overlay-logs/<module>.{out,err,time}; summary run2/overlay-build.log)
- 71 PhysProof modules transitively import the fork (run2/fork-dependent-modules.txt; from MAIN source imports at 85c4d81a7;
  10 direct importers). 4 cannot be checked because a NON-fork import has no W v4.35 olean (W's own trial failures):
  EmergenceChain (JacobsonDerivation), ObjectivityBound (BekensteinBound), Validation.Omnibus (25 test modules), Validation.Unified
  (HydrogenRecoilTest).
- Run A, physlib v4.35.0 tag as published, sources = W (3aecebab5) with import rename only (GridEntropy = the 2-line-repaired copy):
  5 ok, 8 fail, 54 blocked (an import failed), 4 no-W-olean; 83 s wall.
  - ok: FiniteEnsembleWitness, GridEntropy (repaired), GridComplementEntropy, GridLocalOperator, SuperdenseCoding.
  - **physlib-specific failure 1 (blocker): DensityOperator.lean** — "import QuantumInfo.ForMathlib.HermitianMat.LogExp failed,
    environment already contains 'Commute.log_left' from Mathlib.Analysis.Normed.Algebra.Logarithm". Mathlib v4.35 added
    Commute.log_left/log_right (Banach-algebra log, Logarithm.lean:176-198); physlib's LogExp.lean:107,112 still declares
    `_root_.Commute.log_left/log_right` for HermitianMat. physlib itself never imports both, so it builds; any PhysProof module that
    does `import Mathlib` (58 PhysProof files do, e.g. DensityOperator.lean:96, SuperDenseCodingTest.lean:186) together with any mapped
    root except States.Pure.Qubit (LogExp is in 8 of the 9 physlib root closures, run2/logexp-closure.out) fails AT IMPORT, and so would
    the PhysProof.lean root. Same clash the fork port met (qi-fork-v435/NOTES.md:85-89; it renamed them Commute.hermitianMat_log_left/
    right). physlib master 96a6bc5e (2026-10-21 16:41 UTC, 74 commits after the tag, fetched) STILL has the clash. Neither name is
    used anywhere in physlib or PhysProof except via the aesop `Commutes` rule set.
  - **physlib-specific failure 2: LocalEntropyChange.lean:26** "Unknown identifier `Sᵥₙ_subadditivity`" — physlib's
    States.Entanglement no longer imports Entropy.SSA (fork's Finite.Entanglement did; run2/logexp-closure.out). Fix: add
    `import QuantumInfo.Entropy.SSA`. Step 3's name/type classification could not see this: it is an import-closure difference.
  - SuperDenseCodingTest: the Commute.log_left clash again (import Mathlib).
  - port failures identical to the fork-port trial (same file:line:col and message; run2/compare-forkport-vs-physlib.out):
    HOMMeasurementBridge 126:6 (rw), RepeatedMeasurementWitness 74:9, UniversalCloningBound 86:58/168:13/250:62/263:62;
    plus GridProductGround 128:23 and GridLocalAction 126:2 (`dsimp` made no progress; not reached by the fork-port trial).
  - SuperdenseCoding: OK on physlib; on the masked fork port it only had sorry cascades from masked fork declarations.
- Run B — same sources, against physlib-patched (run2/physlib-patched: a plain `git clone` of the tag, NOT a worktree, with ONLY the
  2-line rename Commute.log_left/right -> Commute.hermitianMat_log_left/right in QuantumInfo/ForMathlib/HermitianMat/LogExp.lean;
  diff run2/physlib-logexp-rename.patch; .lake/packages symlinked to the clean clone's packages; `lake build <9 roots>` exit 0,
  99.7 s, 17 QuantumInfo modules recompiled (LogExp and its dependents; the rest restored by physlib's enableArtifactCache from
  the run-1 build), 0 Mathlib modules built, 0 warning/error lines; run2/patched-build.{log,time}) + LocalEntropyChange given
  `import QuantumInfo.Entropy.SSA` (run2/fixes-B): 8 ok, 6 fail, 53 blocked, 4 no-W-olean. LocalEntropyChange, SuperDenseCodingTest,
  SuperdenseCapacityTest now OK; DensityOperator now fails exactly like the fork-port trial (1158:4 `simp` made no progress, the
  same HermitianMat ⟨M, h.isHermitian⟩ + v4.35 motive-check pattern as GridEntropy:68).
- Clash isolation test (run2/clash/MathlibPlusRoots.lean = `import Mathlib` + the 9 mapped roots): tag build -> rc 1 "import
  QuantumInfo.ForMathlib.HermitianMat.LogExp failed, environment already contains 'Commute.log_left' from
  Mathlib.Analysis.Normed.Algebra.Logarithm"; physlib-patched -> rc 0 "IMPORT-OK". => that rename is the ONLY clash between all of
  Mathlib v4.35 and PhysProof's 9 physlib roots.
- Run C — run B + v4.35 PORT fixes that are shared with the fork route (run2/fixes-C): snapshot of another worker's port patches
  (W/.scratch/port-v435/patches, copied 2026-10-21 ~16:25, sha256 in fixes-C/patches-snapshot/SHA256SUMS) for DensityOperator,
  HOMMeasurementBridge, RepeatedMeasurementWitness, UniversalCloningBound; my own: GridEntropy 2-line repair, QuantumInfoBridge
  (same HermitianMat trace pattern), Redundancy (drop `@[nolint checkUnivs]`: "linter 'checkUnivs' not found" in v4.35),
  GridProductGround (drop `dsimp only;`), GridLocalAction (`try dsimp only at ht`); plus a second physlib-specific import fix:
  PostselectedTeleportation gets `import Mathlib.Util.AssertNoSorry` (it uses `assert_no_sorry` at 383-386 and received that
  command only transitively through the fork, whose ForMathlib/Majorization.lean:6 does `import Mathlib`; physlib's QuantumInfo has
  no `import Mathlib` anywhere; without it: 383:0 "unexpected identifier; expected command").
  FINAL run C: **36 ok, 4 fail, 27 blocked, 4 no-W-olean** (run2/overlay-status-C.json; first pass before the last 4 fixes:
  run2/overlay-status-C.c1.json 21 ok / 7 fail).
- Run F — CONTROL, not physlib: the same port-fixed sources (fork imports unchanged; physlib-only fixes not applied; assert_* lines
  blanked so the masked fork's sorries do not block) against the sorry-masked v4.35 fork port W/.scratch/qi-fork-v435/qi
  (oleans 2026-10-19 09:36-09:51): **36 ok, 4 fail, 27 blocked, 4 no-W-olean** — the same modules in every class.
  The 4 remaining failures have IDENTICAL core errors (file:line:col) on physlib and on the fork port (run2/compare-C-vs-F.final.out):
  AharonovBohmPhaseChannel 186:4/192:4 (`change` pattern: Mathlib now normalises ↑(√2)⁻¹ to (↑√2)⁻¹), AttemptedMeasurementTrials
  50:66/58:6/152:60/162:15, GridEdgeCircuit 99:2, PageWoottersClockPOVM 114:4 => toolchain-port work, not physlib work.
  In run C every `assert_pure_kernel` in the 36 OK modules passes (physlib's closure is sorry-free); in run F they were blanked.
- Use-level coverage (run2/use-coverage.out): 160 of the 175 used fork constants are referenced by a module that compiled clean
  against physlib in run C (21 of the 34 directly-referencing modules). The other 15 are referenced only by failing/blocked
  modules; one of them, CPTPMap.of_kraus_CPTPMap (binder-order change, step 3), is elaborated without error at its 3 uses in
  AharonovBohmPhaseChannel (94, 109, 211) — that module's only errors are at 186/192.
- Exposure (run2/import-mathlib-exposure.out): 36 of the 71 fork-dependent modules have no `import Mathlib` in their own
  PhysProof-side import closure, i.e. they currently receive all of Mathlib only via the fork. Under physlib they get the narrower
  physlib closure. Observed breakages from this so far: 2 (LocalEntropyChange: physlib module SSA; PostselectedTeleportation:
  Mathlib.Util.AssertNoSorry). The 27 still-blocked modules (20 behind ObjectivityBound, whose non-fork import BekensteinBound has no
  W v4.35 olean) are unmeasured for this class.
- Name-clash check (run2/name-clash-check.out): of the 1,581 constants in physlib's 9-root closure that are not in the fork closure,
  1 coincides with a PhysProof constant name (kernels-v430 scan, 48,822 names): `WithLp.equiv.eq_1`, a realized equation lemma
  of a Mathlib def. Inference, not measured: benign (Lean tolerates duplicate realized equation lemmas across imports, and the 36
  OK modules import both sides).

## Step 2 rescan on the CURRENT MAIN build (measured; MAIN moved since run 1)
- MAIN HEAD now 85c4d81a79765e098c7f06a4ebec0b32e4982553 (s988, 2026-10-21 15:54 -0600); .build-status.json: passed, revision
  3d51c8df53e7, finished 21:46:46Z; `git diff --stat 3d51c8df5 85c4d81a7 -- '*.lean'` empty; no dirty .lean/lakefile/manifest/toolchain;
  872 PhysProof oleans (+27 since run 1). Olean mtimes/sizes identical before and after the scan (run2/step2b/olean-mtimes.{before,after}).
- run2/UsedFork430b.lean (= run 1's scanner, importing all 872 + root), v4.30.0-rc1, kernels-v430 LEAN_PATH: exit 0, 629 s, 7.3 GB.
  modules 11,315; PhysProof 873; fork 52; PhysProof constants 51,280 (non-internal 36,616); edges to fork 2,306; **distinct fork
  constants used: 175 — the identical set to run 1** (diff of the name columns is empty). 35 PhysProof modules reference them
  directly (Validation.QuantumInfo.TeleportationTest is new); 504 PhysProof constants (451 non-internal) do.

## Side effects outside the work dir (measured)
- physlib's lakefile sets enableArtifactCache=true: lake keeps a user-level artifact cache in ~/.cache/lake (3.5 GB; created
  2026-10-19 10:28 by run 1's build, reused by run 2's patched build, which is why only 17 modules recompiled). Nothing else
  outside .scratch/physlib-v435 was written; W's .lake / sources / lakefile / manifest / toolchain and MAIN were only read.
- I killed one process, PID 859846: an ImageMagick `import Mathlib` that my own zsh heredoc spawned by accident (backticks in an
  unquoted heredoc). No other process was signalled.

## Step 6 — migration estimate (ESTIMATE, built on the measurements above; inference is marked)
Measured basis: 175 used fork declarations (unchanged between 3aecebab5 and 85c4d81a7), all present in physlib v4.35.0
(158 same name + same type up to Mathlib instance paths, 1 binder-order change, 1 renamed instance, 0 missing source-level);
physlib's 9-root closure has 0 sorry / 0 axioms / 0 native_decide; with 3 physlib-specific fixes, the 71 fork-dependent modules
behave EXACTLY like the fork-port control (36 ok / 4 fail with identical errors / 27 blocked / 4 unbuildable for non-fork reasons).
PhysProof-side edits that switching to physlib needs (beyond the v4.35 port, which is the same work on both routes):
 1. lakefile.toml: replace the `quantumInfo` require (git.sr.ht/~thisness-us/Lean-QuantumInfo @ c5b75059d) with
    `name = "Physlib"`, git https://github.com/leanprover-community/physlib, rev = a commit carrying fix 3 (or v4.35.0 + fix);
    regenerate lake-manifest.json. physlib's own mathlib pin (56a005855ea1) equals the trial's, so no Mathlib conflict.
 2. 16 import lines in the 10 importing files -> physlib paths (mechanical; table in step 1b).
 3. BLOCKER outside PhysProof: physlib LogExp.lean's `_root_.Commute.log_left/log_right` collide with Mathlib v4.35's
    Commute.log_left/log_right whenever `import Mathlib` (58 PhysProof files, and the PhysProof.lean root) meets any physlib root
    except Qubit. Fix = rename the 2 lemmas (measured sufficient: run2/clash). Still present on physlib master 96a6bc5e
    (2026-10-21). Needs an upstream PR (2 lines) — or PhysProof must carry a patched physlib, i.e. a (2-line) fork again.
 4. Import-closure additions: 2 measured (LocalEntropyChange +QuantumInfo.Entropy.SSA; PostselectedTeleportation
    +Mathlib.Util.AssertNoSorry). ESTIMATE 0-5 more among the 31 modules not yet compiled (27 blocked + 4 no-W-olean), since 36
    fork-dependent modules relied on the fork's transitive `import Mathlib`; each is a one-line import.
 5. Declaration-level edits for name/type changes: 0 measured (instRCLike_IsMaximalSelfAdjoint is never named in PhysProof
    source; of_kraus_CPTPMap's 6 call sites pass explicit args only and elaborate). ESTIMATE: 0-2 more surface in the 31 unmeasured
    modules (15 used constants are only exercised there).
 => ESTIMATE: ~10 files / ~20 lines on the PhysProof side + 1 upstream 2-line PR; 0 PhysProof declarations need restatement.
    The v4.35 port's own PhysProof fixes (HermitianMat ⟨M,h⟩ trace pattern, `dsimp`/`simp` no-progress, `change` patterns,
    checkUnivs linter, etc.) are identical on both routes and are NOT counted here.
What physlib removes: porting the fork (96 failing declarations in PhysProof's 52-module fork closure at v4.35; 56 with one
package-wide transparency option) and publishing/maintaining it on sr.ht. physlib publishes a tag per Lean release
(v4.26.0 ... v4.35.0, 26 tags), so later toolchain bumps would be upstream's work (inference from the tag cadence).
It also drops the fork's 19 sorried declarations + 1 declared axiom from PhysProof's import closure (none were used).
Caveat: until fix 3 lands upstream, "replace the fork with physlib" means "replace a 96-declaration fork port with a 2-line
physlib patch"; physlib v4.30.0 exists too but pins lean v4.30.0 final + Mathlib c5ea00351c28, not PhysProof's
v4.30.0-rc1 / 0c154d671 (not measured further).
Build cost (measured, under load from other agents): 54 physlib modules compiled in 161 s wall / 915 s CPU / 1.9 GB peak; Mathlib
from `lake exe cache get` (0 Mathlib modules compiled).
