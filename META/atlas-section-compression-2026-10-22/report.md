# Atlas section-boundary compression

The unchanged full release graph compresses to **779,715 bytes**, down from
**784,761**, with **6,717 bytes** remaining under the unchanged 786,432-byte
(768 KiB) gate. Decompression recovers the exact original 3,156,512-byte PATL
payload. All 25,874 nodes, 25,658 declarations, 98,631 internal edges and 147,262
star edges remain present. This is transport work, not an axiom retirement.

Base: fetched main `cd9f673ae089ff001c0457acfecdafbd165461af`.
Branch: `codex/atlas-section-compression-2026-10-22`.
Task: `atlas-section-compression-2026-10-22`.
Owner: Codex Atlas section compression worker, unassigned investigation.
Claimed paths: `scripts/build-proof-atlas.py`,
`scripts/tests/test_atlas_compression.py`, and this META directory.
The prior compression claim was explicitly released before this claim began.
Gemini's concurrent Validation work is outside this scope.

## Change and limits

The existing five gzip candidates remain intact. For a recognized, structurally
valid current PATL container, the compressor also tries zlib memory levels 5–9
with `Z_BLOCK` at section starts. This emits separate entropy blocks while
retaining the LZ dictionary. The smallest result wins, so the added candidates
cannot increase the emitted size. No full dictionary flush is used.

The recognizer checks the header/version, bounded directory length, known and
unique section tags, exact dtype/column/byte-length metadata, reserved fields,
alignment, nonoverlap, section CRCs, required sections, and exact payload end.
Malformed, non-PATL, unknown-version, or future-extension data follows the exact
previous compressor path. Recognition is only a choice of compression
boundaries, not a replacement for the existing graph invariant checks. It
never alters, drops, or repairs input bytes.

Candidate order, zero timestamp and normalized OS byte 255 remain deterministic
for a fixed zlib runtime. This environment reports `1.3.1.zlib-ng`; identical
compressed bytes across different zlib versions are not claimed. The producer
version changes from 1.1.3 to 1.1.4 to invalidate its existing cache. PATL format,
client decoder, graph construction and byte budget are unchanged.

Three full-payload timing runs gave median 0.718 seconds for the prior candidate
set and 1.378 seconds with the additional candidates. The bounded search uses
only Python's existing standard-library zlib dependency. The strict producer
still rejects a future graph that exceeds the unchanged size gate; this result
does not claim that an unbuilt future release will fit.

## Exact validation

Frozen source hashes:

- Producer: `0193b46b092b6a382256810ab068b2f98b7c9f8b5b57c060ddd55f5049ed42d8`.
- Tests: `21d224c28746a11bed53eb4549c1f00fd8db253e8e70559f715a709ddcd85a10`.
- Original and final raw payload: `fc0e91c19d4c111440861baa88446dec6c520a57dc571b265b373811c960c4fc`.
- Final gzip: `df68a946fc1ab66fabb48f1242f54a683bb8d6da2d61d0dea5c2e6887818da52`.

Checks and recorded outputs:

- `PHYSPROOF_ATLAS_COMPRESSION_BLOB=<owned scratch/release.bin> python3 scripts/tests/test_atlas_compression.py`:
  **8 tests passed**, including the full release payload, deterministic output,
  roundtrip/footer/header, all previous candidates, unchanged budget, fixture
  section boundaries, and 21 malformed/future-directory fallback cases.
- `python3 META/atlas-section-compression-2026-10-22/compare-payload.py`:
  three old/new runs, exact decompression and deterministic bytes every time;
  all **53 section hashes** preserved in `payload-equivalence.json`.
- `python3 META/atlas-section-compression-2026-10-22/validate.py /home/mischa/.codex/worktrees/axiom-main-release/PhysProof`:
  **strict producer PASS**, 25,874 nodes, no invariant failures, no stale-input
  or budget bypass. Output hash `0e954647ff3f`. Existing advisory docstring
  coverage warning (0.744 below 0.8) remains disclosed.
- Same validation command with `--self-test`: **PASS**, 17 modules, 445
  declarations, 1,744 edges; actual emitted gzip budget/roundtrip checked.
- `node tests/atlas-format-roundtrip.mjs <absolute owned strict output>`:
  **ALL OK** through the unchanged JavaScript decoder and all format/graph
  checks, including the complete emitted graph.
- `python3 -m py_compile` for the two changed scripts and two evidence scripts,
  and `git diff --check`: passed.

The strict and self-test producer subprocesses used bubblewrap with `/`
read-only and only this claimed META directory writable. The parent's completed
release data was an input, not a writable checkout. Output paths were absolute.
There were no writes to canonical reports, build products, foreign claims, or
deployment files. Source hashes before and after both runs match. No Lean build
was needed or claimed for this Python-only change.

`emitted-equivalence.json` binds the actual strict-producer output to the
captured release bytes and compressor output. Logs and source-bound command
receipts are committed; generated binary/detail shards stay in ignored local
scratch and can be regenerated. The parent integrator will check the next
actual graph and browser/publication gates before deciding to land this fix.
No browser smoke, integration, deployment or public readback is claimed here.

## Independent review

The foundations agent read the complete patch, tests and evidence scripts,
independently decompressed old/new/strict payloads, and checked all 53 section
hashes. Its hash-bound PASS is retained in `independent-review.md`. It performed
no source edits or duplicate tests. Normal Git hooks and signing apply to this
submission; submission itself does not imply integration or publication.
