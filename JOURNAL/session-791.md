# Session 791 — the clause has nowhere to live

## Goal

The wall rotation surfaced `haagKastler_is_lcqft_on_minkowski_unconditional` — 28 prior
attempts, FATIGUED, named referent *"`lcqft_to_hkTheory_recovery` bridge + Lorentzian-metric
layer on `GlobHypSpacetime`."* The briefing's success criterion allows two outcomes: a
kernel-checked brick on a named referent road, **or** a fresh statement re-verification that
changes a wall's classification.

The previous iteration had just closed a structurally similar wall by mechanizing its
degeneracy. The obvious move was to do that again. The session's actual work was checking
whether that move was legitimate here — and it was not.

## What we advanced

**A statement re-verification that changes the classification**, from s606's
*"witness-shallow AND trivially inhabitable"* to a **typeability** result. The target asks
for

```
Nonempty (Σ (subalg : Set M_Mink.carrier → Type),
  ((O₁ O₂ : Set M_Mink.carrier) → O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)) ×
  ((O : Set M_Mink.carrier) → subalg O → A.algebra M_Mink))
```

and its docstring promises three properties. Counting what the type carries:

- **(i) isotony — present as *data only*.** The middle factor is a map
  `O₁ ⊆ O₂ → (subalg O₁ → subalg O₂)` with **no law** on it: no functoriality, no
  compatibility with composition or identity. An arbitrary family of maps satisfies it.
- **(ii) Einstein causality / Haag–Kastler locality — absent, and *unstateable*.** Locality
  is "spacelike-separated regions give commuting subalgebras". `structure GlobHypSpacetime`
  carries exactly `carrier : Type*`, `dim : ℕ`, and two **opaque placeholder** `Prop`s
  (`IsGloballyHyperbolicP`, `HasCauchySurfaceP`). There is no metric and no causal relation,
  so "spacelike separated" cannot be written at this layer at all.
- **(iii) Poincaré covariance — absent for the same reason**: the Poincaré action needs the
  isometry group of a metric this structure does not have.

So the clause is not *missing from the type*. **It has nowhere to live.** Everyone who has
looked at `haagKastler_is_lcqft_on_minkowski_unconditional` for 28 attempts has been comparing the docstring's theorem against the
type's theorem, and they are different theorems.

The consequence is now explicit and ordered in the source: this target is blocked on a
**statement**, and the statement is blocked on the **metric layer** — so strengthening it in
place is *not* available as a cheaper alternative. The Lorentzian-metric / causal-structure
layer must land first, because until it does the honest theorem cannot be typed, let alone
proved.

## What worked

- **Checking whether the previous iteration's winning move transferred, instead of assuming
  it did.** s790 closed a similar wall with a degeneracy certificate that doubles as a
  tripwire. Here the analogous certificate would be
  `⟨fun _ => PEmpty, fun _ _ _ e => PEmpty.elim e, fun _ e => PEmpty.elim e⟩` — and that term
  has **exactly the target's statement**, so writing it under any name closes the target.
  Fraud under the Physical Realism Principle. I nearly wrote it.
- **Reading the structure, not just the theorem.** The finding is not in
  `haagKastler_is_lcqft_on_minkowski_unconditional` at all — it is in `GlobHypSpacetime`,
  two hundred lines above, whose field list is three items long. The type the theorem
  quantifies over is where the answer was.
- **Refusing the cheaper alternative I had already half-drafted.** "Strengthen the statement
  in place with real locality and covariance clauses" is the textbook response to *"the
  statement is too weak"*, it is Level 1, and it is impossible here. Establishing *that* is
  the deliverable.
- **Naming the sequencing constraint in the source, not just the journal.** The docstring on
  `haagKastler_is_lcqft_on_minkowski_unconditional` now states that the metric layer precedes
  the statement fix, so the next reader inherits the ordering rather than the list. Prose that
  reorders work is worth more than prose that describes it.
