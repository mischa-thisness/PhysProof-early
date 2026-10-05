# UNIT L1 — BorelGradeUnbounded / BorelGradeCalculus / DiagonalRepresents

Read-only analysis for the s913 Mac merge. Refs: BASE 93871365e, OURS fa82c1040, THEIRS bcf4c0c76,
CODEX d9a7e1e9b. P = PhysProof/Analysis/UnboundedOperator. All line numbers are in the blob at the
named ref (extracted copies under `src/{base,ours,theirs,codex}/` in this unit dir).
Each finding is tagged MEASURED (command run / probe compiled) or INFERRED.

## 0. File facts (MEASURED: `git show REF:P/F.lean | wc -l`, `git rev-parse`)

| file | BASE | OURS | THEIRS | CODEX |
|---|---|---|---|---|
| BorelGradeUnbounded.lean (BGU) | absent | 2564 (c14cc3bc0) | 1086 (ead30b243) | 1019 (26d8831dd) |
| BorelGradeCalculus.lean (BGC) | 2236 | 2361 | 2273 | 2379 |
| DiagonalRepresents.lean (DR) | 533 (979a15494) | 533 (979a15494, = BASE) | 571 (9eb889ce6) | 571 (= THEIRS) |
| StonesTheorem.lean | 3407 | 4240 | 3713 | 3261 |
| BorelSpectralSupport.lean | absent | absent | 269 | 269 (= THEIRS) |
| SpectralTheorem.lean | 1974 | 1988 | 1975 | 1975 (= THEIRS) |

