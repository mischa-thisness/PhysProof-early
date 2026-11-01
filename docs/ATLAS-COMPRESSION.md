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

The client requests `/api/atlas/manifest/v2`, backed by `atlas:manifest:v2`,
and the content-addressed binary and detail routes it names. The endpoint
refuses (503) a stored manifest whose version is not 2.

The unversioned v1 endpoint `/api/atlas/manifest` was retired on 2026-10-31,
on the dashboard audit's recommendation (Mischa approved it: "Do what is
needed and proceed"). It answers 404 without reading KV, and the deploy no
longer re-uploads and pins the 16.3 MB v1 bundle on every run. The frozen v1
keys stay in KV, unread and without expiration: `atlas:manifest`,
`atlas:bin:2485de23e5ab` and `atlas:detail:2485de23e5ab:d0` to `d12`. Deleting
them is Mischa's decision. The deploy refuses a `kv-manifest.txt` that names
`atlas:manifest`. A page still running a v1-only client gets the 404 until it
reloads into the current client (`/atlas` HTML carries `max-age=60`).

The deploy asks its live-revision ordering check three times: before any work,
again just before the first KV write (the Atlas blobs), and once more before
the Worker upload. The v2 blobs are uploaded first, and the v2 manifest only
after all blob uploads succeed; the Worker switch is blocked until that
manifest PUT succeeds, so the new client is not exposed before its manifest
exists. A refusal at the third check comes after the manifest PUT, so the new
v2 manifest is live under the older Worker; its message names the Atlas hash
and asks for a redeploy of the live revision. A failed Worker upload leaves the
complete v2 data ready for a retry.

Layer 4 then runs `scripts/check-atlas-publication.py` against the live site:
it compares the live manifest, binary and every detail shard with the
`.proof-atlas` files the deploy uploaded and recomputes the bundle hash. It
takes its manifest route from `scripts/atlas_format.py` and rejects a version-1
reference before any request. Exit 1 (missing or different content) and 2 (an
invalid reference) fail Layer 4 at once; exit 3 (the site could not be read)
gets one more attempt after 3 seconds, with its own receipt file. Worker
propagation and live source freshness remain separate checks. An old cached
HTML page requesting a superseded client script can still require a reload
under the existing script-serving policy; this does not promise availability
of every historical JavaScript bundle.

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
node tests/atlas-api-compat.mjs
bash tests/deploy-atlas-freshness.sh
python3 tests/test-atlas-publication.py
```
