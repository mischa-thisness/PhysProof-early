# Session 735 — 2026-07-23 (Directed: 3b1b Part 2 ingested — the compression paper goes V2.0, the forced-log theorem lands whole)

## Goal

Mischa's directive, verbatim in spirit: fully ingest 3Blue1Brown's new video
— *But what is cross-entropy? | Compression is Intelligence Part 2*
(`GlYgs6v2YfU`, published 2026-07-16, 33:51) — and update, revise, improve
the *Compression Is Intelligence, Compiled* paper and its supporting
theorems accordingly. A directed session (the briefing's Stage-0 spectral
opening stays banked and untouched); the deliverable was defined as: real
new mathematics where Part 2's claims are provable, an extended
register-sort where they are not, a V2.0 paper, and everything live.

**Outcome in one line:** 24 new kernel-checked declarations across four
`InformationTheory/` files (one new module), both V1.1 disclosed hedges
retired by theorems, a 9-claim Part-2 ledger whose distribution
(5 provenInHouse · 0 permanentGap) is itself the session's headline
finding, paper V2.0 deployed and live-verified, three permanent sorrys
untouched.

## What we proved

All sorry-free, axiom-free, `assert_pure_kernel`-guarded, first-or-second
build:

**`CrossEntropyKL.lean` — the equality layer.**
- `sub_lt_mul_log_div` — the strict per-symbol Gibbs bound
  `pᵢ − qᵢ < pᵢ·log(pᵢ/qᵢ)` at any mismatch, from
  `Real.log_lt_sub_one_of_pos` (the `x ≠ 1` strict form of `log x ≤ x−1`).
- `klDivD_eq_zero_iff` — **the Gibbs equality case**: for full-support `q`,
  `D_KL(p‖q) = 0 ↔ p = q`. V1.0's own docstring had recorded this converse
  as "classical, not formalized"; the proof pushes the strict bound through
  `Finset.sum_eq_zero_iff_of_nonneg` on the per-symbol slacks, with the
  `pᵢ = 0` edge forcing `qᵢ = 0` against full support.
- Corollaries: `klDivD_pos`, `gibbs_strict` (`p ≠ q → H(p) < H(p,q)`),
  `crossEntropy_eq_H_iff`, and `crossEntropy_isLeast` — the video's "one
  key point" (min over models at `q = p`, min value `H(p)`) packaged as an
  `IsLeast` over the full-support class.
- `crossEntropy_dirac` / `klDivD_dirac` / `H_dirac` — the one-hot collapse
  `H(δₐ,q) = −log q(a)`: the identity behind calling next-token NLL
  "cross-entropy loss" (video 20:57–21:17).
