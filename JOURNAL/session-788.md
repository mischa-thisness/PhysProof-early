# Session 788 — The parenthetical that said "checked"

## Goal

The briefing opened with **"7 build errors — FIX THESE FIRST"** and a ranked list
of seven FATIGUED walls. Neither was the session's work.

The exit code of that build was **0**. All seven "errors" were `linter.style.docString`
*warnings* whose message text happens to begin with the string `error:`, and the
build-status heuristic counts the substring. So the loudest signal in the briefing was
an artifact of a grep.

The real target was sitting in `HEAD`. Session 787's last three commits read, in order:
the two `horizontalLift` ODE axioms are **jointly inconsistent** → containment applied →
**containment FAILED**. A repository whose most recent commit says a soundness
containment failed does not have a build-error problem. The goal became: find out
what that failure actually costs today, by measuring rather than by reading.

## What we proved

**`PhysProof/Util/AxiomCooccurrence.lean`** — 254 lines, three new commands, zero sorry,
zero axioms. The whole-environment, *pairwise* member of the mechanical-honesty family:

- `#axiom_cooccurrence A B` — diagnostic. Reports offenders **and the scanned count**.
- `assert_axioms_never_cooccur A B` — absolute gate.
- `assert_axiom_cooccurrence_confined A B to d₁ d₂ …` — the gate for a co-occurrence that
  already exists and cannot yet be removed.

The existing family — `assert_no_sorry`, `assert_not_axiom`, `assert_pure_kernel` — all
answer *"what does THIS declaration rest on?"*. None of them can ask *"do these two
assumptions meet anywhere?"*, which is the only question that matters when a pair is known
inconsistent and neither member can yet be retired.

**And its first run refuted the claim it was built to enforce.**

Commit `1df43df2c` and the still-open `prop-2026-08-04-007` both state: *"no live
declaration's closure contains BOTH axioms (**checked**: `horizontalLift_exists` and
`parallelTransport`/`holonomy` carry existence only; `horizontalLift_unique` carries
uniqueness only)."* Sweeping all **774,015** declarations finds **two** carriers:

| declaration | route to both axioms |
|---|---|
| `parallelTransport_const_loop` | `horizontalLift_exists` (existence) **and** `horizontalLift_unique` (uniqueness), both in its own proof |
| `holonomyGroup_one_mem` | inherits the pair through `parallelTransport_const_loop` |

Confirmed independently with Lean's own `#print axioms`, which lists both axioms for both
declarations. By session 787's own rule — *"anything proved from both axioms is vacuous"* —
**both theorems are vacuous as of today.** Their statements are true mathematics
(Kobayashi & Nomizu II.3.2); their proofs are not evidence for them.

The seven other consumers 787 named **do** check out. The claim was right about 7 of its
9 names, and wrong in exactly the two places where the mathematics *requires* both:
`parallelTransport_const_loop` identifies the chosen lift with the constant path, which is
what uniqueness is *for*. This was never going to be an accident a small edit removes.

## What worked

- **Measuring before gating.** Per the `new_detector_first_run` rule, the first thing the
  new command did was `#axiom_cooccurrence` in report mode, not `assert_`. Had I wired the
  absolute gate straight into `PhysProof.lean`, the build would have broken with two
  offenders and the finding would have arrived as a build failure rather than as a
  measurement — worse framing for the same fact, and it would have forced an emergency
  decision on someone else's signature.
- **Auditing the detector against an independent instrument.** `#print axioms` on both hits
  plus **seven controls** (`horizontalLift_exists`, `parallelTransport`,
  `parallelTransport_fiber`, `parallelTransport_same_fiber`, `holonomy`, `holonomy_spec`,
  `holonomyGroup`, `horizontalLift_unique`). Agreement was exact on all nine. That is what
  lets me report "two carriers" rather than "my new tool says two carriers."
- **Self-testing the gate in all three directions** before landing it: empty list → fires
  `NEW carrier`; list padded with an existence-only declaration → fires `STALE
  acknowledgement`; exact list → passes. A guard that has only ever been observed passing
  is indistinguishable from a guard that is broken.
- **Reading the Lean source instead of estimating.** I expected a 774k-declaration sweep to
  be too slow to run per-build. `Lean/Util/CollectAxioms.lean` shows that since the
  `exportedAxiomsExt` extension, axiom closures are **pre-computed at olean-export time**,
  so `collectAxioms` on an imported declaration is a binary search. The sweep costs ~3 s.
  The performance objection I was about to design around did not exist.
- **Staging file-by-file rather than `git add -A`.** `CrossChartLift.lean` carries another
  session's uncommitted Layer-7 Stage-4 work in this same tree; a blanket stage would have
  swept it into a commit whose message says nothing about it — the exact accident s787
  documented when `16452da21` absorbed twelve files belonging to a parallel session.

