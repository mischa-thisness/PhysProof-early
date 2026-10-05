# UNIT H — HONESTY AUDIT of the Mac line's new Lean (REPORT, append-only checkpoint file)

Refs: BASE=93871365e  OURS=main=fa82c1040  THEIRS=sourcehut/main=bcf4c0c76  CODEX=d9a7e1e9b
Unit dir: /home/mischa/projects/.physproof-merge-s913/META/s913-mac-merge/understand/H/
Source snapshots (git show, read-only copies): H/src/{base,ours,theirs,codex}/

## 0. Setup (MEASURED)
- THEIRS Lean diff vs BASE: 10 files, +2132/-352 (git diff --stat 93871365e bcf4c0c76 -- PhysProof PhysProof.lean).
- OURS Lean diff vs BASE: 12 files, +4160/-217.
- CODEX (b5dbc9c23..d9a7e1e9b) Lean diff: BorelGradeCalculus.lean (+108), PhysProof.lean (+1), plus META/session-912-continuation/StrongBoundedConvergenceControls.lean.

## 1. Retirement census: new axioms / new sorrys on THEIRS (MEASURED)

Command: `git diff 93871365e bcf4c0c76 -- PhysProof PhysProof.lean | grep -nE '^\+\s*(private |protected |noncomputable |@\[..\]\s*)*axiom\b'` -> **0 lines**.
Command: same diff, `grep -nE '^\+.*\bsorry\b'` -> **0 lines** (no added line anywhere under PhysProof/ contains the token `sorry`, not even in a comment).
Command: same diff, `grep -nE '^\+.*\b(native_decide|unsafe|implemented_by|csimp|admit|sorryAx|opaque|partial def|extern|ofReduceBool|trustCompiler)\b'` -> **0 lines**.
Tree-wide declaration census (`git grep -hE '^\s*...axiom\s+\S+' REF -- 'PhysProof/*.lean' PhysProof.lean`, names sorted, `comm`):
- THEIRS minus BASE: **(none)**.
- BASE minus THEIRS: `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `stones_theorem_bijection_nontrivial_axiom` (+ two docstring-prose false positives "becomes"/"with" = lines of deleted docstrings beginning with the word axiom).
- OURS minus BASE: (none; one prose false positive "has"). BASE minus OURS: the same two axioms.
- CODEX minus BASE: (none; prose "would"). BASE minus CODEX: `mathlib_debt_spectralMeasure_vanishes_off_spectrum` only (CODEX forks from b5dbc9c23, before the Mac Stone work).
Raw counts of axiom-declaration lines: BASE 232, THEIRS 228, OURS 229, CODEX 230 (difference from the name census is prose lines).
**Verdict: THEIRS moved no weight to any new axiom or sorry. Both seats retire exactly the same two axioms.**

## 2. Stone retirement — statement identity (MEASURED)

- BASE `93871365e:PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean` l.2950-2953:
  `axiom stones_theorem_bijection_nontrivial_axiom {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (_hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H _hH`
- THEIRS l.3271-3274: `theorem stones_theorem_bijection_nontrivial_axiom {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] (_hH : ¬ Subsingleton H) : StonesBijectionNontrivialProperty H _hH := by ...` — same binders, same conclusion.
- OURS l.3723-3726: identical signature text.
- `def StonesBijectionNontrivialProperty` (BASE l.2852, THEIRS l.3246, OURS l.2878): extracted block md5 `8d5fa13d15790bdda625d2805b6dccca` on all three (byte-identical). `structure StronglyContUnitaryGroup` and `def generator` blocks: md5 identical on all three.
- Name-preserving theorem, SAME statement as the BASE axiom, on both seats. Statement strength comparison between seats is therefore MOOT for this axiom (identical Prop).
- THEIRS' proof body (l.3275-3288): `F G := ⟨G.generator, stones_theorem_reverse G⟩`, injective by `generator_injective`, surjective by `stones_theorem_forward_nativeBorel`, `Ψ := Equiv.ofBijective F hF`, witness `Ψ.symm`. Not conditional-form, not axiom-discharged: the body calls no axiom and takes no hypothesis but `¬ Subsingleton H`.
- Difference in WITNESS (not in statement): OURS' Φ is the explicit `stonesEquivB` (A ↦ e^{itA} via `stoneGroupB`), THEIRS' Φ is `(Equiv.ofBijective generator-map).symm` (choice-inverse). Same Prop; OURS' witness carries more definitional content. Keeping OURS' body loses nothing provable.

## 3. Spectral-support retirement — statement identity (MEASURED)

- BASE `PhysProof/Targets/ItFromBitBridge.lean` l.467-472: `axiom mathlib_debt_spectralMeasure_vanishes_off_spectrum {H} [..] (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b) (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) : ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero`
- THEIRS l.461-467: same text with `theorem ... := by exact E.proj_eq_zero_of_off_spectrum T hsa a b _hspec_empty`.
- OURS l.524-541: same signature text, body via `eq_unbOperatorB_of_spectralMeasure` + `BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet` + `proj_eq_zero_of_subset_of_toBorelPVM`.
- THEIRS changed NO definition underneath the statement: `git diff BASE THEIRS` of SpectralMeasure.lean / SpectralTheorem.lean is docstring-only (4 hunks, all inside `/-! -/` or `/-- -/` text); Spectrum.lean is untouched by THEIRS; BorelGradeCalculus.lean gains 3 theorems (also present on OURS with the same signature per decl-map `added_both_same_sig`) and one docstring sentence.
- Name-preserving theorem with the SAME statement as the BASE axiom on both seats -> strength comparison MOOT for this axiom too.
- THEIRS' body is a one-line call to a NEW theorem `SpectralMeasure.proj_eq_zero_of_off_spectrum` (BorelSpectralSupport.lean l.215-227), which is itself a 12-line proof from `BorelPVM.proj_Ioo_eq_zero_of_off_spectrum`, not an axiom: not the "axiom-discharged against itself" pattern of docs/AXIOM-DISCHARGE-PROTOCOL.md.
- OURS additionally proves the converse (`spectralMeasure_supportsSpectrum`, σ(T) ⊆ supp E); THEIRS does not. THEIRS is nowhere stronger on this axiom.

## 4. BorelGradeUnbounded.lean — the three "THEIRS-only" declarations (source read; probes below)

- `integrable_sq_of_bddAbove_clampIntegrals`: NOT new. It is BASE's StonesTheorem.lean l.1585 theorem moved down into THEIRS' BorelGradeUnbounded.lean l.789; diff of the extracted 80-line blocks BASE vs THEIRS = one 2-line `rw` change in the proof (`norm_sq_integralBoundedContinuous_eq_integral ...` -> `← scalarPVMMeasure_eq_toBorelPVM, ← norm_clampIntegral_apply_sq`), statement identical. OURS keeps the BASE block byte-identical in StonesTheorem.lean l.1610 (diff = empty) and adds its own `ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain` (BorelGradeUnbounded l.1095) for the downstream use. Under the hypothesis nothing is lost: the name `PhysProof.integrable_sq_of_bddAbove_clampIntegrals` survives in OURS' StonesTheorem with the same statement. Do NOT port THEIRS' copy (it would duplicate the name).
- `BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`: exists on BOTH seats under the same full name, in different files, with DIFFERENT EXPLICIT ARGUMENT ORDER.
  THEIRS BorelGradeUnbounded l.583: `(E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)`
  OURS StonesTheorem l.2949: `(E : BorelPVM H) (f g : ℝ → ℂ) (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) {x : H} (hx : x ∈ unbDomainB E f)`
  Conclusion identical on both: `‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 = ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x)`. Same hypotheses, same strength. Keep OURS; any ported Mac caller must be re-argumented (THEIRS calls it `E (g i) f (hg i) (hgb i) hf hx`; OURS' order is `E f (g i) hf (hg i) (hgb i) hx`).
- `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (THEIRS l.625): genuinely THEIRS-only. Hypothesis `hL2` is SCALAR L² convergence of symbols; conclusion is STRONG operator convergence at x. Not conditional-form (hypothesis and conclusion live in different spaces; the bridge is the isometry above). No boundedness or full-domain assumption on `f` (only `x ∈ unbDomainB E f`).

## 5. Probe P1 — BorelGradeUnbounded THEIRS-only L2 lemmas (MEASURED)

File `H/ports/H_port_P1_BGU.lean` = THEIRS BorelGradeUnbounded.lean l.580-640 verbatim (collision name suffixed `_mac`), importing only OURS' `BorelGradeUnbounded`. Run: `cd /home/mischa/projects/PhysProof && timeout 600 lake env lean -DmaxHeartbeats=500000 <file>` -> exit=0 (`H/ports/H_port_P1_BGU.out`):
- `norm_offDiagOpB_sub_unbOpB_sq_mac` depends on axioms: [propext, Classical.choice, Quot.sound]
- `offDiagOpB_tendsto_unbOpB_of_L2` depends on axioms: [propext, Classical.choice, Quot.sound]
- `assert_pure_kernel` on both: passed.
Note: both compile BELOW Stone (against OURS' BorelGradeUnbounded alone) — so `offDiagOpB_tendsto_unbOpB_of_L2` can be ported into OURS' BorelGradeUnbounded.lean only if the isometry it calls is also there; OURS keeps the isometry in StonesTheorem.lean (l.2949), so the port location for `offDiagOpB_tendsto_unbOpB_of_L2` is StonesTheorem.lean after OURS' l.2949-2988, with the call re-argumented (see section 4).

## 6. Probe P2 — BorelSpectralSupport.lean VERBATIM against OURS (MEASURED)

File `H/ports/H_port_P2_BorelSpectralSupport.lean` = THEIRS' 269-line file verbatim + appended `#print axioms`. exit=0 (`.out` next to it). All 7 declarations: `[propext, Classical.choice, Quot.sound]`; the file's own 7 `assert_pure_kernel` lines pass against OURS' oleans.
- `BorelPVM.proj_mem_unbDomainB_of_boundedOn`, `BorelPVM.unbOpB_proj_of_boundedOn`, `BorelPVM.local_band_shift_bound`, `BorelPVM.local_proj_zero_of_resolvent`, `BorelPVM.proj_eq_zero_of_local_bands`, `BorelPVM.proj_Ioo_eq_zero_of_off_spectrum`, `SpectralMeasure.proj_eq_zero_of_off_spectrum`.
- THEIRS' retirement body at the BASE statement (`PhysProof.HUnit.vanishes_off_spectrum_mac_route`, same binders as the axiom): `[propext, Classical.choice, Quot.sound]`.
Overlap with OURS (source read, statements compared):
  | THEIRS (BorelSpectralSupport) | OURS twin (BorelGradeUnbounded) | relation |
  |---|---|---|
  | `local_proj_zero_of_resolvent` (concl. `(E.proj band).toClm = 0`) | `exists_band_proj_zero_of_mem_resolventSet` l.1723 (concl. `E.proj band = OrthogonalProjection.zero`) | same theorem, conclusion in CLM form vs projection form |
  | `proj_eq_zero_of_local_bands` | `proj_Ioo_eq_zero_of_forall_band` l.1753 | same statement |
  | `proj_Ioo_eq_zero_of_off_spectrum` (hyp `∉ spectrum`) | `proj_Ioo_eq_zero_of_forall_mem_resolventSet` l.1779 (hyp `∈ resolventSet`) | same up to `spectrum = resolventSetᶜ` |
  | `local_band_shift_bound` | `norm_unbOpB_idℂ_sub_smul_le_of_band` | same role |
  | `proj_mem_unbDomainB_of_boundedOn`, `unbOpB_proj_of_boundedOn` | `proj_mem_unbDomainB_of_subset`, (none exact) | THEIRS' are for an arbitrary symbol bounded ON S — genuinely different, slightly more general helper lemmas |
  | `SpectralMeasure.proj_eq_zero_of_off_spectrum` | the retired theorem itself minus `_hab` | THEIRS-only convenience form (drops the unused `a < b`) |
  No full-name collision (decl-map: 7 added_theirs_only, 0 collisions) — the file can be carried verbatim as its own module; it is redundant with OURS §10 but nowhere weaker or dishonest.
THEIRS proves only supp(E) ⊆ σ(T). OURS additionally has the converse (`mem_resolventSet_of_proj_Ioo_eq_zero`, `mem_spectrum_unbOperatorB_idℂ_iff`). THEIRS is not stronger anywhere here.

## 7. Spectral-support CONTROLS re-run against OURS' oleans (MEASURED)

- `H/controls-run/H_spectral_Controls_verbatim.lean` (= THEIRS `META/spectral-support-retirement-2026-09-27/Controls.lean`, byte copy): exit=0. `number_gap_projection_zero`, `number_one_projection_nonzero`, `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `bit_implies_it_unconditional`: all `[propext, Classical.choice, Quot.sound]`; 3 `assert_pure_kernel` pass. NOTE this run exercises the retired NAME as OURS proves it (OURS' oleans). **CONTROL-OK (positive + boundary)**.
- `H/controls-run/H_spectral_Controls_macroute.lean` (THEIRS' file body inlined, target swapped to THEIRS' own route `HUnit.vanishes_off_spectrum_mac_route`): exit=0, same axiom lists. So THEIRS' proof instantiates on the genuinely unbounded number operator: every S ⊆ (0,1) has zero projection (VACUITY: hypotheses inhabited — `numberOperatorMax`, spectrum-free interval (0,1) proved by `number_gap_empty`), while `{1}` has NONZERO projection (`number_one_projection_nonzero`, proved independently of the target) — conclusion is not trivially true of this model.
- Same file, Dirac instance for the Borel-grade lemma: `HUnit_zero_mem_resolvent` (0 ∈ ρ(∫λ dδ_1) on ℂ, via OURS' converse lemma) then `HUnit_local_instance := local_proj_zero_of_resolvent (dirac 1) 0 ...` : pure kernel. Hypothesis of `local_proj_zero_of_resolvent` is inhabited on a nonzero space.
- Half-radius mutant `H/controls-run/H_spectral_HalfRadius_mutant.lean` (the runner's own substitution `≤ ε * ‖y‖` -> `≤ (ε / 2) * ‖y‖`, 3 sites: l.73, l.121, l.149): exit=1. First error `:123:2: error: Type mismatch  norm_offDiagOpB_apply_le_sharp ... has type ... ≤ ε * ‖y‖ but is expected to have type ... ≤ ε / 2 * ‖y‖`; the remaining 4 errors are `assert_pure_kernel failed ... [sorryAx]` cascades. No unknown identifier / import / syntax error. **CONTROL-OK: fails for the reason claimed** (the sharp bound gives exactly ε, not ε/2).
  Caveat (INFERRED): the mutant's FALSITY is not kernel-proved by THEIRS (nor here). On paper it is false: H=ℂ, E=δ_1, r=1/4, ε=1, x=1 gives ‖(A−r)y‖=3/4 > 1/2. By project standard (memory `feedback_disguise_test_is_the_worst_case`: "a strengthening mutant is a control only once proved false") this is a proof-sensitivity control, not a refutation control.

## 8. Landing controls (Unit0..3) re-run against OURS' oleans (MEASURED)

Byte copies of THEIRS' 8 committed fixtures in `H/controls-run/H_landing_Unit{0..3}_{positive,mutant}.lean` (+ `.out`). I did NOT run THEIRS' `run.py` (it rewrites the tracked fixture files; forbidden here) — I compiled the committed fixtures directly.
| fixture | exit | first error (mutants) | verdict |
|---|---|---|---|
| Unit0_positive (`inner_eq_offDiagIntegralB_of_diag` body) | 0 | — | CONTROL-OK |
| Unit0_mutant (state slots swapped) | 1 | `9:55 unsolved goals ⊢ inner ℂ x (A y) = inner ℂ y (A x)` | CONTROL-OK (genuine math residue) |
| Unit1_positive (`inner_unbOpB_self`) | 0 | — | CONTROL-OK |
| Unit1_mutant (negated integral) | 1 | `9:79 unsolved goals ⊢ ∫ f = -∫ f` | CONTROL-OK |
| Unit2_positive (`norm_unbOpB_sq`) | 0 | — | CONTROL-OK |
| Unit2_mutant (negated integral) | 1 | `16:2 Type mismatch ... nhds (∫‖f‖²) vs nhds (-∫‖f‖²)` | CONTROL-OK |
| Unit3_positive (`norm_clampId_sub_symTrunc_le`) | 0 | — | CONTROL-OK |
| Unit3_mutant (bound halved) | 1 | `16:4 Type mismatch norm_clampId_le_abs: ‖clampId N t‖ ≤ |t| vs ≤ |t| / 2` (plus a script-residue goal `0 ≤ |t|/2` at 10:2) | CONTROL-OK |
No unknown-identifier / import / syntax failure in any mutant. These four theorems are COMMON to both seats (decl-map `added_both_same_sig`); the positives show THEIRS' proof bodies compile against OURS' environment. Same caveat as §7: sensitivity controls, the mutants are not kernel-refuted (THEIRS' README says so itself: "they do not replace the library build or kernel-dependency guards").

## 9. Probe P3 — THEIRS' whole Stone chain ported onto OURS (MEASURED)

File `H/ports/H_port_P3_Stone.lean` (+ `.out`, exit=0). Contents, verbatim from THEIRS with ONLY these renames: `eq_of_generator_eq`->`eq_of_generator_eq_mac`, `generator_injective`->`generator_injective_mac` (collide with OURS), a copy of the module-private `exp_diff_quot_tendsto` as `exp_diff_quot_tendsto_H`, and THEIRS' proof body of the bijection under the name `stones_bijection_mac` at the BASE axiom's statement. Imports: OURS' `StonesTheorem` + `Mathlib.Analysis.InnerProductSpace.Calculus` (THEIRS added that import to StonesTheorem; OURS' StonesTheorem does not import it by name — the port needs it for `HasDerivAt.inner`).
`#print axioms` — every one is exactly `[propext, Classical.choice, Quot.sound]`:
`BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2`, `StronglyContUnitaryGroup.hasDerivAt_apply`, `.hasDerivAt_apply_generator`, `.eq_of_generator_eq_mac`, `.generator_injective_mac`, `.exists_generator_domain_eq_and_ne`, `.exists_full_domain_nonzero_generator`, `BorelPVM.expFun_norm`, `.expOp`, `.expOp_zero`, `.expOp_comp`, `.expOp_adjoint`, `.expOp_inner_preserving`, `.expOp_surjective`, `.expOp_strong_continuity`, `.unitaryGroup`, `.stoneQuotFun_L2`, `.unitaryGroup_quotient_eq`, `.unitaryGroup_quotient_tendsto`, `UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension`, `BorelPVM.unitaryGroup_generator`, `.mem_unitaryGroup_generator_domain`, `stones_theorem_forward_nativeBorel`, `stones_bijection_mac` (= THEIRS' proof of the retired axiom).
For reference in the same run: OURS' `stones_theorem_bijection_nontrivial_axiom` and OURS' `StronglyContUnitaryGroup.eq_of_generator_eq`: also the kernel three.
THEIRS' in-file `assert_pure_kernel` lines (unitaryGroup, unitaryGroup_generator, mem_unitaryGroup_generator_domain, stones_theorem_forward_nativeBorel) and its in-file examples (Dirac(1) generates idOp; Dirac(1) vs Dirac(-1) groups differ; "identify an arbitrary evolution on ℂ from its scalar generator") all compiled.
`#check` output: `eq_of_generator_eq_mac : (G K : StronglyContUnitaryGroup H), G.generator = K.generator → G = K` vs OURS `(G₁ G₂ ...), G₁.generator = G₂.generator → G₁ = G₂` — identical up to bound names; `generator_injective(_mac) : Function.Injective StronglyContUnitaryGroup.generator` — identical. So the decl-map's "added_both_diff_sig" for these two is a binder-name / elaboration-annotation difference only; strength comparison MOOT.
The private scalar-phase declarations (`scalarPhaseGroup`, `_quotient`, `_mem_domain`, `_generator_apply`, `_domain`, `_zero_ne_one`) compiled as part of the same file; they are `private` so `#print axioms` by name is not issued for them; the two public controls built on them are pure kernel, which bounds their closure.

## 10. Probe P3b — identity, identification, witness depth (MEASURED)

File `H/ports/H_port_P3b_Stone_appendix.lean` = P3 + appendix; exit=0, no error/warning/sorry line in the `.out`.
(i) Statement identity, checked by the elaborator with `example : type_of% @X := @Y`:
  - `eq_of_generator_eq` (OURS) ⇄ `eq_of_generator_eq_mac` (THEIRS): each inhabits the other's type.
  - `generator_injective` (OURS) ← `generator_injective_mac` (THEIRS).
  - `stones_theorem_bijection_nontrivial_axiom` (OURS' theorem at the BASE axiom statement) ⇄ `stones_bijection_mac` (THEIRS' proof): each inhabits the other's type.
  - THEIRS' `hasDerivAt_apply` inhabits the type of OURS' `hasDerivAt_orbit` — SAME statement under two names (a duplicate, not a collision).
  - THEIRS' isometry statement is proved by OURS' `norm_offDiagOpB_sub_unbOpB_sq E f g hf hg hgb hx` (argument order differs, content identical).
(ii) Identification of the two seats' objects: `expOp E t = stoneOpB E t := rfl` (definitionally the same operator); `unitaryGroup E = stoneGroupB E` proved via uniqueness + the two generator identifications; both pure kernel. If both names are carried into main they should be born identified by these two lemmas (exact text in the probe file, section (ii)).
(iii) Witness depth / no hidden boundedness: `unitaryGroup_number_generator` — for E = (diagPVM stdHilbertBasis (n ↦ n)).toBorelPVM, `(unitaryGroup E).generator = diagOpMax (n ↦ n)` AND `(unitaryGroup E).generator.domain ≠ ⊤` (pure kernel). THEIRS' generator theorem is exercised at a genuinely unbounded operator with a proper domain; it is not a bounded theorem in disguise.
(iv) Uniqueness used non-reflexively at that unbounded generator: any `G` with `G.generator = diagOpMax (n ↦ n)` equals THEIRS' spectral group (compiles).
(v) `stones_theorem_forward_nativeBorel` instantiated at the number operator (hypotheses inhabited: `diagOpMax_isSelfAdjoint_direct`).
(vi) `IsSelfAdjoint.eq_of_symmetric_extension` used with B := group generator, A := ∫λ dE (the non-reflexive use THEIRS makes of it).

## 11. Probe P4 — DiagonalRepresents.lean additions (MEASURED) + an IMPORT-CYCLE finding against the naive hypothesis

File `H/ports/H_port_P4_DiagonalRepresents.lean` (+`.out`, exit=0): THEIRS l.536-571 verbatim (collision renamed `_mac`).
- `PhysProof.diag_representsBW`: `[propext, Classical.choice, Quot.sound]`. `example : type_of% @PhysProof.diagOpMax_representsBW := @PhysProof.diag_representsBW` compiles => it is OURS' `diagOpMax_representsBW` (BorelGradeUnbounded.lean l.1343) under another name: a DUPLICATE.
- `PhysProof.diagOpMax_eq_unbOperatorB` (THEIRS, in DiagonalRepresents l.550): kernel three; `type_of%` check against OURS' same-named theorem (BorelGradeUnbounded l.1351) compiles => IDENTICAL statement, full-name COLLISION across files.
- THEIRS' unbounded control `example : RepresentsBW (diagOpMax (n ↦ n)) .. ∧ (diagOpMax (n ↦ n)).domain ≠ ⊤` compiles, also when rewritten with OURS' names only (last block of the probe). OURS' BorelGradeUnbounded has no such `domain ≠ ⊤` example for the diagonal model (grep `diagOpMax_natCast_domain_ne_top` in OURS BGU: 0 hits) => this example is the one genuinely THEIRS-only item here.
**Evidence against the hypothesis as literally stated (MEASURED in the merge worktree):** `git -C /home/mischa/projects/.physproof-merge-s913 status --short` shows `M  PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean` — NOT conflicted; git auto-merged it to THEIRS' blob `9eb889ce6` (stage 0), which contains `import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded` (l.131). OURS' BorelGradeUnbounded.lean imports DiagonalRepresents (OURS l.191). Taking OURS for the conflicted BorelGradeUnbounded while leaving the auto-merged DiagonalRepresents gives (1) an IMPORT CYCLE DiagonalRepresents -> BorelGradeUnbounded -> DiagonalRepresents and (2) `diagOpMax_eq_unbOperatorB` declared twice. The hypothesis must be extended: "OURS canonical" also for this NON-conflicted file — restore DiagonalRepresents.lean to OURS' (= BASE) content and port only the example.

## 12. CODEX strong-convergence theorem + controls (MEASURED)

- `H/ports/H_port_P5_codex_strong.lean`: CODEX `section StrongBoundedConvergence` (d9a7e1e9b BorelGradeCalculus.lean l.1892-1986) verbatim against OURS' BorelGradeCalculus: exit=0, `PhysProof.BorelPVM.offDiagOpB_tendsto_strong` depends on `[propext, Classical.choice, Quot.sound]`; both in-file examples (nonconstant gains (1/2)^n -> 0 on the state i; constant gain 1 with limit i) compile => hypotheses inhabited, sign of the conclusion pinned.
- Statement (from `#check`): `(E : BorelPVM H) {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ} (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C) (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C), (∀ t, Tendsto (fun n => g n t) atTop (nhds (G t))) → ∀ x, Tendsto (fun n => offDiagOpB E (g n) _ _ x) atTop (nhds (offDiagOpB E G hmG hbG x))`. Pointwise symbol convergence + uniform bound => strong (not norm) operator convergence. GENUINE; not conditional-form (hypothesis is scalar pointwise convergence).
- Exists on NEITHER OURS nor THEIRS: `git grep offDiagOpB_tendsto_strong` on fa82c1040 and bcf4c0c76 = 0 hits; `git merge-base --is-ancestor d9a7e1e9b bcf4c0c76` = no. Both OURS (BorelGradeCalculus l.2351) and THEIRS (l.2258) still carry the dashboard sentence "Only weak bounded convergence is proved, not strong." If only sourcehut/main is merged, this proved theorem is silently lost.
- Controls, rebuilt exactly as CODEX's `run-strong-convergence-controls.py` builds them (I did not run the script; it only writes to a temp dir, but I reproduced its extraction in my unit dir): `H/controls-run/H_codex_Positive.lean` exit=0 (incl. `assert_pure_kernel`); `H_codex_NegatedLimit_mutant.lean` exit=1 with exactly 2 errors: `:44:2: error: Type mismatch: After simplification, term hnorm ...‖T_{g b} x - -(T_G x)‖` (line 44 = the runner's computed expected line) and the `assert_pure_kernel ... [sorryAx]` cascade — matches the runner's `expected_failure` predicate; `H_codex_StrongBoundedConvergenceControls_verbatim.lean` exit=0 (both `assert_pure_kernel` pass).
- This mutant IS kernel-refuted: `strongBoundedConvergence_negated_limit_false` proves `¬ Tendsto (const i) (nhds (-i))` for the Dirac-at-0 PVM on ℂ, an instance of the mutated conclusion. **CONTROL-OK, and of the stronger (proved-false) kind.**

## 13. More measurements

- Private scalar-phase declarations (P3b, printed from inside the declaring file): `scalarPhaseGroup`, `_quotient`, `_mem_domain`, `_generator_apply`, `_domain`, `_zero_ne_one` — each `[propext, Classical.choice, Quot.sound]`. All 26 THEIRS-only StonesTheorem declarations are therefore MEASURED pure kernel against OURS.
- P6 (`H/ports/H_port_P6_ours_closures.lean`, exit=0): OURS' `stones_theorem_unconditional`, `stones_theorem_bijection_nontrivial_axiom`, `stonesEquivB`, `stonesEquivB_generator`, `BorelPVM.generator_stoneGroupB`, `BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`, `integrable_sq_of_bddAbove_clampIntegrals`, `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `bit_implies_it_unconditional`, `diagOpMax_eq_unbOperatorB`, `diagOpMax_representsBW`: all the kernel three.
- Half-radius mutant KERNEL-REFUTED by this unit: `H/controls-run/H_spectral_HalfRadius_refuted.lean`, `HUnit_half_radius_false : ¬ (∀ E r ε, 0 < ε → ∀ x, ‖A y − r y‖ ≤ (ε/2)‖y‖)` at H=ℂ, E=δ_1, r=0, ε=3/2, x=1; exit=0, kernel three, `assert_pure_kernel` passes. THEIRS' spectral mutant is now a proved-false control (the proof is ours, not the Mac line's).
- 57 declarations common to both seats (54 in BorelGradeUnbounded, 3 in BorelGradeCalculus; decl-map `added_both_same_sig`): my own extraction of each statement up to `:=`, whitespace-normalised, compared THEIRS vs OURS: 57/57 textually identical, 0 differ, 0 not located. (Textual identity MEASURED; kernel identity INFERRED from identical upstream definitions.) THEIRS is nowhere stronger under a shared name.
- Trust-affecting constructs added by THEIRS under PhysProof/ (`set_option`, `attribute`, `instance`, `macro`, `notation`, `elab`, `syntax`, `local`, `@[`, `exfalso`, `absurd`, `False.elim`, `True`): 0 code hits (5 prose hits on the words "local"/"instance" in docstrings). CODEX diff: 0 hits.
- `sorry` tokens in THEIRS' four in-scope files and CODEX's BorelGradeCalculus: all in comments/prose (listed by line in the session log); 0 in proof terms. `axiom` at line start in THEIRS' StonesTheorem: 1 hit, prose (l.1712 "axiom-free twin of ...").

## 14. Prose that asserts things (nothing in the build checks a docstring)

- OURS' StonesTheorem.lean l.1-169 is BYTE-IDENTICAL to BASE (`diff` of the first 169 lines BASE vs OURS = empty). It therefore still carries:
  (a) l.80-82 "The mass gap Δ > 0 directly controls the decay rate of correlations: ‖U(t)ψ - ψ_vac⟨ψ_vac, ψ⟩‖ decays like e^{-Δ|t|}" — FALSE as stated: U(t) is unitary, so that norm is constant in t. THEIRS corrected it (THEIRS l.84-89: "Real-time unitary evolution preserves norms ... Exponential suppression belongs to imaginary-time evolution ... This module proves the real-time Stone correspondence; it does not assert that imaginary-time bound."). A Mac FIX that OURS lacks.
  (b) l.11 `diffRationale` and l.165-167: "stones_theorem_unconditional closed s250 via case-split + the Mathlib-debt axiom stones_theorem_bijection_nontrivial_axiom ... an axiom-discharged result" — STALE on OURS since OURS' own s913 retirement (P6: pure kernel). l.11 also names `spectralGenerator_extends_unconditional` / `spectralGenerator_restriction_unconditional` / `stones_theorem_forward_unconditional`, which have 0 declarations in BASE, OURS and THEIRS (the live names carry `_borel_`). THEIRS rewrote both blocks (for its own names and "s914").
  Exact replacement texts (THEIRS' verbatim for (a); adapted to OURS' names, every named declaration grep-verified in OURS, for (b)): `H/actions/A1_*`, `A2_*`, `A3_*` (.old.txt occurs exactly once in OURS' file; .new.txt is the replacement).
- MathLibDebt.lean: THEIRS KEEPS the string `"mathlib_debt_spectralMeasure_vanishes_off_spectrum"` as a live element of `mathlibDebtItems : List String` (THEIRS l.751, comment "keep the registry identifier for tooling continuity"), so THEIRS' `mathlibDebtCount` (= `mathlibDebtItems.length`, OURS l.1153) still counts a proved theorem as debt. OURS removes the element (OURS l.766 `-- RETIRED s913: ...`). OURS is the accurate ledger; do not port THEIRS' kept element.
- THEIRS' docstrings for the retirements are candid about scope ("This proves supp(E) ⊆ σ(T) conditional on the given representation. It does not construct an all-sets measure"); no overclaim found in THEIRS' added Lean docstrings. `stones_theorem_forward_nativeBorel`'s docstring says "is the exact generator of its native Borel spectral evolution" while the statement is `∃ G, G.generator = A` (the witness is not named in the statement) — mild docstring>statement gap; OURS' `stonesEquivB_generator` states the explicit version.

## 15. Root guards (PhysProof.lean) — names that exist only if ported

THEIRS' root block (git diff BASE THEIRS -- PhysProof.lean) pins these names that OURS does not have: `PhysProof.diag_representsBW` (duplicate of OURS' `diagOpMax_representsBW` — re-point, do not port), `BorelPVM.local_proj_zero_of_resolvent`, `SpectralMeasure.proj_eq_zero_of_off_spectrum` (exist iff BorelSpectralSupport.lean is carried), `StronglyContUnitaryGroup.hasDerivAt_apply`, `.hasDerivAt_apply_generator`, `.exists_generator_domain_eq_and_ne`, `.exists_full_domain_nonzero_generator`, `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2`, `.unitaryGroup`, `.unitaryGroup_generator`, `.mem_unitaryGroup_generator_domain`, `UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension`, `stones_theorem_forward_nativeBorel` (exist iff the Stone port lands). A guard on a missing name fails the build closed ("unknown constant") — the right failure mode; the honesty risk is the opposite one, a resolver DELETING a guard to get green. Every THEIRS root guard should survive, re-pointed where the name changed.

## 16. What I could not check (UNCHECKABLE, with the blocker)

- THEIRS' own full builds (8,759 / 8,760 jobs), its root-module `assert_*` block in THEIRS' complete environment, `lake build` of the merged tree: no `lake build` in this phase. Everything here is `lake env lean` against OURS' oleans.
- THEIRS' declarations in THEIRS' own upstream environment: not compiled; I compiled them against OURS' versions of the upstream modules. For the 57 shared declarations the bridge is textual statement identity (§13).
- "On the parent revision both purity guards failed for exactly the axiom" (spectral README) and the 913m/914m RED-phase logs (`red-missing-theorem.log`, `/tmp/stone-borel-red.log`): need a build at a parent revision / files that live in the Mac's /tmp. The committed `probe-controls-failure.log` and `probe-typeclass-failure.log` are development failures (`Unknown identifier z`, stuck typeclass), not controls — they evidence nothing about the theorem and are not claimed to.
- THEIRS' runner scripts as scripts: `landing-controls/run.py` rewrites tracked fixtures (forbidden); `run-controls.py` and `run-strong-convergence-controls.py` read a source path that does not exist in the main checkout. I reproduced their substitutions by hand and compiled the results (§7, §8, §12).
- `make conditional-form`, `make axiom-discharge`, `make exfalso`, envcheck kernel replay: they write tracked report files / take the build lock. The conditional-form and circularity verdicts in the table are from reading each statement and body.
- Sessions 913m-915m added NO Lean control file under META/ besides the nine listed (MEASURED: `git diff --name-status BASE THEIRS -- META | grep '\.lean$'` = 8 landing fixtures + Controls.lean). 913m's "kernel-checked controls" are the in-source `exists_*` theorems and examples, re-run in P3.

## 17. VERDICT TABLE

Axioms column: K3 = exactly `[propext, Classical.choice, Quot.sound]`, MEASURED by `#print axioms` in the named probe compiled against OURS' oleans.

| declaration | THEIRS file | verdict | axioms | notes |
|---|---|---|---|---|
| BorelPVM.norm_offDiagOpB_sub_unbOpB_sq | BorelGradeUnbounded | GENUINE (duplicate of OURS) | K3 (P1) | same full name in OURS' StonesTheorem l.2949, argument order f g vs g f; identical conclusion. Keep OURS', do not port |
| BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2 | BorelGradeUnbounded | GENUINE | K3 (P1, P3) | THEIRS-only; scalar L² ⇒ strong convergence, any filter, unbounded target symbol; no hidden boundedness |
| integrable_sq_of_bddAbove_clampIntegrals | BorelGradeUnbounded (moved) | GENUINE (not new) | K3 (P6, OURS' copy) | BASE theorem moved; statement identical; OURS keeps it in StonesTheorem. Do not port |
| StronglyContUnitaryGroup.hasDerivAt_apply | StonesTheorem | GENUINE (duplicate statement) | K3 (P3) | same type as OURS' `hasDerivAt_orbit` (type_of% check, P3b) |
| StronglyContUnitaryGroup.hasDerivAt_apply_generator | StonesTheorem | GENUINE | K3 | THEIRS-only form (velocity as i·A(U(t)x)) |
| StronglyContUnitaryGroup.eq_of_generator_eq (THEIRS' version) | StonesTheorem | GENUINE | K3 | type identical to OURS' (both directions, P3b); different proof (overlap derivative vs norm of difference). No full-domain, no self-adjointness premise |
| StronglyContUnitaryGroup.generator_injective (THEIRS' version) | StonesTheorem | GENUINE | K3 | type identical to OURS' |
| scalarPhaseGroup (private def) + _quotient, _mem_domain, _generator_apply, _domain, _zero_ne_one (private) | StonesTheorem | GENUINE (control scaffolding) | K3 each (P3b) | phase groups e^{iat} on ℂ |
| StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne | StonesTheorem | CONTROL-OK | K3 | proves the weakening "equal generator DOMAINS ⇒ equal groups" FALSE (a=0 vs a=1 on ℂ). Headline does not use it |
| StronglyContUnitaryGroup.exists_full_domain_nonzero_generator | StonesTheorem | CONTROL-OK | K3 | inhabitation + sign convention (generator of e^{it} sends 1 to +1). Concrete witness, not ∃ over True. Headline does not use it; "full domain" is a property of the ℂ example, not a hypothesis of any theorem |
| BorelPVM.expFun_norm, expOp, expOp_zero, expOp_comp, expOp_adjoint, expOp_inner_preserving, expOp_surjective, expOp_strong_continuity | StonesTheorem | GENUINE (duplicates of OURS' stoneOpB_* family) | K3 each | `expOp E t = stoneOpB E t := rfl` (P3b) |
| BorelPVM.unitaryGroup | StonesTheorem | GENUINE (duplicate of OURS' stoneGroupB) | K3 | `unitaryGroup E = stoneGroupB E` proved (P3b) |
| BorelPVM.stoneQuotFun_L2 | StonesTheorem | GENUINE | K3 | OURS' `stoneQuotFun_L2_tendsto` is the more general (any μ) form |
| BorelPVM.unitaryGroup_quotient_eq, unitaryGroup_quotient_tendsto | StonesTheorem | GENUINE | K3 | twin: OURS' `tendsto_stoneGroupB_diffQuot` |
| UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension | StonesTheorem | GENUINE | K3 | THEIRS-only general lemma (self-adjoint ⇒ maximal symmetric); used non-reflexively |
| BorelPVM.unitaryGroup_generator | StonesTheorem | GENUINE | K3 | full operator equality incl. domain; instantiated at the number operator with domain ≠ ⊤ (P3b). Twin: OURS' `generator_stoneGroupB` (same RHS) |
| BorelPVM.mem_unitaryGroup_generator_domain | StonesTheorem | GENUINE | K3 | twin: OURS' `generator_stoneGroupB_domain` |
| stones_theorem_forward_nativeBorel | StonesTheorem | GENUINE | K3 | `∃ G, G.generator = A`; witness not named in the statement (OURS' `stonesEquivB_generator` is explicit) |
| stones_theorem_bijection_nontrivial_axiom (THEIRS' PROOF) | StonesTheorem | GENUINE retirement | K3 (`stones_bijection_mac`, P3) | statement = BASE axiom, byte-identical property def; body calls no axiom; Φ via Equiv.ofBijective (OURS' Φ explicit) |
| BorelPVM.proj_mem_unbDomainB_of_boundedOn | BorelSpectralSupport | GENUINE | K3 (P2) | THEIRS-only helper |
| BorelPVM.unbOpB_proj_of_boundedOn | BorelSpectralSupport | GENUINE | K3 | `hbs` is a bound-proof argument, not the conclusion |
| BorelPVM.local_band_shift_bound | BorelSpectralSupport | GENUINE | K3 | twin: OURS' `norm_unbOpB_idℂ_sub_smul_le_of_band` |
| BorelPVM.local_proj_zero_of_resolvent | BorelSpectralSupport | GENUINE | K3 | hypothesis inhabited (Dirac instance, §7); twin: OURS' `exists_band_proj_zero_of_mem_resolventSet` |
| BorelPVM.proj_eq_zero_of_local_bands | BorelSpectralSupport | GENUINE | K3 | local-to-global via measure support; twin: OURS' `proj_Ioo_eq_zero_of_forall_band` |
| BorelPVM.proj_Ioo_eq_zero_of_off_spectrum | BorelSpectralSupport | GENUINE | K3 | twin: OURS' `proj_Ioo_eq_zero_of_forall_mem_resolventSet` |
| SpectralMeasure.proj_eq_zero_of_off_spectrum | BorelSpectralSupport | GENUINE | K3 | the retired statement minus the unused `a < b` |
| mathlib_debt_spectralMeasure_vanishes_off_spectrum (THEIRS' PROOF) | ItFromBitBridge | GENUINE retirement | K3 (`vanishes_off_spectrum_mac_route`, P2) | statement = BASE axiom; instantiated on the number operator, `{1}` nonzero (controls) |
| diag_representsBW | DiagonalRepresents | GENUINE (duplicate) | K3 (P4) | = OURS' `diagOpMax_representsBW`; do not port |
| diagOpMax_eq_unbOperatorB | DiagonalRepresents | GENUINE (collision, identical statement) | K3 (P4) | OURS has it in BorelGradeUnbounded l.1351; THEIRS' file placement creates an import cycle with OURS |
| example: RepresentsBW ∧ domain ≠ ⊤ (number operator) | DiagonalRepresents | CONTROL-OK | compiles (P4) | THEIRS-only control; port into OURS' BGU with OURS' names |
| BorelPVM.offDiagOpB_tendsto_strong | CODEX BorelGradeCalculus | GENUINE | K3 (P5) | on NEITHER main line |
| landing-controls Unit0..3 positive (4) | META | CONTROL-OK | exit 0 | THEIRS' bodies of 4 shared theorems compile against OURS |
| landing-controls Unit0..3 mutant (4) | META | CONTROL-OK (sensitivity only) | exit 1, proof errors | fail for the claimed reason; falsity of mutants not kernel-proved |
| spectral Controls.lean | META | CONTROL-OK | K3 | positive + boundary `{1}` nonzero; re-run verbatim and through THEIRS' route |
| spectral half-radius mutant | META (generated) | CONTROL-OK | exit 1 at 123:2 type mismatch | now also kernel-refuted by H (`HUnit_half_radius_false`) |
| CODEX extracted positive / negated-limit mutant / concrete controls | META | CONTROL-OK | exit 0 / exit 1 at 44:2 / exit 0 | mutant is kernel-refuted by CODEX's own `negated_limit_false` |
| 913m probe-*-failure logs, red-missing-theorem.log | META | UNVERIFIED (not controls) | — | development / pre-implementation logs |

VACUOUS: none. CONDITIONAL-FORM: none. WEAKENED: none. CONTROL-BROKEN: none.

## 18. OVERALL VERDICT

**The Mac line's Lean additions are safe to carry into main as proved theorems.** Every declaration in scope compiles against OURS' environment with exactly the kernel three, with no sorry, no axiom, no native_decide / unsafe / implemented_by / csimp in the proof or its closure. Both retirements are name-preserving theorems at the BASE axiom's exact statement, with no weight moved to any new axiom or sorry anywhere under PhysProof/ (THEIRS adds 0 axioms, 0 sorry tokens). Where both seats proved the same thing under one name, the statements are identical; THEIRS is nowhere stronger, so keeping OURS' versions loses no strength.

Hypothesis verdict for unit H: **holds for mathematical content, fails in four places that matter for honesty**:
1. A cleanly auto-merged file is wrong: DiagonalRepresents.lean (THEIRS' blob, staged) + OURS' BorelGradeUnbounded = import cycle + a name declared twice. "OURS canonical" must cover it.
2. "Start from OURS' StonesTheorem.lean" keeps a FALSE physics sentence that THEIRS fixed and a header that is stale about OURS' own retirement (§14).
3. Ported Mac declarations that duplicate OURS under another name (`expOp`/`stoneOpB`, `unitaryGroup`/`stoneGroupB`, `hasDerivAt_apply`/`hasDerivAt_orbit`, `diag_representsBW`/`diagOpMax_representsBW`, the BorelSpectralSupport chain / OURS §10) would put two spellings of one object in the tree. If they are carried, they should be born identified (`H/actions/A4_identify_two_stone_groups.lean.txt`, compiled in P3b); the project's own s906 lesson is "the same operator built twice on lines that never met".
4. CODEX's `offDiagOpB_tendsto_strong` is on neither line; merging sourcehut/main alone loses it silently.

Caveats: (i) measured against OURS' oleans by `lake env lean`, not by a build of the merged tree; (ii) four of the six mutants (landing Unit0-3) are sensitivity controls whose falsity nobody kernel-proved; the CODEX mutant is refuted by CODEX's own control and the half-radius mutant by this unit — fine as evidence that the proofs depend on their conclusions, not as refutations; (iii) the legacy all-sets `SpectralMeasure` binder in the spectral retirement is inherited from the BASE axiom on both seats — the theorem says nothing for operators with no all-sets spectral measure, as before.
