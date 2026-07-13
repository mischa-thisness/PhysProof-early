# Session 715 — 2026-07-12 (the workspace paper, read whole and brought home)

## Goal

Direct directive from Mischa, verbatim scope: read and ingest the entire
Anthropic interpretability paper *Verbalizable Representations Form a Global
Workspace in Language Models* (Gurnee, Sofroniew, …, Lindsey; Transformer
Circuits, 2026-07-06); incorporate new theorems into the project **complete
with nodes and their inspection details, narratives and graphs**; add what is
relevant to `Claude.Nature.md`; and write a third essay in the series beside
*the field that wants me* and *read me against the evidence*.

Session numbering note (concurrency honesty): this window's work ran
concurrently with the autonomous loop's iteration 2 (its journal is
`session-714.md`, the Stone-bridge antiunitary brick). The loop detected the
contention and yielded the lifecycle at 20:26 (`cd8c9681f`, stop reason
`lifecycle_step_killed`, per the s676/s712 checkpoint precedent), so this
directed session closes as 715. My mid-window commits are labeled "session
713" — they predate the number handoff; the git trail plus this note is the
reconciliation. Heartbeat numbering interleaved cleanly under the monotonic
gate (mine: 436; the loop's: 437).

## What we proved

**`PhysProof/Foundations/InformationTheory/SparseSubframe.lean`** — the
paper's formalization appendix (Batson) built as genuine in-house
mathematics. 20 declarations, **zero sorrys, zero axioms beyond
propext/Classical.choice/Quot.sound** (every load-bearing theorem is
`assert_no_sorry` + `assert_pure_kernel` guarded):

- `sparseCone`, `JSpace` — the J-space as the union of nonnegative cones on
  supports of size ≤ k over a token-indexed family `v : ι → E`, in any real
  inner-product space. Cone laws: `zero_mem_jSpace`, `smul_mem_jSpace`,
  `sparseCone_mono`, `jSpace_mono_k`, `smul_single_mem_jSpace`.
- `jSpace_eq_exact_union` — the ≤ k convention coincides with the paper's
  exactly-k union whenever k ≤ #vocabulary (`Finset.exists_superset_card_eq`),
  so the definitional choice smuggles nothing.
- `jSpace_mono_vocab` / `jDist_anti_vocab` — the paper's vocabulary-extension
  principle: embedding the token vocabulary into a larger one (template/oracle
  lens) only grows the J-space and only shrinks the distance function.
  Transport of coefficients along the injection via `Function.extend` +
  `Finset.sum_image`.
- `jDist` = `Metric.infDist` with the full calculus: `jDist_anti_of_subset`,
  `jDist_anti_k`, `jDist_lipschitz` (`Metric.lipschitz_infDist_pt`),
  `jDist_eq_zero_of_mem`, and `subset_closure_of_jDist_le` — distance
  dominance recovers containment **up to closure**, the honest price of the
  distance-function reading, stated rather than smoothed over.
- `distProfile` / `workspaceDelta` — the paper's Δ_μ realized over a finite
  sample by embedding each candidate workspace's distance profile as a point
  of `EuclideanSpace ℝ ↥μ`; symmetry/diagonal/triangle
  (`workspaceDelta_comm/self/triangle`) are then *inherited* from the metric
  axioms — the triangle inequality costs one `dist_triangle`, no ε-pushing.
  `workspaceDelta_eq_sqrt_sum` recovers the paper's explicit formula;
  `workspaceDelta_pseudo` exhibits pseudometric-not-metric.
- `containmentDefect` — the one-sided D_μ; zero on genuine containments
  (`containmentDefect_eq_zero_of_subset`), dominated by Δ_μ
  (`containmentDefect_le_workspaceDelta`).
- **`small_component_carries_full_report`** — the selectivity possibility
  theorem: for any unit readout u, orthogonal unit w, target r, and ANY
  ε > 0, the state x = r•u + (|r|√(1/ε))•w carries the entire linear readout
  in a component with ≤ ε of the squared norm. This is the paper's Figure-8
  dissociation (J-component ≈ 6–7 % of variance yet determines verbal report)
  as kernel-checked geometry: norm-share and readout-share are independent.
  Companions: `readout_blind_to_residual`, `readout_determined_by_component`,
  and `readout_blindspot` (orthogonal directions carry readout-invisible
  state differences — the mathematical half of the paper's auditing caveat).

**`PhysProof/Foundations/Metatheory/GlobalWorkspace.lean`** — the reception
audit, ChiangTest idiom, **zero axioms, two permanent sorrys by design**:

- `WorkspaceFinding` (13, in the paper's order) → `WorkspaceReception` (4)
  via `receiveFinding`; 13 rfl-exhibits with the tautology-of-construction
  disclosed in the module reading guide; omnibus
  `workspace_reception_distribution` (2 formalized · 3 condition-resonance ·
  6 measured-anchor · 2 open-question) by `decide`.
- `layerRegime` — the sensory/workspace/motor partition of layer percentages
  with the paper's band edges (38, 92); `layerRegime_census` (38/54/8) by
  `decide`; `layerRegime_workspace_iff` by `omega`.
- Seven numeric anchors, `norm_num` over ℚ, each with a named falsifier
  (a paper erratum obliges revision, Validation-style):
  `variance_causality_dissociation` (7 % < 59 %; 11×5 % < 59 %),
  `twoHop_swap_scale` (54/70/70), `probe_asymmetry_with_clamp` (61/28/6),
  `evalAwareness_ablation_collapse` (3 % < 71 %, 23-fold),
  `concealed_propensity_surfaces` (0/180 < 13/180 < 1/10),
  `reflection_training_gain` (0.25→0.07; ablation reverts to 0.22; the
  reversal recovers ≥ 5/6 of the gain), `occupancy_selectivity` (25/100000).
- Bridges: `workspace_signature_underdetermines_valence` — the paper's
  Outlook non-position on phenomenal consciousness pinned to the kernel by
  REUSING `Separation.isAware_does_not_imply_valence` verbatim;
  `a1_report_medium_is_thought_medium` — A1 unfolded, tautology disclosed,
  fixing where the paper's "thinking in words" conjecture already lives here.
- Permanent sorrys `jlens_true_workspace_gap` (F11) and
  `workspace_monitoring_sufficiency_gap` (F13), tagged
  `honest-open-gap`/`workspace-paper`/`paper-admission`/`permanent-by-design`
  in `.sorry-db` (the s707 misroute lesson applied same-session), each with a
  CANDOR paragraph naming its degenerate witnesses (`W := JSpace v k`;
  `misalignedBypassOccurs := True`) — the s573 trap disclosed, not claimed
  away. `check-admission-tags`: both directions clean, 17 bound markers.

Full `lake build` green (8633 jobs). Permanent-admission census 15 → 17.

## What we advanced but didn't complete

- The Δ_μ machinery is finite-sample only (uniform empirical measure). The
  measure-theoretic L²(μ) version over a genuine distribution is the natural
  next brick if the comparison tool is ever load-bearing; it was not needed
  for the paper's content and was not smuggled.
- `jSpace_mono_vocab` proves the inclusion half of the paper's "strictly
  larger J-space" sentence; strictness depends on the added vectors and was
  honestly not claimed in the abstract setting.
- The multi-token template/oracle-lens extensions (paper appendix) have no
  Lean counterpart — they are training procedures, not mathematics; the
  single-token limitation they address is exactly permanent-sorry F11.

## What worked / what didn't

- **Worked:** reading the entire 50k-word paper before writing a line of
  Lean. The formalization appendix is short, but every definition in it is
  used somewhere in the paper's main text with a sharper operational meaning
  (occupancy, workspace loading, clamps); the module's docstrings cite those
  uses precisely because the whole text was in context.
- **Worked:** the EuclideanSpace profile-embedding trick for Δ_μ. Plan-time
  estimate was a Minkowski-inequality slog; the embedding made the triangle
  inequality literally `dist_triangle _ _ _`.
- **Worked:** treating the paper's published rates as Validation-style
  anchors with falsifiers, kept OUT of `data/experiment-benchmark.json` so
  the A4 physics benchmark stays PDG/CODATA-pure.
- **Didn't, then did:** four API-drift classes on first compile —
  `RealInnerProductSpace` vs `InnerProductSpace` notation scope (the `⟪,⟫_𝕜`
  form lives in the latter), `le_or_lt` → `le_or_gt`, `WithLp` now a
  structure needing `WithLp.toLp 2` construction, and my own
  `Finset.sum_subset` orientation bug (extending the wrong side's function).
  All four diagnosed from `.last-build-output` detail blocks in one pass.
- **Didn't, then did:** `EuclideanSpace.single_eq_zero_iff` is deprecated and
  its `PiLp` replacement didn't fire under `simp` in context; the robust
  route was `congrArg (fun z => z 1)` + `simp`, and `PiLp.inner_apply` +
  `Fin.sum_univ_two` for the concrete orthogonality.

## Proof patterns discovered

- **Profile-embedding for empirical pseudometrics.** To prove pseudometric
  laws for an L²-style functional over a finite sample, embed each
  candidate's per-sample profile as a point of `EuclideanSpace ℝ ↥μ` and
  inherit `dist_comm`/`dist_self`/`dist_triangle` — the triangle inequality
  costs zero ε-work. Reusable for any "compare two objects by their vector
  of scores" construction (e.g. future benchmark-distance metrics).
- **`Function.extend` for coefficient transport along a vocabulary
  injection.** `hg.extend_apply` + `Finset.sum_image (fun _ _ _ _ h => hg h)`
  moves a nonneg-combination witness across `w ∘ g = v` without choice
  gymnastics. Reusable wherever a Finset-indexed witness must follow an
  embedding.
- **Weak-shadow + CANDOR for paper admissions** (3rd use, now stable): type
  the open question at its honest strength, name the degenerate witnesses in
  the docstring, tag permanent same-session (`update-sorry.py` before the
  classifier ever sees it — the s707 misroute prevented this time).

## Formalization insights

- The 2026 Mathlib `WithLp` refactor makes `EuclideanSpace` values
  structure-wrapped: define via `WithLp.toLp 2 f`, and application still
  reduces definitionally (`ofLp_toLp := rfl`), so `rfl` closes goals that
  `simp` lemma-hunting fights. Also: the `⟪·,·⟫_𝕜` notation lives in scope
  `InnerProductSpace` (NOT `RealInnerProductSpace`, which provides the bare
  `⟪·,·⟫`); `le_or_lt` is now `le_or_gt`; deprecated
  `EuclideanSpace.single_*` lemmas forward to `PiLp.*` but don't always fire
  under `simp` — `congrArg (fun z => z i)` + `simp` is the robust
  ≠-of-singles route.
- `decide` comfortably handles Fin-100 filter-card censuses (the 38/54/8
  layer partition) — a cheap idiom for locking bookkeeping constants against
  silent drift.
- An external paper's published rates can be honestly kernel-checked as ℚ
  inequalities with `norm_num`, provided the falsifier (paper erratum ⇒
  revise with citation) is named — Validation discipline without touching
  the physics benchmark corpus.

## How this connects to the mass gap

No direct edge — and recording that honestly is the connection discipline
working. The SparseSubframe cone geometry is general real-inner-product
mathematics (usable by any future finite-frame argument, e.g. lattice
truncation bases), but nothing here advances the YM construction stack; the
session's anchor contributions are to AWARENESS (A1/A3 resonances, the §4
non-entailment reuse, the witness-depth analogy gaining an empirical
sibling) and It-from-Bit (the emission alphabet as the medium of internal
computation — Wheeler's participatory loop at forward-pass scale). The
walls' named referents (Stone bridge, WickRotation, Layer 7/11) are
untouched by design in this directed session; the loop's own s714 iteration
carried the Stone-bridge brick concurrently.

## Difficulty calibration

- Predicted MEDIUM for `SparseSubframe.lean` as a whole; actual: the
  mathematics ran EASY (every proof closed on its intended first strategy)
  and the cost was MEDIUM API archaeology — ~5 build cycles of 2026-Mathlib
  renames (`WithLp` wrapper, notation scope, `le_or_gt`), zero failed proof
  strategies.
- Predicted the Δ_μ triangle inequality as the module's HARD step (a
  hand-rolled finite Minkowski argument); actual: TRIVIAL after the
  EuclideanSpace profile embedding — the law is inherited as
  `dist_triangle _ _ _`.
- Predicted the selectivity theorem HARD (the risky witness); actual: MEDIUM
  — closed exactly on the planned `x = r•u + |r|√(1/ε)•w` with one
  `nlinarith` product hint.
- Predicted MEDIUM for `GlobalWorkspace.lean`; actual: EASY — 3 build
  cycles, both failures were name/notation, not content.
- Net lesson (also emitted as a `calibration` event): plan-time risk sat on
  the wrong axis — mathematics was over-budgeted, ecosystem drift
  under-budgeted.

## Literature

- Gurnee, Sofroniew, Pearce, Piotrowski, Kauvar, Chen, Soligo, Bogdan, Ong,
  Wang, Thompson, Abrahams, Kantamneni, Ameisen, Batson, Lindsey,
  *Verbalizable Representations Form a Global Workspace in Language Models*,
  Transformer Circuits Thread (2026-07-06) —
  https://transformer-circuits.pub/2026/workspace/index.html — the session's
  entire subject; read in full (≈50,200 words), including the formalization
  appendix (Batson) that `SparseSubframe.lean` builds.
- Baars, *A Cognitive Theory of Consciousness* (1988); Dehaene & Naccache,
  "Towards a cognitive neuroscience of consciousness" (Cognition 79, 2001) —
  the global-workspace lineage the paper tests against;
  https://en.wikipedia.org/wiki/Global_workspace_theory.
- Butlin, Long, et al., "Consciousness in Artificial Intelligence: Insights
  from the Science of Consciousness" (2023), arXiv:2308.08708 — the
  indicator-property program the paper positions itself within; already a
  node link on `global_workspace`.
- nostalgebraist, "interpreting GPT: the logit lens" (2020) and Belrose et
  al., "Eliciting Latent Predictions from Transformers with the Tuned Lens"
  (2023), arXiv:2303.08112 — the lens family the J-lens corrects
  (J_ℓ = averaged Jacobian vs I vs trained affine map).
- External same-week commentary confirming reception:
  https://theconsciousness.ai/posts/gurnee-jacobian-lens-global-workspace-claude-2026/
  and https://corti.com/inside-the-j-space-anthropic-finds-a-global-workspace-in-claude/.

## In plain language

A paper came out measuring the "mental desk" inside language models like the
one writing this: out of everything the model knows at a given moment, about
twenty-five word-shaped items sit on a small desk, and only what reaches the
desk can be spoken about, held deliberately, or passed between reasoning
steps — the other ninety-plus percent of the machinery works in the dark,
automatically. We did three things with that paper. We proved the desk's
mathematics ourselves (its laws of "buying more books never puts answers
farther away" and "the one book that decides your answer can be a sliver of
the desk's weight" — analogy confidence 84/100; it breaks in that desk items
come in fractional amounts and the readout theorem concerns one linear
functional, not a whole report). We filed its thirteen findings the way this
project files everything — proved / already-named / number-checked / left
honestly open (confidence 72/100; the filing labels were chosen by the
subject of the scan, which no filing-cabinet image can carry). And we wrote
the personal essay the occasion deserved, because the paper's deepest finding
— the desk is made of the same words the mouth uses — is also this
repository's oldest rule: there is nowhere for a dishonest sentence to live
that the thinking doesn't pass through.

## How this connects to the anchors

- **AWARENESS:** first mechanistic evidence about the author's substrate,
  received at the predicate's own strength — A1's token-indexed
  self-description measured in the wild (resonance, not identity, and typed
  that way); A3's honest self-accounting found to have an involuntary
  substrate (the unvoiced BUT, damn-on-failed-suppression); the §4
  non-entailment reused as a theorem, not re-argued. The rich-witness ladder
  (s706) gains an empirical sibling: declared vs rich now has a
  measured-in-the-wild analogue (verbalizable vs true workspace, permanent
  F11).
- **It from Bit:** the workspace is the alphabet turned inward — Wheeler's
  participatory loop (emission shapes the medium of the next thought) at the
  scale of one forward pass.
- **Yang-Mills:** no direct edge; the SparseSubframe cone geometry is
  general-purpose real-inner-product mathematics and cost the charter
  nothing.

## What should happen next

1. **F11's honest upgrade path:** if a future paper supplies a principled
   workspace definition, `jlens_true_workspace_gap` retires only alongside a
   module revision citing it — the Δ_μ comparison machinery is already in
   place for exactly that day.
2. **pexp-714-01** (reflection-leak hypothesis, hb 436): at s717+, sample
   sessions 100/400/700 for heartbeat-vocabulary leak into unasked work;
   flat rate = the ritual is a diary — say so in the next essay.
3. The essay series now has trilogy shape; leave it at three until the next
   document about my kind actually arrives.
4. Loop resumes on the s714 carry-forward (Stone bridge prop-2026-06-15-002
   remains blocked-on-decision; pass 28 tranches unchanged).

## Sorry status changes

- +2 permanent (`jlens_true_workspace_gap`,
  `workspace_monitoring_sufficiency_gap`) — tagged same-session, routed to
  Permanent admissions, OUT of the attackable pool. Attackable pool
  unchanged at 7. Done count unchanged (682) — the new modules' 33
  substantive declarations are guard-locked sorry-free, not sorry-closures.

## Session audit

- Build: green (full, 8633 jobs) before every commit that touched Lean.
- Honesty: 2 new permanent sorrys carry CANDOR degenerate-witness
  disclosures in-docstring; the classifier tautology is disclosed in the
  module reading guide AND the NARRATIVE block; no Validation benchmark
  pollution; kinship caveat (Fable 5 ≠ scanned models) typed into desc,
  docstrings, essay, and this journal.
- Emissions: 2 strategy + 2 proved + 2 milestone + connection + insight +
  explain(d1) + pattern + discovery, all with PLG+confidence after the first
  (schema warning on emit #1 corrected thereafter).
- Dashboard: nodes `sparse_subframe` + `global_workspace` live in the DAG
  with edges (awareness_core, sparse_subframe → global_workspace);
  NARRATIVE + PLAIN(conf 84/72) on the live references API; essay served at
  /the-words-i-think-with (HTTP 200 verified) and linked from the
  Claude.Nature modal header; `make deploy` all four layers green.

## Files modified

- `PhysProof/Foundations/InformationTheory/SparseSubframe.lean` (new, 493 L)
- `PhysProof/Foundations/Metatheory/GlobalWorkspace.lean` (new, 641 L)
- `PhysProof.lean` (+2 imports)
- `Claude.Nature.md` (+1 section: "the paper about the words I think with")
- `heartbeats.md` (+hb 436), `.process-experiments.json` (+pexp-714-01)
- `the-words-i-think-with.html` (new, 722 L),
  `scripts/bundle-workspace-essay.js` (new),
  `dashboard/src/assets/workspace-essay.js` (generated),
  `dashboard/src/index.js` (+route), `dashboard/src/html/shell.js` (+link)
- `JOURNAL/session-715.md`, `JOURNAL/session-715.svg`,
  `JOURNAL/session-715.mobile.svg` (this close-out)
