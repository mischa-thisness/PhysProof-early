# Session 824 — 2026-08-12

## Goal

Loop iteration 5, and the one item that had been carried forward unchanged by
three consecutive journals: **tie `spectralMeasureH` to the spectrum condition** —
prove the Hamiltonian's own spectral measure vanishes below zero.

It is named as absent in `WickRotation.lean`'s `laplaceKernel` docstring, which
says the structure "does not yet tie `spectralMeasureH` to
`jointSpectralMeasure`" and therefore makes the indicator cutoff *part of a
definition* rather than deriving it. s821 recorded it as the gate on retiring the
old refuted-axiom chain; s822 and s823 both re-listed it without attempting it.

**Outcome: proved. `WightmanTheory.spectralMeasureH_vanishes_below_zero`, pure
kernel, guarded.** Full build clean, 8680 jobs.

## What we proved

`WightmanTheory.spectralMeasureH_vanishes_below_zero` —
`qft.spectralMeasureH.pvm.proj (Set.Iio 0) = OrthogonalProjection.zero`, closure
`[propext, Classical.choice, Quot.sound]`, pinned by `assert_no_sorry` +
`assert_pure_kernel`.

**The gap it closes.** W3's `spectralCondition` is stated on the JOINT
4-momentum measure; `spectralMeasureH` is a separate field of the structure. So
nothing said the *energy* spectrum lies in `[0,∞)` — the classical fact the
axiom is universally read as asserting.

**The proof, three facts composing:**

1. `jointSpectralMeasure.represents 0` ties `energyMomentumOp 0` to the
   0-marginal, so `jointSpectralMeasure.pvm.marginalPVMB 0` is *also* a
   `SpectralMeasureB` of that operator.
2. At Borel grade such an object is **unique** (`spectralMeasureB_subsingleton`).
   So `spectralMeasureH.pvm` and the 0-marginal are the same PVM.
3. `marginalPVMB 0` on `Iio 0` is by definition the joint measure on
   `{p | p 0 < 0}`, and that slab misses `forwardLightCone` because membership
   demands `0 ≤ p 0`. `spectralCondition` closes it.

**Step 2 is the one worth naming.** Uniqueness of the spectral measure is
*exactly* what the all-sets grade could not say — at that grade the demanded
object is CH-unsatisfiable at continuous spectrum. The s797 migration to Borel
grade was filed as a vacuity repair; it turns out to be the load-bearing step of
a theorem nobody filed under it, three sessions and one run later.

**What it unlocks.** `laplaceKernelC_eq_laplaceKernel_of_nonneg` (s820) shows the
clamped and sharp kernels agree exactly on `[0,∞)`. Agreement of *kernels on a
set* is not agreement of *operators* without knowing the measure is supported
there — which is why s821's journal recorded that the old refuted-axiom chain
could not simply be deleted. This supplies that premise.

## What we advanced but didn't complete

- **The old chain is still present.** This theorem is the missing *premise* for
  retiring it; assembling the operator-agreement lemma and deleting
  `spectralLaplace` / `schwingerTwoPoint` is a separate, now-unblocked step.
- **`Wightman_massGap_implies_OS_massGap`** remains open, unchanged: still the
  forward-tube analytic continuation, not this fragment.

## What worked / what didn't

