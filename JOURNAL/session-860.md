# Session 860 — 2026-08-20 (a cache with no hit counter, and the fourteen minutes it was not saving)

## Goal

The iteration opened by waiting: `session-loop.sh resume` sat at 99.8 % CPU for
fourteen minutes inside `end-session.sh --warm`, and the child process was
`compute-universe-metrics.py`. That wait set the session's shape — every target
below is the same question asked of a different mechanism, *is this thing doing
what it was built to do?* The one piece of planned work was the s858 next-step
still marked "work, not decision": tag `yang_mills_continuum_limit_unconditional`
alongside its two rung-1 siblings. It got more than a tag.

**Outcome:** 5 commits. `make end`'s slowest step 14 min → 1.7 s with published
numbers identical to twelve decimals; `continuumMassGap_iff_pos` proved (pure
kernel) and the tag applied with a committed warrant behind it; two fixture and
tooling repairs; two proposals filed; heartbeat 587's own hypothesis run and
refuted the same hour. Full build clean, 10761 declarations, six linters green.

## What we proved

- `continuumMassGap_iff_pos : ContinuumMassGap Delta ↔ 0 < Delta`. The predicate
  conjoins `0 < Delta` with an existential over an **arbitrary**
  `gapAtSpacing : ℝ → ℝ`; the constant function at `Delta` discharges that
  existential, so the whole predicate collapses to its own first conjunct.
  That is the s248 docstring's own sentence — *"inhabitation reduces to
  `∃ positive real converging to itself`"* — turned from prose into something
  the kernel checks. Pure kernel, guarded.
- `continuumMassGap_of_pos` — every positive real satisfies it, so the
  existential `yang_mills_continuum_limit_unconditional` proves separates
  nothing: `1`, `π`, `10 ^ 100` all qualify.
- **The tag now has a warrant.** `yang_mills_continuum_limit_unconditional` is
  tagged `statement-bug` alongside `uv_stability` and
  `latticeGapSurvivesContinuumLimit_unconditional` (both s856) — the three are
  one rung-1 class. The difference is that this one is *closed* and classified
  `genuine`, so it has been inside the headline 577 for six hundred and ten
  sessions. `_sorry_classify.is_statement_finding` asks for corroborating
  evidence rather than a self-authored reason string; the evidence is now a
  committed proof.

## What we advanced but didn't complete

- **`compute-universe-metrics.py`: 14 minutes → 1.7 seconds.** s750 measured the
  pure-Python Jacobi eigensolver at ~10 min of every cycle and added a
  content-keyed cache on the premise that *"the dependency graph changes rarely,
  so nearly every cycle is a hit."* The cache file holds 32 entries at **sixteen
  distinct matrix dimensions** — 370, 372, 373, 374, 376, 378, 379, 380, 382,
  384, 385, 386, 388, 390, 391, 396, 397 — exactly two per session, node count
  marching upward one at a time. Any session that adds a dashboard node changes
  the matrix size, hence the key: sixteen consecutive sessions, zero hits, a
  write-only cache paying eviction bookkeeping and saving nothing. Fixed with an
  optional-numpy fast path and the Jacobi routine as fallback, `--no-numpy` to
  keep the fallback runnable, and hit/miss printed on every run. 1.7 s on a
  **forced** miss — the exact case that cost the fourteen.
- **`detect-unfalsifiable-prediction`'s `Iic`/`Iio` arm had no fixture.**
  `parse_bound` handles nine interval kinds in four arms; every half-line case in
  the fixture was a *lower* bound, so the upper arm — a lo/hi mirror of the
  tested one, exactly the shape a transposition hides in — never executed, while
  `Set.Iic` runs 8 times and `Set.Iio` 4 times in `Validation/`. Added the
  two-sided mirror and put both names in `SELF_TEST_POSITIVE`/`NEGATIVE`, since
  an entry nothing asserts on is a line of coverage rather than a test. **The arm
  was correct** — this locks in behaviour that was already right.
- **`update-sorry.py --tags` replaces rather than appends**, so tagging the Clay
  capstone dropped `millennium-prize`, `capstone` and `honest-unconditional`
  from the node. Caught only because the result was printed back out of habit.
  Added `--add-tag` and made `--tags` name what it discards.
- **`prop-2026-08-20-004`** — `QuantumToClassicalChain` documents four stages
  and carries fields for two (Objectivity has none). Filed rather than fixed:
  it is the QD seat's live arc and the repair changes a public type. Both halves
  of the separation are already landed by that seat
  (`casBroadcast_redundancy = N`, `synergy_redundancy = 1`).
- **`prop-2026-08-20-003` (`LocMorphism`) remains the blocking decision** and
  the s860 briefing agrees: until it lands, neither branch is worth building.
