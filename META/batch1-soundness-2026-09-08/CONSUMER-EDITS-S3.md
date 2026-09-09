# S3 — consumer edits, verbatim replacement text

## 1. `/home/mischa/projects/PhysProof/PhysProof.lean` lines 735-771

DELETE lines 763-771 entirely (both `assert_axiom_carriers_confined_matching`
blocks). They cannot be edited to keep working: `PhysProof/Util/AxiomCarriers.lean:497-502`
throws `assert_axiom_carriers_confined_matching failed (STALE PATTERN): no axiom
matches '{pat}'` when the pattern matches nothing, so deleting either axiom
while leaving its block behind BREAKS THE BUILD. That is the rot guard working
as designed.

REPLACE lines 735-771 with:

```lean
-- ============================================================
-- Carrier confinement: the two bisection axioms — RETIRED (session 906)
-- ============================================================
-- s803 pinned `bisectLimit_is_eigenvalue_axiom` and
-- `bisectNth_converges_to_ith_axiom` at two carriers each (the axiom and its
-- own wrapper) and said "Neither is known false ... the truth question stays
-- open". It is no longer open. Each is KERNEL-REFUTED on its own — `False`
-- from each axiom alone, no other project axiom in either closure — at the
-- file's own s802 countermodel `!![-1,0,-2; 0,-2,0; -2,0,1]`, where the
-- bisection at index 1 converges to `-1` and `-1` is not an eigenvalue.
-- Found by the 2026-09-05 papers+source audit (unit S3), reproduced twice.
--
-- Both axioms were DELETED. The refutations survive the deletion because they
-- are stated in hypothesis form:
-- `bisectLimit_is_eigenvalue_hypothesis_yields_false` and
-- `bisectNth_converges_to_ith_hypothesis_yields_false`
-- (FiniteDimSpectral.lean, both `assert_pure_kernel`). The two public wrappers
-- kept their names and their conclusions and gained the classical Sturm
-- hypothesis `IsUnreducedTridiagonal`, which the countermodel provably fails
-- and a witness provably satisfies; both now carry honest sorrys.
--
-- The two `assert_axiom_carriers_confined_matching` blocks that stood here are
-- REMOVED rather than edited: with the axioms gone their patterns match no
-- axiom, and the matching form fails loudly on that (STALE PATTERN) rather
-- than going silently vacuous — which is why the s803 comment said retiring a
-- target would break the build here. It did. Registry: `.refuted-axioms.json`
-- → `retired`.
```

## 2. `/home/mischa/projects/PhysProof/PhysProof/Axioms/MathLibDebt.lean` lines 1069-1075

CURRENT:

```lean
    "countEigsBelow_eq_spectrum_count",
    "bisectLimit_is_eigenvalue_axiom",
    "bisectNth_converges_to_ith_axiom",
      -- Foundations/ComputableAnalysis/FiniteDimSpectral.lean. Outside
      -- Layers 1-15 (computable spectral bisection is not on the YM road)
      -- but squarely provable in-house: ~400-600 LOC for the eigenvalue
      -- count and ~100-150 each for the bisection limit/convergence pair.
```

REPLACE WITH:

```lean
    "countEigsBelow_eq_spectrum_count",
      -- Foundations/ComputableAnalysis/FiniteDimSpectral.lean. Outside
      -- Layers 1-15 (computable spectral bisection is not on the YM road)
      -- but squarely provable in-house under its 2026-08-06 `hminors` guard
      -- (Jacobi's theorem): ~400-600 LOC. NOTE (audit S3, 2026-09-08): it has
      -- ZERO carriers today — the two axioms that used to "follow from" it
      -- were independent axioms and are now gone — so its only current effect
      -- is on this list and on the dashboard's import-derived
      -- `axioms_in_closure`.
      --
      -- REMOVED 2026-09-08: "bisectLimit_is_eigenvalue_axiom" and
      -- "bisectNth_converges_to_ith_axiom". They were never build-queue debt:
      -- each is KERNEL-REFUTED (`False` from each alone; audit unit S3,
      -- countermodel `!![-1,0,-2; 0,-2,0; -2,0,1]`) and both were deleted, with
      -- the refutations kept in hypothesis form and registered in
      -- `.refuted-axioms.json` → `retired`. A refuted axiom is a false
      -- statement, not a thing we are queued to build; listing one here reads
      -- as "planned work" and hides a soundness defect (same defect class as
      -- prop-2026-08-12-012). What IS queued is the mathematics the two
      -- restated wrappers now need: the Sturm count for unreduced tridiagonal
      -- matrices (~600-900 LOC) plus the bisection invariant (~150-250 LOC),
      -- tracked as open sorrys in FiniteDimSpectral.lean rather than as axioms.
```

## 3. `/home/mischa/projects/PhysProof/PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` lines 1136-1137

DELETE:

```lean
assert_no_sorry bisectLimit_is_eigenvalue
assert_no_sorry bisectNth_converges_to_ith
```

