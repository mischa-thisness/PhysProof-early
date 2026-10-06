# findings — refute-identify-I4-a

## F1 — all six cited locations reproduce (REASONED, side-by-side read)
- BorelGradeUnbounded.lean:2015 `theorem mul_bound_of_le`, :2022 `theorem indicator_mul_measurable`, :2027 `theorem indicator_mul_bound` (public, `namespace BorelPVM`); NOT present in parent tree 4ca183f9f (grep on `git show 4ca183f9f:…` empty) — new in b17079352.
- SpectralMeasure.lean:3274 `private theorem indicator_mul_bound`, :3281 `private theorem indicator_mul_meas`, :3395 `private theorem mul_bound`.
- BorelGradeCalculus.lean:1465 `private theorem indicator_mul_boundB`, :1473 `private theorem indicator_mul_measB`, :1624 `private theorem mul_boundB`.
- Statements identical up to binder/hypothesis renaming (hb→hg, h→ht); proof bodies identical token-for-token modulo those names. "proof for proof" is accurate.
- Each triple is used only inside its own file (SpectralMeasure:3304–3534, BorelGradeCalculus:1502–1861, BorelGradeUnbounded:2055–2180).

## F2 — the finding's SUGGESTED FIX is infeasible as written (REASONED, import graph + direct imports)
- Import direction: SpectralMeasure ⟶ BorelGradeCalculus ⟶ BorelGradeUnbounded (upstream→downstream). `.module-import-graph.json` reachability: BGC→SM True, SM→BGC False, BGU→SM True, BGU→BGC True.
- "Make the BorelGradeCalculus copies public and delete the other two" would delete SpectralMeasure's private copies, which are used at SpectralMeasure.lean:3304/3318/3366/3368/3455/3456/3528/3534; SpectralMeasure cannot import BorelGradeCalculus (cycle). The fix as written breaks the build.
- The feasible direction is the reverse: make the MOST UPSTREAM copies public (SpectralMeasure's `indicator_mul_bound` / `indicator_mul_meas` / `mul_bound`, or move all three to an even more upstream helper module) and delete the BorelGradeCalculus and BorelGradeUnbounded copies.

## F3 — duplication confirmed at kernel level (KERNEL-CHECKED)
Probe `lensR_01_helper_identity.lean`, rc=0, no "declaration uses 'sorry'". Via Batteries `open private … from <Module>`:
- (K1) `sm_mul : MulStmt := @mul_bound`, `sm_meas : MeasStmt := @indicator_mul_meas`, `sm_bnd : BndStmt := @indicator_mul_bound` — the private SpectralMeasure constants inhabit the spelled-out statements of the three public s913 helpers.
- (K2) `bgc_mul/bgc_meas/bgc_bnd` — same for the private BorelGradeCalculus constants `mul_boundB/indicator_mul_measB/indicator_mul_boundB`.
- (K3) `mathlib_mul : MulStmt := fun _hCa ha hb t => norm_mul_le_of_le (ha t) (hb t)` — Mathlib (`Mathlib/Analysis/Normed/Ring/Basic.lean:211`) already subsumes ALL THREE `mul_bound*` copies, with the `0 ≤ Ca` hypothesis unused.
- (K4) `bnd_without_hC` — the `0 ≤ C` hypothesis of `indicator_mul_bound` is derivable from `∀ t, ‖g t‖ ≤ C` (via `(norm_nonneg _).trans (hg 0)`); redundant in every copy.
- `#print axioms` on all 11: [propext, Classical.choice, Quot.sound].
- Mechanical reproduction of "proof for proof": after renaming hypothesis names, SM vs BGC bodies are byte-identical; BGC vs BGU differ only in line wrapping (scratchpad diff).
- No mutant/falsity control applies: the claim is a syntactic identity; K1/K2 are its positive kernel form.

## F4 — severity and framing (REASONED)
- Finding rated `low`. Harness rubric (rule 6) lists "a duplicate lemma" under `medium`. Corrected: medium by rubric, at its low boundary (three 3-line helpers, no soundness content; the SM/BGC pair was already a duplicate before s913 — b17079352 added the third copy, and could not reuse either earlier copy without a multi-file change to upstream modules, since both are `private`).
- Claim "the public s913 copy is the only reusable one": TRUE (private constants are unnameable outside their file; the probe needed Batteries `open private` to reach them).
- Landing prose makes no claim of novelty for §12.A ("Symbol helpers"); no prose overclaim.
- The earlier land-verify identify lens (I2, `lensX_02_duplicates.lean`) ran before §12.A existed (parent 4ca183f9f has no §12.A) — this finding is new, not a duplicate of a prior finding.

## VERDICT
refuted = false (claim reproduces, kernel-confirmed). Corrected severity: medium (rubric). The SUGGESTED FIX is defective: it points the consolidation DOWNSTREAM (BorelGradeCalculus) and would delete SpectralMeasure's copies, which SpectralMeasure's own proofs use at :3304–3534 and which cannot import BorelGradeCalculus (SpectralMeasure ⟶ BorelPVM ⟶ BoundedBorelIntegration ⟶ BorelGradeCalculus). Corrected fix: (a) replace all three `mul_bound*` copies by Mathlib `norm_mul_le_of_le` (K3), (b) make the two SpectralMeasure indicator helpers public (or `export private`), delete the BorelGradeCalculus and BorelGradeUnbounded indicator copies, optionally dropping the redundant `0 ≤ C` (K4); three-file change ⇒ worktree `lake build`, later hygiene commit.
