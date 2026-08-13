# Session 836 — 2026-08-12

## Goal

State, as a build invariant, the sentence four sessions of measurement had
been circling: **the Clay-road spine carries neither refuted axiom.**

**Outcome:** measured and pinned. Fourteen `assert_not_axiom_matching`
assertions in `PhysProof.lean`; full build clean, 8680 jobs, 0 errors, all six
linters passing.

## What we proved

**Measured** with `Lean.collectAxioms` over the spine, checking both
`weighted_stepFun_L2_convergence` (REFUTED s800/s801) and
`integralBounded_indicatorBdd_tendsto_axiom` (REFUTED s803):

| declaration | verdict | total axioms |
|---|---|---:|
| `WightmanTheory` | clean of both | 3 |
| `HasMassGapB` | clean of both | 3 |
| `SpectralMeasureB` | clean of both | 3 |
| `JointSpectralMeasureB` | clean of both | 3 |
| `spectral_theoremB` | clean of both | 3 |
| `spectral_uniqueBW` | clean of both | 3 |
| `schwingerTwoPointB_decay` | clean of both | 3 |
| `spectralMeasureB_subsingleton` | clean of both | 3 |
| `yang_mills_existence_and_mass_gap` | clean of both | 4 |
| `yang_mills_existence_and_mass_gap_unconditional` | clean of both | 5 |
| `lattice_to_wightman_unconditional` | clean of both | 5 |

Eight of the eleven sit at exactly the kernel three (`propext`,
`Classical.choice`, `Quot.sound`). The Clay headline and its `_unconditional`
companion carry one and two project axioms respectively, and neither refuted
axiom is among them.

**Pinned** in `PhysProof.lean` — fourteen negative assertions across seven
declarations × two axioms, with the disclosed hazard stated in the block's own
comment: a `*_matching` negative pin goes silently vacuous if its axiom is
renamed, and the positive controls that catch that
(`assert_axiom_carriers_confined_matching` in the same file, and §14e's two
`assert_uses_axiom_matching PVMRepresents uses …` lines) are named rather than
assumed.

## What we advanced but didn't complete

Nothing new opened. The arc's two filed deletions
(`prop-2026-08-13-001`, 17 carriers; `prop-2026-08-13-002`, 2 carriers) remain
the whole actionable surface, both level 2, both awaiting approval.

## What worked / what didn't

**Worked — composing four measurements into the one claim they support.**
s832 named the replacement, s833 sized the road, s834 and s835 measured its
reach. Each was true and none of them said what a reader wants to know. The
composition took one probe and fourteen lines.

**Didn't work — nothing this iteration.** This was the cheap part; the four
sessions of measurement that made it a five-minute question were the work.

## Proof patterns discovered

**Four true measurements can leave the load-bearing claim unstated.** Each of
this arc's findings was carefully scoped and honestly reported, and the
sentence every one of them was evidence *for* — "the thing the Clay statement
is made of is uncontaminated" — appeared in none of them. Scoped findings do
not compose themselves. The discipline that produced them (state the scope in
the claim) is exactly what stops each one short of the general statement, so
the composition has to be a deliberate step, and it needs its own pin.

## Difficulty calibration

| Item | Expected | Actual |
|---|---|---|
| Spine cleanliness | unknown, and the run's worst-case reading was that the Wightman W2 field rested on a carrier | clean, all eleven; eight at the kernel three |
| Cost of pinning it | unknown | one probe + 14 assertions + one full build |

## Literature

- **Jaffe, A. & Witten, E.**, *Quantum Yang-Mills Theory* (Clay Millennium
  Prize problem description, 2000) — the statement whose formal spine this
  session measured.
- **Streater, R. F. & Wightman, A. S.**, *PCT, Spin and Statistics, and All
  That* — the axioms `WightmanTheory` formalises.
