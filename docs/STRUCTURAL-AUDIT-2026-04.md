# Structural Audit & Reorganization — April 2026

Session 308 structural audit of the project root, `scripts/`, `Papers/`, `PhysProof/Validation/`, and `docs/` to lower the noise floor for new contributors (and future Claude sessions) without disturbing load-bearing project memory.

## Diagnosis

89 dotfiles at project root, 184 auto-generated HTMLs dumped at `Papers/` root, a 56-file flat `PhysProof/Validation/` directory, two 2-line shell wrappers whose only job was delegating to `scripts/`, a 5-week-old `.devlog/` with stale March-15 data, and a `.scratch/` from session-experiment work that was never cleaned up.

The Lean source tree itself was in good shape (218 files, 131 kLOC, zero files untouched >30 days, healthy dependency graph with 4 legitimate hubs). Most problems were *around* the source.

## What shipped (9 phases, 8 commits)

| Phase | Change | Commit |
|------|--------|--------|
| 1 | Root hygiene — deleted 10 stray/stale files, 2 shell wrappers, `.devlog/`, `.scratch/` | `6529206e` |
| 2 | Onboarding docs — `CONTRIBUTING.md`, `ROADMAP.md`, `docs/QUICKSTART.md`, `flipbook/README.md`, `Papers/README.md` | `d858a434` |
| 3 | Moved 184 per-module HTMLs into `Papers/modules/`; updated `scripts/export-papers-html.py` + `scripts/papers-index.py` | `0cf2be1e` |
| 4+5 | Subdivided `PhysProof/Validation/` into 5 domain subdirs (41 files moved, 15 stay top-level); renamed `Foundations/InformationThermodynamics/Triangle.lean` → `ThermoTriangle.lean`; rewrote 53 imports + 14 path literals | `e328d871` |
| 9 | Added `scripts/audit-scripts.py` + `make audit-scripts` target — classifies all 150 scripts by caller (88 Makefile / 18 lifecycle / 30 script-to-script / 14 possibly-orphan / 0 definitively-orphan) | `06f6919e` |
| 2-state | Added `.state/README.md` + `.state/MIGRATION-SURFACE.md` + `scripts/audit-state-paths.py` + `make audit-state-paths` — documents the **737 hardcoded references** that a future mass migration to `.state/{memory,audits,cache}/` would need to rewrite. **Migration deliberately staged**, not executed. | `c4a85597` |
| Fix | Patched stale `.js`/doc references missed by the original migration (dashboard `physproofRef` fields, glossary, `BekensteinBousso.lean` doc comment, 2 `.sorry-db` manual-enrichment entries) | `f803b946` |

## Validation/ domain subdivision

```
PhysProof/Validation/
├── (15 top-level: framework + cross-domain/meta)
├── TestablePrediction, Consistency, Falsifiability, Measurement, CrossValidation,
│   MutationTest, ParticleZooTest, FundamentalConstantsTest, AwarenessTest,
│   DigitalTest, LandauerTest, InformationEngineTest, InformationTheoryBenchmarksTest,
│   PageWoottersTimeEmergenceTest, QuantumSpeedLimitTest
├── ParticlePhysics/      17 files (Bell, Higgs, W/Top/Quark, QCD, GUT, ...)
├── CondensedMatter/       6 files (Casimir QHE, Superconductor, Graphene, ...)
├── QuantumInfo/           5 files (HOMDip, HBT, Teleportation, SuperDenseCoding, ...)
├── QuantumGravity/        8 files (Bekenstein, Bousso, BenincasaDowker, SpinNetwork, ...)
└── CosmologyGravity/      5 files (BlackHole, CMB, GravitationalWave, PrecisionGR, ...)
```

Rule for top-level vs subdir: *"if the file tests exactly one physics domain's prediction, move it; otherwise keep at top level."* Preserves the AWARENESS/Digital metatheory distinction and the information-thermo cross-domain cluster.

## Deliberately NOT shipped

- **Mass migration of durable state** to `.state/memory/`. 464 hardcoded references to `.sorry-db` alone; a single-pass rewrite is a 737-reference surface with non-trivial vocabulary cost (users recognize `.sorry-db` by name). Staged for a future session with compatibility symlinks.
- **Script deletions based on the "14 possibly-orphan" list.** Tooling (`make audit-scripts`) is now in place to verify; deletions are a follow-up PR with its own risk budget.
- **Makefile target pruning.** 107 targets is large but each serves a real lifecycle stage; out-of-scope.

## Verification at the landing point

- `bash scripts/lake-build.sh`: 0 errors, 4921 declarations, 6 linters green, 8523 jobs.
- `make integrity` (23 checks): 22 pass. The 1 failure (`envcheck`) is **pre-existing** — the `lean4checker` wrapper reports `!! ERRORS DETECTED (0)` then exits non-zero even at the session-start baseline.
- `make honesty`: 681 genuine / 20 specified / 65 axiom-discharged / 0 vacuous / 5 stuck / 0 silent findings.
- `make audit-scripts`: produces `.state/audits/current/script-inventory.{md,json}`.
- `make audit-state-paths`: regenerates `.state/MIGRATION-SURFACE.md`.
- Papers pipeline: `scripts/export-papers-html.py` writes 183 HTMLs + index into `Papers/modules/` correctly.
- Dashboard `physproofRef` links: 41 stale references patched in `dashboard/src/lib/bundled-data.js`, `dashboard/src/html/shell.js`, `dashboard/src/html/glossary.js`.

## Net impact

- Root visible entries drop from 47 (mixed load-bearing + stray) to 22 (all meaningful).
- Root dotfile count: 89 → 78 after Phase 1; further reduction awaits future state migration.
- 259 files touched across 8 commits, +3,892 / -3,575 net (large delta from the 184 `Papers/` renames).
- Zero new `sorry`. Zero build errors. Zero regressions in the 22 integrity checks that previously passed.

## What next session should pick up

1. The 14 "possibly-orphan" scripts in `.state/audits/current/script-inventory.json` — verify each, delete confirmed orphans.
2. The staged state-directory migration — see `.state/README.md` for the three-stage plan (ephemeral first, then cache, then durable with compatibility symlinks).
3. The `envcheck` pre-existing failure — investigate why `lean4checker` returns non-zero with zero errors reported (upstream tooling issue, not PhysProof code).
