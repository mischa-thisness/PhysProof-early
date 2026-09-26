# verify-kernel findings (KERNEL AND BUILD REALITY lens)

## F1 token scan (git diff HEAD~1 HEAD in worktree, commit 149d27f23)
- `git status --short` in worktree: clean (nothing uncommitted beyond 149d27f23).
- 7 files, +1680/-5. grep of ADDED lines for sorry|admit|^axiom|native_decide|opaque|implemented_by|extern|unsafe|csimp|ofReduceBool|debug.skipKernelTC|exfalso|macro|elab|syntax:
  only hits are prose (diffRationale lines mentioning "Zero axioms, zero sorry", and the ObjectivityBound comment naming the existing opaque axiom `bekenstein_constrains_causet_size`). No code token. PASS.

## F2 declaration enumeration (independent of builder)
- Parsed added `theorem|lemma|def|structure|...` lines from `git diff HEAD~1 HEAD -U0 -- '*.lean'`: 75 hits, minus 3 prose false positives ("had", "in", "the" from docstring lines beginning "theorem ...") = 72 names.
- Set-equal to the builder's `new_public_declarations` (72 names; `diff` of short names empty). List: probes/verify-kernel-diff-decls.clean.txt.
- Worktree oleans newer than sources (RegionCapacity.olean 18:56:30 > .lean 18:56:12; PhysProof.olean 18:56:57 > PhysProof.lean 18:55:37); commit 18:57:21.

## F3 axioms, own probe (probes/verify-kernel-axioms.lean + .out), `import PhysProof` (ROOT env), run in worktree, rc=0, 192s
- `#print axioms` on all 72 diff-enumerated names: 72/72 print exactly `[propext, Classical.choice, Quot.sound]`; 0 other lines; no error/sorry/ofReduceBool in output.
- Env walk over EVERY constant whose defining module is DirichletBox / DiagonalEnergy / RegionCapacity / DiagonalEntropy (whole module, incl. auto-generated): total=230 (RegionCapacity 139, DiagonalEnergy 16, DiagonalEntropy 39, DirichletBox 36); kinds thm 157, defn 61, induct 4, ctor 4, rec 4; ZERO axiomInfo, ZERO opaqueInfo; collectAxioms non-standard extras: 0 (`bad=0`).
- implemented_by / extern on any constant of the 3 new modules: none (`IMPLBY_EXTERN hits=[]`).
- Verdict: builder's "0 non-standard axioms, no native_decide" CONFIRMED independently (superset: 230 constants vs builder's 133).

## F4 root guard coverage vs PLAN.md §L5 (textual, PhysProof.lean in worktree)
- Root block: 20 `assert_no_sorry` + 20 `assert_pure_kernel`, identical name sets.
- PLAN L5 list -> covered: Wronskian lemma (`dirichlet_mode_wavenumber_ge` + `dirichlet_mode_quantized`), `energy_floor_diag`, `energyExp_diagonal`, `hBek_dualRail`, `hBek_singleRail`, four headlines (`dualRail_objectivity`, `dualRail_objectivity_record`, `singleRail_objectivity`, `singleRail_objectivity_uniform`), `singleRail_objectivity_corrected`, falsifiers (`singleRail_dilute_breaks`, `dualRail_leak_breaks`, `singleRail_leak_breaks`) + contrast `dualRail_dilute_holds`, disclosures (`dualRail_geometry_not_binding`, `singleRail_uniform_geometry_not_binding`). Plus extras (both `_casimir`, `hBek_singleRail_gibbs`). ALL PLAN L5 items present. PASS.
- `assert_pure_kernel` = `Lean.collectAxioms` (PhysProof/Util/AssertPureKernel.lean), i.e. transitive, so dependencies of guarded names are covered too (closure check in F6).