## What didn't work

**My first `sed` replacement matched 2 of 7 docstring sites** because I wrote the pattern
from the file I had read (`GapCorrectnessComputation`, where `See docs/...` starts a line)
and applied it to one I had not (`GapCorrectnessFrames`, where it is mid-sentence). The
same shape as the session's headline finding, at one-thousandth the stakes: a pattern
written from the case in front of me, generalized without checking. It reported `0
replaced` and was caught immediately — because I printed the count.

**I did not repair the two vacuous theorems.** The honest repair is to restate them over
the ODE *properties* as hypotheses — exactly the idiom s787 used for
`ode_axiom_pair_unsatisfiable`. That changes public signatures with live consumers, and
this surface has now produced one wrong call by 787 and a second one that I merely made
visible. Filed, not taken.

## Proof patterns discovered

1. **A guard for a defect that cannot yet be fixed must be two-sided.** One-sided
   ("nothing new may join") degrades into a permanent suppression list the moment the
   underlying defect is repaired — the names stay, meaning nothing, excusing nothing, and
   nobody notices. `assert_axiom_cooccurrence_confined` also fails when a *listed* name
   stops carrying both, so a genuine repair is forced to update the list. This is the
   `assert_uses_axiom_matching` positive-control idiom generalized: **every suppression
   entry should be a live claim, not a permission slip.**

2. **Report the denominator or the numerator is meaningless.** `#axiom_cooccurrence` prints
   `scanned` next to the offender list on purpose. "No co-occurrences found" and "nothing
   was looked at" produce identical output otherwise, and the second is the failure mode
   that makes a silent instrument worse than none.

3. **The word "checked" is a higher-priority audit target than a bare claim.** A bare claim
   invites verification; a claim wearing `(checked: …)` forecloses it. Session 787's
   sentence was believed *because* of that parenthetical. Grep governance documents and
   commit messages for "checked", "verified", "confirmed" with the same suspicion the
   project already applies to "the kernel cannot" and "requires".

4. **The refuting evidence is often already in the repository.** `Connection.lean`'s own
   docstring says *"applies `horizontalLift_unique` to show the chosen lift from
   `horizontalLift_exists` agrees"* — it names both carriers in English, three hundred
   lines below the axiom it was said not to use. The `assert_no_sorry` comment at the
   bottom of the same file says `-- proved via horizontalLift_unique + const path`. The
   claim was written from the call graph **as designed**, never from the code as built.

## Difficulty calibration

- **The co-occurrence guard**: rated MEDIUM going in (whole-environment metaprogramming,
  memoized DFS expected), actually EASY — Lean ≥4.30's pre-computed closures made the naive
  `collectAxioms`-per-declaration loop fast enough, so the memoization I had designed was
  never written. `medium → actually easy`.
- **The docstring lint**: rated TRIVIAL, actually TRIVIAL, but *seven* sites rather than the
  two the first pattern caught. `trivial → trivial`, with a scope error inside it.
- **The finding itself**: I predicted the guard would pass on its first run and land as
  cheap insurance. It failed, and the failure is the session. `expected` a null result,
  `actual` result was two vacuous theorems — the fourth consecutive session in which a
  pre-registered expectation about this arc was wrong, matching the narrative's "0-for-5 on
  named risks" record.
- **`parallelTransport_const_loop`** as a repair target: rated `unknown`, actually
  `hard → very-hard` — not tactically, but because the fix is a signature decision with
  nine dependents, i.e. governance-hard rather than proof-hard.

## Literature

- **Kobayashi, S. & Nomizu, K.**, *Foundations of Differential Geometry*, Vol. I (1963),
  Proposition II.3.2 — the classical statement both vacuous theorems assert. Worth stating
  plainly: the mathematics is not in doubt, only this repository's warrant for it.
- **de Moura, L. & Ullrich, S.**, *The Lean 4 Theorem Prover and Programming Language*,
  CADE 28 (2021), DOI 10.1007/978-3-030-79876-5_37 — the `CommandElabM` / environment-access
  machinery the sweep is built on.
- **leanprover/lean4 issue #14576**, *"Kernel accepts wrong-structure projections, allowing
  an axiom-free proof of `False`"* (https://github.com/leanprover/lean4/issues/14576) — a
  useful bound on what this session's guard can promise. There, an adversarial metaprogram
  derives `False` while `#print axioms` reports *no* axioms at all. My guard reads axiom
  closures, so a contradiction that never surfaces as an axiom is outside its reach. It
  contains one *named* inconsistency; it is not a consistency checker, and the module
  docstring says so in those words.
