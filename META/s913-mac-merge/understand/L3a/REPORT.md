# Unit L3a — ItFromBitBridge.lean / BorelSpectralSupport.lean / PhysProof.lean / AxiomCarriers.lean

Refs: BASE=93871365e, OURS=main=fa82c1040, THEIRS=sourcehut/main=bcf4c0c76.
Merge worktree /home/mischa/projects/.physproof-merge-s913 (HEAD=fa82c1040, MERGE_HEAD=bcf4c0c76) — MEASURED `git rev-parse`.
Verbatim stage copies kept in `src/` of this unit dir (IFBB.stage{1,2,3}.lean, PhysProof.{BASE,OURS,THEIRS}.lean,
BorelSpectralSupport.THEIRS.lean, AxiomCarriers.{BASE,OURS}.lean); `cmp` confirmed stage1==BASE, stage2==main, stage3==sourcehut/main. MEASURED.

Worktree status of unit files (MEASURED `git status --short`):
- `UU PhysProof/Targets/ItFromBitBridge.lean` (6 hunks, markers at 480/496/510/531/579/794)
- `A  PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean` (new on THEIRS, auto-added)
- `M  PhysProof.lean` (auto-merged, both sides changed)
- `PhysProof/Util/AxiomCarriers.lean` unchanged vs HEAD in worktree (OURS-only change).

## 0. Instrument check (MEASURED)

- Main checkout HEAD = fa82c1040 = OURS; `git diff --stat HEAD -- PhysProof PhysProof.lean` empty; no `.lean` under `PhysProof/` or `PhysProof.lean`
  is newer than `.lake/build/lib/lean/PhysProof.olean` (2026-09-29 11:32:46; newest relevant source StonesTheorem.lean/ItFromBitBridge.lean 11:28:07).
  So `lake env lean` probes read oleans that are current for OURS.
- THEIRS' `BorelSpectralSupport.lean` has ONE commit (32aa06acd) and is byte-identical to local s913's earlier
  `META/s913-integrate/mac_BorelSpectralSupport_check.lean` (`diff` empty). The b5dbc9c23-vs-bcf4c0c76 concern in the task text is moot: file unchanged since.

## 1. The retired theorem `mathlib_debt_spectralMeasure_vanishes_off_spectrum`

### 1.1 Statement — identical on all three (MEASURED, `cmp` of signature text after stripping `axiom|theorem` and ` := by`)

BASE (93871365e ItFromBitBridge.lean:467-472, `axiom`), OURS (main :524-529, `theorem … := by`), THEIRS (sourcehut/main :461-466, `theorem … := by`):

```
mathlib_debt_spectralMeasure_vanishes_off_spectrum
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero
```

`sig BASE==OURS`, `sig BASE==THEIRS` (files `src/sig{1,2,3}.txt`). The constituents are the same definitions on all three refs:
`structure SpectralMeasure` is in ClampedIntegral.lean:779 (file untouched by either side), `spectrum`/`resolventSet` in Spectrum.lean:197/190
(OURS only ADDED `theorem norm_le_of_mem_resolventSet`; THEIRS did not touch the file), `OrthogonalProjection.zero` SpectralMeasure.lean:157
(no declaration-level change on either side in that file; L-other unit owns its hunks). Elaborated identity: INFERRED from that, plus MEASURED
in probe B: THEIRS' one-line proof term typechecks against OURS' statement inside OURS' environment (see §3.4).

### 1.2 Proof outlines

- BASE: none (axiom, session 258).
- OURS (main ItFromBitBridge.lean:530-541, commit 460a785f1): (i) `hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure T hsa E` (BorelGradeUnbounded.lean:1283, §8); (ii) rewrite `_hspec_empty` into resolvent-set membership of
  `∫ λ dE_B` for every r in (a,b); (iii) `BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet` (BGU:1779, §10) = band estimate
  `norm_unbOpB_idℂ_sub_smul_le_of_band` (:1657) + resolvent lower bound `UnboundedOperator.norm_le_of_mem_resolventSet` (Spectrum.lean, new in OURS)
  ⇒ `exists_band_proj_zero_of_mem_resolventSet` (:1723), then COUNTABLE SUBCOVER (`TopologicalSpace.countable_cover_nhdsWithin`) +
  `measure_biUnion_null_iff` ⇒ `proj_Ioo_eq_zero_of_forall_band` (:1753); (iv) back to all sets:
  `ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM` (:1792) = `E.proj_subset_zero`.
