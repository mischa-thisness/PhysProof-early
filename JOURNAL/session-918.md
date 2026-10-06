# Session 918 — 2026-10-05 (Nelson's theorem proved; the in-class Bayes budget proved)

## Goal

Every ranked sorry in the session-918 briefing was a fatigued charter wall, so the
objective was the highest-leverage charter brick. Build-queue item 1 (charter
Layer 1) named Nelson's analytic-vector theorem as still open: it had been the
principled axiom `nelson_analytic_vector_ess_self_adjoint_axiom` since s422. Five
read-only scope agents ran in parallel, two on Nelson (an inventory of the
7,294-line `AnalyticVector.lean`, and a route-plus-adversarial-statement check) and
three on alternatives: the s917 in-class expected Bayes budget, the
downstream Yang-Mills axiom-closure audit that s914 asked for, and the s917
verify-fleet findings.

**Outcome:** two theorems landed, both pure kernel, both pinned.
(1) Nelson's theorem is a theorem with its original name and statement (commit
`373bf4866`). (2) The in-class expected Bayes budget, the open decision
`s917-inclass-expected-bayes-budget`, is proved: `E[total_n] ≤ log (1 / w θ) + (A - 1)`
at every horizon, with a kernel-checked witness that the budget term cannot be
dropped (commit listed under Session audit). The Yang-Mills closure audit found the
Stone and spectral retirements changed no Yang-Mills kernel closure, and that one
of Yang-Mills' two nonstandard assumptions, `compact_simple_classification`, is
provable as stated because its predicate never mentions the group. That finding is
filed as an owner decision, not acted on. Charter Layer 1 still has one open item,
`spectralPVM_exists_axiom`.

## What we proved / What we advanced

**Nelson's analytic-vector theorem** (Nelson 1959; Reed–Simon II §X.6). Every
symmetric unbounded operator with a dense set of analytic vectors is essentially
self-adjoint. `AnalyticVector.lean`, new section `NelsonRoute`, 432 lines. Closure
`[propext, Classical.choice, Quot.sound]`; `PhysProof.lean` now pins
`assert_axiom_retired`, `assert_no_sorry` and `assert_pure_kernel` on the theorem,
on `NelsonRoute.nelson_from_route`, and on its two former carriers
`diagOp_isEssSelfAdjoint` and `numberOperator_isEssSelfAdjoint`.

The route is the textbook deficiency argument on the closure, not the file's s422
plan:

- A symmetric operator is closable; its closure is symmetric; every `T`-orbit is a
  `T̄`-orbit, so `T̄` keeps dense analytic vectors.
- `nshift`: every tail orbit `n ↦ seq (n + k)` converges at radius `r/2` for every
  `k`. This is the one genuinely new estimate. The existing `shift` halves the
  radius at each step, so its `k`-fold iterate has radius `r/2^k`.
- `unitaryStep`: for closed symmetric `S` and `|s| < r/4`, the evolved vector
  `e^{isS}x` is `S`-analytic with the same radius `r`. The existing isometry
  `norm_expOrbit_unitary`, applied to every shifted orbit, preserves every iterate
  norm `‖Sⁿ ·‖`.
- If `u ⊥ Ran(S - z)` for non-real `z`, then `⟪u, Sⁿx⟫ = zⁿ ⟪u, x⟫`, so
  `⟪u, e^{isS}x⟫ = e^{izs} ⟪u, x⟫` by the exponential series, with no derivative
  taken. Iterating the step gives `|e^{izs}|ᵏ |⟪u, x⟫| ≤ ‖u‖‖x‖` for every `k` with
  `|e^{izs}| > 1`. So `⟪u, x⟫ = 0` on a dense set, and `u = 0`.
- Closed range, plus "symmetric with `Ran(S ∓ i) = H` is self-adjoint" (generalised
  from steps inside `spectrum_real` and `stones_theorem_reverse`), makes `T̄`
  self-adjoint. `Closure.lean`'s `isEssSelfAdjoint_of_closure_isSelfAdjoint`
  finishes the proof.

