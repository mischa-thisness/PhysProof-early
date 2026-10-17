# Conditional Poisson photon-counting bridge

The new `Physics/Quantum/SemiclassicalPhotonCounting.lean` derives the count
statistics of a finite mixture of Poisson laws and connects those statistics
to the existing intensity-model exclusion in `AntibunchingSourceTest.lean`.
It fills the intensity-to-count moment step under an explicit conditional
Poisson photodetection model. It does not establish that an apparatus obeys
that model or independently authenticate its reported data.

## Scope and baseline

- Base: `5dd1fec875bca46e4a78c1936f4999d69168072e`, fetched `origin/main`.
- Worker branch: `codex/semiclassical-photon-counting`.
- Investigation/claim: `semiclassical-photon-counting-2026-10-17`.
- Identity: Codex worker; session unassigned; builds use `LAKE_NO_EMIT=1`.
- Owned paths: new theory module, additive extension of
  `PhysProof/Validation/QuantumInfo/AntibunchingSourceTest.lean`, and this
  evidence directory.
- Cache: private reflink snapshot from the completed HOM classical worktree,
  taken under its shared build lock. `cache-snapshot.json` records the source
  commit and checks that no symlink points back into that writable cache.

Existing HBT results already derive the geometric, Poisson and Fock values
from the factorial-moment functional. Existing antibunching validation already
proves the weighted-intensity variance bound. Neither needs another literal
comparison. The selected gap was the explicit normalized count law joining
those two pieces. No matching photon-counting attempt rows were found in the
baseline attempt catalogue.

## Model and derived statements

For finite nonnegative weights `w_i` summing to one and rates `r_i ≥ 0`, define

`p(k) = Σ_i w_i exp(-r_i) r_i^k / k!`.

The conditional Poisson law is a model definition. Normalization, nonnegativity
and the following moments are proved by convergent series, including the
zero-rate components:

| Statement | Lean declaration | Interpretation |
| --- | --- | --- |
| `Σ_k p(k) = 1`, `p(k) ≥ 0` | `PoissonMixture.countWeight_hasSum`, `countWeight_nonneg` | A genuine probability distribution over every natural count, not a truncation or a supplied moment tuple. |
| `E[N] = Σ_i w_i r_i` | `PoissonMixture.first_hasSum` | Exact first moment. |
| `E[N(N-1)] = Σ_i w_i r_i²` | `PoissonMixture.second_hasSum` | Exact factorial second moment. |
| `E[N²] = E[N(N-1)] + E[N]` | `PoissonMixture.raw_second_hasSum` | The shot-noise term makes raw and factorial moments different observables. |
| `Var(N) = E[N] + Var(r)` | `PoissonMixture.count_variance_eq` | Derived finite-mixture decomposition. |
| `g²_counts = E[r²]/E[r]² ≥ 1` | `factorialG2_eq`, `one_le_factorialG2` | The floor requires strictly positive mean. The intensity-to-count equality comes from summation of the constructed law. |
| `g²_counts(g r) = g²_counts(r)` | `PoissonMixture.factorialG2_scale` | Common positive gain and positive mean, within the specified conditional Poisson family. It is not a general theorem about loss in arbitrary detectors. |

The theory imports Mathlib and the pure-kernel checker, never Validation.
The validation extension imports the theory and maps the existing
`FiniteIntensityModel` to a `PoissonMixture` with the same weights/intensities.
`g2ofDist_eq_factorialG2` verifies that the old and new observable expressions
are definitionally identical. `FiniteIntensityModel.poissonCounts_g2` and
`poissonCounts_gain_g2` prove the actual count-ratio connection.

`somaschi2016_excludes_conditional_poisson_counts` then excludes the constructed
count distributions from the unchanged recorded Somaschi interval, for every
positive common gain. This is an additive theorem; the original certificate
type, original proofs, measurement, uncertainty, interval and experiment
metadata remain byte-for-byte unchanged. `preservation.json` records the
check: deleting only the new import and marked bridge recovers the exact
original file. `HBTCoherenceTest.lean` is entirely unchanged.

## Inhabitation and falsifying controls

- A constant unit-rate source is normalized, has positive mean, and attains
  factorial correlation one. Its raw second-moment ratio is two, demonstrating
  that replacing the factorial numerator by a raw second moment changes the
  result on the same source.
