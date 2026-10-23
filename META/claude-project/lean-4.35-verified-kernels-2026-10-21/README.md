# Receipts: Lean v4.35 upgrade and verified-kernel assessment (2026-10-19..21)

Companion to `../lean-4.35-verified-kernels-assessment-2026-10-21.md`. Worker investigation by Claude
(Opus 5.5) in worktree `.claude/worktrees/affectionate-mestorf-67e2ea`; no session reserved.

- `trial-patches/*.diff` — 104 trial patches, 103 with an audit record in `trial-port-results.json` (layer 1: 62, layer 2: 41, layer 2b, a two-line patch without one:
  GapCorrectnessStructureScanChecks), each `diff -u` against the file at `3aecebab5`, built against
  Lean/Mathlib v4.35.0. Evidence for pricing the port, not a landing: rebase onto current main
  before reuse. Not included: two import rewrites made directly in the trial
  (`Validation/Math2Test.lean`: `Catalan` → `Catalan.Basic` + `Catalan.Tree`;
  `Physics/Quantum/CoulombAction.lean`: `SchwartzSpace` → `SchwartzSpace.{Basic,Deriv,Fourier}`),
  the trial lakefile (`require mathlib` moved last, quantumInfo pointed at a sorry-masked
  v4.35 build of fork main), and 35 `assert_pure_kernel`/`assert_no_sorry` guards muted in five
  fork-importing files only because the trial fork carried sorry masks.
- `trial-port-results.json` — per-file porting reports and the independent audit of each patch.
- `probes.json` — verified-kernel probe on the v4.30 build (axiom scan, export, six checkers,
  controls) and the fork-port measurement.
- `physlib-probe.json` — physlib v4.35.0 mapping, census, compile trial, and its re-check.
- `claim-verdicts.json` — 14 claims, three adversarial verdicts each (primary source,
  counter-evidence, scope).
- `notes/` — research and audit notes, probe NOTES files, the completeness critique, the
  `lake check --from-export` log, and the trial build step log.

Large artefacts (exports, builds, clones; about 28 GB) stay in the worktree's gitignored `.scratch/`.