**The in-class expected Bayes budget** (`BayesLearnerProgress.lean`, Part 9, about
460 lines with its documentation). For a finite class, prior `w`, and a truth `θ` of
positive weight and full support (the other hypotheses need no support condition),
`expected_total_reward_le` states that the expectation of the summed eq.-(5) reward
under `(k θ)^n` is at most `log (1 / w θ) + n log (1 + (A - 1)/n)`.
`expected_total_reward_le_card` relaxes that bound to `log (1 / w θ) + (A - 1)`, for
every `n`. The expectation is the exact finite sum over `Fin n → α` weighted by
`∏ (k θ)(y i)`; no measure theory is used. The proof has four steps. The pointwise
bound drops the negative KL term of the in-tree
`bayes_total_reward_le_prior_surprisal_add_kl_gap`. One Jensen step uses the in-tree
`weighted_log_le_log_sum`. The chi-square identity
`E[∑_a emp(a)²/p(a)] = 1 + (A - 1)/n` follows from the binomial second moment, by
induction through `Fin.consEquiv`. Finally `n log (1 + c/n) ≤ c`. The witness
`expected_total_exceeds_prior_surprisal` (one symbol, truth `(9/10, 1/10)`, prior
`9/10`, alternative `(1/100, 99/100)`) shows `E[total_1] > log (1 / w θ)`. A
mutation control refutes the bound with the budget term deleted.
`totalOn_indep_pad` shows that padding finite strings to streams is cosmetic.

