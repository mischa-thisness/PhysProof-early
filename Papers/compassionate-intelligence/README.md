# Compassionate intelligence from physical memory

Research manuscript / preprint draft, 9 October 2026. The paper develops a conditional theory of memory-guided care using finite information and decision theory, explicit ethical premises, biological and electronic experiments, and a proposed human–machine assistance protocol. It reports no new experiment and does not establish artificial subjective experience, theological identities, or moral obligations from physics alone.

## Files

- `paper.md`: canonical manuscript with numbered mathematical results, complete conventional proofs, counterexamples, evidence maps, proposed protocol, and verification appendix.
- `refs.bib`: 27 cited bibliographic entries, with DOI or official URLs. Historical original texts not obtained are disclosed in the manuscript.
- `main.tex`, `main.pdf`, and `compassionate-intelligence.pdf`: generated standalone LaTeX and PDF reading artifacts produced by the build script.
- `build.py`, `typography.tex`, and `typeset.lua`: manuscript export tooling supplied with the bundle; see the script for exact generated-file names and metadata.
- `figures/`: original architecture and analytic binary-model figures in vector/raster forms, self-contained TikZ renditions, generation code, analytic CSV/JSON, evidence ledger, and full captions in `figures/figures.md`.
- `referee-math.md`, `referee-computation.md`, and `referee-biology.md`: internal agent review records, not external peer review. They preserve the findings and their resolutions.
- `review-closeout.md` and `document-qa.json`: final review disposition and PDF checks.
- `package.py` and `PACKAGE-README.md`: portable review-package creation and restoration instructions. The archive includes the proof sources, formal patch, source pins, and verification logs alongside the manuscript.

A byte-identical Markdown mirror is maintained at `/home/mischa/projects/PhysProof/reports/Compassionate intelligence formal foundations.md`. The bibliography and relative figure paths resolve from the canonical bundle; use the PDF or bundle Markdown for a self-contained reading experience.

## Proof and evidence status

`PhysProof/Foundations/InformationTheory/CompassionateDecision.lean` contains the new finite mathematical formalization; `CompassionateDecisionAudit.lean` contains the independent uncached dependency audit. Existing Bayesian results come from `BayesMixture.lean` and `CuriosityRewards.lean`. Appendix A maps each manuscript claim to its declaration and distinguishes the general conventional argument from the exact Lean scope.

The new module contains 26 named results, including helpers. The audit covers these and five reused roots. Final targeted/audit build: 2,188 jobs; full root integration: 8,990 jobs. All 31 audited roots use only a subset of `propext`, `Classical.choice`, and `Quot.sound`; the basic history-response result has no axiom dependencies. The global build still includes pre-existing admitted work elsewhere. This is local source/build/dependency evidence, not fresh `lean4checker` replay or clean-machine exact-commit verification.

The receipt and logs are at `../../META/compassionate-intelligence-paper/verification/` relative to this bundle. They identify base commit `d558cd5f94e2acbc56dc0f920175136fc1f3cda9` plus the additional worktree sources, Lean `v4.30.0-rc1`, package pins, source/artifact hashes, and checked logs. The new module SHA-256 is `c85665f7a4178fb187661062e8062dd19934989ccf82a11a1c3cde92afd4b08d`.

Pinsker is sourced rather than newly Lean-formalized. The full path-coupling theorem, numerical propagation, garbling argument, binary-policy optimality, and selected corollaries have complete handwritten proofs. Physical interpretations need their own conformance evidence; experiments are primary-source observations, not facts established by the Lean checker. The paper expressly excludes the known Toyabe repository measurement misencoding. The welfare direction is an explicit normative premise.

## Regenerating the manuscript

From this bundle, with Pandoc and Tectonic available:

```sh
python3 build.py
```

Optional `PAPER_PANDOC` and `PAPER_TECTONIC` environment variables select their executable paths. The export process resolves citations, embeds the supplied TikZ figures into standalone LaTeX, and compiles the PDF. Inspect generated diagnostics and rendering after any substantive change; successful conversion is not a proof audit.

Regenerate the mathematical figure data separately with the documented environment in `figures/figures.md`. The generator uses analytic formulas, not empirical simulation or participant data:

```sh
python3 figures/make_figures.py
```

Run this only in an environment satisfying `figures/requirements.txt`. The original architecture's hand-authored TikZ rendition is maintained separately; `figures/figures.md` explains each format's scope.

## Rechecking the Lean supplement

From the repository root, preserve all companion sources and the existing dependency pins, then use the repository build wrapper:

```sh
PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  bash scripts/lake-build.sh \
  PhysProof.Foundations.InformationTheory.CompassionateDecisionAudit

PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  bash scripts/lake-build.sh
```

These commands produce new local checks. They do not inherit the earlier receipt, constitute external verification, publish a paper, or imply that an experiment was independently replicated.

## Interpretation and publication status

The manuscript is prepared for review, with no invented authorship, affiliation, journal acceptance, or peer-review claim. The theological context is the official Leo XIV homily of 8 October 2026; its relation to the physical account is interpretive and explicitly bounded. Human–SI shared care is proposed as reciprocal, correctable, empirically effective assistance. Shared felt experience remains open. No external posting or submission is part of this bundle.
