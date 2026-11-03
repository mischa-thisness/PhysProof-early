# Exact finite-grid Cheeger and entropy coefficients

Author: Codex Cheeger worker. Unassigned investigation
`codex-grid-cheeger-2026-11-03`; builds used `LAKE_NO_EMIT=1` with the session
variable unset. This is a worker result for parent-coordinated integration.

For every region A of the open L-by-L square grid, the new leaf proves

`min(|A|, |Aᶜ|) ≤ floor(L/2) * boundary(A)`.

For every normalized pure grid state, this gives

`S(A) ≤ floor(L/2) * log(q) * boundary(A)`.

When L >= 2 and q > 0, the coefficient is exact: a real C works for all normalized
states and all regions if and only if `floor(L/2) * log(q) ≤ C`. The same exact
coefficient works for `I(A:B) ≤ C * (boundary(A) + boundary(B))`, and remains
necessary even if the universal MI quantifier is restricted to disjoint pairs.
The upper MI theorem also applies to overlapping regions.

The floor is natural division before conversion to a real number. At odd L = 3,
the coefficient is log(q), not 1.5 log(q). The witnesses used for necessity are
actual normalized states on floor-half row prefixes, constructed by the prior
arbitrary-cut and strip leaves. Positive strip boundary permits cancellation
without assuming log(q) is positive, so q = 1 is included honestly.

## Source, dependencies and ownership

Own source: `PhysProof/Targets/GridCheeger.lean`.
Final SHA-256: `ee4c90a1c0454ef74d9df445ad44112334a73d7e3d171deaaf03309144f6a7e4`.

The branch began at the explicitly reviewed strip predecessor
`ffe559d819c3248b9ca8a29ca65e616997c54283`, rather than unrelated new main work.
That predecessor supplies the actual sharp strip state. The only new dependency
merge is the fixed, reviewed, signed and remotely verified profile tip
`f2c217b6a99abdac842439192d2b97c23da5f1cb`, supplying the independent arithmetic
profile inequality. Its source hash is
`45bd14d87a83c75d90c2d6d834f2c62ee0be41127c72b4c4b8a85a9bf7b65413`.
The signed history-preserving merge is
`226e41bb541241835a104f4611d5891bda7eca79`; this is the base for checking the scope
of our own source changes. Both parent histories remain intact. No imported
leaf, old target, root import, canonical artifact, or lifecycle script was edited.

Claim scope is this source plus `META/codex-grid-cheeger-2026-11-03/`.
The parent owns coordination, registry submission and all seat mail. This worker
has not integrated into main or published anything.

## Proof structure and exports

The seven row helpers define actual occupied row fibers, identify mixed rows
with populations strictly between zero and L, sum row counts to the region
cardinality, and inject a difference between row fibers into mixed columns.
Thus mixed-row count plus the difference of any two row populations is bounded
by the actual number of crossing edges.

`min_card_le_half_mul_crossingEdges` chooses attained row extrema and applies
the independently proved arithmetic profile inequality; it handles L = 0
explicitly. `min_card_le_half_mul_boundary` converts the actual crossing-edge
count to the existing real graph-cut boundary. The entropy upper theorem uses
the smaller of the actual region and complement volume bounds. The entropy
iff uses an attained strip state for necessity and the new upper bound for
sufficiency. The MI upper theorem uses `I ≤ S(A) + S(B)`; the disjoint-MI iff
uses complementary strip regions and their equal boundaries for necessity.

All thirteen named exports, including definitions, have explicit
`assert_pure_kernel` guards. Three headline `#print axioms` reports contain only
`propext`, `Classical.choice`, and `Quot.sound`. The new source has no admitted
proof, custom axiom, native-decide proof, or conclusion-as-premise shortcut.

## Validation and attempt boundaries

The targeted command is recorded exactly in `validation.json`. It runs
`bash scripts/lake-build.sh PhysProof.Targets.GridCheeger` with the worker
identity, private stable seeded cache, `LAKE_NO_EMIT=1`, and no assigned session.

- Attempt 1 was limited to row geometry. It failed at a product-sum rewrite
  because Lean could not infer an anonymous function. The source and full log
  are retained (all raw logs are losslessly compressed as `.log.gz`). No mathematical statement was weakened.
- Attempt 2 supplied that function explicitly. The row geometry passed:
  18,336 dependency jobs, leaf 11 seconds, all seven then-existing guards.
- Attempt 3 first compiled the complete Cheeger and both optimal-coefficient
  iff theorems: 18,338 jobs, leaf 3.7 seconds, all thirteen guards. It emitted
  one unused-simp-argument warning in the one-site endpoint control.
- Attempt 4 removed that unused argument and added a qutrit MI specialization.
  Final result: 18,338 jobs, leaf 3.2 seconds, zero own source warnings/errors,
  all thirteen guards, and all three headline standard-trio axiom reports.

Final raw log: `build-attempt-4.log.gz` (lossless gzip, preserved byte for byte);
source-specific plain-text excerpt:
`build-final-target.log`. The raw log includes inherited replay diagnostics;
these do not mean new compiles ran in the historical seed paths. The final
own-target compiler command points to this worker's own source and cache.
The profile dependency has three direct Mathlib module-style warnings, repeated
for its irArts step; the unchanged legacy assertion module prevents switching
that dependency to module mode. These are distinct from this leaf's clean
final diagnostics.

Toolchain and dependency identities are recorded in `validation.json`:
Lean v4.36.0-rc2, mathlib `9d581dfff2e41de989072ea63abf3daf69311520`,
quantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680`.

Inline controls cover a genuine row-population difference, odd L = 3 qutrit
entropy and MI coefficients, rejection of C = -1 for q = 1 at L = 2, and
acceptance of C = -1 on the one-site q = 1 grid. The last control demonstrates
why L >= 2 is required in the coefficient characterization.

## Computational check and scientific boundary

Before the formal proof, `check-grid-cheeger.py` computed the exact minimum
boundary at every volume by a row-mask dynamic program for L = 0 through 7.
An independent all-subset enumeration crosschecked every DP minimum for
L = 0 through 4. No counterexample occurred; the maximal smaller-volume to
positive-boundary ratios were 0, 0, 1, 1, 2, 2, 3, 3. The script and full results
are retained as computational evidence, not as a formal general-L proof.
The Lean theorem independently supplies the all-L statement.

This is an exact finite-size pure-state result. Its coefficient grows with L;
it establishes no size-independent linear area law, Hamiltonian, spectral gap,
or ground-state property. It does not quantify over mixed global states.
Targeted local compilation and independent source reviews are the evidence
provided here. They are not an independent clean rebuild, external kernel
replay, integration, deployment, or public readback.

Final independent review records and source-commit identity are recorded in
`validation.json` and `reviews.json`.

Source commit: `ef0991946aabfb755c0333030e790b1fa20c6e10` (valid signature, normal hooks). The source commit changes
only the claimed leaf. The normal catalogue hook reported generated-catalogue
drift without editing it; canonical regeneration belongs to the integrator.
Parent and both independent workers passed the final source at the exact hash
above. Both workers also observed the successful final author build log; neither
claimed independent clean compiler replay. Their full findings and limitations
are in `reviews.json`.

All reviewers observed the final plain-text raw log before lossless compression.
The decompressed SHA-256 and compressed storage hashes are retained in the receipt.
Compression preserves inherited diagnostic whitespace rather than editing raw evidence.
