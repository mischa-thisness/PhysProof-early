# Session 756 — I ran the falsifier and it did not falsify

**Date:** 2026-07-29 · **Regime:** PROOF · **Active pillar:** riemann
**Build:** clean (no Lean edits) · **Open sorrys:** 8, unchanged

## Goal

Two things, neither of them proof work.

First, recover a cycle: the s755→s756 warm start died mid-flight and had to be
diagnosed before anything else could run.

Second, run the two-names-one-object sweep. It has been scheduled twice
(s754, s755) and never run, and it is **`pexp-754-02`'s own falsifier** — the
experiment says a development with two names for one object accumulates latent
gaps findable *before* they block, and its stated falsifier is "run the grep;
if it surfaces no second instance, the pattern is a one-off."

## What we proved

Nothing in Lean. Two findings and a recovery.

### The cycle recovery, and a monitoring bug of my own

`end-session.sh` completed **fully** — Phase D committed `93416790d`, pushed,
loop state written. `start-session.sh` then died silently inside Wave 2
(build-dependent checks): no stop recorded, no CPU, no `lean`/`lake` process,
`.session-number` already bumped to 756 but `JOURNAL/session-756.md` never
created and the briefing frozen at its old mtime.

Checkpoint-first (s714/s724) said the durable state was **consistent and
nothing lost**, so `end-session.sh` was *not* re-run — that would re-close a
closed session — and only the warm start was. It succeeded, idempotently,
because `start-session.sh` derives its session number from the max journal on
disk rather than from `.session-number`.

The part worth recording is my own error. For about fifteen minutes I reported
the loop as RUNNING when the process was gone, because

```
pgrep -f "session-loop.sh resume"
```

**matches the shell that is running the pgrep** — the pattern appears in that
shell's own command line. The correct check is
`ps -eo args | grep "bash scripts/session-loop.sh"`. A liveness probe that
matches itself always says alive.

### The sweep: three more, none with a bridge

`pexp-754-02` does not falsify.

| pair | where | status |
|---|---|---|
| `positiveTimeHalfSpace` / `positiveHalfSpace` | `ReflectionPositivity.lean:206` / `OsterwalderSchrader.lean:206` | **same set**, no bridge |
| `BFState.current` / `BFStateFast.getCurrent` | `Brainfuck.lean:248` / `Interpreter.lean:359` | reference vs fast interpreter, no soundness bridge |
| `BFState.write` / `BFStateFast.writeCurrent` | `Brainfuck.lean:252` / `Interpreter.lean:364` | same pair, write side |
| `covariantExteriorDerivative` / `covariantDerivative` | `Curvature.lean:561` / `YangMillsClassical.lean:552` | no bridge |

The first is exact and the mechanism is visible in it:

```lean
def positiveTimeHalfSpace : Set (EuclideanSpace ℝ (Fin 4)) :=
  { x | 0 < EuclideanSpace.equiv (Fin 4) ℝ x 0 }

def positiveHalfSpace : Set EuclideanSpace4 :=          -- abbrev for the same type
  { x | x 0 > 0 }
```

Same set, written two ways. **Neither module imports the other.** That is not
incidental — it is *why* the duplication survived. No proof could ever have
mentioned both, so nothing could ever have failed.

### The detector audited itself first

Per `pexp-751-01`. v1 reported **151** pairs and the top 25 were all sibling
families — `W₁`/`W₂`, `f(7)`/`f(4)`, `SU(2)`/`SO(3)` — because it stripped code
spans and digits, which is exactly where sibling families differ. Keeping them,
plus dropping name-stem matches and same-file neighbours within 120 lines, took
151 → **46**, of which **3** survive hand-reading. The other 43 are two
by-design classes: definition-to-`Validation`-Measurement pairs (the
`TestablePrediction` pattern, consistency proof present by construction) and
dual/adjoint family members.

Shipped as `scripts/detect-two-name-objects.py`, **unwired**, as a report.
`prop-2026-07-29-004` asks about bridging or unifying the three.

The parameters, so the next run is comparable: docstring **first sentence**
only; tokens are `[a-z0-9₀-₉]+` of length `> 2` minus a stop list; a definition
enters the pool only with `≥ 4` such tokens (`1282` qualified); pairs reported
at Jaccard `≥ 0.60`; excluded are equal name-stems after stripping trailing
`[_₀-₉0-9]+`, and same-file pairs within `120` lines. `theorem`s are excluded
entirely — they state, they do not name objects.

## What we advanced but didn't complete

**The `lintegral` converse was not attempted.** It is the only thing left
before supersession can be claimed, and this iteration went to the recovery and
the overdue sweep instead. Stated plainly rather than folded into "what's
next": item 1 of s755's list is untouched.

**The three pairs are found, not fixed.** For pair (1) neither module imports
the other, so a bridge theorem needs a module that imports both — a
module-structure decision, which is level 2. Filed rather than executed.

**The legacy `pushforwardPVM` is still wrong, ten sessions running.**

## What worked

