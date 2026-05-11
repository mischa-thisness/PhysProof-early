# §6 Module Path Verification (GUP)

**Purpose:** pin the actual Lean module paths and theorem names for the §6
capstones of `Papers/gup/CHAPTER-PLAN.md`. Companion to the YM pre-drafting
audit `Papers/yang-mills/predrafting/02-module-paths.md`; same methodology.

**Method:** direct `grep` of `^theorem|^def|^axiom` declarations in
`PhysProof/Physics/GUT/*.lean` and `PhysProof/Targets/GrandUnification.lean`
+ cross-reference with `.sorry-db` (last `make scan` 2026-05-10T17:15:01) +
inspection of `assert_no_sorry` guards in source.

**Authoritative sources consulted:**

- `.sorry-db` — `mass_gap_universality_unconditional`, `grand_unified_bootstrap_unconditional`, and the SU(5)/Spin(10) `_unconditional` + conditional-form pairs
- `PhysProof/Targets/GrandUnification.lean` (750 lines)
- `PhysProof/Physics/GUT/AnomalyCancellation.lean` (~290 lines)
- `Papers/gup/CHAPTER-PLAN.md` §6 spec (insight `§6_count_is_5`)

---

## Pinned capstone paths

For each §6 capstone, we list the actual headline (with `_unconditional`
companion where it exists) and the `.sorry-db` status. **All four
`_unconditional` companions are `status=done`, `proof_kind=genuine`, tagged
`honest-unconditional`. Of the 6 capstones, only `grand_unified_proof_su5`
and `grand_unified_proof_spin10` are present in `.sorry-db` (both tagged
`phase9, gut, milestone, capstone`); `anomaly_cancels_su5`, `suEquiv`,
`mass_gap_universality`, and `grand_unified_bootstrap` are absent from
`.sorry-db` because their bodies contain no `sorry` tokens — classifier
treats absence as `genuine`.**

