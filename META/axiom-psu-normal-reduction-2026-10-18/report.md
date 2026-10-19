# Exact retirement of the PSU(n) simplicity axiom

The original `psu_simple_axiom` is now a theorem with exactly the same type:
for every `n ≥ 2`, every abstract normal subgroup of
`SpecialUnitaryGroup n / center` is trivial or the whole group. The public
`psu_algebraically_simple` exposes the result. No closedness, connectedness,
regularity, or new mathematical assumption was added.

This also removes the named axiom from `sun_simple`, the general
`instCompactSimpleLieGroupSU`, and `SU3_is_compact_simple`; all have strict
pure-kernel guards. This is algebraic group theory, not a Yang–Mills mass-gap
proof or a construction of the opaque exceptional groups.

## Proof

1. Gemini's checked SU(2) axis-angle addition gives an explicit square root of
   each SU(2) element. Its center has order two, hence exponent two.
2. A subgroup surjecting modulo that center contains every square. Square-root
   surjectivity therefore upgrades the proved PSU(2) simplicity result to the
   full noncentral-normal-subgroup dichotomy for SU(2).
3. The diagonal worker corrects any unitary conjugator's determinant with a
   scalar nth root. Thus a normal SU(n) subgroup is invariant under unitary
   conjugation; spectral diagonalization supplies two unequal diagonal phases.
4. The two-plane worker's explicit 3/5, 4/5 rotation commutator produces a
   noncentral element in an SU(2) coordinate subgroup. Step 2 supplies the
   whole coordinate subgroup, and permutation conjugacy supplies every pair.
5. The generation worker factors any determinant-one diagonal into ordered
   two-coordinate phase matrices. Diagonalization gives the full SU(n) group.
6. The normal-subgroup preimage under the center quotient proves the original
   PSU(n) statement.

The dimension-two base is proved earlier in the file from SO(3), without
using the general-dimensional axiom. The import graph is acyclic.

## Evidence

- `build05.log`: wrapper target build passed, **8279 jobs**, exit 0.
- `#print axioms PhysProof.psu_algebraically_simple` returned exactly
  `[propext, Classical.choice, Quot.sound]`.
- Fourteen new strict kernel guards cover the reductions, original private
  declaration, public result, and downstream compact-simple instances.
- `statement-preservation.json`: exact declaration text matches after only
  whitespace normalization and replacing the `axiom` keyword by `theorem`.
- Inline controls specialize to PSU(3) and retain SU(2)'s proper nontrivial
  center as a counterexample to omitting the center quotient.
- Support controls include nonidentity complex SU(3) phase products and the
  SU(1) empty-product corner; see the generation worker's evidence.
- `build01.log` and `build02.log` retain the failed import/beta-reduction
  attempts. `build03.log` checked the SU(2) base; `build04.log` checked
  coordinate-block propagation. No failure evidence was discarded.
- Root and analysis workers independently reviewed the mathematical assembly
  before the final build and reported no issue. The build is the kernel evidence.
- Scoped source audits find no conditional-form or exfalso-vacuity findings.
  The axiom-discharge report's four findings are existing unrelated KillingForm,
  SU topology (retired separately, not merged into this worker), SO(n), and
  opaque Clebsch–Gordan declarations. The low-confidence generation `hn`
  unused-hypothesis finding is a textual false positive: `omega` uses it.

## Ownership and handoff

Author: Codex PSU normal reduction worker. Investigation has no assigned
session number and used `LAKE_NO_EMIT=1`; no global lifecycle or publication
was run. Fresh base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`.

Owned source: `SOConnectivity.lean` and `SpecialUnitaryNormalReduction.lean`.
The remaining source was merged from exact signed predecessor commits:

- Diagonal reduction: `b7b62c58e480ea76cad9f1f116f5b25207579010`.
- Two-plane embedding and commutator: `1b32ec4227b4b02d7928c64da2bc687e872551e0`.
- Finite phase generation: `62ef5e4668240685755c3ba638dcfea0cd7ebe4e`.

`validation.json` binds all five source files, the toolchain, manifest, and
successful log by hash. The registry submission binds this report and receipt
to the exact final commit. Normal hooks and signing remain enabled. The
coordinator still must combine this with the earlier four retirements and run
the integration full build. Submission, landing, and public deployment are
separate outcomes.

## Plain-language explanation

A normal subgroup must keep every transformed version of each element it
contains. One noncentral matrix reveals a two-coordinate rotation; those
rotations spread to every coordinate pair, and their finite products recover
all matrices in the group. The center consists of scalar transformations that
cannot reveal such a pair, which is why the theorem divides it out.
Analogy confidence: 90/100; this explanation omits the spectral and quotient
algebra but preserves the reason the center is the only obstruction.
