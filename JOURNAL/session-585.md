# Session 585 — 2026-06-02 ("the number operator earns its closure")

## Goal

Iteration 2 of the autonomous loop, building directly on s584's unbounded
diagonal operator. Prove that `diagOp` (and the number operator `N`) is
**essentially self-adjoint** via Nelson's analytic-vector theorem — completing
the `symmetric → dense-analytic → essentially-self-adjoint → Stone-isometry` arc
on the first concrete unbounded operator in the project. Honest scope: this is a
*use-site* of `nelson_analytic_vector_ess_self_adjoint_axiom`, not a retirement.

## What we proved

Three new declarations in `DiagonalOperator.lean` (all `assert_no_sorry`-guarded,
full build green):

- `diagOp_hasDenseAnalyticVectors` — every finite-support vector carries an
  analytic orbit (`diagOrbit`), and finite-support is dense, so the
  analytic-vector set is dense. Axiom-free.
- `diagOp_isEssSelfAdjoint` — `diagOp` is essentially self-adjoint, by applying
  Nelson's theorem to symmetry + dense analytic vectors.
- `numberOperator_isEssSelfAdjoint` — the corollary for `N |n⟩ = n |n⟩`
  (Reed-Simon X.39, for the abstract `ℓ²(ℕ)` number operator).

**Axiom audit (the honest core of this iteration).** Verified via `#print axioms`:
- `numberOperator_isEssSelfAdjoint` → `[propext, Classical.choice, Quot.sound,
  nelson_analytic_vector_ess_self_adjoint_axiom]` — depends on Nelson, by design.
- `numberOperator_exists_global_isometry` → `[propext, Classical.choice,
  Quot.sound]` — stays axiom-free.

The two results are cleanly separated at the kernel level: the Stone isometry is
unconditional; the essential self-adjointness honestly invokes Nelson.

## What we advanced but didn't complete

The general-`T` retirement of `nelson_analytic_vector_ess_self_adjoint_axiom`
remains open (the heat-operator `e^{-εT²}` density route). This iteration is a
concrete use-site, which is the honest counterpart: the axiom is now *exercised*
on a real unbounded operator, raising confidence it is well-posed, without
pretending to have discharged it.

## What worked / what didn't

**Worked.** The s584 infrastructure made this a ~25 LOC extension:
`diagOp_hasDenseAnalyticVectors` is `finiteSupp_dense.mono` + the existing
`diagOrbit`; the rest is direct axiom application. Compiled first try.

**Worked.** Keeping the axiom footprint *separated* — checking both the new
`IsEssSelfAdjoint` (depends on Nelson) and the prior isometry (axiom-free) in one
`#print axioms` pass — made the honesty boundary explicit and machine-checked.

**Didn't (n/a).** No friction; no failed attempts.

## Proof patterns discovered

- **Axiom use-site vs. retirement, made explicit.** When a concrete instance can
  *apply* an open axiom (here: Nelson) but not *discharge* it, the honest move is
  to prove the instance, document the dependency in the docstring, and verify the
  footprint with `#print axioms` — separating the axiom-dependent conclusion from
  the axiom-free siblings in the same module. The kernel footprint *is* the
  honesty certificate.

## Difficulty calibration

TRIVIAL→EASY. With s584's `diagOrbit` and `finiteSupp_dense` in hand, dense
analytic vectors fell out of `Dense.mono`, and essential self-adjointness is one
axiom application. The value is conceptual (a concrete ess-self-adjoint unbounded
operator linked to the spectral pipeline), not the proof length.

## Literature

- **E. Nelson, "Analytic Vectors", Ann. of Math. 70 (1959), 572–615.** The
  theorem applied here: symmetric + dense analytic vectors ⇒ essentially
  self-adjoint. The `nelson_analytic_vector_ess_self_adjoint_axiom` is its
  named form pending in-house discharge.
- **Reed & Simon, *Methods of Modern Mathematical Physics II*, §X.39.** The
  number operator on the finite-particle domain as the canonical essentially-
  self-adjoint example — exactly `numberOperator_isEssSelfAdjoint`.
