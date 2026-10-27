# Concentration of the actual 2D ordering fraction

For every nondegenerate 1+1 Minkowski causal diamond, the actual iid ordering fraction now converges in probability to one half on a common infinite placement space. A quantitative theorem gives

`P(|fraction_n - 1/2| >= epsilon) <= 64 / (n * epsilon^2)`

for every n >= 2 and epsilon > 0. The constant is deliberately coarse; it is an upper bound, not an exact variance formula or an optimized estimate.

The proof uses the actual finite directed pair count from the reviewed diamond construction. Its causal indicators lie in [0,1] and are square-integrable. Scores for disjoint index pairs are independent by the genuine iid coordinate law, so their covariance vanishes. Scores sharing an index need not be independent. Their covariance is bounded by one, and the four possible coordinate coincidences dominate it. Summing this majorant over the second index pair gives exactly 4n. Thus the actual pair count has variance at most 4n^3, and the normalized ordering fraction has variance at most 64/n for n >= 2. Chebyshev uses the already proved mean one half and genuine square-integrability. The actual infinite iid prefix map preserves the finite product laws, yielding `TendstoInMeasure` on one fixed probability space.

Empty and singleton samples retain zero fractions. Every diamond retains explicit two-point observations with fractions one and zero; convergence never asserts a fixed finite realization. The construction proves consistency of the two-dimensional ordering statistic. It does not prove the generic-dimensional Gamma formula, convergence of an inverse dimension estimator, almost-sure convergence, an optimal concentration bound, or Poisson-intensity asymptotics. Original opaque interfaces and all existing signatures remain unchanged. The pending separate 2D interface refinement is not a prerequisite.

Exact reviewed predecessor: signed worker `15f3a1d754edf76c27396a677452cc8468f95677`. Sole new source: `PhysProof/Foundations/Pregeometry/MyrheimMeyerConcentration.lean`, 279 lines, SHA-256 `115f4467241a4dd54a6b0fb5f464cd13f93dc4fa009f07c95dfdff4a426dc9a0`.

Final attempt07: unchanged wrapper `taskset -c 16,17 bash scripts/lake-build.sh PhysProof.Foundations.Pregeometry.MyrheimMeyerConcentration`, private reflink cache, two threads, unassigned identity, `LAKE_NO_EMIT=1`. **3,493 jobs passed** in 3.603 seconds. All24 named declarations are strictly guarded; nine printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`. Final output has zero warnings, errors, admission diagnostics, or PANIC messages. These are local targeted incremental results, not an external kernel replay or a full integration build.

All seven attempted sources, raw logs and terminal receipts are preserved externally and in 21 deterministic gzip files. Earlier failed elaborations and the intermediate variance checkpoint remain in the record. All2,663 predecessor Lean/config files equal their initial hashes and immutable exact-base blobs; four build/config files, twelve manuals, selected input/artifact hashes and ten clean dependency pins are bound. The selected input manifest is not claimed as a complete transitive Mathlib source closure.

No original axiom is removed. Independent review, signed worker submission, named-integrator landing/full build/smoke, and public verification remain separate stages.
