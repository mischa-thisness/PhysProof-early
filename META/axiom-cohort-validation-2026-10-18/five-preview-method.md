# Five-retirement preview method

This is a local validation snapshot of exact source commit
`6494125080b1363ca415ee6c3520a56b473b3825`. It does not integrate or publish
that commit. The authored evidence remains within the cohort worker's claimed
META directory; generated reports, compiled artifacts and server storage remain
inside its ignored disposable snapshot.

## Source and artifact binding

The snapshot was exported from the fixed Git tree with separate private Git
metadata/index and a read-only alternate object store. No credentials were
copied and no remote was configured. Pinned dashboard and test dependencies
were copied from the previous verified snapshot; their lockfiles match the
candidate. The parent's full build02 passed at the fixed source commit before
its private `.lake` was copied with `cp -a --reflink=auto`.

All 862 Lean/configuration inputs were compared byte-for-byte with that actual
build tree, and their source file metadata was copied from that same tree.
`five-source-build-copy.json` binds this initial copy. This preserved the
parent's source metadata; it did not make old compiler outputs artificially
newer.

## Failed strict freshness checks and genuine regeneration

The initial payload producer failed honestly: 791 source files were newer than
their copied `.ilean` files. The complete failed log and exit code are retained
as `five-payload01.*`. A wrapper build requesting the MatrixLieGroup `:ilean`
facet succeeded but did not regenerate its unchanged older artifact; that
probe and its outcome are retained as `five-ilean-facet-probe.*`.

Inspection of the installed Lake implementation showed that ordinary build
traces bind source and imported artifacts by hashes, while the dashboard's
strict freshness gates additionally compare `.ilean` and source timestamps.
A successful cached wrapper build therefore did not resolve this failure.
The worker did not use `touch`, manually normalize artifact timestamps, pass
`--allow-stale`, or weaken any freshness check.

Instead, the exact stale project artifacts and traces were moved into a
preserved backup inside the disposable snapshot's sibling scratch directory.
`five-fresh-rebuild-before.json` inventories all source and project artifact
hashes/metadata, the 791 stale modules, the 6,328 moved artifact/trace files,
and 8,306 dependency trace hashes. Mathlib/dependency artifacts were retained.
The full repository wrapper then runs with:

```text
LAKE_NO_EMIT=1
LAKE_ARTIFACT_CACHE=false
LAKE_NO_CACHE=true
LEAN_NUM_THREADS=4
taskset -c 0-7 nice -n10 bash scripts/lake-build.sh
```

The worker identity and investigation ID are explicit and the session ID is
unset. `five-fresh-full01.log` and its sidecars preserve the actual run.
`five-finish-rebuild.py` checks the build exit, unchanged source hashes and
metadata, unchanged dependency trace hashes, and absence of stale/missing
`.ilean` files. These conditions must all pass before strict producers run.

## Strict generated data and browser verification

After regeneration passes, `scripts/push-dashboard.sh` runs in its documented
`DASHBOARD_PAYLOAD_OUT` mode, with sync credentials absent. It regenerates the
normal report inputs and writes a local payload; it does not contact the
production sync endpoint. `scripts/build-proof-atlas.py --out .proof-atlas
--summary` runs without stale bypasses. The normal dashboard `npm run build`
and source/bundle JavaScript checks follow.

`five-preview-server.cjs` launches the real bundled Worker in local Miniflare
and seeds a private KV namespace from that generated payload, the actual Atlas
binary/detail/manifest files, the declaration index and exact Lean sources.
It does not call production KV or require a sync key.

`five-browser-check.cjs` makes real local HTTP requests and uses Puppeteer with
no API interception. It checks the 126-entry axiom ledger; absence of the five
retired names; exact candidate source bytes; the visible count and ledger;
actual Atlas theorem kinds and source lines; and the source viewer for every
retired declaration. It distinguishes the two ScalarField results' surviving
model assumptions from the three results whose closure is kernel-pure.
Screenshots and a structured result retain those observations.

The repository's ordinary dashboard smoke and Atlas binary round-trip tests
are separate checks. The ordinary smoke runner uses its own API/CDN fixtures;
its result does not establish the actual count or current-data provenance.
Only the additional real-data checks above are used for those claims.

A final result report will state which checks completed, preserve failures,
and bind generated artifacts to the fixed source. None of this establishes
remote deployment, hosted CI, independent clean kernel replay, or public
readback.
