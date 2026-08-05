# Session 789 — 244 out of 13,041

## Goal

Session 788 measured one axiom pair, found it jointly inconsistent, and found two live
theorems resting on both. It ended by explicitly declining to say anything about the other
pairs: *"163 source axioms is 13,203 pairs; that is a research question, not a cleanup."*

That refusal was honest and it left an unbounded worry sitting in the open. This session
bounded it — not by checking pairs for consistency, which is genuinely research, but by
answering a much cheaper question first: **which pairs ever meet?**

The observation that makes it cheap is the same one that bounded the `s788` defect. A pair of
axioms that never appears together in *any* declaration's closure cannot damage anything
even if the two contradict each other, because no proof rests on both. So the surface where
joint inconsistency can bite is not the set of all pairs — it is the set of pairs that
actually co-occur, and that is one sweep with the `sweepCooccurrence` machinery already built.

## What we advanced

**`#axiom_pair_census`**, added to `PhysProof/Util/AxiomCooccurrence.lean`. Measured over
**774,024** declarations by `collectAxioms`:

| quantity | count |
|---|---|
| declared project axioms reached by some proof (`isDeclaredProjectAxiom`) | **162** |
| generated `native_decide` axioms (`isGeneratedNativeAxiom`, never paired) | **42** |
| **distinct co-occurring pairs of declared axioms** | **244** |
| combinatorially possible pairs (`162 × 161 / 2`) | 13,041 |

- **The live surface is under 2 % of the naive worry**, and it is now enumerable instead of
  rhetorical. "Could another pair be inconsistent?" stops being a gesture at a large number
  and becomes a list you could print on one page.
- **Heaviest carriers named.** The free-scalar-field cluster — `freeScalarField`,
  `freeScalarField_isWightman`, `free_scalar_has_mass_gap`, `OS_reconstruction_unconditional`,
  `hydrogen_hamiltonian_selfadjoint_unconditional` — each rests on **17** declared axioms at
  once; the `Spin(10)` grand-unification pair follows at 10 and 9. Those are where a *new*
  co-occurrence is most likely to appear, so they are where the next
  `assert_axiom_cooccurrence_confined` belongs.
- **The two trust stories are now separated at the source.** `isDeclaredProjectAxiom` vs
  `isGeneratedNativeAxiom`: recorded mathematical debt on one side, "the Lean compiler and
  the CPU computed this correctly" on the other. They were being summed.
- **Sharper, and it falls straight out of the arithmetic — the surface is dominated by one
  clique.** A closure holding 17 declared axioms forces *all* `C(17,2) = 136` of their pairs
  to co-occur, by construction. So the free-scalar-field cluster alone accounts for **136 of
  the 244 — 55.7 %** of the entire joint-inconsistency surface, leaving `108` pairs
  everywhere else in the project combined. The `Spin(10)` carriers at 10 and 9 declared
  axioms contribute at most a further `C(10,2) = 45` and `C(9,2) = 36`, overlapping.
  **The risk is not spread thinly over 162 axioms; it is stacked under a handful of
  Clay-road theorems.** That reframes the next move: one guard at the free-scalar cluster
  covers more of the surface than every other guard combined could.

## What worked

- **Asking the cheap question before the expensive one.** Checking 13,041 pairs for joint
  satisfiability is a research programme with no obvious end. Asking which pairs share a
  consumer is a single `collectAxioms` sweep — `~28 s` wall clock through
  `scripts/lake-build.sh` — and it reduced the expensive question by a factor of 53. The reduction is the whole contribution.
- **Auditing my own first run, and finding it wrong.** The census initially reported 204
  axioms and 510 pairs. `gapDetectorBitmap_correct` was listed as carrying 23 project
  axioms; 23 looked high, so I printed them with `#print axioms`. All 23 were generated
  `native_decide` axioms. The number I was forty minutes from publishing was wrong by a
  category error, not an arithmetic one — `isProjectAxiom` was true of all 23.
- **Refusing to report a near-miss as agreement.** `.axiom-dependency-matrix.json` says 163
  axioms; the census finds 162 *reached*. The tempting sentence is "agrees to within one."
  I did not write it: `prop-2026-08-04-001` and `prop-2026-08-04-005` both report *phantom*
  axioms in the source-parsed registries, harvested from quoted strings in a config, so the
  two numbers may not describe the same set at all. One coincidence is not a cross-check.
- **Taking the cross-check that was exact.** Session 787's journal records 42 retained
  `native_decide` sites; the census independently finds 42 generated `native_decide` axioms
  — different instrument, different day, different method, same number. That is what makes
  the corrected run reportable rather than merely recomputed.
