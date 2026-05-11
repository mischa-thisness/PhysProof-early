# §7 Axiom Inventory (GUP pillar)

**Pre-drafting task #3 for the Grand Unified Proof pillar paper.**
Generated session 445, HEAD.

## Methodology

1. Source-of-truth definition of "GUP-pillar scope":
   `docs/pillar-criteria.json` → `pillars["gup"]["scope_paths"]`. Canonical
   scope is exactly **two paths**:
   * `PhysProof/Physics/GUT/`
   * `PhysProof/Targets/GrandUnification.lean`
2. Enumerated all axiom declarations (including `private axiom`) in the GUP
   scope with `grep -rnE "^(private |noncomputable )?axiom "`.
3. For each axiom, ran word-bounded `grep -rwn '<name>' PhysProof/ --include='*.lean'`
   and split hits into TOTAL (any file) and GUP-USE (any GUP-scope file).
4. Cross-referenced with `.axiom-stratification.json` for level + reason,
   `PhysProof/Axioms/MathLibDebt.lean` for registry membership, and
   `docs/pillar-criteria.json` → `pillars.gup.blockers` for the three
   named-open infrastructure blockers.

## Headline count vs Chapter Plan estimate

| Population | Count |
|------------|-------|
| GUP-scope axiom declarations at HEAD | **11** |
| Chapter Plan §7 estimate ("10 axioms: 6 L3 + 4 L4") | 10 |
| Delta | +1 (private `baez_huerta_commutative_axiom`) |

**The "10 axioms" estimate undercounts by one.** The plan's table (lines
410–419) lists ten axioms in two layer-buckets (6 L3 + 4 L4). HEAD declares
**eleven** because `Spin10Model.lean:255` carries a `private axiom
baez_huerta_commutative_axiom` not enumerated in the plan's table.

* **Six L3 Killing-Cartan / embedding axioms** (`Spin10`, `Spin10.instGroup`,
  `Spin10.instTopologicalSpace`, `Spin10.instCompactSimpleLieGroup`,
  `inclSU5_Spin10`, `inclPS_Spin10`) — all present, all in
  `Physics/GUT/Spin10Model.lean`. Plan rows 1–6 are correct.
* **Four L4 placeholder axioms** (`PatiSalamSpinIsomorphismHolds.placeholder`,
  `ElitzurTheoremHolds.placeholder`, `FmsMechanismHolds.placeholder`,
  `BekensteinVerificationBoundHolds.placeholder`) — all present, all
  registered in `mathlibDebtItems`. Plan rows 7–10 are correct.
* **One missing entry** — `private axiom baez_huerta_commutative_axiom`
  (Spin10Model.lean:255), discharging `inclSU5_Spin10.comp inclSM =
  inclPS_Spin10.comp inclSM_PS`. Used only inside `Spin10Model.lean`
  (consumed by `baez_huerta_commutative_diagram` at line 273). Layer
  assignment: L3 (commutative-diagram closure between named L3 embeddings;
  not in `frontierResearchItems`, not in `mathlibDebtItems`).

