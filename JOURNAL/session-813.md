# Session 813 — 2026-08-12

## Goal

The meta-review opened `prop-2026-08-12-006` marking **critical drift**, and
one item in it was substantive: `silent_findings.axiom_discharged = 1` against
a must-be-0 invariant held since session 273. It had been 1 since s798 —
fifteen sessions — and no session had named the declaration.

**Outcome:** found, diagnosed, repaired, and tripwired. The invariant is back
to 0/0/0 and the numbers moved in the disclosing direction. 0 sorrys closed;
none targeted.

## What we proved

No Lean theorems. One infrastructure repair, one false docstring retired, one
guard added and tested against a deliberately-broken state.

## What we found

**The declaration:** `jost_cpt_theorem` (`CPTTheorem.lean:1486`). Its terminal
`exact hD.2` makes the conclusion *verbatim* the second conjunct of axiom D
(`wightman_reconstruction_antiunitary_axiom`). Ingredients A/B/C construct D's
input — real work, including the sorry-free `negI_in_identityComponent` brick
inside C — but input-construction does not supply the warrant for the
operator-level conclusion, which D asserts whole.

**The root cause, and it is a one-sided wiring.** s797 added
`detect-conclusion-defeq-axiom.py` — the *semantic* detector, built precisely
for discharge that dodges the first-token syntactic pattern — and wired its HIGH
findings into `classify-proof-kind.py`'s `axiom_discharged_set`. It never wired
them into `register-axiom-discharged.py`, which read only the syntactic report.
So a finding that **only** the semantic detector sees could never be registered,
and the invariant could never be restored for that class.

The registrar's own success message was the tell: *"Nothing to register — all 71
findings already tracked."* True, and about the wrong 71.

**And the declaration carried a classifier-evasion argument.** Its docstring
read: *"Why this is a genuine theorem and not an axiom dispatch … so
`detect-axiom-discharge.py` (which matches `(exact|apply|refine) <axiom_name>`
at the first tactic line) will not flag this."* Every clause of that is true.
The conclusion does not follow. Reasoning about which detector fires is not a
warrant for `genuine`; it is a description of a detector's reach.

s797 had already written the correct verdict in a `-- CLASSIFICATION (corrected
s797)` comment **below** that docstring. The comment was right, nothing
consumed it, and the false paragraph sat above it for fifteen sessions. That is
the `docstring_is_a_proposition` failure with an unusual twist: the correction
existed and lost to the prose it was correcting, because only the prose is what
a reader meets first.

## What we advanced but didn't complete

- **The theorem is still axiom-discharged**, and honestly so. Making it genuine
  needs axioms A and D retired — distributional Paley–Wiener for
  `forwardLightCone` support, and GNS-style Wightman reconstruction for
  non-C*-algebraic positive functionals. Both are real charter-layer gaps, not
  session work.
- **The rest of `prop-2026-08-12-006` is untouched**: the emission averages
  (manual 3.8/15 over 20 sessions, dragged by the driverless ones) and the
  level-4 force-push marker, which is the s749 self-report and needs Mischa's
  disposition rather than mine.

## What worked / what didn't

**Worked — reading the registrar's success message as evidence.** "Nothing to
register — all 71 findings already tracked" is a sentence that sounds like a
clean bill of health and is really a statement about one input. The count in
the message was the clue: the classifier's union is 81.

**Worked — probing the guard with a known-bad state before trusting it.** I
deleted the `jost_cpt_theorem` entry from a copy of `.sorry-db`, ran
`--strict`, confirmed exit 1 with the declaration named, and restored. A guard
that has only ever been run against a passing state is a guard of unknown
polarity (`guards_green_because_blind`, s789).

**Worked — checking which direction the numbers move.** The repair raises
`axiom_discharged` 80 → 81 and headline done 681 → 682 while leaving `genuine`
at 580. That is the signature of a disclosure fix rather than an inflation: if
`genuine` had moved up, the repair would have been the wrong one.

**Didn't work — nothing failed**, but the session is a standing reminder that
the previous fifteen didn't look either. The metric was in the briefing's
governance capsule every session as `silent: 1 ⚠`.

## Proof patterns discovered

**A detector wired into the classifier but not the registrar is worse than an
absent detector.** An absent detector reports nothing and nobody believes the
count. A half-wired one reports a finding into a metric and simultaneously
guarantees the metric can never be cleared — so the number becomes permanent
noise, and permanent noise is what people learn to skip. Fifteen sessions of
`silent: 1 ⚠` in the briefing is the evidence.

**When two sources feed one set, print the per-source census on every run.**
The repair's tripwire is not a new detector, it is making the *shape of the
input* visible: `syntactic=71 conclusion-defeq-high=10 union=81` on every
invocation, plus an explicit note when a report is present but contributes
zero. A source that silently drops to 0 now shows up in the `make end` log
rather than in a metric nobody reads.

**A correction that lives below the thing it corrects loses.** s797 wrote the
right verdict in a comment under a docstring that said the opposite, and the
docstring won for fifteen sessions. Corrections belong *in* the claim they
correct, not beneath it.