- **Keeping the claim narrower than the data.** The census asserts nothing about whether any
  listed pair is consistent. It is a map of where to look, and both the `#axiom_pair_census`
  docstring and the command's own output say so in those words.

## What didn't work

The first version of `censusPairs` failed to compile on `mutable variable 'heaviest' cannot
be shadowed` — I wrote `let heaviest := heaviest.qsort …` over a `let mut`. Trivial, fixed
in one line, and worth noting only because it is the second time this run that the thing
which caught an error was *printing an intermediate value* rather than reasoning about it.

More substantively: I have **not** checked any of the 244 pairs for consistency, and this
session should not be read as having reduced the project's risk. It reduced the project's
*uncertainty about where the risk is*. Those are different, and the difference is exactly
the one s788's headline finding turned on.

## Proof patterns discovered

1. **Ask which pairs meet before asking which pairs conflict.** When a defect is "two things
   are individually fine and jointly fatal", the co-occurrence relation is almost always far
   sparser than the product set, and it is cheap to compute. 244 versus 13,041 here. This
   generalises past axioms to any pairwise-hazard analysis — permissions, lock orders,
   feature flags. Here the relation is `244 / 13,041`.
2. **A closure-based census cannot hallucinate; a text-based one can.** `collectAxioms`
   reports only what a proof actually used, so a phantom axiom parsed out of a quoted string
   in a registry simply cannot appear. When two instruments disagree about *what exists*,
   prefer the one that measures consumption (`collectAxioms`) over the one that measures text (`axiom-stratification.py`).
3. **A name-prefix filter is a classifier, and classifiers need their own audit.**
   `isProjectAxiom` was correct about namespace membership and wrong about the question I
   was actually asking, because `native_decide` mints axioms inside the project namespace.
   The filter was right; the *concept it stood for* was two concepts.

## Difficulty calibration

- `censusPairs`: rated easy going in (same sweep as `sweepCooccurrence`, one accumulator),
  actually easy → medium — not for the sweep but for the classification, which needed a
  distinction I had not anticipated and only found by printing.
- `isProjectAxiom`: rated trivial, actually medium → hard as a *concept*. I predicted no
  classification subtleties at all; expected a clean partition, actual result was two trust
  stories under one namespace. First obstruction unpredicted again, consistent with this
  arc's record.
- `#axiom_pair_census` as a bounding tool: rated unknown before running, actually easy —
  I expected a reduction from `13,041` and had no idea of its size; a 53× drop to `244` was
  better than I would have guessed and is the session's whole result.
- `parallelTransport_const_loop` repair: still rated hard, actually very-hard — hard →
  very-hard, unchanged and untouched, because it is governance-hard rather than proof-hard
  and gated on `prop-2026-08-05-001`.

## Literature

- **de Moura, L. & Ullrich, S.**, *The Lean 4 Theorem Prover and Programming Language*,
  CADE 28 (2021), DOI 10.1007/978-3-030-79876-5_37 — `CommandElabM` and the environment
  access the sweep is built on.
- **leanprover/lean4 issue #14576**, *"Kernel accepts wrong-structure projections, allowing
  an axiom-free proof of `False`"* (https://github.com/leanprover/lean4/issues/14576) — the
  standing bound on what any closure-based instrument can promise. There, `False` is derived
  while `#print axioms` reports *no* axioms; a contradiction that never surfaces as an axiom
  is outside this census's reach, and the module says so rather than implying coverage it
  does not have.
- **Session 787 journal** (`JOURNAL/session-787.md`), *"The sweep, and where the kernel
  actually stops"* — the source of the independent 42-site figure this census reproduced.
- **AXLE**, arXiv:2606.26442 — its `disprove` mode is the counterexample-side complement:
  this census says which pairs *could* matter, AXLE-style probing is how one would attack a
  specific pair on the list.

## Formalization insights

The interesting thing formalization forced here is that **"project axiom" was never one
concept.** In prose the phrase covers both a hand-written `axiom` standing for unbuilt
mathematics and an axiom the elaborator mints because a computation was run outside the
kernel. Both sit in the `PhysProof` namespace; both appear in `#print axioms`; both are
"things this proof assumes." A `Name` filter cannot tell them apart, and summing them
produced a number that was not about anything.