- A half-weight mixture of rates zero and two has positive mean one and
  factorial correlation two. The floor is therefore not merely an equality
  calculation at a single source.
- Common gain one-half leaves the constant source's factorial correlation one;
  an inline validation example uses the existing `steadyIntensity` model.
- `thresholdWeight` groups zero Poisson counts into no click and all positive
  counts into one click. Nonnegativity, normalization, the positive-count tail
  identity and its mean are proved. For unit rate the original Poisson
  correlation is one, but the threshold output's factorial ratio is zero with
  a strictly positive click mean. This is a saturation counterexample to
  blindly applying a number-count witness to a binary observable. It is not
  a claim about a two-arm HBT coincidence estimator.

These controls use mathematical parameters, not new experimental numbers.
The positive-mean conditions avoid interpreting Lean's totalized division at
zero as a physical correlation measurement.

## Primary-source review and remaining assumptions

[Mandel, Sudarshan and Wolf, *Theory of photoelectric detection of light
fluctuations* (1964)](https://web2.ph.utexas.edu/~gsudama/pub/1964_011.pdf),
equations (2.19)–(2.21) and (3.3)–(3.5), give conditional Poisson counting,
ensemble averaging and the moment decomposition. Our finite mixture is a
restricted mathematical instance. The microscopic photoelectric argument in
that paper is not formalized here. Crossref resolves the exact 1964 title to
DOI `10.1088/0370-1328/84/3/313`; the separate 1983 reprint returned by the
search was not substituted for the original.

[Sperling, Vogel and Agarwal, *True photo-counting statistics of multiple
on-off detectors* (2012)](https://arxiv.org/html/1202.5106v1), equations (2)–(3)
and section IV, distinguish the ideal counting law from detector response and
explain detector-induced apparent sub-Poisson statistics. The formal control
here is one ideal binary threshold counter, not the paper's full multiplexed
POVM model. The arXiv metadata resolves to DOI `10.1103/PhysRevA.85.023820`.

Both primary sources were opened and their relevant formulas inspected.
`primary-retrievals.json` records successful HTTP status, content type and
SHA256 of the fetched source bytes. Bibliographic lookup receipts are retained.
The failed arXiv v2 URL and inaccessible Optica alternative are recorded in
`source-review.json`, not treated as source evidence. No experimental-value
provenance audit or repair is claimed by this lane.

Applying the theorem to an experimental zero-delay `g²(0)` estimate still
requires a justified observable bridge. The formal object is a fixed-window
factorial count ratio. Pulse windows, temporal binning, coincidence estimation,
background correction, finite efficiency and saturation must correspond to
the selected response model. A finite conditional Poisson family does not
represent every possible classical process, nor derive the quantum-dot source
Hamiltonian or detector calibration. The theorem excludes this explicit model
class under those applicability assumptions.

## Validation, review and integration boundary

The final source-bound wrapper receipt is `validation.json`, with complete
attempt snapshots and logs. The retained second attempt failed on two local
threshold-proof tactics; later builds repaired them without weakening the
statements. All new proof guards pass, and the validation exclusion's explicit
axiom report contains only Lean's three standard axioms. Replayed warnings
from existing imported modules are preserved in the logs.

Independent mathematical review by the parent agent found the normalization,
moment identities, gain law and non-vacuous saturation control sound, including
the fixed-window versus zero-delay scope caveat. It requested the inspected
references in the module/evidence; those are included. The scientific helper's
self-tests pass (six suites), and reference-helper self-tests pass (20/20).
The offline title audit reports 56 pre-existing untitled references across the
repository; these are recorded, not repaired in this scope. The audit's generated
store was copied into this evidence directory and restored to its baseline
bytes in the worker checkout.

System Python 3.14 exposed a `%PDF` argparse help-string defect in the scholarly
helper. Its CLI lookup succeeded under the installed Python 3.11; no helper
source was edited. This tooling failure is retained in the source-review record.

The work is submitted as a signed worker branch. Its targeted local build is
not a whole-project build, fresh whole-environment kernel replay, hosted CI,
integration or publication. The named integrator owns final aggregation,
canonical generated reports and full integration checks. Empirical calibration
and source-value decisions remain open, separate owner work.
