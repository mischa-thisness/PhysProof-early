# Attempt 1: terminal receipts and full-build readback

The acceptance attempt **failed with exit 1 and is neither prepared nor admitted**. The retained full project wrapper build did succeed at exact source `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd` (tree `6fe396e1d6f4697a4e88696025889737a698510d`). This review validates the consistency and bounded source binding of that outcome; `review_passed: true` is not release acceptance.

The full build ran from 19:54:51 to 21:45:14 UTC on 2026-11-01. Its retained `build.log` ends with `Build completed successfully (20519 jobs).` The command is exactly `bash scripts/lake-build.sh`, exit 0. The log SHA-256 is `bc65bdd336ea70ede0b4efee8926ab8e14628fc02df0c365c2da82000f99aa81`. A public Mathlib cache bootstrap preceded the build, so this establishes a fresh project-checkout build with pinned downloaded dependency artifacts, not an independent source rebuild of every dependency.

The selected-kernel phase then exited 1. Statement-regression builds and the catalogue scan subsequently exited 0. At the proof-evidence boundary, the producer stopped because an earlier phase failed. It did **not** generate the requested current census, declaration report, compiled mutation controls or forced ordinary replay, and it did not complete later integrity/tooling/dashboard gates. Copied `reports/` snapshots must not be presented as fresh census or acceptance evidence. Kernel-failure diagnosis belongs to the separate review lane; this review did not traverse `selected-kernels/` or its rebuild.

The scheduler, producer and capture all consistently record the actual exit 1. The capture error `Scheduler receipt mismatch: exit_code` is a mismatch against its explicit success-policy requirement of exit 3 (complete preparation pending review), **not** evidence of a lost child status or scheduler cleanup failure. The scheduler records subreaper enabled, cleanup complete, no residual PIDs, zero process-discovery errors, no timeout, and no signal/startup error. These are observational cleanup records; the two configured workers remain advisory (`actual_workers: null`), not a measured host-wide CPU/RSS cap.

Independent byte readback checked 1,530 tracked source/configuration/tool files against both the exact HEAD blob identities and the receipt's initial SHA-256 inventory. This includes 1,117 `.lean` files under `PhysProof/` plus `PhysProof.lean` combined; this path-based count is **not** a compiled-module coverage claim. The only final tracked mutation is `.sorry-db`, with its recorded after hash matching actual bytes. All ten package HEADs equal their manifest pins and are clean. Additionally, 10,130 tracked dependency Lean/TOML/toolchain/manifest files match their pinned Git blob identities. That source/configuration check does not independently establish dependency binary derivation. All eleven retained step-log hashes, the bundle receipt checksum, capture artifact hashes, scheduler cross-hash, checker binary identity and public-clone provenance cross-hash match. Watched receipt/log bytes were unchanged over the review.

The public clone is non-shallow and records the public SourceHut URL, with credential configuration isolated by the capture environment. Its provenance remains `review_status: pending`, `reviewer: null`; there is no off-LAN or remote-CI claim. The producer records source snapshots at its boundary and dependencies after the executed phases. Current byte readback strengthens those observations but is not continuous tamper monitoring or authenticated execution attestation.

Review command (read-only outside this directory):

```sh
cd /home/mischa/.codex/worktrees/release-final-acceptance-2026-11-01/PhysProof
python3 -B META/release-final-acceptance-2026-11-01/attempt-1-review/terminal-receipts/review.py
```

The command exited 0 with all 19 bounded review checks true. `review.json` contains exact commands, hash inventories, phase boundaries and limitations. No build, replay, census, source/clone mutation, registry action, mailbox send or admission was performed in this review.
