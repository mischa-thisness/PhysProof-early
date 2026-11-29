---
name: 22-dimension integrity system + 3 compile-time linters
description: 22 automated integrity checks (21 standalone + axiom trace session-only) + 3 active compile-time linters + 6 build-gated semantic linters.
type: project
---

The integrity system has 22 dimensions (21 standalone + axiom trace session-only), 3 compile-time linters, and 6 build-gated semantic linters.

**Original 14 (through session 128):** audit scan, vacuous declarations, axiom trace, axiom contagion, dependency graph, signature drift, sorry docs, @[csimp] scan, #lint, import hygiene, full axiom audit, environment replay, proof metrics, noncomputable audit.

**Sessions 130-139 added 7 (dims 15-21):** structure-field-audit, tautology-audit, instance-sorry-audit, vacuous-axiom-audit, citation-lint, dashboard-yaml-lint, proof-chain-lint.

**Session 146 (2026-04-03) — 22nd dimension + build gate expansion:**
- `nolint-audit.sh` — tracks `@[nolint]` suppressions in `.nolint-registry` (79 total)
- Build gate expanded from 3→6 semantic linters: added impossibleInstance, synTaut, checkUnivs
- Fixed 10 lint errors from new linters

**Compile-time linters (BUILD-ENFORCED):**
1. `vacuousDecl` — flags True conclusions
2. `sorryInDef` — flags sorry in def/instance bodies
3. `barePropField` — flags bare Prop structure fields

**Why:** Any NEW sorry'd definition, bare Prop field, or True conclusion now fails the build. Known debt tracked via `.nolint-registry`.

**How to apply:**
- `make integrity` — runs all 21 standalone checks
- `make session` — Wave 1 (16 parallel) + Wave 2 (build-dependent) + #lint = 22
- New violations FAIL the build unless `@[nolint]` added + tracked in `.nolint-registry`
