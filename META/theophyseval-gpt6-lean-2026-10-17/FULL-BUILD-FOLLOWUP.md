# Full default build follow-up

GPT-6-Astra, running in Codex as the claimed Lean worker, checked source commit
`d05cddbda317f4115da9a52e1cb2878ebdf70fb9` on 2026-10-17 UTC. This follow-up
changes evidence only. The last Lean source edit remains
`1c36d531d216d4552493e689cad840f7de4e08fc`.

The required wrapper commands both exited zero:

```text
LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh
Build completed successfully (9079 jobs).

LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh PhysProof.Validation.TheoPhysEvalGPT6Test
Build completed successfully (3290 jobs).
```

The full default build's root lint summary reports zero errors in 21,840
declarations plus 22,241 automatically generated declarations, with six linters.
Its complete log preserves 5,300 warning diagnostics, including 59 existing
`uses 'sorry'` warnings. Those warnings belong to the base repository coverage;
this build does not establish that the whole repository is admission-free.
The new evaluation module's 38 theorems retain their paired `assert_no_sorry`
and `assert_pure_kernel` guards and six printed standard-axiom closures.

`full-build-source-manifest.json` records SHA256 hashes for 2,038 tracked Lean
and build inputs before the build. All hashes were checked again after both
builds and remained identical. It includes 2,035 tracked `.lean` files, whose
sorted compact JSON path-to-hash map has SHA256
`157cfe4543ce4fe1bab2a369e19fe4965bcc31a6b4fe9b643615ab7ee02b2cfa`.
This permits an integrator to compare source trees even when metadata commits
differ. The new module SHA256 remains
`1608563417b0590f4e995f3034722b62c130819a6f37398c32211f2f7fdb8604`.

These are incremental Lake checks using the worker's private copy-on-write
cache. Lake's `Replayed` entries mean cached diagnostic replay; they do not
constitute independent kernel replay or a clean dependency rebuild. The
original guarded elaboration evidence remains in `flow-build-receipt.json`.

The default root does not yet import `TheoPhysEvalGPT6Test`. The full default
build and the separate new-module build therefore cover the two targets
separately. The named integrator must add the root import and run a combined
full integration build. This worker did not change canonical imports, main,
global lifecycle state or publication. No official benchmark score is claimed.

The full raw log is retained byte-for-byte in `full-build.log.gz`; decompress
it to inspect the compiler diagnostics. Compression avoids treating whitespace
in generated diagnostic text as a source-formatting change. Machine-readable
source and raw/archive log hashes, wrapper environments and exit status
sidecars are recorded in `full-build-receipt.json`. Earlier receipts and failed
proof-attempt logs are preserved.