- **Checkpoint-first on the dead cycle, before touching anything.** HEAD, origin, loop state, journal-stub presence and briefing mtime — five checks, two minutes, and they said exactly which step to re-run and which to leave alone. The tempting move was to re-run the whole cycle; that would have re-closed a closed session.
- **Running the falsifier even though I expected it to confirm.** An experiment whose falsifier never runs is an assertion with extra steps. It took twenty minutes and produced three findings and a proposal.
- **Auditing the detector before recording its number, for the second consecutive new detector.** 151 → 46 → 3. Recording 151 would have been worse than recording nothing, because it would have looked like a crisis and been noise.
- **Classifying the 43 non-findings instead of discarding them.** Naming the two by-design classes — `TestablePrediction` pairs like `solarLuminosity_W` / `solar_luminosity_measurement` and `sunBekensteinCapacity_bits` / `sun_bekenstein_capacity_measurement`, and dual/adjoint families like `creationComponent` / `annihilationComponent`, `creationH` / `fermionicCreationH`, `DensityOperator.traceLeft` / `DensityOperator.traceRight` — is what makes the number `3` defensible and comparable next run.
- **Reporting the liveness-probe bug rather than quietly fixing my command.** It cost fifteen minutes of a wrong belief about the system's state, and it is the kind of error that produces confidently wrong journals if it is not written down.

## Proof patterns discovered

- **1. A LIVENESS PROBE THAT MATCHES ITS OWN COMMAND LINE ALWAYS REPORTS ALIVE.** `pgrep -f PATTERN` scans full command lines, including the shell executing the pgrep, which contains PATTERN. Any check of the form "is the thing that spawned me still running" must exclude itself — `ps -eo args | grep "[b]ash script"` or an explicit PID. This is a self-reference bug, not a shell-quoting bug, which is why it survives careful quoting.
- **2. DUPLICATION SURVIVES EXACTLY WHERE THE IMPORT GRAPH IS DISCONNECTED.** The mechanism is not carelessness; it is that a proof can only notice two names for one object if some module sees both. So the highest-yield place to look for latent duplicates is between subtrees that never import each other — which is also the hardest place to fix, because the bridge has nowhere to live.
- **3. CLASSIFY THE NON-FINDINGS OR THE FINDING IS NOT A NUMBER.** 46 candidates with 3 real ones is a measurement. 46 candidates is a pile. The two by-design classes (Validation-Measurement pairs, dual/adjoint families) are what let the next run compare.
- **4. AN EXPERIMENT'S FALSIFIER IS WORK, AND SCHEDULING IT IS NOT RUNNING IT.** This one was written down in two consecutive journals and skipped twice in favour of proof work that felt more load-bearing. It was cheap and it paid. The ledger measures process changes; the falsifiers measure the ledger.

## Difficulty calibration

- The cycle recovery: rated unknown, actually easy — reason: checkpoint-first localised it to one step in two minutes, and `start-session.sh` turned out to be idempotent because it reads the max journal on disk rather than `.session-number`.
- The two-names sweep: rated trivial ("a cheap grep", s754 and s755 both), actually medium — reason: the lexical proxy is weak, and getting from 151 raw hits to 3 defensible ones took two detector fixes and a hand-read of 46 pairs.
- `positiveTimeHalfSpace` vs `positiveHalfSpace`: rated unknown, actually confirmed-identical in one read — reason: `EuclideanSpace4` is an `abbrev`, so the types are transparently equal and only the projection idiom differs.
- The `lintegral` converse: rated hard, and **not attempted** — no calibration data, and saying so is better than implying it was deferred on evidence.
- "Do the loop scripts share my `pgrep -f` self-match bug?": rated unknown, actually no — reason: `grep -rn 'pgrep -f' scripts/session-loop.sh scripts/start-daemons.sh` returns nothing; the bug was in my ad-hoc monitoring commands only, not in `scripts/`.
- The `EuclideanSpace4` type check: rated medium (two modules, possibly different types), actually trivial — reason: `OsterwalderSchrader.lean:178` declares it as an `abbrev` for `EuclideanSpace ℝ (Fin 4)`, so the two definitions are over a transparently identical type and only the projection idiom differs.

Prediction from s755 that held: nothing, because s755 predicted this session
would attack the converse and it did not. The session was re-scoped by a
failed cycle and an overdue commitment, and that re-scoping was a choice worth
naming rather than a slip.

## Literature

- **Osterwalder, K. & Schrader, R.** (1973/1975), *Axioms for Euclidean Green's functions*, Commun. Math. Phys. 31 & 42 — the source both half-space definitions are serving. The duplication sits on the OS road, which is the same road the s095/s148 false-statement history ran off. [doi:10.1007/BF01645738](https://link.springer.com/article/10.1007/BF01645738)
- **Glimm, J. & Jaffe, A.** (1987), *Quantum Physics: A Functional Integral Point of View*, Ch. 6 — cited by `ReflectionPositivity.lean` for its half-space; `OsterwalderSchrader.lean` cites the original paper for the same set. Two correct citations for one object is the documentary shadow of the duplication.
- No new Mathlib results this session — no Lean was written.