- THEIRS (sourcehut/main ItFromBitBridge.lean:467, commit 32aa06acd): one line,
  `exact E.proj_eq_zero_of_off_spectrum T hsa a b _hspec_empty`, i.e. `SpectralMeasure.proj_eq_zero_of_off_spectrum` (BorelSpectralSupport.lean:215):
  `E.pvm.proj_subset_zero` + `BorelPVM.eq_unbOperatorB_of_representsBW … (E.representsBW_toBorelPVM T hsa)` + `BorelPVM.proj_Ioo_eq_zero_of_off_spectrum` (:194)
  = `local_proj_zero_of_resolvent` (:126; destructures the resolvent-set witness `⟨hbij, R, hR⟩` directly, δ = 1/(2(‖R‖+1))) using
  `local_band_shift_bound` (:70; via `offDiagOpB_sub` + `norm_offDiagOpB_apply_le_sharp` on the indicator-cut symbol) and
  `proj_eq_zero_of_local_bands` (:159; via Mathlib's `Measure.support` / `Measure.measure_compl_support`, NOT a countable subcover).
- Same mathematics (Reed–Simon VII.2 "⊆" half, δ = 1/(2(C+1)) in both), two independent implementations. Differences that are real content:
  THEIRS' cover step uses `MeasureTheory.Measure.support` (needs `import Mathlib.MeasureTheory.Measure.Support`); THEIRS' band estimate goes through
  the sharp bounded-operator bound instead of an L² integral; THEIRS inlines the resolvent bound instead of factoring `norm_le_of_mem_resolventSet`.

## 2. `PhysProof/Targets/ItFromBitBridge.lean`

Sizes: BASE 769 lines, OURS 993, THEIRS 768, conflicted worktree file 1064. Conflict markers at worktree lines 480/496/510/531/579/794 (MEASURED `grep -n`).

**FINDING 2.0 (MEASURED, evidence against a naive reading of the hypothesis): the worktree file outside the six hunks is NOT OURS' text.**
git auto-merged three THEIRS regions that do not conflict:
(a) worktree line 134 `import PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport` (THEIRS :134);
(b) worktree lines 506-508, THEIRS' rewrite (THEIRS :449-451) of the docstring sentence that OURS left at BASE text (OURS :486-487
    `    If no real number in `(a, b)` lies in `σ(T)`, then `E.pvm.proj` is` / `    zero on any subset of `(a, b)`.`);
(c) worktree lines 1061-1064, THEIRS' trailing block (THEIRS :765-768):
    `-- These closures must remain axiom-free after retiring the support assumption.` + two `assert_pure_kernel` lines.
So "resolve the 6 hunks to OURS" yields OURS + (a) + (b) + (c), with (b) leaving a de-indented THEIRS paragraph inside OURS' 4-space-indented docstring.
A resolver must REPLACE THE WHOLE FILE, not just the hunks.

### 2.1 The six hunks (worktree line numbers)

