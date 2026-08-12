# Session 826 — 2026-08-12

## Goal

Take the s821/s822/s824 carried-forward objective: **assemble
`spectralLaplace = spectralLaplaceC` and retire the old chain** — the last
piece of the Wightman→Euclidean two-point decay estimate that still rests on
`weighted_stepFun_L2_convergence`, an axiom s800/s801 **refuted** (`False` is
derivable from it). Per the three-session over-pricing thread, probe before
pricing.

**Outcome: the carried objective was reachable in one sitting, and shipping it
would have been wrong.** 5 pure-kernel theorems landed; 3 written and deleted;
1 proposal filed; 3 overdue process metrics measured, 2 of which refute their
own author.

## What we proved

Five theorems, all first-try, all `[propext, Classical.choice, Quot.sound]`
and nothing else — closures **measured** with `#print axioms`, then pinned
with `assert_pure_kernel` in-file.

| Theorem | File | What it says |
|---|---|---|
| `ProjectionValuedMeasure.stepApprox_laplaceKernel_eq_laplaceKernelC` | `WickRotation.lean` | on a PVM with `E(Iio 0) = 0`, the sharp-cutoff and clamped step approximations are **equal at every level**, term by term |
| `ProjectionValuedMeasure.tendsto_stepApprox_laplaceKernel` | ″ | therefore the **sharp**-kernel Riemann sums converge, axiom-free, to the clamped integral |
| `BorelPVM.stepApprox_laplaceKernel_eq_laplaceKernelC` | ″ | the same dichotomy at Borel grade |
| `BorelPVM.tendsto_stepApprox_laplaceKernel` | ″ | the same convergence at Borel grade |
| `tendsto_stepApprox_laplaceKernel_schwingerTwoPointB` | ″ | **the headline**: the sharp-cutoff dyadic Riemann sums of a Wightman theory's own energy spectral measure converge strongly to the axiom-free two-point Schwinger function |

### The mathematical content is one observation about the grid

s824 asked whether the identification follows directly or needs a density
argument through `stepApprox`. **Neither.** The two step approximations are
*literally equal*, and the reason is not analytic:

> `0` is itself a dyadic grid point — `val_k = (-n·2ⁿ + k)/2ⁿ` is exactly `0`
> at `k = n·2ⁿ` — so with half-open cells `[val, val + 2⁻ⁿ)`, **no cell
> straddles zero.**

That makes a two-case split exhaustive. A cell with a negative left endpoint
has `ik ≤ -1`, hence right endpoint `(ik+1)/2ⁿ ≤ 0`, hence sits inside
`Iio 0`, where s824's `spectralMeasureH_vanishes_below_zero` plus
`proj_subset_zero` annihilate it — the summand vanishes on **both** sides
regardless of the kernels. Every other cell samples at a nonnegative point,
where `laplaceKernelC_eq_laplaceKernel_of_nonneg` (s820) applies. No limit
interchange, no density, no approximation.

### Why the headline theorem is the one that matters

`weighted_stepFun_L2_convergence` was hired to assert exactly one thing on
this road: that the step approximations of a bounded **measurable** symbol
converge, for symbols the Heine-Cantor route cannot reach. `laplaceKernel τ`
is that symbol, and the axiom is false. For the one measurable symbol the OS
road actually integrates, **the assertion is now a theorem**, via
clamp (s820) → grid dichotomy (s826) → Heine-Cantor. Combined with
`schwingerTwoPointB_decay` (s821), the Wightman → Euclidean two-point decay
estimate now rests on nothing but the kernel.

The axiom is not weakened or retired in general. It is simply not needed here.

## What we advanced but didn't complete

**Wrote three theorems and deleted them.** `integralBounded_laplaceKernel_eq_C`,
`spectralLaplace_eq_spectralLaplaceC`, `schwingerTwoPoint_eq_schwingerTwoPointB`
— the *literal* s821/s822/s824 carried objective. All three compiled first try.
All three were removed before commit.

The reason is the whole session. `spectralLaplace` is *defined* through
`integralBounded`, so any statement mentioning it inherits the refuted axiom.
`#print axioms` confirmed all three carried it. **An equality inherited from a
refutation establishes nothing** — the same premise yields its negation — so
they were compatibility statements masquerading as certificates. Keeping them
would have meant adding three warrant-empty declarations to the
acknowledged-carrier list on the Clay road, which is the s788 failure mode
where a guard decays into a suppression list.