- **WORKED — attempting the item that three journals had listed and none had opened.** Carried-forward items acquire a presumption of difficulty just by surviving; this one had been re-listed twice without anyone reading `JointSpectralMeasureB`. One probe answered it.
- **WORKED — the s797 migration paying off somewhere it was not filed.** `spectralMeasureB_subsingleton` exists because the Borel grade makes the spectral measure unique, and that uniqueness is step 2 of this proof. The repair was recorded as removing a CH vacuity; its second dividend is that "the two measures are the same object" became sayable at all.
- **WORKED — probing before writing, for the fifth arc running.** Two shape errors surfaced in the probe rather than in the module: `energyMomentumOp` and `momentum_selfAdjoint` are structure FIELDS (`qft.energyMomentumOp`), not globals; and a `have`-bound anonymous constructor is opaque to the subsequent `rw`, so the uniqueness step has to be inlined into the `heq` statement rather than named first.
- **WORKED — letting `show` do the definitional unfolding rather than fighting it.** `BorelPVM4.marginalPVMB` is defined by `proj S hS := E4.proj ((fun p => p μ) ⁻¹' S) _`, so a single `show ... ((fun p => p 0) ⁻¹' Set.Iio (0:ℝ)) _` puts the goal in exactly the form `qft.spectralCondition` consumes, measurability side-condition and all.
- **DIDN'T WORK — my first instinct that this needed new mathematics.** I had it filed as "small but real". It is small and it is *entirely* composition: three existing facts, no new analysis, no new lemma. The only reason it looked open is that the three live in three different files.

## Proof patterns discovered

**A repair filed under one motivation pays out under another, and the second
payout is invisible from the filing.**

The s797 all-sets → Borel migration was motivated and recorded as removing a
set-theoretic vacuity (`Eall` may not exist under CH). Its *other* consequence —
that the spectral measure becomes unique, so two differently-constructed measures
of the same operator are provably the same object — is what makes today's theorem
one line rather than a construction. Nothing in the s797 record mentions
uniqueness as a benefit; it is a benefit anyway.

*How to apply:* when a structural migration lands, ask what became **sayable**
that was not before, separately from what it was intended to fix. Uniqueness,
extensionality, and decidability results are the usual second dividends, and they
tend to unblock theorems filed elsewhere as open.

## Difficulty calibration

