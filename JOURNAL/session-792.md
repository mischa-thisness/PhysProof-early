# Session 792 — the bracket, not the theory

## Goal

Session 791 ended with a blocker and a referent that did not match. The blocker: Einstein
causality is **unstateable** at the LCQFT layer, because `GlobHypSpacetime` carries exactly
`carrier : Type*`, `dim : ℕ` and two opaque placeholder `Prop`s. The standing referent:
*"Lorentzian-metric layer on `GlobHypSpacetime`"* — which reads as *build Lorentzian
differential geometry*, a multi-session charter build.

This session's goal was to find out whether that referent was priced correctly, and it was
not. The wall rotation named `horizontalLift_exists_unconditional`, which the parallel
Layer-7 session is actively editing; I stayed off it.

## What we advanced

**The referent is re-priced, and its first brick is landed.** Checking what exists rather
than inferring it:

- **Mathlib — nothing.** No Lorentzian geometry, no causal structure. Searched, not assumed.
- **`HaagKastler.lean` — already concrete.** `MinkowskiSpace`, `lorentzInner`, a genuine
  `causalComplement` defined by the Lorentz interval, and an `HKTheory.locality` field.
- **`Foundations/Pregeometry/CausalSet.lean` — already abstract.** A causal order
  (`PartialOrder` + `LocallyFiniteOrder`), **sorry-free**, with `causalPast`, `causalFuture`,
  `IsAntichain` and proved monotonicity lemmas.

So the causal structure is **not missing from the project**. What was missing is the
*bracket* between the layer that has it and the layer that needs it.

`PhysProof/Physics/QFT/Axioms/CausalStructure.lean`, a new module modifying nothing:

- **`class HasCausalOrder`** — reflexive, transitive causal precedence. Deliberately *not* a
  `PartialOrder`: antisymmetry excludes spacetimes with closed causal curves, which are
  physically disreputable but not excluded by these axioms, so requiring it would silently
  narrow the class.
- **`SpacelikeSeparated`**, and **`SpacelikeSeparatedRegions`** — the form Einstein causality
  actually quantifies over.
- **Six laws, all `assert_pure_kernel`**: symmetry at both levels, monotonicity under
  shrinking regions, vacuity on the empty region, no point spacelike from itself, and the
  sharp one — **`spacelikeSeparatedRegions_self_iff`**: a region is spacelike from *itself*
  iff it is *empty*. That is what stops "regions commute with themselves" from trivialising
  the axiom, so locality has content exactly on distinct, causally independent regions.
- **`localityIsTypeable`** — the payoff. The Haag–Kastler locality axiom, stated over an
  arbitrary spacetime carrying a causal order. Not a deep proposition and not claimed to be:
  it is a `Prop` that **could not be written at this layer before**, exhibited to show that
  it now can.

## What worked

- **Searching for the thing before building it.** Core Principle 2 is "Mathlib-eager,
  in-house-committed", and the in-house half of that rule earned its keep: two of the three
  pieces I was about to write already existed in this repository, in files I would not have
  thought to look in (`Pregeometry/CausalSet.lean` is a quantum-gravity module, not a QFT one).
- **Building as a new module rather than editing `GlobHypSpacetime`.** That kept the whole
  brick at Level 1 — nothing existing was modified, no consumer could break — while leaving
  the genuinely level-2 decision (attaching an instance) as `prop-2026-08-05-005` with three
  options costed. The blocked work and the decision-gated work separate cleanly.
- **Proving the anti-degeneracy law rather than assuming it.**
  `spacelikeSeparatedRegions_self_iff` is the lemma that makes the interface non-vacuous, and
  it is the direct descendant of this run's recurring lesson: an axiom you can satisfy
  trivially is not an axiom. Without it, `localityIsTypeable` would be satisfiable by
  assigning every region an observable that commutes with itself.
- **Declining `PartialOrder` for a stated physical reason.** The easy move is to reuse
  Mathlib's order class and inherit its API. Antisymmetry is a real physical assumption
  (no closed causal curves), and inheriting it silently would have narrowed the interface
  without anyone deciding to.
