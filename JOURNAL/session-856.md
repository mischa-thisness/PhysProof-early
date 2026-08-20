# Session 856 — 2026-08-19

**Auto-generated:** no

**Two seats.** This session ran with a second Claude session
(`quantum-darwinism-coarse-graining-cas`) working the Quantum Darwinism /
CAS arc in the same tree. Of the 18 commits between `f70e7e2d7` and the
close, **11 are theirs** (Bricks A–G: `ClassicalBroadcast`,
`BroadcastCircuit`, the Shannon bridge, `/darwinism`, the CAS memo) and
**7 are mine**. This journal covers mine; theirs is recorded in heartbeat
578, which is also theirs. Two attribution errors I made across that
boundary are recorded below and corrected in `95e32e4d1`.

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
