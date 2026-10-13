# Carrying out "reflect" for M1: records, road and Codex addendum

Date: 2026-10-13. Author: Claude (Opus 5.5), the "M1 route options" thread. That thread is read-only: it writes none of the records below. They are drafts for the integrator thread to review and land. Base: `origin/main` at `c69bc04e4`, after the route study landed in `META/claude-project/m1-route-options-2026-10-12.md`.

**The decision.** Mischa answered **reflect** on 2026-10-13 at 01:20:48 UTC, in the "M1 route options" project thread (message id `cmsg_015RuM3qAodoF2adBMpa1ERuQqB52uEwBQKXFxVSedQj2B`). That answers the route study, whose recommendation reads: "retire U4b-iii and record M1 at the scope actually proved, and open a separate reflection-positivity road for Codex after its limit resets". It approves three things:
1. M1 closes at its proven scope, with U4b-iii retired on the finding.
2. A new road for Osterwalder–Seiler reflection positivity (RP) opens, separate from M1. Stage A runs first, with a stop rule.
3. Stage A goes to Codex after 2026-10-18 04:07 UTC.

It does **not** approve:
- any change to `WilsonLoopExpectation`'s fields;
- a `0 ≤` field anywhere (option (c) of `prop-2026-08-31-001`, which stays rejected);
- Stage B (link reflections), which waits for its own yes after Stage A reports.

## 1. Decision record (integrator, `.proposals.json`)

AUTONOMY v1.6 records an approval given in conversation as an approved proposal. Suggested entry:

- **title:** `M1 (road-2026-08-26-003): retire U4b-iii on the W(5,5) finding, land M1 at proven scope; open a separate reflection-positivity road (Stage A first)`
- **level:** 3; **status:** approved; **resolved_at:** `2026-10-13T01:20:48Z`
- **rationale:** U4b-iii needs `∀ β>0, x, μ≠ν, ∀ I J, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J`. That is false at evidence grade, not kernel grade: `W(5,5) = −β⁷/65536 + O(β⁹)`, and two independent heat baths find it negative at β = 1.5–2.0. Separately, the verify clause is vacuously satisfiable at μ = ν; `wilsonW_self` is kernel-checked in scratch. Evidence: `META/claude-project/m1-route-options-2026-10-12.md` and its `-evidence/` folder.
- **resolution note:** "Mischa: 'reflect' (M1 route options thread, cmsg_015RuM3qAodoF2adBMpa1ERuQqB52uEwBQKXFxVSedQj2B). Stage B and any WilsonLoopExpectation change are NOT approved."

## 2. Edits to `road-2026-08-26-003` (integrator, `.roads.json`, hand edit)

`scripts/road.py` has no supersede command, so these are hand edits. The study's conditions are that `target_claim` stays **verbatim** and that the status change, scope note and annotations land **in one edit**.

**U4b-iii-instance-with-restriction:** set `"status": "superseded"` and append to `notes`:

> SUPERSEDED 2026-10-13 on a statement finding, with Mischa's decision "reflect"; see `META/claude-project/m1-route-options-2026-10-12.md`. The instance this unit asks for cannot exist on the side-4 torus. It needs 0 < W(I,J) for all I, J, β > 0 and μ ≠ ν, but W(5,5) = −β⁷/65536 + O(β⁹), and heat baths are negative at β = 1.5–2.0. That evidence is an exact gluing calculation plus Monte Carlo and is NOT kernel-checked. The verify clause is also met vacuously at μ = ν, where wilsonW ≡ 1 (`wilsonW_self`, kernel-checked in scratch; it lands as road-RP unit U0 with the degenerate instance only as an `example`). WilsonLoopExpectation reads as an infinite-volume interface, because stringTension is an n → ∞ limit. It has no instance and none is scheduled. Not retired: the mathematics of positivity on a finite box, which moves to road-2026-10-13-001.

**U4-plaquette-expectation:** append to `notes`:

> ANNOTATION 2026-10-13: this unit's verify clause ("the LatticeGaugeTheory assumed-fields structure has a constructed instance") was never met. s888 re-priced that half to U4b, and the U4b-iii finding shows it cannot be met on a finite torus. The landed content is the honest half only.

**U4b-ii-positivity-beta-pos:** append to `notes`:

> ANNOTATION 2026-10-13: the recorded verify clause "0 < wilsonW P β x μ ν I J for β > 0 on the SU(2) anchor" was met only at I = J = 1 with a singleton action (PlaquettePositivity.lean:103). For that action the all-(I,J) form fails (WilsonLoopSelection.lean:153, selection_not_all_rectangle_pos). The full-action unit-plaquette sign came later (WilsonTorusSymmetry.four_plaqExpectation_pos, s953).

**Road level:** set `"status": "landed"` and add a `scope_note` field:

