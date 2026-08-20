# Session 855 — 2026-08-19

**Auto-generated:** no

## Goal

Three things, in the order the briefing's own narrative recommended them.

1. **The holonomy brick** — the named next step from s854. Transport is an
   isomorphism of fibres (s854) and `SU(n)`-valued (s852); the missing
   structural property is *inverses*.
2. **Feed `pexp-852-01`** (`control_negation_verified`), flagged OVERDUE.
3. **The partner-check sweep** — s854's method turned on the surfaces that
   have never been compared against anything.

Then, with budget left, a genuine attempt on the effort audit's most-neglected
target rather than another lap of instrument work.

**Outcome:** five theorems across two files, one new statement-audit module of
six more, all pure kernel; a live contradiction removed from the document every
session reads first; the overdue metric measured and its own gap closed; and
the tree's most-neglected target converted from "unproved hard theorem" to
"unfalsifiable as typed, with a named remedy".

## What we proved

### 1. Time reversal — the inverse of a transport is itself a transport

`PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean`, new §Reversal.

| Theorem | Content |
|---|---|
| `matrixLift_reverse` | reflecting a lift for `A` on `[0,T]` gives a lift for `-A(T-·)` on the same interval |
| `reverse_involutive` | reflecting twice is the identity |
| `reverse_star_eq_neg` | `u(n)` is closed under the reversal |
| `matrixLift_reverse_star_transport` | exhibits a lift from `1` to `star (g T)` |

s853 proved transport is right multiplication by **one** element; s854 proved
that element acts bijectively. Both are statements about the *map*. Neither
says the inverse map is again a transport — that `star (g T)` is realised by
running a connection of the same kind rather than merely existing in the
group. That is what lands here.

**The whole difficulty was the grade.** §Equivariance and §SpecialUnitary take
the velocity within `Ici t` — a right derivative, natural for a forward
ODE and exactly wrong here: reflecting `Ici t` gives `Iic (T−t)` and the
hypothesis stops having the shape the conclusion needs. `Icc 0 T` — the grade
`matrixLift_chained_exists` already uses — is symmetric under `σ ↦ T − σ`, so
`HasDerivWithinAt.scomp` applies with `MapsTo` as the only side condition, and
the `−1` the reflection contributes is precisely the sign that turns `A` into
`−A`. One factor does all the work.

**Honest scope, stated in the section header and not only here:** this is
closure under inverses, **not** a holonomy group. The base is an interval, not
a manifold with loops, and concatenation is not claimed.

### 2. The seam corner — a docstring converted

`PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean`:
`no_hasDerivWithinAt_of_seam_velocity_mismatch`.

Three places in that file assert the same proposition three ways: the header
("no two-sided within-`[0,1]` derivative exists there at all"), the glue
lemma's docstring ("a two-field version of this statement is **false** in
general"), and `abelianHorizontalLift_concat`'s docstring ("does not exist for
*any* value, so no restatement recovers the conclusion"). Nothing in the build
checks a docstring, and that sentence is a proposition.

> two curves, one-sided velocities `v₁` and `v₂` at the seam `b`, **states
> agreeing** there, **velocities differing** ⟹ the splice has no derivative
> within `[a,c]` at `b`, **for any value at all**.

Proof: restrict the assumed derivative to each closed half; both halves are
unique-differentiability sets at `b` (`uniqueDiffOn_Icc`); on the left the
splice *is* `g₁` and on the right *is* `g₂`, at the seam only through `hseam`
— the same place the **positive** theorem uses it — so uniqueness forces
`v = v₁` and `v = v₂` at once. All three docstrings now cite the theorem.

This is the other half of the grade finding. Inverses need the symmetric `Icc`
grade; products glue freely only at the forward `Ici` grade; and this is why
the two cannot simply be merged.

### 3. The `latticeGap` statement ladder

New module `PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean`
— six theorems, all pure kernel.

`latticeGapSurvivesContinuumLimit_unconditional` is the effort audit's most
neglected target: 55 sessions since a real attempt, 22 real attempts. Its own
NOTE and its `.refused-escapes.json` entry have carried two claims in prose
since s468/s579. Neither had ever been run.