| # | Topic | Module path (actual) | Headline theorem | Companion | Status | Proof-kind | Notes |
|---|---|---|---|---|---|---|---|
| 6.1 | Anomaly cancellation (algebraic) | `PhysProof/Physics/GUT/AnomalyCancellation.lean` | `anomaly_cancels_su5` (line 199) | none — already unconditional | not in `.sorry-db` (= no sorry tokens; body `simp [...]`) | `genuine` (by absence) | Body `A(5̄) + A(10) = 0` via `simp [anomaly_antifundamental, anomaly_antisymmetric]`. Alternate form `anomaly_cancels_su5'` (line 205) closes `(-1) + 1 = 0` by `norm_num`. Plus `gravitational_anomaly_cancels` (line 235), `gravitational_anomaly_cancels'` (line 246), `anomaly_cancels_spin10_spinor` (line 282), `three_gen_fermion_count` (line 290). |
| 6.2 | `suEquiv` bridge (PhysProof ↔ Mathlib SU(n)) | `PhysProof/Targets/GrandUnification.lean` | `def suEquiv` (line 127); supporting: `suEquiv_continuous` (144), `suEquiv_symm_continuous` (148), `def suHomeomorph` (153), `suEquiv_one` (160) | none — `def` + supporting lemmas, no `_unconditional` companion convention applies | not in `.sorry-db` (= no sorry tokens) | `genuine` (by absence) | `SpecialUnitaryGroup n ≃* ↥(Matrix.specialUnitaryGroup (Fin n) ℂ)` constructed explicitly via `mul_eq_one_comm`. Drives the `instCompactSimpleLieGroupSU_mathlib` transfer instance at line 171 + the `instCompactSimpleSU3` / `instCompactSimpleSU5` specializations (lines 277, 283). |
| 6.3 | SU(5) Georgi-Glashow capstone | `PhysProof/Targets/GrandUnification.lean` | `grand_unified_proof_su5` (line 321) | `grand_unified_proof_su5_unconditional` (line 572) | `done` / `done` | `genuine` (`.sorry-db` reports the conditional-form variant as `genuine` despite the spec saying `specified` — see anomalies §1) / `genuine` | Companion tagged `honest-unconditional`. Discharge: `yang_mills_existence_and_mass_gap_unconditional SU5 ...` at line 595. `assert_no_sorry` SKIPPED for the conditional-form variant (line 744: depends on `inclSM_range_eq_stabilizer → stabilizer_le_inclSM_range` sorry'd via `hsb` propagation); ACTIVE for the unconditional companion (line 747). |
| 6.4 | Spin(10) Baez-Huerta capstone | `PhysProof/Targets/GrandUnification.lean` | `grand_unified_proof_spin10` (line 387) | `grand_unified_proof_spin10_unconditional` (line 616) | `done` / `done` | `genuine` (same `genuine`-vs-`specified` discrepancy as 6.3) / `genuine` | Companion tagged `honest-unconditional`. Discharge: `yang_mills_existence_and_mass_gap_unconditional Spin10 ...` at line 635. `assert_no_sorry` SKIPPED for the conditional-form variant (line 743: depends on `baez_huerta_commutative` sorry'd); ACTIVE for the unconditional companion (line 746). |
| 6.5 | Mass-gap universality | `PhysProof/Targets/GrandUnification.lean` | `mass_gap_universality` (line 437) | `mass_gap_universality_unconditional` (line 654) | not in `.sorry-db` (body closes via `intro h_universal; exact ⟨h_universal _, …⟩`) / `done` | `genuine` (by absence) / `genuine` | Companion tagged `honest-unconditional`. Discharges three mass-gap conjuncts (QCD, SU(5), Spin(10)) by instantiating `yang_mills_existence_and_mass_gap_unconditional` at each group (lines 678 / 683 / 688). |
| 6.6 | Grand unified bootstrap | `PhysProof/Targets/GrandUnification.lean` | `grand_unified_bootstrap` (line 509) | `grand_unified_bootstrap_unconditional` (line 707) | not in `.sorry-db` (body fully closes; uses `BekensteinVerificationBoundHolds.placeholder` axiom at line 506-507) / `done` | `genuine` (by absence) / `genuine` | Companion tagged `honest-unconditional`. Discharge: `yang_mills_existence_and_mass_gap_unconditional` at SU(3) (line 723) for QCD-confinement conjunct. The Bekenstein axiom remains in the conditional-form variant; CHAPTER-PLAN classifies it as `axiom-discharged` (which `.sorry-db` does not reflect because the file has no `sorry` token at that decl). `assert_no_sorry` ACTIVE on the unconditional companion (line 745). |

### Headline composition (worth referencing in §3 closer or §6 intro)

The four `_unconditional` companions land in **session 440** (per CHAPTER-PLAN
§6 spec); each discharges its YM mass-gap conjunct(s) via
`yang_mills_existence_and_mass_gap_unconditional` (the YM headline pinned in
`Papers/yang-mills/predrafting/02-module-paths.md` bonus row, at
`PhysProof/Targets/YangMillsMassGap.lean:387`). The Clay-axiom inheritance is
made syntactically visible.

---

## Discrepancies vs CHAPTER-PLAN.md §6 spec

CHAPTER-PLAN §6 lists six rows: `anomaly_cancels_su5`, `suEquiv`, the four
`_unconditional` companions. **Five of six pinned paths match the
CHAPTER-PLAN guesses verbatim** (`Physics/GUT/AnomalyCancellation.lean` + 5×
`Targets/GrandUnification.lean`). This is in sharp contrast to YM's audit
where 9/9 paths were wrong; the GUP chapter plan was written *after*
codebase stabilization and its module paths are accurate.

| # | Topic | CHAPTER-PLAN guess | Actual path | Match? |
|---|---|---|---|---|
| 6.1 | Anomaly cancellation | `PhysProof/Physics/GUT/AnomalyCancellation.lean` | same | ✅ |
| 6.2 | `suEquiv` bridge | `PhysProof/Targets/GrandUnification.lean` | same | ✅ |
| 6.3 | SU(5) capstone | `PhysProof/Targets/GrandUnification.lean` | same | ✅ |
| 6.4 | Spin(10) capstone | `PhysProof/Targets/GrandUnification.lean` | same | ✅ |
| 6.5 | Mass-gap universality | `PhysProof/Targets/GrandUnification.lean` | same | ✅ |
| 6.6 | Grand unified bootstrap | `PhysProof/Targets/GrandUnification.lean` | same | ✅ |

---

## Capstone count update

**Confirmed: 5** as advertised by CHAPTER-PLAN insight `§6_count_is_5`.

| # | CHAPTER-PLAN §6.x | Pinned headline | Companion (s440) | Count |
|---|---|---|---|---|
| 1 | 6.1 anomaly cancellation | `anomaly_cancels_su5` | (already unconditional — no companion) | 1 algebraic |
| 2 | 6.2 `suEquiv` | `def suEquiv` | (def + supporting lemmas, no `_unconditional` convention) | scaffolding (not counted) |
| 3 | 6.3 SU(5) | `grand_unified_proof_su5_unconditional` | (this IS the companion) | 1 `_unconditional` |
| 4 | 6.4 Spin(10) | `grand_unified_proof_spin10_unconditional` | (this IS the companion) | 1 `_unconditional` |
| 5 | 6.5 universality | `mass_gap_universality_unconditional` | (this IS the companion) | 1 `_unconditional` |
| 6 | 6.6 bootstrap | `grand_unified_bootstrap_unconditional` | (this IS the companion) | 1 `_unconditional` |

= **4 `_unconditional` companions + 1 fully-discharged algebraic capstone = 5
total sorry-free capstones**, matching CHAPTER-PLAN's "5 sorry-free
unconditional companions" framing (with the §6.2 `suEquiv` bridge treated
as scaffolding rather than a capstone proper).

`suEquiv` is correctly counted as **infrastructure**, not as a capstone:
it is a `def` + 4 supporting lemmas (`suEquiv_continuous`,
`suEquiv_symm_continuous`, `def suHomeomorph`, `suEquiv_one`) that
underwrites the `instCompactSimpleLieGroupSU_mathlib` instance transfer.

---

## Anomalies / flags

1. **`.sorry-db` `proof_kind=genuine` for `grand_unified_proof_su5` and
   `grand_unified_proof_spin10` disagrees with CHAPTER-PLAN's implied
   `specified` classification.** The CHAPTER-PLAN §6 spec describes these
   as conditional-form (taking YM mass gap as a hypothesis and projecting
   into the conclusion) — which is the textbook detector-1 trigger for
   `specified`. Yet `.sorry-db` records both as `proof_kind=genuine`. This
   either indicates: (a) the conditional-form detector failed to flag them
   (sessions 247–273 silent-finding pattern, would warrant a `make
   conditional-form` re-run), or (b) the additional algebraic content
   (anomaly-cancellation, embedding injectivity, gauge-boson count) lifts
   the body past the detector's tuple-projection threshold. **Recommend
   running `python3 scripts/detect-conditional-form.py` against these two
   names before drafting §4 (classifier verdicts).** If they re-classify
   as `specified`, the §4 GUP-specific classifier-verdict table needs the
   adjustment.

2. **`mass_gap_universality` and `grand_unified_bootstrap` are absent from
   `.sorry-db` despite being conditional-form / axiom-discharged in
   structure.** The detector cannot see a theorem whose body contains no
   `sorry` token. Both bodies fully close (universality via `intro` +
   `exact`; bootstrap via `refine` + `BekensteinVerificationBoundHolds.placeholder`).
   `.sorry-db` absence is the expected behavior — these surface only via
   `make conditional-form` / `make axiom-discharge` runs. The
   `_unconditional` companions are the load-bearing honest variants.

3. **`assert_no_sorry` SKIPPED for the two conditional-form SU(5)/Spin(10)
   capstones, ACTIVE for all four `_unconditional` companions** (lines
   743–748). Skips are honestly annotated with the named upstream sorry
   dependency: `grand_unified_proof_spin10` depends on
   `baez_huerta_commutative` (sorry'd); `grand_unified_proof_su5` depends
   on `inclSM_range_eq_stabilizer → stabilizer_le_inclSM_range` (sorry'd)
   via `hsb` hypothesis propagation. The four `_unconditional` companions
   compile clean.

4. **`anomaly_cancels_su5` has an alternate explicit-arithmetic form
   `anomaly_cancels_su5'`** (line 205, body `norm_num`). The CHAPTER-PLAN
   §6.1 should cite the primary form (line 199) which threads through the
   `AnomalyCoefficient` algebra; the `'` variant is scaffolding for
   readability.

5. **Bekenstein axiom inheritance in §6.6.** The conditional-form
   `grand_unified_bootstrap` depends on the L4 placeholder
   `BekensteinVerificationBoundHolds.placeholder` (lines 506–507). The
   `_unconditional` companion at line 707 discharges this via the same
   axiom (line 728's `BekensteinVerificationBoundHolds.placeholder` in the
   tuple). **§6.6's honest framing must surface this: the bootstrap is
   sorry-free but axiom-discharged against an L4 placeholder; closure
   requires retiring that axiom (CHAPTER-PLAN §7 Part A row 10:
   `BekensteinVerificationBoundHolds.placeholder` @
   `Targets/GrandUnification.lean:506`).**

6. **`suEquiv` and the `instCompactSimpleLieGroupSU_mathlib` instance
   transfer rely on `noSmallSubgroups` upstream (per file docstring at
   lines 164–169: "All fields except `noSmallSubgroups` are fully proved
   in CompactSimple.lean").** §6.2 should mention this is the bridge that
   surfaces the `noSmallSubgroups` blocker from CHAPTER-PLAN §7 Part B row
   3 (Gleason-Yamabe fragment, ~5 sessions).

7. **No `lattice-YM-existence`-style composition issue here** (unlike YM
   §6.1). Each of the four `_unconditional` companions is a single named
   theorem.

8. **`.sorry-db` reports `grand_unified_proof_su5`/`grand_unified_proof_spin10`
   with tag `phase9, gut, milestone, capstone`** but does NOT carry
   `honest-unconditional` (correctly — the conditional-form variants are
   reduction lemmas, not unconditional). The four `_unconditional`
   variants carry exactly `[honest-unconditional]` (single-tag) — leaner
   than YM's `[capstone, honest-unconditional, millennium-prize]` tag
   triples. **Recommend backfilling `gut, capstone` tags onto the four
   `_unconditional` companions** for tag-set consistency with YM's
   companion roster, before §4 cites the tag set as the operational
   definition of "GUP capstone".

---

## Source-of-truth files (for the §6 drafter)

For each capstone, the file to read for the *exact statement and proof
sketch* to paraphrase in §6:

| §6.x | File | Lines (headline → companion) |
|---|---|---|
| 6.1 | `PhysProof/Physics/GUT/AnomalyCancellation.lean` | 199 (headline only) |
| 6.2 | `PhysProof/Targets/GrandUnification.lean` | 127 (def) + 144, 148, 153, 160 (supporting) |
| 6.3 | `PhysProof/Targets/GrandUnification.lean` | 321 → 572 |
| 6.4 | `PhysProof/Targets/GrandUnification.lean` | 387 → 616 |
| 6.5 | `PhysProof/Targets/GrandUnification.lean` | 437 → 654 |
| 6.6 | `PhysProof/Targets/GrandUnification.lean` | 509 → 707 |

`assert_no_sorry` guards live at `Targets/GrandUnification.lean:743–748`.

---

## Recommendation summary

- **5/6 pinned paths match CHAPTER-PLAN guesses verbatim**; the GUP plan
  was written after codebase stabilization. The only "discrepancy" is the
  §6 row count (CHAPTER-PLAN lists six rows but treats §6.2 `suEquiv` as
  scaffolding-vs-capstone via the insight `§6_count_is_5`).
- **The "5 sorry-free unconditional companions" claim survives** — four
  `_unconditional` companions + one fully-discharged algebraic
  `anomaly_cancels_su5` = 5. All four companions tagged
  `honest-unconditional`, all four protected by `assert_no_sorry`.
- **One reclassification risk**: `grand_unified_proof_su5` and
  `grand_unified_proof_spin10` are `proof_kind=genuine` in `.sorry-db`
  despite being structurally conditional-form. Re-run
  `make conditional-form` before §4 finalization.
- **One axiom-discharge to name in §6.6**: the bootstrap
  `_unconditional` companion discharges
  `BekensteinVerificationBoundHolds.placeholder` (L4 axiom) — must be
  surfaced in §6.6's honest framing and cross-referenced to §7 Part A
  row 10.
- **One tag-backfill recommendation**: add `gut`, `capstone` tags to the
  four `_unconditional` companions in `.sorry-db` to match YM's companion
  tag triples (currently single-tag `[honest-unconditional]`).
- **`suEquiv` is correctly scaffolding, not a capstone** — keep it in §6
  as a structural-context subsection but do not count it toward the
  capstone tally.