## F5 MUTATION CONTROL, dualRail headline (probes/verify-kernel-mutants.lean + .out, probes/verify-kernel-controls.lean + .out; worktree, import RegionCapacity)
- IMPORTANT CAVEAT on the suggested mutants: both orchestrator-suggested strengthenings are TRUE in this model, so they are NOT falsity controls:
  - C1_drop2_true (controls, PROVED, rc=0): `R_δ(1-δ)S ≤ bekensteinBound R (dualRailEnergy ρ c)` (factor 2 dropped) holds for every p, δ, c, ρ (via casBroadcastH_redundancy + hBek_dualRail + H ≤ log 2).
  - C2_R10_true (controls, PROVED, rc=0): `... ≤ 2 * bekensteinBound (R/10) (dualRailEnergy ρ c)` holds (margin 2π²/10 ≈ 1.97 > log 2 ≈ 0.69).
  - This is consistent with the builder's own disclosure `dualRail_geometry_not_binding`: the headline has a ≈28.5x margin (2π²/ln 2), so any strengthening by < 28.5x is still TRUE.
- Verbatim proof vs mutants (all must FAIL): mutants rc=1, exactly 6 errors, one per mutant:
  - M1_drop2 :18 `Type mismatch` (refine: `2 * bekensteinBound R ?E` vs `bekensteinBound R (dualRailEnergy ρ c)`). Shape check only (statement TRUE).
  - M2_R10 :32 `Type mismatch`. Shape check only (statement TRUE).
  - M3_R100 :46 `Type mismatch` — statement FALSE (below).
  - M3b_R100_radius (verbatim body but radius passed as R/100 so refine unifies) :67 `linarith failed` with residual `bekensteinBound (R/100) (dualRailEnergy ρ c) < N * H p` against `h1 : N*log 2 ≤ bekensteinBound R (dualRailEnergy ρ c)` — i.e. hBek_dualRail at R cannot supply hBek at R/100. The derivation is radius-specific, as it should be.
- GENUINELY FALSE mutant, kernel-checked: C3_R100_false (PROVED): at `chordDual R`, record state `diag uniformTwo`, δ=0, every N≥1: `¬ (R_0·S ≤ 2 * bekensteinBound (R/100) (dualRailEnergy …))` (RHS = 6π²N/100 ≈ 0.59N < N·log 2). C3_forall_false (PROVED): the universally quantified R/100 headline is FALSE. So the headline's conclusion is not trivially true: it is sensitive to the Bekenstein budget at a factor between 28.5x (C2 proves 10x is still true) and 100x.
- Joint satisfiability at the TIGHT geometry ℓ = 2R (hand-built `tightDual`, not the in-file chord), N=1, δ=0, arbitrary ρ: dualRail_objectivity fires (controls, rc=0). Premises are not vacuous.
- Verdict: headline proof is NOT a prove-anything term; the conclusion's truth is tied to the derived hBek. PASS, with the caveat that "drop the 2" / "R/10" are not falsity controls for this model.

## F6 singleRail_dilute_breaks depends on the dilute record (same probes)
- C4_uniform_holds (PROVED): at the UNIFORM record, same geometry (`chordSingle R`), δ=0, every N≥1, the conclusion that singleRail_dilute_breaks refutes at the dilute record HOLDS (via singleRail_objectivity_uniform). C4_neg_refuted (PROVED): its negation is refutable, so the uniform analogue of the refutation is NOT provable (kernel consistent).
- M5_uniform_verbatim (verbatim body at uniformTwo) FAILS :76 `rewrite failed` (dilute-specific rewrite has nothing to rewrite). M6_uniform_adapted (same chain with uniform lemmas substituted) FAILS at the closing arithmetic :120 `linarith failed`, residual goal `h : N * ((1-0) * log 2) ≤ 2*π²*N ⊢ False` — exactly the true inequality.
- Statement alignment: C5_alignment (PROVED) derives `¬ hreg` at the dilute record from `singleRail_dilute_breaks` + `singleRail_objectivity` (every other premise supplied: hN, H>0, δ-range, R>0, genuine SingleRail array); C5b the same for every N, R. So the refutation targets EXACTLY the regime theorem's conclusion, and hreg is the only premise that can fail there. hreg is load-bearing in the kernel's eyes, not just in prose. PASS.