- **Staying off the parallel session's target.** The rotation named
  `horizontalLift_exists_unconditional`; ten `.lean` files in this tree are theirs. Picking a
  different road cost nothing and avoided a collision.

## What didn't work

The first build failed on nothing — the module compiled first try — but the **guard block did
not**, because `assert_pure_kernel` and `assert_not_axiom` are PhysProof commands and the new
file imported only Mathlib's `AssertNoSorry`. Same two-line fix as session 790, two sessions
apart, which is a small argument that a project-command import block belongs in a template.

More substantively: **I did not prove that Minkowski's causal relation is one of these
orders.** Reflexivity is immediate; transitivity of
`x ≼ y := x 0 ≤ y 0 ∧ lorentzInner (y - x) (y - x) ≤ 0` is the reverse triangle inequality
for causal vectors — genuine Lorentzian work and its own brick. The module claims nothing
about it, and saying so is part of the deliverable.

## Proof patterns discovered

1. **Before pricing a gap as "build the theory", inventory the repository for the theory.**
   The referent said Lorentzian-metric layer; two thirds of what was needed already existed
   in two files, one of them in an unrelated subdirectory. A named referent is a hypothesis
   about what is missing, and hypotheses get checked.
2. **A new module is the Level-1 form of a Level-2 change.** Wanting to add structure to a
   widely-used type is level 2; building the structure standalone, proving its laws, and
   proposing the attachment is level 1 plus a proposal. The mathematics lands immediately;
   only the wiring waits.
3. **Every interface needs its own anti-degeneracy lemma.** `spacelikeSeparatedRegions_self_iff`
   is to this module what `dynkinType_dimCollision_sound` was to session 790's: the theorem
   that stops the definition being satisfiable for free. Landing an interface without one
   ships a vocabulary that can say nothing false.

## Difficulty calibration

- `CausalStructure.lean`: rated medium going in, actually easy — the laws are two-line proofs
  once `SpacelikeSeparated` is unfolded, and `spacelikeSeparatedRegions_self_iff` needed only
  `Set.nonempty_iff_ne_empty`. medium → easy.
- The referent re-pricing: rated unknown, actually easy and high-value — one `grep`, two file
  reads. I predicted I would be writing a causal order from scratch; expected ~150 lines of
  new theory, actual result was that the theory existed twice over and I needed an interface.
- Minkowski transitivity: rated easy at first glance, actually hard — it is the reverse
  triangle inequality, not an unfolding. Left unclaimed rather than attempted badly.
- The guard imports: rated trivial, actually trivial, and I got it wrong anyway for the
  second time in three sessions.

## Literature

- **Haag, R.**, *Local Quantum Physics: Fields, Particles, Algebras*, 2nd ed. (Springer, 1996),
  DOI 10.1007/978-3-642-61458-3, Ch. III.1 — the locality axiom over causal complements this
  module makes statable.
- **Brunetti, R., Fredenhagen, K. & Verch, R.**, *The generally covariant locality principle*,
  Commun. Math. Phys. **237** (2003) 31–68, DOI 10.1007/s00220-003-0815-7 — the locally
  covariant framework whose LCQFT layer lacked a causal relation.
- **Malament, D.**, *The class of continuous timelike curves determines the topology of
  spacetime*, J. Math. Phys. **18** (1977) 1399 — why a causal order is the right abstraction:
  it fixes the conformal geometry. It does not fix the volume element, which is exactly the
  limit recorded in the module's `breaks` note.
- **Bombelli, Lee, Meyer & Sorkin** (1987), via `Foundations/Pregeometry/CausalSet.lean` — the
  in-house abstract causal order this interface is the QFT-facing sibling of.

## Formalization insights

**A missing interface and a missing theory look identical from inside a blocked proof.** Both
present as "I cannot write this statement." The difference only appears when you go looking
in files that have no import relationship to the one you are stuck in — and an import graph
is exactly the wrong instrument for that search, because the whole problem is that the two
layers are unconnected. What found it was a `grep` for a *word*, not a dependency query.

