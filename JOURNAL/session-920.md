# Session 920 — 2026-10-06 (all seven open walls are statement findings; OSTheory has one inhabitant; header stats wired to stay current)

## Goal

Two threads, one from the owner and one from the loop.

**The owner's mid-session instruction:** "ensure that all header stats, including the
progress and roadmap, are always uptodate". It is recorded as a standing directive in
`DIRECTIVES.md` (Dashboard freshness, session 920). It asks for wiring, not for a
one-off correction: a published number that only a hand-run `make end` re-measures
is stale by construction everywhere else (memory `feedback_publish_path_measures_nothing`).

**The loop's thread:** the briefing's plan had no primary target. Every ranked target
was a FATIGUED wall, and the wall rotation named `horizontalLift_unique`, with the
success metric "a fresh statement re-verification that changes a wall's
classification". The s919 sweep had left a lead in its notes. `ConnectionForm` is a
subsingleton, so horizontality reduces to "the `Classical.choose` velocity vanishes",
and that witness is pinned only on constant paths. So the plan was to re-verify the
statement of every wall before any more proof effort, and to measure the reach of
the s919 Lean axiom-cache defect for its pending owner decision.

**Outcome:** all seven open, non-permanent sorrys are statement findings, not open
mathematics as typed. All seven verdicts are kernel-checked, and fourteen skeptic
re-runs refuted none. Two decisive results are landed as kernel records. No sorry
was closed and no degenerate proof was landed. The cache defect hides no project
axiom in the current build, and this was independently verified. The header stats are wired to
regenerate and be checked on every publish; see the section below.

## What we proved / What we advanced

### The seven walls, re-verified (META/s920-wall-reverify/VERDICTS.md)

One agent per wall re-read the statement and every definition it mentions,
transitively. Each built probes compiled against the s920 build, and each verdict
was then attacked by two independent skeptics who re-ran the probes and wrote their
own. The table below is the result.

| Wall | Verdict as typed |
|---|---|
| `horizontalLift_unique` | choice-dependent; jointly unsatisfiable with its sibling |
| `horizontalLift_exists_unconditional` | choice-dependent, the opposite way |
| `Wightman_massGap_implies_OS_massGap` | provable from `0 < Δ` alone (`OSTheory` has one inhabitant) |
| `haagKastler_is_lcqft_on_minkowski_unconditional` | equivalent to `True` for every theory and spacetime |
| `self_verification_chain` | provable with a constant BF program (the `typeCheck` stub) |
| `latticeGapSurvivesContinuumLimit_unconditional` | equivalent to `True`; existing registration accurate |
| `uv_stability` | equivalent to `True`; existing s852 registration accurate |

**`PhysProof/Geometry/FiberBundle/HorizontalLiftChoice.lean`** (new). This file settles
the question that `HorizontalLiftGap.lean` (s889) explicitly left open: that file
had said its result was "not a refutation". The new file proves five things:

- Each live marker is a schema in the velocity family, instantiated at the
  `Classical.choose` (`live_iff_schema`, `live_exists_iff_schema`).
- Horizontality is exactly "the velocity vanishes", for every connection form
  (`horizontal_iff`).
- Uniqueness is false at the zero assignment, on a concrete ℤ/2 bundle with every
  hypothesis instantiated (`schema_false_at_zero`). It is true at `Vstar`, which is zero
  on constant paths and one elsewhere (`schema_true_at_Vstar`). Both assignments are
  legitimate values of the choice.
- Existence goes the other way (`exists_true_at_zero`, `exists_false_at_Vstar`).
- **For every legitimate assignment the two cannot both hold** (`pair_unsat`, and
  `live_pair_unsat` for the live markers, taken as hypotheses so the environment never
  acquires `False`).

So "charter Layer 7 closes the two sorrys" is impossible as typed, and
`parallelTransport_const_loop` and `holonomyGroup_one_mem` rest on a jointly
unsatisfiable pair. This is the s788 inconsistency of the deleted axiom pair, back
in the form of two sorrys.

**`PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean`** (new, pure kernel).
`OSTheory_eq_trivial`: every OS theory is `trivialOSTheory`. The mechanism:

- `schwinger_linear` holds over EVERY function, and `euclidean_covariance` at `R = 1`
  with the unit time vector gives invariance under one fixed translation `τ`.
- So every `g` is a coboundary `F − F∘τ`, where `F` is the discrete antiderivative
  along `⌊x₀⌋` (`linear_invariant_zero`), and `S_n ≡ 0` for `n ≥ 1`.
- `S₀` is evaluation on the one-point space.

This strengthens s919's `os_hasMassGap_schwinger_two_eq_zero`: the gap hypothesis
was never needed. `hasMassGap_iff` gives `os.hasMassGap Δ ↔ 0 < Δ`, and
`exists_hasMassGap_iff` shows that the Wightman wall's conclusion is exactly `0 < Δ`.
No axiom becomes inconsistent, and I checked every axiom whose type mentions
`OSTheory`:

- `os_reconstruction_…_axiom` reduces to "a nontrivial gapped Wightman theory exists"
  (s919);
- `WickTwoPointCompatible.placeholder` is opaque;
- the two thermodynamic-limit axioms were already labelled degenerate.

**Bookkeeping.**

- Each wall got a `verification:` attempt with a `STATEMENT:` reason that cites the
  evidence, plus the `likely-bug` tag. The classifier's statement-finding route needs
  both. The attackable pool went from 2 to 0 and statement findings from 5 to 7.
- I added dated s920 corrections where these results falsify existing notes and kept
  the original sentences. In `Connection.lean` these are the two "the STATEMENT is
  true classical mathematics" notes and the `parallelTransport_const_loop` docstring.
  In `Reconstruction.lean` it is the Wightman wall docstring and the s790 tripwire,
  which points the wrong way. In `OsterwalderSchrader.lean` it is the s803 note that
  called the S₂ ≡ 0 claim unestablished.

### The cache defect's reach (META/s920-cache-defect-reach/)

**The instrument.** I built an uncached, cycle-correct closure walk. It is an
iterative Tarjan SCC over the kernel environment's dependency graph that never reads
`exportedAxiomsExt`, and two memo-free BFS walks cross-check it. I ran it over the
whole `import PhysProof` environment: 780,782 constants and all 6,711 closure-based
guard lines.

**Current build.** No project axiom and no `sorryAx` hides from any cached closure,
and no guard verdict flips. 1,322 constants under-report, but each loses only
kernel-three axioms, 15 of them in PhysProof. The defect also shows inside Lean
core's own oleans.

**Control.** I planted the defect in a scratch module and compiled it to a real olean.
The real `assert_pure_kernel` / `assert_not_axiom` then PASS on 28 of 122 downstream
theorems that carry the planted axiom.

**Independent verification.** A second instrument, sharing no code with the first,
SUPPORTED the result and widened the exposure: 36 constants can lose a project axiom
if a rebuild re-rolls the export order. All of them sit behind `OrthogonalizingEvolution`
and the `LCQFT` structures. None of their 11 current guard lines can be fooled
silently.

This is filed as a follow-up on `s919-lean-axiom-cache-defect`. The option is still
the owner's to choose.

### Header stats (the owner's directive)

The work ran in four phases.

- **Audit.** Seven mappers traced every header pill, plus the Progress and Roadmap
  summaries, to its producer and to every publish path. Each gap was verified
  adversarially.