Merge-worktree index state: BGU `AA`, BGC `UU`, DR `M ` (auto-merged = THEIRS' blob, since OURS = BASE),
BorelSpectralSupport `A ` (THEIRS' new file).

## 1. Common origin of BGU (MEASURED: `declchunks.py --cmp`, output `bgu-cmp.json`)

Method: comment-stripped, whitespace-normalised FULL declaration text (statement and body), keyed by
namespace-qualified name. Counts agree with decl-map.json: OURS 149 declarations, THEIRS 57, shared 54,
OURS-only 95, THEIRS-only 3.

* **52 of the 54 shared declarations are character-identical in statement AND body** (modulo comments
  and whitespace). The lead "identical signatures" is confirmed and strengthened to "identical proofs".
* **All 4 shared definitions are syntactically identical** (the important case):
  `BorelPVM.unbDomainB` (OURS 225-241 / THEIRS 41-57), `BorelPVM.unbOpB` (350-353 / 164-167),
  `BorelPVM.unbOperatorB` (547-555 / 350-360), `SpectralMeasure.ofBorelCalculus` (1302-1308 / 1034-1041).
  There is no shared structure / instance / abbrev. So `unbOperatorB` denotes the same term on both
  lines; nothing on the Mac line was proved about a different operator.
* **2 shared theorems differ in BODY only (same statement):**
  1. `BorelPVM.eq_unbOperatorB_of_representsBW` — THEIRS 367-400 proves it inline; OURS 645-655 is
     `obtain ⟨⟨hdom, -⟩, htie⟩ := hE; exact eq_unbOperatorB_of_dom_tie T E hdom htie`, the inline proof
     having been factored into the OURS-only, strictly more general `eq_unbOperatorB_of_dom_tie`
     (OURS 597-633, whose body is THEIRS' inline proof verbatim). No Mac content lost.
  2. `ProjectionValuedMeasure.mem_clampDomain_iff_integrable` — forward direction only:
     THEIRS 876-878 `have h := integrable_sq_of_bddAbove_clampIntegrals E x hx; rwa [← scalarPVMMeasure_eq_toBorelPVM] at h`;
     OURS 1129 `exact integrable_sq_of_mem_clampDomain E` (an OURS-only lemma, 1094-1123, proved from
     below-Stones lemmas). Reverse direction identical. No Mac content lost.
* The 3 THEIRS-only names: `BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` (THEIRS 583),
  `BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (THEIRS 625), `integrable_sq_of_bddAbove_clampIntegrals`
  (THEIRS 789). See §3.
* Non-declaration commands in THEIRS' BGU: `#check` ×2 and `assert_pure_kernel` ×20 (THEIRS 642-645,
  1049-1066). OURS has `assert_no_sorry` ×70 and `assert_pure_kernel` ×88 (OURS 2394-2552), a superset
  of THEIRS' guard list except for the three THEIRS-only names.

Verdict for item 1: the hypothesis "start from OURS' BGU" holds; OURS' BGU contains every shared
declaration with an identical statement, identical definitions, and proofs that are identical or a
refactoring through a more general OURS lemma.

## 2. Import lists and DAG (MEASURED: `grep '^import'` on each blob; `importdag.py`, outputs `dag-{ours,theirs,hybrid,codex}.txt`)

Direct PhysProof imports of the six modules (Mathlib imports omitted except where they differ):

| module | OURS (fa82c1040) | THEIRS (bcf4c0c76) |
|---|---|---|
| BGU | BorelGradeCalculus, SpectralUniqueness, SpectralTheorem, ClampedIntegral, **DiagonalRepresents**, Util.AssertPureKernel (+ Mathlib.Util.AssertNoSorry) — lines 187-193 | BorelGradeCalculus, SpectralUniqueness — lines 1-2 |
| BGC | BorelPVM, BoundedBorelIntegration, Util.AssertPureKernel (unchanged from BASE on both sides) | same |
| DR | DiagonalFunctionalCalculus, DiagonalOperatorMaximal, DiagonalMassGap, SpectralTheorem, ClampedIntegral (= BASE) | the same **+ BorelGradeUnbounded** (line 131) |
| StonesTheorem | SpectralTheorem, ClampedIntegral, BoundedBorelIntegration, **BorelGradeUnbounded** (line 176) | SpectralTheorem, **BorelGradeUnbounded** (176), ClampedIntegral, BoundedBorelIntegration, + `Mathlib.Analysis.InnerProductSpace.Calculus` (179) |
| BorelSpectralSupport | ABSENT | BorelGradeUnbounded, Spectrum, `Mathlib.MeasureTheory.Measure.Support` |
| SpectralTheorem | PVMIntegration, PVMMeasureIntegration, PVMBridge, ClampedIntegral, Util.* (import lines = BASE) | same |

DAG among the six (edges = transitive import):

    OURS:    StonesTheorem -> BGU -> {BGC, DR, SpectralTheorem};  DR -> SpectralTheorem            (acyclic)
    THEIRS:  StonesTheorem -> BGU;  DR -> BGU;  BorelSpectralSupport -> BGU;
             BGU -> BGC;  BGU -> SpectralTheorem (via SpectralUniqueness > BoundedTransformLift)   (acyclic)

**The two lines chose OPPOSITE directions for the BGU / DR edge**: OURS has BGU -> DR (the diagonal
identification lives in BGU §9), THEIRS has DR -> BGU (it lives at the end of DR).

**The tree "OURS for the conflicted files + THEIRS' DR and BorelSpectralSupport" HAS A CYCLE**
(`dag-hybrid.txt`, last line `CYCLE`): `BorelGradeUnbounded > DiagonalRepresents > BorelGradeUnbounded`.
This is the tree the worktree's index currently describes for DR (worktree DR is byte-identical to
THEIRS' blob 9eb889ce6: `diff` empty), so **the auto-merge of DiagonalRepresents.lean is WRONG and
must be reverted to OURS/BASE (blob 979a15494)**. This is evidence AGAINST accepting clean auto-merges
blindly, and FOR the hypothesis (OURS canonical + explicit ports).
BorelSpectralSupport -> BGU is not part of the cycle; with DR reverted the six are acyclic again
(BorelSpectralSupport -> BGU -> DR), so THEIRS' BorelSpectralSupport.lean can be imported in the merged
tree as far as the DAG is concerned (its content/duplication is another unit's question).

## 3. The three THEIRS-only BGU declarations

### 3.1 `PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` — verdict (a'), SAME NAME, SAME PROPOSITION, DIFFERENT BINDER ORDER
THEIRS BGU 583-587 (MEASURED):

    theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (g f : ℝ → ℂ) {C : ℝ}
        (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (hf : Measurable f)
        {x : H} (hx : x ∈ unbDomainB E f) :
        ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2 =
          ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x)

OURS StonesTheorem.lean 2949-2953 (same namespace `PhysProof.BorelPVM`, inside `section StonePortB`):

    theorem norm_offDiagOpB_sub_unbOpB_sq (E : BorelPVM H) (f g : ℝ → ℂ)
        (hf : Measurable f) {C : ℝ} (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C)
        {x : H} (hx : x ∈ unbDomainB E f) :
        ‖offDiagOpB E g hg hgb x - unbOpB E f hf x‖ ^ 2
          = ∫ t, ‖g t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x)

Identical hypotheses and conclusion; explicit-argument order differs: THEIRS `E g f hg hgb hf hx`,
OURS `E f g hf hg hgb hx`. decl-map's "cross_file_collision" is real, and it is a SIGNATURE collision,
not only a location one. Consequences:
* THEIRS' version must NOT be added to BGU: OURS' StonesTheorem.lean imports BGU and declares the
  same full name -> "already declared" error. OURS' declaration stays where it is, canonical.
* Every Mac call site ported into the merged tree must be re-ordered to OURS' argument order.
  Mac call sites (MEASURED, `git grep` at bcf4c0c76): only BGU:639 (inside
  `offDiagOpB_tendsto_unbOpB_of_L2`). THEIRS' StonesTheorem.lean and BorelSpectralSupport.lean never
  call it directly.

### 3.2 `PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` — verdict (c), OURS HAS NOTHING EQUIVALENT
THEIRS BGU 625-632 (MEASURED):

    theorem offDiagOpB_tendsto_unbOpB_of_L2 (E : BorelPVM H)
        {ι : Type*} {l : Filter ι} (g : ι → ℝ → ℂ) (C : ι → ℝ)
        (hg : ∀ i, Measurable (g i)) (hgb : ∀ i t, ‖g i t‖ ≤ C i)
        (f : ℝ → ℂ) (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f)
        (hL2 : Tendsto (fun i => ∫ t, ‖g i t - f t‖ ^ 2 ∂(scalarPVMMeasureB E x))
          l (nhds 0)) :
        Tendsto (fun i => offDiagOpB E (g i) (hg i) (hgb i) x) l
          (nhds (unbOpB E f hf x))

OURS has no lemma with this conclusion (MEASURED: `git grep` for the name and for every
`theorem …tendsto…` in BGU/BGC/StonesTheorem at fa82c1040). OURS' Stone port applies the norm identity
case by case (`norm_stoneOpB_sub_sq` 3081, `tendsto_stoneGroupB_diffQuot` 3302) and never abstracts the
"L² convergence of symbols => strong convergence, any filter" step. OURS' nearest lemma is
`BorelPVM.offDiagOpB_tendsto_weak` (BGC 1371), which is weak convergence for uniformly bounded symbols
and strictly different. **Genuine Mac-only content; must be ported.**
Its proof is one rewrite with 3.1's identity, so it can only live at or below the place where the
identity lives: in the merged tree that is StonesTheorem.lean (OURS' placement), not BGU. Mac consumers:
THEIRS StonesTheorem.lean 3047 (`expOp_strong_continuity`) and 3116 (`unitaryGroup_quotient_tendsto`).

### 3.3 `PhysProof.integrable_sq_of_bddAbove_clampIntegrals` — verdict (a), SAME NAME + SAME STATEMENT, ALREADY IN OURS
THEIRS BGU 789-793 (moved there from StonesTheorem; decl-map `removed_theirs`):

    theorem integrable_sq_of_bddAbove_clampIntegrals
        (E : ProjectionValuedMeasure H) (x : H)
        (hx : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))) :
        Integrable (fun s : ℝ => s ^ 2)
          (BorelPVM.scalarPVMMeasureB E.toBorelPVM x)

OURS StonesTheorem.lean 1610-1614: character-identical statement (BASE 1585 too; OURS did not move it).
Bodies differ in one step only (`henergy`: OURS rewrites with
`norm_sq_integralBoundedContinuous_eq_integral`, THEIRS with `scalarPVMMeasure_eq_toBorelPVM` +
`norm_clampIntegral_apply_sq`). In addition OURS' BGU has the same fact at the unrestricted measure,
`ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain` (BGU 1094-1123), which is what OURS'
`mem_clampDomain_iff_integrable` uses. **Do NOT port**: adding THEIRS' copy to BGU would collide with
OURS' StonesTheorem.lean declaration of the same name. THEIRS' `assert_pure_kernel
PhysProof.integrable_sq_of_bddAbove_clampIntegrals` (THEIRS BGU 1060, PhysProof.lean 868) still
resolves in the merged tree if kept in PhysProof.lean (the name exists, in StonesTheorem).

## 4. THEIRS' DiagonalRepresents.lean (MEASURED: `git diff 93871365e bcf4c0c76`, saved as `DR.base-to-theirs.diff`)

THEIRS' whole change: +1 import line (`import …BorelGradeUnbounded`, line 131) and +37 lines appended
after the file's final separator (THEIRS 535-571): `diag_representsBW`, `diagOpMax_eq_unbOperatorB`,
two `assert_pure_kernel` lines, one anonymous `example`.

| THEIRS DR | OURS | verdict |
|---|---|---|
| `theorem diag_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) : BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa (diagPVM stdHilbertBasis lam).toBorelPVM := SpectralMeasure.representsBW_toBorelPVM _ hsa (diagOpMaxSpectralMeasure lam hsa)` (540-542) | `theorem diagOpMax_representsBW` BGU 1343-1346: identical binders, identical proposition, identical proof term | (b) SAME content, OURS' name differs. Keep OURS' name (precedent: main's names are kept). No alias needed: the only Mac users of `diag_representsBW` are DR itself and one guard line, THEIRS PhysProof.lean:877. |
| `theorem diagOpMax_eq_unbOperatorB (lam : ℕ → ℝ) : diagOpMax lam = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable` (550-553) | BGU 1351-1355: **identical proposition** (same binder, same sides), same full name `PhysProof.diagOpMax_eq_unbOperatorB`; proof identical up to the name of the lemma in the last argument | (a) duplicate; with THEIRS' DR in the tree the name would be declared twice in one import chain even without the cycle. Drop THEIRS' copy. |
| `assert_pure_kernel PhysProof.diag_representsBW`, `…diagOpMax_eq_unbOperatorB` (556-557) | BGU 2510-2511 guard `diagOpMax_representsBW` and `diagOpMax_eq_unbOperatorB`; PhysProof.lean 866/881 pin `diagOpMax_eq_unbOperatorB` | covered |
| anonymous `example : RepresentsBW (diagOpMax (fun n => (n:ℝ))) … ∧ (diagOpMax (fun n => (n:ℝ))).domain ≠ ⊤` (560-569), "A representation witness with a proper domain: this control is genuinely unbounded." | **absent** (MEASURED: `examples.py`; `grep 'domain ≠ ⊤\|domain_ne_top\|natCast'` on OURS' BGU is empty). OURS' docstring on `diagOpMax_representsBW` says "inhabited by an UNBOUNDED operator" but no kernel-checked statement in OURS ties the witness to `domain ≠ ⊤`. | (c) **genuine Mac-only control; port it** into BGU §9 with `diag_representsBW` renamed to `diagOpMax_representsBW`. `diagOpMax_natCast_domain_ne_top` is in DiagonalOperatorMaximal.lean:374 at BASE, reachable from BGU through DR. |

Placement in the merged tree, given OURS' direction BGU -> DR: both theorems stay in BGU §9 (OURS'
text, untouched); DiagonalRepresents.lean reverts to BASE/OURS; the control `example` is appended to
BGU §9. Nothing of THEIRS' DR edit survives in DiagonalRepresents.lean itself.
Cross-unit note: THEIRS' PhysProof.lean:877 `assert_pure_kernel PhysProof.diag_representsBW` must be
dropped or renamed to `PhysProof.diagOpMax_representsBW` by whoever resolves PhysProof.lean (unknown
constant otherwise).

## 5. BorelGradeCalculus.lean

MEASURED: `declchunks.py --cmp` (`bgc-cmp.json`): OURS 102 declarations, THEIRS 100, all 100 shared are
identical in full text; OURS-only: `BorelPVM.offDiagOpB_simpleSymbol`, `BorelPVM.stepApprox_eq_offDiagOpB`;
THEIRS-only: none. All 19 anonymous `example`s of THEIRS are identical in OURS.

### Hunk 1 (worktree lines 1266-1277) — PROSE (inside the `/-! # Multiplicativity at Borel grade` module doc)
* BASE: `that `spectral_theoremB` constructs is not known to be one.`
* OURS: that sentence + `(Results do flow the other way: since s913 the all-sets calculi are identified
  with the Borel ones of the restriction, `pvmBorelOp_eq_offDiagOpB` / `pvmUnbOperator_eq_unbOperatorB` in
  `BorelGradeUnbounded.lean`, so Borel-grade theorems transfer down to all-sets PVMs.)`
* THEIRS: that sentence + `Results do transfer in the other direction: restricting an all-sets PVM
  identifies its operators with the Borel ones, as proved in `BorelGradeUnbounded.lean`.`
* Both sides added the same remark; OURS' names the theorems. **Resolved text = OURS' four lines**
  (file `BGC.hunk1.resolved.txt`).

### Hunk 2 (worktree lines 2128-2267) — CODE
* BASE: empty.
* OURS (107 lines): section doc "The two bounded Borel-grade calculi are one operator (s913)",
  `inner_eq_offDiagIntegralB_of_diag`, `inner_integralBoundedB_self`, `integralBoundedB_eq_offDiagOpB`,
  `#check`, sub-section doc, `offDiagOpB_simpleSymbol`, `stepApprox_eq_offDiagOpB`.
* THEIRS (30 lines): section doc "Agreement with the uniformly continuous step-approximation calculus"
  and the same three theorems, statement and proof identical to OURS'.
* **Resolved text = OURS' side verbatim** (file `BGC.hunk2.resolved.txt`). Taking both sides would
  declare the three theorems twice.

### THEIRS edits carried in by the clean auto-merge, outside the hunks
MEASURED: `diff src/ours/BorelGradeCalculus.lean BGC.worktree-resolved-ours.lean` (the worktree file
with both hunks resolved to OURS) shows exactly one edit, 5 lines appended at end of file:

    (blank)
    -- The bounded constructions agree without any project axiom.
    assert_pure_kernel PhysProof.BorelPVM.inner_eq_offDiagIntegralB_of_diag
    assert_pure_kernel PhysProof.BorelPVM.inner_integralBoundedB_self
    assert_pure_kernel PhysProof.BorelPVM.integralBoundedB_eq_offDiagOpB

These three guards DUPLICATE the three `assert_pure_kernel` lines OURS already carries right after
`end PhysProof` (OURS BGC 2239-2241; visible in the worktree file just below hunk 2).
`assert_pure_kernel` is a pure check (PhysProof/Util/AssertPureKernel.lean: `collectAxioms` + throw), so
the duplicate is harmless to the build, but it is redundant noise. **Drop it**: the resolved
BorelGradeCalculus.lean is then byte-identical to OURS' blob b54aa47a1 (`git checkout --ours`).
No duplicate DECLARATION is created by the auto-merge in this file; no docstring is made false by a
carried-in THEIRS edit (there is none besides the 5 lines).

Prose that the MERGE could make stale in this file (MEASURED: grep): the `@dashboard` block's
`relevance:` line, present identically at BASE 2226 / OURS 2351 / THEIRS 2258, ends
"Only weak bounded convergence is proved, not strong." It is a statement about this module and stays
TRUE in the merged tree (strong convergence lives in StonesTheorem.lean via the norm identity, and in
the ported `offDiagOpB_tendsto_unbOpB_of_L2`); it becomes FALSE only if the CODEX-only lemma of §5b is
brought in.

### 5b. CODEX-only content in this file (MEASURED: `git log bcf4c0c76..d9a7e1e9b -- <L1 files>`, `git show c5af87e11`)
Commit c5af87e11 ("feat: prove strong bounded convergence for Borel spectral integrals", 2026-09-28) is
on `sourcehut/codex/session-replay-strong-convergence` only (`git branch -a --contains` lists nothing
else). It adds to BorelGradeCalculus.lean `section StrongBoundedConvergence` with

    theorem offDiagOpB_tendsto_strong (E : BorelPVM H)
        {g : ℕ → ℝ → ℂ} {G : ℝ → ℂ} {C : ℝ}
        (hmeas : ∀ n, Measurable (g n)) (hbdd : ∀ n t, ‖g n t‖ ≤ C)
        (hmG : Measurable G) (hbG : ∀ t, ‖G t‖ ≤ C)
        (hlim : ∀ t, Tendsto (fun n => g n t) atTop (nhds (G t))) (x : H) :
        Tendsto (fun n => offDiagOpB E (g n) (hmeas n) (hbdd n) x)
          atTop (nhds (offDiagOpB E G hmG hbG x))

plus two `example`s, two guards, a header paragraph and a corrected `relevance:` line. Neither OURS nor
THEIRS (sourcehut/main) has this theorem or an equivalent (`git grep offDiagOpB_tendsto_strong` empty at
both). It is NOT implied by 3.2's lemma as stated (that one needs L² convergence as a hypothesis; this
one derives it from pointwise convergence + a uniform bound). It is outside the requested merge
(`git merge sourcehut/main`) — see owner decision. The other two L1 files are untouched by the codex
branch: CODEX DR = THEIRS DR (same blob 9eb889ce6); CODEX BGU (26d8831dd, 1019 lines) is THEIRS' BGU
before the 3.1/3.2 lemmas were added.

## 6. Probes (all MEASURED; run from the main checkout with
`timeout 600 lake env lean -DmaxHeartbeats=500000 <probe>`; main HEAD = fa82c1040, no tracked Lean file
dirty, `.olean` mtimes newer than sources, so every probe sees OURS' modules)

| probe (probes/…) | imports | content | result |
|---|---|---|---|
| `probe_V_verbatim.lean` | BGU only | THEIRS BGU 580-645 and THEIRS DR 535-571, byte-verbatim (`sed -n`), in THEIRS' scoping | exit 1, exactly ONE error: `112:8: error: PhysProof.diagOpMax_eq_unbOperatorB has already been declared`. Everything else elaborates: THEIRS' `norm_offDiagOpB_sub_unbOpB_sq`, `offDiagOpB_tendsto_unbOpB_of_L2`, `diag_representsBW`, the `example`, and THEIRS' 4 in-block guards. `#print axioms` for all four names: `[propext, Classical.choice, Quot.sound]`. |
| `probe_B_bgu_insert_small.lean` | BGU only | the BGU insertion text (file `BGU.insert-before-section-DiagonalOnBasis.lean`, included byte-for-byte) + a named twin for `#print axioms` + a negated-conjunct mutant | insertion compiles; the only error is the planted mutant (`41:59 Type mismatch … domain ≠ ⊤ … expected … domain = ⊤`). Axioms of the control: `[propext, Classical.choice, Quot.sound]`. |
| `probe_F_BGU_full_merged.lean` | BGU's own 7 imports | the COMPLETE resolved BorelGradeUnbounded.lean (= `BGU.merged.lean`, 2578 lines: OURS' file + the 14-line insertion) | **exit 0**, no error, no warning (5.2 s wall / 16 s CPU). All of OURS' 70 `assert_no_sorry` and 88 `assert_pure_kernel` guards pass inside it. |
| `probe_F_mutant_BGU_full_merged.lean` | same | same file with two planted defects (the control's `≠ ⊤` flipped to `= ⊤`; `example : (1:Nat) = 2 := rfl` appended) | exit 1, errors at 1369:4 and 2582:27 only — the full-file probe is load-bearing, not a no-op. |
| `probe_C_stones_L2.lean` / `probe_C2_stones_L2_positive_only.lean` | StonesTheorem (OURS) | `offDiagOpB_tendsto_unbOpB_of_L2`, THEIRS' statement verbatim, the one call re-ordered to OURS' `norm_offDiagOpB_sub_unbOpB_sq E f (g i) hf (hg i) (hgb i) hx`, in the scope of OURS' `section StonePortB` / `namespace BorelPVM`; C also carries THEIRS' call order as a mutant | C2: **exit 0**; `assert_no_sorry` + `assert_pure_kernel` pass; axioms `[propext, Classical.choice, Quot.sound]`. C: the mutant fails (`57:49 Application type mismatch: hgb i … expected Measurable f`) — THEIRS' argument order does NOT typecheck against OURS' lemma. (C also prints a heartbeat timeout at 51:0; that is the mutant's own elaboration, the positive lemma above it is unaffected, as C2 shows.) |
| `probe_D_alt_bgu_move.lean` | BGU only | ALTERNATIVE placement: OURS' StonesTheorem.lean 2931-2987 verbatim (`norm_sub_sq_le_two_mul`, `norm_offDiagOpB_sub_unbOpB_sq`) + the ported L2 lemma | exit 0, both pure kernel. So both lemmas CAN live in BGU (THEIRS' placement) if OURS' two declarations are moved down out of StonesTheorem.lean. Not recommended for the merge (it re-homes OURS declarations in two conflicted files); recorded as a compiled fallback. |
| `probe_E_theirs_root_guards.lean` | StonesTheorem (OURS) | THEIRS PhysProof.lean 856-877 + 899-900 (every root guard naming an L1 declaration), verbatim, + the renamed form of line 877 | exit 1, exactly two errors: `Unknown constant PhysProof.diag_representsBW` (27:19) and `Unknown constant PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` (29:19). The other 21 guards, and `assert_pure_kernel PhysProof.diagOpMax_representsBW`, pass on OURS. |
| `probe_G_codex_strong_convergence.lean` | BGC only | CODEX-only `section StrongBoundedConvergence` (codex BGC 1892-1986) verbatim | exit 0; `offDiagOpB_tendsto_strong` pure kernel (`[propext, Classical.choice, Quot.sound]`). Portable if the owner wants the codex branch. |

Answers to item 6:
* Verbatim from THEIRS, BGU-only import: everything compiles EXCEPT `diagOpMax_eq_unbOperatorB`
  (duplicate of OURS' identical theorem). Minimal fix: do not re-declare it.
* But "compiles in a BGU-only probe" is NOT "can be added to BGU": THEIRS' `norm_offDiagOpB_sub_unbOpB_sq`
  compiles there only because the probe does not import OURS' StonesTheorem.lean, which declares the
  same full name with a different binder order. Added to BGU it breaks StonesTheorem.lean's build
  (INFERRED from the import edge StonesTheorem -> BGU plus Lean's duplicate-declaration rule; the
  same-file form of that error is MEASURED in probe V for `diagOpMax_eq_unbOperatorB`).
* What OURS genuinely lacks and the merge must add: (i) `offDiagOpB_tendsto_unbOpB_of_L2` — one token-level
  change (argument order), destination StonesTheorem.lean; (ii) the proper-domain control `example` —
  one rename (`diag_representsBW` -> `diagOpMax_representsBW`), destination BGU §9.

## 7. Resolution recipe (exact)

Artifacts in this directory (git hash-object):
* `BGU.merged.lean` 0f5c0bdb3c7bc9b3ca795bdb701d9351de223b6b — the complete resolved BGU, compiled as probe F.
* `BGU.insert-before-section-DiagonalOnBasis.lean` 89b3cb5b2f4f916bacafd4564e720e15db16079f — the 14 inserted lines.
* `StonesTheorem.insert.offDiagOpB_tendsto_unbOpB_of_L2.lean` f1cea1ec03960a349f7c7d7d68b0a7f6deed2fb1 — compiled as probes C/C2/D.
* `BGC.hunk1.resolved.txt`, `BGC.hunk2.resolved.txt` — OURS' side of each hunk.
* `BGC.codex-only.StrongBoundedConvergence.lean` — codex-only section, compiled as probe G (owner decision).

1. **DiagonalRepresents.lean** := OURS (= BASE) blob 979a1549476f2312dddeb6950d3d9dbed7863435.
   In the merge worktree: `git checkout fa82c1040 -- PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean`.
   Reason: THEIRS' version imports BGU and re-declares `diagOpMax_eq_unbOperatorB`; with OURS' BGU it
   is an import cycle. Its content is already in OURS' BGU §9 except the control example (step 3).
2. **BorelGradeCalculus.lean** := OURS blob b54aa47a13538a6b332f673725f9b81861b3f8ed
   (`git checkout --ours -- <path>`; `git add`). Equivalent by hand: both hunks -> OURS side, and delete
   the last 5 lines of the auto-merged file (blank, comment, three duplicate `assert_pure_kernel`).
3. **BorelGradeUnbounded.lean** := `BGU.merged.lean`, i.e. OURS' blob c14cc3bc0… with the 14 lines of
   `BGU.insert-before-section-DiagonalOnBasis.lean` (13 lines + 1 blank) inserted immediately before the
   unique line `section DiagonalOnBasis` (OURS line 1357). `cp` the file, then `git add`; check
   `git hash-object` = 0f5c0bdb3c7b….
   Do NOT add to BGU: THEIRS' `norm_offDiagOpB_sub_unbOpB_sq`, `offDiagOpB_tendsto_unbOpB_of_L2`,
   `integrable_sq_of_bddAbove_clampIntegrals` (collision / wrong layer, §3).
4. **StonesTheorem.lean (other unit; exactly ONE copy in the tree)**: `offDiagOpB_tendsto_unbOpB_of_L2`
   with OURS' argument order. Units L2a and L2b already carry it inside their appended Stone section
   (their REPORT.md lines 24-33 / 24-31, read 16:55) and both say "do not also port it into BGU", which
   agrees with step 3. Only if their resolution does not land it: insert
   `StonesTheorem.insert.offDiagOpB_tendsto_unbOpB_of_L2.lean` immediately before the unique line
   ``/-! ## Symbol facts about `expFun` -/`` (OURS StonesTheorem.lean 2989), and add
   `assert_no_sorry BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` after the line
   `assert_no_sorry BorelPVM.norm_offDiagOpB_sub_unbOpB_sq` (OURS 4225).
5. **PhysProof.lean (other unit)**: if THEIRS' root guard block is kept, line
   `assert_pure_kernel PhysProof.diag_representsBW` must become
   `assert_pure_kernel PhysProof.diagOpMax_representsBW`; `…offDiagOpB_tendsto_unbOpB_of_L2` is valid only
   once step 4 has landed (it then makes a lost port fail the build loudly, which is the desirable
   failure mode — keep it).

## 8. Hypothesis verdict for L1

HOLDS for content: OURS' BGU and BGC contain every colliding declaration with an identical statement;
all 4 shared definitions are syntactically identical; no Mac proof is stronger than its OURS twin.
It FAILS, or needs sharpening, in four places:
1. "OURS canonical for every CONFLICTED Lean file" is not enough: the NON-conflicted, cleanly
   auto-merged DiagonalRepresents.lean must also be taken from OURS, or the tree has an import cycle.
2. A clean auto-merge added redundant guard lines at the end of BGC (harmless, but not "OURS + ports").
3. "ported on top" cannot mean "ported into the file the Mac line had it in": the Mac line's
   `offDiagOpB_tendsto_unbOpB_of_L2` lives in BGU there and must live in StonesTheorem.lean here, with one
   call re-ordered, because the two lines gave `norm_offDiagOpB_sub_unbOpB_sq` different binder orders
   and different homes. The Mac seat's next push will be written against the `g f` order.
4. One piece of Mac work in an L1 file is not on sourcehut/main at all (codex-only
   `offDiagOpB_tendsto_strong`), so "nothing the Mac line proved is lost" is not decided by this merge.

.done (L1 complete 2026-10-04)