These are in the auto-generated block (`scripts/generate-guards.py`, run by
`make end`), but they must be deleted in the SAME commit as the restatement or
the build fails immediately — the generator only catches up afterwards.

## 4. `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:915` (s239 tombstone)

CURRENT tail of the `computableEigenvalues_agree` tombstone:

```
    To restore: write a `RatHermitian.sortedEigenvalues : Fin n → ℝ`
    helper that bypasses `Fintype.equivOfCardEq`, then state and prove
    `(H.computableEigenvalues hn i).toReal = H.sortedEigenvalues i`
    using `bisectNth_converges_to_ith_axiom`.
```

REPLACE the last clause: `bisectNth_converges_to_ith_axiom` no longer exists and
was false; restoring against it would have imported the falsity.

```
    To restore: write a `RatHermitian.sortedEigenvalues : Fin n → ℝ`
    helper that bypasses `Fintype.equivOfCardEq`, then state and prove
    `(H.computableEigenvalues hn i).toReal = H.sortedEigenvalues i`
    from the restated `bisectNth_converges_to_ith` — which now carries
    `IsUnreducedTridiagonal` and is itself open. Not from the axiom that used
    to sit under it: that axiom was kernel-refuted and deleted on 2026-09-08,
    so the s239 restoration route would have imported a false statement.
```

## 5. `PhysProof/Foundations/ComputableAnalysis/PredictionEquivalence.lean:218` and `:314`

:218 currently reads "... even though its *agreement* with Mathlib eigenvalues
is sorry'd in `bisectNth_converges_to_ith`". That was FALSE while the wrapper
was axiom-discharged and becomes TRUE again after the repair, but the sentence
should name what happened:

```
  --   is `sorry`'d in `bisectNth_converges_to_ith` — restated 2026-09-08 under
  --   `IsUnreducedTridiagonal` after the axiom beneath it was kernel-refuted
  --   and deleted; see that theorem's docstring).
```

:314 currently reads "(blocked on bisectNth_converges_to_ith → Sylvester's
law)". Keep the dependency, add the reason:

```
-- `H.computableEigenvalues` (blocked on bisectNth_converges_to_ith → an
-- in-house Sturm count; the pre-2026-09-08 axiom form of that theorem was
-- FALSE — `bisectNth_converges_to_ith_hypothesis_yields_false` — so this is
-- an open construction, not a deferred one)
```

## 6. `dashboard/src/html/glossary.js:1481-1482` — a FALSE public claim, before and after

Both the PLG block (:1481) and the prose (:1482) say the flagship
`physical_predictions_are_computable` "rides on"/"is discharged through"
`bisectNth_converges_to_ith_axiom`. **That is not true today** and was probably
never true:

```
'PhysProof.physical_predictions_are_computable' depends on axioms:
  [propext, Classical.choice, Quot.sound]
```

and `.axiom-closure-census.json` gives each bisection axiom exactly two
carriers, both inside `FiniteDimSpectral.lean`. Replace "the eigenvalue-root
step it depends on is discharged through a Mathlib-debt axiom,
`bisectNth_converges_to_ith_axiom`" with something the census supports, e.g.
"the flagship is pure kernel; what is NOT closed sits one module away — the
eigenvalue-agreement bridge in `FiniteDimSpectral.lean`, whose bisection
convergence theorem was kernel-refuted in its unhypothesised form on 2026-09-08
and is now an open sorry under the classical Sturm hypothesis."

This is public-facing and independent of whether the rest of the repair lands.

## 7. `docs/MATHLIB-BLOCKERS-REPORT.md` §Gap 5 (lines 303-311) and line 574-580

Gap 5's "Affected open sorrys: 4" list is stale on every line (two of the four
were deleted in s239 and s203-era work; the line numbers `:533`, `:549` are
~270 lines off). Add, under the existing s397 charter banner:

```
> **2026-09-08 (audit unit S3).** Two of the four items below were never
> blocked and never debt: `bisectLimit_is_eigenvalue` and
> `bisectNth_converges_to_ith` were discharged against axioms that are now
> KERNEL-REFUTED and deleted. They are open sorrys again, restated under
> `IsUnreducedTridiagonal`. The gap that is real is narrower and sharper than
> "Sylvester's law": `signChanges`' zero convention, which is correct exactly
> for unreduced tridiagonal matrices and wrong in general.
```

## 8. `.refuted-axioms.json`

Append both objects from `refuted-axioms-entries-S3.json` to the `retired`
array (NOT `axioms` — the axioms are deleted, so they can carry no consumers
and must not feed the warrant-empty join, per the file's own `description`).

## 9. Regenerated, not hand-edited

`.sorry-db` (both records flip `done`/`axiom_discharged` → open, `sorry_count`
1), `.axiom-closure-census.json`, `.axiom-stratification.json`,
`.axiom-dependency-matrix.json`, `.axiom-discharge-report.json`,
`.decl-index.json`, `.signature-registry` (signature drift WILL fire on both
names — that is correct and should be acknowledged in the journal, not
suppressed), `.trust-factors.json`, `Papers/modules/*.html`.