## F7 guard transitive-closure coverage (controls run_cmd C6, closure over type + value with `value? (allowOpaque := true)`)
- From the 20 ROOT guard names, the dependency closure reaches 137 constants in the 4 modules. New theorem/witness decls NOT reached by any root guard: `DirichletEigenmode.quantized` (in-file assert_no_sorry only), `diagRealOp_apply` (rfl simp lemma), `casBroadcastSetupH_ρ_S` (rfl), `gibbs_correction_small`, `diluteDist_not_regime`.
- The last two carry stated claims (docstring "correction ≤ e^{-π²} ≈ 5.2e-5"; "regime hypothesis fails at t = 40") and have NO guard anywhere (grep: no in-file or root `assert_*` line, and no proof term uses them). Today they are pure (F3 #print axioms), but nothing in the build would catch future contamination. NIT.
- (Instrument note: first closure run reported 36 uncovered because `ConstantInfo.value?` returns none for theorems in Lean v4.30.0-rc1 unless `allowOpaque := true`; debug probe verify-kernel-closure-debug.lean shows `value?=false value?(opaque)=true` for hBek_dualRail. Fixed before recording.)

## F8 source re-elaboration (lake env lean -DmaxHeartbeats=500000, in worktree; probes/verify-kernel-reelab-*.out)
- DirichletBox, DiagonalEntropy, DiagonalEnergy, RegionCapacity: rc=0, 0 errors, 0 "declaration uses sorry", 0 warnings (lakefile style linters are not applied by `lake env lean`).
- ObjectivityBound rc=0 (1 pre-existing warning :165 push_neg deprecation, outside the diff hunk); BekensteinBound rc=0 (4 pre-existing unused-variable warnings :283/:329, outside the docstring hunk :154-162).
- ObjectivityBound / BekensteinBound diffs are comment/docstring-only (statement of objectivity_geometrically_bounded, incl. `hBek : (N : ℝ) * L ≤ bekensteinBound R E`, unchanged; `bekensteinBound R E := 2 * Real.pi * R * E` unchanged).
- Root PhysProof.lean: 40 new guard lines are live code (block/line comments stripped: 40 remain; no `#exit`); 3 imports live. Builder log full_build.out shows `Built` for all 5 changed modules + root; full_build2.out `Built RegionCapacity` + `Built PhysProof`, 0 error lines, `Build completed successfully (8758 jobs)`.
- NIT (model hygiene, not kernel): `DualRail.hab` (distinct modes) is consumed by no proof (grep: only the `hab :=` in chordDual); the bound would hold for a degenerate a = b carrier. Distinctness is modelling hygiene, as the plan intends, not load-bearing math.

## F9 leak control alignment (probes/verify-kernel-leak.lean, rc=0, no output)
- `leakDual R : DualRail (50R)` with ℓ = 100R (a GENUINE DualRail, hab proved) — `leak_is_dualRailEnergy` (rfl): dualRail_leak_breaks' raw energy sum IS `dualRailEnergy (diag uniform) leakDual`.
- `leak_holds_at_50R` (PROVED via dualRail_objectivity at radius 50R) and `leak_fails_at_R` (PROVED via dualRail_leak_breaks). Same carriers, same state, same record: the bound holds for the region they fit in and fails for radius R. So `hℓR : ℓ ≤ 2R` is load-bearing in the kernel, and the leak refutation targets exactly the headline's conclusion form.

## SUMMARY (lens: KERNEL AND BUILD REALITY)
- CONFIRMED: 0 sorry/admit/axiom/native_decide tokens added; 72/72 new decls [propext, Classical.choice, Quot.sound] in ROOT env; 230-constant env walk clean (no axiom/opaque/implemented_by/extern); all 6 changed .lean files re-elaborate from source with 0 errors; 40 root guards live and cover every PLAN §L5 item.
- Mutation controls: headline proof fails on all mutants; R/100 strengthening is kernel-proved FALSE; hreg / ℓ ≤ 2R are kernel-proved load-bearing (C5, F9); uniform analogue of the dilute refutation kernel-proved TRUE.
- CAVEAT for the orchestrator: "drop the factor 2" and "R -> R/10" are TRUE strengthenings here (C1, C2 proved; ~28.5x margin, consistent with dualRail_geometry_not_binding). Do not report them as falsity controls.
- NITS: diluteDist_not_regime and gibbs_correction_small carry prose claims but have no build guard anywhere; DualRail.hab is consumed by no proof (modelling hygiene only).
VERDICT: SOUND (nits only).
