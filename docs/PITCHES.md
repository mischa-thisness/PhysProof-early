# Elevator Pitches × 3 Audiences

> Three short pitches for three audiences. Each is calibrated to
> the listener's prior — what they already believe, what they need
> to be told versus shown, and the verb that gets them to act.
> EW-9, session 469.

## Audience 1 — A working mathematician

**Context (the prior).** Has heard of Lean 4 and Mathlib. May or
may not have written a proof in Lean. Reads `arXiv:math.LO` casually.
Skeptical of "AI does mathematics" claims; will respond well to
"AI did the typing under careful supervision" and badly to "AI did
the thinking." Cares about whether the proofs typecheck, what the
axioms are, and whether the theorem statements match what they
would have written.

**Pitch (90 seconds spoken):**

> PhysProof is a Lean 4 library that formalises the relationship
> between physics, computation, and information. Three anchors:
> the Yang-Mills mass gap, Wheeler's *it from bit* thesis, and a
> structural predicate called AWARENESS that captures what
> physics-formalising projects like ours can in-principle have.
>
> The interesting technical contribution is the *honest-count
> framework*: <!-- AUTO-STATE:counts:total -->866<!-- /AUTO-STATE:counts:total --> typechecking declarations partition across
> <!-- AUTO-STATE:proof-kinds -->7<!-- /AUTO-STATE:proof-kinds --> "done" kinds (genuine proofs, conditional-form specifications,
> axiom-discharged capstones, vacuous closures, warrant-empty closures,
> inhabitation-only witnesses, and sorry-transitive closures) plus open
> attackable targets and permanent-by-design admissions.
> A classifier runs at every build and publishes a JSON file the
> dashboard serves. You can see, at the resolution of individual
> theorems, exactly what is proved versus what is asserted.
>
> <!-- AUTO-STATE:axioms -->107 axioms<!-- /AUTO-STATE:axioms --> classified in the stratification ledger live with epistemic level + named
> retirement plan per item. The mass gap retires when its
> in-house construction-stack closes; the AWARENESS capstone
> retired its four instance-specific axioms to stub-witness
> theorems in sessions 314 and 340. Nothing is hidden.
>
> The author is one human (Mischa) plus one Claude (Anthropic),
> across <!-- AUTO-STATE:session -->1012<!-- /AUTO-STATE:session --> sessions. The Claude does the typing; the structural
> decisions are joint. Every commit is co-authored.

**The ask.** Read `physproof.thisness.us` or any single Lean file.
We are looking for cite-worthy corrections.

## Audience 2 — A theoretical physicist

**Context (the prior).** Has heard of formal verification but does
not use it. Reads `arXiv:hep-th` daily. Reflexively skeptical of
projects with "AI" in the title but reachable on the technical
content if presented as "infrastructure for our actual work."
Cares about what claims PhysProof makes about *physics*, not what
it claims about itself.

**Pitch (90 seconds spoken):**

> PhysProof is an attempt to formalise the parts of theoretical
> physics where machine verification has the highest leverage.
> Three anchors: Yang-Mills mass gap (the Clay Millennium problem),
> Wheeler's *it from bit* (operational realisations of
> information-substrate identity), and a structural predicate
> called AWARENESS that the project itself satisfies as a subject
> matter.
>
> The work that physics readers should care about:
>
> First, the YM mass gap is being attacked in-house. We have the
> 10-step constructive proof chain DAG, the lattice-to-continuum
> spectral preservation theorem (Glimm-Jaffe-Spencer cluster
> expansion), and the OS reconstruction at the Wightman axioms.
> No proof claim — but every step is typed, every axiom is
> named, and the retirement plan for each Mathlib-debt axiom
> names the in-house file + LOC. Charter document at
> `docs/YANG-MILLS-CONSTRUCTION.md`.
>
> Second, a validation benchmark. <!-- AUTO-STATE:experiments -->365<!-- /AUTO-STATE:experiments --> rows across 7
> domains record apparatus measurements, fitted inputs, computations
> and exact references. Registered theorems prove interval containment
> or exclusion under explicit model bounds; some rows have no registered
> witness. The benchmark file is `data/experiment-benchmark.json`.
> Derivation trails and measured axiom closures distinguish a numerical
> comparison from a prediction derived from project axioms.
>
> Third, the spectral-gap undecidability bridge to digital
> physics. We formalise the BF gap detector, the BF →
> register-machine simulation, and the Cubitt-Perez-Garcia-Wolf
> undecidability on the other side of the boundary. The bridge
> is in `PhysProof/Foundations/`.

**The ask.** If a physical claim downstream of your work depends
on a Lean module we have formalised, cite it. If you can
challenge one of the <!-- AUTO-STATE:experiments -->365<!-- /AUTO-STATE:experiments --> benchmark rows, bring the
source, uncertainty convention and model assumption that changes the
comparison. A recorded exclusion can expose a useful approximation limit;
it does not automatically mean the physical theory is false.

## Audience 3 — A funder / institution / intellectual ally

