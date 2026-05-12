# File Confidence Re-Rating: Session 448

**Audit date:** 2026-05-11
**Baseline:** s438 (2026-05-08, 10 sessions ago)
**Files re-rated:** 4 (the s438 bottom-4 within `PhysProof/Targets/`)
**Protocol:** s438 8-axis rubric, ±2 tolerance, integrity-conservative default, anchor-then-fan-out calibration.

## Summary table

| File | s438 | s448 | Δ | Direction |
|---|---:|---:|---:|---|
| `PhysProof/Targets/ConstructiveProofChain.lean` | 32 | 70 | **+38** | major up (detector-fix correction) |
| `PhysProof/Targets/PregeometryTarget.lean` | 50 | 65 | **+15** | up (named intervention completed) |
| `PhysProof/Targets/HolographicEntropy.lean` | 60 | 72 | **+12** | up (named intervention completed) |
| `PhysProof/Targets/MassGapFromLattice.lean` | 62 | 64 | **+2** | marginal up (witness-depth improved at +1 sorry cost) |

Average delta: **+16.75 / file**. Bottom-of-Targets band lifted from 32-62 to 64-72.

---

## 1. `PhysProof/Targets/ConstructiveProofChain.lean` — 32 → 70 (+38)

**s438 dragging axis:** `contagion` — claimed kernel-level poisoning via 13 sorry'd-def imports producing 17 downstream poisoned declarations.

**s438 named intervention:** Re-run detector after suspected false-positive correction.

**What changed:**

- Session 439 rewrote `scripts/axiom-contagion.py` with word-boundary `\bsorry\b` matching, comment + string-literal stripping, and docstring-blanked next-decl boundary search. This eliminated substring false positives from identifiers like `sorryStepCount`, enum values like `.sorryD`, error-message strings, and docstrings containing `\ntheorem `.
- `.contagion-db` now shows `total_downstream_poisoned: 0`, `chains: []`, and `lattice_to_wightman` milestone severity = `clean`. The 17-downstream-poisoning claim that floored s438's score has been retired.
- The file itself is unchanged: 10 theorems all closing via `rfl` or `decide` on literal record data, 12 `assert_no_sorry` guards (per the audit pass).

**Axis-level deltas vs s438:**

| Axis | s438 → s448 |
|---|---|
| honest_count | genuine 8 → 10 (count refinement; structure unchanged) |
| open_sorrys | 0 → 0 (unchanged) |
| axioms | [] → [] (unchanged) |
| statement_integrity | pass → pass |
| **contagion** | **poisoned (CRITICAL, 17 downstream) → clean** |
| physical_realism | pass → pass |
| witness_depth | full-architectural → full-architectural (unchanged; declared-only for imported physics is intentional) |
| documentation | pass → pass |

**Why not higher:** Kept under 75 because the file's value is metadata-organizational rather than proof-load-bearing. It encodes the proof DAG as machine-readable data and is itself honest, but it does not do the underlying mathematical work it catalogues.

**Honesty note on the +38 jump:** This is a detector-error correction, not a code-change improvement. The s438 score was floored by a false positive; the underlying file has not been deliberately upgraded. The justification text in `.file-confidence.json` makes this explicit.

---

## 2. `PhysProof/Targets/PregeometryTarget.lean` — 50 → 65 (+15)

**s438 dragging axis:** `witness_depth` — six axiom-discharged opaque-Prop capstones with no `_unconditional` companions; stub witness throughout.

**s438 named intervention:** Add `_unconditional` companions per s247 convention.

**What changed:**

- Session 439 added all six honest `_unconditional` companions: `bits_to_geometry_unconditional`, `geometry_to_gravity_unconditional`, `gravity_to_matter_unconditional`, `the_bootstrap_unconditional`, `universe_bit_count_bound_unconditional`, `pregeometry_thesis_unconditional`.
- Session 440 closed all six at floor witness level (Unit carriers, zero bilinear forms, R=E=G=1 numeric witnesses, dim=4 stub manifolds).
- All six entries appear in `.sorry-db` with `status: done`, `tags: ['honest-unconditional']`.
- 12 `assert_no_sorry` guards now cover the file (was 6).

**Axis-level deltas vs s438:**

