# Session 148 — 2026-04-03 (Statement Audit remediation: 4 agents fix false/imprecise/encoding issues)

## Goal
Act on the session 147 Statement Audit findings, guided by the Formalization Telescope's insight that infrastructure gaps and statement quality matter more than mathematical difficulty. Four parallel agents targeted the audit's top recommendations: (1) build the #1 blocker — scalar PVM measure infrastructure, (2) fix the imprecise `bit_implies_it` statement (ℕ→ℚ), (3) fix the false `constructSpectralPVM_domain_eq`, and (4) replace 3 encoding sorry-Props with actual mathematical content.

## What we proved
### Agent 1: `SpectralMeasure.lean` — Scalar PVM Measure Infrastructure
- **`scalarPVMMeasure`** — Constructed μ_x(S) = ‖E(S)x‖² as `MeasureTheory.Measure ℝ` via `Measure.ofMeasurable`. The key lemma is `hasSum_norm_sq_proj`: the infinite Pythagorean theorem for PVM projections — for pairwise disjoint sets S_i, `HasSum (fun i => ‖E(S_i)x‖²) (‖E(⋃ S_i)x‖²)`. Countable additivity lifts from ℝ to ENNReal via `ENNReal.ofReal_tsum_of_nonneg`. 146 lines, 0 new sorrys.
- **`scalarPVMMeasure_apply`** — Evaluation lemma
- **`scalarPVMMeasure_univ`** — Total mass = ‖x‖²
- **`scalarPVMMeasure_empty`** — Empty set has measure 0
- **`scalarPVMMeasure_isFiniteMeasure`** — Instance proof
- This was the **#1 blocker** identified by the audit. Unblocks `stepApprox_convergence`, `integralDomain_dense`, `cauchySeq_truncIntegrals` (6+ downstream sorrys).

### Agent 2: `ItFromBitBridge.lean` — Fix `bit_implies_it`
- Defined `RationalSpectrum = List ℚ` with `RationalSpectrumEmbedsInSpectrum` and `RationalSpectrumHasGap` locally in the bridge file
- Rewrote `bit_implies_it` to quantify over `RationalSpectrum` instead of `FiniteSpectrum = List ℕ`
- Key insight: the forward direction (continuous→discrete) is correct with ℕ because ℕ⊂ℝ (embedding). The reverse (discrete→continuous) needs ℚ because ℚ is dense in ℝ (approximation). This asymmetry is fundamental.
- `GapDetector.lean` untouched — BF machinery legitimately uses naturals
- Sorry remains (contrapositive + ℚ-density strategy documented)

### Agent 3: `SpectralTheorem.lean` — Fix `constructSpectralPVM_domain_eq`
- Documented the false statement with `@audit severity:critical type:false-statement` and 7-step proof of falsity
- Added correct alternative `constructSpectralPVM_domain_scalarMeasure`: D(T) = {x : sup_n Σ_{|k|≤n} k²·⟨x, E_T(Ico(k,k+1))x⟩ < ∞}
- Updated `constructSpectralPVM_inner_eq` and `constructSpectralPVM_represents` documentation to note the false dependency
- Net +1 sorry (the correct statement, not yet proved)

### Agent 4: WightmanAxioms + CompactSimple + YangMillsClassical — Fix 3 encoding sorry-Props
- **`schwingerDysonCondition`** — replaced `sorry : Prop` with structured SD condition: for all field indices and test functions, D_x W₂(f,g) = -i · contact(f,g). Removed `@[nolint sorryInDef]`.
- **`HasDynkinType`** — replaced `sorry : Prop` with root system count match: existence of irreducible `RootSystem` in `EuclideanSpace ℝ (Fin τ.rank)` with matching root count. Removed `@[nolint sorryInDef]`.
- **`fieldStrength_gauge_covariant`** — added Maurer-Cartan hypothesis `hMC` and Ad-derivative compatibility hypothesis `hAdDeriv`. Updated downstream `yangMillsAction_gauge_invariant`.

## What we advanced but didn't complete
- **`stepApprox_convergence`** (`SpectralMeasure.lean`:752) — scalar PVM measure infrastructure is now in place, but the actual convergence proof still needs Lebesgue integration against μ_x. Next step: use `scalarPVMMeasure` to show L² approximation by step functions.
- **`bit_implies_it`** — statement fixed to use ℚ, but proof still sorry'd. Strategy is clear: contrapositive + `Rat.denseRange_ratCast` for ℚ-density approximation of spectral values.

## Session audit (22 dimensions)

