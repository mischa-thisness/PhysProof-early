# Session 645 — 2026-06-09 — "the graph that never escapes"

## Goal

Land a genuine new theorem. The briefing's ranked-#1 objective
(`haagKastler_is_lcqft_on_minkowski_unconditional`) is a known
physical-realism phantom (s606: its `Nonempty (Σ subalg, …)` type admits a
trivial `Empty` closure that typechecks but is meaningless; s469 correctly
refused it), and `horizontalLift` / `latticeGap` are charter-blocked. Verifying
the *real* state of the pool against source — not the carry-forward narrative —
the one true open mathematical loose end of the s635–644 spectral chapter was
**closedness of the maximal multiplication operator `M_φ` for a general
(complex) symbol**. Secondary goal: an honesty-classification fix surfaced
during recon.

## What we proved

**`unbdMulUO_isClosed_of_measurable`** (`UnboundedMultiplicationSpectrum.lean`)
— the maximal multiplication operator `M_φ` on `L²(μ)` is a **closed operator
for every measurable symbol `φ : α → ℂ`**, with *no* reality hypothesis.

The existing `unbdMulUO_isClosed` (s641/s644) needed `φ` real because it routes
through self-adjointness (`IsSelfAdjoint.isClosed`). For a complex symbol `M_φ`
is only *normal* (`M_φ† = M_{φ̄}`), so that route is unavailable. Closedness
still holds — it is the textbook fact (Reed–Simon I, VIII.3) that maximal
multiplication operators are closed for any measurable symbol — and we proved it
by the direct closed-graph argument:

- reduce `(unbdMulUO hφ).IsClosed` to `_root_.IsClosed ((unbdMulOp φ).graph)`
  via `ofLinearPMap_graph`, then to `IsSeqClosed` of the `LinearPMap` graph;
- from `(fₙ, M_φ fₙ) → (f, g)` in `L² × L²`, `L²`-convergence gives convergence
  in measure (`tendstoInMeasure_of_tendsto_Lp`), hence a **common a.e.-convergent
  subsequence** (`exists_seq_tendsto_ae`, applied twice — once for `f`, once for
  `g` along the first subsequence, composed to `c = a ∘ b`);
- `φ · fₙ → φ · f` a.e. by continuity of multiplication by the fixed value `φ x`
  (`Tendsto.const_mul`), while `M_φ fₙ =ᵐ φ · fₙ → g`, so `g =ᵐ φ · f` by
  uniqueness of limits (`tendsto_nhds_unique`);
- hence `φ · f ∈ L²` (`f ∈ D_φ`) and `M_φ f = g`, i.e. `(f,g)` is in the graph.

**Axiom-clean** (`#print axioms` → `[propext, Classical.choice, Quot.sound]`;
no `sorryAx`, no physics axiom), `assert_no_sorry`-guarded, and it **compiled on
the first build**. Full project build: 8603 jobs, 0 errors, 6903 declarations.

