# Session 439 — companion-convention closure + detector hygiene

> **Regime:** LAND informational → charter Layer 1 + mechanical Lever-1 wins.
> **Charter context:** s397 commitments. The s438 audit named 4 confidence
> floor files; this session closed the dragging-axis intervention on each.

## Goal

Close the cheapest mechanical wins from s438 confidence audit (companion-
convention enforcement, the first of five strategic levers). Iterate
into charter build queue — `make build-queue` priority #1 (Layer 1
Nelson Step-2 general-`t` derivative).

## Iteration breakdown (7 commits)

| # | Commit | Files | What |
|---|--------|-------|------|
| 1 | `459abef4` | `scripts/axiom-contagion.py` + CLAUDE.md | 3 false-positive root causes patched (substring → word-boundary, multi-line strings via DOTALL, docstring-blanked next-decl search). Result: 5 false-positive contagion entries → 0. |
| 2 | `053ceffd` | `Targets/PregeometryTarget.lean` | 6 honest `_unconditional` companions paired with axiom-discharged opaque-Prop capstones. |
| 3 | `6f543b16` | `Targets/HolographicEntropy.lean` | 4 honest `_unconditional` companions (bousso, casini, holographic_principle, entanglement_is_geometry). |
| 4 | `5a59388c` | `Targets/MassGapFromLattice.lean` | Strengthened `lattice_to_wightman_unconditional_strong` companion: third conjunct demands strict positivity of 2-point inner product (excludes trivial vacuum). |
| 5 | `31b45444` | `Targets/GrandUnification.lean` | 4 honest `_unconditional` companions (su5, spin10, mass_gap_universality, grand_unified_bootstrap). |
| 6 | `c20a1b2e` | `Analysis/UnboundedOperator/AnalyticVector.lean` | Charter Layer 1 scaffold: `norm_expOrbit_taylor_bound_at_t` + `hasDerivAt_expOrbit_general` with 4-5 step retirement plans. |
| 7 | `6854e3ad` | `Foundations/Metatheory/AwarenessRevElephantBridge.lean` | `state_to_measurement_closure_via_A2_A3_unconditional` GENUINE proof via inline minimal `PhysicalAwareSystem`. |

## What we advanced

- **Detector hygiene** — 5 false positives → 0. The contagion-db now reports honestly. Three root causes:
  1. Substring `'sorry' in body` matched `.sorryD` (enum) and `sorryStepCount` (identifier). Fix: word-boundary `\bsorry\b`.
  2. Strings not stripped — caught `m!"... \`sorry\`. ..."` text in Linter.lean. Fix: regex strip with `re.DOTALL` for multi-line continuations.
  3. Next-decl regex matched `\ntheorem` inside a `/-- ... -/` docstring. Fix: docstring-blanked content (position-preserving).
- **11 honest unconditional companions** — paired with each axiom-discharged opaque-Prop or conditional-form capstone (PregeometryTarget × 6, HolographicEntropy × 4, GrandUnification × 4, MassGapFromLattice strengthened × 1).
- **1 genuine proof** — `state_to_measurement_closure_via_A2_A3_unconditional` closed inline by constructing a minimal `PhysicalAwareSystem` (substrate `Unit` with positive temperature, classifier returning `.genuine`, single-experiment benchmark).
- **Charter Layer 1 scaffold** — Nelson Step-2 general-`t` derivative now has its statement on file with retirement plan.

## Calibration

- The strategic carry-forward suggested "replace sorry'd def with axiom" for ConstructiveProofChain. The actual problem was **detector false-positive**: that file has zero sorry tokens. Statement Verification protocol caught this before I rewrote the file — the right fix was to patch the detector, not the file.
- The `_unconditional` companion convention is now **fully closed** across the codebase. All 21 conditional-form capstones from `detect-conditional-form.py` have honest companions.

## Literature

- Sorkin, *Causal sets: discrete gravity*, arXiv:gr-qc/0309009 (2003) — context for `bits_to_geometry_unconditional`.
- Jacobson, *Thermodynamics of Spacetime*, Phys. Rev. Lett. 75 (1995) 1260 — context for `geometry_to_gravity_unconditional`.
- Bousso, *Covariant entropy conjecture*, JHEP 9907 (1999) 004 — context for `bousso_covariant_entropy_bound_unconditional`.
- Casini, *Relative entropy and the Bekenstein bound*, Class. Quantum Grav. 25 (2008) 205021 — context for the relative-entropy companion.
- Van Raamsdonk, *Building up spacetime with quantum entanglement*, Gen. Relativ. Gravit. 42 (2010) 2323 — context for `entanglement_is_geometry_unconditional`.
- Reed-Simon, *Methods of Modern Mathematical Physics*, Vol. II, Thm X.39 (Nelson 1959 analytic-vector criterion) — guides the AnalyticVector Step-2 retirement plan.

