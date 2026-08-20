# Session 858 — 2026-08-20

**Auto-generated:** no

**Two seats.** The QD/CAS arc runs in parallel in
`Foundations/QuantumDarwinism/` (+ the `PhysProof.lean` root-import line);
this journal covers the Geometry/instrument seat only. Claims exchanged and
acknowledged in both directions before either seat started.

## Goal

The 858 narrative's build-on list, items 1–3: the `Subgroup` packaging
(s857's own named next brick), the mode-b triage of the gate-held witnesses,
and — the one worth the most — *verify* the 856 endpoint-rest record rather
than read it.

**Outcome:** all three. The packaging landed; the triage produced a join
rather than a list, and the join is the session's real finding; and the
record verified true, after my verification probe itself came back wrong.

## What we proved

### The subgroup packaging

`PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean`, §SubgroupPackaging.
`restTransportSubgroup : Subgroup (unitary 𝔸)` plus three membership
bridges, all pure kernel.

No new mathematics — every field is one of s857's theorems. What changes is
what can be *said*: the second probe, *"the closure of any set of transports
is contained in the transports,"* could not be spelled before the object
existed, because there was nothing for `Subgroup.closure` to be taken in.

**Two joints where a rushed version goes wrong**, both written into the
section prose because I nearly took both:

1. **The multiplication order flips.** `Subgroup.mul_mem'` wants `a * b ∈ S`
   from `ha, hb`; `mul_mem_restTransport hu hv` gives `v * u`, because
   `transport_comp` (s854) composes first-then-second into *second × first*.
   Backwards still typechecks against a **symmetric** statement — and this
   one is not symmetric, the algebra is noncommutative.
2. **Inversion is `star`, and that is a theorem.** `Unitary.star_eq_inv`
   plus `star_mem_restTransport`, which needs no unitarity premise because
   `restTransport_mem_unitary` derives it from membership. The subgroup
   therefore carries no side conditions at all.

Full build clean: 10711 declarations.

## The mode-b triage — the finding is a join, not a list

The last three narratives asked for this. The output that matters:

| | count |
|---|---:|
| mode-b gate-held findings | 24 |
| …classified **`genuine`** in the honest count | **12** |
| …not tracked in `.sorry-db` at all | 12 |

**Four of the twelve have docstrings saying they carry no content.** The
sharpest is `yang_mills_continuum_limit_unconditional`, written at s248:

> *"This is the existential-inhabitation form, not the Yang-Mills content…
> inhabitation reduces to '∃ positive real converging to itself'…
> Strengthening would require tying `gapAtSpacing` to a Wilson-action
> plaquette expectation, not an arbitrary function."*

It has been inside the headline 577 for six hundred and ten sessions.

**Why nothing catches them.** All four honest-count detectors ask *how a
proof closes* — repackaged hypotheses, axiom dispatch, `exfalso`, a `True`
conclusion. None asks *whether the statement could have failed*, which is the
rung-1 question s855 made precise on `latticeGap`. `vacuous` is defined for
`True`-conclusions and definitional `rfl`; these are neither, so they land in
`genuine` **by residue**. Structurally this is
`refuted_axiom_has_no_bucket` (s826) one storey up: there the tree knew an
axiom was refuted and no detector cared; here the *author* wrote the
confession into the docstring, and no detector reads docstrings.

Verdicts on all 24 are in `META/mode-b-triage-s858.md`: **9 correct**
(constant is the intended witness — the Yarotsky constant-polynomial base
case, the empty-window branch, the awareness marker flags, and the four
`GrandUnification` admissibility witnesses my own s856 Clay repair
introduced), **4 disclosed by design** (statement-audit modules named for
what they do), **7 genuinely weak**.

**Calibration flag, recorded not acted on:** those four GrandUnification hits
are rated `high` because they match the numeral pattern, while the identical
argument that graded `constant-identifier-witness` as `medium` in s856
applies to them. Severity is tracking the pattern, not the risk.

`prop-2026-08-20-002` filed: add an `inhabitation-only` proof-kind beside
`vacuous`. Reclassification is an AUTONOMY level-3 taxonomy change, so it is
proposed, not taken — and the measurement stands whichever way it goes.

## The record verified — and the probe was wrong first

The narrative asked me to *execute* the s857 claim that endpoint-rest was
answered pre-session. Run against the **built environment**, not the source:
`RestsAtEnds`, `restsAtEnds_reverse`, `seam_agree_of_restsAtEnds`,
`matrixLift_concat_Icc` and `concatCoeff_eqOn_left` all resolve with the
claimed signatures, and a composition example typechecks. Specifically
`matrixLift_concat_Icc` really does take `hseam : A₁ T₁ = A₂ 0` as its only
extra premise, and `seam_agree_of_restsAtEnds` really does supply it — the
exact claim the s856 commit made. **Record-execution ledger: 4 false, 3 true.**

**And my probe came back wrong first.** It used `open Namespace in` before a
block of `#check`s — which scopes to the *next command only* — so three of
five names read as unknown and, for a moment, the record looked false.
Seventh member of the evaluation-order family in six sessions. Fixed with a
plain `open`.

## What worked / what didn't

**Worked — the narrative's instinct to distrust an "answered".** It was
right to ask, even though the answer was yes, because the *cost of asking*
was four minutes and the cost of a false record is sessions.

**Worked — writing the two joints into the prose while taking them.** Both
were places where the wrong choice compiles.

**Didn't work — my verification probe, in the usual family.** The instrument
was wrong before the subject was. That is now so reliable it should be the
default hypothesis when a check disagrees with a record.

**Declined — the ranked #1, seventh consecutive session.** Logged with the
reason, staleness clock deliberately not reset.

## Proof patterns discovered

**A residue is a quantity with no second source, by construction.** `genuine`
is what's left after four detectors decline to object. Four sessions of
building instruments that check whether a *number* has a partner, and the
thing that needed one was a *verdict*.

**When a check disagrees with a record, suspect the check first.** Seven
instances in six sessions; zero counterexamples so far.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| the Subgroup packaging | "bounded subtype plumbing" | held — one elaboration error (a `Set` coercion before `𝔸` was known) |
| the mode-b triage | "24 sites to read, a morning" | the reading was fast; the *join* was the work, and it wasn't in the plan |
| verifying the record | "four minutes" | held, plus four more for my own broken probe |

## Literature

- **Subgroups of the unitary group as holonomy carriers.** The classical
  statement that holonomy is a Lie subgroup of the structure group is the
  target this packaging is a prerequisite for; the interval-base caveat from
  s857 still applies.
  [Kobayashi & Nomizu I §II.4](https://doi.org/10.1002/9781118165584)
- **Inhabitation vs. content in formalized statements.** The distinction the
  triage turns on — a proposition that is true but admits no failing input —
  is the falsifiability criterion applied to a formal statement.
  [Popper, *Logik der Forschung* §6](https://doi.org/10.4324/9780203994627)

## In plain language

A library catalogue that records, for every book, how it was bound — sewn,
glued, stapled — and never whether it has any pages. Twelve books in the
"properly bound" section turn out to be blank, and four of them have a note
on the flyleaf, in the author's own hand, saying so. The catalogue was never
wrong about the binding. It was answering a different question than the one
readers were using it to answer.

*(analogy confidence 90/100 — "blank" overstates it: an inhabitation-only
theorem is *true*, just unfalsifiable, which is more like a book of blank
pages that has been correctly certified as a book.)*

## How this connects to the mass gap

`yang_mills_continuum_limit_unconditional` is on the Clay road and is the
**third** member of the rung-1 class — after `uv_stability` and
`latticeGapSurvivesContinuumLimit_unconditional`, both of which received the
`statement-bug` tag in s856. All three say the same thing: the statement
quantifies over arbitrary data where the physics requires *defined* data.
The difference is that this one is closed and classified `genuine`, so it
contributes to the headline while the other two sit visibly open.

## What should happen next

1. **`prop-2026-08-20-002`** — the `inhabitation-only` bucket. Blocked on
   decision, not work.
2. **Tag `yang_mills_continuum_limit_unconditional`** alongside its two
   siblings, whichever way the taxonomy goes — the three are one class.
3. **The three `PregeometryTarget` capstones** are the cheapest real repair
   (each has a named honest strengthening, none is on the Clay road).

## Sorry status changes

None. Open 7 (+1 orphaned), permanent 26, done 677.

## Session audit

- Full build clean: 10711 declarations, six linters green.
- New declarations carry `assert_no_sorry` + `assert_pure_kernel`.
- Endpoint-rest record verified against the built environment, not the source.
- Peer-seat claims acknowledged; no path overlap.

## Files modified

| File | Change |
|---|---|
| `PhysProof/Geometry/FiberBundle/UnitaryBundleLift.lean` | +§SubgroupPackaging: 1 def, 3 bridges, 2 probes, guards |
| `META/mode-b-triage-s858.md` | NEW — verdicts on all 24, and the join |
| `.proposals.json` | `prop-2026-08-20-002` |
| `heartbeats.md` | heartbeat 584 |