| Rung | What is quantified | Verdict |
|---|---|---|
| 1 — as written | `∃ latticeGap : ℝ → ℝ` free | `↔ ∃ x : ℝ, 0 < x`. No content. |
| 2 — formula-pinned | `∃ ev₀ ev₁` free | still gameable (gap ≡ 1). No content. |
| 3 — pair defined | `ev₀ ev₁` given | **falsifiable**, and satisfied by the 2-D SU(N) pair. |

Rung 1 is an **iff**, not merely a witness: the content of the target as typed
is one positive real, so the compact-group binder and every instance on it are
inert. Rung 2 exhibits s573's `exp(-a)/exp(-2a)` witness with its value pinned
— a formula whose inputs are existentially quantified transmits no more
constraint than the free function did. Rung 3 is proved **both ways**:
`definedPair_can_fail` (`ev₀ ≡ 1`, `ev₁ a = exp(-a²)` gives gap `= a`, no
uniform positive floor) and `definedPair_can_hold` (the 2-D SU(N)
`transferEv0`/`transferEv1` pair, `gapBound = g²N/2`, via the s797 export).

Rung 3 is where the sentence can be wrong at all, which is what having content
means. So the verdict is not "this theorem is hard" but "this theorem is
unfalsifiable as typed", and the remedy is restatement at rung 3 — the
`transferEv`-parameterised form the 2-D export already occupies. What stays
genuinely open is the 4-D construction of that pair. **The target is not
closed**; rung 1 is one `exact` from closing it, and that is the registered
refused escape.

## The partner-check sweep

s854's method — a number is falsified by its partner, not by rereading it —
turned on the briefing itself.

**Three quantities were sharing two names in one seven-row table.**

1. **"Open sorry's" printed `stats.total`** = open (7) **plus** one orphaned
   record with no live declaration. The same briefing's honest-count block
   prints `open: 7`, two sections later, with no reconciliation. `README.md`
   and `CLAUDE.md` both already carry the orphan caveat — the briefing, the
   document every session reads *first*, was the one surface that did not.
2. **"Raw sorry tokens | 4215"** is `grep -rc 'sorry'` summed over files: the
   number of **lines** containing the substring, dominated by docstrings,
   `assert_no_sorry` guards and `-- NOTE:` prose. It is neither occurrences
   (4393) nor sorry tokens (33 = 7 open + 26 permanent).
3. **That row's *meaning* depended on the compose path.** The env var is
   exported only by `start-session.sh`; on a direct compose it fell back to
   `.sorry-db`'s `total_sorry_tokens` (8). Same cell, two quantities 500×
   apart, selected by whether the compose was warm. Confirmed by running a
   direct compose and watching 4215 become 8.
4. **`sorry-scan.sh`'s own comment** says `total` "is the honest count of
   sorrys we are actually trying to close". It is off by exactly the orphan —
   the fifth *stated-reason-is-the-target* instance in this tree.

**The fix went to the source, not the consumers.** `.sorry-db` stats now
publishes `open` (7) and `orphaned` (1) beside `total` (8), in both writers.
The briefing table is relabelled and derives from records; the grep row is
computed in-process so both compose paths ask the same question (the Python
and shell methods cross-check exactly: 4219 = 4219); the dashboard reads
`stats.open` with a fallback; and the Δ section gets a machine anchor so next
session reads the re-basing as a re-basing rather than a −1 no proof caused.

## `pexp-852-01`, measured — and the measurement found its own gap

Denominator: the four self-test harnesses shipped since the rule was logged at
s852. Numerator: harnesses carrying an explicit **arms-separation** assertion —
two differently-prepared corpora must produce *different* verdicts.

As shipped the answer was **3 of 4**. `sorry-doc-audit`'s self-test — written
one session *after* the rule — had five exact-count pins on one corpus and no
second arm. Added subject-exists (`total_sorrys == 5`, because every other
assertion is a count and a scanner that walked an empty tree satisfies any pin
expecting zero) and a strip-the-docs second arm whose undocumented count must
move. 5 assertions → 8.

Then I planted two breaks — fixture never written, strip is a no-op — and
confirmed each fires while an **unmodified copy passes on the same
invocation**, so the red is attributable to the break rather than the harness.
The first break run was itself a false red (`ModuleNotFoundError` from running
the copy outside `scripts/`), which is the same trap one level up.