| # | lines | kind | BASE | OURS | THEIRS | resolved |
|---|-------|------|------|------|--------|----------|
| 1 | 480-494 | PROSE (section `/-! ###` doc) | "The reverse direction is the content of the axiom below — it is the other half of the spectral theorem (σ(T) = supp(E)). -/" | "…`it_from_bit_bridge`; it is itself a theorem since s913 (`spectralMeasure_supportsSpectrum`). The reverse direction is the theorem below — the other half of the spectral theorem (σ(T) = supp(E)). It was a Mathlib-debt axiom from session 258 to session 913; it is now proved in-house from the Borel-grade unbounded calculus. -/" | "…The reverse direction is the content of the theorem below — it is the other half of the spectral theorem (σ(T) = supp(E)). -/" (axiom→theorem, one word) | OURS (superset of THEIRS' change) |
| 2 | 496-504 | PROSE (docstring head) | "**Mathlib-debt axiom (session 258):** The spectral measure vanishes off the spectrum." | "**PROVED (session 913) — formerly a Mathlib-debt axiom (session 258):** the spectral measure vanishes off the spectrum." | "**Proved in-house (2026-09-27):** The spectral measure vanishes off the spectrum." | OURS |
| 3 | 510-529 | PROSE (docstring) | "**Mathematical content.** … Combined with `SpectralMeasureSupportsSpectrum` (the other direction), we have the full spectral-theorem bridge." | same paragraph, updated: "(the other direction, taken as the hypothesis `hE_support` by the callers and a theorem since s913, `spectralMeasure_supportsSpectrum`), it is the full spectral-theorem bridge." | paragraph REPLACED by a description of THEIRS' proof: "The Borel proof uses the bounded resolvent, a sharp bounded-band estimate on the true integration domain, and scalar measure support. The structure's representation field identifies its operator with the Borel construction; all-sets projection monotonicity gives the final subset statement." | OURS. THEIRS' text describes the BorelSpectralSupport proof, which is not this theorem's body in the merged tree; carried as an attributed "Second proof" note (edit A below) |
| 4 | 531-572 | PROSE (docstring) + the BASE `axiom` keyword line | "**Why principled.** … this axiom becomes a theorem. / Reference … -/ / `axiom mathlib_debt_…`" | "**Proof (s913, charter Layer 1).** Three steps … pin both facts from the root, where they cannot pass vacuously. / Reference: Reed & Simon Vol. I, Thm VII.2. -/" | "This proves `supp(E) ⊆ σ(T)` conditional on the given representation. It does not construct an all-sets measure for arbitrary continuous-spectrum operators. / Reference: Reed & Simon Vol. I, Thm VII.2. -/" | OURS + THEIRS' scope caveat CARRIED BY HAND (edit A): OURS' docstring nowhere says `E` is assumed rather than constructed (MEASURED grep of OURS for `does not construct|conditional on|continuous-spectrum`: no hit in this docstring) |
| 5 | 579-596 | CODE (proof body) | (axiom: no body; the statement's last line) | 12-line proof via `eq_unbOperatorB_of_spectralMeasure`, `BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet`, `ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM` | `exact E.proj_eq_zero_of_off_spectrum T hsa a b _hspec_empty` | OURS. THEIRS' body is NOT lost: its whole content is `SpectralMeasure.proj_eq_zero_of_off_spectrum`, kept in BorelSpectralSupport.lean; probe B shows THEIRS' one-liner also proves OURS' statement in OURS' environment |
| 6 | 794-812 | PROSE (`bit_implies_it_unconditional` docstring, step 2) | "(This suffices because σ(T) ∩ (0, Δ₀) contains a rational iff it is nonempty — rational density + the fact that σ(T) is closed would extend it to irrational points too; both are handled by the Mathlib-debt axiom below.)" — a false explanation | "Rational points suffice because of the hypothesis `hrat_in_spec`: … The proof discharges the all-real emptiness this way (by `linarith`), not by density or closedness of σ(T); the vanishing theorem above takes that emptiness as its hypothesis." | "The explicit `hrat_in_spec` hypothesis supplies rational spectral points near positive real spectral points; closedness and rational density alone would not justify that step." | OURS. Both lines independently removed the same false sentence and name the same hypothesis; OURS' text is the longer, proof-anchored one |

The `theorem` keyword line (worktree 573) and ` := by` (578) were changed identically by both sides and sit outside the markers.

### 2.2 Every THEIRS change to the file (`git diff 93871365e sourcehut/main`), with disposition

| THEIRS change | disposition |
|---|---|
| T1 `+import PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport` (:134) | MUST NOT be carried into this file. OURS' body does not use the module; an unused import would add a dashboard/import edge with no use behind it. The module is reached from the root instead (PhysProof.lean import, §4). No cycle either way (§3.3). |
| T2 section doc "axiom below" → "theorem below" (:444) | covered by OURS (hunk 1) |
| T3 docstring head "Proved in-house (2026-09-27)" (:447) | covered by OURS (hunk 2); the date is carried in edit A |
| T4 "…zero on every subset of that interval, including nonmeasurable subsets in this legacy all-sets structure. The original session-258 name and type are retained." (:449-451, auto-merged) | covered by OURS: "kills every subset of `(a, b)`, measurable or not" (OURS :508-509) and "The statement is unchanged from the axiom, character for character" (OURS :511). Not carried; keep OURS' two BASE-text lines |
| T5 proof-description paragraph (:453-456) | carried, attributed, in edit A (it describes the second proof) |
| T6 scope caveat "conditional on the given representation. It does not construct an all-sets measure for arbitrary continuous-spectrum operators." (:458-459) | MUST be carried by hand — edit A. Genuine honesty content OURS lacks |
| T7 `axiom` → `theorem … := by` + one-line body (:461-467) | statement covered by OURS (identical, §1.1); body not carried (hunk 5) |
| T8 step-2 prose of `bit_implies_it_unconditional` (:665-668) | covered by OURS (hunk 6) |
| T9 trailing `assert_pure_kernel` ×2 + comment (:765-768, auto-merged) | carried — edit B. Redundant with OURS' root pins but valid and non-vacuous in a leaf (it is a by-name closure check, not an environment scan), and leaf+root double pinning is OURS' own convention (BorelGradeUnbounded.lean "## Guards": "The headline set is pinned again in `PhysProof.lean`"). MEASURED: both lines pass inside OURS' ItFromBitBridge import closure (probe B) and in the resolved file (probe G) |

THEIRS added NO declaration to this file (decl-map lead confirmed by reading the diff). OURS added 12 (`spectralMeasure_supportsSpectrum`,
`spectralMeasureB_supportsSpectrumB`, `spectrum_avoids_gap_unconditional`, `it_from_bit_bridge_unconditional`, `spectrum_avoids_gapB_unconditional`,
`it_from_bit_bridgeB_unconditional`, `bit_implies_it_of_uniform_gap`, `spectralMeasureB_vanishes_off_spectrum_Ioo`, `spectralMeasureB_vanishes_off_spectrum`,
`numberOperatorMax_spectrum_empty_Ioo_zero_one`, `numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one`, `numberOperatorMax_spectralMeasure_univ_ne_zero`);
THEIRS has none of these and they depend on OURS-only BorelGradeUnbounded §12 (`mem_resolventSet_of_proj_Ioo_eq_zero`) — taking THEIRS' file would delete them.

### 2.3 Resolved file

`resolved/ItFromBitBridge.resolved.lean` (1011 lines) = OURS' file (993 lines) + edit A (14 lines, `resolved/edit_A_docstring_insert.txt`, inserted
between OURS :521 "both facts from the root, where they cannot pass vacuously." + blank line and OURS :523 "    Reference: Reed & Simon Vol. I, Thm VII.2. -/")
+ edit B (4 lines appended at EOF, `resolved/edit_B_trailing_pins.txt`). `diff` vs OURS: 18 added lines, 0 removed. No conflict markers.
MEASURED (probe G, `probes/probeG_IFBB_resolved.{lean,out}`): compiles standalone against OURS' oleans, EXIT 0; the only messages are 5 warnings
on OURS' pre-existing lines (push_neg deprecation ×2, unused tactic, unused variable `S`); `#print axioms` of
`mathlib_debt_spectralMeasure_vanishes_off_spectrum` and `bit_implies_it_of_uniform_gap` = [propext, Classical.choice, Quot.sound].

## 3. `PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean` (NEW on THEIRS, 269 lines, single commit 32aa06acd)

### 3.1 Imports (THEIRS :1-3)
```
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.Support
```
All three resolve on OURS (probe A). Lean toolchain / lake-manifest / lakefile unchanged on both sides (`git diff --stat` empty) → same Mathlib.

### 3.2 The 7 declarations, OURS' counterpart, relation (relations MEASURED by kernel: probes H and I, EXIT 0)

| # | THEIRS (BorelSpectralSupport.lean) | OURS counterpart | relation |
|---|---|---|---|
| 1 | `BorelPVM.proj_mem_unbDomainB_of_boundedOn (E) (f) (hf : Measurable f) {S} (hS : MeasurableSet S) {C : ℝ} (hb : ∀ t ∈ S, ‖f t‖ ≤ C) (x : H) : (E.proj S hS).toClm x ∈ unbDomainB E f` (:24) | `BorelPVM.proj_mem_unbDomainB_of_subset (E) (f) (hf) (n : ℕ) {B} (hB) (hBn : B ⊆ symBddSet f n) (w) : (E.proj B hB).toClm w ∈ unbDomainB E f` (BGU:1647, §10) | EQUIVALENT, different spelling (real bound `C` vs `S ⊆ {‖f‖ ≤ n}`); each is a one-line corollary of the other (probe H, both directions). THEIRS' form is the more convenient one (no ceiling) |
| 2 | `BorelPVM.unbOpB_proj_of_boundedOn (E) (f) (hf) {S} (hS) {C} (hb : ∀ t ∈ S, ‖f t‖ ≤ C) (hbs : ∀ t, ‖S.indicator (fun _ => (1:ℂ)) t * f t‖ ≤ C) (x) : unbOpB E f hf ((E.proj S hS).toClm x) = offDiagOpB E (fun t => S.indicator (fun _ => (1:ℂ)) t * f t) ((measurable_const.indicator hS).mul hf) hbs x` (:37) | `BorelPVM.unbOpB_proj_symBddSet` (BGU:713, §5: the case `S = {‖f‖ ≤ n}`) and `BorelPVM.unbOpB_offDiagOpB` (BGU:2161, §12.D "P3": bounded `g` inside, `f g` bounded) | DIFFERENT CONTENT, intermediate generality: strictly generalises OURS' §5 lemma (probe I1 derives OURS' from THEIRS'), and is the instance `g = indicator S` of OURS' P3 (probe I2 derives THEIRS' from OURS'). No OURS declaration states it |
| 3 | `BorelPVM.local_band_shift_bound (E) (r ε : ℝ) (hε : 0 < ε) (x : H) : let S := Set.Ioo (r - ε) (r + ε); let y := (E.proj S measurableSet_Ioo).toClm x; ‖unbOpB E idℂ idℂ_measurable y - (r : ℂ) • y‖ ≤ ε * ‖y‖` (:70) | `BorelPVM.norm_unbOpB_idℂ_sub_smul_le_of_band (E) (r δ) (hδ : 0 < δ) (w)` (BGU:1657, §10) | SAME STATEMENT (defeq after unfolding `let`; probe H: each is `exact` the other). Different proof (sharp operator bound vs L² integral) |
| 4 | `BorelPVM.local_proj_zero_of_resolvent (E) (r : ℝ) (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) : ∃ ε : ℝ, 0 < ε ∧ (E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm = 0` (:126) | `BorelPVM.exists_band_proj_zero_of_mem_resolventSet … : ∃ δ : ℝ, 0 < δ ∧ E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero` (BGU:1723, §10) | EQUIVALENT; THEIRS' conclusion is the weaker spelling (`.toClm = 0`, an equation of operators, vs equality of the projection structures). Probe H: OURS ⇒ THEIRS by `rw; rfl`, THEIRS ⇒ OURS via `proj_eq_zero_of_forall_apply` |
| 5 | `BorelPVM.proj_eq_zero_of_local_bands (E) (a b : ℝ) (hlocal : ∀ r ∈ Ioo a b, ∃ ε : ℝ, 0 < ε ∧ E.proj (Ioo (r - ε) (r + ε)) measurableSet_Ioo = OrthogonalProjection.zero) : E.proj (Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero` (:159) | `BorelPVM.proj_Ioo_eq_zero_of_forall_band` (BGU:1753, §10) | SAME STATEMENT verbatim up to binder names (probe H both directions by `exact`). Different proof: `Measure.support` / `measure_compl_support` here, countable subcover there |
| 6 | `BorelPVM.proj_Ioo_eq_zero_of_off_spectrum (E) (a b) (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ (unbOperatorB E idℂ idℂ_measurable).spectrum) : E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero` (:194) | `BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet … (h : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∈ (unbOperatorB …).resolventSet)` (BGU:1779, §10) | EQUIVALENT (hypothesis spelled `∉ spectrum` instead of `∈ resolventSet`; `spectrum = resolventSetᶜ`). Probe H both directions |
| 7 | `SpectralMeasure.proj_eq_zero_of_off_spectrum (T) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ) (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ T.spectrum) (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) : E.pvm.proj S = OrthogonalProjection.zero` (:215) | `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (ItFromBitBridge.lean:524) — same with the extra, unused `(_hab : a < b)`; OURS §12 has nothing closer (its hab-free twins `spectralMeasureB_vanishes_off_spectrum(_Ioo)` are for `SpectralMeasureB`) | THEIRS STRONGER: no `a < b` hypothesis, at the legacy all-sets grade. Probe H: THEIRS ⇒ OURS by `exact`; OURS ⇒ THEIRS needs a `by_cases a < b` and `proj_empty` |

Net: 2 same statements (#3, #5), 3 equivalent restatements (#1, #4, #6), 1 statement OURS lacks (#2), 1 strictly stronger corollary (#7). All seven have
independent proofs. Nothing in OURS' §12 (the converse `σ(T) ⊆ supp E`) has a THEIRS counterpart in this file.

### 3.3 Cycle / name clash (MEASURED)

- Name clash: `git grep -w` of the 7 short names on `main` (whole tracked tree): ZERO hits. Probe C (`import PhysProof` — OURS' ROOT, the widest
  environment — plus the file body): EXIT 0, no "already declared". Probe D1 is the positive control that this detects a clash
  (re-declaring `PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet` errors "has already been declared").
- Cycle: no module on OURS mentions `BorelSpectralSupport` (`git grep` on main: zero hits), and the file imports only modules upstream of it, so adding it
  as a leaf under the root cannot close a cycle. (INFERRED from the two greps + probe A compiling.)
- CROSS-UNIT WARNING (L1's file, found while checking the root pins): the worktree's AUTO-MERGED `DiagonalRepresents.lean` carries THEIRS'
  `import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded` (worktree :131), while OURS' `BorelGradeUnbounded.lean` :191 imports
  `DiagonalRepresents`. With OURS' BGU canonical that is an IMPORT CYCLE, and THEIRS' `PhysProof.diagOpMax_eq_unbOperatorB`
  (DiagonalRepresents.lean:550) is a full NAME CLASH with OURS' (BGU:1351). MEASURED by reading both import lists; not probed (L1's unit).

### 3.4 Probes (all under `probes/`, each `.lean` with its `.out`)

| probe | what | result |
|---|---|---|
| A `probeA_BSS_verbatim` | THEIRS' file byte-identical (`cmp`), compiled against OURS | EXIT 0, 4 s; only output is the file's own `#check` |
| A2 `probeA2_BSS_axioms` | A + `#print axioms` of all 7 | all 7: `[propext, Classical.choice, Quot.sound]` |
| B `probeB_IFBB_plus_BSS` | `import PhysProof.Targets.ItFromBitBridge` (OURS) + file body + THEIRS' one-line proof of the retired theorem as an `example` + THEIRS' 2 trailing pins | EXIT 0; no clash; THEIRS' body proves OURS' statement; both pins pass; `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (OURS' proof) = kernel three |
| C `probeC_ROOT_plus_BSS` | `import PhysProof` (OURS root) + file body | EXIT 0, 12 s; no clash with anything upstream of the root |
| D `probeD_controls` | negative controls | D1 clash detected; D2 `assert_pure_kernel` fails on `sorryAx`; D3 `assert_axiom_retired` fails on a live axiom; D4 passes on both retired-by-proof names; D5/D5b see §4.4 |
| H `probeH_relations`, I `probeI_relation2` | the relation column above | EXIT 0 |

### 3.5 Recommended form of the module in the merged tree

Keep the module (precedent 8b0a50c80: "The Mac line's 10 new modules merge cleanly and build"; its names are all distinct from OURS'), with two
prose edits so that nothing in it is false in a tree where OURS' proof is the bridge's body. `resolved/BorelSpectralSupport.resolved.lean`
(294 lines; patch vs THEIRS in `resolved/BorelSpectralSupport.resolved.patch`, +27/-2, no code line touched):
- C1: a "Provenance" section appended to the module docstring, naming each OURS twin (every claim in it is one of the kernel-checked relations of §3.2);
- C2: `@dashboard` block: `blocks: bf_bridge` → `blocks:` (in the merged tree ItFromBitBridge does not import this module, so the edge would be a
  claimed dependency the code does not have — `scripts/edge-provenance-diff.py` calls that "story-without-structure"; report-form, not a gate),
  and `relevance:` reworded from "Removes the spectral-support assumption used by the reverse It-from-Bit bridge…" to say it is the independent
  second proof. `blockedBy: borel_grade_unbounded, spectrum` kept: both ids exist on OURS (BorelGradeUnbounded.lean:2, Spectrum.lean:2) and both are real imports.
MEASURED: probe J (resolved file compiled verbatim against OURS) EXIT 0; probe J2 (the root's six linters on this file) "Found 0 errors in 7 declarations … All linting checks passed!".
Taking THEIRS' file verbatim instead also compiles (probe A); it only leaves the `blocks: bf_bridge` edge and the "Removes…" sentence standing.

## 4. `PhysProof.lean` (root) and `PhysProof/Util/AxiomCarriers.lean`

### 4.1 What each side added since BASE (852 lines)

OURS (968 lines; +116): one import, line 170 `import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded` (after `…SpectralUniqueness`);
four comment-headed pin blocks inserted BEFORE the `-- Run PhysProof linters` comment (lines 843-956): "unbounded Borel spectral calculus is pure kernel"
(14 `assert_no_sorry` + 14 `assert_pure_kernel`), "supp(E) ⊆ σ(T)" (`assert_axiom_retired "PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum"`,
1 `assert_no_sorry`, 20 `assert_pure_kernel`), "σ(T) ⊆ supp(E)" (11 `assert_pure_kernel`), "Stone's theorem"
(`assert_axiom_retired "PhysProof.stones_theorem_bijection_nontrivial_axiom"`, 1 `assert_no_sorry`, 7 `assert_pure_kernel`). 70 pin lines.

THEIRS (907 lines; +55): two imports, lines 153-154 `…BorelGradeUnbounded`, `…BorelSpectralSupport` (after `…BorelGradeCalculus`);
four blocks appended AFTER the `#lint` line (lines 856-907): "Borel unbounded calculus" (21 `assert_pure_kernel`), "Spectral support retirement"
(`assert_axiom_retired` + 4 `assert_pure_kernel`), "Stone uniqueness" (6), "Stone correspondence" (`assert_axiom_retired`, 1 two-line `assert_not_axiom … uses …`, 9 `assert_pure_kernel`).
40 `assert_pure_kernel` + 2 `assert_axiom_retired` + 1 `assert_not_axiom` = 43 commands on 44 lines (the `assert_not_axiom` spans two).

CODEX (not part of this merge; d9a7e1e9b vs its fork point b5dbc9c23): one more line,
`assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_tendsto_strong` (declared only on CODEX, BorelGradeCalculus.lean:1905).

### 4.2 The worktree's auto-merged PhysProof.lean vs OURS (`diff`; 1023 lines) — it does NOT build as-is

It is OURS + THEIRS' two import lines at 153-154 + THEIRS' four blocks after `#lint`. Defects (all MEASURED):
1. `import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded` now appears TWICE (153 and 172). Lean accepts it (probe F: EXIT 0, no message;
   BASE already has 8 other duplicated import lines), so cosmetic — but drop it.
2. 20 pin lines are exact duplicates of OURS lines (both `assert_axiom_retired`, and 18 `assert_pure_kernel`: `bit_implies_it_unconditional`,
   `BorelPVM.inner_unbOpB`, `BorelPVM.integralBoundedB_eq_offDiagOpB`, `BorelPVM.spectral_correspondenceB`, `BorelPVM.spectral_theoremB_operator`,
   `BorelPVM.unbOperatorB`, `BorelPVM.unbOperatorB_isSelfAdjoint`, `diagOpMax_eq_unbOperatorB`, `mathlib_debt_spectralMeasure_vanishes_off_spectrum`,
   `ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator`, `ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB`,
   `ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint`, `pvmRepresentsC_iff_pvmRepresentsBorel`, `SpectralMeasure.ofBorelCalculus`,
   `SpectralMeasure.toBorelPVM_eq_lift`, `stones_theorem_bijection_nontrivial_axiom`, `stones_theorem_unconditional`,
   `StronglyContUnitaryGroup.eq_of_generator_eq`). Harmless, redundant.
3. 13 pins name constants that DO NOT EXIST on OURS — probe E (`import PhysProof` + THEIRS' 52 appended lines verbatim) gives exactly 13
   `Unknown constant` errors and nothing else. A root with these lines fails to build until the names are ported:

| THEIRS-only pinned name | THEIRS location | where it lives after the port |
|---|---|---|
| `PhysProof.BorelPVM.local_proj_zero_of_resolvent` | BorelSpectralSupport.lean:126 | BorelSpectralSupport.lean (this unit; module kept) |
| `PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum` | BorelSpectralSupport.lean:215 | BorelSpectralSupport.lean (this unit) |
| `PhysProof.diag_representsBW` | DiagonalRepresents.lean:540 | NOWHERE: it is OURS' `PhysProof.diagOpMax_representsBW` (BorelGradeUnbounded.lean:1343) — same statement `BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa (diagPVM stdHilbertBasis lam).toBorelPVM`, same proof term `SpectralMeasure.representsBW_toBorelPVM _ hsa (diagOpMaxSpectralMeasure lam hsa)`. Pin OURS' name instead. (L1 to confirm; it cannot stay in DiagonalRepresents.lean without the import cycle of §3.3) |
| `PhysProof.BorelPVM.offDiagOpB_tendsto_unbOpB_of_L2` | BorelGradeUnbounded.lean:625 | L1 (BorelGradeUnbounded.lean) |
| `PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply` | StonesTheorem.lean:1295 | L2a (StonesTheorem.lean) |
| `PhysProof.StronglyContUnitaryGroup.hasDerivAt_apply_generator` | StonesTheorem.lean:1318 | L2a |
| `PhysProof.StronglyContUnitaryGroup.exists_generator_domain_eq_and_ne` | StonesTheorem.lean:1539 | L2a |
| `PhysProof.StronglyContUnitaryGroup.exists_full_domain_nonzero_generator` | StonesTheorem.lean:1549 | L2a |
| `PhysProof.BorelPVM.unitaryGroup` | StonesTheorem.lean:3056 | L2a |
| `PhysProof.BorelPVM.unitaryGroup_generator` | StonesTheorem.lean:3161 | L2a |
| `PhysProof.BorelPVM.mem_unitaryGroup_generator_domain` | StonesTheorem.lean:3172 | L2a |
| `PhysProof.UnboundedOperator.IsSelfAdjoint.eq_of_symmetric_extension` | StonesTheorem.lean:3125 | L2a |
| `PhysProof.stones_theorem_forward_nativeBorel` | StonesTheorem.lean:3199 | L2a |

4. 9 THEIRS pins name constants OURS HAS (same full name) but does not pin from the root; all 9 PASS on OURS (probe E: no error on those lines):
   `BorelPVM.eq_unbOperatorB_of_representsBW`, `BorelPVM.norm_unbOpB_sq`, `BorelPVM.idOp_eq_unbOperatorB_dirac_one`, `BorelPVM.idOp_ne_unbOperatorB_dirac_neg`,
   `integrable_sq_of_bddAbove_clampIntegrals`, `SpectralMeasure.representsBW_toBorelPVM`, `SpectralMeasure.representsBorel_of_structure`,
   `StronglyContUnitaryGroup.generator_injective`, `BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`. Valid, additive → carry.
   (Three of these names are declared in DIFFERENT files on the two sides — `integrable_sq_of_bddAbove_clampIntegrals` and `norm_offDiagOpB_sub_unbOpB_sq`:
   OURS StonesTheorem.lean:1610/:2949, THEIRS BorelGradeUnbounded.lean:789/:583; `generator_injective`: both StonesTheorem.lean. A by-name pin does not care
   which statement wins; L1/L2a own the collision.)
5. `assert_not_axiom PhysProof.stones_theorem_unconditional uses PhysProof.stones_theorem_bijection_nontrivial_axiom` — see §4.4: passes, but cannot fail.

### 4.3 `PhysProof/Util/AxiomCarriers.lean` (OURS-only change, commit b17079352; THEIRS = BASE)

- `assert_axiom_retired "Full.Name"` (OURS :601-616): folds over `env.constants`, collects every constant that is `.axiomInfo` AND whose name
  equals the string or ends with `"." ++ string` (`carrierAxiomMatches`, :297); throws if any is found. It is an ENVIRONMENT SCAN: it sees only the
  asserting file's import closure, hence the root placement. A THEOREM of that name is not `.axiomInfo`, so it passes.
- `assert_pure_kernel foo` (PhysProof/Util/AssertPureKernel.lean:68, unchanged on both sides): resolves `foo`, `collectAxioms`, throws unless the set
  ⊆ {propext, Classical.choice, Quot.sound}. A by-name closure check: valid in any file that can see `foo`.
- Did OURS change the semantics in s913? NO. `diff` BASE→OURS of AxiomCarriers.lean touches only the docstring (":541-547: the gate on a **retired**
  axiom … or one retired by proof, where a theorem now carries the same name and statement … The gate matches `axiomInfo` only, so a theorem of the
  retired name passes") and the error-message text (:612-616). The `elab` body's logic lines (:601-608) are byte-identical to BASE. So "retirement by
  PROOF under the same name" was already what the BASE command accepted; OURS documented it.
- Consequence for THEIRS' root: THEIRS runs on BASE's AxiomCarriers = same logic. Its two `assert_axiom_retired` lines mean the same thing and pass under
  OURS (probe D4). No THEIRS pin fails or changes meaning because of OURS' AxiomCarriers. Resolution of this file: OURS (no THEIRS change exists).
- Negative controls (probe D): D2 `assert_pure_kernel` on a `sorry` theorem → "depends on non-standard axiom(s) [sorryAx]"; D3 `assert_axiom_retired`
  on a freshly declared axiom → fails with OURS' new message. Both instruments can fail.

### 4.4 The one THEIRS pin that is vacuous on BOTH lines

`assert_not_axiom X uses Y` (PhysProof/Util/AssertNotAxiom.lean:84) checks `(collectAxioms X).contains Y`. On both lines
`PhysProof.stones_theorem_bijection_nontrivial_axiom` is a THEOREM, and `collectAxioms` returns axioms only, so the check is true whatever `X` rests on.
MEASURED, probe D5: THEIRS' line passes on OURS; D5b: the same form passes on a control theorem that provably USES the named theorem
(`l3a_ctrl_uses := fun … => PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum …`, then
`assert_not_axiom l3a_ctrl_uses uses PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum` → no error).
It could only fire if the name became an axiom again, which `assert_axiom_retired` already catches at the same spot, and
`assert_pure_kernel PhysProof.stones_theorem_unconditional` (OURS line) is strictly stronger. → do NOT carry; say so in a comment.

### 4.5 Resolved `PhysProof.lean`

Two files, both = OURS' file + additions only (`diff` vs OURS: 0 lines removed):

- `resolved/PhysProof.resolved.min.lean` (1000 lines, +32): OURS + `import PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport` at line 171
  (directly under OURS' line-170 BorelGradeUnbounded import; THEIRS' second BorelGradeUnbounded import is NOT added) + one comment-headed
  "Mac line" block of 12 `assert_pure_kernel` lines inserted between OURS' last Stone pin (`…spectralUnitaryGroup_eq_stoneUnitaryB`) and the
  `-- Run PhysProof linters` comment. Valid as soon as BorelSpectralSupport.lean is in the tree; needs nothing from L1/L2a.
- `resolved/PhysProof.resolved.full.lean` (1010 lines): min + the 10 CONDITIONAL lines of `resolved/PhysProof.conditional_pins.txt` (1 for L1, 9 for L2a),
  valid only once those units port the THEIRS-only declarations under their THEIRS names.

Accounting of THEIRS' 43 commands (MEASURED by script): 20 exact duplicates of OURS lines (dropped) · 11 carried in min · 10 conditional ·
1 re-pointed (`PhysProof.diag_representsBW` → `PhysProof.diagOpMax_representsBW`, OURS' name for the identical theorem) · 1 not carried (`assert_not_axiom`, §4.4).
THEIRS' 8 comment/blank lines are replaced by the block's own header comment.

Sanity checks (MEASURED):
- probe K: `import PhysProof` (OURS root) + resolved BorelSpectralSupport body + the min block verbatim → EXIT 0: all 12 pins pass.
- probe L: the min file itself, with the one import it cannot resolve yet replaced by the module's body inlined after the import block →
  EXIT 0, 39 s: every pin in the file passes, and `#lint only … in PhysProof` reports "Found 0 errors in 13143 declarations … All linting checks passed!".
  Baseline probe L0 (OURS' PhysProof.lean unmodified, same harness): EXIT 0, 40 s, "0 errors in 13136 declarations" — the +7 are the module's theorems.
- probe E: the 10 conditional names (and 3 more) are unknown on OURS today, so `full` cannot be checked until L1/L2a land. UNCHECKABLE here.
- probe M: THEIRS' `META/spectral-support-retirement-2026-09-27/Controls.lean` compiles against OURS' ItFromBitBridge (EXIT 0, pure-kernel prints), and the
  mutation needle `≤ ε * ‖y‖` that its `run-controls.py` asserts to occur exactly 3 times in BorelSpectralSupport.lean still occurs 3 times in the resolved module.

## 5. Resolution recipe (exact actions; also returned as structured output)

Run in the merge worktree `/home/mischa/projects/.physproof-merge-s913`, with `L=META/s913-mac-merge/understand/L3a`:

1. `cp $L/resolved/ItFromBitBridge.resolved.lean PhysProof/Targets/ItFromBitBridge.lean` (whole-file replace; do not resolve hunks in place — §2.0).
   Check: `grep -c -E '^(<<<<<<<|=======|>>>>>>>|\|\|\|\|\|\|\|)' PhysProof/Targets/ItFromBitBridge.lean` = 0; `grep -c BorelSpectralSupport PhysProof/Targets/ItFromBitBridge.lean` = 2 (two docstring lines, no `import`).
2. `cp $L/resolved/BorelSpectralSupport.resolved.lean PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean` (THEIRS' file + provenance docstring + dashboard `blocks:`/`relevance:`).
3. `cp $L/resolved/PhysProof.resolved.min.lean PhysProof.lean`, then append after the line `assert_pure_kernel PhysProof.BorelPVM.norm_offDiagOpB_sub_unbOpB_sq`
   exactly those lines of `$L/resolved/PhysProof.conditional_pins.txt` whose declaration L1/L2a ported under that name
   (if all 10 were: `cp $L/resolved/PhysProof.resolved.full.lean PhysProof.lean`).
4. `PhysProof/Util/AxiomCarriers.lean`: no action (worktree copy is byte-identical to OURS; THEIRS never changed it).
5. `git add` the three files; build check after ALL units have resolved: `lake build PhysProof.Analysis.UnboundedOperator.BorelSpectralSupport PhysProof.Targets.ItFromBitBridge` then the root.

## 6. Verdict on the working hypothesis for this unit

HOLDS, with four refinements:
1. "Start from OURS' file" must mean the whole file. In ItFromBitBridge.lean git already merged three THEIRS regions outside the markers (§2.0), and
   the auto-merged PhysProof.lean is OURS + all of THEIRS' additions. Neither is OURS.
2. The auto-merged PhysProof.lean does not build: 13 pinned constants do not exist on OURS (probe E). It is the one "clean" file in this unit that is wrong.
3. "Port every Mac declaration OURS lacks" over-ports once: `PhysProof.diag_representsBW` is OURS' `diagOpMax_representsBW` letter for letter in statement
   and proof; porting it would put one theorem under two names. Refine to "…unless an OURS declaration has the same statement and proof".
4. Two pieces of THEIRS PROSE carry content OURS lacks and are carried by hand: the scope caveat on the retired theorem ("conditional on the given
   representation … does not construct an all-sets measure") and the leaf pins. No THEIRS proof is lost: BorelSpectralSupport.lean stays, whole.
No evidence that THEIRS' version of any colliding declaration should win in these files: the one colliding declaration has the identical statement
on both sides and both bodies are pure kernel; OURS' file has 12 further declarations THEIRS' lacks.


## 7. Controls and limits

- probe G0 (`probes/probeG0_IFBB_OURS_baseline`): OURS' ItFromBitBridge.lean unmodified, same harness → the same 5 warnings as probe G, shifted by the
  14 inserted docstring lines. The resolved file adds no message.
- NOT checked (UNCHECKABLE in this phase, no `lake build`): that `BorelSpectralSupport.olean` builds under lake in the merged tree (probes compile the
  source against OURS' oleans, which is the same elaboration but not the same command); `PhysProof.resolved.full.lean` (needs L1/L2a's ports);
  the merged tree's `make integrity` / dashboard lints; whether L1 keeps OURS' `BorelGradeUnbounded.lean` import list (the module needs
  `assert_pure_kernel`, i.e. `PhysProof.Util.AssertPureKernel`, in BorelGradeUnbounded's closure — OURS' line 192 imports it; THEIRS' BGU reaches it some other way).
- Read-only footprint: every file this unit created is under `META/s913-mac-merge/understand/L3a/`; `git status` of the unit's four tracked paths is unchanged
  (`M  PhysProof.lean`, `A  …BorelSpectralSupport.lean`, `UU …ItFromBitBridge.lean`); main checkout `PhysProof/` untouched.

## 8. Addendum for L1 (cross-unit, MEASURED by `git diff main -- PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean` in the worktree)

The worktree's `DiagonalRepresents.lean` is staged `M` with NO conflict, and is OURS + THEIRS' additions:
`+import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded` (worktree :131) and a 37-line tail declaring `PhysProof.diag_representsBW`,
`PhysProof.diagOpMax_eq_unbOperatorB`, two `assert_pure_kernel` lines and one `example` (RepresentsBW ∧ `(diagOpMax (n ↦ n)).domain ≠ ⊤`).
With OURS' `BorelGradeUnbounded.lean` canonical (its :191 imports `DiagonalRepresents`; its :1343/:1351 declare `diagOpMax_representsBW` and
`diagOpMax_eq_unbOperatorB`) this is an import cycle AND a duplicate declaration. The root pin in `PhysProof.resolved.min.lean` therefore names
`PhysProof.diagOpMax_representsBW`. If L1 resolves the other way round (keeps THEIRS' names in DiagonalRepresents.lean and removes OURS' from
BorelGradeUnbounded.lean), change that one pin line back to `assert_pure_kernel PhysProof.diag_representsBW`. THEIRS' `example` (the unboundedness
control) has no counterpart in this unit's files; L1 should carry it next to `diagOpMax_representsBW`.

Other THEIRS files that name this unit's module and belong to other units: `PhysProof/Axioms/MathLibDebt.lean`:754 (comment "uses BorelSpectralSupport.lean:
bounded-band truncation, the sharp…"), `scripts/detect-allsets-quantification.py`:240 ("original signature using BorelSpectralSupport"), both conflicted (UU):
in the merged tree the retired theorem's body is the §10 route, so a registry string saying it "uses BorelSpectralSupport" would be false; say
"proved from BorelGradeUnbounded.lean §10; independent second proof in BorelSpectralSupport.lean". `dashboard/src/html/client-app.js`:12766 and
`dashboard/src/html/spectral-gap.html`:114 key on the module PATH `PhysProof/Analysis/UnboundedOperator/BorelSpectralSupport.lean` — evidence that the
module must stay at that path.