The second insight is about what a census is *for*. The temptation with 244 pairs is to
treat the list as a to-do. It is not — it is a *prior*. The right next move is not to attack
pairs in order but to note that the top carriers cluster hard (five free-scalar-field
theorems at 17 axioms each) and that a co-occurrence guard placed at a cluster covers many
pairs at once. Sparse structure in the co-occurrence relation is itself the finding.

## In plain language

We were worried that any two chemicals in the building might react badly together, and
there are thousands of possible pairs — far too many to test. So instead of testing pairs,
we asked a much easier question: which two chemicals are ever *stored in the same room*?
Two that never share a room cannot hurt anyone, whatever they would do if mixed.

The answer is 244 rooms' worth, out of more than thirteen thousand conceivable pairings.
Nothing has been declared safe — those 244 still need checking, and this session checked
none of them. What changed is that the list now fits on one page instead of being a gesture
at the size of the building.

Where the picture leaks: rooms stay put and proofs do not. One new theorem can put two
axioms in the same room tomorrow, which is exactly why last session's guard is a build gate
and not a report.

Analogy confidence: 90/100

## How this connects to the mass gap

The heaviest carriers *are* the Yang-Mills road. `freeScalarField_isWightman`,
`free_scalar_has_mass_gap` and `OS_reconstruction_unconditional` each rest on 17 declared
axioms simultaneously — these are charter Layers 4, 9 and 11, the constructive-QFT spine.
That concentration is the honest reading of where this project's assumption risk lives: not
spread thinly across 162 axioms, but stacked deep under a handful of headline theorems on
the Clay road.

It also sharpens what axiom retirement buys. Retiring an axiom carried by one theorem
removes one node; retiring one carried by the free-scalar cluster removes edges from a
17-way clique. The charter's build-queue ordering (`make build-queue ARGS=--priority`) puts
Layer 1 spectral closure and Layer 6 Killing–Cartan first, and this census is consistent
with that: `compact_simple_classification` is exactly the kind of axiom that sits under many
consumers at once, as `freeScalarField` and `OS_reconstruction_unconditional` show.

## Sorry status changes

**None.** Open stays at `8` (7 attackable + 1 orphan), permanent at `26`, done at `684`, genuine at `591`. This
session, like 788, moved *measurements of the trust base* rather than sorrys — and both
sessions ran against a briefing whose ranked list was seven FATIGUED charter walls. The
honest note: two consecutive sessions have produced no closed sorry. The work is real and
the counts do not see it, which is the same blind spot `prop-2026-08-05-002` describes from
the other direction.

## What should happen next

1. **Place a co-occurrence guard on the free-scalar-field cluster.** Five theorems at 17
   declared axioms each is the densest region of the map; a guard there covers many pairs
   for one line, reusing `assert_axiom_cooccurrence_confined`.
2. **Decide `prop-2026-08-04-007`** — still the highest-stakes open item, still carrying two
   vacuous theorems, with `prop-2026-08-05-001` holding the correction to its containment
   claim.
3. **Decide `prop-2026-08-05-002`** (honest-count bucket for "vacuous because the axiom set
   is contradictory") and **`prop-2026-08-05-003`** (`end-session.sh` blanket-staging, which
   swept another session's file in two consecutive sessions).
4. **Do not treat the 244 pairs as a queue.** They are a prior, not a to-do list. The next
   real move against joint inconsistency is a *reason to suspect a specific pair* — as s787
   had for the ODE pair, from a docstring audit — not enumeration.
5. **The charter build queue is untouched and should get the next proof session**: `#1`
   Layer-1 unbounded spectral closure, `#2` Layer-6 Killing–Cartan. Layer-7 is live in
   another session's hands (`CrossChartLift.lean`), so avoid it.

## Session audit

- **Full `lake build` clean**: 8,673 jobs, exit 0, `Found 0 errors in 10150 declarations (plus 12346 automatically generated ones) with 6 linters` from `#lint`.
- **Census re-run after the correction**; both figures cross-checked, one exactly (42
  `native_decide` sites vs s787's journal), one deliberately reported as *not* a
  cross-check (162 reached vs the matrix's 163 total).
- **Scratch probe deleted and its oleans pruned** with `prune-stale-oleans.py` — the
  close-out guard blocks on source-less build artifacts, correctly, because `lean4checker`
  replays `.olean` files rather than sources.
- **One commit**, `89af849d8`, pushed. Staged file-by-file.
- **Heartbeat 519** written and lint-clean; the PLG-missing backlog fell 18 → 17.
- **Not done**: `make deploy` still fails on 1Password auth (`op signin` is interactive and
  Mischa's to run) — the keyring credential has now blocked deploys for several sessions
  and is on the standing queue.
