# Gate dry-run: m3_bayes_mixture

Target path: `PhysProof/Foundations/InformationTheory/BayesMixture.lean` (2026-10-05).

No gate in INTEGRITY_CHECKS changes exit status because of this module. One report-only finding names it, and it needs no change.

## T1. tautologies (`tautology-audit.py`, run under `|| true`, report-only)

    MEDIUM  PhysProof/Foundations/InformationTheory/BayesMixture.lean:293  fst_mixJoint_prob
            (definitional_rfl: proved by rfl (unfolds definition to itself))

Summary: `431 tautological proofs` becomes `432`. All of them are `definitional_rfl` at medium; this lint has no severity above medium for this pattern.
Fix: none needed. The docstring's first sentence already says so: "Definitional (`rfl`): the outcome marginal of the channel joint is the evidence."
That is what the project's honesty rule asks for. `detect-construction-tautology.py` independently classifies the same lemma as an `interface_lemma` and excludes it.
The lint has no suppression marker. The only way to clear it would be to change the proof term just to dodge the lint, so leave it.

## Informational (no action)

- noncomputable-audit: seven `info` entries. They are `mixJoint` (236), `evidence` (249), `bayesUpdate` (254), `infoGain` (268), `condSnd` (390), `bayesSurprise` (401) and `reveal` (792).
  Each is real-valued (`analysis`) or transitive from `FinDist`. The audit files this module under Layer 3, "expected noncomputable".
- kernel-trust-gate: module tier `kernel-pure`.
- PLG / narrative: the PLAIN block parses (confidence 78, svg, breaks). `narrative-audit --gate` finds no overclaim.
- module-header: CONFORMING.
- dashboard-yaml-lint: valid. `blockedBy: shannon_entropy, cross_entropy_kl, info_joint_distribution` all resolve. The id `bayes_mixture` is unique.
- name-claim-lint, degenerate-witness, construction-tautology (undisclosed), conditional-form, conclusion-defeq, allsets, phantom-params: no findings.
- Per-module `#lint in PhysProof.InformationTheory.Bayes` with `PhysProof.Linter` imported: "Found 0 errors in 49 declarations ... with 19 linters".
- Standalone compile: exit 0, zero errors, zero warnings. The file has 42 theorems and 49 `assert_pure_kernel` lines; the extra 7 cover definitions.