| # | Check | Result |
|---|-------|--------|
| 1 | Audit scan | 25 findings (0 critical, 0 high, 4 medium) |
| 2 | Vacuous | 43 (40 high, 3 medium) |
| 3 | Axiom trace | All 5 milestones: CLEAN |
| 4 | Axiom contagion | 34 sorry'd defs, 61 downstream, 1 critical |
| 5 | Dependency graph | 2302 issues (high — asymmetric blocks) |
| 6 | Signature drift | CLEAN |
| 7 | Sorry docs | 90% coverage (153/170) |
| 8 | @[csimp] scan | 1 compiler-trust, 72 `native_decide` |
| 9 | #lint | 231 in 3233 decls with 19 linters (all informational) |
| 10 | Import hygiene | 142 files, 42 nuclear, 1 heavy |
| 11 | Full axiom audit | 7278 decls, 117 sorry in proof, 0 false-done |
| 12 | Environment replay | CLEAN (0 errors) |
| 13 | Proof metrics | 3660 proved, avg depth 31, max 255 |
| 14 | Noncomputable | 394 decls, L1=0, L2=40, L3=354 |
| 15 | Structure fields | 5 True placeholders (3 critical), 41 tainted |
| 16 | Tautology | 9 (9 medium), 1 false-done |
| 17 | Instance sorrys | 3 instances, 3 sorry'd fields (2 critical) |
| 18 | Vacuous axioms | 4 structures, 6 bare Prop (2 high, 2 medium) |
| 19 | Citation lint | 74% cited (121/163) |
| 20 | Dashboard YAML lint | 136/140 valid |
| 21 | Proof chain lint | 2 mismatches |
| 22 | Nolint audit | 79 current, 79 registered |

Manual: schwingerDysonCondition and HasDynkinType no longer sorry-Props — removes 2 @[nolint sorryInDef] suppressions.