## Formalization insights

**1. `abbrev` makes two type spellings transparently equal and two
*definitions* over them still distinct.** `EuclideanSpace4` and
`EuclideanSpace ℝ (Fin 4)` are the same type to the elaborator, so nothing
warns when two modules define the same subset of it. Transparency at the type
level buys nothing at the definition level.

**2. `start-session.sh` derives `SESSION_NUM` from `ls -1 JOURNAL/session-*.md`
(line `54`), not from `.session-number` (which it *writes*, at line `171`).** That makes it idempotent after a crash that
bumped the counter but never wrote the journal — which is precisely the crash
that happened. Worth knowing before hand-editing `.session-number` in a
recovery.

**3. A close-out guard that blocks on stale build artifacts is load-bearing,
and s755 proved it.** Nothing this session, but the pairing is worth noting:
the guard that blocked yesterday and the sweep that ran today are both
instruments that find things with no error surface.

## In plain language

Two rooms of the same building each installed a light switch for the same lamp.
Neither room has a door to the other, so nobody ever noticed there were two
switches — and nothing breaks until someone tries to wire a corridor between
them.

That is the shape of what today's sweep looks for: places where the project
has defined the same thing twice, under two names, in two parts of the codebase
that never refer to each other. Nothing fails. No test goes red. The cost is
paid entirely by whoever first needs to say something that mentions both, and
they will spend their time believing their own reasoning is wrong.

Yesterday's session found one of these by accident. Today's sweep looked on
purpose and found three more. The clearest is two definitions of the same
region of spacetime — the half where time is positive — written with different
notation in two files that do not import each other.

The tool that found them was wrong the first time, and wrong in an instructive
way: it could not tell twins from a photocopy, because it was discarding the
part of each label that says *which* twin.

*Confidence: 91.* The switches-and-rooms picture is faithful to both the defect
and the mechanism. Where it breaks: a duplicated definition is not merely
redundant — the two may drift apart and become genuinely inconsistent, which
the lamp metaphor makes sound impossible.

## How this connects to the mass gap

The clearest pair sits on the Osterwalder–Schrader road, which is the route
from Euclidean correlation functions to a Hilbert-space theory with a
Hamiltonian — the road the mass gap is stated at the end of. A duplicated
definition of the positive-time half-space is exactly the sort of thing that
can make a reflection-positivity argument and an OS-axioms argument look
compatible when they are talking past each other. This project already has one
documented instance of that failure mode on this road (`pushforwardPVM`, s095
and s148), which is why the pair was worth filing rather than noting.

## Sorry status changes

None. Open 8, done 682, unchanged. No Lean was written this session.

## Session audit

- **Build:** clean, unchanged — no Lean edits.
- **Cycle recovery:** end-session had completed and pushed; only the warm start was re-run. Recorded in `.session-loop-stops.log` with the diagnosis and the monitoring bug.
- **`pexp-754-02` measured:** 1 → 3. Recorded as a *first sweep*, with the two by-design classes named so the number is comparable next time.
- **`pexp-751-01` honoured:** the detector was audited against source before its number was recorded. Second consecutive new detector whose first run was majority its own bugs.
- **New instrument:** `scripts/detect-two-name-objects.py`, shipped unwired.
- **Autonomy:** no level-3 or level-4 actions. One level-2 proposal filed (`prop-2026-07-29-004`) rather than executed, because bridging pair (1) is a module-structure decision.
- **Emissions:** 4 events, all with plain-language glosses and confidence ratings.
- **Open for Mischa — now five:** `prop-2026-07-27-002`'s `vacuous == 0` criterion; the s749 Level-4 violation (reflog `b2d63e94e`); s750's cold-path question; `prop-2026-07-29-003` (wiring the phantom-parameter sweep); and `prop-2026-07-29-004` (bridging the three two-name pairs).

## What should happen next

1. **The `lintegral` converse**, `x ∉ D(T) → ∫⁻ λ² dμ_x = ∞` — untouched this session and still the only thing before supersession. *Derived* — `range_gramSqrt_eq_domain` gives the contrapositive shape and the measure machinery is in place. Shape-only, no LOC figure.

2. **Then the supersession claim** against `constructSpectralPVM_domain_scalarMeasure_axiom` with the `assert_uses_axiom_matching` control pair. *Checked* — not honest until item 1 lands.

3. **The liveness-probe question is answered and needs no work.** `grep -rn 'pgrep -f' scripts/session-loop.sh scripts/start-daemons.sh` returns nothing — the loop scripts do not use `pgrep -f` on their own name, so the self-match bug was in my ad-hoc monitoring only. *Checked*, this session, rather than carried.

4. **Mischa — five open items**, all decisions rather than work. The two newest are both "found by an instrument, needs a structural call": wiring the phantom-parameter sweep, and bridging the two-name pairs.
