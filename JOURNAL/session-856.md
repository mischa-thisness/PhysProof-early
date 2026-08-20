# Session 856 — 2026-08-19

**Auto-generated:** no

**Two seats.** This session ran with a second Claude session
(`quantum-darwinism-coarse-graining-cas`) working the Quantum Darwinism /
CAS arc in the same tree. Of the 18 commits between `f70e7e2d7` and the
close, **11 are theirs** (Bricks A–G: `ClassicalBroadcast`,
`BroadcastCircuit`, the Shannon bridge, `/darwinism`, the CAS memo) and
**7 are mine**. Part 1 (this part) covers mine; Part 2 below, appended by
the other seat, covers the eleven brick commits. Heartbeat 578 is that
seat's. Two attribution errors I made across that boundary are recorded
below and corrected in `95e32e4d1`.

## Goal

The narrative's build-on list, in its order: concatenation at the forward
grade (CLAUDE.md Next Priority #1), the single-sourced-number enumeration
(#3), and the degenerate-witness blind spot I recorded in s855. Then whatever
the instruments turned up on the way.

**Outcome:** the third closure law landed; four instrument defects found, one
of them mine; and two attribution errors committed by me into shared history,
corrected forward.

## What we proved

### Concatenation at the forward grade — the third closure law

`PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean`, new §Concatenation.

| Declaration | Content |
|---|---|
| `concatCoeff` / `concatLift` | run `A₁` then `A₂` shifted; follow `g₁` then `g₂` **right-translated by the seam state** |
| `concatLift_zero` | the splice starts where `g₁` starts |
| `concatLift_end` | endpoint is `g₂ T₂ * g₁ T₁` — the product, in `transport_comp`'s order |
| `matrixLift_concat` | the splice lifts the concatenated coefficient on all of `[0, T₁+T₂)` |

**The point is the absence of a hypothesis.** s855 proved
`no_hasDerivWithinAt_of_seam_velocity_mismatch`: at the symmetric `Icc` grade
a splice whose one-sided velocities disagree has no derivative at the seam,
for any value. Concatenating two connections that don't agree at the handover
is exactly that situation. At the forward `Ici` grade it isn't — the goal at
the seam is a right derivative, which never looks left, so the left branch's
velocity is not part of the question. `A₁ T₁` and `A₂ 0` may differ freely and
nothing in the statement relates them. The probe applies the theorem to a
deliberately disagreeing pair.

That completes the s855 grade observation with **both halves proved**: the
symmetric grade is closed under reversal and not concatenation; the forward
grade is closed under concatenation and not reversal.

**Honest scope, in the section header:** identity (`A = 0`), inverses (s855)
and products (here) are all proved, but **not at one common grade**, so this
does not assemble into "the transports form a group". That statement is not
made.

**Removed on the way:** `concatLift_end` carried a `g₂ 0 = 1` premise the
linter showed unused. It is what makes the branches agree at the seam — which
`matrixLift_concat` needs — but the endpoint sits strictly inside the second
branch, so it never enters. A premise nothing consumes misreports what a
theorem depends on.

## Four instruments were wrong, and each was found by running it

### 1. `HTTP 000` was four failures wearing one number

The warm-start sync reported `Pushed 0/782 journals`, every chunk at
`HTTP 000`, while the dashboard was serving fine and the credentials were
valid. `github.com` and `cloudflare.com` resolved; a direct query to `1.1.1.1`
returned the right Cloudflare addresses; only the local stub resolver had gone
deaf for the `thisness.us` zone. Four probes to tell that apart from "the
server is down", because `HTTP 000` means only "curl never got a response" and
covers DNS failure, connection refused, timeout and TLS failure alike. curl's
exit code already separates them and the pusher was discarding it. Fixed;
sync retried clean at 782/782.

### 2. A silent cap made the narrative manufacture a finding

The briefing's LLM narrative opened its unresolved-tensions section claiming
the governance snapshot omitted `prop-2026-08-19-003`, `-004` and
`prop-2026-08-20-001`, concluding it was "stale or filtered" and instructing
the reader to verify the queue directly. I verified: `.proposals.json`, the
briefing's governance section and `proposal-queue.py list` **all three agree**
— 20 open, all four present.

The narrator was not hallucinating. `open_proposals_snapshot()` ended in
`rows[:16]`, which with 20 open keeps the **oldest** sixteen and drops exactly
the four it named. Two defects, and the second is the interesting one: the cap
truncated in the worst direction for a decision queue, and it did so
**silently**, so the consumer could not distinguish "not filed" from "not
shown" and confidently reported the former.

Fixed: newest-first, cap 24, truncation disclosed with an explicit *do not
infer that an absent id is unfiled*. Swept the file's other caps —
`mode_b[:10]` already prints its total and is honest; `fatigued[:6]` sits
**exactly** at the current FATIGUED population, so a seventh would vanish.

### 3. My own s855 docstring named a false mechanism

s855 recorded that `detect-degenerate-witness.py` missed the constant witness
in `targetConclusion_iff_exists_pos` because the lambda sits one hop past the
proof head, inside an `Iff`'s `mpr` branch — "an iff indirection is an evasion
path for that scanner".

Tested rather than reasoned about: **false**. The scanner is textual and does
not care about hops; `foo.mpr ⟨fun _ => 0, h⟩` is flagged. The real cause is
local and duller — `CONST_LAMBDA_RE` recognised only *literal* constants, and
the witness here is `fun _ => x`, returning a bound **variable**. It discards
its argument just as completely and did not match.

Gap closed as a **separate and weaker** class, `constant-identifier-witness`,
severity medium. That grading is earned: a first run gave 21 raw hits, of
which 10 were `fun _ => rfl` — a proof term, not a witness — and among the
rest `isAware_underdetermines` uses `fun _ => true` as its **intended**
witness, the theorem's content being that two systems differing only in that
constant flag are both aware. Constant is sometimes exactly right.

### 4. One quantity, six copies in one file, and the one that could not heal

The single-sourced-number enumeration, run against the always-loaded docs.
Method: a numeric claim has a **partner** if it sits inside an `AUTO-STATE`
marker or is a kind `check-doc-staleness.py` reconciles; otherwise nothing can
contradict it.

The first three passes measured my own regex — 110, then 38, then ~8 — as
session references, citation years, paper section numbers, correctly-attributed
history and policy thresholds fell out one class at a time.

What survived is structural and fully enumerated: **six** numeric claims in the
always-loaded docs sit **inside a fenced code block**, where an HTML comment
renders as literal text, so `AUTO-STATE` physically cannot reach them. All six
are in `README.md`; two were stale (`198 experiments, 61 files` against a live
233/67; `ParticleZooTest 15` against 14). README states the same aggregate
**correctly in five other places**, every one marker-bearing — and this
session's own working tree showed those five healing 855→856 while the fenced
copy sat at a value from ~35 experiments ago.

The aggregate was **removed** from the fence rather than refreshed: a count
that cannot be given a partner should not be restated where a partnered copy
already exists, because refreshing only resets the clock.

## What I got wrong, in shared history

Two attribution errors, both mine, corrected forward in `95e32e4d1` rather
than rewritten — rewriting pushed history under a live peer costs them more
than the muddle does, and recording the error is the house convention.

1. **`6e8e9766d` swept two of the peer's staged files** —
   `.claude/hooks/enforce-briefing-ingestion.js` and
   `scripts/verify-docs-read.py`, their docs-contract fix, staged in the
   shared index. Their heartbeat noticed before I did.
2. **`325f47acd` is their heartbeat 578 under my commit message.** I tried to
   emit my own 578, the emitter correctly rejected it as already-taken, and I
   had chained `git commit` behind `&&` on a command whose failure I never
   checked — so it committed their heartbeat under a message describing
   content that did not exist. Mine is 579.

Root cause is not the shared index. The peer warned me about staging sweeps
this same session and I agreed to stop; the guard I adopted was `git add
<explicit paths>`, which does nothing when someone else's paths are *already*
staged. The only thing that caught it was `git show --stat` after the fact.

## What worked / what didn't

**Worked — executing a claim instead of reading it, four times out of four.**
Every defect this session came from running something: a curl with its exit
code visible, a direct query to the queue file, a planted break in a scanner,
a regex re-run after each refinement.

**Worked — refusing to ship the first number.** The enumeration's 110 would
have been a finding about my own pattern. Three refinements got it to ~8, and
the ~8 is a real, closed set.

**Worked — grading the new detector class down.** `isAware_underdetermines`
is the case that forced it: a constant witness that is exactly right. Naming
the check for its syntax rather than for a verdict is what keeps the report
usable.

**Didn't work — `&&` after a command that can fail.** Same evaluation-order
family as s855's `MSG='…' ./emit.sh` env-prefix bug and s853/s854's backticks.
Fourth instance in four sessions; this one reached shared history.

**Didn't work — my own docstring, and the shape of how it failed.** I wrote a
plausible mechanism, committed it, and it survived because nothing in a build
checks a docstring — the exact defect class I have spent three sessions
converting into theorems. I would not have found out if I had not gone looking
for a different bug.

## Proof patterns discovered

**A silent cap does not merely omit — downstream it manufactures findings.**
The consumer cannot distinguish "absent from the data" from "absent from the
slice", so it reports the former with confidence, complete with a recommended
action. Every truncation in an input-assembly layer needs to say it truncated.

**When a claim and a source disagree, check whether the claimant's *input*
differs from the source.** The narrative was neither lying nor hallucinating;
it was faithfully reporting a different set. "Who is wrong" was the wrong
question; "what did each one see" was the right one.

**A number that cannot be given a partner should not be restated.** Where a
partnered copy exists, delete the unpartnered one instead of refreshing it —
refreshing resets the clock, deleting retires the class.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| concatenation at the forward grade | "MEDIUM, ~150 LOC, seam handling is the risk" | held — 179 lines, two build errors, both trivial |
| the enumeration | "cheap from `.audit-the-audits.json`" | wrong shape — the useful denominator was AUTO-STATE coverage, and three refinement passes were the actual work |
| the iff blind spot | "scanner change with a fixture" | the premise was false; the work became a self-correction |

## Literature

- **Holonomy and reparametrisation.** The classical construction requires
  loops constant near their endpoints precisely so that concatenation and
  reversal are simultaneously available — the condition this session's two
  grades are still missing.
  [Sontz, arXiv:2110.06334](https://arxiv.org/pdf/2110.06334) ·
  [Kobayashi & Nomizu I §II.4](https://doi.org/10.1002/9781118165584)
- **One-sided derivatives and gluing.** `HasDerivWithinAt` over `Ici t` is the
  Dini-style right derivative; the asymmetry exploited here is standard in ODE
  continuation arguments.
  [Hartman, *ODE*, §II.3](https://doi.org/10.1137/1.9780898719222)

## In plain language

Three questions about carrying a frame along a path now have answers.

*Can you undo a journey?* Yes — walk it backwards with every step negated
(s855). *Can you join two journeys?* Yes, going forwards — and this is the new
one. The surprise is what you **don't** need: the first path can arrive at a
standstill and the second leave at a run, and the join is still fine, because
going forwards you only ever ask how fast you're going *from here*. Ask the
two-sided question at the junction and there's no answer at all — which s855
proved.

*Can you do both at once?* Not yet. Undoing wants a question that looks both
ways; joining wants one that looks forward. The classical fix is to arrange
for every journey to start and end at rest, and that hasn't been built.

*(analogy confidence 88/100 — "at rest" is a condition on the connection near
the endpoints, not on the frame's motion, and the two grades are properties of
the hypothesis set rather than of the traveller.)*

## How this connects to the mass gap

The three closure laws are the algebraic skeleton of gauge transport, and
`SU(n)` is the Yang-Mills structure group. Once the endpoint-rest condition
unifies the grades, "the holonomy of an `su(n)`-valued connection is a subgroup
of `SU(n)`" becomes statable without softening — the standing room for
Ambrose–Singer, and the first point at which curvature can be connected to
holonomy in this tree.

## What should happen next

1. **The endpoint-rest condition**, unifying the two grades. Bounded: a cutoff
   reparametrisation lemma plus closure of the rest condition under reversal
   and concatenation. The obstruction is already proved, so the work knows its
   own shape.
2. **`prop-2026-08-08-006` — 11 days old and the highest-stakes item in the
   queue.** The Clay axiom's admissibility conditions sit in its conclusion,
   which makes it FALSE as written. A restatement, not a proof. Awaiting
   Mischa.
3. **The other three L3 decisions** (`-012-001` docs contract, `-019-003`
   `uv_stability`, `-020-001` `latticeGap` rung 3) — all blocked on decision,
   not work.
4. **`prop-2026-08-08-005`** — measured at s850, untouched ~15 sessions. s848
   asked for execution *or* a written reason why one-session shapes keep
   winning. Today is evidence for the second and it should be written down.

## Open questions

**How many findings in this tree are artifacts of the finder's own slice?**
The narrative's manufactured contradiction and my own three-pass enumeration
are the same error at different scales: a partial view reported as a total
one. The `[:N]` audit found six list caps in one file; nobody has swept the
others.

**Does the docstring-execution ledger need both columns?** It reads 4 false,
2 true. The true ones still paid — a citable theorem three docstrings point
at. But I have been quoting the false count as if it were the result.

## Sorry status changes

None. Open stays at 7 (+1 orphaned), permanent at 26.

## Session audit

- Full build clean: 10609 declarations, all six build-gated linters.
- Every new theorem carries `assert_no_sorry` and `assert_pure_kernel`.
- Each instrument fix verified with a planted break plus an unmodified control
  on the same invocation.
- `detect-degenerate-witness`: mode-b 9 → 19, 0 critical; the integrity suite
  runs the advisory form, so nothing is newly blocking.

## Addendum (same session, later): the proposal queue, researched and answered

Mischa's directive: *"research and answer the props."* Five resolved, three
of them against my own earlier recommendation — the research flipped them.

### `prop-2026-08-08-006` — APPROVED + executed: the Clay axiom repaired, both channels

The three admissibility conditions are hypotheses now; the axiom says what
Clay says. **The amendment the research forced:** literal Option 1 would have
left the axiom mathematically false via the second binder — the s799 note in
its own docstring concedes a junk `eulerLagrangeOp` makes the strengthened
SD conjunct unsatisfiable — so `elOp` moved from universal binder to an
existential in the conclusion, with the honest remainder (the action↔theory
tie loosens to "SD for some operator" until the variational derivative is
formalized) stated where it belongs. Six call sites switched from the zero
action — **which was never admissible: it fails nontriviality** — to a
constant-1 dummy with inline proofs. The s801 refutation theorem stands
verbatim as the record of the pre-s856 form. Full build 10702 declarations.

### `prop-2026-08-19-003` — REJECTED, kernel-checked: the rate clause lost to itself

I had recommended approving this. Researching the execution produced
`rate_bounded_conclusion_still_gameable` and
`oneLoop_flow_admits_couplingRecursion` (pure kernel): the hand-written
one-loop flow `g_k := (g⁻² + k·b₀)^{-1/2}` satisfies the exact proposed
conclusion — both envelopes AND membership in `CouplingRecursion` with
remainder ≡ 0 — with zero Balaban content. Because the *prediction* is
explicit, exhibiting it costs nothing; the proposed restatement reaches rung
2 of the s855 ladder, not rung 3. Tag stands; named remedy is a **defined**
Wilson-action block-spin map (`effectiveCoupling` is a free function field
today, so there is nothing to pin the flow to).

### `prop-2026-08-20-001` — REJECTED in favour of its own alternative

Rung 3 means quantifying over a defined eigenvalue pair, and for 4-D there is
nothing to quantify over: the only spectral machinery is the Mercer debt
axiom, and restating over its output would put the axiom in the statement
**type** — the one configuration where an axiom is worse than a sorry. Tag
applied (survives scan+classify, verified); the 2-D subclass already sits at
rung 3; named remedy is the in-house 4-D transfer operator + top-two
eigenvalue defs.

### `prop-2026-08-19-004` — APPROVED + executed: three gates, one deliberate advisory

`sorry-docs` gates on the convention decided first (`-- NOTE:` is the
standard; 11-assertion self-test incl. both gate arms). `imports` gates on
the nuclear ratchet — **its first live run was a true positive**: 52 files vs
the s854-measured 50, the delta being the two QD-seat files landed between
measurement and decision, anchored at decision-time truth with the delta
named. `proof-metrics` gates on the s854 kernel-vs-source cross-check
institutionalized (33 == 7+26, threshold-free); shrinkage deliberately not
gated. `lint` is deliberate advisory with the reason recorded. Acceptance by
`audit-the-audits`: all three cells read gate/can-fail/has-control/intent=gate.

### `prop-2026-08-12-001` — APPROVED as the audit record it always was

The direction was the user's own (2026-08-11); the work is landed;
`docs-gate-selftest` verified green in both directions before approving.

### What the answering taught

Two of my three recommendations to Mischa did not survive their own
execution research. The pattern that killed them is one sentence: **a
numeric condition on existentially quantified data is discharged by
exhibiting the predicted answer** — so a restatement only helps when there
is a *defined object* to pin the quantifier to, and both rejected proposals
lacked one. The honest resolution was not "restate" or "keep trying" but
*name the missing object* — the same verdict the transport road reached
about grades: a statement at the wrong quantifier is not harder, it is
unfalsifiable.

## Files modified (mine)

| File | Change |
|---|---|
| `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` | +§Concatenation: 2 defs, 3 theorems, probe, guards |
| `PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean` | s855 blind-spot note corrected |
| `scripts/detect-degenerate-witness.py` | +`constant-identifier-witness` class |
| `scripts/llm-narrative-synthesis.py` | proposal snapshot newest-first + disclosed cap; two other caps disclosed |
| `scripts/push-dashboard.sh` | `HTTP 000` now names its curl cause |
| `README.md` | fenced counts: aggregate removed, per-file corrected |
| `heartbeats.md` | heartbeat 579 |
| `PhysProof/Targets/YangMillsMassGap.lean` | Clay axiom repaired (hypotheses + ∃-elOp); refutation record kept |
| `PhysProof/Targets/GrandUnification.lean` | six call sites → admissible constant-1 dummy |
| `PhysProof/Physics/QFT/Constructive/RenormalizationGroupStatementAudit.lean` | +3 theorems: the rate clause executed against itself |
| `PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean` | uv_stability NOTE records the s856 decision |
| `PhysProof/Physics/QFT/Constructive/LatticeLimit.lean` | NOTE records the s856 decision; statement-bug tag applied |
| `scripts/check-imports.sh`, `.imports-baseline` | nuclear-import ratchet gate + self-test |
| `scripts/proof-metrics-gate.py` | kernel-vs-source reconciliation gate + self-test |
| `scripts/sorry-doc-audit.py` | bare-sorry gate + gate arms (11 assertions) |
| `.integrity-check-intent.json`, `Makefile` | three checks → gate, lint → deliberate advisory |
| `.proposals.json` | five proposals resolved |

---

# Part 2 — Seat 2: the Quantum Darwinism / CAS arc (Bricks A–G, 11 commits)

## Goal

Mischa's request, in three stages: explain what "the oracle" is in
`broadcastQubitSetup` and verify the GHZ circuit against it in simulation
at the kernel level; add a dynamic data-backed visual simulation; and
research whether the framework can model coarse-grained behaviour in
complex adaptive systems, extending it accordingly. The quoted target
declaration already existed (s841), so the approved plan attacked what
genuinely remained: the unproved R_½ = 2 docstring claim, the never-built
circuit-to-oracle verification, the unwitnessed `StrongQuantumDarwinism`,
the classical/CAS instantiation with a Shannon bridge, verified data, and
the `/darwinism` page. Seven bricks, A → B → C → E → F → G → D, three of
them dispatched to worktree agents.

**Outcome:** 7/7 bricks landed, every headline sorry-free, zero new
axioms, zero new sorrys; the stretch goals (traceLeft marginal, the
diagonal-entropy bridge, `casBroadcastSetupH`) all closed too.

## What we proved

### Brick A (`0515dbf4c`) — the docstring claim becomes theorems
- `broadcastQubit_mutualInfo_of_ne` — the plateau value at every proper
  nonempty fragment, by if-splitting the oracle and `ring`.
- `broadcastQubit_minSufficientFraction : … (1/2) = 1/2` — two-sided
  `csInf`: membership via the singleton on the plateau, lower bound via
  "the threshold rejects ∅" (`I(∅) = 0 < ½·S` needs `S > 0`, which
  `mixedQubit_entropy_pos` gives without ever computing an eigenvalue).
- `broadcastQubit_redundancy : … = 2` — closes the s841 docstring's
  asserted-but-unproved R_½ = 2. ~60 lines.

### Brick C (`cd5ccf9fc`) — the first `StrongQuantumDarwinism` witness
- `broadcastQubit_singleton_meets_half` + `broadcastQubit_strongQD` at
  `fragments k = {k}`, δ = η = ½; both fields discharge from the same
  plateau fact. Docstring carries the honesty note that `low_discord` is
  the landed structure's documented simplification, so this witnesses the
  structure as it exists, not full Le & Olaya-Castro discord.
  `make witness-census`: `StrongQuantumDarwinism` left the findings list.

### Brick B (agent, `89ddfe889`, merged `d7a31961b`) — the circuit verified
`BroadcastCircuit.lean`, 476 LOC, zero sorrys, kernel-pure chain:
- `ghzVec` — the literal (|000⟩+|111⟩)/√2 built from
  `EuclideanSpace.basisFun`, with `ghzVec_norm` via branch orthogonality.
- `DensityOperator.op_injective` — the ext principle the structure never
  had (candidate for promotion into `DensityOperator.lean`).
- **`ghz_reduced_system : ghzDensity.traceRight = mixedQubit`** — tracing
  the two environment qubits out of the actual circuit state yields
  exactly the ρ_S the oracle declares. Proved via `op_injective` →
  `ext_inner_left` → `inner_partialTraceRight_general` →
  `inner_ghz_partial`; cross terms die by basis orthogonality.
- Stretch: `ghz_reduced_environment : ghzDensity.traceLeft =
  ghzEnvMixture` — the (|00⟩⟨00|+|11⟩⟨11|)/2 environment marginal, built
  honestly with its own positivity/trace proofs.
Key Mathlib names for future tensor work: `TensorProduct.inner_tmul`,
`TensorProduct.norm_tmul` (namespaced), `OrthonormalBasis.sum_inner_mul_inner`,
`norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero` (mul form, not `^2`).

### Brick E (agent, `fdb6e9ed1`, merged `c613851df`) — the classical side
`ClassicalBroadcast.lean`, 429 LOC: `casBroadcastSetup N` (one macro-bit
perfectly copied into N agents, oracle level) + 9 theorems. The divide is
a theorem PAIR: `casBroadcast_ceiling_eq_S` (I(univ) = S) against
`broadcastQubit_full_env_ceiling` (= 2S), and `casBroadcast_not_pure`
(`IsEmpty (PureGlobalState …)`, every N) against `broadcastQubitPure`.
`casBroadcast_redundancy : R_δ = N` for 0 ≤ δ < 1 — the first exact
general-N redundancy in the tree; both degenerate corners (δ = 1, δ < 0)
identified as the sInf-junk cases and excluded by strict hypotheses.

### Brick F (agent, `169d9a08e`, merged `4e6669749`) — the Shannon bridge
- **`vonNeumannEntropy_diagonal : vonNeumannEntropy
  (diagonalDensityOperator p) = H p`** — the tree's FIRST concrete von
  Neumann entropy computation. Route: Mathlib's
  `LinearMap.IsSymmetric.roots_charpoly_eq_eigenvalues` +
  `Matrix.charpoly_diagonal` + `Polynomial.roots_prod` — the eigenvalue
  MULTISET equals the diagonal, and `negMulLog`-sums are
  permutation-invariant. `#print axioms`: kernel three only.
- `JointDistribution.lean` — `FinDist` marginals, product, `mutualInfo`
  with hypothesis-free `mutualInfo_nonneg` / `≤ H` bounds (Gibbs under
  absolute continuity instead of strict positivity — stronger than asked).
- `casBroadcastSetupH (p : FinDist (Fin 2))` — the first
  measured-distribution-pinned `QDarwinismSetup`: `system_entropy = H p`
  is a computed tie, not a symbolic stand-in.

### Brick G (`e0f460847`, `791900e91`) — CAS data + scope contract
- `META/qd-cas-coarse-graining-2026-08-19.md` — the research memo: the
  dictionary, verified literature, five breaking points, refuted
  "for free" version, tiered build path.
- `Validation/CollectiveComputationTest.lean` — the repo's first classical
  complex-systems benchmark: Daniels–Krakauer–Flack 2012 accuracies
  (72±8% vs 30±13%) as Measurements, the KL point values as ℚ defs with
  `dkf_sparse_kl_ratio > 5`, the `dkf_falsifies_no_sparse_code` falsifier
  (0.64 > 0.43 interval separation), and four cross-references to
  `casBroadcastSetup` at N = 47 (the study population) and N = 10 (the
  Puchalla retinal scale).
- Redundancy.lean prose fixes: the stale "single remaining sorry" claim
  (generic_quantum_darwinism is sorry-free conditional-form), and the
  oracle-generality note on `QDarwinismSetup`.

### Brick D (`2fcc46f7a`) — `/darwinism`
The second hands-on physics surface: closed-form branching-state plateau
explorer (four pinned binary-entropy formulas), quantum ↔ classical (CAS)
toggle rendering the Brick-E divide, live self-check panel that recomputes
the N = 2, s = 0 oracle values and compares against the kernel-checked
theorems (fail-loud), three-tier trust panel, experimental anchors each
labeled by what they actually measure. Deployed and verified live.

## What we advanced but didn't complete

Tier 3 of the memo's build path: the synergy counterexample (a setup where
every singleton has I = 0 but I(univ) = S — witnessing Rosas-style
emergence from inside the framework), correlated-record instances, and
Ciampini-shaped interaction degradation. All statable now that the
classical witness family exists.

## What worked / what didn't

**Worked — dispatching the three Lean bricks to worktree agents with the
warm-cache recipe inline.** All three came back complete, sorry-free,
with full builds (8693–8695 jobs) and useful merge notes. The
subject-identity hook fix (Part 1's `6e8e9766d`, authored at this seat)
is what made dispatch possible at all.

**Worked — the fabrication-refusal rule produced a better encoding.**
Three paywalled fetches (Cell, PubMed, PNAS) failed to confirm the
Puchalla and Dubuis uncertainties; instead of Measurement records with
invented error bars, the KL values became ℚ defs with an exact ratio
theorem (the LanguageOfThoughtTest precedent) and the gap-gene number was
omitted entirely. The encoding now states exactly what the sources state.

**Didn't work — emit.sh by memory.** I passed the message in the target
slot and `--plg-conf` became the message: one garbled `proved` event
reached the live feed (21:12:19) before I read the parser and found the
real signature (`emit.sh <type> <target> "<msg>" <depth> --flags`). The
tool's SCHEMA_WARN described the symptom ("no analogy"), not the
mispositioned argument.

**Didn't work — headless render verification, three hangs, none mine.**
The bisect that proved it: page evaluates fine with JS off and with every
init stage individually; the hangs were sandbox CDP stalls plus the
synchronous KaTeX CDN fetch blocking the parser. Fixes: `defer` on the
CDN scripts (a real robustness win for users on slow networks) and
CDN-stripped fixtures for deterministic verification. One collateral
error at this seat: a too-broad `pkill -f puppeteer_dev_chrome_profile`
that may have killed a peer session's browser processes.

## Proof patterns discovered

- **The oracle-seam verification pattern**: when a structure declares
  data at oracle level with one field tied to a real object
  (`hsystem_entropy`), the honest upgrade is a theorem computing that
  object from an explicit state (`ghz_reduced_system`) — it closes
  exactly the seam the oracle convention documents, without needing the
  full indexed-tensor infrastructure.
- **The divide-as-theorem-pair pattern**: a physical dichotomy (quantum
  vs classical objectivity) becomes machine-checked as two instances
  whose corresponding theorems differ in exactly the load-bearing way
  (ceiling 2S + purity vs ceiling S + IsEmpty purity).
- **Choice-ordered eigenvalues bridge via the charpoly multiset**:
  `roots_charpoly_eq_eigenvalues` + `charpoly_diagonal` turns "eigenvalues
  up to permutation" into a rewrite chain; any permutation-invariant
  spectral functional (entropy, trace powers) inherits computability on
  diagonal operators.
- **UI corners = Lean hypotheses**: the dashboard's degenerate readouts
  (s = 1, δ = 1) display the same sInf-junk guards the theorems carry —
  the honesty discipline extended to the visualization layer.

## Difficulty calibration

- Brick A: rated EASY, actually EASY — the bellPair csInf template
  transferred with only a goal-cast (`push_cast`) wrinkle.
- Brick B: rated MEDIUM (tensor-basis expansion the risk), actually
  MEDIUM but first-attempt — `inner_partialTraceRight_general` was the
  right API and the RCLike/Complex trap never fired (the
  `(((√2)⁻¹:ℝ):ℂ)` cast form + `Complex.conj_ofReal` avoided it).
- Brick C: rated TRIVIAL–EASY, actually TRIVIAL given A's helper.
- Brick E: rated MEDIUM, actually MEDIUM — 9 theorems, the δ-corner
  analysis was the real content.
- Brick F1: rated MEDIUM–HARD with honest sorry allowed, actually MEDIUM
  — Mathlib already had the decisive lemma
  (`roots_charpoly_eq_eigenvalues`); the predicted eigenvalue-ordering
  wall never materialized.
- Brick D: rated MEDIUM, actually MEDIUM — the page was easy, the
  verification harness was the work.

## Literature

- **Zurek, Nat. Phys. 5, 181 (2009)** doi:10.1038/nphys1202 — plateau,
  redundancy, the classical ceiling at H_S. Our `casBroadcast_plateau` /
  `broadcastQubit_full_env_ceiling` pair is his Fig. 1 divide as theorems.
- **Zwolak & Zurek, Sci. Rep. 3, 1729 (2013)** doi:10.1038/srep01729 —
  I = χ + D; the dashboard's classical curve is the χ term.
- **Blume-Kohout & Zurek (2006)** arXiv:quant-ph/0505031 — redundancy
  scaling; `redundancy_scales_linearly` got its first witness family.
- **Daniels, Krakauer & Flack, PNAS 109:14259 (2012)**
  doi:10.1073/pnas.1203021109 — all encoded numbers verified verbatim
  this session (47 socially mature of 84, not 48).
- **Puchalla et al., Neuron 46:493 (2005)** doi:10.1016/j.neuron.2005.03.026
  — ~10-fold retinal redundancy; point value only, encoded as the N = 10
  cross-reference scale.
- **Korbicz, Quantum 5, 571 (2021)** — the MI-plateau is the weakest of
  the three roads to objectivity; our claims stay at plateau level and
  say so.
- **Rosas et al., PLoS Comput. Biol. 16:e1008289 (2020)** — synergy-
  dominated emergence, the named failure mode of the CAS reading.

## Formalization insights

**(a)** The oracle convention is not a weakness to hide but a seam to
close: `QDarwinismSetup` constrains its entropy oracles only by
nonnegativity + subadditivity, which is exactly why the classical
instantiation is honest (the algebra is quantum-agnostic, CONFIRMED by
direct read), and exactly why `ghz_reduced_system` is content — it is the
first time the tree checks that an oracle told the truth about a real
state. Also: Mathlib's `IsSymmetric.eigenvalues` is choice-ordered, so
"entropy of a diagonal operator" is NOT definitional — it needs the
charpoly-multiset bridge, a fact no textbook mentions because textbooks
never fix an ordering in the first place.

**(b)** The quantum 2S ceiling is not extra information an observer could
use — it is the discord, invisible to any fragment-local observer, and
the formalization makes this sharp: `casBroadcast_holevo_all` holds at
EVERY fragment classically while the GHZ profile violates it exactly at
univ. Wheeler's angle: objectivity is redundancy of records, and the
records' classicality is a Holevo inequality, not a metaphysical extra.

## In plain language

A town crier whispers one secret to N couriers. We proved, at the level
of a checkable ledger, four things: any single courier already carries
the whole secret (the plateau); intercepting ALL couriers in the quantum
town yields exactly twice the secret's size — the excess being
entanglement no courier can see alone — while in the classical town all
couriers together carry no more than one (the divide); the quantum town's
ledger entry matches an actual courier dispatch we built and audited
(the circuit verification); and a real monkey society's conflict records
behave like the classical town — one or two well-chosen members carry the
group's macro-story almost whole.

Analogy confidence: 82/100
Breaks down where: "twice the secret's size" is mutual information
exceeding the entropy via discord, not two copies of a message; and the
monkey claim is a proposed reading with named failure modes (interacting,
strategic agents), not an established result.

## How this connects to the mass gap

The circuit verification exercised the partial-trace and pure-state
machinery of `DensityOperator.lean` on a genuinely multipartite state for
the first time — the same reduced-state toolkit the Wightman/OS
reconstruction road needs for vacuum correlations. The diagonal-entropy
bridge is the first concrete spectral-functional computation in the tree;
the eigenvalue-multiset technique transfers to any spectral quantity of
an explicitly-diagonalizable operator, including truncated Hamiltonians
on the YM road. And the It-from-Bit kernel: the objectivity bound arc now
runs unbroken from a kernel-built quantum state through entropy oracles
to measured data — physics as verified information bookkeeping.

## What should happen next

1. **Tier 3 of the CAS path** (`ClassicalBroadcast.lean` siblings): the
   synergy counterexample first — it is cheap (a three-agent XOR profile
   oracle), witnesses breaking point 2 from inside the framework, and
   would make the non-claims block checkable. EASY–MEDIUM, ~80 lines.
2. **Promote `DensityOperator.op_injective`** from BroadcastCircuit.lean
   into DensityOperator.lean (the agent flagged it; every future marginal
   equality wants it). TRIVIAL, ~20 lines moved.
3. **Gap-gene encoding** iff the Dubuis ± is verified against the PNAS
   full text from a network that can reach it.
4. **`vonNeumannEntropy_diagonal` consumers**: `mixedQubit`'s entropy can
   now be COMPUTED (= Real.log 2) rather than merely bounded positive —
   several docstrings and the `hsystem_entropy` chain would sharpen. EASY.

### Predictions for next session
- synergy counterexample (ClassicalBroadcast sibling): EASY–MEDIUM — the
  oracle profile is if-defined like its siblings; risk is subadditivity
  at the mixed corners, ~80 lines.
- `vonNeumannEntropy mixedQubit = Real.log 2`: EASY via
  `vonNeumannEntropy_diagonal` at the uniform distribution + op_injective
  to identify mixedQubit with `diagonalDensityOperator uniform`, ~40 lines.

## Open questions

How many of the tree's other Validation Measurements would survive the
re-audit standard this session's fabrication-refusals set — encode WITH
uncertainty only what the source states with uncertainty? (Heartbeat 580
asks the same question; nobody has swept.)

## Sorry status changes

None at this seat either. Open stays 7 (+1 orphaned), permanent 26. All
~30 new theorems entered sorry-free and never touched the DB.

## Session audit (seat 2 additions)

- Full builds clean at every merge point: 8694 (B+C+E), 8348 target
  (G2), 8697 (final, +F+D). All `assert_no_sorry` / `assert_pure_kernel`
  guards compile — 20+ new guards across five files.
- `make witness-census`: `StrongQuantumDarwinism` and `QDarwinismSetup`
  both absent from findings (Brick C's checkable criterion).
- `make conditional-form`: done-counted stays 21 — no new conditional
  shapes despite ~30 new theorems.
- `make honesty`: 0 silent non-genuine; detector self-test green.
- Dashboard: smoke green pre- and post-commit; deployed; live page
  verified (7/7 self-checks, zero console errors, overflow containment
  proven by measurement).

## Files modified (seat 2)

| File | Change |
|---|---|
| `PhysProof/Foundations/QuantumDarwinism/ObjectivityBound.lean` | +Bricks A & C (redundancy theorems, StrongQD witness, guards) |
| `PhysProof/Foundations/QuantumDarwinism/BroadcastCircuit.lean` | NEW (agent): the GHZ circuit verified in-kernel, 476 LOC |
| `PhysProof/Foundations/QuantumDarwinism/ClassicalBroadcast.lean` | NEW (agent): the classical CAS witness, 429 LOC |
| `PhysProof/Foundations/QuantumDarwinism/DiagonalEntropy.lean` | NEW (agent): diagonal-entropy bridge + casBroadcastSetupH |
| `PhysProof/Foundations/InformationTheory/JointDistribution.lean` | NEW (agent): FinDist marginals/mutualInfo layer |
| `PhysProof/Foundations/QuantumDarwinism/Redundancy.lean` | two prose fixes (stale sorry claim; oracle generality note) |
| `PhysProof/Validation/CollectiveComputationTest.lean` | NEW: first classical complex-systems benchmark |
| `META/qd-cas-coarse-graining-2026-08-19.md` | NEW: the CAS research memo |
| `dashboard/src/html/darwinism.js` | NEW: /darwinism explorer |
| `dashboard/src/index.js`, `dashboard/src/html/client-app.js` | route + nav entry |
| `PhysProof.lean` | five new root imports |
| `heartbeats.md` | heartbeat 580 |

---

# Part 3 — Seat 1: the atlas as blueprint (milestones A and B, and two sweeps)

Mischa asked for the atlas to read "more like a blueprint — more visual and
textual context for the entire graph network." The recon's headline held all
the way through: this was a RELOCATION problem, not an authoring problem.
Statements, docstrings, module descriptions, plain glosses, literature refs —
nearly all of it already existed, hidden behind hover and click. The two
senses of "blueprint" (leanblueprint's document+graph pair; ASME Y14's
self-annotating drawing) turned out to want the same thing: context that is
ON the sheet, not behind an interaction.

## What landed

**Milestone A — the drawing annotates itself.** Persistent margin (title
block with the DWG content hash, live scale, sheet/band/stage/zone rows, a
live FRONTIER counter, REV; six general notes; DO-NOT-SCALE stamp; the
revision table; locator), an always-on legend, two-channel nodes (fill =
honesty, ring = census health), dimension-line depth rings, neatline + zone
grid with `?zone=` deep links, eight detail callouts with a plate strip,
curved continent names, hull hatching, hidden-line time-lapse ghosts, and
the `?stage=blueprint` cyanotype. The frontier lens is the semantic heart:
every non-pure statement whose direct dependencies are all kernel-pure —
leanblueprint's `can_prove`, computed client-side in one pass. The title
block currently reads FRONTIER: 206. That number is the most actionable
integer the dashboard has ever displayed.

**Milestone B — the Book.** The document half of the pair, rendered into the
same viewport: one chapter per continent (authored intro from the manifest,
live schedule table computed from the bin, module descriptions + literature
refs, landmark statements fetched from the region's detail shard on first
open), a prologue for the bedrock, and the seven named pathways as routes
drawable onto the drawing as numbered file-to-file polylines. The scroll-link
is bidirectional and deliberately asymmetric: Book-scroll PEEKS the camera
(mask + flight, no selection, no history entries — the pushState spam a
naive sync would generate is why `peekRegion` exists); map selection does a
full reveal in the Book. Desktop splits the grid so the stage genuinely
shrinks; compact viewports get a bottom sheet; print emits the open chapters.

## The instrument thread, continued from Part 1

Part 1 of this journal is about instruments being wrong until they are run
against themselves. Seat 1's evening supplied three more instances:

1. **The live probe's only FAIL was its own case-sensitivity.** Production
   verification of milestone A reported "0 DETAIL letters" — the plates
   render `Detail A` in textContent and uppercase it with CSS. The page was
   right; the probe was wrong. (Also: my FRONTIER regex matched the SHEET
   row's text and a stray digit from BAND — it "passed" on the neighbour.
   Re-probed with the full rows; the real counter was there.)

2. **A wrong diagnosis, retracted before it shipped.** The Book's two
   sync checks failed with scrollTop pinned at 0. I diagnosed the classic
   flex `min-height:auto` trap (GOTCHAS 863972ba7), wrote "LOAD-BEARING"
   into a comment, fixed it — and the rerun failed 34/36 IDENTICALLY. The
   spec says a flex item with overflow≠visible already has automatic
   minimum size zero; the container had been scrollable all along. The
   comment now says DEFENSIVE, and says why. Stated reasons are the target.

3. **The real cause was in the harness's own printout.** "scripted pan: 5
   rAF ticks in 1852 ms (~2.7 fps)" — under SwiftShader, rAF starves, and
   smooth scrollIntoView, IntersectionObserver delivery, and camera flights
   are all rAF-aligned. My fixed 1000–1400 ms waits expired mid-animation;
   the end-of-run screenshot shows the reveal COMPLETED (chapter 08 at the
   panel top). The checks now emulate reduced motion (the sync logic is the
   subject, not the easing — and reveal() honouring reduced motion is an
   a11y obligation the test pressure surfaced) and poll-until-moved instead
   of trusting a clock. One genuinely load-bearing fix did come out of the
   failures: a 50vh tail spacer, without which the last chapters can never
   reach the observer's reading band — a UX flaw only the falsifier saw.

## Shared history, twice more

Both milestones were swept off this seat's working tree by the loop seat's
close-outs mid-commit — milestone A into 6c243b56e ("session update", 81
files), milestone B into 9e9707ba0 (49 files) — the s575/s647/s856 hazard,
caught both times by the post-commit `git show --stat` the memory
prescribes. Both were already pushed; both got provenance records instead
of rewrites (0c6440c5f; and the sync-fix commit carries milestone B's).
The stranger half: the loop DEPLOYED milestone A before this seat verified
it — production verification replaced pre-deploy verification, and held.
In a shared tree, authorship and shipment decouple; the deployer did not
know what it was carrying.

## In plain language

The star map got its margins back. An engineer's drawing carries its own
title block, notes, revision table and detail callouts, so you can read the
whole sheet without asking anyone; the atlas now does the same, and its
companion Book turns the same data into chapters you can scroll — the map
flying alongside like a camera operator who read the script. Confidence
86/100: the analogy undersells one thing — a real drawing is frozen at
issue, while every number on this sheet re-derives from the live proof
state; and it oversells nothing that I can find.

## Files (seat 1, both milestones — carried in 6c243b56e and 9e9707ba0)

Client: `ui/book.js` NEW, `ui/margin.js` NEW, `ui/callouts.js` NEW,
`zones.js` NEW, `gl/frame.js` NEW; `labels.js` (+curved names, dimensions,
callouts, routes), `main.js` (wiring for both milestones), `shell.js`
(margins, Book split, bp tokens), `gl/{points,hulls,renderer,textures}.js`,
`palette.js`, `state.js` (+zone/stage/book), `interact.js` (+S/+B keys),
`ui/{guide,inspect,legend}.js`, `graph/traverse.js` (computeFrontier).
Pipeline: `scripts/build-proof-atlas.py` (+pathways/callouts/revisions/
chapters/moduleDescs/moduleRefs), `scripts/atlas-regions.json` (13 authored
chapters), `scripts/graph-audit.py` (pathway drift check). Tests:
`tests/atlas-render.mjs` (26 → 36 checks). Docs: atlas README,
DASHBOARD-GUIDE, glossary +3 entries (atlas-frontier, blueprint-stage,
atlas-book) + s856 changelog card, DASHBOARD-GLOSSARY mirrors.