- **Logging the attempt as `direct:` rather than `verification:`.** This was a genuine
  attempt that ended in a statement finding, not a reclassification bail — the distinction
  the never-give-up gate exists to police, and the honest side of it happens to be the one
  that resets the staleness clock.

## What didn't work

Nothing failed mechanically this iteration — no `lake build` error, no failed tactic, no `sorry` added. The honest
"what didn't work" is that **my first instinct was wrong and would have been fraud.** I came
into this target with a technique that had just succeeded, and the technique's success
depended on a property (the certificate being strictly weaker than the target) that I had
not consciously identified as load-bearing until I checked it here.

That is the fourth consecutive iteration in which the first thing I believed turned out to
be false. The difference is that this time the false belief was about my own method rather
than about the repository.

## Proof patterns discovered

1. **A technique that worked twice is a hypothesis, not a licence.** Before reapplying a
   move, name the property that made it legitimate and check *that*, not the surface
   resemblance. Here: a degeneracy certificate is honest only if its statement is **strictly
   weaker** than the open target's. Same shape, opposite verdict.
2. **When a target resists many attempts, read the structure it quantifies over.** Twenty-eight
   attempts examined the theorem. The answer was in a three-field `structure` two hundred
   lines above it. A statement is only as expressive as the types under it.
3. **"Absent" and "unstateable" are different diagnoses with different roads.** An absent
   clause can be added — that is a Level-1 statement strengthening. An unstateable one
   cannot, and it silently converts a "fix the statement" task into a "build the layer"
   task. Recording which one you have is what makes the referent an ordering rather than a
   list.

## Difficulty calibration

- The target itself: rated very-hard going in, actually unstateable — a different category
  from hard. `hard → false` is the closest the vocabulary gets, and it is not quite right
  either; the statement is not false, it is weaker than its own description.
- The degeneracy-certificate transfer: I predicted it would work, and expected a landed
  theorem; actual result was that writing it would have been fraud. Rated easy, actually
  forbidden.
- The metric layer (the real referent): rated unknown, actually very-hard and multi-session,
  unchanged — but now correctly *ordered before* the statement fix rather than beside it.
- Reading `GlobHypSpacetime`: rated trivial, actually trivial, and it is the whole session.

## Literature

- **Haag, R.**, *Local Quantum Physics: Fields, Particles, Algebras*, 2nd ed. (Springer,
  1996), Ch. III — the Haag–Kastler axioms whose isotony, locality and covariance the
  docstring enumerates. Locality is stated there over spacelike complements, which is
  precisely the structure `GlobHypSpacetime` lacks.
- **Brunetti, R., Fredenhagen, K. & Verch, R.**, *The generally covariant locality principle
  — a new paradigm for local quantum physics*, Commun. Math. Phys. **237** (2003) 31–68,
  DOI 10.1007/s00220-003-0815-7 — the locally covariant framework this file formalizes, and
  the source of the functorial statement `haagKastler_is_lcqft_on_minkowski` does prove.
- **Bär, C., Ginoux, N. & Pfäffle, F.**, *Wave Equations on Lorentzian Manifolds and
  Quantization* (EMS, 2007) — the globally hyperbolic geometry that would have to be built
  for `GlobHypSpacetime` to carry a causal relation at all.

## Formalization insights

The sharp one: **a `Prop`-free Sigma type cannot express a physical law.** The target's only
`Prop`-valued content is `O₁ ⊆ O₂`, appearing as a *hypothesis of a map*. Everything else is
`Type`-level data. A physics axiom — locality — is a constraint relating two pieces of data,
and there is no slot in this type for a constraint. That is a stronger and more useful
diagnosis than "witness-shallow", because it says which repair works: adding a law needs a
place to state it, and stating it needs objects the layer does not have.

The second: **placeholder `Prop`s hide the depth of a gap.** `GlobHypSpacetime` looks like it
has causal structure — it has fields called `isGloballyHyperbolic` and `hasCauchySurface`.
Both are `opaque` placeholder `Prop`s discharged by axioms. They name the physics without
carrying it, so a reader scanning the field list sees global hyperbolicity and concludes the
causal structure is present. It is not. This is the `vacuous_axioms` bare-`Prop` family
showing up as a *statement*-level blocker rather than a proof-level one.

