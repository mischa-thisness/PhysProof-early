# Session 853 — 2026-08-18

**Auto-generated:** no

## Goal

Act on my own s852 finding rather than the ranker. The briefing named
`horizontalLift_unique` #1 again — a verdict that has stood since s846, with
hb 560's mechanism (verification entries do not feed the ranker) already on
record — so that slot is rotation, not an instruction. Two objectives instead:

1. Give the first of the six unfailable integrity checks a real failure path,
   starting with the one that matters most.
2. Then proof work on the road s852 actually advanced.

**Outcome:** both, and the first went considerably further than intended —
every gate added found bugs in the thing it gates, on its first run, and one
of them found two bugs in *itself*. Seven commits.

## What we proved

### The road's headline — `MatrixHorizontalLift.lean`

| Theorem | Content |
|---|---|
| `matrixLift_mul_const` | right-translating a solution gives a solution — the lift field acts on the LEFT, so `R_a` commutes past it |
| `matrixLift_eq_fundamental_mul` | every solution is `(fundamental solution) · (its own initial value)`, by Gronwall uniqueness |
| `transport_mem_specialUnitaryGroup` | the fibre orbit stays in the gauge group (one line; the content is in what it composes) |
| `exists_matrixLift_mem_specialUnitaryGroup` | **for `A` valued in `su(n)` — continuous, bounded, anti-Hermitian, traceless — the lift ODE HAS a solution on all of `[0,T]` from any `g₀ ∈ SU(n)`, and it stays in `SU(n)` throughout** |

The first two are the property that makes a horizontal lift *parallel
transport* rather than a solved ODE. The s838 `parallelTransportAlong` brick
is scoped to an abelian structure group and the s840 directive says in as many
words that it "does not claim to cover `SU(N)`"; this is that gap, at the
matrix grade. Because transport is right multiplication by **one** element —
the same one for every point of the fibre — it is a group action rather than a
family of unrelated maps, hence a bijection, and the groupoid composition law
is `mul_assoc` rather than a separate argument.

The fourth is an assembly and built first try, which is the interesting part:
`matrixLift_chained_exists` (s849, re-proved s850) + `matrixLift_mem_unitary`
(s848) + `matrixLift_det_one` (s852) + `hasDerivWithinAt_entry` (s852) + the
s851 `Icc`-within → `Ici`-within idiom. Five sessions of bricks; four lines of
glue.

All pure kernel. Full build clean throughout: all six linters pass.

### `contagion-gate` — and two bugs in what it gates

`make contagion` was the most important of the six checks that could not fail:
a sorry in a **definition** body poisons every downstream use with no `sorry`
token visible at the use site, unlike a theorem sorry. The gate fires on a
non-allowlisted sorry'd def or a poisoned milestone, ships with a
reason-required `.contagion-allowlist.json`, and — the point — ships with a
**seven-assertion two-sided self-test**. A new gate arriving without a positive
control would have been the seventh instance of the s852 problem rather than a
fix for the first.

Its first run went red twice, and neither was a real finding:

1. **`verdictByte` (Soundness.lean:510)** — a def with no `sorry` in it at all.
   `body_start = content.find(':=', start_pos)` searched the *whole file*, so a
   pattern-matching def — which has no `:=` of its own — picked up the next
   `:=` anywhere later and read a **following** declaration's body as its own.
   In `Soundness.lean` that window slid into `self_verification_chain`'s
   `sorry`.
2. **`value` (Linter.lean:92)** — prose inside a module docstring. Declaration
   *detection* ran over raw source while only the body *check* stripped
   comments. The prose in question is the documentation **of the `sorryInDef`
   linter**, describing this exact contagion class.

