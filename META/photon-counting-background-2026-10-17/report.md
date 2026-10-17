# Independent photon background dilution

This lane derives the background correction from a normalized joint count law.
It adds `Physics/Quantum/PhotonCountingBackground.lean` and the separate
`Validation/QuantumInfo/AntibunchingBackgroundBridge.lean`; no existing Lean
source or measurement is edited.

## Dependency and ownership

The branch `codex/photon-counting-background` begins at reviewed predecessor
`6fe3357cd14e9e33dbc41668ed5dd77afdf9c127`, submitted under
`semiclassical-photon-counting-2026-10-17`. That exact dependency supplies the
proved Poisson normalization and factorial moments. Fetched `origin/main`
`5dd1fec875bca46e4a78c1936f4999d69168072e` does not yet contain it. The shared
claim records the dependency and owns only the two new files and this evidence
directory. The predecessor's still-claimed paths are read-only.

The worktree is
`/home/mischa/.codex/worktrees/photon-counting-background/PhysProof`.
The worker has no assigned session. Builds set `LAKE_NO_EMIT=1`; no canonical
lifecycle, root import, generated store, main push or publication is performed.
Fresh seat and registry checks observed the Gemini session 967 integrator and
active Claude transfer/benchmark work. Their active and stale scopes remain
untouched. The private cache is a reflink snapshot under the predecessor's
build lock; `cache-snapshot.json` verifies no writable symlink back to it.

## Statement ledger

Let the signal count S have an arbitrary nonnegative normalized distribution
on the natural numbers, with summable first and factorial second moments.
`CountLaw` records those convergence conditions, not a supplied dilution formula.
Let B be a Poisson count of independently calibrated mean b ≥ 0.

The explicit joint weight is `p(s) q(b)`, on all pairs of natural counts.
The observed count is their sum. Its factorial correlation is computed by
infinite sums over this joint probability space.

| Declaration | Derived content | Domain and interpretation |
| --- | --- | --- |
| `jointWeight_hasSum`, `jointWeight_nonneg` | A nonnegative joint law of total mass one | Independence is encoded by the product construction. |
| `independent_first_hasSum` | E[S+B] = E[S] + E[B] | Actual sum of counts on that product law. |
| `independent_second_hasSum` | E[(S+B)(S+B−1)] = E[S(S−1)] + 2 E[S]E[B] + E[B(B−1)] | Cross term follows from product summation, not an assumed final identity. |
| `poisson_mean`, `poisson_second` | E[B] = b and E[B(B−1)] = b² | Uses the explicit Poisson series from the reviewed predecessor. |
| `observed_mean_pos`, `signalFraction_range` | Positive observed mean; 0 < ρ ≤ 1 for ρ = E[S]/(E[S]+b) | Requires E[S] > 0 and b ≥ 0. |
| `poisson_background_dilution` | g²_observed = 1 + ρ²(g²_signal−1) | Derived from the preceding probability and moment results. |
| `poisson_background_inversion` | g²_signal = 1 + (g²_observed−1)/ρ² | Requires a justified, strictly positive signal fraction. |
| `observed_lt_one_iff` | g²_observed < 1 iff g²_signal < 1 | Independent Poisson background cannot manufacture a subunit count correlation. |
| `subunit_dilution_range` | 1−ρ² ≤ g²_observed and g²_signal ≤ g²_observed ≤ 1 | Assumes a subunit signal; nonnegative signal g² is derived. |
| `classical_background_floor` | A classical Poisson-mixture signal plus independent Poisson background has g²_observed ≥ 1 | Genuine count-model extension of the predecessor's classical floor. |

The new validation file imports the unchanged original Antibunching file. It
proves that the stored Somaschi interval excludes the extended classical count
model for any nonnegative Poisson background mean, and that a value in that
interval forces a subunit signal within the declared model. These are numerical
model-class implications, not authentication of the measurement or a derivation
of the laboratory measurement-to-count correspondence.

## Controls and non-vacuity

- A deterministic one-photon signal has mean one and factorial correlation
  zero. Adding independent mean-one Poisson background gives a positive total
  mean, signal fraction one-half and observed correlation three-quarters.
