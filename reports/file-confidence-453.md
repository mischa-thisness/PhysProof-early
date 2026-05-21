# File Confidence Re-Rating: Session 453

**Audit date:** 2026-05-20
**Baseline:** s448 (2026-05-09, 5 sessions ago)
**Files re-rated:** 2 (both s448-bottom-5 entries whose named interventions completed post-rating)
**Protocol:** s438 8-axis rubric, ±2 tolerance, integrity-conservative default, anchored to the s448 post-intervention scores.
**Scope note:** This is a 2-file partial patch. The JSON `session` field stays at 448 — the rating baseline for the other 230 files is unchanged. Only `generated_utc` was bumped.

## Summary table

| File | s448 | s453 | Δ | Direction |
|---|---:|---:|---:|---|
| `PhysProof/Targets/GrandUnification.lean` | 64 | **72** | **+8** | up (companion intervention complete) |
| `PhysProof/Targets/MassGapFromLattice.lean` | 64 | **71** | **+7** | up (witness-depth intervention realized) |

Average delta: **+7.5 / file**. Both files exit the confidence bottom-5.

---

## Why this re-rate was triggered

The s453 confidence-frontier review found the briefing's "Confidence frontier — bottom-5"
section was **stale on 2 of its 5 rows**: it recommended interventions for
`GrandUnification` and `MassGapFromLattice` that source inspection showed were already
done. Per the s448 report's own precedent (an opportunistic re-rate triggered by the
s438 frontier marker), these two files were re-rated rather than waiting for the
30-session cadence (stale at s468).

---

## 1. `PhysProof/Targets/GrandUnification.lean` — 64 → 72 (+8)

**s448 dragging axis:** `statement_integrity` — "4 of 5 capstones conditional-form, none
has `*_unconditional` companion".

**s448 named intervention:** add `_unconditional` companions per the s247 convention.

**What changed:**

- Source inspection at s453 shows all four companions present and closed:
  `grand_unified_proof_su5_unconditional` (line 572),
  `grand_unified_proof_spin10_unconditional` (616),
  `mass_gap_universality_unconditional` (654),
  `grand_unified_bootstrap_unconditional` (707) — each with an `assert_no_sorry`
  guard (lines 745-748).
- The companions close via axiom-discharge against
  `yang_mills_existence_and_mass_gap_unconditional`, bottoming out at the YM L2
  axiom with its named retirement plan.
- The s448 `companion_status: "missing"` was stale — the companions landed in a
  post-rating edit (GrandUnification.lean is in the changed-files-since-s448 set).

**Axis-level deltas vs s448:**

| Axis | s448 → s453 |
|---|---|
| honest_count | axiom_discharged 1 → 5 (the 4 companions) |
| open_sorrys | count 4 → 0; companion_status missing → present |
| axioms | unchanged (`BekensteinVerificationBoundHolds.placeholder` @ L4) |
| **statement_integrity** | **finding → pass** (4 capstones now each companion-paired) |
| contagion | clean (su5/spin10 keep transitive sorry deps — guards correctly skipped) |
| physical_realism | pass → pass |
| witness_depth | declared-only → declared-only (companions discharge to YM L2 axiom) |
| documentation | pass → pass |

**Why 72 and not higher:** The companions are **axiom-discharged**, not sorry-bodied
honest-open — the pure s247 convention wants the latter. And `grand_unified_proof_su5`
/ `grand_unified_proof_spin10` still carry transitive sorry dependencies
(`baez_huerta_commutative`, `stabilizer_le_inclSM_range`). 72 is the conservative
anchor — it matches `HolographicEntropy`'s post-intervention score exactly, and the
two files have comparable profiles (genuine mathematics + companion-paired
axiom-discharged capstones).

---

## 2. `PhysProof/Targets/MassGapFromLattice.lean` — 64 → 71 (+7)

**s448 dragging axis:** `witness_depth` / `open_sorrys` — the s439 strong companion
`lattice_to_wightman_unconditional_strong` was added as an **open** sorry (+1 open
sorry, +1 `.kernel-sorry-db` poisoning entry). The s448 score was explicitly capped
at 64 for this reason.

**s448 named intervention:** close the strong companion (named path: Källén-Lehmann
+ genuine YM Euclidean measure, Charter Layer 11+14).

**What changed:**

- Session 450 closed `lattice_to_wightman_unconditional_strong` via the
  `isNontrivial` → positive-2-point bridge: the third conjunct
  (`∃ α f, 0 < ⟨φ_α(f)Ω, φ_α(f)Ω⟩.re`) follows directly from `qft.isNontrivial`,
  which the OS-reconstruction axiom already produces.
- `assert_no_sorry lattice_to_wightman_unconditional_strong` now in place (line 1666);
  `.sorry-db` shows 0 open sorrys in the file.
- The s439 `.kernel-sorry-db` entry retired when the sorry closed.

**Axis-level deltas vs s448:**

| Axis | s448 → s453 |
|---|---|
| honest_count | genuine 13 → 14 (strong companion closed) |
| **open_sorrys** | **count 1 → 0** (strong companion closed s450) |
| axioms | unchanged (`transferMatrix_contraction_axiom` @ L2) |
| statement_integrity | pass → pass |
| contagion | 1 kernel-sorry entry → clean (entry retired) |
| physical_realism | pass → pass (positivity conjunct now discharged) |
| **witness_depth** | **improved → improved-realized** (conjunct closed, not just stated) |
| documentation | pass → pass |

**Why 71 and not higher:** `lattice_massGap_uniform` — the other capstone — is still
conditional-form-as-spec without a strengthened companion. This is *honest* (it is
the Millennium-Prize statement), but it is the remaining ceiling on the file.

---

## Post-re-rate confidence frontier

Bands unchanged at the count level: **0 red · 28 amber · 204 green**. The two re-rated
files moved up *within* the amber band (64 → 72, 64 → 71), exiting the bottom-5.

New bottom-5:

| File | Score | Dragging axis | Status |
|---|---:|---|---|
| `Geometry/FiberBundle/Curvature.lean` | 58 | physical_realism / witness_depth | placeholder-geometry frontier — **s453 attack target** |
| `Geometry/FiberBundle/Connection.lean` | 64 | physical_realism / witness_depth | placeholder-geometry frontier |
| `Physics/QFT/Renormalization/EpsteinGlaser.lean` | 65 | statement_integrity | distribution-extension at wrong type-level |
| `Physics/QFT/Axioms/LCQFT.lean` | 65 | statement_integrity / physical_realism | SpacelikeSeparated weakened to range-disjointness |
| `Physics/QFT/Constructive/LatticeLimit.lean` | 65 | statement_integrity | trivial proof from a Millennium-Prize hypothesis |

`Curvature.lean` and `Connection.lean` are the genuine frontier — placeholder
differential-geometry framework, not a stale-rating artefact. They require in-house
construction of the smooth-manifold / exterior-derivative stack (Charter-layer), not
a companion-convention patch.