| Axis | s438 → s448 |
|---|---|
| honest_count | genuine 0 / axiom_discharged 6 → genuine 6 / axiom_discharged 6 |
| **open_sorrys** | **6 (companion missing) → 0 (all 6 closed)** |
| axioms | 6 × L4 → 6 × L4 (unchanged) |
| statement_integrity | finding → pass (companions distinguish structural-shape from substantive content) |
| contagion | clean → clean |
| physical_realism | finding → partial (companions witness structural shape at floor) |
| **witness_depth** | **stub → declared-only with companions** |
| documentation | pass → pass |

**Why not higher:** The companions close the existential SHAPE at floor witnesses (Unit, zero, 1), not the substantive Sorkin/Jacobson/LCQFT mathematics. The genuine content remains parked in six L4 opaque-Prop axioms with Charter Layer 7+ retirement plans. Pattern is the canonical s247 expression: companion structurally closes + headline carries the named axiom.

---

## 3. `PhysProof/Targets/HolographicEntropy.lean` — 60 → 72 (+12)

**s438 dragging axis:** `witness_depth` — four axiom-discharged opaque-Prop capstones with no `_unconditional` companions.

**s438 named intervention:** Add `_unconditional` companions per s247 convention.

**What changed:**

- Session 439 added four honest companions: `bousso_covariant_entropy_bound_unconditional`, `casini_bekenstein_from_relative_entropy_unconditional`, `holographic_principle_unconditional`, `entanglement_is_geometry_unconditional`.
- Session 440 closed all four at structural-shape witness level.
- The pre-existing 2 genuine RT lemmas (`ryuTakayanagi_nonneg`, `rt_subadditivity`) — real real-analysis proofs over the RT formula — are unchanged.
- The Bousso companion is particularly nice: closes by `le_refl` on the RT formula identity, openly admitting it witnesses `S = A/(4G) ≤ A/(4G)` rather than the genuine light-sheet inequality.

**Axis-level deltas vs s438:**

| Axis | s438 → s448 |
|---|---|
| honest_count | genuine 2 / axiom_discharged 4 → genuine 6 / axiom_discharged 4 |
| **open_sorrys** | **4 (companion missing) → 0 (all 4 closed)** |
| axioms | 4 × L4 → 4 × L4 (unchanged) |
| statement_integrity | finding → pass |
| contagion | clean → clean |
| physical_realism | finding → partial |
| **witness_depth** | **declared-only → declared-only with companions** |
| documentation | pass → pass |

**Why above PregeometryTarget (72 vs 65):** This file carries 2 substantively honest RT real-analysis lemmas (non-negativity and subadditivity via `div_le_div_of_nonneg_right`) ON TOP of the four axiom-discharged + closed-companion pattern. PregeometryTarget is six-axiom-discharged with no comparable real-analysis content.

---

## 4. `PhysProof/Targets/MassGapFromLattice.lean` — 62 → 64 (+2)

**s438 dragging axis:** `witness_depth` — the existing `lattice_to_wightman_unconditional` (s250, done) uses `ymOSTheory` trivial-vacuum, structurally closing the existential but unable to witness genuine non-Gaussian Yang-Mills content.

**s438 named intervention:** Witness-depth strengthening — explicitly state the missing positivity conjunct that the trivial vacuum cannot discharge.

**What changed:**

- Session 439 added `lattice_to_wightman_unconditional_strong` (line 1542). The theorem adds a third conjunct on top of the original: `(∃ alpha f, 0 < (inner φf φf).re)` — the 2-point positivity that excludes the trivial-vacuum placeholder.
- The strong companion is `status: open` in `.sorry-db`, tagged `honest-unconditional`, difficulty `very-hard`.
- It appears in `.kernel-sorry-db.poisoned_full` (5 total: 3 paper-§8 permanent admissions, 1 it-from-bit unconditional, 1 lattice strong). Properly classified as kernel-level.
- The named closure path is explicit: Källén-Lehmann spectral representation + genuine YM Euclidean measure → 2-point function carries spectral data → inner product strictly positive for any nonzero Schwartz `f`. Charter Layer 11 (OS reconstruction) + Layer 14 (block-spin / Balaban UV stability).

**Axis-level deltas vs s438:**