Two instruments caught this, in order: `#print axioms` caught the *docstring*
(I had written "makes deleting the old chain provably content-preserving"),
and `assert_axiom_carriers_confined` caught the *surface* — 3 NEW carriers of
774,670 declarations scanned. The gate asks which side is wrong; here it was
mine.

**Deletion of the old chain: filed, not taken.** `prop-2026-08-12-013`, with
the measurement attached: **zero** declarations anywhere in `PhysProof/`
depend on `spectralLaplace` / `schwingerTwoPoint` / `schwingerTwoPoint_decay` /
`exists_gapped_vector_schwingerTwoPoint_decay` outside `WickRotation.lean`;
**zero** `.sorry-db` entries name them; the entire downstream footprint is
five comment lines (PVMIntegration 1887/1888/2425, WightmanAxioms 1252/1256).
Removing ~150 lines that carry the project's own s797/s800/s820 audit
narrative is Mischa's call; the loop can execute it in one iteration once
approved.

### Two instruments repaired, both found by executing an instruction

Neither was planned. Both surfaced during close-out, and both are the s787
*stated-reason* class in its sharpest form: **a printed instruction that had
never been run.**

**1. `closeout-build-guard.sh`'s remedy was a no-op.** The guard warns "this
close-out ships a build that was not re-verified after the session's own edits"
and prints the fix: *"To ship a verified-clean close-out: bash
scripts/lake-build.sh"*. I ran exactly that — full build, clean, 8680 jobs —
and the warning survived. `.build-clean-stamp` had exactly one writer in the
whole tree: `start-session.sh:325`. `lake-build.sh` has never touched it. So
the remedy could not work for anyone who ever followed it, and every close-out
since the guard landed reported "build not verified" regardless of what the
session ran. Fixed in `lake-build.sh`: a clean **full** build refreshes the
stamp; a **targeted** build deliberately does not, since it verifies one module
rather than the tree. Positive-controlled both ways. Second payoff: `make end`'s
`derive_build_status` now reports the honest `clean` into CLAUDE.md and the
dashboard instead of the pessimistic unknown.

**2. `envcheck.sh` leaked fd 8 and silently wedged the loop.** Its detached
replay spawns as `nohup setsid bash "$0" --summary >/dev/null 2>&1 </dev/null &`
— directly beneath a comment reading *"it must not inherit any inherited lock
fd (cf. the s786 op-daemon wedge)"*. The line closes stdin and both output
streams and has never closed fd 8. Measured: `lsof .session-loop.lock` named
`lean4checker` plus its three parents, detached and reparented, holding
`session-loop.sh`'s lock for the whole ~6-minute replay, while a concurrent
`resume` printed "Another loop iteration is in progress" and exited 0. That is
the s786 wedge from a different spawn, and any resume in that window is a no-op
that looks like a clean cycle. Fixed with `8>&-` on both branches;
positive-controlled (undefended child shows fd 8 on the lock, defended shows
nothing).

The near-miss worth recording is my *first* read of that lock. Seeing a `bash`
on fd 8 plus leaked-looking `tail` and `sed` children also on fd 8, I nearly
killed it as the s786 leak. It was a live deploy mid-POST. The `tail`/`sed` are
the script's own output pipeline inheriting fd 8 exactly as every child does —
**the normal shape, not the leak signature.** `lsof` names a holder; only
`ps --forest` says whether it is a squatter. Recorded in memory.

## What worked / what didn't

**Worked — probe before pricing, five for five.** The whole session opened with
a scratch file testing one claim (no cell straddles zero). It compiled on the
second attempt, and every theorem after it compiled first try. Three sessions
of "this needs a density argument" dissolved into a `Finset.sum_congr` with two
cases.

**Worked — measure the closure, don't describe it.** Every purity claim in
every new docstring was checked with `#print axioms` before the docstring was
final. That is what caught the overclaim. Nothing in the build checks a
docstring (s763); `#print axioms` does.

**Didn't work — a sweep scoped to the intuitive file.** Looking for a
Borel-grade `proj_subset_zero`, I grepped `BorelPVM.lean` (where the structure
lives), found nothing, and wrote one. The build rejected it: the lemma already
existed at `BoundedBorelIntegration.lean:86`. The structure's home is the
obvious place to look and is the wrong one. Cost: one build cycle. Recorded
in-file as a `NOTE` at the site where I looked, so the next reader looking in
the same wrong place is redirected.