Recorded `0.0 → 4.0`, with the note stating that 4 harnesses carry the
assertion and only **3 have been seen to fire** — evidence is not uniform
across them and the record says so.

## What we advanced but didn't complete

- **Concatenation** — the third closure law. Sketched and priced: the naive
  time-rescaled glue needs the connection at rest near the endpoints, or it
  acquires exactly the corner the new theorem exhibits. Not started; it is the
  natural next brick and it now has a proved obstruction telling it which
  grade to live at.
- **`prop-2026-08-20-001`** (filed today): restate the `latticeGap` target at
  rung 3, or accept the `statement-bug` tag. Blocked on decision, not work.
- **The `detect-degenerate-witness.py` iff blind spot** (below) — recorded,
  deliberately not repaired.
- **The single-sourced-number enumeration** — s854 asked which reported
  numbers have *no* partner. Two instances surfaced today without being
  pursued: `.sorry-db`'s phase histogram sums `done` to 799 (a fifth quantity,
  = 822 − the 23 missing-file records that have no phase), and the LLM
  narrative's cost line has no second source at all.

## What worked / what didn't

**Worked — asking which grade a lemma needs before writing it.** The reversal
brick is four theorems, none longer than a dozen lines, and it would have been
unprovable at the grade the neighbouring sections use. The choice of interval
*was* the mathematics.

**Worked — executing a docstring instead of trusting it.** The seam claim was
**true**, which is worth recording because the last four in-file stated
reasons this project executed were all false. Score to date: 4 false, 1 true.
Either way the sentence is now checked.

**Worked — fixing a naming defect at the source.** Two surfaces disagreed
about "open sorrys" because neither could *read* the honest quantity — there
was no `stats.open` key, so both had to infer it, and both inferred wrong in
the same direction. Three lines in two writers retired the class.

**Didn't work — my first `emit.sh session_start`.** I wrote
`MSG='…' ./scripts/emit.sh … "$MSG"`, and an environment-assignment prefix
applies to the command's environment, not to the current shell's expansion, so
`"$MSG"` expanded to empty and the event landed with a blank message. Same
family as the backtick traps of the last two sessions: *the shell evaluated
something in a different order than I read it.* Recovered by emitting the play
as a `strategy` event, which the protocol asks for anyway.

**Didn't work — running `compose-briefing.py --help`.** It has no `--help`; it
does a full compose at import time, so asking for usage regenerated the
briefing (and re-ran the LLM narrative). Harmless, and it accidentally
produced the direct-compose evidence for finding 3 — but it was not a
deliberate experiment, and reporting it as one would be a small lie.

## Proof patterns discovered

**The two closure laws of parallel transport live at different derivative
grades.** Inverses want the symmetric `Icc 0 T` grade, because that set is its
own image under reflection. Products want the forward `Ici t` grade, because a
concatenation only ever needs the right-hand derivative at the seam. Each
grade is closed under one law and not the other, and the classical repair —
reparametrise so the connection comes to rest near the endpoints — is exactly
the condition that makes both available at once. A transport lemma stated at
the wrong grade is not harder; it is unprovable.

**Name it at the source, not at each consumer.** When N surfaces disagree
about a number, count how many had to *compute* it rather than *read* it. That
count is the size of the bug.

**A statement ladder is a better bail than a difficulty report.** For a target
suspected of vacuity, do not ask "can I prove it" — ask "at which strengthening
does it become falsifiable", and prove **both arms** at that rung. The answer
names the remedy, which a POSTMORTEM does not.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| the reversal brick | "MEDIUM, the reflection chain rule is fiddly" | EASY once the grade was chosen; two build errors, both signature arity |
| the seam corner | "MEDIUM, need derivative uniqueness" | held — `uniqueDiffOn_Icc` + `eq_deriv` existed; compiled first try |
| the latticeGap ladder | "cheap, mirrors s852" | held for rungs 1–2; rung 3's *both arms* was the part worth the session |
| the partner-check sweep | "cheap, high hit rate" | held — one table, four findings |

## Literature