- **The ranked #1 declined for the ninth consecutive session**, clock unreset,
  logged as a `verification:` bail. The briefing's own narrative instructed it.

## What worked / what didn't

**Worked: measuring the instrument before believing it.** The first screen for
"which self-tests skip a branch" was raw line coverage, which reads 60–87 % and
answers a different question, because a fixture-based self-test legitimately
never runs `main`, the report writer, or the whole-tree walk. Splitting misses
into plumbing / traversal / analysis is what made the numbers mean anything —
and the split had to be added twice before the screen stopped flagging its own
scaffolding.

**Worked: the negative control on a warning.** `--add-tag` being idempotent
proves nothing about whether `--tags` warns. Backed up `.sorry-db`, ran a
replacement that *should* drop three tags, watched the line print, restored.
A warning nobody has seen fire is not a warning.

**Didn't work: heartbeat 587's own hypothesis.** It predicted that at least one
more lifecycle cache is never hitting. Enumerated all four:
`.build-clean-stamp` hits and correctly missed when Lean changed;
`.session-scan-stamp` correctly declined to skip; the eigensolver was the bug.
The fourth is the interesting one — the LLM narrative cache reads `fresh` on
both the s859 and s860 briefings, i.e. never hits across sessions, at $2.20 a
call and $318 lifetime — and that is **correct**: its key includes the journals,
so a per-session refresh is exactly what its docstring promises. Refuted.

**Didn't work: my first draft of the Yang-Mills section.** It carried a
`continuumMassGap_gauge_independent` theorem whose docstring named `Unit` and
`Bool` while its type mentioned neither — the exact defect
`detect-unrealized-clause` was built for, one hour after building it. Deleted
rather than repaired: the phantom gauge parameter is readable from the
signature, and the theorem that would state it is `Iff.rfl` at two groups, a
tautology wearing a physics name.

## Proof patterns discovered

- **"NEVER HITS" IS ONLY A DEFECT RELATIVE TO A STATED EXPECTATION, AND NO COUNTER CAN TELL THE TWO APART.** Two caches in this tree never hit across sessions. The eigensolver's docstring says "nearly every cycle is a hit," so zero hits is a fourteen-minute bug; the narrative synthesiser's says a fresh call fires whenever journals change, so zero hits is correct behaviour costing $2.20 by design. Identical instrument readings, opposite verdicts. The hit rate has to be read against the designer's claim, which is the one thing the hit rate cannot hold — so instrument a cache *and* keep its premise in the docstring where the reading can be checked against it.
- **A CACHE KEYED ON A QUANTITY THAT GROWS IS INVALIDATED BY EXACTLY THE GROWTH IT WAS MEANT TO SURVIVE.** The eigenvalue cache keys on the matrix content, and the matrix is the dependency graph, and the graph gains a node whenever the project gains a dashboard node — which is what a working project does. The tell was free and mechanical: a histogram of cached matrix *dimensions*. Sixteen distinct values in a 32-entry window is a cache that has never seen the same input twice. Run that histogram on any content-keyed cache before trusting its premise.
- **CHOOSE THE WITNESS THE CONSTRAINT CAN SEE** *(carried from s859, applied again)*. The rung-1 collapse `ContinuumMassGap Delta ↔ 0 < Delta` is provable precisely because the predicate quantifies over an arbitrary `gapAtSpacing`: an existential over an unconstrained function is discharged by a constant, and the surrounding conjuncts are all the content there is. When a predicate's ∃ ranges over an *arbitrary* function of the physics, the honest first move is to try collapsing it, not to try proving it.
- **AN ENTRY NOTHING ASSERTS ON IS A LINE OF COVERAGE, NOT A TEST.** Adding an `Iic` case to a fixture makes the arm *execute*; adding its name to `SELF_TEST_POSITIVE`/`NEGATIVE` makes the arm *checked*. The first shows up in a coverage screen and buys nothing — which is precisely how a coverage screen can be gamed by a fixture that grows without asserting.

## Difficulty calibration