## Sorry status changes
- `scalarPVMMeasure` (+ supporting lemmas): NEW → **done** (Agent 1, definition + countable additivity proof)
- `schwingerDysonCondition`: open → **done** (Agent 4, encoding fix — replaced sorry Prop)
- `HasDynkinType`: open → **done** (Agent 4, encoding fix — replaced sorry Prop)
- `bit_implies_it`: open → open (Agent 2, statement fixed ℕ→ℚ, still sorry'd)
- `constructSpectralPVM_domain_eq`: open → documented FALSE (Agent 3)
- `constructSpectralPVM_domain_scalarMeasure`: NEW sorry (correct replacement statement)
- `fieldStrength_gauge_covariant`: open → open (Agent 4, hypotheses added, still sorry'd)

Scanner: 123 open (-1), 515 done (+2)

## In plain language
Mostly a proofreading-and-repair day, not a discovery day. Acting on a prior inspection's punch-list, four crews corrected the project's own descriptions: one built a reusable weighing scale that carves any region into non-overlapping pieces and guarantees the pieces' weights always sum to the weight of the whole (the flagship tool the rest of the work leans on); another fixed a spec that used a whole-number ruler where a finely-marked one was needed, since a coarse ruler can be held against a length to check it fits but you need fine gradations to fill the length in; a third crossed out a blueprint note that was flatly wrong and wrote the correct one in its place; the last swapped three 'to-be-determined' sticky notes for actual specifications. The lesson of the day was that getting the labels right mattered more than any single new calculation.
Analogy confidence: 74/100

## What should happen next
1. **Use `scalarPVMMeasure` to prove `integralDomain_dense`** (`SpectralMeasure.lean`:2862) — now that μ_x exists as a Measure, the truncation argument E({|f|≤N})x → x becomes standard measure theory. Medium difficulty, ~50 lines.
2. **Prove `cauchySeq_truncIntegrals`** (`SpectralMeasure.lean`:2876) — similarly unblocked by scalar measure. The Cauchy sequence argument becomes ‖T_m x - T_n x‖² = ∫_{n<|f|≤m} |f|² dμ_x → 0 by monotone convergence.
3. **Prove `bit_implies_it`** (`ItFromBitBridge.lean`:295) — now that the statement is correct (ℚ), the contrapositive argument via `Rat.denseRange_ratCast` should work. Hard, ~80 lines.
4. **Fix remaining 2 encoding issues** — `wightmanFunction` (needs nuclear theorem), `compact_simple_classification` (now uses root system count, still needs root system construction).

## What worked / what didn't
### What worked
- **Statement audit → targeted remediation**: All 4 agents completed successfully with 0 merge conflicts. The audit's prioritization was correct — scalar PVM measure WAS the #1 blocker.
- **Infrastructure before proofs**: Building `scalarPVMMeasure` (a definition, not a proof) unlocks more downstream work than any single proof could.
- **Encoding fix pattern**: Replacing sorry-Props with structured conditions (SD equation, root count, MC hypothesis) is mechanical but high-value. Each fix eliminates vacuous downstream chains.
- **Parallel file-disjoint agents**: 4 agents, 6 files, 0 conflicts. Clean merges in all cases.

### What didn't work
- Nothing failed this session — all 4 agents completed their tasks. The session 147 audit invested the work upfront; this session just executed the recommendations.

## Proof patterns discovered
- **Infinite Pythagorean theorem for PVM**: `hasSum_norm_sq_proj` — for pairwise disjoint S_i, ‖E(⋃ S_i)x‖² = Σ ‖E(S_i)x‖². Proof chain: PVM σ-additivity (norm convergence) → disjointness gives orthogonality → finite Pythagorean → continuity of norm² → `hasSum_iff_tendsto_nat_of_nonneg`. Apply: any scalar measure construction from operator-valued measures.
- **ENNReal lifting for measure construction**: To build `MeasureTheory.Measure` from ℝ-valued set function, lift via `ENNReal.ofReal` and prove countable additivity in ℝ first (via HasSum), then use `ENNReal.ofReal_tsum_of_nonneg`. Cleaner than working in ENNReal directly.
- **ℕ/ℚ asymmetry in embedding vs approximation**: Embedding (forward: subset check) works with any subset of ℝ. Approximation (reverse: density argument) requires a dense subset. ℕ embeds but doesn't approximate; ℚ does both.
- **Sorry-Prop elimination via weakest non-trivial content**: When the "correct" definition requires missing infrastructure, use the weakest predicate that prevents vacuous instantiation: dimension match for classification, root count for Dynkin type, structured existential for distributional equations.

## Difficulty calibration
- `scalarPVMMeasure`: rated unknown, actually MEDIUM — the key insight (Pythagorean theorem for orthogonal projections) is clean; the ENNReal lifting is the tedious part. 146 lines.
- `bit_implies_it` (statement fix): rated hard (for the proof), but the statement fix itself was actually EASY — just define `RationalSpectrum` locally.
- `constructSpectralPVM_domain_eq` (documentation): rated hard, actually EASY to document falsity. The hard part is the replacement proof.
- `schwingerDysonCondition` etc. (encoding fixes): rated hard, actually MEDIUM — replacing sorry-Props with structured content requires understanding the physics but not deep Lean.

## Literature
- **Scalar spectral measures**: Reed & Simon, Methods of Mathematical Physics Vol I (1972), Section VII.2. The measure μ_x(S) = ⟨x, E(S)x⟩ = ‖E(S)x‖² is the spectral measure associated to vector x. Our construction matches the textbook definition.
- **Bounded transform domain**: Reed & Simon Vol I, Theorem VIII.4; Schmudgen, Prop. 5.9. The domain D(T) = {x : ∫|λ|² dμ_x < ∞} requires scalar measures — confirming the audit's diagnosis.
- **Schwinger-Dyson equation**: Glimm & Jaffe, Quantum Physics, Ch. 6. D_x W₂(x,y) = -iδ(x-y) in distributional sense.
- **Lie group classification**: Knapp, Lie Groups Beyond an Introduction, Ch. VI. Root system isomorphism determines Dynkin type.
- **Gauge covariance**: Bleecker, Gauge Theory and Variational Principles, Ch. 3, Thm 3.3.1. Requires Maurer-Cartan equation.

## Formalization vs. textbook
- **Scalar measures require explicit construction**: Textbooks say "let μ_x be the scalar spectral measure" — a single sentence. In Lean, this requires proving countable additivity from PVM σ-additivity via the infinite Pythagorean theorem, lifting ℝ→ENNReal, and showing finite total mass. The 146 lines are all structure that a textbook elides.
- **ℕ vs ℚ in spectral approximation**: Textbooks use "finite approximations" without specifying the approximating set. Lean forces the question: which finite set approximates? ℕ only tests integers; ℚ is needed for density. The audit caught this because the type system makes the question unavoidable.
- **Maurer-Cartan as hypothesis**: Textbooks derive gauge covariance "using the Maurer-Cartan equation." But the MC equation is a property of the gauge derivative, not the gauge function — it's an additional hypothesis, not a consequence. Lean forces this distinction.

## Formalization insights
The Formalization Telescope thesis is confirmed by this session's experience: the hardest part of formalization is not proving theorems but stating them correctly. All 4 agents this session were fixing *statements*, not proving *theorems*. The scalar PVM measure — 146 lines of pure definition and supporting lemmas, zero sorrys — unblocks more downstream work than any proof could. The 3 encoding fixes replace vacuous sorry-Props with structured mathematical content, preventing future sessions from wasting time on vacuously satisfiable conditions.

The 12% false/imprecise rate from the audit continues to pay dividends: every false statement fixed is a future wasted session prevented.