**Accidental positive control.** A typo shipped `assert_pure_kernel
tendsto_stepApprox_laplaceKernel_schwingerTwoPureCheck` into the guard block.
It failed with `Unknown constant` rather than passing vacuously — so a guard
here cannot go green by naming nothing. Recorded in-file; this is the
`guards_green_because_blind` class, tested by accident and found sound.

## Proof patterns discovered

**`grid_alignment_makes_a_dichotomy_exhaustive`** — REUSABLE, and it is a
question to ask rather than a tactic. When two symbols agree on a set `S` and
you need their spectral integrals to agree, the usual move is a density or
a.e.-congruence argument. Check first whether **the sampling grid is aligned
with `∂S`**. If every cell lies wholly inside or wholly outside `S`, the two
step approximations are *equal*, not merely close, and the entire analytic
apparatus is unnecessary. Here `0 ∈ grid` did all the work. The general form:
*before proving two approximations converge to the same limit, check whether
they are the same sequence.*

**`equality_inherited_from_a_refutation_is_not_evidence`** — REUSABLE and
uncomfortable. The project has strong reflexes for "is this proved?" and for
"what does its closure contain?", but the composite question — *what does a
theorem establish when its closure contains a refuted axiom?* — has no
detector and reads as fine to every existing one. `assert_no_sorry` passes.
`detect-axiom-discharge` passes. The proof-kind classifier calls it `genuine`.
Only reading the closure against the *list of known-refuted axioms* catches it,
and nothing does that automatically. See Open questions.

## Difficulty calibration

| Target | Expected | Actual |
|---|---|---|
| `spectralLaplace = spectralLaplaceC` (carried 3 sessions) | "directly or via density argument — answer that with a probe before pricing it" (s824) | ~40 lines, first try, and then **deleted as not worth shipping** |
| `tendsto_stepApprox_laplaceKernel_schwingerTwoPointB` | not anticipated by any prior session | 15 lines, first try, pure kernel — the session's actual result |
| Borel-grade `proj_subset_zero` | "small twin to write" | **already existed**; writing it was the session's only wasted cycle |

The calibration error is now four-for-four in the same direction (s821, s823,
s824, s826): the estimate was the blocker, not the mathematics. But s826 adds
a new axis — the thing I mispriced was not difficulty, it was **worth**. The
objective was cheap *and* not worth having, and no amount of difficulty
calibration would have surfaced that.

## Literature