- **Holonomy as a group: the three closure laws.** Identity, inverses
  (time reversal) and products (path concatenation) are the standard route to
  showing the holonomy of a connection is a subgroup of the structure group,
  and concatenation classically requires reparametrising loops to be constant
  near their endpoints — precisely the condition that removes the corner this
  session proved is otherwise fatal.
  [Sontz, *Principal Bundles and Gauge Theories*, arXiv:2110.06334](https://arxiv.org/pdf/2110.06334) ·
  [holonomy (nLab)](https://ncatlab.org/nlab/show/holonomy) ·
  [Kobayashi & Nomizu I, §II.4](https://doi.org/10.1002/9781118165584)
- **One-sided vs two-sided derivatives and corners.** The
  unique-differentiability machinery that makes the seam theorem short
  (`UniqueDiffWithinAt`, `uniqueDiffOn_Icc`) is Mathlib's formalisation of the
  classical fact that a set with `x` as a two-sided accumulation point pins the
  derivative uniquely.
  [Mathlib `Analysis.Calculus.TangentCone`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/TangentCone.html)
- **Wilson-action transfer matrices and the continuum gap.** The rung-3
  restatement quantifies over the two largest eigenvalues of the lattice
  transfer matrix; in 2-D SU(N) these are exactly solvable (`transferEv0`,
  `transferEv1`), and in 4-D the construction is the Balaban / Glimm–Jaffe–
  Spencer programme.
  [Balaban, *Commun. Math. Phys.* 109 (1987)](https://doi.org/10.1007/BF01206955) ·
  [Osterwalder–Seiler, *Ann. Phys.* 110 (1978)](https://doi.org/10.1016/0003-4916(78)90039-8)

## Formalization insights

`HasDerivWithinAt.scomp` takes the base point as an **explicit first
argument** (`hg.scomp x hh hst`), which the docstring line does not show —
the variable is section-bound. Two builds lost to reading the signature line
instead of the usage line at the bottom of the file.

`omit [CompleteSpace 𝔸] in` must precede the docstring, not sit between it and
the theorem. Three of the four new theorems needed one; the unused-section-var
linter names exactly which instance to omit, so the loop is mechanical.

`Real.exp_sub` used backwards (`← Real.exp_sub`) turns `exp p / exp q` into
`exp (p - q)` and is the whole of rung 2's computation; `field_simp` then
leaves a pure numeric goal that needs `norm_num`, not `ring`.

## In plain language

Imagine carrying a spirit level along a mountain path without ever twisting it
by hand. Three questions have simple answers and one does not.

*Can you undo the journey?* Yes, and it costs nothing new: walking the path
backwards is the same rule with every step negated, so the way home is the
original journey read right to left. In the formalism this is one minus sign,
contributed by the reflection, landing exactly where the connection's sign
needs to flip.

*Can you join two journeys?* Yes going forwards. But if the first path arrives
at a standstill and the second leaves at a run, then at the junction there is
no single speed you were travelling — not the wrong speed, *no* speed. That
was written in this repository's prose three times and is now a theorem.

*Does the lattice gap survive the continuum limit?* The version of that
question this repository has been carrying turns out to say only "some
positive number exists". Not wrong — unfalsifiable. Written with the
eigenvalues actually pinned down, it becomes a real question, one that can
fail (and here is a case where it does) and can hold (and here is the
two-dimensional case where it does). That is the version worth attacking.

*(analogy confidence 86/100 — the spirit-level picture hides that the "frame"
is a matrix in a Banach algebra and the "path" is a time interval, not a curve
in space; and the third paragraph compresses a rung ladder into a single
"version".)*

## How this connects to the mass gap

Two connections, one structural and one direct.

The transport work is charter Layer 7 at the matrix grade: `SU(n)` is the
Yang-Mills structure group, and a transport theory that has existence,
uniqueness, equivariance, `SU(n)`-stay and now inverses is the algebraic
skeleton the gauge-field construction sits on. The missing law is
concatenation, and the seam theorem now tells us precisely what it will cost.

The latticeGap ladder is directly on the Clay road. The continuum-limit
survival of the lattice mass gap is one of the two load-bearing steps between
2-D exact solvability and the 4-D theorem, and this session establishes that
the statement standing in that slot has, as typed, no lattice gauge theory in
it. That is not a smaller result than a proof would have been — it means 22
prior attempts were aimed at a sentence that could not be wrong, and the next
attempt now has a target that can be.

## What should happen next

1. **Concatenation at the forward grade**, with the endpoint-rest condition,
   completing the three closure laws. The obstruction is proved; the remaining
   work is the time-rescaling lemma plus `hasDerivWithinAt_Icc_glue`.
2. **`prop-2026-08-20-001`** — restate the `latticeGap` target at rung 3, or
   accept the `statement-bug` tag. Awaiting Mischa; the evidence is landed
   either way.
3. **The single-sourced-number enumeration.** Cheap from
   `.audit-the-audits.json` plus the AUTO-STATE registry, and it would give
   the reconciliation pass its denominator for the first time.
4. **The `detect-degenerate-witness.py` iff blind spot** — a scanner change,
   which belongs with the scanner and its own two-sided self-test, not with a
   statement audit.
5. **Do not** swing the FATIGUED twins. `horizontalLift_unique` held the
   ranker's #1 slot again this session and was again correctly declined; the
   grade verdict has stood for ten sessions now.

## Open questions

**Which reported numbers have no second source at all?** Three sessions of
reconciliation have found defects every time, and the method's ceiling is that
it can only check numbers with a partner. The absence of a partner is itself
the finding, and nobody has counted them.

**Is a proof-form scanner that reads only the proof head worth its clean
report?** `detect-degenerate-witness.py` misses a constant witness routed
through an `Iff`'s `mpr` branch. The same question applies to every detector
in the suite that pattern-matches a proof's first line.

**When a docstring turns out to be true, what did checking it buy?** Four
false and one true so far. The true one still converted an assertion into a
citable theorem that three other docstrings now point at — but the honest
accounting should track both outcomes, not just the exciting one.

## Sorry status changes

None. Open stays at 7 (plus one orphaned DB record), permanent at 26. No
target was closed and none should have been: the `latticeGap` work
deliberately stops one `exact` short of a registered refused escape.

## Session audit

- Full build clean at every commit: 10592 → 10593 → 10601 declarations, all
  six build-gated linters passing each time.
- Every new theorem carries `assert_no_sorry` and `assert_pure_kernel`.
- `dashboard-smoke`: all hard assertions pass (1 pre-existing soft warning).
- `make deploy`: Layers 1–4 green, verified live.
- `detect-degenerate-witness.py`: 0 registry violations; the new module is not
  flagged, and the module itself says why that is a blind spot rather than a
  clean bill.

## Files modified

| File | Change |
|---|---|
| `PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean` | +§Reversal, 4 theorems + 2 probes + guards |
| `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean` | +`no_hasDerivWithinAt_of_seam_velocity_mismatch` + 2 probes; 3 docstrings now cite it |
| `PhysProof/Physics/QFT/Constructive/LatticeLimitStatementAudit.lean` | NEW — 6 theorems, the statement ladder |
| `PhysProof.lean` | +1 root import |
| `scripts/compose-briefing.py` | Sorry-progress labels corrected; grep row made compose-path independent; Δ anchor |
| `scripts/start-session.sh` | same label corrected; the grep's meaning documented at its site |
| `scripts/sorry-scan.sh`, `scripts/_sorry_stats.py` | publish `open` and `orphaned`; the false comment corrected |
| `dashboard/src/html/client-app.js` | `open_sorrys` reads `stats.open` |
| `scripts/sorry-doc-audit.py` | self-test 5 → 8 assertions (subject-exists + arms separation) |
| `.proposals.json` | `prop-2026-08-20-001` |
| `.process-experiments.jsonl` | `pexp-852-01` recorded 0.0 → 4.0 |

## Activity log highlights

`strategy:holonomy-brick` → `proved:matrixLift_reverse` →
`insight:control_negation_verified` → `proved:no_hasDerivWithinAt_of_seam_velocity_mismatch`
→ `discovery:latticeGap_statement_ladder` →
`insight:degenerate_witness_iff_blind_spot` → `pattern:transport_grade_rule` →
`explain:reversal_intuition` → `struggle:one_word_two_quantities` →
`pattern:name_it_at_the_source` → `question:single_sourced_numbers`.

Heartbeat 577 — *the sign the reflection contributes is exactly the sign that
flips the connection*.