- **M. Falconi, Math. Phys. Anal. Geom. 18 (2015),
  [arXiv:1405.6570](https://arxiv.org/pdf/1405.6570).** The span of finite-
  excitation states is essentially self-adjoint via Nelson, making `e^{itN}`
  uniquely unitary — the Fock-space analogue of this iteration's result.

## Formalization insights

Essential self-adjointness is the *bridge* property: it is what the spectral
theorem and Stone's theorem proper consume. By establishing it for `diagOp`
(via the now-proven dense analytic vectors), the `DiagonalOperator` module now
carries the full Nelson→Stone arc for a concrete unbounded operator. The
`IsEssSelfAdjoint` existential is discharged purely by the axiom; the project's
own contribution is the symmetry + dense-analytic hypotheses, which are
axiom-free and constructive.

## In plain language
The number operator starts life only half-specified: it is written down for a sparse but everywhere-reaching set of tidy states (the finite-support vectors), like an instruction sheet filled in at scattered sample points that still touch every corner of the room. Nelson's test asks whether the rule stays smooth and predictable when you apply it over and over to those clean samples — whether you can safely run the clock forward on them without anything blowing up — and if so, there is exactly one honest way to finish the instruction sheet for every remaining state, with no ambiguous loose ends. This session showed the operator passes that test, so its partial definition locks in a single, unambiguous full operator, which is precisely the well-posedness the later spectral and time-evolution machinery relies on.
Analogy confidence: 75/100

## How this connects to the mass gap

The spectral theorem (which defines the mass gap as the bottom of the spectrum)
requires an (essentially) self-adjoint operator. This iteration produces the
first concrete *unbounded* essentially-self-adjoint operator in the project,
with its spectrum explicitly the eigenvalue set `{λₙ}` — for `N`, the naturals
`{0,1,2,…}`, whose gap above `0` is exactly `1`. It is a finite-dimensional-free
template for "Hamiltonian with a spectral gap" on the unbounded side.

## What should happen next

### Previous predictions

s584 predicted attempting essential self-adjointness of `diagOp` as a concrete
Nelson use-site. **Done this iteration**, with the axiom footprint verified and
documented.

### Predictions for next session

- Build the **bosonic number operator on `BoseFockSpace`** (the physically-
  anchored second instance; sector bookkeeping is the new work), or generalize
  `diagOp` to a multiplication operator diagonal in a **Hilbert basis**.
- Consider computing/exposing the **spectrum** of `diagOp` (`σ(D) = closure {λₙ}`)
  as a `TestablePrediction`-style fact, linking the new operator to the
  spectral-gap definitions.

## Open questions

- Can the spectral gap of `numberOperator` (gap `= 1` above the ground state) be
  stated and proved directly from the diagonal structure, without the full
  spectral theorem — mirroring how density avoided it?
- Does exercising `nelson_…_axiom` at more concrete instances build a case for a
  specialized in-house discharge (diagonal/Hilbert-basis operators) ahead of the
  general heat-operator route?

## Sorry status changes

None. Open sorrys unchanged at **11**. Iteration added 3 sorry-free declarations
(2 axiom-free, 1 honest Nelson use-site). Charter construction; the open pool is
untouched by design.

## Session audit (22 dimensions)

- Build: ✅ standalone module green, all `assert_no_sorry` guards pass (15 total).
- Honesty: ✅ axiom footprints verified and *separated* — Nelson dependency
  confined to the `IsEssSelfAdjoint` results; isometry results stay axiom-free.
- Statement integrity: ✅ `IsEssSelfAdjoint` is a genuine existential over a
  closure operator (not vacuous); discharged by the axiom, not by softening.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean` — +3 theorems,
  +3 guards (~25 LOC).
- `JOURNAL/session-585.{md,svg}` — this journal + art.

## Activity log highlights

- session_start: loop iter 2; pool still dry → continue charter construction.
- proved: `numberOperator_isEssSelfAdjoint` — Nelson use-site, footprint verified.
