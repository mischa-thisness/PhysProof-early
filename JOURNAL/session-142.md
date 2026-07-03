# Session 142 — 2026-04-03 (integrity hardening: contagion, vacuous axioms, SU instances)

## Goal
Targeted the 6 CRITICAL audit actions (C1-C6) from AUDIT-ACTIONS.md plus sorry-db hygiene. The session focused on structural integrity rather than new proofs: eliminating axiom contagion, restructuring vacuous axiom structures, bridging type mismatches for SU(n) instances, and fixing mislabeled sorry-db entries. These issues silently undermine the mathematical trustworthiness of the project — a sorry'd definition poisons downstream code invisibly, while a bare-Prop structure makes theorems vacuously true.

## What we proved

### Agent 1: `GrandUnification.lean` (C4 — SU(3)/SU(5) instances)
- Built a type bridge (`suEquiv : SpecialUnitaryGroup n ≃* Matrix.specialUnitaryGroup (Fin n) ℂ`, `suHomeomorph`) between PhysProof's custom type and Mathlib's type. The two types have propositionally equivalent membership predicates, bridged by `mul_eq_one_comm`.
- Created `instCompactSimpleLieGroupSU_mathlib` transferring all 7 `CompactSimpleLieGroup` fields via the `MulEquiv` + `Homeomorph`. The `simple` field transfers via comap/map on normal subgroups. 12 sorry tokens eliminated (14 → 2 in the file — the remaining 2 are the Millennium Prize theorem proofs themselves).
- **Key insight**: The bridge needed both algebraic (`MulEquiv`) and topological (`Homeomorph`) components. `compact` transfers via `Homeomorph.compactSpace`, `connected` via `Function.Surjective.connectedSpace`, `simple` via normal subgroup comap.

### Agent 2: Vacuous axiom structures (C6 — 5 structures)
- **`LocCovQFTTheory`** (`LCQFT.lean`): 2 bare Prop fields → quantified conditions with `SpacelikeSeparated` predicate and `IsCauchyMorphism` condition. References Brunetti-Fredenhagen-Verch (2003).
- **`LatticeSymmetryStatus`** (`SymmetryRecovery.lean`): 4 bare Prop → parameterized by `(d : ℕ) (G : Type*)` with gauge invariance over `wilsonAction`, rotation residual order `= 2^d * d!`, lattice spacing positivity, and convergence rate.
- **`QuantumToClassicalChain`** (`NonlocalRealism.lean`): 4 bare Prop → parameterized by `(d : ℕ) (H_S H_E : Type*)` with `PureDecoherenceModel`, `SchmidtDecomposition`, `EnvarianceAxiom`, and explicit Bell CHSH exclusion.
- **`WheelerDeWittEquation`** (`WheelerDeWitt.lean`): 3 bare Prop → carries `MinisuperspaceWDW` model, wave function, WDW ODE via `iteratedDeriv 2`, and square-integrability.
- **`DigitalPhysicsDefense`** (`DigitalPhysicsBootstrap.lean`): 6 bare Prop → BF gap detection type, convergence rate, Bell exclusion, Born dimension + probability sum-to-1, it_from_bit bootstrap.

### Agent 3: `OperatorValuedDistribution.lean` (C1 — adjoint contagion)
- Added `domain_invariant_adjoint` field to the `OperatorValuedDistribution` structure, axiomatizing that φ*(f)(D) ⊆ D. This is physically correct per Streater & Wightman Ch. 3 — in Wightman QFT, the common domain D is invariant under both φ(f) and φ*(f).
- Proved `adjoint.domain_invariant` using the new field (5 lines).
- Proved `adjoint.domain_invariant_adjoint` (φ** domain invariance) via a conjugate symmetry chain: `⟨z, v⟩ = conj(⟨v, z⟩) = conj(⟨φ*(f)v, y⟩) = ⟨y, φ*(f)v⟩ = ⟨φ(f)y, v⟩`, then z ∈ D from original domain_invariant.
- **Impact**: Eliminates the #1 contagion source — 34 downstream declarations were poisoned by this def-sorry.