Honest GUP-scope figure for §7 should cite **11 axioms (7 L3 + 4 L4)** and
spotlight `baez_huerta_commutative_axiom` as the private auxiliary that
makes the SU(5) capstone proof discharge cleanly (mirrors the Bootstrap
pillar's `finite_lattice_gap_decidable_axiom` private pattern).

## Full inventory (ordered by GUP-use count)

| Rank | Axiom | GUP-use | Total | File:line | Level | Plan? |
|------|-------|---------|-------|-----------|-------|-------|
| 1 | `Spin10` | 21 | 21 | `Physics/GUT/Spin10Model.lean:123` | L3 | yes |
| 2 | `inclSU5_Spin10` | 9 | 9 | `Physics/GUT/Spin10Model.lean:201` | L3 | yes |
| 2 | `inclPS_Spin10` | 9 | 9 | `Physics/GUT/Spin10Model.lean:213` | L3 | yes |
| 4 | `BekensteinVerificationBoundHolds.placeholder` | 3 | 4 | `Targets/GrandUnification.lean:506` | L4 (frontier) | yes |
| 4 | `baez_huerta_commutative_axiom` (private) | 3 | 3 | `Physics/GUT/Spin10Model.lean:255` | L3 | **no** |
| 6 | `Spin10.instGroup` | 2 | 2 | `Physics/GUT/Spin10Model.lean:125` | L3 | yes |
| 6 | `Spin10.instTopologicalSpace` | 2 | 2 | `Physics/GUT/Spin10Model.lean:126` | L3 | yes |
| 6 | `Spin10.instCompactSimpleLieGroup` | 2 | 2 | `Physics/GUT/Spin10Model.lean:131` | L3 | yes |
| 6 | `PatiSalamSpinIsomorphismHolds.placeholder` | 2 | 3 | `Physics/GUT/PatiSalam.lean:620` | L4 (frontier) | yes |
| 6 | `ElitzurTheoremHolds.placeholder` | 2 | 3 | `Physics/GUT/SymmetryBreaking.lean:656` | L4 (frontier) | yes |
| 6 | `FmsMechanismHolds.placeholder` | 2 | 3 | `Physics/GUT/SymmetryBreaking.lean:681` | L4 (frontier) | yes |

**Top-3 by use-count:** `Spin10` (×21, the type itself), `inclSU5_Spin10`
(×9), `inclPS_Spin10` (×9). The Spin10 cluster (type + 3 instances + 2
embeddings + 1 commutativity axiom = 7 axioms) is the dominant L3 surface
in the GUP pillar — co-retires as a single Spin(10) representation-theory
build piece when Mathlib's Clifford-algebra Spin(n) infrastructure
stabilizes. The four L4 `*Holds.placeholder` axioms each have distinct
named bibliographic referents and named retirement plans listed in
`MathLibDebt.lean:868–883`.

## Named-open blocker verification (§7 Part B)

`docs/pillar-criteria.json` → `pillars.gup.blockers` declares three
infrastructure blockers. Each is HEAD-verified:

| # | Blocker | Target file | HEAD status | Sessions |
|---|---------|-------------|-------------|----------|
| 1 | `higgs_mechanism` (Higgs / symmetry breaking) | `Physics/GUT/SymmetryBreaking.lean` | **real** — file exists (32 KB, Apr 22), 8 sorrys, 2 transitive sorrys gate `stabilizer_is_standard_model` (assert_no_sorry disabled line 725 + line 743) | 8 |
| 2 | `beta_function_coupling_unification` | `Physics/GUT/CouplingUnification.lean` | **real** — file exists (12 KB, Apr 8), **0 sorrys at HEAD** (4 asymptotic-freedom theorems land via `betaCoeff_SM` definitional unfolding); the *unification* proof itself (Δα_inv(M_GUT) = 0 at one scale) is not yet declared as a theorem in the file — the blocker is "no unification capstone exists yet," not "sorry count > 0" | 8 |
| 3 | `noSmallSubgroups_gleason_yamabe` | `Algebra/LieGroup/CompactSimple.lean:253` (field) + `Targets/GrandUnification.lean:248` (bridge sorry) | **real** — the `noSmallSubgroups` field on `CompactSimpleLieGroup` is fully *defined* (line 253) and partially proved at HEAD (`SOConnectivity.lean:3108, 3196` close it for SO(n,ℝ) and SO(n,ℂ) families via `matrix_noSmallSubgroups_real/complex`). The GUP-side blocker is the SU(n) → Mathlib `Matrix.specialUnitaryGroup` topology-mismatch propagation: `Targets/GrandUnification.lean:168–169` documents *"propagates here as 1 sorry per instance"* and `instCompactSimpleLieGroupSU_mathlib` carries that sorry-equivalent. The pillar-criteria entry's `mathlib_pr` kind annotation matches the s397-charter framing (in-house build target). | 5 |

All three blockers are **real** (live files, live sorrys / live missing
theorems), **named** (each has a target file specified), and **plan-aligned**
(matching what `pillars.gup.blockers` declares). No phantom blockers.

## Anomalies

1. **`baez_huerta_commutative_axiom` is unlisted in §7 Part A.** The §7
   plan-table enumerates 10 axioms but the file declares 11. The private
   auxiliary needs an explicit table row OR an explicit "10-public-axioms
   framing" methodology paragraph (mirrors the Bootstrap pillar's choice to
   keep `finite_lattice_gap_decidable_axiom` private and unregistered).