- `WightmanTheory.spectralMeasureH_vanishes_below_zero`: rated small-but-real ("needs new mathematics on the marginal side"), actually pure composition of three existing facts — `represents`, `spectralMeasureB_subsingleton`, `spectralCondition` — with no new analysis at all. It looked open because the three facts live in three files.
- `WightmanTheory.spectralCondition` application: rated medium (expected to need a `Set.subset_compl` massage), actually one lambda — `fun p hp hcone => absurd hcone.1 (not_le.mpr hp)`.
- The `BorelPVM4.marginalPVMB 0` / `Set.Iio 0` unfolding: rated medium (expected to fight `BorelPVM4.proj`'s measurability argument), actually free — `show` puts the goal in preimage form and the measurability side-condition is discharged by the definition.
- Whole iteration: rated medium at one sitting, actually easy at one probe plus one edit. Fourth mispricing in five sessions, and the fourth in the *same direction* — I keep overpricing composition and underpricing instruments.

## Literature

- **Streater & Wightman**, *PCT, Spin and Statistics, and All That*, Ch. 3,
  Axiom W3 — the spectral condition as classically stated: the joint spectrum of
  `(P₀, P₁, P₂, P₃)` lies in the closed forward cone `V⁺`. The classical
  statement is *read* as giving positive energy; this session is that reading
  made derivable rather than assumed.
- **Reed & Simon**, *Methods of Modern Mathematical Physics* Vol. I, Thm VIII.6 —
  the multi-dimensional spectral theorem for commuting self-adjoint operators,
  which is what licenses a joint measure whose marginals represent the
  components.
- **Osterwalder & Schrader**, Commun. Math. Phys. **31** (1973) 83 / **42**
  (1975) 281 — the reconstruction theorem produces "a self-adjoint Hamiltonian
  with **non-negative spectrum**"; see
  [Osterwalder–Schrader axioms (MathWorld)](https://mathworld.wolfram.com/Osterwalder-SchraderAxioms.html).
  That non-negativity is the fact this session derives on the Wightman side, and
  it is the reason the s820 clamp is physically invisible.
- **Banach & Kuratowski (1929)** — the measure-theoretic obstruction that made
  the all-sets grade CH-unsatisfiable, and hence the reason the Borel migration
  (and its uniqueness dividend) happened at all.

## Formalization insights

**What Lean forced precision on.** In every textbook, "the spectral condition"
and "the Hamiltonian has non-negative spectrum" are the same sentence. In the
formalization they are two fields of a structure with no stated relation, and the
step between them — the joint measure's 0-marginal *is* the Hamiltonian's measure
— is a genuine appeal to uniqueness. The textbook can elide it because it never
constructs two candidate measures; Lean can hold two and needs to be told they
coincide.

**What was surprising.** That the proof is composition rather than construction,
and that the composing step came from a migration filed for an unrelated reason.
I had assumed this required work on the marginal side.

## In plain language

A quantum theory's momentum comes in four parts — one energy and three spatial —
and the axiom that forbids nonsense says the four *together* never point outside
a certain cone. Everyone reads that as also saying energy is never negative,
because the cone requires it. But the library stores the energy measurement
apparatus and the four-part apparatus as two separate things, and had never said
they agree, so the obvious consequence was not actually available.

Today it is. The route is that the four-part apparatus, restricted to its energy
component, is itself a perfectly good energy apparatus — and there is only ever
*one* such apparatus for a given observable, so the two must be the same device.
That uniqueness only became true of this library last month, when the spectral
machinery was rebuilt on the well-behaved class of measurable sets; the rebuild
was done to remove a different problem entirely.

Analogy confidence: 87/100
Breaks down where: "only ever one such apparatus" is uniqueness of the spectral
measure at Borel grade, which is a theorem about *representations* of a
self-adjoint operator, not a physical fact about instruments — and it fails at
the all-sets grade for reasons that have nothing to do with physics.

## How this connects to the mass gap

This is the premise the s820 clamp needed to become an operator identity rather
than a kernel identity, and therefore the gate on retiring the last
refuted-axiom-carrying chain from the Wightman→OS road. The mass gap is not
closer; the road's oldest remaining piece of debt now has a stated route to
removal rather than a docstring saying why it cannot be removed.

## What should happen next

1. **Assemble operator agreement and retire the old chain.** With this theorem,
   `spectralLaplace = spectralLaplaceC` on any Wightman theory's measure should
   follow, and `spectralLaplace` / `schwingerTwoPoint` / their decay theorems can
   go. That removes the last carrier of `weighted_stepFun_L2_convergence` from
   the OS road.
2. **`prop-2026-08-12-012`** — the refuted-vs-debt prose detector (s822 measured
   its ground truth).
3. **Ask the s797-shaped question of other migrations:** what became *sayable*?
   Today's pattern says the answer is filed nowhere.
4. **For Mischa:** queue is 18; `prop-2026-08-08-006` and `-005` first.

## Open questions

- **How many other carried-forward items are composition rather than
  construction?** This one survived three journals unattempted and cost one
  probe. The presumption of difficulty that accrues to a re-listed item is
  itself a bias worth measuring — and it is the same over-pricing shape recorded
  in s821 and s823.
- **Does `spectralLaplace = spectralLaplaceC` follow directly**, or does it need
  a density argument through `stepApprox`? The kernels agree on the support and
  the measure is now known to live there, but the two integrals are built by
  different convergence theorems, so equality may still want work.

## Sorry status changes

- Open: 6 → 6 · Permanent: 26 → 26 · `.sorry-db` `stats.done`: +1 genuine (scanner 684 → 685 pending
  rescan; the honest/scanner divergence of `prop-2026-08-12-011` is unaffected)

## Session audit

- Build: **clean, 8680 jobs** (module 8296)
- New declarations: 1, pure kernel
- Guards added: 1 × `assert_no_sorry`, 1 × `assert_pure_kernel`
- Probes before Lean: 1 (two shape errors caught in it)
- Commits: 1

## Files modified

- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`

## Activity log highlights

- `proved spectralMeasureH_vanishes_below_zero` — the tie named as missing, and
  it was composition
