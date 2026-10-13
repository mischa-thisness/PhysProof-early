# Session 954 — Stage A reflection positivity handoff

Author: Codex reflection-positivity session coordinator. Investigation: `reflection-positivity-2026-10-13`.

## Result

Stage A of road `road-2026-10-13-001` is complete in the reviewed private candidate. The actual full Wilson law on dimension 4, side length 4 is site-reflection positive for every real beta and every bounded measurable real closed-half observable. This scalar result and all-coupling strip nonnegativity permit arbitrary gauge rank. The strict rectangle box uses SU(2), beta > 0, distinct directions, arbitrary base site, and I,J in {0,1,2,4}:

`W(1,1)^(I*J) <= W(I,J)` and `0 < W(I,J)`.

For every real beta, `0 <= W(I,J)` whenever either extent is 0, 2, 4; the other may be any natural number. The original action, rectangle convention and expectation definitions are unchanged. The exact A3 pairing is the normalized trace of the product of staple matrices, expanded into real/imaginary entry pairings. It is not a product of separate normalized traces; a checked diag(i,-i) control rejects that shortcut.

## Fixed sources and submissions

Source-complete signed commit: `7cbd31b8417f76b394160912afed6fcf19b955d1`. Final evidence-bearing tip is pinned by task `rp-stage-a-review-2026-10-13` after this handoff is committed. Branch: `codex/wilson-stage-a-review`. Merge the exact final registry tip, not a moving branch. The final candidate contains all dependency commits below, through signed private assembly merges. No main merge occurred.

| Component | Signed submitted commit | Registry task |
|---|---|---|
| U0 | `d8b023ae26d48fe131253af53dbe95d15a6f45c0` | `rp-u0-rectangle-audit-2026-10-13` |
| A1 | `c199b5146c784bc4bb461cd5b910c258d39b3541` | `rp-a1-reflection-map-2026-10-13` |
| Kernel | `2dceab01e56f172fee579839e37df21d5371ca92` | `rp-a2-product-kernel-2026-10-13` |
| A2 | `e09e352ad2cda992dc875cfb50f05d469600c0e1` | `rp-a2-wilson-reflection-positivity-2026-10-13` |
| A3 geometry | `15586e62c11812276d7910c46fac2aaa2cdc0e8a` | `rp-a3-rectangle-geometry-2026-10-13` |
| A3 pairing | `88beb3179f27d9257bb636cd152c729d8b9cab5b` | `rp-a3-matrix-pairing-2026-10-13` |

All component source hashes, guard coverage and exact inputs are in [validation.json](validation.json) and [source-manifest.json](source-manifest.json). Independent source review passed for every component. Final source was separately reviewed by the pairing worker; the geometry worker audited the entire road acceptance matrix.

## Validation

- Final dependency-chain target: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonReflectionBounds`, PASS, 3386 jobs. Every new named declaration in the seven modules has a strict pure-kernel guard; all printed headline closures contain only propext, Classical.choice and Quot.sound.
- Full default root target: `bash scripts/lake-build.sh`, PASS, 9036 jobs; zero root lint errors. The unchanged root target and explicit new-module target are distinct receipts. `PhysProof.lean` has not been edited.
- Controls include nonidentity reflection, fixed planes, nonconstant link trace +1/-1, negative-beta scalar RP, height-three support failure, matrix trace counterexample, zero rows, direction swap, beta = 0 unit-square zero, and failure to elaborate the strict theorem with its coupling proof omitted.
- Scoped conditional-form, tautology, axiom-discharge and exfalso scans found none. Two low-confidence unused-bound flags are lexical false positives: omega reads the local height bound. No report was regenerated in canonical storage.
- Initial final-module build failed only on implicit-zero base inference and tactic indentation. Both failed and passed full logs are preserved compressed. No theorem statement was weakened.
- The main predecessor's separate 720-module environment replay was CLEAN and its full dashboard freshness check had 28 OK. These are predecessor checks, not replay or publication of the new modules. See [canonical-checkpoint.json](canonical-checkpoint.json).
- Live activity was emitted throughout with explicit author/session/investigation. [Public readback](live-readback-final.json) verified the completion and validation events. This is activity publication, not source publication.

## Canonical integration work

The designated integrator should review and merge the exact registry tip, add the seven module imports to `PhysProof.lean` (or the final module import with explicit policy decision), regenerate canonical proof/signature/sorry/unused-hypothesis/witness-depth/trust-factor and dashboard stores as required, run the canonical full build/integrity/smoke/replay gates, and close each incorporated registry claim with `coordination.py integrate`. Main's startup-generated files and concurrent work were preserved. Normal signing and hooks passed; the expected catalogue-drift warning is preserved as integrator work, not bypassed.

Update the road's Stage A ingredient statuses only upon canonical acceptance. Preserve the prior s952/s953 publication decisions and append evidence rather than declaring them resolved from current freshness alone. Publish the authored heartbeat body in [heartbeat.md](heartbeat.md) with the coordinator's next label and verify its public readback. Perform source push, CI, deployment and exact public source/journal/art verification as separate steps. This worker handoff has no publication authorization and ran neither global closeout nor loop-start.

## Boundaries and next decision

Stop after Stage A. Stage B requires Mischa's separate yes; neither extent 3 nor the (3,3) rectangle is covered by the strict box. No all-rectangle area law, WilsonLoopExpectation instance, transfer-matrix axiom retirement, infinite-volume result or mass gap is claimed.

General even L looks feasible as a separate extension, but is unproved. Reflection invariance, product integration, matrix reduction and rectangle geometry already accept generic L. For L=2m>0, replace finite ZMod4 checks by interval/reflection lemmas, establish fixed planes 0 and m and staple locality a <= m. The strict dyadic box additionally needs a general-L unit-square positivity seed, including nonconstant-action and isolated-link witnesses. This is a scoped feasibility assessment, not a proof or authorization to start.