### Agent 4: Sorry-db cleanup + tautology fixes
- Fixed 3 mislabeled difficulty ratings: `parallelTransport_const_loop` (trivial → medium), `isNonGaussian_implies_isNontrivial` (trivial → statement-bug/stuck), `finite_lattice_gap_decidable` (easy → very-hard/mathlib-blocker).
- **H5 `quantum_classical_without_LHV`**: Was restating all 4 hypotheses as conclusion. Now derives `bells_theorem` as genuinely new content. (Note: superseded by C6 restructuring of `QuantumToClassicalChain`.)
- **H6 `cpt_preserves_mass_gap`**: Was restating `hgap` as conclusion. Reformulated to prove domain preservation (sorry'd) + norm preservation (via proved `CPTOperator.preserves_norm`).
- Tagged `gluonRep_dim` as `tautological`/`definitional-rfl` in sorry-db (H4).

## What we advanced but didn't complete
- **C2 (freeScalarField milestone)**: Not attempted — blocked by FockSpace infrastructure (bosonSectorCore, fermionSectorCore). Deep dependency chain.
- **C3 (FockSpace CompleteSpace)**: Not attempted — blocked by Mathlib v4.29 lacking InnerProductSpace on SymmetricPower.
- **C5 (True smoothness placeholders)**: Not directly attempted — the 3 critical fields (LieGroupRep.smooth, LieAlgValued1Form.smooth, LieAlgValued2Form.smooth) require Mathlib's smooth manifold infrastructure. These remain the weakest point in the geometry track.
- **H2 (SOSimple.noSmallSubgroups)**: Still blocked by topology mismatch between product and operator norm topologies.

## Session audit (21 dimensions)

| # | Check | Result |
|---|-------|--------|
| 1 | Audit scan | 25 findings (0 critical, 0 high, 4 medium) |
| 2 | Vacuous | 43 findings (40 high, 3 medium) |
| 3 | Axiom trace | SKIPPED (broken build at session start, fixed) |
| 4 | Axiom contagion | 28 sorry'd defs → **reduced** (adjoint eliminated) |
| 5 | Dependency graph | 2296 issues (mostly stale short-name refs) |
| 6 | Signature drift | CLEAN — no drift |
| 7 | Sorry docs | 85% coverage (157/185) |
| 8 | @[csimp] scan | 1 compiler-trust decl, 71 native_decide |
| 9 | #lint | SKIPPED (broken build at start) |
| 10 | Import hygiene | 42 nuclear imports |
| 11 | Full axiom audit | SKIPPED (broken build at start) |
| 12 | Environment replay | SKIPPED |
| 13 | Proof metrics | SKIPPED |
| 14 | Noncomputable | 392 decls, L1=0 |
| 15 | Structure fields | 5 True placeholders (3 critical) |
| 16 | Tautology | 11 findings, 1 false-done → **cpt_preserves_mass_gap fixed** |
| 17 | Instance sorrys | 5 instances → **SU(3)/SU(5) eliminated** (3 remain) |
| 18 | Vacuous axioms | 9 structures → **5 restructured** (4 remain) |
| 19 | Citation lint | 68% coverage |
| 20 | Dashboard YAML lint | 136/140 valid |
| 21 | Proof chain lint | 4 mismatches |

Manual observations: The C6 restructuring may affect vacuous axiom counts — re-run needed at close-out.

## Sorry status changes
- `adjoint.domain_invariant`: open → **done** (Agent 3, added axiom field to structure)
- `adjoint.domain_invariant_adjoint`: NEW → **done** (Agent 3, conjugate symmetry chain)
- `instCompactSimpleSU3` (6 fields): open → **done** (Agent 1, type bridge to CompactSimple)
- `instCompactSimpleSU5` (6 fields): open → **done** (Agent 1, type bridge to CompactSimple)
- `cpt_preserves_mass_gap`: reformulated → sorry (Agent 4, honest domain preservation sorry)
- `isNonGaussian_implies_isNontrivial`: open → **stuck/statement-bug** (Agent 4)
- `parallelTransport_const_loop`: trivial → **medium** (reclassified)
- `finite_lattice_gap_decidable`: easy → **very-hard** (reclassified)

Scanner: 130 open, 507 done (+3 this session), 172 sorry tokens (was 182, -10)

## In plain language
A day spent not adding new rooms but inspecting the building already standing. One cracked support beam in the basement had been silently weakening the 34 rooms stacked on top of it, so the crew swapped it for a beam whose load rating is stamped right on it. Several "this wall is sound" certificates that anyone could rubber-stamp without checking were replaced by real engineering specs listing the actual materials and dimensions. And where two hardware catalogs listed the same bolt under different part numbers, they machined an adapter so a bolt from either catalog fits the same hole.
Analogy confidence: 82/100

## What should happen next
1. **SpectralMeasure targets** (top 4, each unblocks 6): `norm_sq_stepApprox_diff_le` (statement bug — needs correct RHS), `integralDomain_dense`, `stepApprox_convergence`, `cauchySeq_truncIntegrals`. These are the highest-impact sorrys by dependency score.
2. **C5 True smoothness placeholders**: `LieGroupRep.smooth`, `LieAlgValued1Form.smooth`, `LieAlgValued2Form.smooth` — explore NSS replacement pattern (weakest non-vacuous axiom).
3. **C2/C3 FockSpace**: Wait for Mathlib SymmetricPower InnerProductSpace, or attempt workaround.
4. **M7 stale dependency refs**: Run `python3 scripts/validate-deps.py --fix` to clean up 2294 dangling short-name refs.

## What worked / what didn't
**Worked:**
- The type bridge pattern (`MulEquiv` + `Homeomorph`) for SU(n) cleanly transferred all 7 `CompactSimpleLieGroup` fields. This pattern is reusable for any PhysProof ↔ Mathlib type mismatch.
- Adding `domain_invariant_adjoint` as a structure field was the right call — the sorry comment correctly identified that this property cannot be derived from existing fields. Matching the Wightman axiom structure (where D is invariant under all field operators and their adjoints) makes the axiomatization honest.
- All 4 agents completed without rate limiting (4 agents vs 12 in session 141 — staying within budget).

**Didn't work:**
- Agent 4's `quantum_classical_without_LHV` fix was superseded by Agent 2's C6 restructuring — the old `QuantumToClassicalChain` type no longer exists. Wasted work, but the merge resolution was clean.
- The 3 "easy/trivial" batch sorrys turned out to be mislabeled — none were actually doable. parallelTransport depends on sorry'd ODE theory, isNonGaussian is a statement bug, finite_lattice_gap needs 5 missing Mathlib components. The sorry-db difficulty ratings have been corrected.

## Proof patterns discovered
- **Type bridge for instance transfer**: When PhysProof and Mathlib define the same mathematical object as different types, build a `MulEquiv` (algebraic) + `Homeomorph` (topological) bridge, then transfer typeclass fields via `compactSpace`, `connectedSpace`, comap/map on subgroups. Apply: any PhysProof custom type that duplicates a Mathlib type.
- **Axiom restructuring for contagion elimination**: When a sorry in a `def` body causes contagion, check if the sorry'd property should be an axiom (structure field) rather than derived. If the standard mathematical treatment axiomatizes it, add it as a field. Apply: any def-sorry where the property is "part of the definition" in textbooks.
- **Vacuous axiom hardening pattern**: Replace bare `Prop` fields with parameterized types carrying mathematical content: dimensions, spaces, specific predicates. The field type should fail to be instantiated with `True`. Apply: any axiomatic structure where `example : MyStructure := ⟨trivial, trivial, ...⟩` would typecheck.

## Difficulty calibration
- `instCompactSimpleSU3/SU5` (12 sorry tokens): rated CRITICAL in audit, actually MEDIUM — the type bridge was ~100 lines of routine transfer code, not deep mathematics
- `adjoint.domain_invariant`: rated HARD, actually EASY once restructured — the insight was that it's an axiom, not a theorem
- `QuantumToClassicalChain` restructuring: rated CRITICAL, actually MEDIUM — replacing Prop fields with parameterized types is systematic
- `cpt_preserves_mass_gap`: rated HIGH, actually the reformulation was EASY but the honest proof needs domain preservation (HARD)

## Literature
- **Streater & Wightman, *PCT, Spin and Statistics, and All That* (1964), Ch. 3**: Domain invariance under field operators and their adjoints. Our formalization makes this an explicit structure field rather than a global assumption — Lean requires it to be stated where the adjoint is defined, not as a separate axiom.
- **Brunetti, Fredenhagen & Verch, "The Generally Covariant Locality Principle" (2003), Commun. Math. Phys. 237:31-68**: Einstein causality and time-slice axiom for LCQFT. Our LocCovQFTTheory now carries these as quantified conditions rather than bare Props.
- **Kobayashi & Nomizu, *Foundations of Differential Geometry* Vol. I (1963)**: parallelTransport_const_loop depends on Proposition II.3.2 (horizontal lift uniqueness), which itself depends on Picard-Lindelöf ODE uniqueness.

## Formalization vs. textbook
- **Domain invariance is a structure field, not a background assumption**: Streater & Wightman state "the fields and their adjoints leave D invariant" as part of the Wightman axiom package, but in textbook presentations this is an assumption on the common domain D, not on each individual field operator. In Lean, the adjoint definition NEEDS this property at definition time — you can't define φ*(f) as an operator on D without knowing φ*(f)(D) ⊆ D. This forced us to make domain_invariant_adjoint an explicit field of the OVD structure.
- **Type vs. instance**: Mathlib and PhysProof both define SU(n) but as different Lean types. A mathematician would say "they're the same group" — but in Lean, you need an explicit bridge (MulEquiv + Homeomorph) to transfer typeclass instances. This is a case where Lean's nominal typing reveals a precision gap in informal mathematics.
- **Bare Prop ≠ no constraint**: In textbooks, "suppose P holds" introduces a specific mathematical condition. In Lean, a bare `Prop` field can be satisfied by `True`. The 5 restructured structures showed that encoding "suppose P holds" as `(P : Prop)` is fundamentally different from encoding it as a specific mathematical type.

## Formalization insights
The deepest insight this session: **the line between axiom and theorem is sharper in Lean than in physics**. Physicists treat "φ*(f) preserves D" as obvious — it's "part of the setup." But in Lean, either it's a field of the structure (an axiom, provided at construction time) or it's a theorem (derived from other fields). There's no middle ground of "it's just part of what we mean." Session 142 found that at least one sorry (adjoint.domain_invariant) existed because the formalization tried to derive what should have been axiomatized. The fix — adding it as a structure field — is both mathematically honest (it IS an independent axiom in the Wightman framework) and eliminates 34 downstream contagion.
