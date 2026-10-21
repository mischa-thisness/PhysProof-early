# quantumInfo fork port probe: v4.32.2 (fork main) -> Lean/Mathlib v4.35.0

Date: 2026-10-19. Scratch clone: ./qi (fresh `git clone https://git.sr.ht/~thisness-us/Lean-QuantumInfo`).
/home/mischa/projects/Lean-QuantumInfo NOT used.

## Step 1: revisions
- origin/main               = 38b8b753fe860adff08b7a22e5fdcd1230594c49 (2026-08-03) "4.32: fork reaches the DESTINATION toolchain -- PhysProof's closure green on v4.32.2"; lean-toolchain v4.32.2; lakefile.lean requires mathlib @ v4.32.2
- origin/physproof-lean-4.30 = c5b75059d51f59d1e4ff6107ee1e6a35f0b17773 (2026-04-10) "Merge upgrade/lean-4.30"  (= PhysProof HEAD pin)

LEAN-4.31-MIGRATION.md (main) says closure GREEN at v4.32.2 for FIVE modules
(MState, CPTPMap.Bundled, CPTPMap.CPTP, Entropy.VonNeumann, Entropy.SSA) and lists 5 files
"OUTSIDE PhysProof's closure" still broken at v4.32.2 (56 errors):
Entropy.Relative 40, ForMathlib.LimSupInf 6, POVM 2, Qubit.Basic 1, Ensemble 1.

### Finding: the doc's "closure" is not PhysProof's real closure
PhysProof HEAD imports 9 fork roots (grep of `^import QuantumInfo` in PhysProof/ + PhysProof.lean):
CPTPMap.Bundled(1) CPTPMap.CPTP(3) CPTPMap.Unbundled(1) Entanglement(1) Entropy.SSA(2)
Entropy.VonNeumann(3) MState(2) POVM(2) Qubit.Basic(1).
Import closure of those 9 roots at origin/main: 52 modules, 23191 lines (qi_closure.py),
and it CONTAINS 4 of the 5 "out-of-closure" broken modules:
Ensemble, Entropy.Relative, POVM, Qubit.Basic (not LimSupInf).
Path: Entanglement -> {Ensemble, Entropy -> {Relative, DPI -> Relative}}; POVM and Qubit.Basic are direct roots.
So at v4.32.2 PhysProof's real closure was NOT green: it had >= 44 errors (40+2+1+1) per the doc's own table.

## Step 2: setup (branch probe/v4.35.0 of ./qi at origin/main 38b8b753f)
- lean-toolchain -> leanprover/lean4:v4.35.0; lakefile.lean `require "mathlib" ... @ "v4.35.0"` (only direct require).
- `lake update` (log ../update.log): mathlib 56a005855ea1 (tag v4.35.0); transitive deps resolved from Mathlib's manifest:
  plausible dfa4f381, LeanSearchClient d6b4c7be, importGraph a41f0e9a, proofwidgets df72b022, aesop 4a174c49,
  Qq dce0ad79, batteries 66e46918, Cli c24fe607 (identical to the W trial manifest). No mismatch reported, no reorder needed.
- `lake exe cache get` (../cache.log): "No files to download / Already decompressed 9031 file(s)".
- `lake build --no-build Mathlib` -> exit 0 "All targets up-to-date (9046 jobs)" in 2.4 s => Mathlib NOT rebuilt from source.

## Static import check (all 83+ fork .lean files vs v4.35.0 Mathlib tree)
- NO fork import names a Mathlib module that is missing at v4.35.0 => zero "bad import" sites; no import patching needed.
- Deprecated (still present, warning only) Mathlib modules imported:
  closure: Data.NNReal.Basic (Prob; -> Mathlib.Basic.NNReal.Basic), LinearAlgebra.PiTensorProduct (MatrixMap),
  Topology.Algebra.Module.LinearMap (ContinuousLinearMap; -> ...ContinuousLinearMap.Basic),
  Data.Real.StarOrdered (ContinuousSup; -> Algebra.Order.Star.Real), Topology.Algebra.Module.StrongTopology (Minimax)
  outside closure: Data.Int.Star + Data.Real.StarOrdered (LimSupInf), Data.Real.Basic (StatMech/Hamiltonian), StatMech/ThermoQuantities.

