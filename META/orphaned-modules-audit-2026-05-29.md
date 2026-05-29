# Orphaned-module audit — 2026-05-29 (session 573)

## Finding

The `lean_lib PhysProof` target in `lakefile.toml` has **no `globs`**, so
`lake build` (and `make build` via `scripts/lean-oracle.sh`) builds only the
modules reachable by `import` from the root `PhysProof.lean`. Computing that
import closure shows **14 of 246 modules under `PhysProof/` are orphaned** —
they have **zero importers anywhere in the repo**, so the default build never
compiles them.

Consequences for an orphaned module:
- its `sorry`s / axioms are **not counted** by a build (only the offline
  `sorry-scan.sh`, which greps files, sees them — counts can disagree);
- its `assert_no_sorry` / `#print axioms` footer self-checks **never run**;
- regressions in it are **invisible** to `lake build` / CI.

This was discovered while auditing the CPT theorem's "axiom-free" docstring
(it is one of the 14). The method: BFS the `import PhysProof.*` graph from
`PhysProof.lean`; list `PhysProof/**/*.lean` not in the closure.

## The 14 orphans

### Likely oversight — active / flagship work that SHOULD be regression-protected
| Module | Why it matters |
|--------|----------------|
| `Analysis.UnboundedOperator.AnalyticVector` | **ST-A3's own file** (Nelson Step 4 Stone reconstruction, in_progress) — active deliverable work, unbuilt by default |
| `Physics.QFT.Axioms.CPTTheorem` | flagship Wightman-axioms result; has a full `assert_no_sorry` footer that never runs |
| `Geometry.FiberBundle.KillingForm` | Lie-algebra Killing form — YM gauge-theory road |
| `Geometry.FiberBundle.ExteriorDerivative` | exterior derivative — YM gauge-theory road |
| `Foundations.TrianglePattern` | the s573 vacuity-fix landed here; not built by default |
| `Foundations.Holography.AreaTheoremGW250114` | recent holography (GW250114) |
| `Foundations.ComputableAnalysis.CybenkoLemma1` | neural-approximation lemma |
| `Foundations.ConstructorTheory.ImpossibilityTriangle` | constructor-theory triangle |
| `Computable.HydrogenSpectrum` | computable hydrogen spectrum |

### Likely oversight — Validation tests (their siblings ARE imported from root)
| Module |
|--------|
| `Validation.FundamentalConstantsTest` |
| `Validation.MutationTest` |
| `Validation.ParticleZooTest` |

### Possibly intentional (standalone harness / interactive)
| Module | Note |
|--------|------|
| `Physics.QFT.FreeField.FockSpaceContinuityHarness` | "Harness" — may be a deliberately standalone perf/continuity probe |
| `Interactive.Explore` | interactive/demo scratch — plausibly intentional |

## Why this is surfaced, not auto-fixed

Wiring an orphan into `PhysProof.lean` (a one-line `import`) is trivial and
reversible, but for files carrying open `sorry`s it **shifts the project's
headline honest-count metrics** (the Open-sorry and axiom counts) and enlarges
the default build surface. That is a project-owner decision, not an autopilot
one. (Example: `CPTTheorem` has ~73 `sorry` occurrences.)

## Action taken (s573)

Wired the **6 zero-metric-impact orphans** (sorry-free AND axiom-free) into
`PhysProof.lean` — pure regression-protection, no count change, full build green
(8549 jobs):
`KillingForm`, `ExteriorDerivative`, `TrianglePattern`,
`AreaTheoremGW250114`, `ConstructorTheory.ImpossibilityTriangle`,
`Computable.HydrogenSpectrum`. Wiring `TrianglePattern` surfaced a latent
`checkUnivs` lint error (`TriangleFamily`'s 4 universes only co-occur — a
legitimate heterogeneous bundle); fixed with `@[nolint checkUnivs]`. This is
the orphan risk in action: a real lint error that had been invisible while the
module was unbuilt.

**Left for Mischa (metric-affecting, name-clashing, or possibly-intentional):**
`CPTTheorem` (~73 sorrys), `AnalyticVector` (+1 axiom — ST-A3),
`CybenkoLemma1` (+1 axiom), the 3 Validation tests, and the 2 standalone
(`FockSpaceContinuityHarness`, `Interactive.Explore`).

**⚠ Validation orphans are NOT a simple import fix.** Attempting to wire
`FundamentalConstantsTest` fails with a **duplicate-declaration clash**:
it defines `PhysProof.alpha_s_mz` (+ `alpha_s_mz.eq_1`), which already lives in
`Validation/ParticlePhysics/AsymptoticFreedomTest` (in root). So
`FundamentalConstantsTest` appears **partially superseded** — its `alpha_s_mz`
was likely migrated to `AsymptoticFreedomTest`, leaving the original orphaned
with a now-duplicate definition. These need **dedup / namespacing / deletion**,
not just an `import`. (`MutationTest` is a meta-validation that proves
deliberately-wrong values are *rejected* — sorry-free and sound, but may be kept
out of the canonical build by design.) Recommend a focused pass on the 3
Validation orphans rather than batch-wiring.

## Recommended action (Mischa's call — for the remaining 8)

1. Decide per-module: wire the 9 "likely oversight" math modules + 3 Validation
   tests into `PhysProof.lean`; leave the 2 harness/interactive ones (or add an
   explicit comment marking them deliberately standalone).
2. Re-run `make build` + `sorry-scan` and reconcile the headline counts in
   `CLAUDE.md` "Current Project State".
3. Consider adding `globs = [".andSubmodules"]` (or a CI `lake build` over an
   explicit all-modules target) so future modules cannot silently orphan.
4. Highest urgency: `AnalyticVector` (active ST-A3 work) and `CPTTheorem`
   (flagship) — these should not be unbuilt by the default build.

Audit reproducible via the BFS-closure script in the s573 session transcript.