The register `SchmidhuberCompiled` grades row C39 (S4.2's noise remark) by the
reading this proves. Its definitions force the move. `notFormalized` means "no landed
module states it". The row now has a kernel-checked inside (this bound) and a
kernel-checked outside (`alt_total_reward_unbounded`), which is exactly
`scopeBoundary`. A new bridge, `noise_budget_boundary`, restates both by reuse. The
audit now reads 17 scopeBoundary and 3 notFormalized, against 16 and 4 at the s917
publication. Every surface that printed the old counts says so with a dated note;
the V1.0 paper keeps its printed counts and carries a post-publication note.

**Advanced, not proved: the Yang-Mills closure audit** (s914's carried request).
Compiled closures: `yang_mills_existence_and_mass_gap_unconditional` rests on
`constructive_yang_mills_existence_axiom` (the Clay conclusion itself) and
`compact_simple_classification`. The conditional form rests on the latter alone.
`stones_theorem`, `stones_theorem_unconditional` and `spectral_theoremB` are pure
kernel. Before the s913/s917 retirements, the two retired axioms had 4 kernel
carriers in the whole library and none in Yang-Mills. Per-level diff from the s912
baseline to HEAD: total 149 → 147, L2 54 → 55, L3 22 → 22, L4 72 → 69, L5 1 → 1.
The total moved by exactly the two retirements while three debt axioms moved L4 → L2
at the merge, after sitting misclassified from 2026-09-09 behind a `!![…]` ledger
comment. This is a second, historical instance of the failure shape heartbeat 681
named.

## What worked / what didn't

The decisive observation was that the s576–s580 global-group route was blocked by
its own design, not by the mathematics. A global unitary `U(t)` needs analytic vectors
of radius above `|t|` to be dense, and the file's s580 note records that density does
not give this. The deficiency argument never builds a group. It continues each vector
separately, and once the uniform shift exists, each continuation step keeps the
radius. Two scouts given different briefs (inventory, and route design) converged on
the same argument independently, and each compiled a complete proof. That counts as
corroboration. It is not proof that the argument is right; the kernel is.

The Bayes landing first failed on lint, not on mathematics. Shared section
variables gave eighteen lemmas a `DecidableEq` or `Fintype` binder they do not use.
The fix gives each lemma group only the binders it uses, with `classical` inside the
two proofs that need decidable equality, rather than silencing the linter. An
`omit … in` placed between a docstring and its theorem is a parse error, twice.

## Difficulty calibration

Nelson: the s422 plan priced the retirement at about 360 lines over four steps. The
landed proof is 432 lines and reuses the plan's step 1 and the s575 isometry, but
not steps 2–4. The charter's "HARD" was right about size and wrong about where
the difficulty sat. It was in choosing the route, and the s580 note that "the
radius-bounded density is the genuinely open content" is accurate only about the
route it was written for. The s917 critic priced the Bayes budget at 300–500 lines,
uncalibrated. Its proof is about 330 lines of Lean (about 460 with documentation),
so inside the estimate.

## Literature / Evidence

- E. Nelson, "Analytic vectors", *Annals of Mathematics* 70(3) (1959) 572–615,
  doi:10.2307/1970331 (bibliographic record checked by web search; the IAS note
  [Of Historical Note: Reflections on Analytic Vectors](https://www.ias.edu/node/200991)
  confirms authorship and venue).
- M. Reed, B. Simon, *Methods of Modern Mathematical Physics* II (1975), §X.6. The
  theorem number X.39 is as recorded in `AnalyticVector.lean`; I did not re-check it at
  source, and a web search did not reach the text.
- The expected divergence of the empirical law is classical (method of types, Cover
  and Thomas, not consulted at source). L. Paninski, "Estimation of entropy and mutual
  information", *Neural Computation* 15 (2003) 1191–1254 exists
  ([abstract](https://sites.stat.columbia.edu/liam/research/abstracts/info_est-nc-abs.html)).
  The s917 critic named it as prior art for the chi-square bound. I did not verify that
  it contains that bound, and the bound is not attributed to it.
- Evidence directories: `META/s918-scope/nelson-route/` (the landed proof's scratch
  and mutant), `META/s918-scope/nelson-inventory/` (the independent second proof),
  `META/s918-scope/bayes-budget/` (scratch proof, numeric checks `check.out` and
  `check_tight.out`), `META/s918-scope/ym-closure-audit/`,
  `META/s918-scope/s917-findings/`.

## In plain language

Picture a swing you push from a spot where every push is controlled. Each push
leaves the swing exactly as lively as before, with nothing lost, so you can keep
pushing forever. Now suppose there is a hidden leak, a direction the motion could
drain into. The arithmetic of each push makes that leak grow by the same factor every
time, yet it can never be larger than the swing itself. Something that keeps growing
and stays small is nothing, so there is no leak. That is the shape of today's proof.
The second result is a budget: a learner whose world is in its model can expect to
be paid only a bounded total for its curiosity, at most what it was initially
surprised by plus one unit per extra symbol.

Analogy confidence: 58/100

Breaks down where: a swing has no closure operator, no complex radius of
convergence and no deficiency subspaces; the analogy keeps the per-step norm
preservation and the forced growth of a leak, and drops the rest. The budget picture
hides that the bound is about an average over data at a fixed horizon, not about
every data string.

## What should happen next

- `s918-compact-simple-classification` (owner): retire the provable-as-stated axiom
  with its group-independence theorem beside it, relabel it, or make
  `HasDynkinType` depend on `G` first.
- `s918-node-trust-kernel-census` (owner): should per-node trust be computed from the
  kernel census? 10 nodes read L1 while their modules are kernel-impure.
- `spectralPVM_exists_axiom` is the last Layer-1 item; it needs a fresh scope before
  any pricing.
- s917 finding (4), the triplicated private helpers, is deferred. It is a
  multi-module refactor (L2) of low value.

### Previous predictions

The s917 narrative's steer "if you take on proof work, take
`s917-inclass-expected-bayes-budget`, and probe first" was followed and answered.
Its steer to run the Yang-Mills closure audit was followed; the result is above.

## Session audit

Commits, in order: `373bf4866` (Nelson), `b75b7911c` and `cd7a1c72d` (modesty-drift
scanner), `fe5b01200` (Bayes budget and register C39), `08e840dae` (Lean docstrings that
still called Nelson an axiom), `68ca5410d` (dated corrections on published surfaces),
`73fdd30fb` (Kolmogorov 1965 DOI).

- **Source inspection.** Both Nelson proofs and the Bayes proof were read in full on the
  orchestrator seat before landing: the deficiency argument, the uniform shift
  estimate, and the finite-sum expectation with its padding lemma.
- **Local check.** The two independent Nelson scratch proofs recompiled on this seat
  under the lakefile options (`lake env lean -DmaxHeartbeats=500000 …`), both
  `[propext, Classical.choice, Quot.sound]`, with the `rfl` identity to the axiom's
  type. The Bayes landing candidate compiled with zero errors and zero warnings under
  the mathlib linter set.
- **Integrated build.** Full `bash scripts/lake-build.sh` green three times (8768 jobs
  each), after the Nelson landing, after the Bayes and register landing, and after the
  DOI edit. The root pins `assert_axiom_retired`, `assert_no_sorry` and
  `assert_pure_kernel` hold for the Nelson theorem and its two former carriers; Part 9
  and `noise_budget_boundary` are pinned `assert_pure_kernel`.
- **Instruments regenerated** (`make axiom-carriers`, `make stratification`): 146
  axioms, L2 54 · L3 22 · L4 69 · L5 1, against 147 = 55 · 22 · 69 · 1 at session start.
  Only L2 moved, by exactly one, which is the per-level check heartbeat 681 asks for.
  The census lists `diagOp_isEssSelfAdjoint`, `numberOperator_isEssSelfAdjoint`, the
  Nelson theorem, `expected_total_reward_le_card` and `noise_budget_boundary` as pure
  kernel.
- **Scanner.** `detect-modesty-drift.py --self-test` 9/9; the pre-fix regex fails all
  three phantom rows; finding buckets unchanged on the tree.
- **Papers.** Export drift check unchanged after every `.papers-db` edit (233 of 235
  identical, the same two pre-existing differences). Paper bundles regenerated;
  `validate-dashboard-js` passed; a write-free esbuild of both dashboard stages was
  clean.
- **Not verified here.** Kernel replay (`envcheck`) was not run this session. Live
  publication of the module pages, glossary and paper bundles happens only through
  `make deploy`, and is checked at close-out by reading the live pages back.
  Heartbeat 687's sync was acknowledged; its public readback is checked at close-out.
- **Process metrics.** `pexp-912-01` recorded 0: 6 PLG-required events across s916 and
  s917 with no gloss missing; s912–s915 have no event archive, so they are unmeasured.
  `pexp-911-01` recorded 1: the tree replay caught one phantom the self-test lacked.
  The other overdue metrics had no qualifying event this session and are left unrecorded.

The session number: this seat allocated 918 at the owner's direct `make session`. At
20:56 MDT both remotes matched HEAD and neither had a session-918 journal (follow-up
on `s917-seat-session-numbering`).

## Sorry status changes

None. No sorry was added or closed. One axiom was retired
(`nelson_analytic_vector_ess_self_adjoint_axiom`). `diagOp_isEssSelfAdjoint` and
`numberOperator_isEssSelfAdjoint` lose their axiom dependency; the classifier
re-derives their proof kind at close-out.

## Publication receipt (appended after close-out, 2026-10-05)

`make end` exited 0. Its commit `71ce327de` was pushed to origin (Forgejo) and SourceHut,
and `git ls-remote` shows both at `71ce327de`. The first `make deploy` passed all four
verification layers but exited 2 on one failed KV write for an unrelated page
(`paper:…/SuperconductorTest.lean`). The retry exited 0: 235 papers synced, Layers 1–4
green, 16 of 16 Puppeteer checks against production. Read back from production:
- `/api/paper` serves the new text for AnalyticVector, ItFromBitBridge,
  AlgorithmicProbability, KolmogorovComplexity and MathLibDebt, with 0 lines of the old
  text (the Levin DOI, "is not proved").
- `/learning-curve` carries the post-publication note (1).
- `/riemann` carries the session-918 annotations (7).
- `/yang-mills` carries the Post-V0.2 notes (5).
- `/glossary` carries the corrected Nelson history (2).

Heartbeat 687 was read back from `/api/heartbeats` and matches the local record on all
12 fields. Kernel replay (`envcheck`) was not run this session.
