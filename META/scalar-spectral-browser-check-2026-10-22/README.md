# Scalar spectral release browser evidence

This is a configurable read-only checker for the two Scalar spectral retirements
and the complete Scalar constructor. It adapts the previous release's
`META/axiom-main-release-2026-10-22/fifteen-browser-check.cjs`.

The worker has checked JavaScript syntax and structural assertion controls only.
**No browser or public verification has been run in this task.** The integrator
must run it after the full source build, report generation and actual Worker
startup/deployment. A later browser receipt is evidence for its recorded URL and
source revision; it is not an independent Lean replay.

Run from any directory with Node and the release checkout's installed Puppeteer:

```sh
node /PATH/TO/scalar-spectral-browser-check.cjs \
  --root /home/mischa/.codex/worktrees/scalar-spectral-main-release/PhysProof \
  --url http://127.0.0.1:8804 \
  --revision FULL_FROZEN_SOURCE_SHA \
  --receipt META/scalar-spectral-main-release-2026-10-22/full-build01-result.json \
  --publish-revision FULL_STATE_PUBLICATION_SHA \
  --out /PATH/TO/NEW_EMPTY_OUTPUT_DIRECTORY
```

For the public readback, change `--url` to `https://physproof.thisness.us` and use
a different empty output directory. `--revision` is the exact 40-character source
revision in the build receipt. `--publish-revision` defaults to that revision;
set it separately when a records-only descendant is the published state identity.
The selected public surface receipt must still identify the original checked
source revision, timestamp, scope and receipt URL exactly.

The required options also accept `PHYSPROOF_BROWSER_ROOT`,
`PHYSPROOF_BROWSER_URL`, `PHYSPROOF_EXPECTED_SOURCE_REVISION`,
`PHYSPROOF_BUILD_RECEIPT`, `PHYSPROOF_BROWSER_OUTPUT` and
`PHYSPROOF_EXPECTED_PUBLISH_REVISION`. The receipt is repository-relative.
`--receipt-url` can specify a different publication link; its default is the
project's SourceHut `main/item/` URL for the selected receipt path.

The expected count defaults to **107** (`--axioms` is explicit if the release
scope changes). The two required targets cannot be replaced by an optional
list. If the integrator includes a further mass-gap leaf, use `--extra-targets`
with a JSON array such as this, after confirming the actual declaration and its
measured closure:

```json
[
  {
    "name": "freeScalarField_massGap_unconditional",
    "kind": "theorem",
    "file": "PhysProof/Physics/QFT/FreeField/ScalarField.lean",
    "closure": ["freeScalarField_locality_axiom"]
  }
]
```

This example is configuration, **not a claim that the optional declaration is
present or has that closure**. An absent declaration, wrong kind, or wrong
closure fails the run. Set `closure` to the exact project-axiom closure found in
the checked final source census; it excludes the three logical axioms.

The checker requires:

- A successful full-build-scoped receipt accepted by the existing read-only
  `build-surface-receipt.mjs --check` verifier. Every receipt input must also
  match its Git blob at the explicit source revision.
- Actual served `/api/intelligence` ledgers with 107 axioms, both retired names
  absent, and Scalar's only surviving axiom equal to locality. If the separate
  stratification ledger is present, it must agree too.
- Actual served Scalar source bytes matching the receipt and source revision.
  The joint spectral measure must be a definition and the spectral condition a
  theorem; declaration locator checks are not a substitute for Lean checking.
- The full build log's actual `#print axioms freeScalarField` results containing
  exactly `propext`, `Classical.choice`, `Quot.sound`, and locality. The measured
  local census and served Atlas detail shards must agree on the project closure.
- The visible header, rendered axiom ledger, selected surface receipt and
  receipt dialog, with the precise checked scope retained.
- The actual Atlas manifest matching the release's strict local payload, working
  WebGL2, exact declaration kinds/source lines/trust/closures, and source viewers
  for both retirements and the full constructor (plus any explicit extra targets).

No requests are intercepted, answered from fixtures, or replaced. The checker
does not start a server, regenerate reports, mutate the release, publish, reserve
a session or execute Lean. It writes a JSON result and screenshots only to the
new output directory. Failed required data/UI assertions fail the run. Console,
HTTP resource and request failures are retained with URLs for triage; incidental
resource failures are not silently classified as harmless or treated as proof
that an unrelated feature works. Uncaught page exceptions are hard failures.

Local validation commands:

```sh
node --check META/scalar-spectral-browser-check-2026-10-22/scalar-spectral-browser-check.cjs
node META/scalar-spectral-browser-check-2026-10-22/scalar-spectral-browser-check.cjs --self-test
git diff --check
```

The structural self-test uses small synthetic strings only to exercise the
configuration/locator/closure assertions and their negative controls. It does
not invoke Puppeteer, make network requests, or report a browser pass. The first
failed structural test is retained in `structural-check01.log`.
