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

---

## Resolution — 2026-05-29 follow-up (orphan integrity fix, Mischa-directed)

A 7-agent honesty audit (one Opus agent per wire-able orphan) preceded any
wiring, classifying every sorry and scanning each module's *proved* theorems
for the project's dishonesty patterns (vacuous / conditional-form / circular)
before letting them into the build. Key correction to the s573 snapshot: the
"~73 sorrys" attributed to `CPTTheorem` were **docstring/comment prose** — the
audit's comment-aware count is **0 real sorry terms**. Same for `AnalyticVector`
(the s575 loop closed its last sorrys that day) and `CybenkoLemma1`.

**Wired into `PhysProof.lean` (5):** `CPTTheorem`, `AnalyticVector`,
`CybenkoLemma1`, `FockSpaceContinuityHarness`, `ParticleZooTest`. Full build
green (8554 jobs), **"All linting checks passed"** — the root `#lint` now covers
all 5 for the first time.

**Headline honest-count: UNCHANGED.** The scanners are *file-based* (they grep
all `.lean`, orphaned or not), so they already counted these modules. Verified
empirically — open sorrys 11→11, done 811→811, axioms 122→122, specified 20→20,
total_declarations 822→822, **all delta 0**. The fix is therefore **CI
verification catching up to the scanners**, not a count correction:
- **152 regression guards activated** (`assert_no_sorry` / `#print axioms`) that
  previously never ran: CPTTheorem 49, AnalyticVector 100, harness 3.
- Build surface **238 → 243** reachable modules; orphans **8 → 3**.
- The file-vs-build count *disagreement* the s573 audit warned about is now
  closed for these 5.

**Honesty findings handled:**
- Fixed **2 false/stale docstrings** in `CPTTheorem` (header "Sorry status" L107
  and NARRATIVE L177) that claimed `cpt_theorem` "is sorry'd" / "four
  declarations containing sorry" — both false (zero sorrys). Rewritten to state
  the truth: `cpt_theorem` is **conditional (specified) form** with a genuine
  premise-free companion `cpt_theorem_unconditional`.
- The 2 *specified* theorems `cpt_theorem` (L323) and `cpt_implies_equal_masses`
  (L1612) are **left as-is** — already correctly bucketed "specified" by
  `detect-conditional-form.py`, each with a genuine `*_unconditional` companion
  (session-247 convention). Wiring makes them kernel-checked; it does not change
  their honest classification.
- The 4 axioms in the wired set are all justified (charter-tagged + retirement
  plans + paper refs): `wightman_forward_tube_analyticity_axiom`,
  `wightman_reconstruction_antiunitary_axiom`,
  `nelson_analytic_vector_ess_self_adjoint_axiom`, `relu_discriminatory_axiom`.

**Still orphaned (3) — each needs a decision, not an `import`:**
| Module | Blocker | Remediation |
|--------|---------|-------------|
| `Interactive.Explore` | fails to compile — references 4 renamed/removed identifiers (`z_boson_mass`, `z_boson_mass_consistent`, `neutron_heavier_than_proton`, `lepton_mass_hierarchy`) | update the 4 refs, or move the file out of `PhysProof/` if it is throwaway scratch |
| `Validation.FundamentalConstantsTest` | `def alpha_s_mz` (+ `alpha_s_mz.eq_1`) duplicates `AsymptoticFreedomTest`'s, with **divergent PDG citation metadata** (PTEP 2022 vs Phys. Rev. D 110, 2024) | pick the canonical citation, delete the duplicate, point the 7 local uses at the canonical def |
| `Validation.MutationTest` | `import`s `FundamentalConstantsTest` (L116) → blocked by the same dup; otherwise sound (s573: meta-validation that wrong values are *rejected*) | unblocks automatically once FundamentalConstantsTest is deduped |

**Open structural recommendation (still Mischa's call):** add `globs` to the
`lean_lib PhysProof` target (or a CI all-modules build target) so future modules
cannot silently orphan. Until then, re-run the BFS-closure check periodically.

### Update (same day) — all 8 orphans closed + guard installed

The "3 still orphaned" turned out to be cheaply fixable on inspection:

- **`alpha_s_mz` dedup.** `FundamentalConstantsTest`'s `def alpha_s_mz` was
  value-identical to `AsymptoticFreedomTest`'s (0.1180 ± 0.0009); only the
  citation differed — and the *orphan* carried the **correct** PDG-2024 reference
  (Navas et al., Phys. Rev. D 110, 030001) while the built canonical had a stale
  one (labelled "2024" but citing the PTEP-2022 publication). Resolved by
  promoting the correct citation into the canonical def **and** its `@dashboard`
  node, deleting the duplicate (and its duplicate dashboard node), and importing
  the canonical into `FundamentalConstantsTest`. This automatically unblocked
  `MutationTest` (which imports it).
- **`Interactive.Explore`** did not reference *renamed* identifiers after all —
  `z_boson_mass`, `neutron_heavier_than_proton`, `lepton_mass_hierarchy` all live
  in `ParticleZooTest`; Explore simply never imported it. One-line fix.

All 8 audited orphans are now wired into `PhysProof.lean`. Full build green
(8557 jobs), "All linting checks passed". Headline metrics unchanged (file-based
scanners — verified delta-0, incl. `total_declarations`, since deleting a `def`
doesn't touch the proof census). **Orphans: 8 → 0.**

**Guard installed.** `scripts/check-orphans.sh` + `make orphan-check` BFS the
import closure from `PhysProof.lean` and fail (exit 1) if any module is
unreachable, with an allowlist (`scripts/orphan-allowlist.txt`, currently empty)
for deliberate standalones. Wired as a prerequisite of `make audit`. **Chosen
over lakefile `globs` deliberately:** import-reachability enforces the *stronger*
property — every module is built AND `#lint`'d AND footer-checked — whereas a
glob only guarantees compilation, leaving glob-built-but-unimported modules still
outside the root `#lint`.