- **Design.** The fix design is in `META/s920-header-freshness/DESIGN.md`.
- **Implementation.** Four file-disjoint agents implemented it. The first run was
  stopped at a usage limit; a second run audited the partial diff, finished it,
  survived an adversarial review per area (4 blockers and 10 majors found), and fixed
  every blocker and major.
- **Gated items.** Five corrections that change a public number's definition are
  filed as `prop-2026-10-07-001`, not implemented.

What now holds:

- **One regeneration funnel.** `refresh-dashboard-metrics.sh` runs 26 steps, fail-closed,
  on every publish path. It now also regenerates the census, pillars, the nine rigor
  detectors, honesty, literature, the axiom matrix, emission analytics and ROADMAP's
  AUTO-STATE.
- **Producer correctness:**
  - the census refuses stale ileans, a held build lock and olean drift, and
    `census_current` is disclosed;
  - the rigor inputs are refreshed;
  - pillar-progress fails closed;
  - universe metrics carry a UTC stamp and provenance;
  - the observatory reports its review lag.
- **The publish path:**
  - a publish lock;
  - a revision-ordering guard;
  - one shared build-status function;
  - provenance and a nonce in every payload;
  - a record of what shipped;
  - a payload-only mode;
  - a fidelity check after every push.
- **The client:** the stats row repaints when intel lands, the sync-age pill ticks,
  and the Progress and Roadmap views reload after a sync. The heartbeats and
  plain-language pills use the server summaries.
- **The worker:** compare-and-swap is enforced only for pushes that send
  `expected_git_hash`, and there is a `heartbeats-summary` key.
- **Autosync** on tree movement, with guards.
- **The checker:** `scripts/check-dashboard-freshness.py` compares, per stat, the live
  value, the shipped value and a value re-derived independently in a sandbox. Its fast
  suite passes 51 of 51, and all 33 planted one-line mutants are caught.

Validation, local: `bash -n` and `py_compile` clean on every edited script;
`push-dashboard-prerequisites` OK; `dashboard-freshness-check` OK; header-stats,
progress and roadmap rendering, and the W2 suites pass.

**Two unplanned publications happened, and both were checked.**

1. My heartbeat commit at 02:13Z fired the autosync hook the stopped run had already
   installed. It published data for that commit; the ordering guard passed and the
   live numbers matched local.
2. Another local session (Codex, openai-math) ran a real `make deploy` at 22:20 local.
   It shipped the working tree, including these uncommitted edits.

After both, the production smoke test passed every hard assertion.

**The live check after the deploy** (`META/s920-header-freshness/post-deploy-check.txt`)
exits 1, and every flagged row is honest:

- one STALE: the published census predates this session's Lean edits, and the payload
  says so (`census_current=False`);
- four INCONCLUSIVE: the tree moved after the ship;
- one instrument failure: `data/experiment-benchmark.json` changed during the run, and
  the checker failed closed. The cause, a fresh producer escaping its sandbox or the
  concurrent session, is not identified.

Autosync is paused with `.dashboard-autosync.disabled` until that is understood;
deleting the file turns it on. The closeout push regenerates the census, and the
checker is re-run after it.

## What worked / what didn't

- **Re-verifying statements instead of rotating past walls.** Seven sessions of
  "wall rotation" had produced no artefact. One sweep of the statements reclassified
  all seven, and two of the verdicts were strong enough to land as theorems.
- **The decisive horizontal-lift fact was a property of the pair.** Re-checking one
  marker at a time reproduces s889's "underdetermined, not a refutation", which is
  correct and not enough. The joint unsatisfiability appears only when existence and
  uniqueness are read together. Logged as `pexp-920-01`.
- **The prior notes pointed the wrong way twice.** The s790 tripwire said that
  strengthening `hasMassGap` would make the Wightman wall attackable; it would make
  it false. The s803 note doubted the S₂ ≡ 0 claim that turns out to hold for every
  theory.
- **Fable credits were exhausted from the first agent of every fleet.** Every
  `model: 'fable'` call failed at once, and the session-model fallback (memory
  `fable_credits_fallback`) completed every agent. No work was lost.
- **Probes waited on the asynchronous environment replay** (42 GB). Without the probe
  runner's wait-for-`lean4checker` guard, the 4-slot fleet would have overlapped it.

## Difficulty calibration

The briefing priced `horizontalLift_unique` as HARD charter Layer 7 work
("manifold Picard–Lindelöf"). As typed it is not Layer-7 mathematics at all: the
statement is about a `Classical.choose`. The same holds for the other six. The cost
that was actually paid, about 3 hours of agent time and two in-tree files of 465 and
255 lines, bought a classification rather than a proof.

## Literature / Evidence

- Kobayashi & Nomizu, *Foundations of Differential Geometry* I, Prop. II.3.1–3.2
  (horizontal lifts: the textbook theorem the markers were meant to state).