| Axis | s438 → s448 |
|---|---|
| honest_count | genuine 12 / specified 2 / axiom_discharged 1 → genuine 13 / specified 2 / axiom_discharged 1 |
| **open_sorrys** | **23 (legacy count) → 1 (lattice_to_wightman_unconditional_strong only)** |
| axioms | [transferMatrix_contraction_axiom @ L2] → unchanged |
| statement_integrity | pass → pass (strong-companion docstring explicitly frames trivial-vacuum-vs-genuine distinction) |
| contagion | clean at .contagion-db, transitive at L²-sorry → clean at .contagion-db; 1 entry in .kernel-sorry-db tracking the new sorry |
| physical_realism | pass → pass (the new conjunct ADDS the type-level positivity check) |
| **witness_depth** | **declared-only at trivial vacuum → improved (strong companion captures the deficit explicitly)** |
| documentation | pass → pass |

**The s438 "23 done sorries" figure** was a stale count from the legacy sorry classification; the file currently has 1 open sorry (the new strong companion). All others tracked as `status: done` per `.sorry-db`.

**Why only +2:** The witness-depth improvement is genuine and well-classified, but it costs +1 open sorry + 1 kernel-poisoning entry. The accounting is honest — we converted a hidden deficit into a tracked, named, very-hard sorry with a Charter retirement plan. Capped at 64 because `lattice_massGap_uniform` (the other conditional-form capstone) still uses the spec-pattern without a strengthened companion.

---

## Surprising findings

1. **s439 contagion fix is the largest delta on the board.** Single detector-hygiene patch lifted one file +38 points. Suggests other s438 "bottom" entries should be checked for similar substring false positives — particularly any file whose dragging axis is contagion. Recommend a sweep through the s438 bottom 20 for contagion-scored files.

2. **The s247 companion convention is mechanically tractable at scale.** Sessions 439-440 added and closed 10 companions across two files in two sessions. Per CLAUDE.md § File Confidence Rating, this lever is documented as "the cheapest mechanical win (~30 LOC, +10-15 confidence per file, no proof effort)." Confirmed empirically: PregeometryTarget +15, HolographicEntropy +12, both via this lever.

3. **The strong-companion pattern (MassGapFromLattice) is the next-tier intervention.** Where the s247 companion captures structural shape, the strong-companion captures substantive content that the existing companion's witness floor cannot reach. Net cost: +1 tracked open sorry. Net benefit: explicit witness-depth honesty + named closure path. This is the right pattern for files where a "done" companion is structurally weaker than the headline claim suggests.

4. **`MassGapFromLattice.lean` is now the only file in the re-rated set with an open sorry.** All three other files are at 0 open sorrys. The remaining +2 ceiling on MassGapFromLattice is bounded by the still-unaddressed `lattice_massGap_uniform` conditional-form capstone.

---

## Recommended next-session interventions (remaining low-confidence files)

The s438 bottom 5 ordered post-s448:

| File | s438 | s448 | Status |
|---|---:|---:|---|
| `PhysProof/Geometry/FiberBundle/Curvature.lean` | 58 | (not re-rated) | new bottom; check for similar contagion false positive |
| `PhysProof/Geometry/FiberBundle/Connection.lean` | 64 | (not re-rated) | adjacent file; likely same pattern |
| `PhysProof/Foundations/Metatheory/SheafOfSorries.lean` | 65 | (not re-rated) | five-axiom skeleton; intentionally low-witness research direction (paper §6 disclaimer) |
| `PhysProof/Physics/QFT/Axioms/LCQFT.lean` | 65 | (not re-rated) | LCQFT functor scaffolding |
| `PhysProof/Physics/QFT/Constructive/LatticeLimit.lean` | 65 | (not re-rated) | constructive QFT layer |

**Suggested order:**

1. **Re-rate `Curvature.lean` and `Connection.lean`** — these may also have stale contagion scores given the s439 detector fix. Low effort, possibly high yield.
2. **Apply the s247 lever to `LCQFT.lean` and `LatticeLimit.lean`** — if those files have capstones missing companions, add them per the PregeometryTarget / HolographicEntropy template. Estimated +10-15 each.
3. **Leave `SheafOfSorries.lean` at 65** — the five-axiom skeleton is intentional per the paper §6 disclaimer. The score correctly reflects the research-direction status. Re-rate only if/when Tier 4 Čech-cohomology infrastructure lands.

**Frontier-staleness note:** Per CLAUDE.md § Re-rate cadence, the s438 audit becomes generally stale at 30 sessions (s468). The current re-rate is opportunistic — triggered by the s438 frontier marker on these four files. A full re-rate is not yet due.
