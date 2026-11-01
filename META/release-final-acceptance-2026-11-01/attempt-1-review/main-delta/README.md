# Exact main delta while acceptance attempt 1 remains pinned

The new commit `022dc74eaf0f4d0a2f78606fe618ca364761ddd4` does not invalidate
the running attempt as evidence for its actual source,
`a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`. It does prevent treating that
attempt as exact-commit acceptance of the newer release tree. Finish and retain
the original attempt under its original identity; a later release requires
its own source binding and validation of the changed surfaces. This review
does not authorize rewriting receipts or bypassing existing admission gates.

## Verified fixed-object observations

- `022dc74e` is an octopus merge with `a45df3cc` as first parent and the four
  submitted Codex branch tips as additional parents. Its tree is
  `eadcf7c5d675da8b6095e196a3959ce8c75f749a`.
- `git verify-commit --raw` exits 0 for the new merge, the old source and all
  four worker tips. The merge signature validates with signing fingerprint
  `BF1D15B97643FB92777EABF40603BC876BB7E4B0` and primary fingerprint
  `8D357AFBEA94CD48BC1982CCBDDE13F749C6CF8A`. This establishes signature
  verification under the local keyring, not an independent attribution of
  which software agent controlled the shared signing key.
- All **1,117 production Lean files**, and all **1,177 Lean files outside
  META**, retain their exact Git blob and mode. The three present Lean/Lake
  pins are unchanged. Both verification files, including the 18 selected
  theorem roots and their contracts, are byte-identical.
- Makefile, CI configuration and the four dashboard/test package manifests
  and lockfiles are unchanged. Of 395 files under `scripts/`, only
  `scripts/build-decl-index.py` changes. Thus the checkout producer, proof
  declaration exporter, census, kernel checker, release consumer and heavy
  guard script bytes are unchanged; this does not establish any new execution.
- The full tree changes at **161 paths**: 109 META artifacts, 31 hidden-root
  generated records, 11 dashboard files, five tests, one script, two data
  files, ROADMAP and the generated glossary document.

The declaration-index change is substantive tooling: it expands Unicode and
escaped-name support, masks comments and literals while preserving offsets,
and changes lexical namespace/section/mutual handling. It remains a lexical
dashboard index, distinct from the unchanged compiled declaration exporter.
The dashboard/Atlas and graph changes likewise require their own runtime
validation; the old attempt cannot execute these newer bytes.

## Registry and retained integration evidence

The five worker tasks (Atlas frontier and glossary share a tip) are
`released`, disposition `integrated`, with terminal `origin_main` exactly
`022dc74e`. Every recorded fixed head is an ancestor of that commit. Our final
acceptance task remains active on `a45df3cc`. The integration receipt's task
label `gemini-source-dashboard-integration-2026-11-01` is not a registry entry
in the observed status; no unsupported ownership conclusion is drawn from
that label.

The new integration artifact reports dashboard/scanner tests and a prior
20,519-job full wrapper build. Its `validation-build.json` explicitly binds
the build to **a45df3cc**, not the new merge. The retained build-tail bytes
match its `log_sha256`; the separate full-log hash is recorded, but the full
log is not present at that object path and was not independently verified
here. This receipt is not a new exact-commit release or six-kernel receipt.

The integration artifact also explicitly preserves the incomplete full
public-payload Atlas render (Puppeteer Promise-collected error) and inherited
glossary findings. It reports other bounded browser/render checks passing.
Those distinctions should remain visible in any new release summary.

## Evidence boundary

`review.json`, the per-group blob inventories, retained signature outputs,
`registry-observation.json`, integration artifacts and `commands.json` contain
the underlying observations. No fetch was needed because the fixed objects
already existed locally. No build, test suite, registry mutation, mailbox
operation, public-ref query or deployment readback was performed. The claim
that the remote currently points to this commit came from the parent; this
review assesses the exact provided object, not ongoing remote freshness.
