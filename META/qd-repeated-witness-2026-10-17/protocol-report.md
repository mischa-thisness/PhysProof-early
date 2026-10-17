# Read-only QD repeated-witness protocol audit

The proposed repeated-test theorem is sound as a new conditional protocol. It must not be presented as an analysis of the published tomography outcomes. Audited predecessor: `69cb9b0055949cbc57e5e49e806dafa6996071e1`; all code hashes and cached primary bytes are bound by `receipt.json`.

## Primary correspondence

[Chen et al., primary v2](https://arxiv.org/html/1808.07388v2), Eq. (1) and Section III, specify balanced branching with B angles (180,180,180,72,100) degrees. Photon 1 is the system and photons 2–6 the environment. The source's half-angle convention is implemented by 36 and 50 degrees for photons 5 and 6. Section III reports 729 tomography settings, about 700 counts per setting, and B fidelity 0.703 ± 0.004. It labels the uncertainty a Monte Carlo standard deviation from 100 trials. The cached TeX supplement, lines 184–187, specifies local Pauli settings, eigenvalue renormalization after reconstruction, and 100 resampled density matrices used for all error bars. These are six-photon coincidences after conditional preparation, not trials of a single global projector. The [primary source archive](https://arxiv.org/src/1808.07388v2) is the source locator for this supplement.

[Bourennane et al.](https://arxiv.org/html/quant-ph/0309043), Eqs. (1)–(2), constructs the target witness from the maximal biseparable squared overlap. Appendix Eq. (13) derives that value from the largest Schmidt coefficient, maximizing across cuts; footnote 6 allows different cuts in mixture components. Eqs. (3)–(4) separately describe local-measurement implementation. A witness expectation estimated through that decomposition is not automatically one Bernoulli target-projector outcome.

## Exact existing mathematical foundation

- `FiniteEnsembleWitness.lean:75–92`: `targetPOVM` has true effect |v><v| and false effect I−|v><v|; `acceptance` is its actual Born probability, with proved bounds [0,1].
- `QDBiseparableBridge.lean:92–127`: exact 64-amplitude target identification, all nonempty proper physical cuts, finite convex mixtures with component-dependent cuts, and a product attaining the sharp ceiling c=(5+sqrt(5))/8≈0.9045084972. This is a proved B-model ceiling, not the balanced-GHZ one-half value. Attainment uses photon 5 versus the remainder.
- `QDDensityWitnessBridge.lean:46–66`: actual acceptance of any `RepresentedBiseparable` density is at most c. The predicate denotes an explicit finite mixture of normalized cut products; no density-classification completeness theorem is silently supplied.
- `QDDensityWitnessBridge.lean:96–106,182–216`: every stored B-interval value has a represented biseparable realization; another nonrepresented state has zero acceptance. Fidelity alone neither identifies the measured density nor gives a converse separability criterion.

## Required protocol and useful controls

Let p be ideal target acceptance, q the actual fixed binary test acceptance, and δ≥0 an independently established one-sided discrepancy q≤p+δ. Construct the normalized iid law on Fin n→Bool from the actual binary POVM outcome law. For a fixed n, fresh identical independent copies and a decision to reject the represented-biseparable null only when every outcome is true, the false-positive probability equals q^n and is bounded by (c+δ)^n. At δ=0 this is p^n≤c^n. A discrepancy premise must not be mistaken for its own experimental calibration; the paper's 0.004 does not establish it.

A useful exponential bound requires c+δ<1; otherwise the probability cap 1 is stronger. The n=0 control gives probability 1. A boundary product gives equality c^n in the ideal model; the ideal target gives power 1. The phase-flipped nonrepresented target gives power 0 for every n>0, demonstrating one-sidedness.

Independence is essential: identically distributed but perfectly correlated Bernoulli outcomes have all-success probability p, not p^n. Repeated projective measurements on the same copy furnish the physical version: after the first acceptance, later identical projections accept certainly. An implementation must therefore model fresh copies or establish the relevant conditional-probability bound; a marginal bound alone is insufficient. Also specify the trial unit, predetermined sample size, and treatment of discarded or undetected events. None follows merely from the pulse rate or coincidence counts.

The all-success rule has limited power: for an alternative with actual acceptance f<1 its power is f^n. Diagnostic arithmetic gives c^29≈0.0544461 and c^30≈0.0492470. A hypothetical acceptance f=0.703 would have power about 0.0000256248 at n=30. This conditional illustration is not a p-value for the paper, a posterior null probability, or a claim that its reconstructed fidelity equals the acceptance of a calibrated implemented binary test.

No source worktree files were edited and no Lean/compiler, registry, lifecycle or publication action ran. Only this private report and receipt were written. Cached primary full text was rehashed and read in place; it was not redistributed or modified. Existing identifier receipts were reused rather than rerunning the already-known CLI parser failure.
