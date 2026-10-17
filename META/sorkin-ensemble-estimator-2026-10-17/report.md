# Three-path ensemble estimator derivation

The new finite model derives the ratio of averaged eight-setting contrasts to
averaged pairwise scales. It connects the detector-level cancellation already
submitted in `1009a061d85b7de9e0a2eba192d5f32652cf825c` to the averaging order in
equation 5 of [Kauten et al.](https://arxiv.org/html/1508.03253).

The key identity is `ratioOfMeans = meanOfRatios + covariance(scale, ratio) /
mean(scale)`. Each cycle has its own complete eight-setting readout; its
absolute pair contrasts are evaluated before averaging. Nonnegative normalized
weights represent an explicit finite collection or a finite sampling law.
Positive cycle scales make both ratios meaningful. The deterministic error
theorem needs only a positive aggregate measured scale and eight independently
justified error bounds per cycle. It gives `abs(ratioOfMeans) ≤ 8 E[eta] / E[scale]`;
it does not assume independent cycles or shrink worst-case error with sample size.

The controls are inhabited and distinguish issues that pure cancellation misses:

- Two equally weighted cycles have ratios `1/6` and `-1/12`, so their mean is
  `1/24` while the ratio of means is zero. The covariance is `-3/8`.
- Taking two independent fair draws from those cycles gives expected batch
  ratio `1/48`, despite a population ratio of zero. A ratio of averages does not
  acquire finite-sample unbiasedness merely by changing the order of division.
- Two opposite interference phases give average pair scale 2 but pair scale of
  the averaged eight readings zero. Moving the absolute values changes the
  estimator and can invalidate its denominator.
- A common positive gain and common background preserve the ratio. Gains and
  backgrounds may vary between cycles for the pointwise affine null; they must
  remain common across the eight settings within each cycle.

`SorkinEnsembleBridge.lean` connects the derived null to the two existing
numerical intervals. A separately justified aggregate error budget below
`31/10^6` puts the model ratio in the unchanged Kauten interval. This is a
sufficient numerical condition, not a calibration inferred from an error bar.
The published table is corrected for detector nonlinearity; that correction,
data selection, phase reconstruction and confidence coverage remain outside
this model. The two-draw example is a mathematical counterexample, not an
analysis of the published data. No experimental row or observation is added.

The primary source was re-read at its equations 4–5, table 2 and supplemental
discussion of fluctuations. Existing source lookup and reference-tool checks
are reused only at identical tool/catalogue hashes, recorded in
`reference-check-reuse.json`. The existing audit still reports 56 probable
untitled-citation misgrafts elsewhere; this is not a clean catalogue audit.

## Validation and integration

Final targeted wrapper build passed 8,288 jobs; full wrapper build passed
9,080 jobs with zero errors from six root linters. Fourteen new pure-kernel
guards cover the model and numerical bridges. The full root does not yet
import the new bridge; the explicit targeted build checks it. The preserved
root imports the predecessor detector lane. The integrator must land that
dependency first, add the bridge root import, rebuild the combined tree,
regenerate canonical stores and verify publication separately.

`check-evidence.py` verifies the two final sources against the snapshots taken
before the final builds, checks all ten dependency commits, validates the
plain-language blocks, scans only the new declarations for conditional form,
and checks exact preservation of the predecessor model, validation, root,
manifest and toolchain. The original measurements, uncertainties, old theorem
types and proofs are byte-for-byte unchanged. Failed elaboration attempt 1
and all source snapshots are retained with losslessly compressed build logs.

This worker used a private writable cache and `LAKE_NO_EMIT=1`, with no session
ID and no canonical lifecycle or publication operation. Independent review by
the photon-background worker passed at the exact source hashes. Compilation,
guard checks and arithmetic controls do not establish independent physical
validation, a fresh whole-environment kernel replay, hosted CI, integration,
or live dashboard publication.