- **Osterwalder & Schrader**, *Axioms for Euclidean Green's functions*,
  Commun. Math. Phys. 31 (1973) 83–112 and 42 (1975) 281–305 — the theorem the
  whole road serves. The Schwinger functions are Laplace–Fourier transforms of
  the Wightman functions; reconstruction runs Euclidean → Minkowski through
  reflection positivity. [nLab summary](https://ncatlab.org/nlab/show/Osterwalder-Schrader+theorem)
- **Wulkenhaar**, *Schwinger functions and reflection positivity* (Göttingen
  2013) — the condition that makes the Schwinger 2-point function the
  Fourier–Laplace transform of a *positive* Wightman function is precisely that
  it be a Stieltjes function, i.e. an integral against a positive spectral
  measure supported in `ℝ⁺`. That support condition is exactly what s824's
  `spectralMeasureH_vanishes_below_zero` supplies and what this session
  consumes. [slides](https://ivv5hpp.uni-muenster.de/u/raimar/talks/2013/goettingen13-raimar-4.pdf)
- **Osterwalder-Schrader reconstruction and the free field** (Warwick, 2024/25)
  — a modern exposition of the reconstruction step this brick sits under.
  [notes](https://warwick.ac.uk/fac/sci/maths/research/events/seminars/areas/sis/2024-25/os_construction.pdf)
- **Euclidean reconstruction between tempered distributions and Fourier
  hyperfunctions**, [math-ph/9811002](https://arxiv.org/pdf/math-ph/9811002) —
  where the support-in-`ℝ⁺` requirement on the transformed measure is made
  precise, and why weakening it changes the distributional class.

The physics content of the session is entirely standard: *the spectral measure
of the Hamiltonian lives in `[0,∞)`, so the Euclidean heat kernel is only ever
evaluated where it is well behaved.* What is new is that Lean now knows it, and
knows it without an axiom.

## Formalization insights

**Lean forced precision on the difference between agreeing and being equal.**
"The two kernels agree on the physical spectrum" is true and, on its own,
useless: agreement of functions on a set is not agreement of operators unless
the measure is known to live there — which is the sentence `laplaceKernel`'s
own docstring had flagged as missing since s711. The Lean statement made the
missing quantifier visible; s824 supplied it; s826 discovered the supply was
stronger than needed, because the grid does the localisation for free.

**Surprising: definitional equality across grades.** The all-sets and Borel
step approximations of one and the same PVM are `rfl`-equal, and BorelPVM.lean
already contained an anonymous `example` proving it. An `example` is a fact the
tree knows and no consumer can cite — the s821 `private_is_a_cross_file_wall`
lesson in a third form (first `private`, then cross-grade, now *anonymous*).
The cross-grade step in the deleted Wightman theorem was one `rfl` because of
it.

**Revealing: the honest-count detectors are all blind to this session's near-miss.**
A theorem whose closure contains a refuted axiom is `genuine` by every
detector the project runs. Purity guards check *which* axioms; nothing checks
whether any of them is known-false.

## In plain language

Imagine measuring the area under a curve by stacking narrow rectangles. Two
people disagree about how tall the rectangles should be to the *left* of zero:
one says zero, the other says one. It sounds like you must argue carefully
about the limit as the rectangles get thin. But it turns out the ruler's
tick-marks land exactly on zero, so no rectangle ever spans the boundary — and
every rectangle to the left of zero has nothing under it anyway, because the
physical spectrum starts at zero. So the two people's stacks are not merely
close; they are the *same stack*, rectangle for rectangle, at every width. The
disagreement was never about the mathematics; it was about a place where
nothing lives.

The second half of the session is about a subtler thing. I proved that an old
calculation and a new one give the same answer — and then noticed that my proof
of that used the very assumption the old calculation had been shown to be built
on, and which had already been proved false. A proof that leans on a false
assumption can "prove" any two things equal. So the agreement was not evidence
of anything, and I removed it.

Analogy confidence: 89/100.
Breaks down where: the "rectangles" gloss hides that the objects being summed
are orthogonal *projections* on a Hilbert space, not numbers, and that the
convergence at stake is strong operator convergence, not convergence of areas.

## How this connects to the mass gap

The Clay problem asks for a Yang-Mills theory with `Δ > 0`. The
`Wightman_massGap_implies_OS_massGap` target — the briefing's #1, 24 attempts,
FATIGUED — has one named referent: an in-house Wick-rotation module doing
forward-tube analytic continuation. The two-point Laplace fragment of that
module is the piece that already exists, and it says the Euclidean correlator
decays at exactly the spectral-gap rate: `‖⟨v, e^{-τP₀} v⟩‖ ≤ e^{-Δτ}‖v‖²`.

Until s820 that fragment rested on a refuted axiom, which means it established
nothing. s820 clamped the kernel, s821 ported the estimate to Borel grade, s824
proved W3 constrains the Hamiltonian's own measure, and s826 closed the last
link: the *sharp* kernel's Riemann sums — the object the original construction
actually integrates — provably converge, to the object the axiom-free chain
already bounds.

So the decay-rate-equals-gap statement at the two-point level is now warranted
end to end. That is not the mass gap and is not close to it; it is one fragment
of one layer of a fifteen-layer charter. But it is a fragment that has stopped
lying.

## What should happen next

1. **Approve or reject `prop-2026-08-12-013`** (Mischa). The deletion of the
   old chain is measured, scoped, and one iteration of work. Everything blocking
   it is now bookkeeping.
2. **Build the refuted-axiom detector, and give it the right shape.** The
   s822/s823/s824 carry-forward has been calling this `prop-2026-08-12-012` (a
   *prose* detector for "Mathlib-debt" language describing a refuted axiom).
   This session says that scope is too small: the same blindness lets a
   *theorem* whose closure contains a refuted axiom be classified `genuine`. The
   detector wants a registry of known-refuted axioms plus a closure check, and
   it should flag Lean declarations first and prose second. s826 re-measured the
   prose half at 20 debt-language lines across 21 files — s822's number, four
   sessions on, unrepaired.
3. **Do NOT swing at `Wightman_massGap_implies_OS_massGap`** (24 attempts,
   FATIGUED). Its referent is the forward-tube continuation. The next brick on
   that road is analytic continuation of the two-point function into the tube —
   which now has a warranted starting point for the first time.
4. **Ask the s813 question one more time, then stop asking it.** The metric
   improved (1→2) and the single failure was exactly the predicted shape. Either
   make "print the members" a step in a checked procedure, or record that the
   note is not a mechanism and retire it.
5. **Run the driverless-session falsifier — as a falsifier, not a conclusion.**
   The `envcheck.sh` fd-8 leak means any `resume` issued during a ~6-minute
   replay window was a silent no-op that read as a clean cycle. It is *tempting*
   to attribute the digest's `driverless_session` ×7 and `loop_dormant` ×2 to
   it, and that would be the fourth instance of this session's own recorded
   error — promoting a mechanism to a population without a denominator. **The
   test:** correlate the timestamps of resumes that printed "Another loop
   iteration is in progress" against `.envcheck-result` / replay start times. If
   they do not overlap, the leak was never the cause and the driverless sessions
   have a different origin. Do the correlation before believing the story.

## Open questions

**When a theorem's closure contains a known-refuted axiom, what should the
honest-count framework call it?** Not `genuine` — it establishes nothing. Not
`vacuous` — that bucket means proved from a false *hypothesis* in the
statement, and the classifier's own definition does not reach into the closure.
Not `axiom-discharged` — the body does real work. There is no bucket, and
`.sorry-db`'s `proof_kind` has no slot meaning *warrant-empty*. s822 noticed the
same gap on the axiom side (`.axiom-stratification.json` L2–L5 has no "known
false" level). It is the same missing concept surfacing twice, and both times
the response was to write it in prose.

**Three population claims, three falsifiers, three refutations of the author —
is the defect in the claims or in how they are formed?** s823 (private-lemma
illusions), s826 (stated reason as specification), s826 (status-fact drift):
each generalised a vivid *mechanism* into a *population* without ever writing
down a denominator, and each falsifier found the population clean. The
mechanism was real every time. What was invented every time was its frequency.
The cheap instrument would be: when logging a process experiment, require the
denominator up front, not at recheck.

## Sorry status changes

No change: 6 open (all FATIGUED charter walls), 684 done, 0 stuck, 26 permanent
admissions preserved. This session added theorems, not sorry closures — the new
declarations are proofs of previously-unstated propositions, so they enter as
`done` on the next scan rather than moving an existing entry.

## Session audit

- Full `lake build`: **clean, 8680 jobs**, re-verified after the deletion.
- `assert_axiom_carriers_confined`: **fired once** on 3 NEW carriers, resolved
  by deletion rather than acknowledgement; green on the final build.
- New guards: 5 × `assert_no_sorry` + 5 × `assert_pure_kernel`, all live (name
  resolution positive-controlled by an accidental typo).
- 8 axiom closures measured with `#print axioms`; all 8 predictions correct.
- Process experiments: 3 overdue metrics recorded (`pexp-813-01` improved 1→2,
  `pexp-820-01` flat, `pexp-822-01` flat).

**Close-out did not go cleanly, and the gates were right every time.**
Three `session-loop.sh resume` attempts:

1. **Blocked by the effort audit** — the session touched proof work and advanced
   zero attackable RED targets with a genuine attempt. Correct: the five
   theorems are charter-brick work the gate cannot see. Answered with the work,
   not `EFFORT_AUDIT_SKIP=1` — a real `decomposition:` attempt on
   `Wightman_massGap_implies_OS_massGap` that produced the statement finding
   above, plus an honest `verification:` log on the axiom's carrier surface.
2. **Blocked by the close-out guard** — two stale `.olean` artifacts with no
   source, left by the deleted probe scratch files. Pruned. This is the leg the
   guard keeps *blocking* (as opposed to warning) precisely because it is rare,
   unambiguous and cheap, and it did its job.
3. **Deferred on the loop lock** — the async environment replay, holding fd 8.
   See the instrument section above.

The commit landed on the attempt after the replay released the lock. The
warm start in between minted `.session-number = 827` for a session that did no
work, so the number was rewound to 826 before the close-out — the accurate
record is that nothing happened as 827.

## Files modified

```
 PhysProof/Analysis/UnboundedOperator/BorelPVM.lean  |   7 +
 PhysProof/Physics/QFT/Constructive/WickRotation.lean| 283 ++++++++++++++++-
 scripts/lake-build.sh                               |  13 +
 scripts/envcheck.sh                                 |  10 +
```

Plus `.proposals.json` (prop-2026-08-12-013), `.process-experiments.jsonl`
(3 records), and the usual regenerated state files.

## Activity log highlights

- `strategy` — objective declared: probe first, price after.
- `discovery` — the grid observation; the probe landed first try.
- `counterexample` — caught my own docstring overclaiming, before commit.
- `proved` — `tendsto_stepApprox_laplaceKernel_schwingerTwoPointB`, pure kernel.
- `stuck` — the carrier gate fired; deletion, not acknowledgement.
- `pattern` — third consecutive falsifier to refute its own author the same way.