- A zero signal with a mean-one background gives correlation one. The inverse
  correction theorem deliberately excludes this zero-signal case.
- With both signal and background dark, the mean denominator is zero. Lean's
  totalized quotient evaluates to zero, but the positive-domain theorems do
  not treat that value as a physical correlation.
- The correlated model uses one normalized mean-one Poisson random count N
  for both S and B. Both marginals are Poisson and have positive mean. The
  observed count 2N has factorial correlation three-halves, while independent
  copies with the same marginals give one. The mixed moment is two, versus
  the product of means one. This isolates why Poisson marginals alone do not
  justify independence or the dilution correction.

These are mathematical parameters and distributions, not new measured values.
The one-photon law is a count-level Fock example; no source Hamiltonian is
constructed by this lane.

## Primary-source correspondence and limits

[Beveratos et al., *Nonclassical radiation from diamond nanocrystals*
(2001)](https://arxiv.org/html/quant-ph/0104028v2), DOI
`10.1103/PhysRevA.64.061802`, describes the signal/background correction in the
paragraph preceding equation (1). It states that the signal/background ratio
is measured independently and that background Poisson statistics were checked.
Its observable is a time-dependent normalized two-detector coincidence rate.
The primary HTML and PDF were opened; `primary-source.json` records exact HTML
retrieval status, URL and byte hash. Crossref and OpenAlex identify the title,
authors and DOI; the Semantic Scholar route returned HTTP 429, retained as a
lookup limitation rather than treated as supporting evidence.

The formal observable is a fixed-gate factorial count ratio. Its identification
with a reported zero-delay HBT estimator still requires timing, pulse/gate,
coincidence and detector-response calibration. Counts must add without detector
saturation or dead time; coherent field addition is not count addition. The
product-law independence and Poisson background model are physical assumptions,
not conclusions obtained from observing a dip. The source fraction must be
calibrated independently rather than fitted to the desired correction.

No source's experimental numbers were added or altered. The existing experiment
record and its provenance status remain unchanged. `preservation.json` checks
the full original Antibunching and HBT files, predecessor theory, root imports
and pinned dependencies byte-for-byte against the dependency commit.

## Validation and handoff

`validation.json` binds the final source hashes, wrapper commands, build outcomes,
guards and evidence hashes. The first attempted build failed on a successor-cast
positivity tactic; its transitive guard failures correctly rejected the admitted
intermediate proof. The successor arithmetic was repaired without weakening the
statement. Attempt two passed the theory; attempt three passed the bridge. Two
header-only style warnings were shortened before the final full check.

The complete logs and attempted sources are retained. The final check explicitly
builds both the new bridge and the whole `PhysProof` root, since adding a root
import is integrator work. This is a private incremental build, not a cold
independent replay, hosted CI, integration or publication. The original review
and signed dependency history are retained unchanged.

The final wrapper check passed **9082 jobs**, with unchanged source hashes and
no warnings in either new Lean file. All **17 new pure-kernel guards** passed.
The explicit new validation axiom report contains only `propext`,
`Classical.choice` and `Quot.sound`. The root's six linters reported zero errors
in 21891 declarations and 22276 automatically generated declarations. Inherited
warnings and admissions remain in the complete compressed build log.

Independent read-only mathematical review by the parent agent rechecked the
exact source hashes and passed without a substantive revision request. It
examined product normalization, actual infinite moment sums and cross term,
the strict signal-mean domain, inversion and range, both zero controls, the
correlated same-N control, and the measurement caveats. `review.json` records
the reviewed hashes. No code changed after that review or the final build.

Scholarly helper self-tests pass all six suites; reference helper self-tests pass
20/20. The untitled audit records existing title candidates without repairing
them. Its generated audit store was copied into this directory and restored to
the original bytes in the worker checkout. No helper code was changed.

The integrator must land the predecessor before this branch, review the exact
submitted tip, decide root/aggregate imports, and run combined integration gates.
Experimental correspondence and calibration remain separate owner obligations.