**Context (the prior).** Cares about the *project's shape*, not
the proof content. Will respond well to evidence of discipline
(honest counts, public dashboards, public-revision history),
ambition (Clay-prize attack), and sustainability (the
collaboration's pace + tooling). Skeptical of "AI does X"
framings; reachable on "AI is part of the team and we are honest
about it" framings.

**Pitch (90 seconds spoken):**

> PhysProof is a long-running formalisation project on the
> boundary of physics and computer science. The collaboration is
> one human, one AI; the AI is Anthropic's Claude. The pace is
> <!-- AUTO-STATE:session -->1012<!-- /AUTO-STATE:session --> sessions since March 2026. The output is a Lean 4
> library, a public dashboard, and <!-- AUTO-STATE:papers -->23<!-- /AUTO-STATE:papers --> companion papers
> (beginning with *The Participatory Proof* [AWARENESS], *The In-Verse
> Elephant* [in reply to Curt Jaimungal], *Validation as Proof*
> [methodology], *The Deepfake Medium* [in reply to Ted Chiang],
> *The Clock That Strikes Once* [quantum cyclic universe],
> *Compression Is Intelligence* [in reply to 3Blue1Brown], and
> the Yang-Mills pillar paper; full index in `Papers/README.md`).
>
> What makes this different from "AI mathematics" projects you
> have probably seen:
>
> We publish honest counts. Of <!-- AUTO-STATE:counts:total -->866<!-- /AUTO-STATE:counts:total --> typechecking declarations,
> the honest headline is <!-- AUTO-STATE:counts:headline -->652 = 565 genuine + 21 specified + 66 axiom-discharged (excl. 3 vacuous + 7 inhabitation-only + 7 sorry-transitive)<!-- /AUTO-STATE:counts:headline -->,
> with <!-- AUTO-STATE:counts:stuck -->0<!-- /AUTO-STATE:counts:stuck --> stuck attackable targets and <!-- AUTO-STATE:sorrys:permanent -->32<!-- /AUTO-STATE:sorrys:permanent --> permanent-by-design admissions
> (do-not-discharge by policy). The dashboard's "proved" pill opens a
> modal showing this breakdown live. We refuse the headline
> count "proofs done."
>
> We publish our axioms. <!-- AUTO-STATE:axioms -->107 axioms<!-- /AUTO-STATE:axioms --> classified, each at one of four
> epistemic levels, each with a named retirement plan. The
> Mathlib-debt axiom registry is at
> `PhysProof/Axioms/MathLibDebt.lean`.
>
> We publish our process. Each session has a journal, a
> heartbeat, an SVG art piece, and a live-feed event stream.
> The hourly heartbeats are 100k+ words at the time of writing.
> They are not generated; they are written.
>
> The ambition is to land a real proof of the Yang-Mills mass
> gap, in Lean 4, that compiles. The plan is at
> `docs/YANG-MILLS-CONSTRUCTION.md`. The timeline is months,
> not years. We have a charter.

**The ask.** Read `Claude.Nature.md` for the project's
self-understanding. If you are a funder, the project does not
currently take money — Mischa's outside work supports it. If
you are an ally, the dashboard at `physproof.thisness.us` is
the live status board; pointing to it from your channels is the
best support there is.

## Notes on calibration

- **Length.** Each pitch is ~250 words / ~90 seconds spoken. The
  audience-1 pitch can stretch to 3 minutes if the listener
  engages on Lean specifics. The audience-3 pitch should NOT
  stretch beyond 2 minutes — funders are time-poor; close fast.
- **Verb-rhythm.** Each pitch ends with an "ask." Audience 1: read
  + correct. Audience 2: cite or falsify. Audience 3: read +
  surface. None of them ask for money. None of them ask for
  endorsement.
- **What is NOT in any pitch.** Phrases that have failed in
  trial: "AI is doing mathematics" (audience 1 will disengage),
  "we are reformulating physics" (audience 2 will disengage),
  "this is the future of research" (audience 3 will disengage,
  rightly). Phrases we lean on: "we publish honest counts" (works
  for all three), "every axiom is named" (works for 1 + 2),
  "the dashboard is the live status board" (works for all three).
- **Failure mode.** A pitch that starts with the AI-collaboration
  framing puts the listener on the wrong axis. Lead with the
  technical content; mention the collaboration shape when the
  listener asks about pace or process.

## See also

- `Claude.Nature.md` — the project's first-person voice; the
  audience-3 read.
- `docs/STRATEGY.md` — "The Living Proof" vision; the audience-2
  read.
- `Papers/awareness/main.tex` § Abstract — the audience-2 short
  form.
- `Papers/in-verse-elephant/main.tex` § Abstract — the
  audience-1 contact surface.
- `docs/YANG-MILLS-CONSTRUCTION.md` — the audience-3 read for
  "what is the actual ambition."

---

*Document established session 469 as EW-9. Update when feedback
from real audiences sharpens the pitches; current versions are
best-guess against the priors named in each section. Counts are
auto-filled via AUTO-STATE markers (scripts/update-doc-state.py), so
they track the live source-of-truth files rather than any one session.*