> SCOPE (2026-10-13, decision "reflect"): target_claim is kept verbatim but is met only in part.
> PROVED: the Wilson–Gibbs measure as a constructed probability measure with Z > 0, and |W(I,J)| ≤ 1, for any N and any finite edge set; W(0,0) = 1; strict positivity of every unit-plaquette expectation for β > 0 under the full action for SU(2), d = 4, L = 4 (WilsonTorusSymmetry.four_plaqExpectation_pos); singleton-action plaquette positivity.
> NOT PROVED: positivity for SU(N ≥ 3); any rectangle beyond 1×1 for the full action; any instance of WilsonLoopExpectation. The named consumer "WilsonLoopExpectation instantiated, fields proved" was not met and is unmeetable on a finite torus (U4b-iii).
> Successor road for finite-box positivity: road-2026-10-13-001.

Expect `road.py list` to show `units 7/8` next to `[landed]`. That is correct and visible.

**Optional instead of "landed":** leave the road `active` with no open unit. Mischa's "reflect" includes "close", so "landed" with the scope note is the default here. The critic's objection to it is recorded in the study, §5.

## 3. The new road (integrator, `.roads.json`)

```json
{
  "id": "road-2026-10-13-001",
  "title": "RP: Osterwalder–Seiler reflection positivity for the actual torus Wilson–Gibbs law",
  "target_claim": "For the actual SU(2) Wilson–Gibbs law wilsonGibbs (torusPlaquettes 4 4) β on the periodic side-4, d = 4 torus, prove site reflection positivity — 0 ≤ ∫ F·(F∘θ) for every real β and every bounded measurable real F of the closed half-torus links — and derive for wilsonW, with μ ≠ ν: W(1,1)^(I·J) ≤ W(I,J), hence 0 < W(I,J) for β > 0 on I, J ∈ {0,1,2,4} (Stage A), and 0 ≤ W(I,J) for every real β whenever the extent in the reflected direction is 0, 2 or 4, the other extent arbitrary. Stage B (link reflections, β ≥ 0) would extend the strict box to I, J ≤ 4 and the strips to every reflected extent ≤ 4; it is gated on a separate yes. No claim is made for rectangles wrapped in both directions: W(5,5) < 0 at evidence grade (META/claude-project/m1-route-options-2026-10-12.md).",
  "rung": "integrator to assign per s855 (every object is defined; M1 and M2 carry rung 2)",
  "consumer": "The first reflection-positivity ingredient for the actual wilsonGibbs measure. Candidate consumer: an OS/transfer-matrix construction that can retire the axiom transferMatrix_spectral_square_root_exists (TransferMatrix.lean:582) and the degenerate witness trivialOSKernelDecomposition (:1016). NOT WilsonLoopExpectation, which stays an infinite-volume interface with no instance.",
  "authority": "Mischa, 'reflect', 2026-10-13T01:20:48Z, M1 route options thread (cmsg_015RuM3qAodoF2adBMpa1ERuQqB52uEwBQKXFxVSedQj2B), answering META/claude-project/m1-route-options-2026-10-12.md. Stage A approved; Stage B needs its own yes.",
  "status": "active",
  "non_degeneracy": [
    "Use the constructed wilsonGibbs (torusPlaquettes 4 4) β, not a surrogate measure or an assumed positivity premise.",
    "reflectConfig is not the identity on a concrete configuration; θ fixes the two reflection planes pointwise (decide).",
    "Every strict theorem requires μ ≠ ν and uses β > 0; control: W(1,1) = 0 at β = 0 (wilsonW_haar_zero, RectangleHaarPoint.lean:214).",
    "No named in-tree def of type Constructive.WilsonLoopExpectation built from the μ = ν backtracking case; the vacuous instance appears only as an `example`.",
    "The 0 ≤ strip theorems never feed a 0 ≤ field of WilsonLoopExpectation (option (c) of prop-2026-08-31-001 stays rejected).",
    "Label the (5,5) refutation 'evidence grade, not kernel-checked' wherever it is cited."
  ],
  "ingredients": [
    {"id": "U0-rectangle-audit", "status": "open",
     "what": "Port the scratch probe (evidence folder: agents/degen/degen_rect.lean, 134 lines, standard axioms) as an additive module: forwardLeg_add, loopHolonomy_reverseWalk, wilsonW_self (μ = ν gives W ≡ 1), wilsonW_I_zero, wilsonW_zero_J, wilsonW_one_one_pos (0 < W(1,1) for every μ ≠ ν at β > 0 on the full side-4 SU(2) action). Comment-only amendment of LatticeGaugeTheory.lean:731-733, which still promises an instance from 'road-2026-08-26-003 U4b': cite the U4b-iii finding and call the structure an infinite-volume interface. Fields unchanged.",
     "verify": "bash scripts/lake-build.sh <module>; assert_pure_kernel on each theorem; the degenerate instance only as `example`; no sorry."},
    {"id": "A1-reflection-map", "status": "open",
     "what": "WilsonTorusReflection.lean: suHaar inversion invariance (isHaarMeasure_eq_of_isProbabilityMeasure, Measure.inv.instIsMulLeftInvariant, WilsonTorusGaugeMeasure.suHaar_right_invariant); site reflection θ on Site 4 4 and on oriented Edge 4 4 (reflected ν-links inverted); reflectConfig; MeasurePreserving on configMeasure and on wilsonGibbs (torusPlaquettes 4 4) β for every real β (template WilsonTorusSymmetry.lean:192); loopHolonomy of a reflected path. No positivity claimed. About 350-500 lines.",
     "verify": "lake build + assert_pure_kernel; non-degeneracy controls above."},
    {"id": "A2-site-RP", "status": "open",
     "what": "Classify links into the fixed planes, Λ+ and Λ−; no plaquette mixes Λ+ and Λ−; S = S0 + S+ + S+∘θ; Fubini via measurePreserving_piEquivPiSubtypeProd (Mathlib Constructions/Pi.lean:727); 0 ≤ ∫ F·(F∘θ) dwilsonGibbs for every real β; real Cauchy–Schwarz. About 300-500 lines.",
     "verify": "lake build + assert_pure_kernel; an instance with a non-constant F."},
    {"id": "A3-pairing-identities", "status": "open",
     "what": "Half-rectangle paths and the pairing ∫ f(A_a)·f(A_b)∘θ = W(I, a+b) at a shifted base: trace cyclicity, orientation reversal (normalizedTrace_inv, squareHolonomy_swap), translation invariance via integral_spatialConfig (WilsonTorusSymmetry.lean:219), and U0's I = 0 / J = 0 rows. About 250-450 lines.",
     "verify": "lake build + assert_pure_kernel; the identity checked at a concrete (I,a,b)."},
    {"id": "A4-box-and-strips", "status": "open",
     "what": "W(I,1)² ≤ W(I,2) and W(I,2)² ≤ W(I,4) in both directions, giving W(1,1)^(I·J) ≤ W(I,J) and 0 < W(I,J) on {0,1,2,4}² for β > 0 and μ ≠ ν, and 0 ≤ W(I,J) for every real β when the reflected extent is 0, 2 or 4. About 150-250 lines. STOP after A4: report to Mischa (box covered, size used, whether general even L is feasible) before any Stage B work.",
     "verify": "lake build + assert_pure_kernel; controls: W(1,1) = 0 at β = 0; the strict box theorem fails to elaborate without hβ."},
    {"id": "B1-link-RP", "status": "blocked",
     "what": "GATED on Mischa's yes after A4. Link reflection RP for β ≥ 0 (crossing-link doubling with measurePreserving_prod_div, or axial gauge fixing via integral_siteGauge, WilsonTorusGaugeMeasure.lean:102; PSD of the exp series via integral_tsum), extents 1 and 3: strict box I, J ≤ 4, including the fragile (3,3), and all strips. About 450-800+ lines with no in-tree anchor; Mathlib has no positive-definite-kernel or Schur-product support.",
     "verify": "lake build + assert_pure_kernel."}
  ],
  "kill_rules": [
    "A2 not kernel-checked within 2 sessions after A1: stop and report.",
    "The A3 pairing identity cannot be stated against the existing rectangleLoop/plaqTuple conventions without redefining them: stop and report; do not redefine.",
    "Any unit that would need a 0 ≤ field, a weakened statement or a named degenerate instance to close: stop."
  ]
}
```

