# Atlas binary encoding and compression

The PATL v2 writer groups the bytes of the multi-byte numeric sections listed
in `ROW_BYTE_PLANE_SECTIONS` into byte planes before gzip compression; the
other sections stay raw. The list lives in
`dashboard/src/atlas/data/format.js` and, identically, in
`scripts/atlas_format.py`; `node tests/atlas-format-roundtrip.mjs` checks that
the two agree. A row has `dtype size × columns` bytes. For `n` rows of width
`w`, encoded byte `j*n+i` is the original byte `i*w+j`. Thus `POLR` has four
planes: radius low/high, then angle low/high. This permutation preserves every
section byte; it adds no quantization and removes no nodes, edges, strings or
coordinates.

V2 uses the directory row's formerly reserved u16 as an encoding code: `0`
means raw and `1` means row byte planes. Counts, offsets and lengths retain
their existing meanings, and the CRC covers the decoded logical bytes. Both
Python and browser readers accept v1 (which requires encoding zero) and v2,
validate the full directory before allocating decoded arrays, and reject
unknown versions/encodings, inconsistent lengths, overlaps and bad CRCs.
The manifest JSON schema remains `proof-atlas-v1`; its numeric `version`
identifies the binary encoding. The committed v1 fixture is byte-identical.

## Client compatibility and publication

The v2 client requests `/api/atlas/manifest/v2`, backed by
`atlas:manifest:v2`. The unversioned `/api/atlas/manifest` and
`atlas:manifest` key remain v1: they retain the last published v1 snapshot,
not the latest source graph. Both versions use the same content-addressed
binary/detail routes. Each manifest endpoint refuses a payload with the wrong
version. A new client can decode old v1 data, but an old v1-only client cannot
decode v2; keeping the endpoints separate avoids relying on a cache timeout.

Before uploading a Worker or publishing the v2 manifest, the integrator's
deploy script runs `scripts/atlas_legacy_retention.py`. It reads the currently
referenced v1 manifest, compressed binary and every shard, checks lengths,
gzip completeness, decoded PATL CRCs and the full bundle hash, then re-puts
the exact binary/shard bytes with no expiration and reads them back. After
each PUT it also queries a bounded KV key-list page using the exact key as
prefix, requires one matching name, and verifies that the expiration field
is absent. A request to remove TTL is not itself the retention receipt. The
manifest itself is never rewritten. Missing/corrupt assets, failed writes,
readback mismatches or a changed v1 manifest block deployment. A missing v1
manifest needs no preservation. Only that manifest's current bundle is pinned;
older superseded hashes keep their existing retention policy.

The helper uses the existing private credential-header file, with bounded
requests and no credential values on the command line. Cloudflare's PUT API
replaces the previous expiration; omitting expiration parameters creates a
non-expiring replacement. The [Cloudflare KV write API](https://developers.cloudflare.com/api/resources/kv/subresources/namespaces/subresources/values/methods/update/)
defines replacement semantics; the [key-list API](https://developers.cloudflare.com/api/resources/kv/subresources/namespaces/subresources/keys/methods/list/)
defines absent expiration as non-expiring. An unavailable or stale list response
fails closed and can be retried by the integrator.

The v2 blobs are uploaded first, and the v2 manifest is published only after
all blob uploads succeed. The Worker switch is blocked until that manifest PUT
succeeds, so the new client is not intentionally exposed before its first v2
manifest exists. The deploy's second live-revision ordering check runs only
after the manifest PUT, just before the Worker upload, so a refusal there
leaves the new v2 manifest published under the older live Worker. The existing
v1 Worker continues to use its retained v1 data during this preparation. A
failed Worker upload leaves the complete v2 data ready for a retry. Deployment
probes and `check-atlas-publication.py` use the explicit reference manifest's
version.
Worker propagation, live source freshness, and public readback remain separate
checks. An old cached HTML page requesting a superseded client script can
still require a reload under the existing script-serving policy; this change
does not promise availability of every historical JavaScript bundle.

## Gzip transport

The complete Proof Atlas must fit the 1 MiB (1,048,576 B) gzip transport budget.
The budget is enforced in three places (`GZ_BUDGET` in
`scripts/build-proof-atlas.py`, `scripts/graph-audit.py` and the deploy's
Layer 4 probe); `node tests/atlas-budget-agreement.mjs` fails when they
disagree, and `scripts/tests/test_atlas_compression.py` pins the value. The
builder first tries its existing zlib and 7-Zip candidates. If those exceed
768 KiB (`ZOPFLI_ABOVE`), an optional isolated Zopfli installation can try a
more expensive lossless encoding. No graph nodes, edges, or metadata are
removed.

**Budget history.** The budget was 600 KiB until the session-967 close-out
(d40ed2f99), then 768 KiB. On 2026-10-23 a deploy stopped in preflight at
789,960 B, 3,528 B over 768 KiB; the optional Zopfli pass (9e9ad872b) and
lossless byte planes (c7120abe8) brought it back under the same evening. On
2026-10-31 the dashboard audit measured the live bin at 783,598 B, 2,834 B
under the limit, and the RC2 deploy later that day served 770,304 B.
Mischa approved raising the budget to 1 MiB on 2026-10-31 ("do what is best
for all threads waiting on me", on the dashboard audit's recommendation), and
the 2026-10-31 integration round applied it to all three copies. The raise
buys growth room only: Zopfli keeps its 768 KiB trigger, so the atlas packs
as before, and the Worker's per-value KV limit (25 MiB) is far above it. A
further raise is again Mischa's decision.

Install it explicitly from the repository root:

```sh
python3 -m venv .venv/atlas-compression
.venv/atlas-compression/bin/python -m pip install -r scripts/requirements-atlas-compression.txt
```

The `.venv/` directory is already ignored. Any supported Python interpreter
can create this environment. The builder discovers its `bin/python` without
changing the interpreter used by the rest of the pipeline. To use an existing
isolated installation elsewhere, set `PHYSPROOF_ATLAS_ZOPFLI_PYTHON` to the
absolute path of its Python executable.

Builds never install packages. The optional subprocess has a 120-second timeout
and uses 50 optimization iterations with unrestricted block splitting. Its
output is accepted only if a single complete gzip member decodes to every
original byte and is smaller than the existing best candidate. Missing tools,
timeouts, failures, corruption, and trailing or concatenated streams retain
the existing candidate. The final size gate still fails if no candidate fits.
Gzip timestamps and the OS marker are normalized; output is deterministic for
fixed input and the same installed compressor versions.

Run `python3 scripts/tests/test_atlas_compression.py` for transport regressions.
Set `PHYSPROOF_ATLAS_COMPRESSION_BLOB` to a complete release binary to include
the full-payload roundtrip, repeatability, and unchanged-budget check. Such a
test establishes encoding fidelity; source freshness and live publication
remain separate gates.

Run `node tests/atlas-format-roundtrip.mjs` for cross-language v1/v2 fixtures,
every decoded byte/value/string, CRC failures and malformed-directory checks.
With both `PHYSPROOF_ATLAS_REFERENCE_BLOB` (v1) and
`PHYSPROOF_ATLAS_COMPRESSION_BLOB` (v2) set, it also compares the entire frozen
graph and reconstructs the original v1 container byte-for-byte. Compatibility
and deployment failure tests are offline:

```sh
python3 scripts/tests/test_atlas_legacy_retention.py
node tests/atlas-api-compat.mjs
bash tests/deploy-atlas-freshness.sh
python3 tests/test-atlas-publication.py
```