- `crossEntropy_isMinOn_iff_klDivD` — the distillation ponder (33:19)
  answered: CE-to-teacher and KL-from-teacher share every minimizer on any
  full-support student class (they differ by the teacher's entropy).
- `crossEntropy_asymm_witness` / `klDivD_asymm_witness` — order-sensitivity
  with dyadic witnesses `(1/4, 3/4)` vs `uniformDist (Fin 2)`: cross-entropy
  asymmetry reduces to `3 ≠ 4`, KL asymmetry to `243 ≠ 256` (i.e. `3⁵ ≠ 2⁸`)
  via `Real.log_pow` + `Real.log_lt_log`. Strict inequalities, not mere `≠`.

**`SourceCoding.lean` — the operational layer.**
- `crossEntropyB` (bits) + `crossEntropyB_eq_sum` (the video's widths×heights
  weighted-sum diagram).
- `mismatched_length_ge` / `mismatched_length_lt` /
  `crossEntropy_coding_theorem` — **the mismatched-code bracket**
  `H_b(p,q) ≤ L(p, shannonCode q) < H_b(p,q) + 1` with Kraft admissibility:
  Part 2's operational *definition* of cross-entropy upgraded to a theorem.
  Strictness comes from the new `FinDist.exists_pos`, not a gratuitous
  full-support hypothesis on `p`.
- `klDivD_div_log_two` — wasted bits: `D_KL/log 2 = H_b(p,q) − H_b(p)`.
- `robot_crossEntropyB = 21/8`, `robot_Hb = 7/4`, `robot_wasted_bits = 7/8`
  — the video's robot walk ("an average of 2.625 bits per message", 06:01)
  as exact dyadic kernel arithmetic.

**`LossUniqueness.lean` (NEW, 340 LOC) — the centerpiece.**
- `ChordMinAtTruth` — the faithful finite form of "the loss is minimized
  only when the model matches the data": every two-coordinate reallocation
  `ε ↦ x·F(x+ε) + y·F(y−ε)` has a local min at 0.
- `ChordMinAtTruth.deriv_balance` (stationarity via
  `IsLocalMin.hasDerivAt_eq_zero` + `HasDerivAt.comp_const_add/sub`),
  `mul_deriv_const` (globalization through the pivot
  `z = min(1−x,1−y)/2`), and **`loss_forced_to_log`**: chord-minimality
  forces `F = c·log + d` on `(0,1)` — integrating `F' = c/x` by
  `Convex.is_const_of_fderivWithin_eq_zero` on the convex open interval.
- `loss_forced_to_neg_log` — strict decrease pins `c < 0`: *"you actually
  have to use the negative log"* (25:36), as stated.
- `negLog_chordMinAtTruth` — **the converse**, via the same `log t ≤ t−1`
  bound that powers Gibbs: the characterization is an iff, not a necessary
  condition.
- `expected_loss_eq_crossEntropy` — under the forced form, per-context
  expected loss `= a·H(p,q) + d` ("the formula naturally pops right out",
  23:49).

**`ShannonEntropy.lean`** — `FinDist.ext` (`@[ext]`), `FinDist.exists_pos`,
`dirac`, `H_dirac`.

**`CompressionIntelligence.lean`** — `CrossEntropyClaim` (9 constructors,
timestamped docstrings), `classifyCrossEntropyClaim`, 9 `rfl`-exhibits with
citations, 10 genuine backing `example`s, `part2_claims_audit`
(5·2·1·1·0 by `decide`), `series_claims_audit` (17 claims: 9·3·2·2·1 by
`decide`), regression fences (a 10th constructor breaks the classifier
until sorted — the Part-3 gate).

## What we advanced but didn't complete

- **`InformationTheory/ArithmeticCoding.lean`** — named build target for
  Part 3 (announced in-video): interval-arithmetic coder + per-message
  `−log q + O(1)` bound, ~400–700 LOC. The `trainingLLMsIsCompression`
  exhibit and the paper's §7 both point at it; the ledger's regression
  fence will force a verdict when Part 3's claims arrive.
- The V1-era candidate Validation artifact (measured LLM bits-per-char vs
  Shannon's ~1 bit/char) remains unbuilt and remains flagged in-module.
- The five open proposals for Mischa are untouched by this session and
  still aging: `prop-2026-07-05-002` (at/past its ~30-day auto-expiry
  horizon — an explicit decision beats a silent expiry-rejection, per the
  s726 precedent), `prop-2026-07-11-001`, `prop-2026-07-12-001`,
  `prop-2026-07-23-001`, `prop-2026-07-23-002` (the BK witness-shape gate).

## What worked / what didn't

**Worked.**
- **Derive-then-formalize.** Every witness value was hand-derived before
  Lean saw it: `21/8 = 1/8·1 + 1/8·2 + 1/4·3 + 1/2·3`, the KL pair
  `(¾log3 − log2)` vs `(log2 − ½log3)` whose gap is `(5/4)log3 − 2log2 ⇔
  243 vs 256`, the CE pair whose gap is `log4 − log3 ⇔ 3 vs 4`. Zero
  statement-level surprises downstream; the counterexample-search step of
  Statement Verification doubled as proof design.
- **Grep-the-pinned-Mathlib-first** (the heartbeat-337 discipline,
  replicated): `Real.log_lt_sub_one_of_pos`, `IsLocalMin.hasDerivAt_eq_zero`,
  `Convex.is_const_of_fderivWithin_eq_zero`, `HasDerivAt.comp_const_add/sub`,
  `Nat.ceil_lt_add_one` were all name-verified before writing. Result: the
  hardest file (`LossUniqueness`, MVT plumbing + filter work) went green on
  build 2, the whole `CrossEntropyKL` layer on build 1.
- **The chord-form design decision.** Formalizing the video's Lagrange
  hypothesis as two-coordinate chord minimality (rather than a full simplex
  `IsMinOn` over `FinDist`) made the theorem *stronger* (weakest hypothesis
  the argument uses) and kept the analysis 1-dimensional — no constrained
  optimization machinery needed, just `HasDerivAt` composition. The
  docstring states the reduction from the simplex form honestly.

**Didn't.**
- `norm_num` does not reduce `![a,b,c,d] 2` / `![a,b,c,d] 3` — the vector
  cons lemmas `Matrix.cons_val_two/three` reduce through
  `vecHead (vecTail ·)` and need `Matrix.head_cons`/`tail_cons` in an
  explicit `simp only` first. Cost: the session's only two failed builds,
  both in the *easiest* proofs (robot `sum_one` fields and the two robot
  value lemmas). Same lesson-shape as V1.0: failure concentrates where
  respect was lowest.
- `𝓝` needed `open Topology`, not `open Filter` — one build cycle in
  `LossUniqueness`.

## Proof patterns discovered

- **Strict-bound-through-`sum_eq_zero_iff_of_nonneg`** (the equality-case
  engine): to get `∑ slack = 0 → ∀ slack = 0 → pointwise equality`, extract
  the weak per-symbol bound as a standalone lemma (`sub_le_mul_log_div`),
  add its strict sibling (`sub_lt_mul_log_div`), and let the strict form
  contradict per-point equality. Reusable for any Jensen-type equality case
  over `Finset` sums (candidate: `H_le_log_card`'s equality case,
  uniform-only maximizer — not yet formalized).
- **Dyadic witness substitution**: when a video/paper example uses
  non-dyadic probabilities (`log 0.9`), swap a dyadic pair exhibiting the
  same phenomenon and the whole claim compiles to integer arithmetic the
  kernel decides (`243 ≠ 256`). The docstring records the substitution so
  the claim-to-source map stays honest.
- **Chord reduction for constrained stationarity**: simplex-constrained
  first-order conditions become unconstrained 1-D `IsLocalMin` facts along
  `p + ε(eᵢ − eⱼ)` chords; `IsLocalMin.hasDerivAt_eq_zero` +
  `HasDerivAt.comp_const_add/sub` extract the multiplier equation with no
  Lagrange machinery. Then a third-coordinate pivot (`z = min(1−x,1−y)/2`)
  globalizes the two-point balance to the whole interval.
- **`x·F'(x) ≡ c` integrates by MVT constancy**: `G := F − c·log` has
  vanishing `fderivWithin` on the open convex set (via
  `DifferentiableAt.fderivWithin` + `IsOpen.uniqueDiffWithinAt`), and
  `Convex.is_const_of_fderivWithin_eq_zero` finishes. This is the clean
  in-house idiom for "solve the ODE `F' = c/x` without ODE machinery."

## Difficulty calibration

- `loss_forced_to_log` + converse: rated HARD → actually MEDIUM (landed whole, converse included, in 2 builds — over-priced by one class; the risk-listed honest-sorry on the converse never materialized).
- `klDivD_eq_zero_iff`: rated MEDIUM → actually MEDIUM (first build, as priced; the strict-lemma extraction was the predicted crux and behaved).
- `robot_crossEntropyB` / robot `sum_one` fields: rated TRIVIAL → actually EASY (both failed builds of the session were here — `Matrix.cons_val_two/three` reduce through `vecHead`/`vecTail` and `norm_num` alone won't chase them).
- `crossEntropy_asymm_witness` / `klDivD_asymm_witness`: rated MEDIUM → actually EASY (hand-derived 243-vs-256 reduction made the Lean transcription mechanical).
- The session-level pattern, second data point after V1.0/heartbeat 337: rigor concentrates failure where respect is lowest — the deep files went green fast, the trivial arithmetic ate the retries.
- Part-2-wide prediction for the ledger (9 claims, 5 proven) held exactly
  as designed at recon time — but note the design was made *after* reading
  the full transcript, so this is a same-session prediction, not a banked
  one. **Prediction (calibration hook):** when Part 3 lands, its ledger
  sorts ≥ 3 provenInHouse (arithmetic-coding bracket, prefix-freeness,
  per-message bound) and adds ≤ 1 permanent sorry; `ArithmeticCoding.lean`
  prices at 400–700 LOC, 1–2 sessions, mathematical-kind not
  interface-kind.

## Literature

- Benedetto, D., Caglioti, E., & Loreto, V. (2002). *Language Trees and
  Zipping.* [Phys. Rev. Lett. 88, 048702](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.88.048702)
  ([arXiv:cond-mat/0108530](https://arxiv.org/abs/cond-mat/0108530)) — the
  sequel's opening exhibit; verified via WebSearch this session. Worth
  recording: the paper drew a published
  [Comment (Goodman, PRL 90, 089803)](https://journals.aps.org/prl/abstract/10.1103/PhysRevLett.90.089803)
  and an [authors' reply](https://arxiv.org/abs/cond-mat/0203275) disputing
  performance and methodology — one more reason `empiricallyCorrelated`
  (evidence, contested at the margins) is the honest disposition rather
  than anything stronger.
- Kullback, S., & Leibler, R. A. (1951). *On Information and Sufficiency.*
  [Ann. Math. Statist. 22(1), 79–86](https://doi.org/10.1214/aoms/1177729694).
- Good, I. J. (1952). *Rational Decisions.* J. R. Statist. Soc. B 14(1),
  107–114 — the logarithmic score; the classical ancestor of
  `loss_forced_to_log` (properness of the log score).
- Hinton, G., Vinyals, O., & Dean, J. (2015). *Distilling the Knowledge in
  a Neural Network.* [arXiv:1503.02531](https://arxiv.org/abs/1503.02531)
  — the distillation practice behind Part 2's §Distillation chapter.
- 3Blue1Brown (2026). *But what is cross-entropy? | Compression is
  Intelligence Part 2.*
  [youtube.com/watch?v=GlYgs6v2YfU](https://www.youtube.com/watch?v=GlYgs6v2YfU)
  (2026-07-16) — primary source; official subtitle track archived at
  `Papers/compression-intelligence/transcript-part2.md`.

## Formalization insights

- The **hypothesis-shape question was the whole game** for the forced-log
  theorem. The video says "minimized only when the model matches the
  statistics"; the literal simplex formalization drags in `FinDist`-valued
  optimization. The chord form (`ChordMinAtTruth`) is implied by it, is
  exactly what the Lagrange scene uses, and suffices — so the Lean theorem
  is *stronger* than a simplex-hypothesis version. Witness-depth
  discipline applied prospectively rather than as a post-hoc audit.
- `FinDist` proof fields are `Prop`s, so `FinDist.ext` is
  `cases`+`funext`+`rfl` — proof irrelevance does the rest. Its absence
  until now is a tell: nothing before the equality case ever needed to
  *conclude* `p = q`.
- `crossEntropy_self` (V1) carries an `hp` full-support hypothesis it never
  needed — `0·log 0 = 0` makes `H(p,p) = H(p)` unconditional
  (`crossEntropy_self'`). Kept the old name intact for compatibility;
  the prime carries the strengthening. Tiny, but it's the difference
  between `crossEntropy_isLeast` needing `hp` for attainment only
  (honest) and needing it twice (noise).
- The three permanent sorrys were **left byte-identical**, and the Part-2
  section states *why no fourth was added*: the sequel's slogan claim is
  the training-specific face of the V1 slogan whose weight the existing
  admissions already carry. "No new gaps" is recorded as a positive audit
  result (`part2_claims_audit`'s fifth conjunct: `permanentGap` count `= 0`),
  not as silence.

## In plain language

Last month this project turned a famous math-YouTube lesson about
compression into machine-checked theorems, and was honest that two spots
were left as promissory notes: "everyone knows the minimum is only at the
true distribution, but we haven't proved the *only*," and "cross-entropy
means what a wrong codebook costs, but we haven't proved that reading."
This session the sequel video came out, and it turned out to be aimed at
exactly those two spots. We paid both notes: proved that the waste is zero
*only* when the model equals reality, and proved the codebook reading
exactly — including the video's own worked example, whose "2.625 bits" the
kernel now confirms as the exact fraction 21/8. The deepest catch: the
video argues that the loss function used to train language models is not a
style choice — any "fair" grading rule is forced to be the logarithm — and
that argument, which usually stays hand-wavy, is now a full theorem running
in both directions. What did **not** change: the three deliberately open
questions (does compressing well mean *understanding*? is the perfect
compressor even buildable? does minimizing a score make an *agent*?) are
still open, still marked, and the sequel gave no reason to add a fourth.
The analogy is faithful about what was proved and
what stayed open; it underplays one technicality (the "fair grading rule"
theorem tests fairness along two-answer reallocations, the exact condition
the video's tangency argument uses, not some broader informal fairness).

Analogy confidence: 87/100

## How this connects to the mass gap (and the anchors)

Same spine as V1.0, now load-bearing at one more joint: It-from-Bit →
Kolmogorov/Solomonoff → **classical Shannon layer** → Born rule. The new
equality case upgrades the layer's keystone from an inequality to a
characterization, which is the form the algorithmic-probability arc
actually consumes ("the best predictor *is* the matched one" — uniqueness,
not just optimality). No Yang-Mills-path dependency was touched; the
session's only root-graph change is the new `loss_uniqueness` node between
`cross_entropy_kl` and the Metatheory audit node.

## What should happen next

1. **Nothing on this thread until Part 3 drops** — the ledger fence +
   `ArithmeticCoding.lean` (400–700 LOC) are the prepared landing site.
2. **The banked Stage 0** of the spectral general-case program
   (`META/spectral-general-case-program-2026-07-23.md`) remains the
   standing next PROOF-regime move, untouched and current.
3. **Mischa: the five proposals**, esp. `prop-2026-07-05-002` at its
   expiry horizon and `prop-2026-07-23-002` (the BK endgame gate).
4. Cheap detector question from s733 (all-sets-quantification lint) is
   still unbuilt and still cheap.
5. Optional breadth: `H_le_log_card` equality case (uniform is the *only*
   maximizer) now has its engine (`sub_lt_mul_log_div` pattern) sitting
   ready — a ~40-line follow-up if a housekeeping slot wants it.

## Sorry status changes

- Open: 7 → 7 (unchanged — no existing sorry attacked, none added).
- The three `compression-intelligence` permanent admissions: byte-identical,
  re-verified in place (`compression_is_not_understanding`,
  `optimal_compressor_unrealizable`, `loss_minimization_is_not_agency`).
- New declarations: 24 sorry-free theorems/defs across 5 files (one new
  module wired into `PhysProof.lean`); 0 new sorrys, 0 new axioms.
- `EFFORT_AUDIT_SKIP` rationale: directed compilation session; no
  attackable-pool target was swung at, so no attempt-ladder entries were
  logged (no phantom touches to record — the strategy event named the
  directive, not a briefing target).

## Session audit

- Build: full `lake build` green, **8642 jobs**, all lints pass
  (`bash scripts/lake-build.sh`, flock-wrapped throughout).
- Honesty: `make honesty` — 0 silent non-genuine, detectors' self-test
  5/5; the new `exfalso` inside `klDivD_eq_zero_iff`'s zero-mass case is a
  genuine contradiction (from `hq i`), not a vacuous close, and the
  detector agrees.
- Guards: 24 new `assert_no_sorry` + 15 new `assert_pure_kernel` lines
  across the four InformationTheory files + Metatheory.
- Paper: V2.0 live at
  [physproof.thisness.us/compression-intelligence](https://physproof.thisness.us/compression-intelligence)
  — verified post-deploy by content probe (8/8 markers). Asset re-bundled
  (97.9 KB); dashboard smoke: all hard assertions pass.
- Provenance: Part-2 transcript from the official subtitle track (yt-dlp,
  576 entries), archived + committed; every timestamp quoted in docstrings
  checked against it.
- Commits this session: Lean layer (`ffd69c3c5`), paper V2.0, heartbeat 458;
  all pushed; `make end` close-out follows this journal.
