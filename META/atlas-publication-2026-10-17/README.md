# Atlas public-byte verification handoff

Owner: Codex Atlas publication verifier worker. Investigation: `atlas-publication-2026-10-17`. No session number assigned or borrowed. User authorized this independent tooling lane alongside Gemini and Claude. Gemini remains the integration/publication owner.

Base: `b081eccee6a7c244c355dc8c832e99184b5d12cb` (`origin/main` when the worktree was created). Branch: `codex/atlas-publication`. Worktree: `/home/mischa/.codex/worktrees/atlas-publication/PhysProof`.

The exact submitted HEAD is pinned by the coordination registry submission; `validation.json` pins the tested source bytes, and `public-readback-final.json` includes verifier/producer/format source hashes. There is no dependency on the earlier dashboard reader branch.

## Problem and result

The deployment probe currently compares the advertised Atlas hash and transport shape. A successful advertisement does not establish that every immutable detail shard and decoded binary contains the expected bytes. This standalone verifier closes that evidence gap without changing deployment wiring or the dashboard.

`scripts/check-atlas-publication.py` requires an existing local artifact directory, an explicit HTTP(S) origin and a new receipt path outside that artifact tree. It validates the local bundle with the producer's actual `atlas_bundle_hash`, retrieves a fresh public manifest, fetches the binary and every advertised region shard, and rechecks a fresh manifest after the reads. It compares decoded bytes against the explicit reference as well as recomputing the full bundle identity. Full SHA-256 comparisons supplement the producer's 12-hex address. Both missing and duplicate regions/shards are rejected. Manifest-only metadata changes are mismatches even when bundle identity is unchanged.

All network operations are GET. No credential loading, build, upload, lifecycle, canonical regeneration or store write is performed. The only persistent output is the explicitly selected receipt; existing output files and every output path inside the reference tree are refused. Import bytecode writes are suppressed when loading the existing producer contract. Standard Python suffices (the producer tolerates absent optional NumPy).

```sh
python3 -B scripts/check-atlas-publication.py \
  --expected-dir /absolute/path/to/existing/.proof-atlas \
  --url https://physproof.thisness.us \
  --output /absolute/path/outside/artifacts/atlas-receipt.json
```

Receipt status and process exit:

| Status | Exit | Meaning |
| --- | --- | --- |
| `verified` | 0 | Complete manifest and bundle match the captured reference bytes |
| `mismatch` | 1 | Different bytes, malformed data, invalid descriptors, unsafe redirect, or changing manifest |
| `missing` | 1 | Unpublished Atlas or HTTP 404/410 asset |
| `invalid_reference` | 2 | Missing/corrupt local reference or invalid origin configuration; no successful public verification |
| `unavailable` | 3 | Transport error, timeout, fetch budget exhaustion or other HTTP error |

When failures coexist, all fetched-asset issues remain in the receipt; status precedence is invalid reference, mismatch, missing, unavailable. Invalid public manifests stop before arbitrary URLs can be followed. Once a valid manifest is read, every advertised shard is attempted even if another asset fails.

## Validation and observations

- `python3 -B tests/test-atlas-publication.py -v`: 24 tests passed; `tests.log` preserves the output. Fixtures cover positive identity/gzip responses; changed binary and shard bytes; simulated address collision; metadata-only changes; moving manifests; missing assets; unpublished manifest; missing/duplicate region rows/descriptors; cross-origin/traversal URLs; malformed JSON and shard labels; invalid/truncated/concatenated gzip; encoded/decoded/aggregate limits; HTTP failure, timeout and redirect; corrupt local reference; malformed origin; output collision and artifact preservation; GET-only requests and cache-bypassing manifest reads.
- Python AST parse of both new files passed. `git diff --check` passed.
- Final GET-only public probe returned `verified`, with zero issues, against `/home/mischa/projects/PhysProof/.proof-atlas`: expected, observed and recomputed hash `56d042de4251`. All 13 detail shards, binary and both fresh manifests were read (16 asset reads). Reference `sources.gitHead` is `b081eccee6a7c244c355dc8c832e99184b5d12cb`.
- `public-readback-final.json` is the final source-bound receipt. `public-readback.json` retains the earlier successful probe before source-hash/input-handling hardening; it does not carry final verifier source provenance.
- No Lean or dashboard runtime files changed; no Lean build or dashboard build/smoke was run for this standalone Python lane. The normal Git hooks still apply.

## Limits and remaining work

A matching receipt establishes decoded public content at one endpoint during one bounded probe. It does not establish fresh `.ilean` evidence, kernel replay, scientific claims, deployment commit identity, other browser state, other CDN regions, or future availability. Local reference files are captured into memory with per-file digests; their later on-disk state is not asserted. The full manifest must match, including generation/provenance metadata; intentional regenerated metadata requires a matching new reference.

Limits are 2 MiB per manifest, 16 MiB per encoded or decoded asset, 100 regions and 128 MiB aggregate encoded/decoded public content. The local reference has its own 128 MiB cap. The default socket timeout is 10 seconds and fetch budget 90 seconds, checked between reads. A currently blocked socket operation can extend beyond the budget until its timeout; OS DNS resolution is subject to the platform resolver. CLI timeout/budget values are finite and capped at 300 seconds. Redirects and encodings other than identity/gzip are refused.

No theorem statements, bounds, assumptions, stores, session records, dashboards, or deployment wiring changed. The integrator can review and integrate the fixed submitted SHA, and decide separately whether to invoke this optional verifier in publication procedures. Publication of the tooling itself remains unperformed by this worker.