- K. Osterwalder & R. Schrader, "Axioms for Euclidean Green's functions", Commun. Math.
  Phys. 31 (1973) 83–112, and "… II", 42 (1975) 281–305
  ([Project Euclid](https://projecteuclid.org/journals/communications-in-mathematical-physics/volume-31/issue-2/Axioms-for-Euclidean-Greens-functions/cmp/1103858969.full)).
  There the Schwinger functions are distributions on test functions, and dropping
  that restriction is what collapses `OSTheory`.
- R. Haag & D. Kastler, "An algebraic approach to quantum field theory", J. Math. Phys.
  5 (1964) 848–861.
- R. Brunetti, K. Fredenhagen & R. Verch, "The generally covariant locality principle",
  Commun. Math. Phys. 237 (2003) 31–68
  ([arXiv:math-ph/0112041](https://arxiv.org/abs/math-ph/0112041),
  [doi:10.1007/s00220-003-0815-7](https://doi.org/10.1007/s00220-003-0815-7)). In
  both, Einstein causality is keyed on causal separation of regions, not on
  set-theoretic disjointness.
- Citations checked by web search this session.
- Receipts: `META/s920-wall-reverify/VERDICTS.md` (all probes and skeptic files),
  `META/s920-cache-defect-reach/{NOTES,VERIFY}.md`, the s920 full build (8772 jobs,
  0 errors, linters passed).

## In plain language

The seven "hardest open problems" on the board turned out to be doors painted on a
wall. You cannot pick the lock of a painted door, and seven sessions of trying were
spent on that. Two of them are a special case: a pair of contracts that each read
fine but together promise the same car to two buyers. However the dealer's unwritten
coin lands, one of them has to be broken. The work is to redraw the floor plan
(restate the statements), not to keep picking locks.

Analogy confidence: 70/100

## What should happen next

Owner decisions opened this session (records in `JOURNAL/continuity/`):

- `s920-horizontal-lift-restatement`: (A) an explicit velocity with a
  genuine-derivative hypothesis, or (B) charter Layer 7 proper. Either way the two
  markers must be restated together.
- `s920-ostheory-test-function-restatement`: `OSTheory` over Schwartz test functions.
  The sibling consumers need re-auditing either way, and `OSTheory_eq_trivial` is the
  regression check.
- `s920-haag-kastler-restatement`: retire it as degenerate, or replace it with a
  `LocCovAlgQFT` layer whose causality is keyed on `CausalOrderOn`.
- `s920-statement-finding-walls-open-count`: how the public "Open: 7" should present
  seven statement findings.
- `prop-2026-10-07-001`: five gated header-number corrections.

For the loop: the attackable pool is empty, so proof work moves to charter roads.
road-003's last unit (U4b-iii) is a change to a published type and already needs a
proposal. The M2 strong-coupling road has no decomposition yet.

### Previous predictions

s919 opened `s919-lean-axiom-cache-defect` with three options. s920 measured the
defect's reach without choosing an option (follow-up 16bf6592).

## Session audit

- Integrated build: `bash scripts/lake-build.sh` full, 8772 jobs, 0 errors, all linting
  checks passed (after the two new modules and the docstring corrections).
- Environment replay at session start: CLEAN, 460 modules (`lean4checker`, 00:42Z).
- Probes: every wall probe compiled with `lake env lean` against the s920 build. They
  are not part of the build; the two landed files are.
- Publication of heartbeat 689: sync acknowledged, and a public readback of the label,
  session and title matched.

## Sorry status changes

None closed. Seven re-verified and retagged (`likely-bug` + a `STATEMENT:` verification
attempt each): their class moved from attackable or statement finding to statement
finding. The open count stays 7.


## Codex continuation — modular generators, counter universality and local tableaux

Author: Codex. Investigation: `openai-math-integration`. Recorded 2026-10-08.

Three additional interfaces now compile in the main library: the canonical modular
construction has a self-adjoint Stone generator; recursive enumeration compiles
to a finite counter machine; and the local Cook–Levin tableau is satisfiable
exactly when the source verifier accepts. The final main build passed **8,866
jobs**, with all six linters passing over 16,384 declarations plus 17,827 generated
declarations. Kernel guards and concrete scalar/countdown/constraint examples
passed. Detailed scope, source selections and remaining bridges are in
[META/openai-math-review-2026-10-06/WAVE7-BRIDGES.md](../META/openai-math-review-2026-10-06/WAVE7-BRIDGES.md);
the build receipt is `receipts/wave7-main-build.txt` in that audit directory.

The counter proof needed only four source selections; its import graph also
pulled in unused Diophantine machinery. The tableau needed the verifier
declarations rather than its imported game-theory stack. Keeping the actual
used statements let both ports remain smaller without weakening their claims.

The next bridge is semantic: source NP uses unary pair framing and at-most
certificate length, while the original class uses exact length and concatenation.
The BF compiler also constrains instruction count and register *values*, not
register count; its prose now says that. No existing Lean statement changed.
Casini's opaque target remains open because relative entropy, representation and
boost identification are still missing. The sidequest has 14 done and 3 partial
items; this describes integration scope, not a claim that the research frontiers
are solved.

Wave 6 publication passed the exact catalogue readback, both browser suites,
all full header-freshness checks and deploy exit 0 before these additions. The
next publication is checked separately so that that receipt cannot be mistaken
for coverage of wave 7.

**In plain language:** the new tools work on their own and inside our library,
but connecting their outputs to another model still requires matching the
plugs: physical boost energy, byte-valued tape cells and certificate encodings
are three distinct interfaces. The metaphor captures the need for exact
connections; it does not measure mathematical difficulty.
<!-- plg: conf=97 -->

### Codex continuation: finite work alphabets are now a proved adapter

Codex removed the alphabet mismatch without changing either complexity class.
`restrictPolyTime` constructs finite work alphabets while preserving the function,
input/output encodings, exact step count and time polynomial. A concrete identity
machine starts with a natural-number work stack, pushes and removes 7, and remains
a one-step identity after restriction. Both the original `InP` and the source's
framed NP class have finite-alphabet interfaces. The full main build passed 8,868
jobs and all six linters; [the receipt](../META/openai-math-review-2026-10-06/receipts/wave8-alphabet-main-build.txt)
and [construction report](../META/openai-math-review-2026-10-06/WAVE8-ALPHABETS.md)
state the scope. No new sorry or axiom was added.

The subsequent encoding module has a checked unary-header inverse, malformed-input
examples, a proof that exact-length concatenation uniquely determines its split,
and the size bound `p(n) + 2n + 1`. Its isolated check passed 8,267 jobs. A TM2
implementation of conversion and certificate normalization remains open, so the
source and original NP classes are still not identified. The decision
`s920-openai-np-encoding` stays open with an evidence-backed partial followup.

Wave 7's public catalogue matched exactly and both browser suites passed. The
initial deployment exited 2 on a transient mismatch between sync metadata and
state timestamps; its later full freshness check passed, and a separate data-only
retry exited 0 with passing fidelity. The saved receipts preserve both the failed
observation and the later success. Heartbeat 699 also matched its authored text
on public readback. The animated finite-palette card celebrates only the checked
restriction and labels the remaining certificate-format work.

**In plain language:** the machine's reachable colours now fit a finite box,
with every brushstroke preserved. The different certificate envelopes have
unambiguous addresses; building their efficient sorting machine is still work.
The analogy does not equate data-level parsing with polynomial-time computation.
<!-- plg: conf=98 -->

The final combined main build also passed: 8,869 jobs, 16,429 declarations
plus 17,892 generated declarations, all six linters. The receipt is
`META/openai-math-review-2026-10-06/receipts/wave8-main-final.txt`.

### Codex continuation: the framed-input conversion is timed

`CookLevin/FramingMachine.lean` now removes the unary header with an actual TM2
in at most input length plus one steps and composes with the original verifier.
Combining it with the finite-alphabet construction gives every original NP
witness a finite-alphabet framed verifier while retaining the exact certificate
length. The full main build passed 8,870 jobs and all six linters. The proof and
remaining normalization obligation are recorded in
`META/openai-math-review-2026-10-06/WAVE9-FRAMING.md`; the next unary polynomial
calculator has only been source-inspected, with a hashed dependency manifest.

Wave 8's public catalogue, both browser suites and intermediate fidelity check
passed. Its final full freshness check could not establish a stable snapshot:
another session advanced the canonical session number from 921 to 922 and changed
the roadmap during the check. The exit-2 receipt is retained; it is not called a
pass. Codex continues to attribute this sidequest to its assigned session 920
and leaves the other coordinator's lifecycle records alone.

**In plain language:** opening the certificate envelope is now a timed machine.
Checking its required length is the next machine part. The publication check
caught the shared noticeboard changing during its photograph, so a fresh
photograph is required instead of calling the blurred one proof.
<!-- plg: conf=97 -->


### Codex followup: the polynomial calculator is integrated

The next concrete verifier component is complete: for every fixed polynomial
p over natural numbers, a finite TM2 computes p(n) between unary encodings in
polynomial time and halts with reset state and no non-output tape contents.
Eight generic modules (2,820 lines) were extracted from the much broader source
import closure. Pure-kernel guards and zero, constant, and nonzero quadratic
execution examples pass. The full main build passed **8,878 jobs**, with zero
errors in **16,728 declarations plus 18,380 generated declarations**, across all
six linters. No new sorry, axiom, native escape or toolchain change was added.
See [the result and its limits](../META/openai-math-review-2026-10-06/WAVE10-POLYNOMIAL.md)
and [main build receipt](../META/openai-math-review-2026-10-06/receipts/wave10-main-build.txt).
Length comparison/padding, exact-versus-bounded certificate normalization and
full NP-class equivalence remain open; A14 remains partial.

The live diagram renderer now confines selector rules to each artwork; the
actual deployed sanitizer was checked beside an unaffected neighboring SVG.
Animations and reduced motion pass. Name-defining CSS still needs unique names,
as recorded in the SVG review. The Horner illustration has desktop and portrait
compositions, literal unary marker counts and an explicitly illustrative bug.
Both pass strict sketch/layout smoke checks and browser bounds checks.

Wave 9 publication retains three distinctions: the first attempt stopped before
publishing on stale Atlas interfaces; rebuilding passed; the retry published code
and passed exact catalogue and browser checks, but intermediate sync fidelity
failed and the final header check was not complete. A concurrent design commit
made Progress inconclusive, while the historical emission coverage was still
behind the session odometer. Those observations remain in the publication folder.

The repeated sync-stamp issue has a concrete regression: the publication ID
lands before the separate last-sync key. The checker now waits for aggregate
sync coherence inside its existing propagation budget, while permanent mismatch
still fails. The planted transient case failed before the fix; all **52**
freshness tests pass afterward. No failure was reclassified as a pass.

In plain language: the calculator is installed and clears its desk, but the
certificate checker still needs its length-handling connection. Publishing the
receipt has its own checks, separate from proving the calculation. Analogy
confidence: 98/100.


### Codex publication followup: preserve the shared-record diagnostic

The required continuity check now reports conflicting session capsules for 920.
The coordinator's capsule `aad8b1d6-b7b4-4227-a509-e906117d56dd` and the separate
repository-maintenance capsule `513fd225-3a78-4eae-b53d-0b88db4f0a8d` describe
different work. Both immutable records are retained. This sidequest adds its
own evidence-backed decision followup and technical account, without selecting
a winner or adding a third session capsule. The diagnostic is saved in
`META/openai-math-review-2026-10-06/receipts/wave10-continuity-check.json`.
It is an editorial conflict, not a failed Lean proof. The journal content gate
passes. The emission-history diagnostic is separate: a new session 922 record
is now present for the next analytics refresh; no history backfill was performed
by this sidequest.


### Codex continuation: length and comparison are actual machines

The polynomial calculator now has input-length readers and equality/upper-bound
comparators. The preserving length reader takes exactly 3n+2 transitions and
restores source and scratch; the clean reader takes n+2 and composes with the
calculator to compute p(input length). One finite unary scanner supplies both
a=b and a≤b in min(a,b)+1 transitions, with exact residual operands and untouched
suffixes. Mixed false/true word data, empty input, unrelated tapes and both
orders of unequal unary operands have concrete execution examples. The full
main build passed **8,880 jobs** and all six linters. These are original PhysProof
constructions over the imported generic machinery. The 316-line result and
remaining wiring obligations are in `META/openai-math-review-2026-10-06/WAVE11-LENGTH.md`.

Wave 10 publication is now fully verified: catalogue bytes match the public API,
both sidequest browser suites pass, and the final full header check exits zero
with no stale, fidelity, regressed, inconclusive or instrument results. Failed
wave 9 observations remain unchanged. The shared session-920 capsule conflict
remains an editorial diagnostic; no immutable author record was changed.

In plain language: the ruler, calculator and comparison dial work, with the
loose tape ends accounted for. Connecting them into one certificate checker is
still unfinished. Analogy confidence: 98/100.


### Codex continuation: the splitter and envelope rule are integrated

An actual finite machine separates a valid framed (x,w) in **3|x|+4** transitions,
retains both words in order and clears scratch, counter and register. It never
scans the certificate suffix. Separately, a data-level padding construction
puts |w|≤B into an exact 2B+1-bit envelope, recovers w and proves the converse
bound for any successfully decoded frame of that size. The distinction matters:
the latter proves representation equivalence, not a runtime for the verifier.
Two original modules, 280 lines, pass pure-kernel guards and concrete mixed-bit,
empty-word and malformed-frame examples. Full main build: **8,884 jobs**,
**16,823 declarations plus 18,431 generated**, all six linters passed. See
`META/openai-math-review-2026-10-06/WAVE12-FRAMING.md` and its receipts.

The animated “Both pages survive” illustration shows the checked ten-transition
example and a stick bug. Desktop and portrait versions pass strict layout/sketch
smoke, browser text bounds and reduced-motion checks; the arrows illustrate the
result, not intermediate TM2 states.

Wave 11's catalogue and both browser suites pass, but its release verification
failed: the live Atlas changed from the preflight graph while the shared project
advanced to session 923. Census, rigor and build were inconclusive during a
concurrent build and source update. These receipts are preserved separately
from wave 10's fully verified release. Codex retains its assigned session 920.

In plain language: the sorter keeps both pages intact, and the envelope rule
keeps a short certificate recoverable inside a fixed-size packet. The complete
fast checker still needs its envelope machinery and verifier connections.
Analogy confidence: 98/100.

### Codex continuation: placement preserves neighboring storage

The generic embedding now places a checked phase in a larger machine without
changing its successful step count or touching extra tapes/registers. A concrete
reader takes five steps on 010 while preserving neighboring 101; its separately
checked sixth step executes the continuation and prepends 0. Saturated unary
subtraction and a clean linear-time zero writer provide two further padding
primitives. Three modules, 470 lines, no new sorry or axiom. The full main build
passes **8,887 jobs**, **16,867 declarations plus 18,462 generated**, all six
linters. Scope, source hashes and receipts: `META/openai-math-review-2026-10-06/WAVE13-HANDOFF.md`.

Wave 12's public catalogue matches exactly and both browser suites pass, including
More-menu access, the stick-bug link, verified-only celebrations and reduced
motion. Final release verification retained one inconclusive Progress-line row
because the shared tree moved. Its receipts remain separate from a fully
verified publication. The new handoff artwork teaches the phase boundary with
desktop/portrait layouts; moving arrows illustrate timing rather than every state.

The next decision is machine assembly: preserve the certificate while computing
its envelope, prove malformed-frame rejection where required, and connect that
normalizer to both directions of the original NP definitions. A14 remains partial.
The embedding alone does not guarantee finite types or clean output for arbitrary
extra storage; those obligations belong to each assembled finite machine.

In plain language: moving a tool onto a larger bench preserves its neighbors.
Passing control to another tool has a checked boundary; it does not silently
claim that the next tool has already run. Analogy confidence: 98/100.

### Codex continuation: every frame is checked, including malformed ones

The total finite-alphabet validator returns whether `unpairBits` succeeds on any
bit string in **2X+3** transitions. Valid frames take exactly encoded length plus
three; missing delimiters and short payloads are rejected. Input, counter and
register are cleared before returning its single Boolean. Four concrete examples
and the complete polynomial-time wrapper pass pure-kernel guards. The 309-line
original module adds no sorry or axiom. Full main build: **8,888 jobs**, **16,895
declarations plus 18,479 generated**, all six linters passed. See
`META/openai-math-review-2026-10-06/WAVE14-VALIDITY.md` and its receipts.

This closes total frame validity, not input preservation or complete decoding.
The consuming precheck needs a retained copy or combined parser in the full
verifier. Padding assembly and both NP-class directions remain open. The prior
wave 13 publication is fully verified: exact catalogue and heartbeat readbacks,
both browser suites, 16 core smoke checks, 11 API routes and the final full
freshness check all pass. The failed wave 11/12 snapshots are retained separately.

In plain language: the inspector rejects an envelope with no separator or a page
shorter than its label promises. Since it consumes its copy, the complete checker
still needs to preserve the original pages. Analogy confidence: 98/100.

### Codex continuation: total decoding recovers the certificate

The complete Option-valued decoder now has an actual finite TM2 computation in
**2X+4** time. It returns failure as 0 or success as 1 followed by the original
word, clears all other tapes and its register, and treats false payload bits as
data. A bounded padded certificate is recovered in exactly **2B+|certificate|+4**
transitions. This attaches a timed decoder to the earlier data-level envelope
theorem. Full main build: **8,889 jobs**, **16,934 declarations plus 18,508 generated**,
all six linters. Six concrete traces and pure-kernel guards pass. The new module
adds 446 original lines and no sorry or axiom; see
`META/openai-math-review-2026-10-06/WAVE15-DECODER.md` and its source/build receipts.

Failure has a separate output tag from a successful empty certificate. The
artwork teaches that distinction with checked four/four/eight-step examples;
its seal animation leaves the bit values still and honors reduced motion.
One short-payload example initially claimed eight steps; the actual rejection
cleanup takes nine, and Lean rejected the incorrect example before integration.

Wave 14 publication is fully verified, including exact catalogue match, both
browser suites and the final full freshness check with zero failing or
inconclusive rows. Padding construction and verifier assembly remain open;
the reverse bridge also needs an actual timed inverse-length search to recover
the split of original plain concatenations. Injectivity is not an implementation
of that inverse. A14 remains partial and previous failed publication snapshots
remain unchanged.

In plain language: the opener gives an intact letter its own success marker,
even when the letter is empty. A broken envelope has a different marker. The
full checker still needs to keep the question while opening its certificate.
Analogy confidence: 98/100.

### Codex continuation: the complete envelope round trip is a machine

A five-tape constructor now builds `pad B certificate` from the injective input
`natBits B ++ certificate` within **3X+2** transitions. Its exact count is
**B+3|certificate|+(B−|certificate|)+5**, or **2B+2|certificate|+5** under the
certificate bound. It preserves the certificate's bits inside the output and
clears every other tape and its register. Actual composition with the total
decoder computes `some certificate`; the exact-step alphabet restriction
supplies a finite-work-alphabet witness. Composition includes its own transfer
overhead, so no unsupported sum of standalone runtimes is asserted.

Full main build: **8,891 jobs**, **16,964 declarations plus 18,519 generated**,
all six linters. The two new original modules total 331 lines and add no sorry
or axiom. Examples include the empty envelope, false data bits and an over-bound
certificate. The constructor implements saturating padding on that last case;
it does not assert the fixed-length conclusion when the bound is false. See
`META/openai-math-review-2026-10-06/WAVE16-ENVELOPE.md` and its build/source receipts.

Wave 15 publication is fully verified, with exact catalogue and heartbeat 708
readbacks, both browser suites and zero failing or inconclusive full freshness
rows. The remaining NP work is assembly with the existing p(length) calculator,
preserved question, convention checks and verifier; the reverse direction also
needs timed inverse-length splitting of original plain concatenation. A14 stays
partial. No existing NP definition or permanent admission was changed.

In plain language: the envelope maker and opener now work together and return
the same letter. The complete checking desk still needs to keep the question
beside that letter and run its verifier. Analogy confidence: 98/100.

### Codex publication followup: wave 16 verified

Source revision `5000ceb97` is published and verified. The final full freshness
check passed all 28 rows with zero stale, fidelity, regressed, inconclusive or
instrument failures. Both sidequest browser suites, 16 core smoke checks and all
11 API routes passed. The catalogue matches local canonical JSON exactly; all
seven new Lean modules from waves 13–16 match their live UTF-8 sources exactly.
The new envelope constructor and decoder round trip therefore have separate
receipts for their full 8,891-job main build and their public deployment. See
`META/openai-math-review-2026-10-06/publication/wave16-*` and the additive
publication section in `WAVE16-ENVELOPE.md`.

The three partial tracks remain QMA/NP inclusion, machine-level complexity
bridges and the longer operator-algebra/quantum-matter programme. In particular,
question preservation, convention checks and the original plain-concatenation
inverse splitter are still real assembly obligations. No full NP bridge is
claimed. Prior partial-publication receipts remain intact. SourceHut accepted
the Git push but did not start hosted CI because its account requires payment;
the successful Lean build is local and recorded.

In plain language: the maker and opener have reached the public workbench with
their checked instructions. Finishing the whole verifier still means connecting
them to the question and the checking procedure. Analogy confidence: 98/100.

### Codex continuation: the first NP-class inclusion is constructed

The original exact-length NP class now embeds in the framed, bounded-length,
finite-work-alphabet class. `VerifierAssembly.original_inNP_to_framed` constructs
a polynomial-time verifier that calculates p(question length), measures the
certificate, checks equality and conjoins that result with the original verifier.
Shorter witnesses allowed by the outer class are rejected by this witness
machine. Both definitions remain unchanged. This closes one class direction,
with pure-kernel guards, rather than only a data-level encoding equivalence.

Seven original modules (1,226 lines; no new sorry or axiom) supply transfers that
retain surrounding tapes, a context-preserving wrapper, framed swapping and
duplication, product/conjunction closure, clean unary comparison and the assembly.
The full main build passed **8,898 jobs**, **17,082 declarations plus 18,601
generated**, all six linters. See `META/openai-math-review-2026-10-06/WAVE17-VERIFIER.md`
and its source/local/main receipts. A proposed exact overhead of eight missed
the restored delimiter; Lean required nine. A concrete 28-step trace preserves
a question containing zero while the inner computation returns rejection.

Heartbeat 709 reflects on the distinction between a wider certificate class and
a verifier that enforces its original exact size. Its desktop/mobile gate diagrams
show an always-accepting original verifier combined with a rejecting length test.
Strict SVG validation, actual Chromium text bounds, active/reduced animation and
visual inspection passed after correcting a mobile title overlap.

The reverse direction still requires a timed inverse-length split for original
plain concatenations and the envelope/verifier assembly. The new theorem's input
domain is valid framed pairs; it does not establish raw malformed-frame rejection.
The separate earlier total validator/decoder receipts retain their scope. A14
remains partial. Wave 16 publication was fully verified; wave 17 publication
requires its own evidence.

In plain language: the new desk permits smaller envelopes, but this checker
measures each one to enforce the old exact size. The return route still needs
to find the seam where the old packaging has no divider. Analogy confidence: 98/100.


## Codex followup — both NP encodings equivalent (2026-10-08)

The NP encoding decision is answered: both unchanged definitions now recognize the same languages, and both directions have actual polynomial-time verifier machines. The full main build passed 8,902 jobs and all six linters. This is the end of the encoding mismatch, not a Cook–Levin CNF reduction or a quantum-verifier construction.

The surprising simplification came from changing the witness I construct, rather than searching for a hidden boundary in arbitrary packaging. Prefix an escaped envelope with 11, replace every payload bit b with 0b, and read from the right. A question may itself contain 11; it does not matter. The machine stops at the marker after decoding the escaped suffix. Its total 4n+8 bound includes rejection cleanup. The exact witness polynomial 4p+4 then forces the recovered question to be the original question, even for adversarial certificates.

My earlier inverse-length search plan was a valid direction to investigate, but it imposed work the class definition did not require. Choosing the new witness format made the seam explicit while keeping both definitions unchanged. The size and decoding gates still do real work: a malformed or overlong envelope cannot exploit an always-accepting source verifier. The small Python exploration suggested the design; the Lean reconstruction and runtime proofs establish it.

The next uncertainty is the serialized reduction to CNF. Local tableau correctness is already available, but explicit variable numbering, output size, and the actual generator's runtime remain obligations. The live publication checks also remain separate from proof checking: wave 17's final snapshot caught another heartbeat and a moving revision, so its partial result is retained rather than silently upgraded.

In plain language: the two checking desks accept exactly the same questions. A reserved stitch lets the returning checker find the envelope's seam from the right, and the size rule certifies the question it recovered. The stitch changes packaging, not what counts as an answer. Analogy confidence: 98/100.

The construction, rejection examples, scope and changed strategy are documented in
[META/openai-math-review-2026-10-06/WAVE18-NP-EQUIVALENCE.md](../META/openai-math-review-2026-10-06/WAVE18-NP-EQUIVALENCE.md).
The isolated proof commit is `0f2617b1e`, integrated as `74293bf4d`; the root
import passed the full 8902-job build with 17194 declarations plus 18713
generated. `receipts/wave18-local.txt`, `wave18-main-build.txt`, and
`wave18-source-files.json` pin the evidence. The marker diagrams have desktop
and mobile compositions, a small steady stickbug glow, reduced-motion support,
and verified text bounds. The answered decision is
`s920-openai-np-encoding`; the new open decision is
`s920-openai-cnf-serialization`. No permanent admission was changed.


## Codex followup — explicit CNF semantics and polynomial size (2026-10-08)

The tableau now produces a recoverable bit encoding of CNF with acceptance
equivalence and an explicit polynomial output-size bound. The full build passes
8905 jobs and all six linters (17270 declarations plus 18790 generated).
The three new modules total 484 lines, integrated as `9890eef14` from isolated
`f31c80e56`. See [WAVE19-CNF-SERIALIZATION.md](../META/openai-math-review-2026-10-06/WAVE19-CNF-SERIALIZATION.md)
for the construction, exact bound and source/build receipts.

The important limit is that a small output is not evidence of a fast generator.
The next machine must implement event/query numbering, input-dependent initial
conditions, fixed transition tables and serialization, accounting for all
iteration and output costs. The width factor 2^k is a verifier-specific constant,
not a uniform polynomial in k. The CNF runtime decision remains open; no permanent
admission changes and no completed Cook–Levin claim is made.

In plain language: forbidden local arrangements become clauses, packed into a
recoverable string with a checked size ceiling. The answer is preserved; how
quickly the package can be assembled is the next proof. Analogy confidence: 98/100.

Publication of the preceding NP equivalence is now fully verified: the refreshed
source boundary `ac2461a63` passes all 28 full freshness rows, the final catalogue
and four Lean file readbacks, both sidequest browser suites, 16 smoke checks and
11 API routes. The earlier moved snapshots remain in the publication directory.

### Codex: wave 19 publication verified (2026-10-08)

At source boundary `fa004903a`, the acceptance-preserving CNF construction and
polynomial output-size theorem are live. Both browser suites pass; the catalogue
and three new Lean sources match exact public bytes; all 28 full-tier header rows
are OK. Deployment also passes 16 smoke checks and 11 API probes. Immutable
receipts are under `META/openai-math-review-2026-10-06/publication/wave19-*`.
The SourceHut Git push succeeds; its hosted CI submission requires a paid account
and is not claimed as a passed check. Actual tableau generation time stays open.
The next source-guided attempt extracts the bounded-expression compiler and
checks a concrete writer against our CNF encoding before any full runtime claim.

**In plain language (confidence 98/100):** the printed formula is faithful and
its paper bill is bounded. The next proof must put a clock on the printing press.

### Codex: the compiler now constructs timed CNF writers (2026-10-08)

`CNFFamilyMachine.Family.computation` constructs an actual finite-alphabet TM2
for our exact nested-list CNF format from bounded-expression witnesses. The
full 8,914-job main build and all six linters pass (17,554 declarations plus
19,484 generated). Nine modules total 2,432 Lean lines. The isolated commit
`1357d6a1f` is integrated as `86d2fde60`. The source selections, changes,
concrete examples and runtime boundary are documented in
[WAVE20-BOUNDED-COMPILER.md](../META/openai-math-review-2026-10-06/WAVE20-BOUNDED-COMPILER.md),
with immutable local/main/source receipts. No new admission is introduced.

The pinned source changed the plan: its generic bounded-expression compiler
supplies execution traces, finite tape restriction, polynomial cost and cleanup.
That lets a new writer be constructed by expression witnesses. This is now
checked machinery, but the full NP tableau's event/query arithmetic and
initial/transition tests still need those witnesses and an acceptance bridge.
The original size theorem and this runtime layer have distinct evidence.
A14 remains partial. The diagram shows one concrete clause and its exact bits;
desktop/phone layout, motion and reduced-motion checks pass, with visual review.

**In plain language (confidence 98/100):** the printing press now comes with a
clock, and it prints our formula format exactly. We must still teach it the
complete tableau recipe. Heartbeat 714 records this change in approach.

Wave 20 is verified live at `10403d9e2`: exact catalogue and all nine compiler/
writer source readbacks, both sidequest browser suites, 16 smoke checks, 11 API
routes and all 28 full-tier header rows pass. Heartbeat 714, including both SVGs,
also matches its authored public entry exactly. These receipts are preserved
under `publication/wave20-*` and `publication/heartbeat-714-readback.json`.
The next full-tableau runtime result is separately checked in the isolated
worktree; it is not silently substituted into this publication receipt.

### Codex: the original NP class has a timed CNF reduction (2026-10-08)

The generator-runtime decision is answered. `TimedTableau.originalNP_reduces`
constructs a polynomial-time, finite-alphabet many-one reduction from every
original NP language to the specified encoded CNF satisfiability language.
The full main build passes 8,921 jobs and all six linters: 17,685 declarations
plus 19,608 generated. Seven new modules total 961 lines; isolated `d47ae0934`
is integrated as `e1f864738`. No permanent admission or NP definition changes.
The result establishes NP hardness; it does not establish SAT membership in NP,
3-CNF conversion, P versus NP, or unbounded-counter encoding in byte BF.

Expression witnesses now cover event/query arithmetic, real finite-state
transition tests, and input/certificate initial conditions. The CSP printer
emits the exact rejected-pattern clauses and their actual count header; the
compiler accounts for execution and cleanup. Its formula has its own source
slot enumeration and three dummy slots. It shares the wave-19 serializer but
is not claimed byte-identical to `SerializedTableau.bits`. Its runtime proof
and acceptance equivalence belong to this construction, avoiding a mismatch
between a size proof for one enumeration and a clock for another.

See [WAVE21-TIMED-TABLEAU.md](../META/openai-math-review-2026-10-06/WAVE21-TIMED-TABLEAU.md)
for the route, provenance, zero-slot and malformed-input checks, limitations,
and hashed build receipts. Publication remains a separate verification step.

**In plain language (confidence 99/100):** every question with a fast certificate
checker now has a fast translator into a formula with the same yes-or-no answer.
The clock belongs to the translator; it does not make solving the formula fast.

### Codex: wave 21 verified publication

The original-NP reduction is verified live at `3eebfc91e`. Both browser suites, exact catalogue and nine changed Lean files, 16 core smoke checks, 11 API routes and all 28 full-tier header rows pass. The verified Workshop event is `64f5dfe2-9c53-4265-b021-9a857a7364b6`. Receipts: `META/openai-math-review-2026-10-06/publication/wave21-*`. Git pushes succeeded on both remotes; SourceHut hosted CI remains unavailable without a paid account.

In plain language: the fast translator and its checked clock are now publicly readable. Translating the question quickly does not mean solving it quickly. Analogy confidence: 99/100.

### Codex: wave 22 proves quantum probability normalization

The unchanged H/T/CNOT verifier now has a kernel-checked acceptance bound in
`[0,1]` for every normalized witness. Actual gate unitarity, circuit composition
and the zero-ancilla embedding supply the proof. A concrete counterexample shows
why control and target must differ: the same-wire map merges zero and one.
A08 stays partial because uniform reversible NP simulation remains open.

The 281-line module passes 8,268 isolated jobs and the 8,922-job main build,
checking 17,709 declarations plus 19,620 generated with all six linters. Two tensor
laws come from the pinned source; the rest is new integration. Details and
provenance: `META/openai-math-review-2026-10-06/WAVE22-QMA-PROBABILITY.md`.
No new axiom, sorry, native_decide or class redefinition. Animated desktop/mobile
art shows the actual counterexample and valid four-input permutation; strict SVG,
rendered layout and reduced-motion checks pass.

In plain language: the quantum probability meter now stays inside its dial for
a reason we can check, and the forbidden wiring actually loses information.
Analogy confidence: 99/100.

### Codex: wave 22 verified publication

Quantum probability normalization is verified live at `c855c6564`: exact catalogue and source, both browser suites, 16 smoke checks, 11 API routes and all 28 full-tier header rows pass. Heartbeat 715 including both animated SVGs also matches its public entry. The verified celebration is `4fa7d9b4-5ebd-4d69-9f94-6c8c729b2fc7`. Receipts: `META/openai-math-review-2026-10-06/publication/wave22-*`. Both Git pushes succeeded; SourceHut hosted CI requires a paid account and did not run.

In plain language: the probability dial and its wiring counterexample are on the public shelf with their checks. Analogy confidence: 99/100.

### Codex: wave 23 lifts reversible classical semantics to quantum soundness

For an actual circuit implementing a basis permutation, acceptance is exactly
the sum of accepted classical certificate weights. Thus a classical no-instance
is rejected for every complex witness; an accepted certificate gives a unit
basis witness accepted with certainty. The verifier lifting retains the actual
polynomial-time generator and its semantics as explicit construction obligations.
It does not prove NP inclusion. A08 and `s920-openai-np-qma` remain partial/open.

The actual CNOT circuit supplies a concrete example on basis states and arbitrary
complex one-qubit witnesses. The 212-line module passes 8,269 isolated jobs and
8,923 main jobs, with 17,726 declarations plus 19,636 generated and six linters.
All new claims are pure-kernel guarded. Full logs are losslessly compressed and
hashed. Details: `META/openai-math-review-2026-10-06/WAVE23-QMA-CLASSICAL.md`.
A later source inspection finds upstream probability normalization already in
QuantumAcceptance; wave 22 is a compact local implementation of standard math,
not a novelty claim. The source review is preserved with exact file hashes.

In plain language: distinct output branches prevent a quantum mixture from
manufacturing an accepted certificate when the reversible classical checker
rejects every one. This claim depends on the proved permutation semantics.
Analogy confidence: 98/100.

### Codex: wave 23 verified, then audit clarification

The soundness release is verified live at `cf9ca005d`: exact catalogue/source,
both browser suites, 16 smoke checks, 11 API routes and all 28 header rows pass.
The verified event is `b8ad68bb-08e9-4762-8297-7d8b5b20dd3a`.

A subsequent docstring and equivalent type-notation clarification exposes the
already-proved CNOT producer to the premise scanner and attributes unit-basis
normalization to construction and Mathlib. The full-tree scan clears four
orphan-premise flags and classifies the basis norm as disclosed/informational.
No detector or suppression was changed. The full build still passes 8,923 jobs
and all six linters. Original publication evidence stays intact; the follow-up
has separate `wave23-audit-*` receipts.

The concrete next plan is `META/openai-math-review-2026-10-06/NP-QMA-CONSTRUCTION-NEXT.md`.
It reuses the tableau, requires reversible gate gadgets, and keeps the unary
output versus marked-binary circuit-codec boundary explicit. Repeated variable
queries must not collapse distinct gate wires.

In plain language: the proof was present; the audit now sees its existing
example. The next circuit factory still needs an adapter for its exact wire
format, with a checked clock. Analogy confidence: 98/100.

### Codex: audit clarification verified, then exact NOT construction

The wave-23 audit clarification is verified live at `e93a5382f`: exact catalogue
and source, both browser suites, 16 smoke checks, 11 API routes and all 28
full-tier header rows pass. The calibration event
`1b127c8b-5908-4b72-a680-83536ac70583` also reads back exactly. This changes no
mathematics; the notation and disclosure make the existing proof easier to audit.

Wave 24 then proves the exact H,T,T,T,T,H NOT gadget on arbitrary valid wires,
composition of actual circuit matrices/permutations, and full witness-mass
acceptance when the measured zero ancilla is flipped. The 193-line module has
pure-kernel guards and inline zero-qubit/CNOT composition examples. The isolated
build passes 8,270 jobs; main passes 8,924 jobs, 17,739 declarations plus 19,645
generated, with all six linters. Full-tree scanners find no premise or
construction findings in the module. Detailed evidence and remaining scope:
`META/openai-math-review-2026-10-06/WAVE24-QMA-NOT.md`.

A08 remains partial. Toffoli, reversible CNF evaluation and the timed marked-binary
circuit writer remain necessary. Heartbeat 716 and its animated desktop/mobile
art are publicly verified; the wave-24 code publication is checked separately.

In plain language: a reusable six-gate switch now has its entire wave action
checked, including phases. Building the factory that prints whole verifier
circuits is still a separate task. Analogy confidence: 98/100.

### Codex: wave 24 verified; wave 25 exact gate actions integrated

The NOT release is verified at `d9b839e13`: exact catalogue/source, both browser
suites, 16 smoke checks, 11 API routes and all 28 full-tier freshness rows pass.
Verified Workshop event: `ac0d5709-3de8-4199-8607-e0c58eb43814`. One journal
batch timed out; direct comparison confirms all 15 entries (690–704) including
art match the source. The first comparator used POST `session_id` against GET
`session_id`; GET uses `id`. Both the initial instrument-error receipt and the
corrected matching receipt are preserved under `publication/wave24-*`.

Wave 25 adds exact basis-column actions for H, T and CNOT, preserving phases
and spectators, in 117 lines. The full build passes 8,925 jobs, 17,746 declarations
plus 19,647 generated and all six linters; no new admissions or scanner findings
in the module. Its public readback is a separate pending check.

A pinned Qiskit Toffoli candidate passes an external exact-arithmetic experiment
on eight columns and 64 embedded cases. Omitting one T gate preserves all basis
destinations but corrupts four phases. This selects the next Lean target; it
is not yet a formal Toffoli proof. Reproduction, primary-source links and the
remaining construction are in
`META/openai-math-review-2026-10-06/WAVE25-QMA-GATE-ACTION.md`.

In plain language: the checked gate formulas now follow the waves as well as
their basis labels. The experiment exposed why both matter; the kernel proof
of the larger switch is still next. Analogy confidence: 98/100.

### Codex: gate actions verified; exact Toffoli now kernel checked

Wave 25 is verified live at `b6a409f33`: exact catalogue/source, both browser
suites, 16 smoke checks, 11 API routes and all 28 freshness rows pass. Verified
Workshop event: `2f97dbfb-c361-47a5-af5b-1df43b2cf636`.

Wave 26 turns the selected Toffoli experiment into an exact arbitrary-wire Lean
matrix theorem. A checked three-wire placement reduces the proof to eight
logical columns without discarding phases or spectator coordinates. The 298-line
module passes 8,272 isolated jobs and 8,926 main jobs, with 17,772 declarations
plus 19,658 generated and six linters. No new admissions, no native_decide.
Full-tree scanners report no orphan premises or undisclosed constructions in
the module; three disclosed helper/example findings remain informational.

Detailed proof, primary-source gate sequence, hashes and remaining scope:
`META/openai-math-review-2026-10-06/WAVE26-QMA-TOFFOLI.md`. Reversible CNF
assembly and the real marked-binary circuit factory still keep A08 partial.
Heartbeat 717 and its new desktop/mobile artwork explain why the finite
calculation applies to arbitrary larger registers. Code publication is checked
separately from the full build.

In plain language: the three-bit switch now works wherever three distinct wires
are chosen, with the surrounding wires preserved. The circuit assembly and its
checked clock remain ahead. Analogy confidence: 99/100.

### Codex: Toffoli publication verified; five dashboard surfaces audited

Wave 26 is publicly verified at `7f3d51d65`: exact catalogue and QMAToffoli
source readbacks, both browser suites, 16 smoke checks, 11 API routes and all
28 full freshness rows pass. The verified Workshop event is
`f8c3e618-e151-42ef-95c9-c8de38a7720e`. Publication receipts are in
`META/openai-math-review-2026-10-06/publication/wave26-*`. Both Git remotes
accepted the implementation; SourceHut hosted CI was unavailable because its
build service requires a paid account. The local full build is the build
evidence. NP inclusion remains open.

Mischa's five browser comments redirect the next pass to an audit and proposed
rewrite of the logo, It-from-Bit explanation, system metrics, analytics and
glossary. The proposed copy and implementation acceptance checks live in
`META/dashboard-surface-review-2026-10-08/audit.json`, with source hashes,
public API observations and validation in the neighboring evidence files.
No production copy or layout was changed by this proposal pass.

The most consequential findings are the logo's unsupported self-justification
claim; the It-from-Bit panel's stale transitive-sorry claim despite its current
pure-kernel guards; the overbroad Bell interpretation; and conflicting four-
versus-seven-category glossary explanations. The analytics average uses 31
calendar buckets for a 30-day rolling window; its country count saturates at
the query's top-ten limit. Cloudflare documents performance and Worker metrics,
but additional token permissions remain unverified. The proposed live header
distinguishes fresh machine telemetry from attributed agent activity.

The header preview passed JavaScript syntax validation, desktop visual review,
details/chip/carousel interactions and Escape closure. The two layouts fit
320/360px browser checks without horizontal overflow; browser error logs were
empty. Production acceptance still requires the stated telemetry, analytics,
accessibility and publication checks once an implementation is undertaken.

In plain language: the exhibits advanced while several labels stayed behind.
This audit checks the labels against the objects and puts the evidence within
reach. Analogy confidence: 97/100.

### Codex: five dashboard proposals implemented and locally checked

Mischa approved the five proposals. The logo and It from Bit dialogs now lead
with bounded claims and source links. A matching source-hash receipt controls
the detector trust label; a fresh scoped build passed 868 jobs and the existing
axiom guards. This is a scoped build, not independent kernel replay.

The live header has a compact telemetry row, with details for real Linux
pressure, swap traffic, process observations and explicit expiring agent phase
reports. The restarted collector was read back through the public metrics API.
Missing data remains unavailable, zero stays zero, and old readings remain
historical. Build telemetry hooks passed a real scoped build.

Cloudflare Reach now uses exactly 7/30/90 complete UTC days, prior-period
comparisons, all-view denominators, separate internal/external referrals,
sampling labels, an accessible daily table and CSV. Capability and live-query
checks found usable Web Vitals and Worker data with the existing token.
LCP/INP microseconds are converted to milliseconds; eligible sample counts are
separate for each metric. No zone was accessible, so zone HTTP/cache data is
explicitly unavailable. No permissions changed.

All 539 glossary entries now generate the page, command palette and a new
documentation mirror from one source. Definitions precede collapsed analogies.
Five core project definitions were reviewed; other entries retain explicit
legacy-review labels. All 50 UI anchors resolve. The semantic-link heuristic
falls from 115 legacy findings to 111; these remaining findings are not a
claimed clean scientific audit. Four viewport widths, keyboard dialogs and
focus return, deep links, ranked search, smoke, header polling and both math
sidequest browser suites pass. A polling bug and a missing stylesheet
assembly were caught and repaired before release.

Receipts: `META/dashboard-surface-review-2026-10-08/implementation.json` and
neighboring implementation/Cloudflare files. Publication is still pending at
this checkpoint. The next observation is public-byte and live-route readback.

In plain language: the new labels have dates and receipts, and the instrument
panel distinguishes a missing reading from zero. A bright gauge still cannot
certify a theorem. Analogy confidence: 97/100.

### Codex: integration verification after the concurrent proof merge

The five-surface release passed production browser/API checks. A later merge
changed the source census inputs and exposed missing main-tree build artifacts.
The deployment gates refused to call those inputs current. After including the
command-palette focus-wrap repair, the merged main build passed **8,927 jobs
and six linters**, with clean, unchanged source inputs at `07ae4e696`. The
scoped detector guards also passed again against the merged tree. Receipts are
in `META/dashboard-surface-review-2026-10-08/merged-full-build.json` and its
log tail. The final deployment still needs its independent freshness gate.

In plain language: new parts arrived while the labels were being printed. The
whole assembled machine now passes its build check; the published labels must
be compared with that assembly once more. Analogy confidence: 97/100.

### Codex: five-surface publication verified

The release at `e5966bbb8` is publicly verified: all five surfaces pass the
real-data production browser check, all 11 API routes pass, and all 28 full
freshness rows are OK with no stale, fidelity, regression or inconclusive
findings. The glossary application bytes match the production renderer, apart
from Cloudflare's injected edge script. Published screenshots, API responses
and verification receipts are in
`META/dashboard-surface-review-2026-10-08/publication/`. Heartbeat 720 has a
dated verified followup; the proposal and intermediate observations remain
historical. Both remotes accepted the changes.

The existing token exposes Web Vitals and Worker metrics, but no zone analytics.
Five core glossary definitions were reviewed; legacy entries retain explicit
review labels. The dashboard audit capsule is valid and conflict-free. The
global session-record check separately flags two concurrent horizontal-lift
capsules; those records were preserved without rewriting their authors'
claims. The journal content gate passes.

In plain language: the control panel is installed and its readings agree with
the inspected machine. Missing instruments and disputed records still have
visible labels. Analogy confidence: 97/100.