- **AXLE: A Cloud Infrastructure for Lean 4 Theorem Proving Utilities**, arXiv:2606.26442 —
  already wired into this project (`scripts/axle.py`); its `disprove` mode is the
  counterexample-side complement to this session's closure-side check.

## Formalization insights

Formalizing the question *"is this proof evidence for its statement?"* forces a
distinction that prose lets you skip. **Sorry-free, non-conditional, non-discharged,
non-vacuous, and every axiom it uses individually sanctioned** — `parallelTransport_const_loop`
satisfies all five and proves nothing. Every honesty instrument this project owns reads a
proof *body* or a closure *membership*; not one reads whether the closure's contents are
mutually satisfiable. So the strongest bucket we have, `proof_kind: genuine`, is exactly
where such a proof lands.

The second insight is about where the guarantee actually lives. `assert_no_sorry
parallelTransport_const_loop` passes, and its passing is *true* and *uninformative*. A
mechanical check is only as strong as the failure mode it was designed against, and this
one was designed against `sorryAx`. The comment now sitting above it in `Connection.lean`
says so, because a passing assertion next to a vacuous theorem is precisely the kind of
sentence that gets inherited rather than tested.

## In plain language

Two chemicals sit on a shelf. Either one alone is safe; combined in a single container
they explode. Nobody can remove either bottle yet, so the standing rule is that no recipe
may call for both. Last session's inspector wrote on the clipboard: *"checked — no recipe
uses both."*

This session read every recipe in the building — all 774,015 of them — and found two that
do. The kitchen has been running them.

The two dishes are real dishes; the recipes describe food that genuinely exists and that
other cooks make safely elsewhere. What is missing is any reason to believe *these*
instructions produce it, because instructions derived from a contradiction can say
anything at all. Nothing was thrown out. Both dishes are now labelled, the clipboard is
corrected, and — the part that lasts — the door now counts the recipes itself, and refuses
to open if a third one ever calls for both bottles, or if one of the two labelled ones
quietly stops.

Where it breaks: an "explosion" here is silent — an unsound library keeps compiling and
keeps looking correct, which is the whole reason a mechanical check is needed. And the two
bottles are not symmetric: the existence axiom is the over-strong one, collapsing to a
claim about every path over every bundle, while uniqueness is close to the intended
mathematics.

Analogy confidence: 88/100

## How this connects to the mass gap

`horizontalLift` is charter **Layer 7** — the horizontal-lift ODE under
`docs/YANG-MILLS-CONSTRUCTION.md`, and the road that `parallelTransport`, `holonomy` and
ultimately curvature and the Yang-Mills pipeline run on. The two vacuous theorems are not
on the Clay critical path today (`Curvature.lean`, `GaugeTransformation.lean` and the four
other importers use only the static `ConnectionForm` structure, never transport). But the
*axioms* are, and the Layer-7 program of sessions 783–787 exists to replace them with
built mathematics.

This session sharpens what that program has to deliver. The inconsistency is not an
accident of one axiom's phrasing: horizontality is a claim about `Classical.choose`, so it
is **blind to the bundle**, so no bundle-side hypothesis can repair it — s787 proved that
as `horizontality_bundle_independent`. The `mfderivWithin` restatement is the only route
that removes the cause, and it now has two named beneficiaries whose proofs it must
restore, not merely an axiom to retire.

## Sorry status changes

**None.** No sorry was opened or closed; open stays at 7 (+1 orphan), permanent at 26,
done at 684. This session moved *warrants*, not sorrys — which is exactly the category the
counts do not track. Two declarations inside the published `genuine: 591` are now known
not to be genuine, and `prop-2026-08-05-002` asks what the taxonomy should do about it.
I did not retag them unilaterally: that changes a number the dashboard and the papers
publish, and none of the existing buckets fits (`vacuous` is defined in-tree as a disclosed
definitional `rfl` / `True`-conclusion tautology, which misdescribes this mechanism).

## What should happen next

1. **`prop-2026-08-04-007` needs a decision, and its urgency has changed.** It reads as
   "latent defect, bounded, nothing currently broken." The truth is "live defect, two
   vacuous theorems in the tree, bounded only because a build guard now says so."
   `prop-2026-08-05-001` carries the correction.
2. **Restate `parallelTransport_const_loop` and `holonomyGroup_one_mem` over the ODE
   properties as hypotheses** — the honest repair, and the idiom already used for
   `existence_property_forces_zero` and `ode_axiom_pair_unsatisfiable`. Both become
   conditional theorems with real content, and the guard's list empties on its own. Blocked
   only on the signature decision.
3. **Decide the honest-count question in `prop-2026-08-05-002`** — new `proof_kind` value,
   reuse `vacuous` with a tag, or leave the counts and rely on the in-source warnings. I
   lean *reuse-with-tag* now (`genuine 591 → 589`, `vacuous 1 → 3`) and *new value* once the
   axioms are repaired, at which point the bucket empties by itself.
