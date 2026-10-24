# Atlas lossless byte-plane transport and v1 compatibility

Worker: Codex Atlas byte-plane worker, assigned session 1014. Fresh managed
worktree based on fetched main `2e4545d27373fca8d018acd380424536c2c359f5`, branch
`codex/atlas-byte-plane-2026-10-23`. The three exact claims in `claims.json`
cover one cohesive submission: codec, compatibility/deployment, and readback.
The private ownership tokens remain outside the repository. The coordinator
owns integration, global lifecycle, canonical regeneration, and publication.

## Result and preserved content

PATL v2 transposes row bytes into planes for exactly EOFF, SOFF, STRO, NAME,
and POLR. All logical section bytes and numeric values remain unchanged.
Both Python and JavaScript read v1 and v2 and reject malformed directories,
unknown versions/encodings, invalid bounds and CRC failures before exposing
arrays. The committed v1 fixture remains byte-identical. No quantization,
node/edge/string omission, Lean statement change, or budget increase occurs.

The supplied complete frozen payload has 53 sections, 27,521 nodes, 110,669
edges, 157,725 star edges, 29,470 strings, and 977,416 numeric elements. Its
3,395,068 raw bytes encode into the same raw size, then gzip to **698,210
bytes**, leaving **88,222 bytes** below the unchanged **786,432-byte** gate.
The prior v1 production gzip was 789,245 bytes. Python and JavaScript compared
every logical section byte/value/string and reconstructed the entire original
v1 container byte-for-byte. Exact hashes are in `frozen-payload.json`; the
committed `validate-frozen.py` reproduces the conversion/compression using raw
section bytes, avoiding float re-serialization. This is frozen-graph fidelity,
not regeneration of the coordinator's later bc45795d8 source freeze.

## Compatibility and deployment contract

The old `/api/atlas/manifest` endpoint and `atlas:manifest` key remain v1,
retaining the last v1 graph. New clients explicitly request `/api/atlas/manifest/v2`
and its `atlas:manifest:v2` key. Each endpoint rejects a manifest of the wrong
version; both use the existing content-addressed binary/detail paths.

Before any v2 publication, the deployment helper reads the entire currently
referenced v1 bundle, validates all bytes/lengths/CRCs and complete bundle hash,
then re-puts identical asset bytes without expiry. It never changes the v1
manifest. Each PUT is followed by bounded exact-key listing metadata that must
show an absent expiration field, then exact byte readback. Missing, ambiguous,
still-expiring, corrupt or changed data fails closed. A key-list HTTP 404 yields
bounded failure JSON. No claim of observed live retention is made by these tests.

The existing single upload loop now prepares v2 blobs, commits the v2 manifest
only after all blobs succeed, then permits Worker upload only after a successful
v2 manifest PUT. This avoids deliberately exposing the first v2 client before
its manifest exists. Retention, blob and manifest failures block that switch;
an attempted overwrite of the v1 manifest is rejected. A failed Worker upload
leaves complete v2 data ready for retry. Cloudflare propagation and public full
readback remain integrator obligations. Only the current v1 bundle is pinned;
older superseded hashes and historic script caching retain their existing policy.

## Validation and limits

`validation.json` binds final source hashes to compact descriptions and hashes
of the private raw logs. Cross-language fixtures/full graph, 17 compression
tests, 12 retention tests, versioned API tests, deployment ordering/failure
regressions, 26 publication tests, four bundle-identity tests, syntax checks,
normal `npm run build`, and required dashboard smoke passed. Required smoke
reported one soft warning. Source-trust/build warnings remain in the raw logs;
this infrastructure worker ran no Lean build or independent kernel replay.

The optional full Atlas renderer was also exercised with v1 and v2 tiny empirical
fixtures. Both returned **72/85 passed, ten soft warnings, three identical hard
failures**: production-sized chapter counts, an empirical-ledger source field,
and an eight-stop empirical-anchor path absent from the toy data. Assertions
were not weakened. Both rendered graph points and passed codec interaction checks.
The coordinator can rerun that test against a freshly generated complete graph.
An initial baseline smoke without a built distribution failed startup; after
normal npm build, baseline and final required smoke both passed.

Normal Git hooks and signing are required for the fixed submitted SHA. No live
KV write, deployment, global emission, main merge, or lifecycle operation was
performed by this worker. The coordinator must regenerate the current complete
Atlas, validate its budget and source freshness, preserve actual v1 retention,
deploy, verify public bytes, and then close the three claims separately.
