# Finite canonical feedback-work derivation

Author: Codex canonical feedback worker, investigation
`canonical-feedback-2026-10-17`; no assigned session. Base:
`5dd1fec875bca46e4a78c1936f4999d69168072e`. Branch:
`codex/canonical-feedback`. The three claimed scopes are the new
`PhysProof/Foundations/InformationThermodynamics/CanonicalFeedback.lean`,
`PhysProof/Validation/InformationEngineTest.lean`, and this evidence directory.

The new model constructs a canonical initial distribution, a normalized
measurement channel, and an outcome-dependent permutation with a terminal
Hamiltonian. Its reference joint uses the actual outcome marginal and a
pulled-back terminal Gibbs law. Permutation invariance proves normalization;
absolute continuity handles zero-probability measurement outcomes. The exact
identity is

    KL(forward || reference) = I + beta (mean work - mean free-energy change).

Existing KL nonnegativity then derives the feedback-work inequality and the
cyclic binary upper bound `W_extracted <= log(2)/beta`. The desired inequality
and a fluctuation equality are not hypotheses. Outcome-dependent free-energy
changes remain averaged. This does not assert sharp saturation of the cyclic
binary bound.

The concrete two-level engine at beta=1 has energies `(0, log 3)` and canonical
probabilities `(3/4, 1/4)`. Perfect measurement followed by an outcome-dependent
swap extracts `log(3)/4 > 0` and has positive mutual information. Identity
feedback with a constant measurement produces zero work and zero information.
An illegal constant reset would claim positive extraction at zero information;
its non-bijectivity is proved. The legal perfect-measurement engine has
information-corrected exponential average `3/4`, disproving the stronger
equality without a support condition. All principal declarations and both
validation bridges have strict `assert_pure_kernel` guards.

## Source and physical limits

Primary full text: [Sagawa 2011](https://arxiv.org/html/1105.5888), sections II–III,
equations 3–20, DOI `10.1088/1742-6596/297/1/012015`. The reviewed setup supplies
canonical preparation, outcome-conditioned volume-preserving dynamics, final
energy minus initial energy as work on the system, and outcome-dependent free
energy. The source's equation-18 proof explicitly assumes nonzero measurement
likelihoods. This implementation instead derives its mean inequality by KL and
permits zero likelihoods. `source-lookup.json` records the arXiv/OpenAlex
identifier resolution; Semantic Scholar returned HTTP 429 during lookup.

The finite permutation is a discrete model of volume preservation on equally
weighted microscopic states. Continuum Hamiltonian realization, bath dynamics,
controller/memory costs, nondisturbing measurement realization, finite-time
apparatus calibration and correspondence with an actual experiment are not
derived. Terminal canonical laws are references, not actual-equilibrium
assumptions. This is not a proof of all quantum/stochastic feedback protocols.

The additive validation bridges bound the model's thermal-unit extraction by
the recorded Szilard upper endpoint and, for nonnegative extraction, place it
inside the broad existing engine band. They do not identify Toyabe's recorded
efficiency with work or resolve the Koski source defect. All 31,795 original
validation bytes, including every type, proof, measurement and admission, are
unchanged after removing the new import and appended bridge. Run
`python3 META/canonical-feedback-2026-10-17/check-preservation.py` to verify.

## Verification and review

- Targeted wrapper build `build-05`: PASS, 8,275 jobs, both source modules.
- Full wrapper build `build-full-01`: PASS, 9,080 jobs; root lint found zero
  errors in 21,873 declarations plus 22,260 generated declarations.
- Source hashes were frozen before the full build and checked unchanged
  afterward; `validation.json` and `preservation.json` bind the exact bytes.
- Root agent independently reviewed those same hashes and reported PASS:
  exact KL identity, marginal absolute continuity, positive-beta inequality,
  finite-permutation work convention, positive engine, reset and support
  counterexamples, and calibration caveats. No substantive issue was found.
- Scholarly deterministic self-test: all 6 suites passed. Enrichment self-test:
  20/20 passed. Offline untitled audit: 56 pre-existing suspects, zero in owned
  sources. Its output path was redirected in memory to this directory; no
  canonical audit store was modified and no reference was automatically edited.
- `build-01` preserves an import-placement failure; `build-03`/`build-04`
  preserve intermediate control-proof failures. `build-02` was the successful
  core-only build. Raw logs and wrapper sidecars are retained in
  `logs.tar.gz`, with original member hashes in `logs-manifest.json`.

Every build used `bash scripts/lake-build.sh`, `LAKE_NO_EMIT=1`, explicit worker
identity and no session ID. The private `.lake` was reflinked from the completed
FQHE worktree while holding its build lock. These are local incremental
elaboration and kernel-axiom-closure checks, not independent clean replay,
hosted CI, integration or publication. Canonical lifecycle, generated reports,
root imports, main and deployed data were not changed.

## Reflection and handoff

The productive step was constructing the reference distribution rather than
postulating the desired thermodynamic inequality. Its normalization exposes
exactly where reversibility enters. The reset counterfeit and support failure
then distinguish assumptions that the polished inequality alone would hide.

The integrator should review this exact submitted branch and its source hashes,
merge without changing old validation data, and run the combined build and
publication gates. The existing validation import reaches the new theory;
workers made no root import edit. Experimental source corrections remain a
separate decision. Submission, integration and public readback are distinct.
