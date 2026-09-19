# Session 905 — 2026-09-18 — the drawings came back as a house

## Goal

The briefing's objective was the ranked #1, `bisectLimit_is_eigenvalue`, with
`bisectNth_converges_to_ith` as the fallback — the two bisection theorems that
s903 restated after their axioms were kernel-refuted and s904 reduced, sorry-free,
to one canonical hypothesis `IsSturmCount`. The one remaining brick, the Sturm
count for unreduced tridiagonal matrices, had been priced at 500–800 lines.
Session 904 had launched a three-planner design panel for it that died in five
seconds on the account's session limit; the seat itself then stalled for
seventeen hours until Mischa typed `resume`. This session began by relaunching
that panel and by closing session 904 (a close-out that had been waiting on the
peer seat's landings), and its shape was set by what the panel returned: not a
plan but the compiled brick. The rest of the session executed the briefing's
"build on" list in order — the brick landed, the ten overdue process-experiment
metrics recorded, the deploy decision left as a decision, and road-001's next
unit measured member-level and dispatched.

A second seat worked the same checkout in parallel. It carried s904's three
soundness landings into s905 and then took everything Mischa decided in
conversation over the day. First it finished the witness census the s904 fleet
had started. Then it acted on four decisions taken in one sitting: find the clone
behind the diverged dashboard before deploying anything
(`prop-2026-09-18-001`, option B); additive companions for the two docstrings
that promised structure their types lack (`prop-2026-08-20-003`, `-004`); the
ceiling on `emit.sh`'s queue flush (`prop-2026-08-24-002`); and re-verifying,
then executing, the eleven infra/tooling L2 proposals that auto-expired at the
s904 close-out. The clone search turned into the day's largest single event:
the "absent clone" was a second machine (the Mac seat), and its line had been
pushed only to the SourceHut mirror since 2026-08-31. Mischa chose a full merge
with history, and the dashboard was deployed from a commit that exists
everywhere again. The masthead proposal carried a design choice; Mischa took
option (B), and it landed last.

**Outcome:** 2 sorrys closed (`bisectLimit_is_eigenvalue`,
`bisectNth_converges_to_ith`), 1 brick of 879 lines landed pure-kernel
(`sturm_count_of_unreducedTridiagonal`), `FiniteDimSpectral.lean` sorry-free, 1
stale pillar referent corrected (Riemann reads 1 blocker, not 2), 10 overdue
process metrics recorded, 1 instrument repaired (the nolint audit), road-001's
45-carrier bloc measured closed and its deletion executed in four committed
steps (32 contaminated declarations deleted, among them the private axiom
`tendsto_product_tfc_axiom` and the kernel-refuted
`integralBounded_indicatorBdd_tendsto_axiom`, now `retired` in the registry;
carriers 45 → 11, actionable 40 → 9, headline contamination 12 → 4). Deploy withheld (the live
dashboard re-diverged; `prop-2026-09-18-001`).

**Outcome (second seat):**
- **Witness census complete:** 43 rows at the start of s904 → 1. 40 structures
  were witnessed in 34 files, one row was cleared by a detector repair, one was
  suppressed by design, and `NontrivialZetaZero` was kept and disclosed. The
  remaining row is a Hardy-1914 build-queue item, not an empty type.
- **Two additive companions landed:** `LorentzianGlobHypSpacetime` /
  `IsometricLocMorphism` with a proof that the base `LocMorphism` need not be
  isometric, and `ObjectiveQuantumToClassicalChain` with `redundancy_ge_two`.
- **The Mac line was merged:** 43 commits of history and 10 new Lean modules
  (+7,728 lines, counting the root import file). It brought three sorrys, all
  tagged permanent (P≠NP and two siblings).
- **Deploy done:** the live `sources.gitHead` resolves again, and
  `main...sourcehut/main` reads 0/0.
- **The `emit.sh` flush ceiling** (`prop-2026-08-24-002`, a separate approval)
  landed.
- **The eleven expired L2 proposals were executed after re-verification against
  HEAD (21 agents):**
  - 1 was already fixed on main;
  - 3 were already implemented on the Mac line and arrived with the merge;
  - 7 landed here in four commits:
    - meta-review vocabulary (`-006`, `-016`);
    - the refuted-called-debt detector with the warrant-empty upgrades (`-012`,
      `-014`);
    - mirror-sync honesty (`-004`, `-005`);
    - the masthead (`-08-19-001`).
- **One prose sweep:** 16 docstring lines no longer call the kernel-refuted PVM
  axioms "debt".
- **Validation:** five self-tests new or extended, each mutation-checked. Two
  mutants survive by design; see *What worked*.

## What we proved

- `sturm_count_of_unreducedTridiagonal {n} (H : RatHermitian n) (htri :
  IsUnreducedTridiagonal H.entries) : IsSturmCount H.entries H.isHermitian.eigenvalues`
  — for every rational $t$, the sign changes of the leading-minor sequence of
  $A - t\cdot 1$ (under the file's own zero convention `a*b<0 || (a==0 && b≠0)`)
  equal the number of Mathlib eigenvalues strictly below $t$. Route: $p_k :=
  (-1)^k\,\mathrm{charpoly}(A_k\otimes\mathbb{R})$ equals `leadingMinorSeq` at
  $t$ (`Matrix.eval_charpoly` + `RingHom.map_det`); Laplace along the last row
  then the last column gives $p_{k+2} = (a_{k+1}-X)p_{k+1} - b_k^2 p_k$ with
  $b_k \ne 0$ from the second clause of `IsUnreducedTridiagonal`; each $p_k$ is
  real-rooted via `Matrix.IsHermitian.charpoly_eq` descended along
  $\mathbb{R}\to\mathbb{C}$; an induction carries strictly interlacing root
  sequences (sign alternation at the roots of $p_{k+1}$, IVT in each gap, the two
  endpoint roots from real-rootedness rather than asymptotics); `sturm_step`
  shows the number of roots of $p_{k+1}$ below $t$ exceeds that of $p_k$ by
  exactly the `signChanges` flag in every zero case; summing over the prefix
  (`prefixChanges`, definitionally `signChanges` at $k = n$) and identifying the
  roots of $p_n$ with `H.isHermitian.eigenvalues` (with multiplicity) closes it.
  Closure exactly `[propext, Classical.choice, Quot.sound]`; `assert_no_sorry` +
  `assert_pure_kernel`. Commit fae2de31a (+1046/−92 in the module).
- `bisectLimit_is_eigenvalue` and `bisectNth_converges_to_ith` — bodies are
  the s904 reductions applied to the brick; closure the kernel trio; the two
  restated-on-2026-09-08 theorems are now genuinely proved. Guards on all three.
- The brick was produced by the design panel's polynomial planner as a
  compiled probe (`Z_all.lean`, 879 lines importing the real module) and
  **re-compiled independently** in the s904 verify worktree before anything was
  spliced (`META/sturm-brick-s905/Z_all_verify.out`, 0 errors). The judge scored
  the three routes 97 / 74 / 58 and its "synthesis" is a landing recipe. The
  landing agent reproduced the splice byte-for-byte (md5 `d5016bc3…`), rewrote
  the panel labels out of sixteen docstrings, built the module (3339 jobs) and
  both importers (8317, 8298), ran `conditional-form` / `axiom-discharge` /
  `exfalso` (nothing flagged in the module), and the merge got a full build on
  main: 8741 jobs, 0 errors.
- **`LCQFT.locMorphism_need_not_be_isometric`** (587b1c88b, `Physics/QFT/Axioms/LCQFT.lean`). The
  file's docstring says its morphisms are isometric embeddings, as in
  Brunetti–Fredenhagen–Verch. The type `LocMorphism` carries only an injective
  causal map, so the theorem exhibits one that is not isometric: the dilation
  $t \mapsto 2t$ on the timelike line, injective by `mul_left_cancel₀
  two_ne_zero`, doubling every interval. The companion adds what the docstring
  promised without touching the published type:
  - `LorentzianGlobHypSpacetime extends GlobHypSpacetime` carries an interval
    function (symmetric, zero on the diagonal);
  - `IsometricLocMorphism extends LocMorphism` carries the isometry field and
    proved `.id` and `.comp`, so the isometric morphisms form a category in
    their own right.

  Pure kernel.
- **`ObjectiveQuantumToClassicalChain.redundancy_ge_two`** (587b1c88b,
  `Foundations/QuantumDarwinism/NonlocalRealism.lean`). `QuantumToClassicalChain`'s
  docstring promised objectivity in the Ollivier–Poulin–Zurek sense, but its
  fields did not require it. The companion structure extends it with:
  - a `QDarwinismSetup.{0,0} N`;
  - a redundancy floor with `2 ≤ R₀`;
  - an `objectivity` field of type `HasQuantumDarwinism darwinism δ R₀`.

  The theorem, `le_trans c.two_le_R₀ c.objectivity`, reads the bound back out:
  every inhabitant's redundancy $R_\delta$ is at least 2, so the record is
  redundant rather than a single copy.
- **The witness census, second seat's share (s905):**
  - batch 4 (731efcedf): 11 structures in 9 files, among them a real Lorentz
    boost for the Prop-valued `IsLorentzMap`. The commit title says "ten" and
    "16 → 6"; the true figures are 11 and 16 → 5.
  - by hand (8284acbd3), after the fleet ran out of credits: `DigitalEncoding`
    (the empty program, `m := 0`, decoding to 0), `Interval`, and
    `InformationMassGap`.
  - `ProjectionValuedMeasure4` (a6286bf96): the one-atom Dirac PVM on any $H$,
    held by agreement until the peer's road-001 bloc deletion merged.

  Each has `assert_no_sorry` + `assert_pure_kernel`. Fresh census: **1
  unwitnessed / 239 structures**.

## What we advanced but didn't complete

- **road-001 U3b/U4/U5 — measured, then dispatched.** The member-level census
  (`META/road-001-census-s905/`) found that **no carrier of the two refuted PVM
  axioms has a non-carrier code consumer**: the 45-carrier bloc is closed under
  consumption, every member has a landed pure-kernel successor (40 closures
  probed at the kernel trio), and the only thing holding `integralBounded` in
  the tree is its own three refutation artifacts. The s902 note that
  `norm_integralBounded_le` was "used by the tfc chain" was prose — it has no
  consumer at all — and the sharp norm bound for every symbol
  (`norm_pvmBorelOp_apply_le_sharp`, same constant $C$) had landed since, so the
  "real symbols only" caveat in the road's own notes was stale too. The unit
  therefore became a reverse-topological deletion in four committed steps (the
  seven `Represents` terminals and the `Represents`/`PVMRepresents`/
  `borelFunctionalCalculus` family; the tfc chain plus the orphaned private
  axiom `tendsto_product_tfc_axiom`; the PVMIntegration leaves; the
  `integralUnbounded` bloc and, if its wrapper was its sole consumer, the second
  axiom), each editing the confinement gate's list in `PhysProof.lean`.
  Executed: step A (41dda119a) deleted the six Stones sites, `functionalCalculus_polynomial`,
  `SpectralMeasure.Represents`, `PVMRepresents`, `borelFunctionalCalculus`,
  retargeted the `#check` in `RiemannHypothesis.lean` to `RepresentsBorel`, and
  trimmed the confinement roster by ten; step B (0167f0b36) deleted the seven-
  member tfc chain (`tendsto_tfc`, `cauchySeq_tfc`, `inner_tfc_eq`,
  `ib_fun_indep`, `ib_indep`, `integralUnbounded_eq_limUnder`,
  `norm_integralBounded_le`) and the orphaned private axiom
  `tendsto_product_tfc_axiom` with its Mathlib-debt registry string
  (`SpectralTheorem.lean` 2200 → 1973 lines); step C (69c8b4db7) deleted the four
  PVMIntegration leaves (`cauchySeq_stepApprox_measurable`,
  `integralBoundedContinuous_eq_integralBounded`, `integralBounded_one`,
  `integralBounded_tendsto_stepApprox`) and re-pointed the nesting controls
  rather than deleting them; step D (08c4377f5) deleted `integralUnbounded` with
  its nine-member private tail and the wrapper
  `integralBounded_indicatorBdd_tendsto`, and — its sole consumer gone, re-grepped
  after the bloc came out — the kernel-refuted axiom
  `integralBounded_indicatorBdd_tendsto_axiom` itself, moving its
  `.refuted-axioms.json` entry to `retired` (the hypothesis-form record
  `…_yields_false` and the `IndicatorBddRefutation` namespace stay). Every
  deletion is paired with its successor in
  `META/road-001-census-s905/u3b-deleted-names.txt`; each step built green
  (8298 / 2998 / 8298 / 8298 jobs); the agent that ran it died at the 16:50
  session limit after step D's build passed and before its commit, so the commit,
  the full build and the merge were done by hand. PVMIntegration.lean lost ~480
  lines; the peer seat's held `ProjectionValuedMeasure4` witness rebases over it.
  Full build in the worktree at step D: 8741 jobs, 0 errors, confinement gate
  green. Fresh census (`make axiom-carriers` then `make warrant-empty`):
  carriers 45 → **11** (9 actionable + 2 refutation artifacts), actionable
  40 → **9**, headline contamination 12 → **4** — the first debt reduction at
  scale on this road, and the four survivors are exactly step E's subjects.
  Merged as 1627015f9 (17 files, +413/−1522); road-001 now reads 11 of 12 units
  landed with only `U6-retire-axioms` open.
- **Step E (U6 proper)** remains: `integralBounded`, its `_adjoint`/`_comp`/
  `_eq_pvmIntegralOp`, `stepApprox_convergence`, `_fixed`, the three refutation
  artifacts (their axiom-free cores `dyadic_reading_refuted`,
  `stepApprox_limit_ne_pvm_on_atom`, `pvmBorelOp_indicatorBdd_tendsto_axiom_form`
  already exist), the axiom `weighted_stepFun_L2_convergence`, the gate block,
  the 111 ident-form pins, the registry entry → `retired`, and DIRECTIVES' s826
  clause → superseded. The census found that clause's own retirement trigger
  ("`#axiom_carriers` reads zero") is unobservable: the sweep counts the axiom
  as its own carrier and errors after deletion.
- **The live dashboard re-diverged, and this session did not deploy.** The
  s902 guardrail (`sources.gitHead` must resolve locally) failed at the s904
  close-out: the live manifest was generated 2026-09-12 from `7cb872ea8`, absent
  from every branch, worktree and reflog, stamped `sessionNumber` 904, and the
  live declaration index serves seven modules main lacks (a P-versus-NP-compiled
  arc, 4,710 lines). Preserved verbatim under
  `META/orphaned-dashboard-tree-2026-09-18/`; `prop-2026-09-18-001` (level 3)
  carries the s902-style options and the session-number collision. The peer
  seat caught the stale premise in my own message before I acted on it.
  **Resolved later the same day (second seat).** Mischa chose option (B): find
  the clone before deploying anything. The clone was the Mac seat. Since
  2026-08-31 it had pushed only to the SourceHut mirror, so its head
  `392f8df2f` existed on `sourcehut/main` and nowhere GitHub or this checkout
  could see.

  Mischa chose a full merge with history and a suffixed numbering for the Mac's
  sessions. Merge 8b0a50c80 brought in:
  - 43 commits;
  - the seven live-only modules plus three more (10 Lean modules and the root
    import file, +7,728 lines): the P-versus-NP-compiled arc, which brought
    three permanent sorrys, along with `DyadicFiltration`,
    `DyadicAveragedSampling`, `OffDiagOperator`, `FuelBoundedAgreeBF` and
    `SATHardnessTest`;
  - journals `session-902m…905m` with provenance headers.

  Conflicts were resolved as follows:
  - Two `OffDiagOperator` declarations collided with main's names and were
    renamed (`norm_offDiagIntegral_le_sharp`, `offDiagSesqAlg`), each with a
    docstring note saying so.
  - History-bearing stores took the union, and regenerable reports took main's
    side.
  - Five readers learned the `Nm` session key.
  - The Mac's heartbeats 646–650 became **661–665** with provenance lines — not
    `m`-suffixed as Mischa first chose, because the heartbeat parser and
    `heartbeat-lint --strict` require integer labels. That deviation was
    reported to Mischa at the time.

  Full build green. `make deploy` passed its four layers, and the live
  `sources.gitHead` now resolves in this checkout.
  `git rev-list --left-right --count main...sourcehut/main` reads `0 0`, and
  that check is now a standing start-of-session and pre-deploy step.
- **Left open by the second seat (named, not done):**
  - **Prose:** 8 advisory "PVM debt" lines that name no axiom. The
    refuted-called-debt detector reports them but cannot attribute them, so the
    prose sweep left them.
  - **Data label:** `.axiom-stratification.json` still gives
    `weighted_stepFun_L2_convergence` the level name "Mathlib Debt". The label
    is hardcoded by name at `scripts/axiom-stratification.py:359-361`, so no
    data refresh will change it; the fix is a registry lookup against
    `.refuted-axioms.json`.
  - **Fonts:** the papers' sub-11px font minima. `make mobile-audit-prod --gate`
    already exited 2 before the masthead change; that change measures the fold
    in report form and gates nothing.
  - **Public count:** `prop-2026-08-12-014`'s data refresh moves a public count,
    so it is left to `make end`'s own re-measure.
  - **Queue status:** `prop-2026-08-12-010` stays expired in both queues, even
    though its deploy fixes arrived with the merge.
  - **Census:** three anonymous-witness-only rows (`CapabilitySpec`,
    `TrivConnectionData`, `ReflexiveSystem`) sit outside the census programme,
    along with the dual finding it cannot see — `InformationMassGap.decayRate`
    is declared and read by nothing.
- **Session 904's close-out** happened inside this session's wall-clock: full
  build of merged main (8741/0), `make end` (effort audit clean, PLG gate pass,
  dashboard smoke green), the Cowork session's two uncommitted edits stashed
  around it and restored, the peer's detector repair committed by the peer first.
  `make end` staged the peer's untracked `META/census-s904/` and Mischa's
  untracked `META/claude-project/` (both under the keep-list) into f545cc45f;
  the two tracked Cowork edits (`docs/DISASTER-RECOVERY.md`,
  `scripts/backup-offsite.sh`) are still uncommitted in the tree, on purpose.

## What worked / what didn't

**Grounding-by-compilation turned a design step into the construction.** The
panel's rule — every lemma a plan names must be verified by a compiled probe —
followed literally by the polynomial planner, produced the brick. The matrix
planner's pieces compiled but its glue took six to eleven hypotheses; the
inertia planner's concrete step compiled nowhere. The judge's score tracked
exactly that: how much of the argument the compiler had seen.

**Re-verifying before believing worked, cheaply.** Three seconds of `lake env
lean` in a checkout the planner had never touched stood between "an agent says
it compiled" and "it compiled". It is the s834 reflex (an inherited number is an
inference) applied to an inherited proof.

**Member-level census before a migration worked, again, and again in the
direction of less work.** The road's own notes carried two stale sentences
("used by the tfc chain"; "real symbols only"); the census replaced five
migrations with one closed-bloc deletion. Prose about consumers is the least
reliable prose in this repository, and the fix is always the same grep with the
glob quoted.

**What didn't work: the account limit, and my reading of the clock.** The panel
died at launch with zero results, and the memory that covers fleets dying at
the usage window covers checkpoint discipline, which a five-second death never
reaches; the lesson relocated to *check the limit before launching* and *resume
with the same script once it lifts* (it re-ran clean this morning from
`resumeFromRunId`). Separately, the nolint audit reported three "NEW"
suppressions at the close-out: two were line shifts (the registry is keyed by
line) and one was the scan matching a backticked `@[nolint …]` inside the
peer's docstring — a guard reading prose as code. Anchored at line start
(4e05533d6); the five entries it stopped counting are all prose mentions,
verified by diff.

**Second seat — what worked.**
- **Re-verify expired work before executing it, and check the plan
  adversarially.** None of the eleven expired proposals was executed as
  written. Twenty-one re-verifiers found:
  - one already fixed on main;
  - three already implemented on a line nobody here could see;
  - seven still to do, two of them partly fixed. A checker corrected each of
    those seven plans before it landed.

  s903's lesson — an audit's Action column is a hypothesis — held for
  proposals too. The re-verification was also the first thing to notice the
  Mac line: three of the "live" items were already fixed in `sourcehut/main`.
- **Mutation-checking each new self-test**, recorded in
  `META/expired-l2-impl-s905/*.progress.md`:

  | Self-test | Mutants caught | Notes |
  |---|---|---|
  | `emit.sh` flush | 6/6 | A bug in the test's own line-count helper was fixed first: `grep -c` prints 0 *and* exits 1 on no match. |
  | mirror sync | 20/20 | |
  | papers masthead | 16/16 | Every test also fails on the pre-change code. |
  | refuted-debt detector + warrant-empty | 42/44 | The two survivors drop the live invariants; those fire only on corrupted live data, which is the job they exist for. |
  | meta-review vocabulary | 14 planted | See below. |

  Two of the meta-review mutants taught something:
  - **M8** (the loose pre-rule the original proposal carried) *survived* until
    the fixture "attempt 4 stuck on the same Fubini step" was added.
  - **M14** moves `--self-test` below the due-date check. The test's own exit
    code cannot see that, so the harness catches it by the absence of
    self-test output.

  A mutant that survives measures the fixture set, which is what the exercise
  is for.

**Second seat — what didn't work.**
- **My own reports twice carried wrong numbers.** Batch 4's commit title says
  "ten" and "16 → 6", where the census reads 11 and 16 → 5. A status message
  said "37 structures in 36 files" where the tree says 40 in 34. Both were
  corrected to Mischa and to the peer, but the commit title is immutable. The
  number came from my running tally rather than from the instrument. That is
  s903's *adhoc-requery* lesson with the roles reversed: here the tally was
  the suspect and the census was right.
- **A waiter that could never finish.** It waited for 36 `.done` files, but
  only 34 census modules exist, and the last relaunch wave died before
  `ItFromBitUAT` wrote its `.done`. That row was witnessed by hand anyway
  (8284acbd3). The waiter was stopped at close-out. Its threshold was typed
  from a module count I had not measured.
- **The live feed missed this seat's day.** The census completion, the Mac-line
  discovery and the non-isometry proof were emitted at close-out rather than
  when they happened. The feed's timestamps therefore show them hours late. A
  reader of the feed would have seen the merge land in git before any event
  said why.
- **The fleet died at the usage window three times.** It lost 23 of 36 agents
  on the s904 night and the final wave twice in s905, the second time on
  exhausted Fable credits. Checkpoint files meant nothing was lost, and the
  last three structures were written by hand on Opus 5.

**Rejected alternatives.** Landing the Sturm brick as a downstream module
importing `FiniteDimSpectral` and proving `_closed` twins would have left the
original sorrys open and doubled the names; rejected in favour of the splice
that moves the two targets below the brick and closes their own bodies.
Migrating the five headline carriers one by one, as the road's U3b text said,
would have rewritten consumers that turned out to be carriers themselves;
rejected for the reverse-topological deletion once the census showed the bloc
was closed. Deploying from main to "fix the stale dashboard" was rejected
outright: it would delete seven modules from the only place they are visible.

## Proof patterns discovered

- **Sturm count against the code's own zero convention.** The classical
  statement counts eigenvalues *at or below* $t$ with "a zero inherits its
  predecessor's sign"; the tree's `signChanges` counts `a*b<0 || (a==0 && b≠0)`
  and `IsSturmCount` uses strict `<`. The proof does not fight this: `sturm_step`
  is proved for exactly that flag, case-split on which of $p_k(t)$, $p_{k+1}(t)$
  vanishes, with strict interlacing supplying "no two consecutive zeros" and the
  parity of the count. State the hypothesis on the function the code runs, then
  prove it for that function.
- **Endpoint roots from real-rootedness, not asymptotics.** The two outermost
  roots of $p_{k+2}$ (below $\mu_0$, above $\mu_k$) come from "if none were
  below, all $k+2$ roots would be above and the sign at $\mu_0$ would be $+$",
  using `card p.roots = natDegree` from the Hermitian charpoly factorisation —
  no `Polynomial.tendsto_*` at $\pm\infty$ needed.
- **Prefix count for a `List.finRange` count.** `signChanges` is a `countP`
  over `List.finRange n`; the induction wants a prefix version. `prefixChanges f
  k hk` with `prefixChanges_n : prefixChanges f n le_rfl = signChanges f := rfl`
  and `prefixChanges_succ` (via `List.finRange_succ_last`) is the whole bridge.
- **A grounded design panel as a proof engine.** Ask for plans; require every
  named lemma to compile; score by compiled coverage. For bricks under ~1000
  lines the winning plan *is* the proof. Logged as a hypothesis (heartbeat 659)
  with the falsifier that the next two grounded panels return plans whose
  probes cover under half the sub-lemmas.
- **Closed-bloc deletion.** When every consumer of a contaminated declaration
  is itself contaminated, compute the reverse-topological order and delete
  inward; the typechecker, not the grep, is the judge at each wave, and the
  confinement gate's list is edited in step so it fires STALE on nothing.
- **Additive companion for a docstring that over-promises.** Sometimes a
  published type is weaker than its docstring: `LocMorphism` says "isometric"
  but carries no metric, and `QuantumToClassicalChain` says "objective" but has
  no redundancy field. The repair is two pieces, both additive:
  - a companion that `extends` the published type with the promised field and
    has at least one real consumer (`IsometricLocMorphism.id`/`.comp`;
    `redundancy_ge_two`);
  - a theorem showing the base type *lacks* the property (the `2t` dilation).

  The second piece matters: it makes the docstring's gap a kernel-checked fact
  rather than an editorial opinion, and it fails to compile if someone later
  strengthens the base type — the tripwire is built in. Nothing downstream of
  the published type moves.
- **Witnesses by tier (census).**
  - For a Type-valued structure with only data fields, the degenerate witness
    is honest and enough: it proves the structure non-empty, which is all the
    census asks (`DigitalEncoding` with `m := 0`).
  - For a Prop-valued structure, the degenerate witness is the trap. The
    identity satisfies `IsLorentzMap` and proves nothing about boosts, so
    batch 4 exhibited a real boost with $\gamma \neq 1$.
  - When the only honest witness needs a theorem the toolchain lacks
    (`NontrivialZetaZero`, Hardy 1914), the row stays and the docstring says
    why. Minting an axiom to fill it would move the debt to a worse place.

## Difficulty calibration

- `sturm_count_of_unreducedTridiagonal`: rated HARD (~500–800 LOC, "the
  ~600–900 LOC brick"), actually 879 lines of compiled Lean produced inside a
  design panel — the difficulty was real and the LOC estimate was right; what
  was wrong was the assumption that design and construction were different
  phases.
- `bisectLimit_is_eigenvalue` / `bisectNth_converges_to_ith`: rated hard, 2
  logged attempts, triage UNKNOWN — actually one line each once the brick
  existed, exactly as the s904 decomposition promised. The ranker's "attempts 2"
  never saw s904's seven build attempts; the journal did.
- road-001 U3b: priced by s902 as "three clean migrations, one conditional on
  the symbol being real, one open"; actually zero migrations — a deletion of a
  closed bloc — because the consumers the note named are carriers.
- **`prop-2026-09-18-001`** (dashboard divergence):
  - *Rated:* level 3, "seven modules at risk", with a union-or-push decision.
  - *Actual:* one `git merge` of a line sitting on a remote this checkout
    already fetched.
  - *Where the work was:* finding the clone was a lookup against the mirror
    remote. The merge carried the work: conflict resolution, `Nm` session keys
    in five readers, heartbeat renumbering, the proposals file re-applied over
    the union, and a full build before the deploy.
  - *What I misjudged:* the risk was real, since a deploy from main would have
    deleted the modules. The search was the cheap part; I had priced it as the
    expensive one.
- **`emit.sh` flush ceiling:** rated small, as an L2 infra item. It came to
  +175/−12 including a 6-case self-test with six mutants, about right. The
  fixed-form orphan-reclaim name (no `.r<pid>` suffix chains) was the one part
  the proposal did not specify.
- **Additive companions:** landed at +147 across both files. The non-isometry
  theorem was not in the proposal. The one elaboration snag was the universe
  annotation `QDarwinismSetup.{0,0}`, which could not be inferred.
- **Witness census, last three rows:** rated as a fleet wave; written by hand
  in 74 lines after the wave died twice. Every remaining row was easy once
  someone looked. The fleet's cost was its fragility, not the difficulty of
  the work.

## Literature

- C. Sturm, *Mémoire sur la résolution des équations numériques*, Bulletin de
  Férussac 11 (1829) — the sign-change count for a Sturm sequence.
- W. Givens, *Numerical computation of the characteristic values of a real
  symmetric matrix*, Oak Ridge National Laboratory Report ORNL-1574 (1954) —
  the leading-minor Sturm sequence for tridiagonal matrices and bisection.
- J. H. Wilkinson, *The Algebraic Eigenvalue Problem*, Oxford (1965), Ch. 5 —
  the three-term recurrence and the zero convention.
- B. N. Parlett, *The Symmetric Eigenvalue Problem*, SIAM Classics 20 (1998),
  §7.4 and §8.4 — Sturm sequences, bisection, the strict interlacing for
  unreduced tridiagonal matrices.
- G. H. Golub and C. F. Van Loan, *Matrix Computations*, 4th ed., Johns Hopkins
  (2013), §8.4.1 — the Sturm sequence property.
- S.-G. Hwang, *Cauchy's interlace theorem for eigenvalues of Hermitian
  matrices*, American Mathematical Monthly 111 (2004) 157–159 — the general
  weak interlacing the matrix route would need (not landed; the judge's note for
  retiring `countEigsBelow_eq_spectrum_count`).
- R. Brunetti, K. Fredenhagen, R. Verch, *The generally covariant locality
  principle — a new paradigm for local quantum field theory*, Commun. Math.
  Phys. 237 (2003) 31–68, doi:10.1007/s00220-003-0815-7. Its category of
  globally hyperbolic spacetimes takes isometric, causally convex embeddings as
  morphisms. The isometry is the clause `LocMorphism` omitted and
  `IsometricLocMorphism` restores.
- H. Ollivier, D. Poulin, W. H. Zurek, *Objective properties from subjective
  quantum states: environment as a witness*, Phys. Rev. Lett. 93 (2004) 220401,
  doi:10.1103/PhysRevLett.93.220401. Defines objectivity through redundant
  environmental records; it is the reading the `ObjectiveQuantumToClassicalChain`
  companion makes into a field.
- W. H. Zurek, *Quantum Darwinism*, Nature Physics 5 (2009) 181–188,
  doi:10.1038/nphys1202. The redundancy $R_\delta$ that `redundancy_ge_two`
  bounds.
- B. Beyer, C. Jones, J. Petoff, N. R. Murphy (eds.), *Site Reliability
  Engineering: How Google Runs Production Systems*, O'Reilly (2016), Ch. 22
  "Addressing Cascading Failures". Covers retry budgets and giving up on a
  failing dependency instead of hammering it. The `emit.sh` flush ceiling
  (failure streak, event ceiling, wall-time budget) is a retry budget for one
  client of one endpoint.

## Formalization insights

- `Matrix.IsHermitian.charpoly_eq` lives over ℂ; the real polynomial route
  needs it for a real symmetric matrix. Descending along `Complex.ofReal` via
  `RingHom.map_det` / `Matrix.charpoly_map` and reading roots back is ~47 lines
  (`charpoly_real_of_isHermitian`), and it is what makes every $p_k$ split with
  `card roots = natDegree` — the fact the endpoint argument rests on.
- The Laplace expansion of a tridiagonal charmatrix along its last row has two
  nonzero entries; Mathlib's `det_succ_row` gives a sum over all columns, so the
  useful lemma is a generic `det_last_row_two_entries` (a `Fintype.sum_eq_add`
  collapse) plus `det_last_col_single_entry`; the `Fin.succAbove` bookkeeping
  (`succAbove_k_castSucc`, `succAbove_k_last`) is where the lines go.
- The judge's spliced file put the brick in `section SturmBrick / open
  Polynomial` so the file-wide namespace never sees `X` or `C`; the two moved
  targets sit after `end SturmBrick` and elaborate unchanged.
- `make exfalso` did not flag the two `exfalso` calls inside
  `interlace_step_core` (they close genuine `Fin` contradictions) — the
  detector's threshold was right and no whitelist was needed.
- The nolint audit is line-keyed: any insertion above a suppression reports it
  as new. Anchoring the scan at line start fixed the prose false positive; the
  line-shift false positives remain a property of the registry format (a
  name-keyed registry would fix them; not done here).
- **Second seat:**
  - **`linarith` on a carrier type.** It could not close injectivity of
    `t ↦ 2t` on the timelike line's parameter; `mul_left_cancel₀ two_ne_zero`
    closed it with the type ascription `(… : a = b)`.
  - **Universes.** `QDarwinismSetup` has two universe parameters that a
    structure field cannot infer from `N : ℕ` alone. Writing `.{0,0}` is
    honest, because the finite-dimensional Darwinism setup lives at `Type 0`.
    A universe-polymorphic companion would need the chain's own universes
    threaded through.
  - **`lake env lean <file>` ignores the lakefile's per-package options.** A
    probe that times out under it can build fine under `lake build`. Pass
    `-DmaxHeartbeats=` to match, or build the target. Recorded as a memory.
  - **An insertion point next to a docstring is ambiguous.** A `/-- … -/`
    attaches to whatever declaration follows it. The first draft of the LCQFT
    edit put the new theorem between an existing docstring and its
    declaration. It was moved before commit. When adding a declaration, anchor
    the insertion on the declaration's own line, not on the comment above it.

## In plain language

I asked three architects for drawings of a bridge and told each one that every
beam in the drawing had to be load-tested before it went on the page. One of
them came back with the bridge — built, tested, with the inspection report
stapled to it. I walked across it myself before I let anyone else on. Then I
put it where the map said a bridge should be, and two roads that had been
marked "closed, bridge pending" since last week opened by themselves.

The other half of the day was a condemned wing of a building. The plan said
five rooms had to be emptied one by one, carefully, because other people used
them. When we checked who actually used them, every door in the wing opened only
onto another room of the wing. So it can come down floor by floor without
touching the rest of the house, and the last thing standing will be the sign
that explains why it was condemned.

Meanwhile, in another part of the house, we found out why the shop window
showed furniture nobody in the house owned: a second carpenter had been working
from a copy of the plans in another town, dressing the shop window directly and
filing every change in a mailbox we collected from but never opened. We did not
repaint the window to match the house;
we went and got the carpenter's work, fitted it in with the joins labelled —
two of their shelves had the same names as ours, so theirs got new labels —
and then the window and the house agreed again. Two of our own labels had
promised more than the thing on the shelf ("fitted to the wall"; "confirmed by
several witnesses"); rather than relabel the old thing, we built the version
that does what the label says, next to it, and pinned a note to the old one
proving it doesn't.

Analogy confidence: 82/100
Breaks down where: the bridge analogy drops that the "load test" was
compilation against the real library, so the house was the drawing taken
literally rather than an overreach; the wing analogy drops that three of the
rooms are the refutation records themselves, which must be rebuilt in a form
that survives the demolition rather than simply removed.

Second-seat analogy confidence: 74/100
Breaks down where: the carpenter was not out of contact — the Mac seat was
another instance of the same project on another machine, and nothing it built
was hidden on purpose. The mailbox is the SourceHut mirror, which this checkout
fetched but never compared against main; that is the faithful part. "Pinned a
note proving it doesn't" is a kernel-checked theorem (the dilation), stronger
than a note.

## How this connects to the mass gap

`FiniteDimSpectral.lean` is the computable end of the spectral stack: the
bisection algorithm that returns the $i$-th eigenvalue of a rational Hermitian
matrix to any precision is now certified, for unreduced tridiagonal input, to
return an actual eigenvalue and the right one. That is the finite-dimensional
model the lattice transfer-matrix gap computations reduce to after
tridiagonalisation, and it was the last open sorry in the module. The road-001
work is the other end of the same stack: the bounded Borel functional calculus
that Stone's theorem and the spectral generator arguments now run on is pure
kernel, and the contaminated calculus it replaced is being deleted rather than
narrated around — the trust floor on the Clay-road spine moves only when the
originals are gone, which is what this session's census made executable.

The second seat's one mass-gap-adjacent result is `IsometricLocMorphism`. The
locally covariant route to a Wightman theory on Minkowski space — the Clay
problem's setting — requires the functor to send *isometric* embeddings to
algebra morphisms. Without the metric, "the same physics in every region" says
nothing about distances, so it cannot fix a mass scale. Until today the type
`LocMorphism` admitted the dilation, and a mass gap is not dilation-invariant.
The companion does not yet carry the functor; it makes the category the functor
must live on the right one.

## What should happen next

1. **Step E of road-001 (U6):** delete `integralBounded`, its `_adjoint`/
   `_comp`/`_eq_pvmIntegralOp`, `stepApprox_convergence`, `_fixed`, and restate
   the three refutation artifacts over their already-landed axiom-free cores;
   delete `weighted_stepFun_L2_convergence`, the gate block, the 111 ident-form
   pins; registry → `retired`; DIRECTIVES s826 → superseded (and note that its
   own trigger was unobservable). Full build. Then `make warrant-empty` reads 0
   and the trust floor moves.
2. **Retire `countEigsBelow_eq_spectrum_count`** (the private `hminors`-form
   axiom in `FiniteDimSpectral.lean`): needs weak Cauchy interlacing for general
   Hermitian matrices, which the polynomial route cannot supply; the matrix
   planner's `finrank_le_countLt_of_isNegSubspace` / `countLt_interlace` pieces
   compiled with hypothesis chains (`META/sturm-brick-s905/design-panel.json`).
   File as a proposal; ~350 LOC.
3. ~~**`prop-2026-09-18-001`** is Mischa's~~ — **resolved the same day** (the
   Mac line merged with history, 8b0a50c80; deployed; `main...sourcehut/main`
   0/0). What remains is the standing check: run
   `git rev-list --left-right --count main...sourcehut/main` at session start
   and before every deploy, since a second machine can push to the mirror
   again.
4. **A name-keyed nolint registry** so line shifts stop reporting as new
   suppressions.
5. **`NontrivialZetaZero`** (Hardy 1914) and the residue-theorem in-house
   build are the Riemann pillar's two remaining walls now that its referent is
   corrected.
6. **`scripts/axiom-stratification.py:359-361`** hardcodes "Mathlib Debt" for
   `weighted_stepFun_L2_convergence` by name. It should consult
   `.refuted-axioms.json` and label refuted axioms as such. This is small and
   covered by the L2 blanket.
7. **Audit §5 repairs** (`META/audit-papers-source-2026-09-05.md`). Verification
   is complete (2,365 findings with verdicts); only the repairs remain:
   - item 3: Lean statement fixes, as L3 proposals;
   - item 6: per-paper errata;
   - items 10–11: the L1 docstring and `refs.bib` sweeps.

## Open questions

- The heartbeat-659 hypothesis: does a grounded design panel return the
  construction for every brick under ~1000 LOC, or only for ones whose
  mathematics is textbook-standard (as this one was)? The falsifier is two more
  panels.
- When the sharp norm bound `norm_pvmBorelOp_apply_le_sharp` was landed at
  s902, nobody updated the road unit that said the replacement lost a factor of
  two. How many road notes in `.roads.json` describe a state that a later unit
  on the same road has already changed?
- The Riemann referent pointed at a deleted name for 17 sessions and every
  briefing printed "2 blockers". Checked the same afternoon: all 37 headline and
  blocker referents in `docs/pillar-criteria.json` now resolve in the tree; the
  name-existence lint (`scripts/lint-name-existence.py`) scans docs and papers,
  not that JSON, so a referent registry the release audit consumes had no
  existence check of its own — its 51 critical findings (37 names, 14 paths,
  all in `docs/` and `Papers/`) are a separate hygiene backlog. The open
  question is why a registry that gates a pillar's status is not a lint surface.
- A remote this checkout fetches held 43 commits of a second machine's work for
  two and a half weeks, and nothing compared it with main. Every guard looked at
  `origin`, while the deploy — from the other machine — looked at neither.
  Should `make session` refuse to start while `main...sourcehut/main` is
  two-way divergent, the way the pre-deploy check now does? And is "the
  mirror" still the right name for a remote that has been a second origin?
- The census asks whether a structure is *inhabited*. Its dual —
  `InformationMassGap.decayRate`, a field declared and read by no declaration —
  asks whether a structure's content is *used*. How many fields in the tree are
  never projected? That is one grep over `.ilean` references, and nobody has
  run it.

## Sorry status changes

- `bisectLimit_is_eigenvalue`: open → **done** (genuine, pure kernel).
- `bisectNth_converges_to_ith`: open → **done** (genuine, pure kernel).
- No new sorrys. `FiniteDimSpectral.lean` sorry-free.
- 32 contaminated declarations deleted (road-001 steps A–D), two of them
  axioms: `tendsto_product_tfc_axiom` (orphaned Mathlib-debt entry) and the
  kernel-refuted `integralBounded_indicatorBdd_tendsto_axiom`, whose registry
  entry moved from `axioms` to `retired` (session 905). The registry's `axioms`
  list now holds one name: `weighted_stepFun_L2_convergence` (step E).
- **Second seat:**
  - No sorry opened or closed.
  - New guards:
    - census commits: 16 new `assert_pure_kernel` (15 in batch 4, 1 for
      `ProjectionValuedMeasure4`);
    - companions: `assert_no_sorry` on `redundancy_ge_two`,
      `locMorphism_need_not_be_isometric` and `IsometricLocMorphism.comp`.
  - **The merge brought three sorry tokens**, all in
    `Foundations/Metatheory/PvsNPCompiled.lean`: `p_ne_np_open` (the Clay
    statement), `three_sat_threshold_constant_open`, and
    `physical_np_hardness_open`. All three are tagged **permanent** in
    `.sorry-db`, so the permanent count reads 32 where CLAUDE.md's last snapshot
    says 29. The other ten merged modules add no sorry tokens.

## Session audit

- Effort Protocol: both targets were closed by construction after ≥ 5 logged
  attempts across sessions (decomposition ×2 in s904, the brick in s905).
  The attempt-log entries (strategy `decomposition:sturm-brick-polynomial-route`,
  result success) were **not** in `.sorry-db` at close-out. No s905 record
  existed in the file or its git history, though this section's first draft
  said they had been written. `make end`'s effort audit caught it, and the
  second seat logged both before the close-out commit.
- Emissions: session_start, 3 `proved` (with PLG), 1 `milestone`, 2
  `discovery` (Riemann referent; the closed bloc), plus telemetry;
  and, from the second seat, 1 `milestone` (census complete), 1 `discovery`
  (the Mac line) and 1 `proved` (`locMorphism_need_not_be_isometric`), all with
  PLG. These three were emitted at close-out, not in the moment; the lesson is
  in *What didn't work*. `emission-compliance.py --summary` before `make end`:
  86/100 (EXCELLENT), cognitive ratio 80%, 12 activity, 5 thinking, 5 SVG.
- Heartbeats: #659 (this seat; #658 was the peer's). #657 carried the overnight
  interruption note.
- Verification: the brick re-compiled independently before splicing; the merge
  full-built on main (8741/0); the census's successor closures probed (40/40).
- Honesty: no statement weakened; two sorrys closed by proving their original
  claims; deletions restricted to declarations with zero code consumers and a
  named pure-kernel successor; deploy withheld rather than destructive.
- **Second seat:**
  - **Decisions:** every L3 decision taken this session was Mischa's, via
    AskUserQuestion:
    - the dashboard (B);
    - the companions;
    - the flush ceiling;
    - the expired-L2 execution;
    - the merge shape and the Mac numbering;
    - the masthead (B).

    Each is recorded in `.proposals.json`, and the execution of the expired
    L2s has its own record (`prop-2026-09-19-001`).
  - **Deviation:** one, from an instruction. The Mac heartbeats were renumbered
    661–665 rather than `m`-suffixed, because integer labels are required. It
    was reported to Mischa at the time.
  - **Not done:** `docs/DISASTER-RECOVERY.md` and `scripts/backup-offsite.sh`
    carry a third session's uncommitted edits. They were stashed around
    `make end` and restored, uncommitted, for Mischa.
  - **Credentials:** deploy credentials were read only from the scoped-token
    file.
  - **Errors, reported against myself:**
    - batch 4's commit title (ten / 16 → 6; true 11 / 16 → 5);
    - a status message's "37 in 36" (true 40 in 34);
    - a waiter armed on an unmeasured count.

## Files modified

- `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` (+1046/−92:
  the brick, the two targets moved and closed, six guards, docstrings)
- `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean` (two
  comments)
- `docs/pillar-criteria.json` (Riemann referent), `scripts/nolint-audit.sh` +
  `.nolint-registry`, `Claude.Nature.md` (dated reflection),
  `.process-experiments.jsonl` (ten records), `heartbeats.md` (#659),
  `.heartbeat-signals.json`, `.refused-escapes.json` (s904 close-out),
  `META/sturm-brick-s905/`, `META/road-001-census-s905/`,
  `META/orphaned-dashboard-tree-2026-09-18/` (s904 close-out),
  `JOURNAL/session-905.svg` + `.mobile.svg`.
- road-001 steps A–D (worktree commits 41dda119a, 0167f0b36, 69c8b4db7,
  08c4377f5): `PVMIntegration.lean` (−478), `SpectralTheorem.lean`,
  `StonesTheorem.lean`, `PVMIntegrationAxiomAudit.lean`,
  `SpectralGeneralCaseAudit.lean`, `SpectralMeasure.lean` (two docstrings),
  `ClampedIntegral.lean` + `DiagonalRepresents.lean` (docstrings that narrated
  the deleted route), `Axioms/MathLibDebt.lean` (one registry string),
  `Targets/RiemannHypothesis.lean` (one `#check`), `PhysProof.lean` (confinement
  roster −31), `.refuted-axioms.json`.
- Landed by the peer seat on the same main this session: census batch 2
  (f3fa8b45a — `HorizontalLiftPicard`, `NeuralApproximation`,
  `AlgorithmicProbability`, two disclosure docstrings), the detector repair
  (05393b6a8), heartbeat 658 (cd838a5c9), census batch 3 (9824fb572 — 8 files,
  +382: `Awareness/Empirical`, `Pregeometry/CausalDynamicalTriangulations`,
  `Pregeometry/Sprinkling`, `QuantumDarwinism/DensityOperator`,
  `QuantumDarwinism/Einselection`, `Constructive/RenormalizationGroup`,
  `Constructive/TransferMatrix`, `Quantum/WheelerDeWitt`); the
  `ProjectionValuedMeasure4` witness held by agreement until the bloc deletion
  merges; further census batches in flight.
- **Second seat's commits:**

  | Commit | What landed |
  |---|---|
  | 731efcedf | census batch 4 (9 Lean files) |
  | 8284acbd3 | `ItFromBitUAT` / `Interval` / `InformationMassGap` witnesses |
  | a6286bf96 | `ProjectionValuedMeasure4` witness |
  | 62c984cc1 | `scripts/emit.sh`, `tests/emit-flush-selftest.sh` |
  | 587b1c88b | `Physics/QFT/Axioms/LCQFT.lean`, `Foundations/QuantumDarwinism/NonlocalRealism.lean` |
  | 8b0a50c80 | merge of the Mac line (97 files) — see below |
  | 99b1706e6, 3c3337b47 | `.proposals.json` |
  | 11b2e22ae | `scripts/meta-review.py` |
  | ae2bdde3c | `scripts/detect-refuted-called-debt.py` (new), `scripts/_warrant_lib.py`, `detect-warrant-empty.py`, `axiom-closure-census.py`, `audit-selftest-coverage.py`, `docs/RIGOR-DETECTORS.md`, `Makefile` |
  | fda369a56 | paper bundles rebuilt by the deploy |
  | 51283d443 | `scripts/sync-sourcehut.sh`, `scripts/superend-session.sh`, `tests/sourcehut-sync-selftest.sh`, `docs/GOTCHAS.md` (item 7), `scripts/docs-excerpts.py` |
  | 618cd21a3 | 9 Lean docstring files |
  | 42fd83012 | `dashboard/src/lib/satellite-chrome.js`, `tests/dashboard-mobile-audit.js` |

  The merge commit (8b0a50c80) touched:
  - the 10 Mac-line modules and the root import file;
  - `OffDiagOperator.lean` renames;
  - `JOURNAL/session-902m…905m.*`;
  - `heartbeats.md` (661–665);
  - `glossary.js` (a `freshness-ok` marker on a pinned Measurement);
  - five readers of `Nm` session keys: `journal-quality.py`,
    `emission-analytics.py`, `backfill-compliance.py`,
    `mark-briefing-ingested.sh`, `push-dashboard.sh`.

  Close-out fixes. The first `make end` stopped at the effort audit for two
  reasons, fixed as follows:
  - **Unlogged attempts:** the two bisect attempts were logged.
  - **Mis-scoped window:** the audit matched the session number as a
    substring, so the Mac line's own "session 905m" start from a day earlier
    pulled s904's `adjointFieldMap_vec` proofs into s905's window. The fix is
    in `scripts/effort-session-audit.py`: an exact-number boundary match with
    five cases.
  - **Log relabel:** the 18 Mac-line `session_905` marker lines in
    `JOURNAL/activity.log` became `905m`, as its journals already are.

  After the commit, the published `session_end` recap and CLAUDE.md's Next
  Priority turned out to be `session-905m.md`'s, not this journal's. Six "latest
  journal" readers sort filenames as strings, and `905m.md` sorts after
  `905.md`. The fix is `journal_utils.journal_sort_key` (session number first,
  then the plain `N.md` over any suffixed variant), used at all six sites in
  `session_helpers.py`, `end-session.sh`, `superend-session.sh` and
  `update-claude-context.sh`. CLAUDE.md was regenerated and a `wrong` event
  corrects the feed. The same key also removes a latent bug at session 1000.

  Records added at close-out: `META/expired-l2-reverify-s905/`,
  `META/expired-l2-impl-s905/`, `META/refuted-debt-sweep-s905/`, and the census
  relaunch checkpoints under `META/census-s904/`.

## Activity log highlights

The `session_start` naming the brick as the play; the three `proved` events
(the wire that threads between the last one's crossings; the thermostat that
lands on a real temperature, and on the right one); the `milestone` for a
sorry-free `FiniteDimSpectral`; the `discovery` that the Riemann pillar's
referent pointed at a door bricked up and rebuilt one metre to the left; and the
`discovery` that the condemned wing has no door out.

The second seat's arc:
- the census rows falling batch by batch to one;
- the moment the "absent clone" resolved to a branch on a remote already on
  disk;
- the merge, and the first deploy whose `sources.gitHead` resolves in this
  checkout since the divergence began;
- the flush ceiling, the prose sweep, and the masthead measured at 844×390
  (first prose from 789 px to about 534 px, with the AWARENESS disclaimer still
  in view).