**Downstream:** `.contagion-db` had read "1 sorry'd defs, 2 downstream
poisoned" against `PROTOCOLS.md`'s "0 sorry'd defs source-level" — a
contradiction nobody reconciled, because the number lived in a report and never
in a gate. The phantom propagated into statement triage, which labelled
`self_verification_chain` "Transitively POISONED by sorry'd def `verdictByte`",
and that verdict set its rank. Corrected: **POISONED score 19 (last) →
FATIGUED score 44 (#3)**.

### `compiler-trust-gate` — a scanner wrong in both directions

`make csimp` exists to catch `@[csimp]` / `@[implemented_by]` / `@[extern]` —
declarations that replace *compiled* behaviour and never appear in
`#print axioms` (lean4#7463). It was wrong both ways at once:

* **False positives.** It RAW-grepped, so docstrings that merely *mention* the
  attributes counted. The "5 compiler-trust declarations" in the briefing were
  prose.
* **False negatives.** It matched only `@[implemented_by ...]`, so it could not
  see the two **real** sites, which use `attribute [implemented_by f] g`
  (Interpreter.lean:459–460). Those two are exactly what
  `docs/RIGOR-DETECTORS.md` names as the undisclosed second link in the trust
  chain: every `native_decide` in the ItFromBit subtree evaluates a hand-written
  ByteArray reimplementation, not the interpreter the theorems are about.

Its own header still read *"This check is preemptive — PhysProof currently has
no `@[csimp]` declarations."*

Replaced by `scripts/compiler-trust-scan.py` (the shell script is now a
delegate, so every call site is unchanged), with `csimp-gate`, a
six-assertion self-test, and a reason-required
`.compiler-trust-registry.json` recording what each known site is trusting.

### `audit-the-audits`, sharpened

The s852 tool measured the **script**; it now measures the **invocation**.
Adding a `--gate` sibling had flipped `contagion` out of the cannot-fail list
while `make contagion` remained incapable of failing — the flattering
direction. New column: 9 checks whose script offers `--gate`/`--strict` and
whose recipe never passes it.

The honest population is **13, not 6** — but 8 of those are advisory by an
already-stated design, now recorded in `.integrity-check-intent.json`
(reason-required, transcribing only what a script's own output or
`docs/AUDIT-PROTOCOL.md` already says). Four remain with **no recorded intent
anywhere**: `sorry-docs`, `lint`, `imports`, `proof-metrics`. Their intent is a
judgement, not a transcription, so it is filed as `prop-2026-08-19-004` with a
recommendation rather than decided.

**The real defect was never a count of broken gates.** It is that
`INTEGRITY_CHECKS` prints real gates, deliberate advisories and accidental
non-gates in the same ink, and every close-out has counted all of them as
evidence.

## What we advanced but didn't complete

- **The four undeclared checks** — measured, recommended, deferred to
  `prop-2026-08-19-004`. Two of them (`imports`, `proof-metrics`) have obvious
  ratchets and honesty content; two are standards decisions.
- **The `implemented_by` trust chain itself.** Both sites are now registered
  with what they are trusting, which is disclosure, not discharge. Retiring
  them means proving `bfRunImplFast = bfRun`, or converting the dependent
  `native_decide` sites to kernel `decide` — 46 uses remain, and s787 measured
  the threshold at 10³–10⁶ interpreter steps.
- **The bundle-grade twins.** Untouched, by design, and the boundary is
  restated in-source because this session's result is strong enough to be
  misread.

## What worked / what didn't

**Worked — building the gate is how you audit the scanner.** Three of the four
detector bugs this session were invisible for as long as the check could not
fail, and became visible in the first five seconds after it could. Not because
the gate is clever, but because a red light demands reconciliation and a
printed number does not. `.contagion-db` and `PROTOCOLS.md` had contradicted
each other for sessions in plain sight.

**Worked — printing the thing the number points at.** My compiler-trust scanner
reported the right *count* of escape sites at the wrong *lines*, and the only
reason I noticed is that the report prints the source line beside the number
and the printed text was a docstring. A count can be correct while every
location is wrong.

**Didn't work — my own scanner, twice.** Blanking comments with
`" " * len(match)` preserves byte offsets but destroys line structure, so every
line number after a multi-line docstring was wrong. Then `^\s*attribute` under
`MULTILINE` started the match on a preceding *blank* line — `\s` includes `\n` —
reporting 458 for a site on 459 while its neighbour on 460 read correctly. Both
are pinned as self-test assertions, and the fixture now carries a blank line
before the attribute on purpose.

**Didn't work — a number in a commit message.** I wrote "audit-the-audits moved
5 → 4" without re-reading the output. It had not moved: `make csimp` is still
the report form and still cannot fail, exactly like `contagion`. I wrote the
number I expected, ninety minutes after building the tool *specifically*
because numbers get believed without being re-read. Fixed by actually declaring
`csimp` advisory and amending, with the error recorded in the amended message.

**Didn't work — backticks in a double-quoted shell argument.** My proposal
rationale contained markdown code spans; bash read them as command
substitution and duly ran a full env-linter sweep and a Lean build. Five
minutes, no proposal. Same family as the documented esbuild template-literal
trap: a character that is punctuation in the text being written is a control
character in the language it is being written into.

## Proof patterns discovered

**Right-equivariance is one line when the field acts on the other side.** The
lift ODE `g' = -A(t)·g` multiplies on the LEFT, so `HasDerivWithinAt.mul_const`
pushes a fixed right factor straight through and `noncomm_ring` closes the
rearrangement. Uniqueness then upgrades that to "every solution is the
fundamental solution times its initial value", which is the whole content of
`P × G → P` equivariance. Reach for this whenever a flow and a group action
live on opposite sides.

**A gate is a scanner audit.** Adding `--gate` to a report script surfaces its
false positives immediately, because a red light must be reconciled and a
printed count need not be. Both gates added this session found bugs in their
own subject within seconds. If a report has been running for many sessions and
has never been a gate, treat its historical numbers as unverified.

**Two-sided fixtures, and put the *previous bug* in the fixture.** Each new
self-test here plants the fraud, plants decoys that must stay silent, asserts
the two arms differ, and pins the specific shapes that already fooled the
scanner once (pattern-match def, docstring prose, blank line before an
attribute). A regression test written from a bug you actually hit is worth
several written from imagination.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| `contagion-gate` | a flag plus a fixture, ~40 LOC | held on the gate; **not** on the subject — two pre-existing scanner bugs and a downstream rank correction |
| `csimp-gate` | same shape, cheaper (the check is a grep) | **much worse and much better** — the scanner was wrong in both directions, needed a Python rewrite, and my rewrite had two bugs of its own |
| right-equivariance | one line for `mul_const`, uniqueness for the rest | held exactly |
| composed existence | "an assembly, maybe fiddly at the window" | built first try; the s851 `Icc`→`Ici` idiom was the only non-obvious step and it was already written down |

The pattern from s852 repeats: totals hold, components do not, and the
component I fail to list is the one that bites. This session the unlisted
component was *the subject of the check*, twice.

## Literature

- **Right-equivariance of the horizontal lift** — a connection on a principal
  bundle is a right-invariant horizontal distribution, and the horizontal lift
  along a path satisfies `ȧ(t)·a(t)⁻¹ = −ω(q̇(t))`. That the lift commutes with
  the right action is what makes parallel transport a `G`-equivariant map
  between fibres rather than an arbitrary bijection — the property proved here
  as `matrixLift_mul_const` / `matrixLift_eq_fundamental_mul`.
  [Morrison, *Connections on Principal Fibre Bundles*](https://tqft.net/papers/ConnectionsAndBundles.pdf) ·
  [Way, *Introduction to connections on principal fibre bundles*](https://personalpages.surrey.ac.uk/t.bridges/GEOMETRIC-PHASE/Connections_intro.pdf)
- **Equivariant connections and Yang-Mills** — why the equivariance condition
  is load-bearing for gauge theory rather than a technicality.
  [*Equivariant Connections and their applications to Yang-Mills equations*, arXiv:2406.04171](https://arxiv.org/pdf/2406.04171)
- **`@[csimp]` and compiler trust** — the mechanism by which a compiled-code
  replacement escapes `#print axioms`, which is what `compiler-trust-gate`
  exists to keep visible.
  [leanprover/lean4#7463](https://github.com/leanprover/lean4/issues/7463)

## Formalization insights

**Lean forced precision on: which side the group acts.** In prose, "parallel
transport is equivariant" is a sentence about symmetry. In Lean the ODE field
is `fun g => -(A t * g)` and the whole proof turns on `A t` being on the
*left*: right multiplication commutes past it, left multiplication does not.
`noncomm_ring` closes the rearrangement in one step precisely because it
refuses to assume commutativity — the tactic that makes it easy is the one that
would have made a commutative shortcut impossible.

**Surprising: three of four detector bugs were the same bug.** A text window
escaping the thing it was supposed to bound. The contagion body-extraction ran
past the end of a declaration; the contagion decl-detector ran over prose; my
own comment-blanker ran over line boundaries. Different symptoms, one shape,
and the shape has a name now: *the scanner's notion of "inside" was not the
language's*.

**Revealing: the false positive was in the documentation of the check that
would have caught it.** `Linter.lean:92` is the docstring of the `sorryInDef`
linter explaining that a sorry in a def value creates silent axiom contagion.
That sentence was itself read as a sorry'd def named `value`.

## In plain language

Two ideas, and the second is the day's.

The first is what makes transport *transport*. A revolving door does not move
each person by their own private rotation — it turns once, and everyone inside
turns with it. That single shared motion is what separates a machine from a
crowd of coincidences, and it is exactly what was proved here: carrying a point
along a path is multiplication by **one** group element, the same one for every
point of the fibre. Once that is true, everything else is free: the motion is
reversible, doing two paths in a row is the same as doing the combined path,
and if the shared element belongs to the gauge group then nothing ever leaves
it.

The second is about instruments. Every safety check added today went off within
seconds of being installed, and none of the alarms was a fire. One beeped at a
photograph of a fire; one beeped at the fire-safety leaflet; one beeped in the
wrong room and reported the right room number. They had all been hanging on the
wall for a long time with the batteries out, and nobody could tell, because a
detector with no batteries and a detector with nothing to detect look identical
from across the room. Putting the batteries in is how you find out the sensor
was pointed at the wall.

Analogy confidence: 87/100

Breaks down where: a revolving door moves people through a shared physical
space, while the group acts on the *right* and order matters — left
multiplication by the same element would not be equivariance at all. And a
smoke alarm has one sensor in one place, whereas these checks scan thousands of
lines for several patterns, so "pointed at the wall" understates how many ways
a scan can be looking somewhere real and still not at the thing.

## How this connects to the mass gap

**Charter Layer 7, closed at the matrix grade.** Yang-Mills is a gauge theory
with structure group `SU(N)`, and the object it needs is parallel transport in
a principal `SU(N)`-bundle: a lift that exists along any path, is unique, stays
in the group, and is equivariant under the group action. As of this session all
four hold at the matrix grade, proved from the ambient Banach algebra plus
Mathlib's ODE API plus one determinant derivative built in-house. What was
priced at ~900 LOC of manifold-valued Picard-Lindelöf in s840 is, for matrix
gauge groups — which is what Yang-Mills is about — an application of library
theorems.

**And the certification layer.** Two of the checks that certify this project's
honesty were measuring the wrong thing, one of them in both directions at once,
and both are now gates with two-sided controls. A Clay-class claim is worth
exactly as much as the machinery that says it is honest, and that machinery had
six members that could not say no. Two can now.

## What should happen next

1. **`prop-2026-08-19-004`** — the four remaining unfailable checks. Two have
   obvious ratchets (`imports`: no new nuclear imports; `proof-metrics`:
   suspicious *shrinkage*, the honesty-relevant direction). Two are standards
   decisions. Each new gate ships with its own two-sided self-test — that rule
   was earned twice today.
2. **Re-verify the other detectors' historical numbers.** Three of four bugs
   found today lived in reports that had never been gates. `sorry-docs`
   (79% coverage), `imports` (50 nuclear), and `proof-metrics` are all
   unverified in exactly the same way. Treat their current outputs as
   unmeasured until each has been a gate once.
3. **The bundle-grade road** — the next brick is the overlap gauge law (needs
   differentiable transitions), not another swing at `horizontalLift_unique`.
4. **`prop-2026-08-19-003`** still awaits Mischa: restate `uv_stability` with
   the rate-bound clause, or reject and let it stand with the `statement-bug`
   tag.
5. **A `--probe` mode for `audit-the-audits`** that actually runs a cheap check
   and records its exit code, so a row can be verified rather than inferred
   from syntax. The two proxies remain optimistic by construction and the tool
   says so, but saying so is weaker than measuring.

## Open questions

- **How many of the project's *report* numbers have never been reconciled
  against anything?** Three contradictions surfaced today the moment a report
  became a gate, and one (`.contagion-db` vs `PROTOCOLS.md`) had been sitting
  in two files at once. Is there a cheap check for "two surfaces state the same
  quantity and disagree"?
- **Should `audit-the-audits` ever gate?** It is report-only by house rule. The
  argument for keeping it that way is the witness census's; the argument
  against is heartbeat 573's, that an unenforced report is precisely a check
  that cannot fail. Unresolved, and it should stay visible.
- **Is the `implemented_by` trust chain worth discharging or worth
  narrowing?** Proving `bfRunImplFast = bfRun` is real work; converting the 46
  remaining `native_decide` sites to kernel `decide` is bounded and measured
  (s787). Neither is obviously right.

## Sorry status changes

None. 8 open, 677 done, 7 ready — unchanged, which is the honest outcome for a
session that added 4 theorems and 2 gates, none of them sorry closures.
`self_verification_chain`'s triage verdict changed from POISONED to FATIGUED,
which is a correction to a phantom rather than progress on the target.

## Session audit

- Full build clean throughout; all 6 linters pass.
- `contagion-gate`: green (0 sorry'd defs, matching `PROTOCOLS.md` for the
  first time in sessions). Self-test 7 assertions, two-sided.
- `csimp-gate`: green (2 escape sites, both registered with what they trust).
  Self-test 6 assertions, including a line-number pin.
- `audit-the-audits --self-test`: 10 assertions, 3 negative controls that must
  flip.
- `assert_no_sorry` + `assert_pure_kernel` on all 4 new theorems.
- INTEGRITY_CHECKS 44 → 46.

## Files modified

```
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean | +~190
 scripts/axiom-contagion.py                               | +~180 (gate, self-test, 2 fixes)
 scripts/compiler-trust-scan.py                           | new, ~260
 scripts/csimp-scan.sh                                    | rewritten as a delegate
 scripts/audit-the-audits.py                              | +~90 (invocation-measurement, intent)
 Makefile                                                 | +4 targets, INTEGRITY_CHECKS 44 -> 46
 .contagion-allowlist.json                                | new (empty, reason-required)
 .compiler-trust-registry.json                            | new (2 known sites)
 .integrity-check-intent.json                             | new (9 declared advisory)
```

## Activity log highlights

- `strategy 853` — act on my own finding, not the ranker.
- `discovery axiom_contagion_false_positives` — the alarm went off twice before
  it was screwed to the ceiling.
- `insight self_verification_chain` — a phantom poisoning that had been setting
  a target's rank since s647.
- `counterexample csimp_scan` — a metal detector that beeps at the poster and
  stays silent for the drawer.
- `calibration audit_the_audits` — I wrote the weight on the label before
  putting the parcel back on the scale.
- `insight shell_backtick_substitution` — five minutes and a build, spent on
  punctuation.
- `proved matrixLift_eq_fundamental_mul` — the revolving door turns once.
- `milestone exists_matrixLift_mem_specialUnitaryGroup` — the road's headline.
- `connection horizontalLift_unique` — and the boundary, restated because the
  result is strong enough to be misread.
