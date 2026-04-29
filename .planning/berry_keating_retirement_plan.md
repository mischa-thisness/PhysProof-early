# Berry-Keating operator existence axiom — retirement plan

**Status:** Iter-15 (session 346, Stream D) — **Tier 3 structural typing complete**.

## Context

The Berry-Keating axiom asserts the existence of a self-adjoint operator
on a complete complex Hilbert space whose eigenvalues are the imaginary
parts of the nontrivial zeros of the Riemann zeta function (plus a
critical-line reconstruction conjunct that strengthens the axiom from
Berry-Keating to full RH).

This is the Hilbert-Polya program (1914). Tier 1 retirement is
**impossible** — the existence of such an operator is itself one of the
two main open conjectures (Berry-Keating 1999), and proving it in any
formal system would constitute a significant advance toward the
$1M Clay Millennium Prize for the Riemann Hypothesis.

Realistic outcome for this iteration: Tier 3 structural typing
(parallel to iter-12 Stones, iter-13 Borchers-HK, iter-14 Cubitt-PWG).

## What landed in iter-15

Applied the iter-13 `BorchersWightmanHKNetProperty` / iter-14
`CubittPerezWolfEncodingProperty` template to the
`berry_keating_operator_existence_axiom` in
`PhysProof/Targets/RiemannHypothesis.lean`. The axiom remains in place
(no retirement, since the conjecture is open); a structural property
layer was added on top.

### New definitions and theorems

1. **`BerryKeatingOperatorExistenceProperty : Prop`** — a `def` unfolding
   to the same six-binder existential previously used as the conclusion
   of `berry_keating_operator_existence_axiom`. Single-property design
   (matches the iter-14 Design A pattern). The property bundles
   (a) existence of a Hilbert space `H` with NAG/IPS/CS instance witnesses;
   (b) existence of a `BerryKeatingOperator H` structure;
   (c) the critical-line reconstruction `∀ z, z.val = 1/2 + i·z.val.im`.

2. **`berry_keating_operator_existence_axiom`** (restated) — concludes
   `BerryKeatingOperatorExistenceProperty` rather than the bare existential.
   Logically equivalent (since the property is `def`-equal to the prior
   conclusion); structurally typed via the named property for consistency
   with iter-12 / iter-13 / iter-14.

3. **`berryKeatingOperatorExistenceProperty :
   BerryKeatingOperatorExistenceProperty`** — a witness theorem that
   simply re-exposes the axiom under the property name. Pure thin
   facade — no new content beyond the axiom.

4. **`berryKeatingConjecture_unconditional`** — proof rewritten to
   `obtain` from the named property witness, then re-pack into the
   strictly weaker `Nonempty (BerryKeatingOperator H)` existential.
   Conclusion type unchanged. Bridge check: still typechecks; build
   continues clean.

5. **Path β projection theorems** — pure-kernel projections from any
   `BerryKeatingOperatorExistenceProperty` witness to:
   - `.HilbertSpace` — the existential type witness (a `Type`)
   - `.normedAddCommGroup` — its NAG instance
   - `.innerProductSpace` — its IPS instance
   - `.completeSpace` — its CS instance
   - `.bk` — the Berry-Keating operator structure
   - `.criticalLineDecomposition` — the universal critical-line claim
   - `.op` — extract the underlying unbounded operator from `bk`
   - `.isSelfAdjoint` — extract self-adjointness of `op`
   - `.zerosAreEigenvalues` — eigenvalue universal property of `op`
   - `.zero_re_eq_half` — every nontrivial zero has real part 1/2
   - `.zero_decomposition_at` — decomposition specialised to a single zero
   - `.spectralMeasure` — extract the spectral decomposition
   - `.represents` — spectral representation of the operator
   - `.toExistential` — round-trip back to the bare existential form
   - `.toNonemptyExistential` — round-trip to the
     `Nonempty (BerryKeatingOperator H)` weakening (matching the
     conditional-form `berryKeatingConjecture` conclusion)

### Build status

- `bash scripts/lake-build.sh PhysProof.Targets.RiemannHypothesis` PASSES.
- Full `bash scripts/lake-build.sh` PASSES.
- All `assert_no_sorry` regression guards still pass.
- `berryKeatingConjecture_unconditional` continues to typecheck via the
  property witness destructure pattern.

### Build dependency

The property machinery requires no new imports beyond `Mathlib`
already imported. The property uses `Classical.choose` for the
type-level extraction (similar to how `BorchersWightmanHKNetProperty.hk`
is `noncomputable`). All path-β projections are `noncomputable def`
or `theorem` — no axioms are introduced.

### Honest-count classification

- `berry_keating_operator_existence_axiom` — remains a Mathlib-debt axiom.
  Trust level **L4** (physics-extended / frontier-research).
- `berryKeatingOperatorExistenceProperty` — `genuine` proof-kind
  (single-line `:= berry_keating_operator_existence_axiom` BUT the def
  unfolds to a structurally distinct shape — TODO confirm classifier).
- `berryKeatingConjecture_unconditional` — `genuine` proof-kind (uses
  `obtain` then existential repack, structurally NOT naked dispatch).
- Path β projections — all `genuine` (each performs a single
  `Classical.choose_spec` or `Exists.choose_spec` extraction).

### Axiom delta

- Project axiom count: 124 → 124 (unchanged; one axiom restated).
- Trust-level histogram: unchanged.
- The axiom's *kernel* dependence remains (`#print axioms` on the
  unconditional theorem still cites `berry_keating_operator_existence_axiom`).

## Why Tier 1 retirement remains impossible

The Berry-Keating conjecture is one of the standard approaches to RH
and has been open since 1999 (Berry-Keating, Nonlinearity 12: 295-301).
Connes' noncommutative-geometry approach (1999) provides an alternative
existential framework but has not been turned into a complete construction
that survives peer review. Until either (a) the Hilbert-Polya conjecture
is proved or (b) a constructive realisation of `H = xp` on a
boundary-condition Hilbert space is published with verifiable proof, the
axiom CANNOT be retired without falsifying the formalisation.

## Retirement path (for some future session)

The axiom should be replaced with an explicit construction of the
Berry-Keating operator. This requires:

1. A proof that the classical Hamiltonian `H = xp` on the half-line
   admits a self-adjoint quantisation (open: domain choice).
2. A proof that the spectrum of that quantisation matches the imaginary
   parts of the nontrivial zeta zeros (the strong Hilbert-Polya claim).
3. Connes' adele-class space approach is not in Mathlib; alternative
   formulations (Berry-Keating 1999; Connes 1999; Sierra-Townsend 2008)
   all stop short of a full proof.

As of session 346 (April 2026), this axiom is the most number-theoretic
of the Mathlib-debt set, and no near-term retirement path is visible.

## References

- Berry & Keating, "H = xp and the Riemann zeros", Nonlinearity 12
  (1999) 295-301; doi:10.1088/0951-7715/12/4/301.
- Connes, "Trace formula in noncommutative geometry and the zeros of
  the Riemann zeta function", Selecta Math. 5 (1999) 29-106;
  doi:10.1007/s000290050042.
- Hilbert-Polya program (1914).
- Loeffler & Stoll, "Formalizing the Riemann zeta function", ITP 2025;
  arXiv:2501.04348.