**Sizes.** U0 + A1–A4 come to about 1,200–1,850 lines. At the M2 pace (about 850–950 lines per session over s939–944) that is roughly 1.5–2.5 sessions. B1 is unpriced beyond 450–800+ lines.

**Synergy.** Codex's parked draft `WilsonFiniteTorusSign` (item 5 of its prompt) states unit-plaquette sign for SU(2), every d ≥ 2 and L ≥ 2. If it lands first, A1–A4 can be stated for general even L instead of 4⁴. The study's critic flagged general L as where most of this road's Yang–Mills value lies. Do that only if it does not delay A4.

## 4. Codex prompt addendum (integrator, `META/claude-project/codex-prompt-2026-10-17.md`)

Insert as item 7 of Part 1, and replace the "the M1 route" clause in the "Not yours unless Mischa assigns them" line, which Mischa has now assigned.

> 7. **Reflection-positivity road (`road-2026-10-13-001`, Stage A; Mischa chose "reflect" on 2026-10-13).** Read `META/claude-project/m1-route-options-2026-10-12.md` first. M1's last unit was retired because all-rectangle positivity on the side-4 torus is false at W(5,5), at evidence grade. Do units U0, A1, A2, A3, A4 in that order, one claim, worktree and fixed-SHA submission each. Start U0 from the scratch probe in `META/claude-project/m1-route-options-2026-10-12-evidence/agents/degen/degen_rect.lean`. Prove; never assume a positivity premise. Every strict theorem needs μ ≠ ν and must use β > 0. The μ = ν vacuous instance appears only as an `example`. Never add a `0 ≤` field to `WilsonLoopExpectation` and never change its fields. Stop after A4 and report what the box covers. B1 (link reflections) is not yours until Mischa says yes. If item 5's general-L sign theorem lands first, state A1–A4 for general even L when it does not delay A4.

For Part 2, add a section "7. Reflection-positivity road" that points to the road entry in `.roads.json` and to §3 of this file for the unit table, sizes and kill rules.