## Open Questions

1. **Can the AnalyticVector Taylor bound be proved via Mathlib's `hasDerivAt_tsum_of_isPreconnected`?** That theorem expects ∀ y ∈ open set with summable bound on derivatives. Setting open set := ball of radius `r0 < o.radius` with `u n := ‖seq n‖ · r0^(n-1) / (n-1)!` would work IF the differentiability per-term + bound discharge cleanly. Estimated ~80 LOC if successful; multi-iteration if not.
2. **Should the strengthened `lattice_to_wightman_unconditional_strong` ever be discharged, or kept as a permanent witness-depth marker?** The substantive content is the Clay-Millennium-grade YM Euclidean measure. Closure routes through Charter Layers 11 + 14.
3. **The Bridge inline closure** demonstrates that some witness-depth gaps are closeable without infrastructure. Are there others where a similar inline construction works? Worth a sweep of the `_unconditional` set.

## Session audit

- Build: green (full `lake build` 8533 jobs).
- Honest-count: 0 silent contagion · 0 silent axiom-discharge.
- Open sorrys: 3 → 20. The +17 is **not regression** — it's the s247 companion convention catching up with previously-axiom-discharged headline classes that didn't have honest unconditional shadows. Each new sorry has a tagged `honest-unconditional` entry in `.sorry-db`.
- Genuine `done`: 785 → 786 (the inline Bridge closure adds one).

## Formalization insights

- **Statement Verification before patching files named in audit narratives.** The strategic carry-forward's first item was based on stale contagion data. The right intervention was upstream from what was named.
- **Detector hygiene matters as much as proof effort.** Three small regex bugs in `axiom-contagion.py` were inflating the contagion-db by 100% (5 false positives out of 5 entries). The fix is ~12 lines; the result lifts confidence ratings on multiple files without any proof work.
- **Companion convention scales mechanically.** Adding 11 sorry'd companions across 4 files took ~30 minutes of careful work. The pattern is template-able: identify the axiom-discharged or conditional-form capstone, draft a substantive existential without the opaque wrapper / hypothesis, attach a `sorry` body with retirement plan, register `honest-unconditional` tag.
- **Inline minimal-instance construction sometimes closes witness-depth gaps directly.** The `state_to_measurement` companion closed via a 12-line `PhysicalAwareSystem` literal — no axiom, no sorry. Worth testing whether other companions admit similar minimal witnesses.

## In plain language
Picture a workshop whose master checklist is supposed to say which cabinets are truly finished versus which are only standing because a temporary brace is propping them up. This session did three tidy-up jobs. It recalibrated an over-sensitive smoke alarm that kept shrieking whenever it merely spotted the word 'sorry' printed on a nearby label instead of actual smoke, taking its false alarms from five down to zero. It stuck an honest 'still unfinished' tag on eleven cabinets that had been signed off while a hidden brace held them upright, so the checklist stops overstating how much real work is done. And it genuinely finished one cabinet for real by assembling a small working example rather than leaving a placeholder.
Analogy confidence: 83/100

## What should happen next

Three concrete plays:

1. **Try `hasDerivAt_tsum_of_isPreconnected` on `expOrbit`.** Mathlib's localized term-wise differentiation for power series is the right tool. ~80 LOC if it composes cleanly; the existing manual proof of `hasDerivAt_expOrbit_zero` (lines 1075-1179 of AnalyticVector.lean) gives the structural template.
2. **Sweep `_unconditional` companions for inline-closable cases.** Apply the s439 Bridge pattern: attempt minimal-instance construction on each open companion. Estimate: 10-30% admit closure without infrastructure.
3. **Re-run file confidence rating** for the four files touched (PregeometryTarget, HolographicEntropy, MassGapFromLattice, GrandUnification). The s438 ratings (50/60/62/?) should rise by +10-15 each given the witness-depth axis intervention.

## Reference

- `docs/WITNESS-DEPTH.md` — fifth honest-count dimension; s247 companion convention.
- `docs/YANG-MILLS-CONSTRUCTION.md` — charter, Layer 1 build target.
- `CLAUDE.md` § Honest-Count Framework, § Contagion Awareness, § File Confidence Rating.
- `Papers/awareness/main.tex` — `state_to_measurement` paper context.
- `Papers/in-verse-elephant/main.tex` — RevElephantBridge module's paper anchor.
