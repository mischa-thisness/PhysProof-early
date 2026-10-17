# Event statistics to metrology sensitivity

Author: Codex metrology sensitivity worker, investigation `metrology-sensitivity-2026-10-17`; no assigned session. Branch `codex/metrology-sensitivity`, base `5dd1fec875bca46e4a78c1936f4999d69168072e` from fetched main. Owned paths are the new MetrologySensitivity theory, new MetrologySensitivityBridge and this evidence directory.

The model constructs independent binary trials and derives normalization, count mean and central variance. It differentiates the declared interference fringe and the log probability of both successful and unsuccessful outcomes. Dividing Fisher information by every photon spent yields the same squared gain as local count error propagation at regular probabilities and nonzero slope. The efficiency ceiling is `information/photon <= N eta`; at quadrature the exact result is `N eta V²/(2-eta)`. The photon-normalized SQL comparison is a declared benchmark; its universal quantum/classical optimality is not derived here.

Controls include a fair two-trial distribution, ideal four-photon quadrature, high visibility with inadequate efficiency at every phase, lost sensitivity hidden by pretending every trial succeeds, a regular zero-slope extremum and an excluded dark boundary. The new bridge uses the unchanged central visibility with eta=3/4 to derive squared quadrature gain 5043/3125. Its square root lies in the old stored sensitivity interval, but the same visibility with eta=1/4 never beats SQL.

This is a model-to-observable derivation, not an empirical certification. Source review finds the stored values belong to the 2008 follow-up rather than the cited 2007 experiment, and no support for the stored ±0.1 sensitivity uncertainty. The 2008 optimized 1.30 also assumes ideal final detection. The new quadrature prediction differs from that optimized quantity. See [source-audit.md](source-audit.md). All old 46,893 validation bytes, values, uncertainties, statements and admissions are unchanged; see preservation.json.

## Verification

Targeted wrapper build 05 passed 8,274 jobs. Full wrapper with PhysProof and both explicit new modules passed 9,081 jobs; the root's six linters found zero errors. Source hashes stayed fixed. Twenty-two `assert_pure_kernel` commands pass; this checks axiom closure, not a new whole-environment clean kernel replay. Independent source review by the GHZ worker found no actionable issue. Relevant style warnings remain nonblocking. Both PLAIN blocks validate, no new sorry token is present, and scoped conditional-form audit has zero findings.

Scholarly self-tests passed 6 suites, enrichment 20/20. The offline untitled audit retains 56 existing suspects with zero in owned sources. An initial audit formatting pass included null classifier tuples as findings; its original receipt is retained, and scoped-audits.json correctly filters them. Resolver Semantic Scholar rate limiting is recorded, with arXiv/OpenAlex metadata and primary full text checked.

The first Lean attempt failed on missing imports and finite-product elaboration; bridge attempts 03/04 failed on comment/coercion normalization. Frozen attempts and exact logs are retained in logs.tar.gz and snapshots, with verified hashes. Every build used the wrapper, private reflinked caches, explicit worker identity, LAKE_NO_EMIT=1 and no session ID. No shared generated reports or canonical lifecycle were invoked.

## Handoff

Review and integrate the fixed submitted SHA through the shared registry. Add the standalone bridge to the canonical root only as integrator work, then perform combined build, canonical regeneration and publication gates. No merge, clean replay, hosted CI or public readback is claimed by this worker. The next derivation is the phase optimum and regular-to-boundary limits; detector-loss calibration and source repair remain distinct obligations.