## Difficulty calibration

Priced as "the natural target for the next iteration" with no estimate. Actual:
about an hour, and most of it was locating the finding rather than fixing it —
the classifier reports a *count*, and every path from count to name went
through reading its source. A metric that names no instance costs a session's
worth of archaeology every time someone takes it seriously, which may be part
of why nobody had.

## Literature

- Jost, *Helv. Phys. Acta* 30 (1957) 409–416; Streater & Wightman, *PCT, Spin
  and Statistics*, Thms 4-3, 4-4 — the theorem whose formalization is
  axiom-discharged here, and the two ingredients (A, D) that remain axioms.
- No new mathematics; the honest citation is internal —
  `docs/AUDIT-PROTOCOL.md` on the fabrication-versus-staleness axis, and
  `docs/AXIOM-DISCHARGE-PROTOCOL.md` on what discharging honestly requires.

## Formalization insights

**What the tree forced precision on.** The honest-count framework's force comes
from the numbers being *derived*, not asserted — and this bug shows the
derivation has a second half nobody audits. The classifier computes the union
correctly; the registrar makes it true in the ledger. A framework with a
correct classifier and a stale registrar reports a number that is right about
the world and wrong about itself.

**What was surprising.** That the fix moved the headline *done* count up. My
instinct was that repairing an honesty defect should shrink a number. It
shrinks the number that flatters — here `genuine` held at 580 while
`axiom_discharged` grew — and the total grew because a real declaration had
been invisible to the ledger entirely.

## In plain language

The library keeps a count of theorems whose proof is really just "an axiom says
so". A separate program is supposed to notice such theorems and write them into
the ledger. Two years of that worked fine, and then someone added a second,
smarter detector — one that catches proofs which reach the axiom through a few
intermediate steps rather than in a single line — and taught the *scoreboard*
about it without teaching the *clerk*.

The result: the scoreboard could see one such theorem and the clerk could never
file it, so a warning light stayed on for fifteen sessions with nobody able to
turn it off by legitimate means. The theorem itself, meanwhile, carried a note
explaining that it was a real proof — and the reason it gave was that the old
detector wouldn't catch it. Which was true, and is not a reason.

Analogy confidence: 92/100
Breaks down where: "warning light" suggests something that demands attention;
the metric was a single digit in a governance capsule, which is closer to a
number on a dashboard nobody reads than to a light. That difference is most of
why it lasted.

## How this connects to the mass gap

`jost_cpt_theorem` is on the Wightman-axioms road, and CPT is a structural
input to the reconstruction chain the mass-gap statement rides. Nothing about
the mathematics changed today. What changed is that the honest count now
includes it: one more of the 682 "done" declarations is openly an axiom
invocation rather than quietly one, and the two axioms it rests on (A and D)
are named charter gaps rather than an unexamined "genuine".

## What should happen next

1. **The rest of `prop-2026-08-12-006`** — the emission averages and the
   level-4 force-push marker. The second is Mischa's disposition, not mine.
2. **Make the metric name its instance.** `silent_findings` reports counts. A
   `silent_findings_detail` list would have turned this session's archaeology
   into a grep. Cheap, and it is the general form of today's lesson.
3. **`pexp-809-01` (~s813, now due)**, **`pexp-810-01` (~s814)**,
   **`pexp-811-01`** already recorded early.
4. **For Mischa:** `prop-2026-08-08-006`, `-005`, `-003`, `-001`, `-002`,
   `prop-2026-08-12-004`, `-005`, `-006`, `-007`. Queue of 13.

## Open questions

- How many other declarations carry an argument of the form "this is genuine
  because detector X does not flag it"? The 2026-08-06 audit found three on
  millennium closures; this is a fourth, on a different road, found by
  accident. That is now four instances of a shape nobody is sweeping for.
- The correction-below-the-claim failure is mechanically detectable: a
  docstring asserting a proof_kind, with an in-source comment beneath it
  asserting a different one. Worth a detector, or is it too rare?

## Sorry status changes

None open. One previously-untracked declaration registered as done /
axiom_discharged: `jost_cpt_theorem`. Headline done 681 → 682, axiom_discharged
80 → 81, genuine unchanged at 580, silent 0/0/0.

## Session audit

- Full build green: 8680 jobs, exit 0.
- `register-axiom-discharged.py --strict` verified against a deliberately
  broken `.sorry-db` (entry removed): exit 1, declaration named. Restored.
- Per-source census now prints unconditionally:
  `syntactic=71 conclusion-defeq-high=10 union=81`.
- `classify-proof-kind.py` re-run: `silent_findings` 0/0/0.

## Files modified

- `scripts/register-axiom-discharged.py` — two sources, census, `--strict`
- `PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` — the retired paragraph
- `.sorry-db`, `.proof-kind-summary.json`
- `JOURNAL/session-813.md`, `JOURNAL/session-813.svg` (+ mobile twin)

## Activity log highlights

`discovery` on the one-sided wiring; `counterexample` on the classifier-evasion
docstring; `milestone` on the invariant returning to 0 with the direction of
travel named (disclosure up, `genuine` unchanged).