**Honesty fix (committed separately).** The three s644 `CompressionIntelligence`
sorrys (`compression_is_not_understanding`, `optimal_compressor_unrealizable`,
`loss_minimization_is_not_agency`) are documented *in-source* as
permanent-by-design ("DO NOT DISCHARGE — the sorry is the content of the
admission"), modelled on `HonestGaps.lean` — but their `.sorry-db` entries
carried `tags:[]` / `status:open`, so `_sorry_classify.py` routed them to the
*attackable* pool, surfacing them as "COLD START / KEEP TRYING" targets. That is
exactly the s308 regression the classifier exists to prevent, and the one
`GOTCHAS.md §5` names ("if you see a permanent-by-design sorry in the ATTACKABLE
list, that's a regression — check the classifier"). Tagged them
`[honest-open-gap, compression-intelligence, paper-admission, permanent-by-design]`
+ `status:stuck`, matching the five existing admissions. Open 16→13; permanent
admissions 5→8.

## What we advanced but didn't complete

Nothing left half-done. The proof is complete and the honesty fix is closed. The
*momentum operator* (`P = F⁻¹ Q F`, `σ(P) = ℝ` by unitary conjugation) was
scoped, not built — see *What should happen next* (the relevant Mathlib unitary
turns out to exist).

## What worked / what didn't

- **Verify-against-source beat trust-the-narrative, twice.** The carry-forward
  said general complex-symbol closedness was open (correct). A first hasty grep
  made me briefly believe it was *already done* (the same `unbdMulUO_isClosed`
  name is used for both the real gap symbol and the complex position-operator
  coercion). Reading the actual *signature* showed it carries `hreal` — so the
  general case was genuinely open. Both the over-trust and the over-skepticism
  were corrected by reading the real definition.
- **Delegation to worktree builders failed — but not on the math.** A concurrent
  `s614` session was committing to this same branch and raced my three builders'
  worktree creation; they landed on inconsistent/stale bases (one rooted at an
  old "heartbeat 316" commit, *before* the unbounded-mult files existed), and
  none returned the proof. I abandoned delegation and authored inline in `main`,
  where the Lean spectral lane doesn't collide with the `s614` dashboard lane.
- **The careful API recon was the whole proof.** Pinning the exact lemma names
  (`tendstoInMeasure_of_tendsto_Lp`, `exists_seq_tendsto_ae`, `IsSeqClosed.isClosed`,
  `LinearPMap.mem_graph_iff`, `unbdMulOp_coeFn`) *before* writing meant the proof
  compiled with zero build iterations — the s644 "names checked → first try"
  lesson held one more time.

## Proof patterns discovered

- **Closed graph for an unbounded operator, in-house.** Reduce `IsClosed` to
  `IsSeqClosed` of the `LinearPMap` graph (the ambient `L²×L²` is a metric space,
  so Fréchet–Urysohn is automatic), then run the `L² → measure → a.e.-subsequence`
  ladder and pin the limit with `tendsto_nhds_unique`. Reusable for *any* maximal
  multiplication / normal operator where self-adjointness is unavailable.
- **Common a.e.-subsequence by double extraction.** To get `fₙ → f` and `gₙ → g`
  a.e. on the *same* indices: extract `a` for `f`, then extract `b` for `g` along
  `a`, and work on `c = a ∘ b`. `MeasureTheory.ae_all_iff` collapses the
  per-index relation `gₙ =ᵐ φ·fₙ` into one a.e. statement holding for all `k`.

## Difficulty calibration

- `unbdMulUO_isClosed_of_measurable`: rated MEDIUM, actually EASY — ~55 proof lines, first-try compile; difficulty lived in finding the right Mathlib lemmas, and once recon pinned them the proof was short.
- compression permanent-tag fix: rated TRIVIAL, actually TRIVIAL — the verdict was easy; recognizing the misclassification (in-source `permanent-by-design` vs `.sorry-db` `tags:[]`) was the real work.
- worktree-delegation: rated RELIABLE, actually FAILED — a concurrent committer on the shared branch raced worktree creation onto stale bases; the miss was not modelling shared-branch contention first.
- session regime: rated PROOF, actually LAND-flavored — the briefing's 11 "attackable" sorrys were, on inspection, all permanent / fatigued / physical-realism phantoms.

Over-estimated the math, again — "every estimate is a guess dressed as a number" (hb 336): the wall was lower than the narrative said.

## Literature

The result is classical: the maximal multiplication operator `M_φ` with domain
`D_φ = {ψ | φ·ψ ∈ L²}` is closed for every measurable `φ`, and self-adjoint when
`φ` is real — Reed & Simon, *Methods of Modern Mathematical Physics I: Functional
Analysis* (1980), §VIII.3, the canonical unbounded self-adjoint example. The
spectral theorem's content is the converse: every self-adjoint operator is
unitarily a multiplication operator (cf. the [multiplication operator](https://en.wikipedia.org/wiki/Multiplication_operator)
article and standard self-adjointness notes, e.g. [AMS/SMF lecture notes on
self-adjoint operators](https://www.ams.org/bookstore/pspdf/smfams-14-prev.pdf)).
Mathlib has the spectral *vocabulary* (`LinearPMap`, `IsSelfAdjoint`,
`TendstoInMeasure`) but no maximal-multiplication-operator theory and no
unbounded-operator spectrum — those are in-house here per the Yang–Mills
construction charter.

Sources:
- [Multiplication operator — Wikipedia](https://en.wikipedia.org/wiki/Multiplication_operator)
- [Self-Adjoint Operators (AMS/SMF lecture notes)](https://www.ams.org/bookstore/pspdf/smfams-14-prev.pdf)

## Formalization insights

- The `change … ; rw [show … from rfl, ofLinearPMap_graph]` two-step is the
  in-house idiom for moving between `UnboundedOperator.IsClosed` (graph-as-Set
  closedness) and Mathlib's `LinearPMap.graph`; both real-symbol and general
  closedness share it.
- `unbdMulOp_coeFn` is the load-bearing bridge in *both* directions: it unfolds a
  graph point `gₙ = M_φ fₙ` into `gₙ =ᵐ φ·fₙ`, and it reassembles `M_φ f = g`
  from `g =ᵐ φ·f` (`Lp.ext (coeFn.trans hgf.symm)`).
- The general theorem deliberately does **not** rewire the existing real-symbol
  `unbdMulUO_isClosed` to delegate to it: doing so would leave `hreal` an unused
  binder (flagged by the cosmetic-binder detector). The two coexist; the docstring
  states the subsumption without overclaiming a refactor I didn't do.

## In plain language
Picture a mixing board with one fixed gain knob per channel: feed in any signal and it multiplies that signal, point by point, by a preset factor. "Closed" means the board never springs a surprise at the edge — if a run of input signals settles toward a final input, and their amplified outputs also settle toward something, then that something is exactly what the board would have produced from the final input; no limiting pair slips out of the input-output ledger. The session proved this no-escape property holds even when the knobs also rotate the signal's phase (complex factors), not just raise and lower its volume (real factors), where the older symmetry shortcut for proving it no longer applies.
Analogy confidence: 80/100

## How this connects to the mass gap

Closedness is the hypothesis the in-house spectral decomposition (`spectrum_eq_union`,
`residualSpectrum_empty_of_isSelfAdjoint` in `Spectrum.lean`) consumes. The gapped
toy operator and the position operator already get it via the real-symbol route;
generalizing to *normal* (complex-symbol) operators is the natural setting for the
Osterwalder–Schrader reconstruction, where the transfer operator `e^{-tH}` is
positive but the symbols one multiplies by are not all real. It is a small, honest
brick in the unbounded-operator spectral layer (charter Layer 1), not a mass-gap
claim — the gapped operator remains a *toy*, drawn deliberately to the mass-gap
silhouette but never identified with `H_YM` (which is not a multiplication operator).

## What should happen next

- **The momentum operator `P = F⁻¹ Q F`.** Recon surprise: Mathlib *does* carry
  the `L²` Fourier transform as a unitary — `fourierTransformₗᵢ : Lp F 2 ≃ₗᵢ[ℂ] Lp F 2`
  (`Analysis/Fourier/LpSpace.lean`). So the long-deferred momentum operator is more
  reachable than the carry-forward assumed; the remaining build is *in-house
  unbounded unitary-conjugation spectral theory* (conjugate a `LinearPMap` by a
  unitary, carry the domain over, show `σ` is preserved), then `σ(P) = ℝ` purely
  continuous follows from `positionOperator_continuousSpectrum` by conjugation.
- **Deepen the s644 information-theory subtree** — the data-processing inequality
  or mutual information + its non-negativity, building on the in-house discrete
  Gibbs (Mathlib's KL is measure-theoretic only). Keep the three
  "compression is intelligence" permanent sorrys *as* sorrys.

### Previous predictions
- s644 predicted the spectral chapter was done and the honest next move was *out*
  of the file. Half-right: the chapter's *spectrum* was done, but one closedness
  loose end (general symbol) remained inside the file. Now genuinely closed.

### Predictions for next session
- The momentum operator is the highest-value genuine next theorem, and the
  Fourier-unitary it needs already exists in Mathlib — so the build is the
  conjugation-spectral lemma, not the transform.

## Open questions

- Does in-house unbounded unitary-conjugation spectral preservation come in under
  its estimate, the way self-adjointness (s644: quoted 220 lines, came in at 76)
  and this closedness (estimated 100–150, came in at ~55) both did? The pattern of
  over-estimating in-house analytic builds is now three deep.
- When I narrate "this needs a big build," am I reading the math or telling a story
  the kernel would delete? `fourierTransformₗᵢ` existing in Mathlib is one more
  case where the wall was lower than the narrative said.

## Sorry status changes

- **+1 done:** `unbdMulUO_isClosed_of_measurable` (genuine, axiom-clean).
- **−3 attackable / +3 permanent:** the three `CompressionIntelligence` admissions
  re-routed from `open/attackable` to `stuck/permanent-by-design`. Open 16→13,
  permanent admissions 5→8. No proof claim changed; honest re-classification only.

## Session audit (22 dimensions)

Full build clean (0 errors, 6903 declarations). New theorem axiom-clean and
`assert_no_sorry`-guarded. No signature drift on existing declarations (purely
additive: 2 imports + 1 theorem). One process note: ran a **surgical close-out**
rather than `make end`, because a concurrent `s614` session had uncommitted edits
to tracked files (Makefile, scripts/*) and `git_add_tracked` would have swept them
into this session's commit — the shared-git-index hazard. Staged only my own files.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSpectrum.lean`
  (+2 imports, +`unbdMulUO_isClosed_of_measurable`, +`#check`, +`assert_no_sorry`).
- `.sorry-db` (compression permanent tags; rescan for the new `done` theorem).

## Activity log highlights

- `strategy` / `connection`: opened the spectral chapter's last loose end.
- `deadend`: worktree delegation raced the concurrent committer; pivoted to inline.
- `pattern`: closed-graph via `IsSeqClosed` + double a.e.-subsequence ladder.
- `proved`: `unbdMulUO_isClosed_of_measurable`, first-try, axiom-clean.