2. **The Bekenstein placeholder is L4-frontier, not L4-named-referent.**
   `BekensteinVerificationBoundHolds.placeholder` is classified as
   `frontier-research` in stratification (level 4, reason: "Listed in
   PhysProof.Axioms.frontierResearchItems"). The plan's row 10 names a
   referent (Bekenstein 1981) — fine for the §7 narrative, but the
   `frontier-research` tag means it won't retire when Mathlib catches up;
   it waits on the underlying physics being formalized. §7 should call
   this out (same caveat as YM's §7 anomaly #4 on `*Holds.placeholder`
   Pregeometry entries).
3. **`CouplingUnification.lean` has 0 sorrys** despite being listed as a
   blocker — the blocker is "no unification capstone declared yet," not
   "sorry count > 0." §7's blocker #2 row should clarify this so the
   table is not mis-read as "sorry-laden file."
4. **Three Spin10 instance axioms are vestigial** (`instGroup`,
   `instTopologicalSpace`, `instCompactSimpleLieGroup`) — each used
   twice, both uses being the axiom declaration line and the
   `instance ... := <axiom>` line in the same file. They are bookkeeping
   to make Lean's type-class system see Spin(10) as a topological group.
   Could be folded into the Spin10 type axiom narratively without losing
   content, but as separate declarations they keep the L3 / Killing-Cartan
   surface explicit.
5. **The `noSmallSubgroups` blocker is partially closed already** —
   `SOConnectivity.lean` provides the SO(n,ℝ) and SO(n,ℂ) instances. The
   remaining gap is the SU(n) → `Matrix.specialUnitaryGroup` topology
   transfer (`Targets/GrandUnification.lean:168`), which is a smaller
   target than the original "Gleason-Yamabe" framing. §7 blocker #3 row
   should reflect this current state (5 sessions is honest for closing
   the remaining SU(n) bridge; the full Gleason-Yamabe theorem would be
   much larger).
6. **No `frontier-research` items inside `Spin10Model.lean`** — all 6
   Spin10-cluster L3 axioms have named bibliographic referents
   (Killing-Cartan + Baez-Huerta 2010). Mirrors Bootstrap's clean
   non-frontier surface. Only the four L4 placeholders carry frontier
   tags, and three of those (Elitzur, FMS, Pati-Salam) sit on the
   constructive-QFT frontier where the physics literature has the
   theorem but Lean does not.

## Summary stats for §7

* **Total GUP-pillar axioms (scope-strict): 11.**
* **L3 (named-referent infrastructure): 7** (6 plan-listed + 1
  unenumerated private).
* **L4 (frontier-research placeholders): 4** (all four plan-listed, all
  four registered in `mathlibDebtItems`).
* **Named-open blockers: 3** (all three real, all three plan-aligned;
  blocker #2's CouplingUnification.lean has 0 sorrys but no unification
  capstone declared yet; blocker #3's noSmallSubgroups is partially
  closed via `SOConnectivity.lean`, only the SU(n) bridge remains).
* **Charter layer distribution:** L3 representation-theory (7
  Spin10-cluster axioms), L4 constructive-QFT-frontier (4 placeholders).
* **None of the 11 are in the canonical YM cross-pillar build queue.**

The paper §7 spotlight should lead with **`Spin10` (×21 GUP-uses, the
type axiom)** as the §7 figure-of-merit, with the 7-axiom Spin10 cluster
named as a single co-retiring Killing-Cartan / Clifford-algebra build
piece. Part B should preserve the three named-open blockers as listed,
with the three caveats above (CouplingUnification has 0 sorrys but no
capstone; noSmallSubgroups is partially closed; private auxiliary is
unenumerated).