4. **Point the sweep at the rest of the axiom base — as research, not cleanup.** 163 source
   axioms is 13,203 pairs. I have measured exactly one and am claiming nothing about the
   others. A tractable first cut: pairs that already co-occur in some closure, which the
   existing machinery can enumerate cheaply, since a pair that never meets cannot hurt
   anyone even if inconsistent.
5. **Mischa's standing queue, now nine** — the six standing items, the keyring credential,
   plus `prop-2026-08-05-001` and `-002` from today. `prop-2026-08-02-005` (the sorry-db
   guard erasing all 26 `permanent` tags) reproduced for the **fourth** time this session:
   the guard ran `sorry-scan.sh`, permanent tags went 26 → 0 in the working tree, and I
   restored them with `classify-proof-kind.py` by hand again.
6. **Layer-7 Stage 4** remains the fresh mathematics, unchanged from s786's plan —
   transport then splice, `coord_eq_coord_mul_transition` as the transport.

## Session audit

- **Full `lake build` clean**: 8,673 jobs, exit 0, `Found 0 errors in 10149 declarations
  (plus 12338 automatically generated ones) with 6 linters`. Total `error:` lines across
  the entire build output: **0** — down from the 7 the briefing reported, which were
  docString-linter warnings all along.
- **Guard live** in `PhysProof.lean`, sweeping 774,015 declarations on every build (~3 s).
- **Files rebuilt, verified by mtime** rather than assumed: `Connection.olean` (13:54:11)
  post-dates `Connection.lean` (13:53:58); same for `BundleHorizontalLift` and the root.
- **One commit**, `23c06e6fb`, pushed. Staged file-by-file rather than `git add -A`, per the
  concurrent-committer hazard — `CrossChartLift.lean` carries another session's uncommitted
  Stage-4 work and was left alone.
- **`.sorry-db`**: rebuilt with **scan then classify**; 26 `permanent` tags verified intact
  afterwards, distribution byte-identical to `HEAD` apart from 10 line-number shifts and the
  new `axiom_cooccurrence` dashboard node. `meta.vacuous_count` is written by
  `end-session.sh` and restored at close-out.
- **Two proposals filed**, both level 2, neither executed: `prop-2026-08-05-001`
  (soundness correction), `prop-2026-08-05-002` (honest-count taxonomy).
- **Not done**: the repo-wide `native_decide` sweep (s787's own #1, 42 sites retained), and
  Charter Layer 6 (Killing–Cartan). Both deferred to the finding that arrived first.

## Post-close correction — the close-out commit swept another session's file

Written after `session-loop.sh resume` had already run and pushed.

The loop's close-out commit **`9f9462ee6`** absorbed
`PhysProof/Geometry/FiberBundle/CrossChartLift.lean` — **not this session's work**. It
belongs to the parallel Layer-7 Stage-4 session: eight insertions, four deletions, turning
`local instance : MulAction G (ℝ × G)` into a `scoped instance` and rewriting its docstring
to record that the compiler *confirmed* the `Prod.mulAction` diamond rather than merely
predicting it. Good work, correctly committed, described nowhere in the message that carries
it.

The cause is `end-session.sh` blanket-staging the working tree. Both of my **manual**
commits this session staged file-by-file and swept nothing — the file was still dirty and
untouched immediately before I invoked `resume`. So the discipline lived in the operator
and not in the script, which is the worst place for it, because the script is what runs
unattended.

This is the **second reproduction in two consecutive sessions**: s787's `16452da21`
absorbed twelve ItFromBit files the same way, and that session documented it under *"The
sweep landed under another session's commit message."* Its stated mitigation was to commit
in smaller, faster batches — an operator habit. Two sessions later the same script did the
same thing to a different session. Filed at source as `prop-2026-08-05-003`.

Nothing is lost: the content is committed, correct and pushed — `lake build` is clean and
the swept edit is an improvement (`scoped instance` is the right call, and its new docstring
cites an actual elaboration failure rather than a predicted one). What is corrupted is the
**record** — `git blame`, session attribution, and any future reconstruction of which
session produced which mathematics. Both commits are pushed, so per AUTONOMY Level 4
neither may be rewritten. This paragraph is the accounting, in the same place and for the
same reason s787 wrote its own.

One more artifact worth naming, since it is the third mtime-as-content instance today:
CLAUDE.md's auto-generated block closed the session with *"Build not verified at session
end (.lean files changed after the last verified clean build)."* No `.lean` file was
content-dirty; `SU2Irreps.lean` is git-clean with an mtime roughly half an hour in the
future. The loop's own next build step reported **clean** two minutes later. The heuristic
reads timestamps, and one of the clocks is wrong.