## Step 3, pass 1: `lake build <9 roots>` (default keep-going), log ../build1.log, 17.6 s wall, exit 1
Compiled OK (9): Tactic.Commutes.Attribute, ContinuousSup, ContinuousLinearMap, IsMaximalSelfAdjoint,
  ClassicalInfo NegMulLog, ForMathlib.Misc, LinearEquiv, Tactic.Commutes, ForMathlib.Filter
FAILED (3 root failures, 26 errors, 0 bad-import):
  ClassicalInfo/Prob.lean            12 errors, first L265 "unsolved goals ⊢ to_U ↑(mkT ⋯) = to_U x₂"
  QuantumInfo/ForMathlib/Matrix.lean  4 errors, first L272 "Function expected at dotProduct_mulVec_zero_iff hA"
  QuantumInfo/ForMathlib/SionMinimax 10 errors, first L151 "Tactic `rfl` failed: Max.max (f x) (g x) = ⨆ i, ..."
NOT CHECKED (blocked downstream): 52 - 12 = 40 closure modules (every module importing Prob, Matrix or SionMinimax,
  which is everything from HermitianMat.* upward incl. MState, CPTPMap.*, Entropy.*, POVM, Qubit.Basic, Ensemble, Entanglement).
Deprecation warnings in compiled/attempted files: 30 (setOf->Set.ofPred family 14, if_pos/if_neg/dif_pos/if_true/ite_cond_eq_false 6,
  Finset.sum_nonneg' 2, module deprecations 3, mul_le_one₀, Set.range_restrict, continuousOn_iff_continuous_restrict, peel, push_neg).

### Pass-1 error classification (from reading each message + source)
- Prob L400,443,446,465,486,506,415,418,455 (9): Mathlib NNReal redesign — v4.35 has `NNReal.mk` and `@[coe] NNReal.toReal`
  (Mathlib/Basic/NNReal/Defs.lean: "use NNReal.mk instead of the anonymous constructor ⟨_, _⟩ to avoid abuse of the defeq
  between ℝ≥0 and {r // 0 ≤ r}"); fork writes ⟨-Real.log p, _⟩ : ℝ≥0, now "not type-correct under `implicit` transparency".
  => class: transparency/defeq (Mathlib-side API change exposing defeq abuse).
- Prob L265,301,344 (3): `simp [mix, mix_ab]` / `simp only [to_U_of_mkT]` no longer fire on `to_U ↑(mkT ⋯)` => simp-set / simp matching change (likely coercion form of `.1`).
- Matrix L272: `PosSemidef.dotProduct_mulVec_zero_iff hA x` — x became implicit => renamed/re-signatured lemma.
- Matrix L322 (+L321 cascade): `Matrix.isHermitian_iff_isSymmetric` gone (no deprecation alias); successor
  `Matrix.isSymmetric_toEuclideanLin_iff` (reversed iff) => renamed lemma.
- Matrix L1429: `case e'_2 => rfl` (a 4.31-era fix) — only `e'_3` exists now => convert goal numbering change (instance path / defeq).
- SionMinimax L151-154 (4): the 4.31-era `· rfl` bullet after `convert lowerSemicontinuousOn_ciSup` now hits the wrong goal => convert goal count/order change.
- SionMinimax L234(x2),263,729,741,759 (6): `setOf` deprecated for `Set.ofPred`; grind/simp no longer see through `x ∈ setOf p`
  (grind trace shows `x ∈ setOf p` stuck, E-matching on `Set.ofPred_false`) => renamed Mathlib API + simp-set change.

## Step 3b: sorry-mask passes (MEASUREMENT DEVICE, not a fix)
Pass 1 stops at 3 root failures, leaving 40/52 closure modules unchecked (incl. all 4 modules of interest).
Lean writes no .olean for a module with errors (Lean/Elab/Frontend.lean: `if hasErrors then return none` before writeModule),
so the only way to elaborate downstream modules is to make upstream modules error-free. Device used:
- scratchpad/sorrymask.py: for each positional error, find the enclosing top-level decl; if it is a theorem/lemma/example,
  replace its proof body by `by sorry` (statement unchanged => downstream sees the same constant type).
- defs/instances: only Prop-valued fields / proof sub-terms masked by hand (data unchanged), marked `-- PROBE MASK`.
  Isometry: `(isHermitian_iff_isSymmetric.mp hA)` proof args of defs -> `(by have := hA; exact sorry)` so the def still
  captures the section variable hA (otherwise its arity changes and downstream calls break spuriously).
- Each pass reports a module's errors as they appear with all upstream failures masked. Counts are therefore
  "errors visible on first elaboration under masked upstream" — an approximation (masked theorems cannot cascade further).
Patches: mask-round1.patch, mask-round2.cumulative.patch; final cumulative diff saved at the end.

Pass 2 (build2.log, 46 s): new failures Distribution 6, HermitianMat.Basic 7, Isometry 16, Majorization 10 (39 errors)
Pass 3 (build3.log): ClassicalInfo.Entropy 4, HermitianMat.Reindex 3
Pass 4: HermitianMat.Trace 1.  Pass 5: HermitianMat.Order 10.  Pass 6: HermitianMat.Inner 1 (Inner compile 164-278 s).
Pass 7: HermitianMat.CFC 1 (`unfold Set.restrict` — Set.restrict renamed Set.domRestrict).
Pass 8-12: HermitianMat.Schatten — IMPORT-LEVEL failure, not elaboration:
  "import Mathlib.Analysis.Normed.Algebra.Logarithm failed, environment already contains 'Commute.log_left' from
   QuantumInfo.ForMathlib.HermitianMat.LogExp". Mathlib v4.35 now has Commute.log_left/log_right (Banach-algebra log);
  the fork's HermitianMat-specific `_root_.Commute.log_left/log_right` (LogExp.lean:105,110) collide once a module imports
  both (Schatten via Majorization's `import Mathlib`). Name used nowhere else (only via aesop rule set Commutes).
  => import-level fix applied (allowed class): renamed to `Commute.hermitianMat_log_left/right`. Class: upstreamed-name clash.
Fork already carries 42 x `set_option backward.isDefEq.respectTransparency false` in 27 files (4.31-era escape hatch).

## Diagnostics: which Lean change causes the dominant error family? (diag/Diag1.lean, diag/Diag2.lean; `lake env lean`)
Original (pre-mask) proofs re-run as `example`s against the masked build, with/without backward options:
| site (original proof)                              | default | respectTransparency.types=false | respectTransparency=false | instanceSearchTypes=false |
|---|---|---|---|---|
| HermitianMat.conj_zero `simp [conj_apply]`         | FAIL | ok | ok | FAIL |
| HermitianMat.trace_reindex `simp [reindex, ...]`   | FAIL | ok | ok | – |
| Prob.negLog_ne_top `simpa [negLog] using! ...`     | FAIL | ok | ok | – |
| Prob.negLog_eq_top_iff `simp [negLog]`             | FAIL | ok | – | – |
| Mixable.mix_zero `simp [mix, mix_ab]`              | FAIL | ok | ok | – |
| SionMinimax LowerSemicontinuousOn.max (as is)      | FAIL | FAIL | – | FAIL |
| ...max with the 4.31-era `· rfl` bullet deleted    | ok  |
=> The "↑⟨x, h⟩ / ↑{ toFun := … } not reduced by simp", "not type-correct under `implicit` transparency",
   NNReal ⟨_,_⟩, Mixable.mkT families are Lean v4.33.0 #13895 (`backward.isDefEq.respectTransparency.types` now
   default true), NOT #14624 (instanceSearchTypes=false does not help).
=> The convert `· rfl` / `case e'_2 => rfl` failures are 4.31-era workarounds that are now stale: the extra
   instance-congruence goal is no longer produced (removing the bullet makes the original proof go through).

## Masked run complete (build1..build24; build17-40 of a broken first attempt set aside in discarded-cptp-loop/)
Incident: sorrymask.py first took the `:=` of a `let` inside a theorem STATEMENT (CPTP.purify_isometry_condition)
as the body start, producing a parse error; the loop then masked one more declaration per pass. Detected at pass 40;
CPTP.lean restored from git, tool fixed (skip `:=` after let/have/set/obtain), loop got guards (parse error / repeated
errors stop it). Logs of that attempt are excluded from all counts.
Further manual/import-level steps: POVM.measurementMap `cp` field masked; Relative.lean: `@[gcongr]` removed from
sandwichedRelRentropy_congr / qRelEntropy_heq_congr (attribute-validation errors, not proof errors);
Entanglement.EoF well-definedness proof argument masked.
Pass 24: `lake build <9 roots>` exit 0 => all 52 closure modules elaborate with masks.
Aggregate (scratchpad/aggregate.py -> errors-aggregate.json): 148 errors in 25 modules (24 elaboration + Schatten import clash);
27 of 52 closure modules compile with zero errors on first try (given masked upstream).
Per module (errors; pass first reached):
  Prob 12 (p1) | SionMinimax 10 (p1) | Matrix 4 (p1) | Distribution 6 (p2) | Isometry 16 (p2) | HermitianMat.Basic 7 (p2)
  Majorization 10 (p2) | ClassicalInfo.Entropy 4 (p3) | Reindex 3 (p3) | Trace 1 (p4) | Order 10 (p5) | Inner 1 (p6)
  CFC 1 (p7) | Schatten 1 import-clash (p8) + 1 (p13) | MState 6 (p14) | Ensemble 1 (p15) | MatrixMap 7 (p15)
  CPTP 4 (p16) | Dual 2 (p16) | POVM 2 (p17) | VonNeumann 1 (p17) | Qubit.Basic 1 (p17) | Entropy.Relative 29 (p18)
  Entropy.DPI 6 (p21) | Entanglement 2 (p22)
Clean on first compile (27): Tactic.Commutes(.Attribute), ContinuousSup, ContinuousLinearMap, IsMaximalSelfAdjoint, NegMulLog,
  Misc, LinearEquiv, Filter, Minimax, ClassicalInfo.Distribution? NO (6) ... see errors-aggregate.json for the exact list.
Deprecation warnings (each module's first compile, 52 modules): 93 — top: Set.mem_setOf_eq 15, continuousOn_iff_continuous_restrict 9,
  if_neg 8, push_neg 7, Submodule.orthogonalProjection 7, Finset.sum_nonneg' 5, LinearMapClass.linearMap 5, tendsto_finset_sum 5,
  dif_pos 4, if_true 3, setOf 3, LinearMap.coe_coe 2, 5 deprecated module imports, ... (floor: errors can cut elaboration short).

## Second measurement: same procedure with the 4.33 escape hatch set package-wide (clone ./qi-opt)
./qi-opt = fresh clone of main 38b8b753f, same toolchain/manifest, .lake/packages symlinked to ./qi/.lake/packages
(Mathlib unchanged, `lake build --no-build Mathlib` up-to-date), lakefile.lean:
  `package «quantumInfo» where leanOptions := #[⟨`backward.isDefEq.respectTransparency.types, false⟩]`
plus the same LogExp rename (import-level). Logs opt1..opt17.log; masks qi-opt.masks.patch. Pass 17 GREEN.
Result: 96 errors in 19 modules (vs 148 in 25). Matching by (file, original line, message):
  - every one of the 96 also occurs in the default run (0 new errors caused by the option);
  - 52 default-run errors vanish = 51 #13895 transparency errors + the Schatten import clash (pre-fixed in qi-opt).
  Modules that become clean with the option: Prob 12->0, Distribution 6->0, ClassicalInfo.Entropy 4->0, Reindex 3->0,
  Trace 1->0, CPTP 4->0; partial: HermitianMat.Basic 7->1, Majorization 10->4, Order 10->6, MatrixMap 7->3, SionMinimax 10->9.
  Unchanged: Relative 29, Isometry 16, MState 6, DPI 6, Matrix 4, POVM 2, Dual 2, Entanglement 2, and the 1-error modules.

## Relative.lean diagnosis (diag/rel/E0,E2; original file elaborated with `lake env lean` against the masked build)
E0 original: 29 errors. File already has `set_option backward.isDefEq.respectTransparency false` (line 9) -> the 4.31
global escape hatch is already on. E2 = all 67 `simpa ... using` -> `using!`: 29 -> 20 (9 fixed, 0 new).
Remaining 20: ~16 `convert`/positional goal-shape (case e'_N unsolved, "No goals", Or.inl/Or.inr type mismatch, bare
metavariable goals incl. "`Type ?u` is not a fun_prop goal"), 2 `@[gcongr]` validation ("Please use @[gcongr only]"),
2 EuclideanSpace.ofLp_single rename (+1 dependent). These are exactly the 4.31 patterns of LEAN-4.31-MIGRATION.md.
git log: Relative.lean last touched c8777af (4.30 bump, 2026-04-10); POVM.lean e623374 (2026-03-16); Qubit/Basic.lean
e9fa3eb (2026-02-26); DPI.lean 1ba3b10 (4.29 bump); Entanglement.lean c8777af. None was touched by the 4.31/4.32 port.

## Classification of all 148 errors (errors-classified.json; heuristics + diag runs + reading; "green at 4.32.2" per the
## migration doc's own table, not re-measured — no v4.32.2 toolchain is installed here)
| class | all | in modules green at 4.32.2 (new at 4.33-4.35) | broken at 4.32.2 (Relative/POVM/Qubit/Ensemble) | never elaborated at 4.31/4.32 (DPI, Entanglement) |
|---|---|---|---|---|
| transparency/defeq: Lean 4.33 #13895 (`respectTransparency.types`; vanishes with the option) | 51 | 51 | 0 | 0 |
| renamed/removed/re-signatured Mathlib lemma or tactic (+cascade) | 36 | 34 | 2 | 0 |
| `convert`/positional goal shape (4.31-style; incl. 4.31 workarounds now stale) | 31 | 8 | 17 | 6 |
| other (positivity, ext, simp-set, unfold, NNReal API, internal mvar) | 13 | 8 | 3 | 2 |
| `simpa … using` (4.31: needs `using!`) | 9 | 0 | 9 | 0 |
| Mathlib `setOf` -> `Set.ofPred` (grind/simp stop seeing through) | 5 | 5 | 0 | 0 |
| `@[gcongr]` validation (needs `@[gcongr only]`) | 2 | 0 | 2 | 0 |
| upstreamed-name clash (Commute.log_left/right) — import-level | 1 | 1 | 0 | 0 |
| total | 148 | 108* | 33 | 8 |   (*107 elaboration + 1 import clash)
Instance-search #14624: 0 identified (instanceSearchTypes=false did not fix any probed site; no "failed to synthesize").
Decidable redefinition #8309: 0 identified. do-elaborator (4.32): 0 identified.
Distinct API renames behind the 34 "new" rename errors: Matrix.isHermitian_iff_isSymmetric (gone; successor
isSymmetric_toEuclideanLin_iff, reversed), Matrix.ofLp_toEuclideanLin_apply, toEuclideanLin_apply, EuclideanSpace.ofLp_single,
IsSelfAdjoint.spectrum_nonempty, Set.restrict (-> Set.domRestrict; `unfold` fails), PosSemidef.dotProduct_mulVec_zero_iff
(vector argument now implicit), Finset.prod_le_prod (signature), tactic linear_combination' (removed).

## Failing declarations ("error sites") — counted from the mask diffs
default run: 96 failing declarations (+2 gcongr attributes, +1 import-level rename covering 2 decls); with escape hatch: 56.
Of the 56: 21 in Relative(17)/POVM(2)/Qubit.Basic(1)/Ensemble(1), 5 in DPI(3)/Entanglement(2), 30 in modules green at 4.32.2.
(Relative mask diff shows 19 masks; 2 are spurious — gcongr error lines sit on attribute lines and the tool masked the
preceding declaration. Statements unchanged, so downstream measurement unaffected.)

## The four modules known broken at v4.32.2 — status at v4.35.0
Entropy.Relative: STILL BROKEN, 29 errors (doc: 40 at v4.32.2). POVM: STILL BROKEN, 2 (doc: 2). Qubit.Basic: STILL BROKEN, 1 (doc: 1).
Ensemble: STILL BROKEN, 1 (doc: 1). None of their errors is touched by the 4.33 escape hatch. Same counts for POVM/Qubit/Ensemble
suggests the same errors (inference — not compared against a v4.32.2 build).
Also: DPI (6) and Entanglement (2) were never elaborated at 4.31/4.32 (blocked behind Relative), so the doc's
"56 errors in 5 files" understated the debt: it counted root files only.
PhysProof context: PhysProof started importing POVM, Qubit.Basic, Entanglement and CPTPMap.Unbundled on 2026-10-09..17
(GridBellGate, HOMMeasurementBridge, LocalEntropyChange, PageWoottersTwoTimeInstrument, FiniteEnsembleWitness),
after the doc was written, so fork main 38b8b753f would not have built PhysProof's current closure even at v4.32.2.

## Step 5: pinned c5b75059d (4.30 state) built against v4.35.0 without import fixes (lean435-trial/physproof-build.pass1-partial.log, read-only)
52 fork modules in PhysProof's closure appear: 7 compiled OK (Commutes, Commutes.Attribute, ContinuousSup, ContinuousLinearMap,
LinearEquiv, Filter, NegMulLog); 2 elaboration failures: ClassicalInfo.Prob 15 errors (first L92 "`zero_le` is not a field of
structure LinearOrderedCommMonoidWithZero" + L87 "Fields missing: isBot_zero" — the 4.31 rename; then the NNReal/mkT
families seen above), ForMathlib.Misc 2 ("Type mismatch: After simplification" = 4.31 simpa); 2 root bad imports of deleted
Mathlib modules: IsMaximalSelfAdjoint -> 'Mathlib.Analysis.Matrix' (deleted at 4.31; successor Mathlib.Analysis.Matrix.Normed),
SionMinimax -> 'Mathlib.Topology.Semicontinuous' (split at 4.32 into Mathlib.Topology.Semicontinuity.*); 35 more modules fail
only by bad-import cascade; 6 never compiled (blocked). Total 90 fork error lines, 17 non-cascade. Fork main 38b8b753f has
already fixed all of these (its pass 1 has 0 bad imports; Misc compiles; Prob's zero_le/isBot_zero errors are gone).

## Step 6: ESTIMATE of the fork port remaining, 38b8b753f -> Lean/Mathlib v4.35.0, PhysProof's 9-root closure (52 modules)
(Estimate. Error lines measured under sorry-masks are a floor per declaration: fixing a masked proof can expose later
failures inside the same proof. Declaration counts are firmer than error-line counts.)
- Import level: 0 bad imports (static check + pass 1). 1 name clash (rename LogExp's Commute.log_left/right). Minutes.
- 93 deprecation warnings (non-blocking).
- Route A, escape hatch `backward.isDefEq.respectTransparency.types false` package-wide (as Mathlib does per declaration):
  96 errors in 56 failing declarations in 19 modules remain.
    * 26 decls / 41 errors in modules already broken (Relative 17/29, POVM 2/2, Qubit.Basic 1/1, Ensemble 1/1) or never
      elaborated (DPI 3/6, Entanglement 2/2) at 4.32.2 — 4.31-pattern debt: 9 `using!` one-token fixes, ~23 `convert`
      re-dispatch (`<;> rfl` / `case`), 2 `@[gcongr only]`, 2 rename sites, a few others.
    * 30 decls / 55 errors new in modules that were green at 4.32.2: 34 errors from 9 distinct Mathlib renames/re-signatures
      (Isometry's 16 collapse to ~3 edits), 5 setOf->Set.ofPred (SionMinimax), 8 convert-shape (4 of them = delete a stale
      4.31 `· rfl` bullet, verified in diag/Diag2), 8 other (positivity, ext, LinearMapClass.linearMap simp, unfold, NNReal API).
  Effort guess: ~1-2 focused days (the 4.31+4.32 arc on a comparable error volume took ~2 days per the fork's commit dates,
  and SSA went 27 -> 0 in five build cycles).
- Route B, without the escape hatch: add 51 errors in 40 decls in 12 modules (Prob 12, Distribution 6, HM.Basic 6, Majorization 6,
  ClassicalInfo.Entropy 4, CPTP 4, Order 4, MatrixMap 4, Reindex 3, Trace 1, SionMinimax 1) — per-site reasoning about
  anonymous-constructor / Matrix-as-function / NNReal ⟨_,_⟩ defeq abuse, or per-declaration `set_option … in`.
  Effort guess: +1-2 days.
- The 4 modules broken at v4.32.2 are all still broken (Relative 29, POVM 2, Qubit.Basic 1, Ensemble 1), and PhysProof's
  current closure needs all four (directly POVM, Qubit.Basic; via Entanglement -> Ensemble, Entropy -> Relative, DPI).

## Incidental observation (not used)
While checking for an installed v4.32.2 toolchain I listed /home/mischa/projects/Lean-QuantumInfo and read its HEAD commit
(38b8b753f) and lean-toolchain: it says leanprover/lean4:v4.33.0-rc2 (uncommitted). Someone may be mid-port; worth
coordinating before starting Route A/B. Nothing else there was read or used; nothing was written there.