## In plain language

A building inspection form has three checkboxes: the doors line up, the fire walls are
sealed, and the sprinklers are plumbed. The form has been failing for 28 inspections, and
everyone assumed the work was hard.

Reading the site plan instead of the form: the building has no walls. The first checkbox is
satisfiable — there is a door frame, of a sort — but the other two cannot be checked or
unchecked, because there is nothing for a fire wall to seal against. The form describes a
building that has not been framed.

So the failure was never the inspection. It was that the form was written for a later stage
of construction, and nobody compared it to the site. Nothing on the form was fixed today;
what changed is that the form now says which stage it belongs to, and that the framing comes
first.

Analogy confidence: 89/100

## How this connects to the mass gap

Haag–Kastler recovery is the consistency check on the algebraic side of constructive QFT:
if the locally covariant framework does not reproduce the flat-space axioms, the whole
algebraic road is suspect. It sits adjacent to charter Layers 7 and 9, and both roads on
the Clay path — `OS_reconstruction_unconditional` and the Wightman axioms — assume a causal
structure `GlobHypSpacetime` does not have.

That is the connection worth naming: **the metric layer is a shared prerequisite, not a
local one.** Session 790 found `Wightman_massGap_implies_OS_massGap` gameable because
`trivialOSTheory`'s zero kernel satisfies `hasMassGap` at every `Δ`; this session finds Haag–Kastler
recovery unstateable because `GlobHypSpacetime` has no causal relation. Different files,
different symptoms, and in both cases the missing object is the geometry the physics is
supposed to constrain. A Lorentzian layer would move two walls at once.

## Sorry status changes

**None.** The `sorry` on `haagKastler_is_lcqft_on_minkowski_unconditional` stands, and this
session strengthened the case that it must — the one-line close is `subalg := fun _ =>
PEmpty` and it escapes all four honest-count detectors. Open remains `8`, permanent `26`, done `684`, genuine `591`.

## What should happen next

1. **Promote the Lorentzian-metric / causal-structure layer on `GlobHypSpacetime` to a
   first-class build-queue item.** It is currently phrased as half of `lcqft_to_hkTheory_recovery`'s named referent; this session shows it gates at least two walls, and it must precede any
   statement fix rather than accompany one.
2. **Do not attempt `haagKastler_is_lcqft_on_minkowski_unconditional` again until it lands.**
   The `sorry` is not the obstruction and re-swinging cannot help — the honest theorem is
   not yet typeable. The docstring now says so at source, so the next reader does not have
   to rediscover it.
3. **Audit the other `opaque` placeholder `Prop`s for the same shape.**
   `IsGloballyHyperbolicP` and `HasCauchySurfaceP` are `opaque` and discharged by
   `.placeholder` axioms — they name physics they do not carry, and a
   reader scanning field names will over-read them. `vacuous_axioms` already flags the
   family; what is new is that they can block a *statement* and not just a proof.
4. **Mischa's queue, unchanged at nine** — `prop-2026-08-04-007` still first.

## Session audit

- **`LCQFT.lean` builds clean**, 8279 jobs; the change is documentation only, no declaration
  text altered.
- **Verified at source, not inferred**: `structure GlobHypSpacetime` read directly to confirm
  the three-field content before any claim was written.
- **One commit**, `5aecdd829`, pushed. Staged file-by-file; ten `.lean` files remain dirty
  in this tree from the parallel Layer-7 session and were left alone.
- **Attempt logged** as `direct:` with the full finding, per the never-give-up gate's
  distinction between a genuine attempt and a `verification:` bail.
- **Nothing was proved this iteration, and that is the correct outcome.** The deliverable is
  a classification change plus an ordering constraint on the referent — which is the second
  of the two success criteria the briefing named.
