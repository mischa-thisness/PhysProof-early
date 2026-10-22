# Atlas gzip size fix without dropping graph data

The complete release Atlas now fits the unchanged **768 KiB (786432-byte)**
transport gate. Its gzip shrank from **791553** to **782480** bytes, saving
**9073** bytes with **3952** bytes of headroom. Decompression recovers the exact
original **3143140-byte** PATL payload; no node, edge, field, binary-format or
client-decoder change was used to obtain the saving.

Base: explicitly reviewed parent release
`931956883e6690fcf5f09c96f440f769d3400a30`.
Branch: `codex/atlas-gzip-budget-2026-10-22`.
Task owner: Codex Atlas gzip budget worker, no session assigned.
Exact claimed files: `scripts/build-proof-atlas.py`, new
`scripts/tests/test_atlas_compression.py`, and this META directory.
Fresh seats and atomic claim inspection found no overlapping claim, including
expired or comma-joined Gemini scopes. No Lean, Validation, frontend, lifecycle,
canonical report or publication files are part of the patch.

## Change

`compress_atlas_gzip` tries the previous `gzip.compress` level-9 output and
standard-library zlib level-9 memory levels 5, 6, 7 and 9, retaining the smallest.
The previous output remains a candidate, so the result cannot be larger. Fixed
candidate order, zero timestamps and OS marker 255 make output deterministic
for a given zlib runtime. The OS marker has no semantic payload meaning; CRC,
length and compressed data remain intact.

Smaller memory levels imply smaller entropy-coding blocks and can suit this
mixed columnar/string payload. Memory level 9 was measured first and was worse
(799718 bytes); all alternate strategies tested were worse. Memory level 6
produced the successful 782480-byte stream. The bounded search adds about half
a second on this payload and needs no optional package or new dependency.
Measurements in this environment use `1.3.1.zlib-ng`; cross-version bit identity
is not asserted. The strict byte limit continues to reject future oversized
payloads regardless of compressor behavior or graph growth.

The producer version changes from 1.1.2 to 1.1.3, invalidating its old input
cache. The self-test now checks the actual emitted gzip file against the same
limit and compares its decompressed bytes with the raw binary. Previously it
recompressed with separate defaults, which could disagree with the transport.
The PATL version, graph ordering, publication hashing and client decoder remain
unchanged.

## Validation and exact equivalence

Generator SHA256:
`c67a59da3370b341a1b7e1955cb29d63c69b5f11ea865463f1b83f411788ff88`.
Tests SHA256:
`4812853769a1ac47c20fbd7faa5d99ade852736ccc2624176e461a5b214718c2`.
Original and final decompressed binary SHA256:
`40b43885370e784a46eb5556ee4eef1ebf40e2ecfc82cf989b53e634714a5d90`.
Final gzip SHA256:
`ce98132e78b3a94af932d3764f08434b77bc95e031e62de17ff1506fc94a7144`.

Checks performed:

- `python3 scripts/tests/test_atlas_compression.py`: **4 tests passed**, each
  exercising empty, single-byte, all-byte, incompressible, actual PATL fixture
  and mixed-column payloads where applicable. Checks exact roundtrip, footer
  length, deterministic output/header, no size regression and unchanged gate.
- `python3 -m py_compile scripts/build-proof-atlas.py scripts/tests/test_atlas_compression.py`: passed.
- Strict producer using the parent's freshly built release as a read-only
  input root and an **absolute output path inside this worker META**: passed,
  with no `--allow-stale` or budget bypass. All **885 modules**, **25571
  declarations**, **98006 internal edges**, **146769 star edges** and **25787
  total nodes** are preserved. Atlas hash `339b6e27b7d4`.
- `node tests/atlas-format-roundtrip.mjs <absolute-owned-atlas-output>`:
  **ALL OK**, using the unchanged JavaScript decoder and actual complete output.
- Producer `--self-test` with an absolute owned output path: **PASS**,
  17 modules / 445 declarations / 1744 edges, including exact emitted-gzip
  roundtrip and budget checks and repeat-generation byte stability.
- `git diff --check`: passed.

`capture-blob.py` observes the original compressor without altering its result,
retaining the expected original size failure and payload hash. The raw failed
attempt, measurement tables, exact-equivalence receipt, output manifest/report,
file hashes and test logs remain in this directory. Scratch binaries/shards are
reproducible generated artifacts retained locally but excluded from the commit.
The original producer's advisory warning is preserved; this patch does not
claim to clean unrelated metadata or empirical annotations.

## Isolation correction

The capture used an absolute owned output path. The **first strict patched
producer** mistakenly used a relative `--out`; the generator resolves that
against `PHYSPROOF_ROOT`, not the process cwd. It consequently created only a
new generated directory under the parent's
`META/atlas-gzip-budget-2026-10-22/scratch/atlas`. No existing parent source,
report, `.proof-atlas`, Lean input or build artifact was overwritten. This was
reported immediately. The parent explicitly retained that directory untracked;
this worker did not delete or edit it. The corrected strict run used an
absolute path in this owned worktree and is the validated output in
`equivalence.json`. The mistaken-run log is retained as `strict-producer.log`.

## Handoff and scope

The independent analysis reviewer rehashed the source and independently compared
and decompressed the complete original/final binaries. Its review is recorded
separately. The parent integrator will merge the fixed submitted commit, rerun
the strict producer in its own scope, and complete the live/browser publication
gates. This worker performs no deployment or public readback and claims no new
Lean proof verification; the release's existing full Lean receipt remains a
separate source-bound result. Normal Git hooks and signing are used.

In plain language: the same full map is packed more efficiently for transport;
unpacking gives precisely the same map, rather than omitting roads to make the
parcel smaller. Analogy confidence: 100/100 for lossless compression alone.