Second: **the class-versus-`PartialOrder` choice is a physics decision wearing a typeclass
costume.** Reusing `PartialOrder` would have been shorter, better-supported, and would have
quietly asserted that no spacetime in scope has closed causal curves. The honest version costs
two fields and a docstring paragraph. This is the same shape as the `s647` finding that
`HasDynkinType` does not mention `G` — a definition that looks like bookkeeping is making a
claim.

## In plain language

Two events are "spacelike separated" when neither can influence the other: no signal, not even
light, gets from one to the other in time. Einstein causality says measurements in two such
regions cannot disturb each other.

To *say* that, you need a notion of what can reach what. This project already had one for flat
spacetime and another for discrete spacetime models — but the layer where the general theory
lives had no notion of reachability at all, so the sentence could not be written there, let
alone proved. Last session established that. This session went looking for the missing piece
and found it was not missing: the wing existed and the fuselage existed, and nobody had built
the mounting bracket.

So this is the bracket. It also proves the small facts any argument leans on without
remarking — that separation is symmetric, that shrinking a separated region keeps it
separated, and that the only region separated from *itself* is the empty one. That last is the
one that matters: without it, "every region is compatible with itself" would make the whole
principle say nothing.

Analogy confidence: 90/100

## How this connects to the mass gap

The same absent object blocks two walls, and that is the argument for building it. Session 790
found `Wightman_massGap_implies_OS_massGap` gameable because `trivialOSTheory`'s zero kernel
satisfies `hasMassGap` at every `Δ`. Session 791 found Haag–Kastler recovery unstateable for
want of a causal relation. Different files, different symptoms — one missing structure, the
geometry the physics is supposed to constrain.

Both roads on the Clay path assume causal structure: Osterwalder–Schrader reconstruction needs
reflection positivity about a time-slice, and the Wightman axioms need spacelike commutativity.
A causal-order layer that `GlobHypSpacetime` can carry moves both, which is a stronger case
than either target makes alone and is why `prop-2026-08-05-005` is worth a decision rather
than a queue position.

## Sorry status changes

**None.** No sorry opened or closed; open stays at `8`, permanent `26`, done `684`. Fifteen new
declarations, all sorry-free and pure-kernel, so the `genuine` count should rise at the next
classify pass. Fifth consecutive iteration producing kernel-checked work the sorry counters do
not register — worth saying plainly rather than letting the dashboard imply idleness.

## What should happen next

1. **Decide `prop-2026-08-05-005`** — attach `HasCausalOrder` to `GlobHypSpacetime`. Three
   options costed; I lean at the optional-mixin variant as the only one that cannot break a
   live consumer.
2. **Prove Minkowski's relation is a `HasCausalOrder`** — reflexivity is immediate,
   transitivity is the reverse triangle inequality for causal vectors. That is the brick that
   makes the interface bite on the case the target is actually about.
3. **Then, and only then, restate `haagKastler_is_lcqft_on_minkowski_unconditional`** with real
   locality and covariance clauses. It is not attackable before that and re-swinging cannot
   help.
4. **Mischa's queue is now ten** — `prop-2026-08-04-007` (two vacuous theorems, live) still
   first, then `-05-001`/`-002`/`-003` from this run, now `-05-005`.

## Session audit

- **Full `lake build` clean**: 8,674 jobs, 0 errors, 0 `error:` lines, `Found 0 errors in
  10170 declarations` — up 15 from the previous iteration.
- **All six laws pass `assert_pure_kernel`**; the three definitions pass `assert_no_sorry`.
  Nothing in the module rests on a project axiom, which matters because its purpose is to make
  a physics axiom *statable* without smuggling in any physics.
- **New module, zero existing files modified** apart from one import line in `PhysProof.lean`.
- **One commit**, `151c00e12`, pushed. Staged file-by-file.
- **Attempt logged** against `haagKastler_is_lcqft_on_minkowski_unconditional` as
  `decomposition:` — a genuine referent advance, not a reclassification.
- **Not done**: Minkowski transitivity, and the `GlobHypSpacetime` attachment. Both named,
  neither smuggled.