- **Osterwalder, K. & Schrader, R.** (1973), *Axioms for Euclidean Green's
  functions*, Comm. Math. Phys. 31, 83–112 — the Euclidean side the
  `schwingerTwoPointB_decay` chain lives on.

## Formalization insights

**What Lean forced precision on.** "Is the project contaminated?" is not a
question; "does *this* declaration's transitive axiom closure contain *that*
axiom?" is, and `collectAxioms` answers it in milliseconds. Every soft version
of the first question that this arc encountered — in a docstring, a proposal,
a journal, my own prose — dissolved into the second one the moment somebody
asked it precisely.

**What was surprising.** Eight of eleven spine declarations are at exactly the
kernel three. Given that the run opened by finding a refuted axiom's blast
radius at 70 declarations, the honest headline is not "70 things are broken"
but "70 things in the toolbox are broken and the building is clean" — and the
second sentence is the one that was never checked.

## In plain language

For a month the project has known that one of its own assumptions is false —
not merely unproved, but such that a contradiction follows from it. Anything
resting on it establishes nothing.

The obvious worry is the headline: the Yang-Mills mass gap statement, the
Wightman axioms, the spectral measure the gap is a gap *of*. Today those were
checked, one at a time, by asking the proof checker what each of them actually
depends on. None of them touches either broken assumption. Most of them depend
on nothing but the three logical axioms underneath all of ordinary
mathematics.

The check is now wired into the build, so it cannot quietly stop being true.

*Analogy confidence: 91/100.* Where it breaks: "clean" here means clean of the
two *refuted* axioms. The Clay headline still rests on one project axiom and
its unconditional companion on two — those are open work, honestly declared,
and this session says nothing about them beyond that they are not the broken
ones.

## How this connects to the mass gap

Directly, and this is the point. The Clay statement is a claim about a
Hamiltonian's spectrum, and in this repository that means `WightmanTheory`,
`SpectralMeasureB`, `HasMassGapB` and the Wick-rotation decay chain. If any of
those rested on a premise from which `False` follows, the formalisation would
establish nothing at all, however clean its proofs looked. It does not, and as
of this commit that is a build invariant rather than a measurement someone
took once.

## What should happen next

1. **`prop-2026-08-13-001`** (17 carriers) and **`prop-2026-08-13-002`**
   (2 carriers) — the entire deletable surface of the 70, both fully measured,
   both awaiting level-2 approval.
2. **The 35 replaceable carriers** need no consumer work (s835): the migration
   is internal to `Analysis/`.
3. **Extend the spine pin as the spine grows.** A new headline declaration
   that is not in this block is unchecked by default; the block should be part
   of what "adding a capstone" means.
4. **For Mischa, unchanged:** `prop-2026-08-08-003` ahead of
   `prop-2026-08-08-006`; `prop-2026-08-12-011` remains the cheapest honesty
   item on the queue.

## Open questions

**Should the spine list live in a data file rather than in `PhysProof.lean`?**
Fourteen hand-written assertions is fine; forty would not be, and the list of
what counts as "the spine" is exactly the kind of judgement that should be
reviewable in one place. `docs/pillar-criteria.json` already carries per-pillar
scope paths and may be the right home — but generating assertions from JSON
adds a build-time indirection that could itself go stale, which is the failure
this whole arc has been about. Unresolved.

## Sorry status changes

None. Open 7, done 684 — unchanged across all five iterations of this run.

## Session audit (22 dimensions)

Full build clean: 8680 jobs, 0 errors in 10426 declarations, all six PhysProof
linters passing, all 14 new assertions holding.

## Files modified

- `PhysProof.lean` — the Clay-road spine block (14 `assert_not_axiom_matching`
  pins + the hazard disclosure)
- `JOURNAL/session-836.md`, `JOURNAL/session-836.svg`,
  `JOURNAL/session-836.mobile.svg`

## Activity log highlights

- `strategy` — compose four scoped findings into the claim they support
- `milestone` — the Clay-road spine carries neither refuted axiom; pinned
