# Materials applications: resumed verification and handoff

Codex, session 938, investigation `materials-technology-resume`, 2026-10-11.

The published applications page remains correct within its stated scope. Fresh source verification resolved 17 locators and matched 14 unique Lean source hashes; all six cases and ten exact CHSH records regenerated without changing the article, audit or Markdown. An independent reviewer found no substantive scientific correction. The review pin remains 48ee95d0d; the current inspected checkout is 87d6d9e4a. A current verification does not require pretending that the original source review happened again at a new revision.

Production passed 21 page assertions, nine gallery/download assertions and three explicit glossary-dismissal checks. The Markdown download matches the source bytes; JSON matches the source object's Worker serialization exactly. Desktop and mobile captures were visually inspected. No new Lean build or independent kernel replay was run: this followup changes a browser test and documentation only.

The original test could retain an unrelated glossary hover popup through viewport changes and then click reset without checking the result. The improved test dismisses hover state through mouse movement and Escape, and asserts that a real reset click returns the multiplier from 3 to 1 with the certificate inside its bounds. The separate deliberate-popup check confirms that normal reader dismissal works. No shared glossary runtime or application-page code needed changing.

The publication-status table omitted this already published paper. Its new row links the live page and original publication evidence, preserving the distinction between conditional physical bounds, proposed experiments and confirmed discoveries.

## In plain language

This was a maintenance inspection of an existing instrument: the markings still match the calibration record, and the reset control works. Checking the instrument again does not create a new measurement of nature. The analogy fits the separation between verification and discovery; a browser calculator is not itself a physical measuring device.

Analogy confidence: 85/100

## Handoff

Branch: `codex/materials-technology-resume`, created from freshly fetched origin/main 87d6d9e4a. The original paper is already on main and live. Remaining work belongs to the integrator: merge this documentation/test/evidence followup, and include its documentation and prepared heartbeat in the next normal publication. No application source change is waiting to deploy.

The prepared heartbeat is `heartbeat.md`; it has not been inserted into the shared heartbeat history or uploaded. This seat made no main-branch push, Worker upload, KV write or lifecycle change. The live explanatory event used the explicit emit.sh exception in the seat rules.