- `continuumMassGap_iff_pos`: rated medium (a Millennium-road capstone's predicate), actually trivial — six lines, and the whole difficulty was in *reading* the definition rather than proving anything.
- `compute-universe-metrics` numpy path: rated easy, actually easy — but the *verification* (agreement against the cached Jacobi output on the live 397×397 Laplacian, plus an independent random matrix) was the larger half and the right place to spend it.
- `detect-unfalsifiable-prediction` fixture: rated trivial, actually trivial — two declarations; the work was predicting the verdicts before writing them and checking out-of-tree first.
- The lifecycle-cache audit: rated easy, actually medium — three successive screens before the measurement answered the question asked.

## Literature

- **Jaffe & Witten, *Quantum Yang-Mills Theory*, Clay Millennium Problem Statement (2000)**, [claymath.org](https://www.claymath.org/millennium/yang-mills-the-maths-gap/). The source of the claim `ContinuumMassGap` is *named* after. The Clay statement requires a mass gap for the theory constructed from the Wilson action — a *defined* `gapAtSpacing` — which is exactly the quantifier this session proved the predicate does not carry.
- **Balaban, "Renormalization group approach to lattice gauge field theories", Commun. Math. Phys. 109 (1987) 249–301**, [doi:10.1007/BF01215223](https://doi.org/10.1007/BF01215223). The UV-stability programme that a rung-3 restatement would need. Charter Layer 14, ~25 k LOC — the reason the statement is tagged rather than restated.
- **Glimm & Jaffe, *Quantum Physics: A Functional Integral Point of View*, 2nd ed. (Springer, 1987)**, [doi:10.1007/978-1-4612-4728-9](https://doi.org/10.1007/978-1-4612-4728-9). Ch. 18, the infinite-volume limit — the shape `InfiniteVolumeLimitData` in `ThermodynamicLimit.lean` cites, and the reference against which "the lattice gap converges" has to be read.
- **Jacobi, "Über ein leichtes Verfahren die in der Theorie der Säcularstörungen vorkommenden Gleichungen numerisch aufzulösen", *J. reine angew. Math.* 30 (1846) 51–94**, [doi:10.1515/crll.1846.30.51](https://doi.org/10.1515/crll.1846.30.51). The rotation method the pure-Python fallback implements — kept, not deleted, because it is the only path in a numpy-less environment.
- **Anderson et al., *LAPACK Users' Guide*, 3rd ed. (SIAM, 1999)**, [doi:10.1137/1.9780898719604](https://doi.org/10.1137/1.9780898719604). `numpy.linalg.eigvalsh` routes to `?syevd`; the 2.9e-13 agreement with Jacobi over 397 eigenvalues is the expected backward-stability behaviour for a symmetric integer matrix, not a coincidence worth trusting without the check.

## Formalization insights

The Lean lesson is small and sharp: **`ContinuumMassGap` was never a Yang-Mills
predicate, and the type says so if you read the binder.** `∃ gapAtSpacing : ℝ → ℝ`
with no relation to a Wilson action means the existential can be discharged by
any function at all, and the two conditions on it — positivity and convergence
to `Delta` — are both satisfied by the constant `Delta`. Everything downstream
follows in six lines. What made it invisible for 610 sessions is that the
*name* carries the physics and the *type* does not, and the docstring said so
honestly while nothing checked the docstring.

The surprise was how the session's own discipline caught me. Having spent s859
building a detector for docstrings that name content their types do not carry,
I drafted a theorem doing exactly that within the hour — and the tell was not
the detector but the act of writing the docstring's second sentence and
noticing there was no `Unit` in the statement. Tools help at scale; at the
point of authorship the check is still reading your own sentence against your
own type.

Third: the numpy swap is a reminder that "pure Python, no dependencies" is a
real property with a real price, and the right shape is neither purity nor
speed but **both paths kept, with a flag that makes the slow one runnable**.
`build-proof-atlas.py` already had that idiom; reusing it cost nothing and
means the fallback will not rot unexercised — which is the same failure this
session found in three fixtures.

## In plain language

Most of today was checking whether machines were doing the job their labels
claimed. Three were not.

The slowest step of closing a session had a shortcut bolted on years ago, meant
to skip a long calculation whenever nothing had changed. The shortcut looks up
the answer by the *exact shape* of the question — and the question grows by one
notch every time the project gains a piece. So the shortcut has been looking up
an answer it never had, sixteen sessions running, then filing a new answer it
will never be asked for again. Fourteen minutes a time, and nothing was keeping
score. A standard library does the same arithmetic in under a thirtieth of a
second, and every published number agrees to twelve decimal places.

The other two were smaller versions of the same thing: a test whose sample
cases all leaned one way, so the mirror-image code was never tried; and a
labelling command that *replaces* labels when it looks like it adds one, which
quietly removed three from the project's most important claim.

And the headline claim itself got read properly. A theorem on the Yang-Mills
road says "a continuum mass gap exists." It turns out the thing it calls a mass
gap is allowed to be *any* function at all, so the sentence means no more than
"some positive number exists" — which is now a proved fact rather than a note in
the margin, and the claim is flagged accordingly.

Analogy confidence: 86/100

Breaks down where: "looking up an answer it never had" undersells the mechanism
— the lookup key is the matrix *dimension-and-contents*, so the cache is
invalidated by precisely the growth it existed to survive, which is sharper and
less accidental than a shortcut merely missing.

## How this connects to the mass gap

Directly, and uncomfortably. `yang_mills_continuum_limit_unconditional` is on
the Clay road, is classified `genuine`, and has contributed to the project's
headline honest count since session 248. `continuumMassGap_iff_pos` proves its
conclusion is equivalent to `0 < Delta`. Nothing about Yang-Mills, nothing about
the gauge group in its signature, nothing about the Wilson action. The Clay
statement requires a gap for the theory built from that action — a *defined*
`gapAtSpacing` — and closing that distance is Balaban's UV stability plus a
cluster expansion, charter Layer 14 at ~25 k LOC.

The right response was neither to delete the theorem nor to leave the docstring
carrying the disclosure alone: the statement stays, the collapse is proved, and
the node joins its two rung-1 siblings under `statement-bug` with a machine
checkable reason. The honest count is unchanged in number and better in meaning.

## What should happen next

1. **`prop-2026-08-20-003` (`LocMorphism`) is still the highest-leverage single
   decision**, and `prop-2026-08-20-004` (`QuantumToClassicalChain`) now sits
   beside it. Both are the same shape as the s859 `FaithfulEmbedding` finding;
   both change a public type; neither is mine to decide.
2. **Read the seven remaining rows of `audit-selftest-coverage.py`.** Three
   instances confirmed (`detect-unrealized-clause`,
   `detect-kernel-trust-extension`, `detect-unfalsifiable-prediction`), one
   candidate checked and rejected (`eval_rational`'s untested `^`/paren paths
   are also unexercised by the corpus, so they are dead rather than risky).
   `pexp-859-01` rechecks at s862.
3. **`detect-kernel-trust-extension` needs an import-graph fixture**, not a
   single file — its transitive half produces a published number and has never
   run under test. That is a redesign of the fixture, not an addition to it.
4. **The rung-1 class is now three and named.** If a fourth turns up, the
   question stops being per-target and becomes the `prop-2026-08-20-002`
   taxonomy question.
5. **The wall rotation is unchanged.** `horizontalLift_unique` declined for the
   ninth consecutive session; `horizontalLift_exists_unconditional`'s referent
   is still charter Layer 7.

## Open questions

- The eigensolver cache was wrong because its premise went stale, and the only
  reason anyone noticed is that I happened to be *waiting* on it. What is the
  general form of "a mechanism whose premise expired"? A docstring assertion
  with a date and a re-measurement interval would be checkable; nothing in the
  tree has that shape today.
- `continuumMassGap_iff_pos` makes a `genuine` headline member provably
  contentless without changing any count. If the honest count is a public
  honesty instrument, is a `genuine` declaration with a `statement-bug` tag
  still honestly `genuine`? The four detectors say yes and the tag says
  something else, which is exactly `prop-2026-08-20-002`'s question arriving
  from a third direction.

## Sorry status changes

None. Open 8 (7 + 1 orphaned), permanent 26, done 677. The session added two
sorry-free theorems and re-tagged one existing `done` node; the tag does not
move it out of the headline, and deliberately so — moving it is the taxonomy
decision in `prop-2026-08-20-002`.

## Session audit (22 dimensions)

**16/22 PASS** | 6 warnings | 0 critical (unchanged from the s860 briefing)

Manual observations:

- Full build clean: 10761 declarations, six build-gated linters green.
- `continuumMassGap_iff_pos` / `_of_pos` verified pure kernel by `#print axioms`
  before commit and locked with `assert_no_sorry`.
- `make rigor-selftest`: 11/11 after the fixture change.
- `detect-unfalsifiable-prediction` live corpus scan unchanged in shape: 17
  findings over 200 `TestablePrediction` instances; `parse_bound` unrun lines
  11 → 7.
- `--tags` regression checked two-sided against a backed-up `.sorry-db`, then
  restored; the node's four tags are intact.
- The eigensolver swap was verified against the *cached Jacobi output for the
  same live matrix* rather than against a re-run, so the comparison is exact on
  real data and cost nothing.

## Files modified

```
 PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean |  71 +++
 scripts/compute-universe-metrics.py                    |  54 ++-
 scripts/update-sorry.py                                |  26 +-
 scripts/detect-unfalsifiable-prediction.py             |   6 +
 tests/honesty-fraud-corpus/unfalsifiable_fixture.lean  |  30 +
 docs/SESSION-PROTOCOL.md                               |  11 +
```

## Activity log highlights

- `discovery compute-universe-metrics` — a cache that has never had a hit, and nothing was counting
- `proved compute-universe-metrics` — fourteen minutes to 1.7 seconds on a forced miss
- `discovery detect-unfalsifiable-prediction` — third instance, crossing pexp-859-01's own falsifier
- `proved continuumMassGap_iff_pos` — the docstring's sentence, now kernel-checked
- `insight update-sorry` — the tag update ate three tags off the Clay capstone
- `counterexample lifecycle_caches` — heartbeat 587's hypothesis refuted within the hour
