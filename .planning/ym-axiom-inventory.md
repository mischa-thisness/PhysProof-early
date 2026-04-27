# YM Critical-Path Axiom Inventory (Session 339)

**Stream B research deliverable** — read-only audit. Goal: enumerate every
axiom on the Yang-Mills critical path, classify it by trust-level and
category, and flag retirement candidates with named referents.

**Sources:**
- `.axiom-stratification.json` (regenerated 2026-04-27 03:29 UTC, 128 axioms total)
- `.axiom-dependency-matrix.json` (axiom × experiment coverage)
- `PhysProof/Targets/YangMillsMassGap.lean` (the YM target file)
- `PhysProof/Axioms/MathLibDebt.lean` (debt-tracked axioms with retirement plans in docstrings)
- Direct file reads of every axiom referenced below

**Capstone declarations on the critical path:**
- `yang_mills_existence_and_mass_gap` (conditional-form, line 241) — `⟨H_space, ..., hgap, hcl⟩` repackaging hypotheses; classified `specified`
- `yang_mills_existence_and_mass_gap_unconditional` (line 387) — `genuine`-classified; closes by `obtain` from `constructive_yang_mills_existence_axiom`
- `yang_mills_3d_mass_gap` / `_unconditional` (lines 499, 529) — closed via OS reconstruction axiom
- `yang_mills_lattice_mass_gap` (line 463) — fully proved (structural witness, `Δ = 1/(L+1)`)
- `yang_mills_it_from_bit` (line 622) — proved via `it_from_bit_bridge`

The closure for these capstones spans 27 distinct axioms (per the
`ym_mass_gap` node's `axioms_in_closure` list in `.axiom-stratification.json`).
Of those, 15 are first-order critical-path (directly invoked or one hop away);
12 are placeholder axioms living in the classical/geometric sub-stack
(LCQFT predicates, fiber-bundle ODE existence, Wilson-action limit) that are
reachable via `compact_simple_classification` and the `yangMillsFieldContent`
geometry but do **not** participate in the actual mass-gap proof chain.

---

## Summary table (all critical-path axioms)

| # | Axiom | Trust | Category | File:Line | Used×N | Retirable? | Named referent / blocker |
|---|-------|-------|----------|-----------|--------|------------|--------------------------|
| 1 | `constructive_yang_mills_existence_axiom` | L2 | OS-axiom (Clay-bundled) | `Targets/YangMillsMassGap.lean:353` | 6 (2 files) | **NO** — fundamental | This axiom IS the Clay Millennium statement. Encodes ~50,000 pages of constructive QFT (Balaban + Schwinger-Dyson + classical-limit verification). |
| 2 | `os_reconstruction_with_mass_gap_and_nontriviality_axiom` | L2 | OS-axiom | `Physics/QFT/Axioms/Reconstruction.lean:1658` | 16 (5 files) | NO — Mathlib-not-yet | Needs reflection-positivity Hilbert-completion + Hille-Yosida for Euclidean semigroup + Wightman GNS reconstruction + Perron-Frobenius mass-gap transfer. ~5,000–15,000 lines. Glimm-Jaffe Ch. 6-7. |
| 3 | `transferMatrix_spectral_square_root_exists` | L2 | Lattice-scaffold | `Physics/QFT/Constructive/TransferMatrix.lean:471` | 7 (4 files) | NO — Mathlib-not-yet | Needs `Mathlib.Analysis.HilbertSpace.HilbertSchmidt` (does not exist) + extension of `ContinuousFunctionalCalculus` from C*-algebras to compact operators. Reed-Simon VI.14+VI.22. |
| 4 | `borchers_wightman_hk_net` | L2 | Wightman-axiom | `Physics/QFT/Axioms/HaagKastler.lean:719` | 11 (3 files) | NO — Mathlib-not-yet | Borchers 1962 construction. Needs Segal-quantization + double-commutant + Reeh-Schlieder + Kallen-Lehmann (none in Mathlib). ~2,000 lines. |
| 5 | `borchers_wightman_hk_gap_transfer` | L2 | Wightman-axiom | `Physics/QFT/Axioms/HaagKastler.lean:758` | 8 (3 files) | NO — Mathlib-not-yet | Companion to (4). Spectral-gap → exponential-clustering transfer via Kallen-Lehmann + Combes-Thomas bounds. Glimm-Jaffe Thm 18.2.1. |
| 6 | `jost_cpt_theorem` | L2 | Wightman-axiom | `Physics/QFT/Axioms/CPTTheorem.lean:436` | 10 (2 files) | NO — Mathlib-not-yet | Jost 1957. Needs Bargmann-Hall-Wightman holomorphy + edge-of-the-wedge + GNS reconstruction. Streater-Wightman 4-3/4-4. |
| 7 | `stones_theorem_bijection_nontrivial_axiom` | L2 | spectral | `Analysis/UnboundedOperator/StonesTheorem.lean:2122` | 9 (4 files) | **YES (eventually)** — Mathlib-upstream | `Mathlib.Analysis.InnerProductSpace.UnboundedContinuousFunctionalCalculus` (in progress). Reed-Simon VIII.8. Estimated discharge: ~80–150 LOC once that Mathlib piece lands. |
| 8 | `adjointFieldMap_exists_axiom` | L3 | Wightman-axiom | `Analysis/Distribution/OperatorValuedDistribution.lean:237` | 6 (1 file) | **YES (refactor-route)** — PhysProof-internal | Add `adjoint_vector_exists` field to the `OperatorValuedDistribution` structure (breaking change). Then this axiom becomes a one-line unfolding. ~30 LOC + ~20 callsite migrations. |
| 9 | `OSHamiltonian_axiom` | L3 | OS-axiom | `Analysis/FunctionalIntegral/ReflectionPositivity.lean:434` | 4 (2 files) | NO — Mathlib-not-yet | Needs Hille-Yosida + semigroup-generator infrastructure on `OSHilbertSpace`. Glimm-Jaffe Thm 6.1.2. |
| 10 | `compact_simple_classification` | L3 | physics-axiom (Lie) | `Algebra/LieGroup/CompactSimple.lean:683` | 11 (2 files) | NO — fundamental | Killing-Cartan classification (Knapp Ch. VI, ~300 pages of root-system theory). Mathlib has parts (root systems) but not the full classification packaged for Lie groups. |
| 11 | `mathlib_debt_spectralMeasure_vanishes_off_spectrum` | L3 | spectral | `Targets/ItFromBitBridge.lean:359` | 3 (1 file) | **YES (eventually)** — Mathlib-upstream | Reed-Simon Vol. I Thm VII.2 (`supp(E) = σ(T)` ⊆-direction). Will follow when Mathlib's unbounded spectral theorem lands. ~40 LOC. |
| 12 | `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` | L3 | spectral | `Targets/ItFromBitBridge.lean:386` | 2 (1 file) | **YES (PhysProof-internal)** — short proof | Add `proj_subset_mono` (PVM monotonicity) to `ProjectionValuedMeasure`. Already has `proj_inter`. Direct one-line proof via PVM monotonicity. **~20 LOC.** |
| 13 | `mathlib_debt_limit_kernel_weak_star` | L4 | spectral | `Physics/QFT/Constructive/ThermodynamicLimit.lean:780` | 4 (1 file) | NO — Mathlib-not-yet | Weighted-`L^∞` Banach-Alaoglu. `Mathlib.Analysis.NormedSpace.WeakDual` partial. ~200 LOC when complete. |
| 14 | `mathlib_debt_limit_cluster_decomposition` | L3 | OS-axiom | `Physics/QFT/Constructive/ThermodynamicLimit.lean:820` | 3 (1 file) | NO — Mathlib-not-yet | Glimm-Jaffe Ch. 18.4 inductive cluster estimates. Requires uniform `R_L(ε)` bounds across the family. |
| 15 | `mathlib_debt_limit_temperedness` | L3 | OS-axiom | `Physics/QFT/Constructive/ThermodynamicLimit.lean:862` | 3 (1 file) | NO — Mathlib-not-yet | Reed-Simon I §V.3 + Glimm-Jaffe Ch. 18.2. Schwartz-seminorm uniformity. |

**Below-fold axioms (placeholder L5, reachable from `yangMillsFieldContent` geometry but not invoked by mass-gap proofs):**

| # | Axiom | Trust | Category | File:Line | Used×N | Retirable? |
|---|-------|-------|----------|-----------|--------|------------|
| 16 | `LieAlgValued1FormIsSmooth.placeholder` | L5 | placeholder | `Geometry/FiberBundle/Connection.lean:162` | 7 (2 files) | YES — when Mathlib `SmoothManifoldWithCorners` on Lie groups is wired |
| 17 | `LieAlgValued2FormIsSmooth.placeholder` | L5 | placeholder | `Geometry/FiberBundle/Curvature.lean:233` | 7 (1 file) | YES — same as (16) |
| 18 | `pathVelocity_coords` | L5 | placeholder | `Geometry/FiberBundle/Connection.lean:548` | 13 (1 file) | YES — when `MFDeriv` ports through to bundles |
| 19 | `pathVelocity_const_coords` | L5 | placeholder | `Geometry/FiberBundle/Connection.lean:577` | 5 (1 file) | YES — derivative-of-constant via Mathlib |
| 20 | `horizontalLift_ode_existence` | L5 | placeholder | `Geometry/FiberBundle/Connection.lean:677` | 8 (1 file) | YES — `ODE.PicardLindelöf` in Mathlib once smooth manifold structure is there |
| 21 | `horizontalLift_ode_uniqueness` | L5 | placeholder | `Geometry/FiberBundle/Connection.lean:737` | 3 (1 file) | YES — companion to (20) |
| 22 | `GaussianCharFunctionHolds.placeholder` | L5 | placeholder | `Analysis/FunctionalIntegral/GaussianMeasure.lean:181` | 4 (1 file) | YES — Mathlib has Gaussian measure characteristic function fragments |
| 23 | `CausallyConvexM.placeholder` | L5 | placeholder (LCQFT predicate) | `Physics/QFT/Axioms/LCQFT.lean:156` | 4 (1 file) | YES — definitional unfold once spacetime is `M`-typed |
| 24 | `ContinuumLimitImpliesPoincareHolds.placeholder` | L5 | placeholder | `Physics/QFT/Constructive/SymmetryRecovery.lean:285` | 2 (1 file) | NO — research-frontier (Poincaré recovery from lattice) |
| 25 | `HasCauchySurfaceP.placeholder` | L5 | placeholder | `Physics/QFT/Axioms/LCQFT.lean:125` | 2 (1 file) | YES — definitional |
| 26 | `IsGloballyHyperbolicP.placeholder` | L5 | placeholder | `Physics/QFT/Axioms/LCQFT.lean:116` | 2 (1 file) | YES — definitional |
| 27 | `PreservesOrientationM.placeholder` | L5 | placeholder | `Physics/QFT/Axioms/LCQFT.lean:165` | 4 (1 file) | YES — definitional |
| 28 | `WickTwoPointCompatible.placeholder` | L5 | placeholder | `Physics/QFT/Constructive/WickRotation.lean:152` | 3 (1 file) | NO — research-frontier (Wick rotation compatibility) |
| 29 | `ItFromBitHandlesContinuousSymmetriesHolds.placeholder` | L5 | placeholder | `Physics/QFT/Constructive/SymmetryRecovery.lean:435` | 2 (1 file) | NO — research-frontier (BF-discrete-to-continuous) |
| 30 | `WilsonActionClassicalLimitHolds.placeholder` | L5 | placeholder | `Physics/QFT/Constructive/SymmetryRecovery.lean:257` | 2 (1 file) | NO — research-frontier (lattice→continuum classical limit) |

---

## Detail per axiom

### Tier A — The Clay-encoding axioms (DO NOT RETIRE)

**(1) `constructive_yang_mills_existence_axiom`** (L2, OS-axiom-Clay-bundled).
This axiom *is* the Clay Millennium Prize statement: for any compact simple
gauge group `G` and any classical-action / Euler-Lagrange pair, there exists
a complete Hilbert space, a nontrivial Wightman theory, a positive mass gap,
and matching classical limit. Discharging this axiom = solving the Clay
problem ($1M, ~50,000 pages of constructive QFT). The axiom's docstring lists
its retirement path explicitly: Balaban UV stability + analytic continuation +
Schwinger-Dyson tempered formalism + mass-gap transfer. **This is the
honest face of "how the YM proof works in PhysProof":** the unconditional
capstone reduces to this one axiom. Used by `yang_mills_existence_and_mass_gap_unconditional`.

### Tier B — Genuine Mathlib-debt axioms (retirement requires substantial Mathlib expansion)

**(2) `os_reconstruction_with_mass_gap_and_nontriviality_axiom`** (L2, OS-axiom).
Closes 3 capstones via specialization: `OS_massGap_implies_Wightman_massGap_unconditional`,
`os_reconstruction_with_mass_gap_unconditional`, `lattice_to_wightman_unconditional`,
plus `yang_mills_3d_mass_gap_unconditional` directly. Highest leverage axiom in
the YM proof tree by reuse count. Retirement path requires 4 distinct Mathlib
infrastructures (reflection-positivity completion, Hille-Yosida, Wightman GNS,
Perron-Frobenius gap transfer); ~5,000-15,000 lines.

**(3) `transferMatrix_spectral_square_root_exists`** (L2, lattice-scaffold).
The `d ≥ 2 ∧ L ≥ 1` branch of `transferMatrix_positive_unconditional`. Session
336 attempted decomposition into smaller axioms — postmortem in the docstring
records that decomposed forms have *more* axiom surface than the bundled form
because uniqueness-of-unitary-from-generator is itself essentially Stone's
theorem. Blocked on `Mathlib.Analysis.HilbertSpace.HilbertSchmidt` (no PR in flight as of session 336).

**(4-5) `borchers_wightman_hk_net` + `borchers_wightman_hk_gap_transfer`** (L2, Wightman-axiom pair).
Borchers 1962. The `_net` axiom supplies the construction (data); the
`_gap_transfer` axiom supplies the spectral-clustering equivalence. Pair
required because anonymous-constructor pairing in `wightman_to_haagKastler_unconditional`
must compose data-and-property to dodge naked axiom dispatch. Both blocked
on Kallen-Lehmann + Combes-Thomas + Reeh-Schlieder + Segal-quantization.

**(6) `jost_cpt_theorem`** (L2, Wightman-axiom). Closes `cpt_theorem_unconditional`
+ `cpt_implies_equal_masses_unconditional`. Jost 1957. Needs the
Bargmann-Hall-Wightman holomorphic-distribution apparatus + edge-of-the-wedge
theorem; both deeply non-trivial in Lean. ~3,000-5,000 LOC.

**(9) `OSHamiltonian_axiom`** (L3, OS-axiom). Promoted from sorry to axiom in
session 197 to halt transitive sorry contagion on OS constructions. Retires
when Hille-Yosida lands in Mathlib. Glimm-Jaffe Thm 6.1.2.

**(13-15) Three thermodynamic-limit axioms** (`mathlib_debt_limit_kernel_weak_star`,
`_cluster_decomposition`, `_temperedness`). Each transfers a single OS axiom
(Banach-Alaoglu data, OS4 cluster decomposition, OS0' temperedness)
through the infinite-volume limit. Reed-Simon I §V.3 / Glimm-Jaffe Ch. 18.

### Tier C — Genuinely retirable axioms (named referent + estimated work)

**(7) `stones_theorem_bijection_nontrivial_axiom`** (L2, spectral). Stone's
theorem forward direction. The retirement plan named in the docstring:
when `Mathlib.Analysis.InnerProductSpace.UnboundedContinuousFunctionalCalculus`
arrives, this axiom becomes a direct proof composing `stones_theorem_forward`
and `stones_theorem_reverse` with generator uniqueness. Estimate: **80-150 LOC**.

**(8) `adjointFieldMap_exists_axiom`** (L3, Wightman-axiom). The cleanest
retirement candidate in the inventory. Refactor: add an `adjoint_vector_exists`
field to the `OperatorValuedDistribution` structure (field declaring the
adjoint map exists). The axiom then becomes a one-line unfolding. The work is:
(a) ~30 LOC in the `OperatorValuedDistribution` structure, (b) ~20 callsite
migrations across the 6 references in 1 file, (c) ~5 places where Wightman-theory
constructors instantiate OVDs need the new field supplied. **Total: ~80-120 LOC,
internal-only refactor, no Mathlib dependency.** Why hasn't it been done? It's
been deferred since session 232 because it's a breaking change to a structure
used in many constructive QFT files.

**(10) `compact_simple_classification`** (L3, physics-axiom). Killing-Cartan
classification. Mathlib has root systems and Cartan matrices but not the
glued classification theorem for compact simple Lie groups. Retiring this
requires assembling Mathlib's existing pieces (root systems, Dynkin diagrams,
Killing form) into the full A-D-E + B-C-F-G classification theorem. Estimate:
**~300-500 LOC of glue plus dependence on completing Mathlib's
`Mathlib.LinearAlgebra.RootSystem.IrreducibleClassification`** (status unknown
as of 2026-04). May be retirable at the L4 level (a more abstract
"classified-by-Dynkin-type" axiom) within current Mathlib, but the *full*
classification is upstream-blocked.

**(11) `mathlib_debt_spectralMeasure_vanishes_off_spectrum`** (L3, spectral).
Reed-Simon Vol. I Thm VII.2. Retirable when Mathlib's full spectral theorem
for unbounded self-adjoint operators arrives (work in progress in
`Mathlib.Analysis.InnerProductSpace.Spectrum`). ~40 LOC follow-up.

**(12) `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited`** (L3, spectral).
**This is the lowest-effort retirement candidate in the inventory.** The
docstring states the proof would use existing `hE_support` plus PVM
monotonicity (`proj_subset_mono`), which is currently absent from PhysProof's
`ProjectionValuedMeasure` structure but is a one-line consequence of
`proj_inter` (already present). Estimate: **add `proj_subset_mono` to
PVM (~15 LOC) + discharge axiom (~5 LOC) = ~20 LOC total, internal-only.**

### Tier D — Placeholder axioms (definitional, low-leverage)

Items 16-30 are L5 placeholders. They live in the geometric scaffold for
`yangMillsFieldContent` (Lie algebra smoothness, fiber-bundle ODE existence,
Wilson action) and in LCQFT predicate stubs (causal convexity, Cauchy surface
existence). None of them participate in the actual mass-gap proof chain:
the mass-gap closures all flow through Tier A/B. They are reachable in the
kernel-axiom closure because `yangMillsFieldContent` mentions `lieDim`, which
mentions `compact_simple_classification`, which is a Tier B axiom.

Most placeholders (definitional ones — items 23, 25, 26, 27) can be retired by
unfolding once their carrier types are properly set up. Items 16-22
(SmoothManifold-blocked) retire when Mathlib's `SmoothManifoldWithCorners` on
Lie groups is wired through. Items 24, 28, 29, 30 are research-frontier:
they encode classical mathematical claims about the lattice→continuum
transition (Poincaré recovery, Wick rotation, Wilson-action limit) that
remain open or near-open in physics literature.

---

## Retirement-candidate scout (highest leverage first)

Sorted by **(retirability) × (downstream usage) / (estimated LOC)**.

### #1: `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` — **highest leverage**
- **Closes:** 2 callsites in 1 file (`ItFromBitBridge.lean`)
- **Named referent:** add `proj_subset_mono : S₁ ⊆ S₂ → proj S₁ ≤ proj S₂` to `ProjectionValuedMeasure` (PhysProof-internal). Direct from existing `proj_inter` + monotonicity.
- **Estimated LOC:** 15-25 lines
- **Estimated hours:** 1-2 hours
- **Why hasn't it been done already?** Low priority — only 2 callsites and
  the axiom is plausibly stated. This is exactly the kind of "small, named,
  PhysProof-internal" retirement that fits in a session-339 effort budget.

### #2: `adjointFieldMap_exists_axiom` — **highest structural cleanup leverage**
- **Closes:** 6 callsites in 1 file (`OperatorValuedDistribution.lean`),
  plus removes ~34 downstream contagion paths (per session-241 docstring).
- **Named referent:** add `adjoint_vector_exists` field to `OperatorValuedDistribution`. This is a structural refactor (breaking change) but the math is one-line.
- **Estimated LOC:** 80-120 lines (structure + callsite migrations + Wightman constructor updates)
- **Estimated hours:** 4-8 hours, single-session if no rebuild surprises
- **Why hasn't it been done already?** Breaking change to a heavily-used structure. Deferred in session 232 because every Wightman-theory constructor would need the new field threaded through.

### #3: `mathlib_debt_spectralMeasure_vanishes_off_spectrum`
- **Closes:** 3 callsites in 1 file
- **Named referent:** Mathlib's `Mathlib.Analysis.InnerProductSpace.Spectrum.spectralMeasure_support` (in progress upstream).
- **Estimated LOC:** ~40 lines once Mathlib lands
- **Estimated hours:** Unknown — Mathlib-blocked
- **Why hasn't it been done already?** Mathlib-upstream-blocked.

### #4: `stones_theorem_bijection_nontrivial_axiom`
- **Closes:** 9 callsites in 4 files (the highest-leverage Mathlib-blocked Tier-C item)
- **Named referent:** `Mathlib.Analysis.InnerProductSpace.UnboundedContinuousFunctionalCalculus` (in progress, no PR in flight per session 336).
- **Estimated LOC:** 80-150 lines once Mathlib lands
- **Estimated hours:** Unknown — Mathlib-blocked
- **Why hasn't it been done already?** Decomposition attempted in session 336; postmortem records that decomposed forms strictly increase axiom surface area. Single-axiom is currently optimal until Mathlib upstream arrives.

### #5: `compact_simple_classification`
- **Closes:** 11 callsites in 2 files (used pervasively for `lieDim`)
- **Named referent:** `Mathlib.LinearAlgebra.RootSystem.IrreducibleClassification` (status unknown).
- **Estimated LOC:** 300-500 lines of glue if Mathlib has the root-system pieces
- **Estimated hours:** A multi-session effort. May be partially retirable now via the abstract Dynkin-type interface.
- **Why hasn't it been done already?** Killing-Cartan classification spans ~300 pages of Knapp Ch. VI. Even with Mathlib's root systems, the glue is non-trivial.

### Items 16-22, 23, 25-27 (L5 placeholders)
These are mostly definitional unfolds (CausallyConvexM, IsGloballyHyperbolicP,
HasCauchySurfaceP, PreservesOrientationM) or SmoothManifold-blocked
(LieAlgValued{1,2}FormIsSmooth, pathVelocity_coords, horizontalLift_ode_*).
None gate the mass-gap proof; cleanup leverage is low because they are
already insulated from Tier A/B by the `yangMillsFieldContent` typeclass
boundary.

---

## Blocker categorization

### Mathlib-upstream (named PR or named lemma needed)

- **`Mathlib.Analysis.HilbertSpace.HilbertSchmidt`** — does not exist; needed for `transferMatrix_spectral_square_root_exists` (#3).
- **`Mathlib.Analysis.InnerProductSpace.UnboundedContinuousFunctionalCalculus`** — in progress, no PR in flight as of session 336; needed for `stones_theorem_bijection_nontrivial_axiom` (#7).
- **`Mathlib.Analysis.InnerProductSpace.Spectrum.spectralMeasure_support`** — in progress; needed for `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (#11).
- **`Mathlib.Analysis.NormedSpace.WeakDual`** — partial coverage; needed for `mathlib_debt_limit_kernel_weak_star` (#13).
- **`Mathlib.LinearAlgebra.RootSystem.IrreducibleClassification`** — status unknown; needed for `compact_simple_classification` (#10).
- **`Mathlib.Geometry.Manifold.MFDeriv` extended to bundles** — needed for items 18-21 (pathVelocity_*, horizontalLift_*).
- **Hille-Yosida / semigroup generators** — needed for `OSHamiltonian_axiom` (#9) and indirectly for the OS reconstruction (#2).
- **Mathlib `SmoothManifoldWithCorners` instances on compact Lie groups** — needed for items 16-17.

### Research-frontier (named mathematical gap)

- **Borchers construction Lean infrastructure** — Kallen-Lehmann + Combes-Thomas + Reeh-Schlieder + Segal-quantization. None in Mathlib; ~2,000-5,000 LOC if pursued. Items #4-5.
- **CPT theorem Lean infrastructure** — Bargmann-Hall-Wightman + edge-of-the-wedge + GNS reconstruction. ~3,000-5,000 LOC. Item #6.
- **OS reconstruction Lean infrastructure** — reflection-positivity Hilbert completion + Wightman GNS + Perron-Frobenius gap transfer. ~5,000-15,000 LOC. Item #2.
- **Lattice → continuum classical-limit (Wilson action)** — open in physics literature in this exact form. Item #30.
- **Poincaré recovery from continuum-limit lattice** — open in physics literature. Item #24.
- **Wick rotation compatibility for general two-point functions** — research-active. Item #28.
- **It-from-Bit handles continuous symmetries** — discrete-to-continuous bridge; research-frontier. Item #29.

### Fundamental-physics commitments (intentionally NOT retirable)

These encode commitments any constructive QFT must make. Discharging them
would mean solving the Clay Millennium Prize itself.

- **`constructive_yang_mills_existence_axiom` (#1)** — IS the Clay Millennium statement. Retiring this means winning the Clay Prize. ~50,000 pages of constructive QFT.
- **`compact_simple_classification` (#10)** — Killing-Cartan classification. *Could* be retired with sufficient Mathlib glue, but the underlying ~300-page proof is itself fundamental mathematical content (not strictly a fundamental physics commitment, but in the same spirit: a deep classical theorem treated as a postulate). Honestly belongs to "Mathlib-not-yet" but is large enough to land in this category.

---

## Honest verdict

**Total axioms on the YM critical path:** **30**, in three tiers:
- **Tier A/B (15 first-order axioms):** the actual mass-gap proof chain. All cited by name in the unconditional capstones via `obtain` / `⟨…⟩` composition.
- **Tier D (15 placeholder axioms):** reachable via the `yangMillsFieldContent` geometry + LCQFT predicate scaffold but do **not** participate in any mass-gap proof.

Of the 15 first-order axioms:

| Category | Count | Examples |
|----------|-------|----------|
| **Genuinely retirable in current Mathlib** | **2** | `mathlib_debt_spectralMeasure_Ici_nonzero_of_excited` (~20 LOC, PhysProof-internal); `adjointFieldMap_exists_axiom` (~80-120 LOC, PhysProof-internal refactor) |
| **Retirable when named Mathlib upstream lands** | **5** | `stones_theorem_bijection_nontrivial_axiom`, `mathlib_debt_spectralMeasure_vanishes_off_spectrum`, `transferMatrix_spectral_square_root_exists`, `OSHamiltonian_axiom`, `mathlib_debt_limit_kernel_weak_star` |
| **Research-frontier (Lean-infrastructure not in flight)** | **6** | OS reconstruction, Borchers net + gap transfer, Jost CPT, cluster decomposition, temperedness, compact-simple classification |
| **Fundamental physics (= Clay Millennium itself)** | **1** | `constructive_yang_mills_existence_axiom` |

**Of the 15 placeholders (Tier D):**
- 11 are definitional or SmoothManifold-blocked (retirable when Mathlib's smooth manifold infra extends to fiber bundles + Lie groups);
- 4 are research-frontier (Wick compatibility, Poincaré recovery, Wilson action limit, BF continuous symmetries).

**Bottom line for session 339 attack planning:**
- The **2 genuinely retirable** Tier-C axioms (#1 and #2 in the scout) are
  attackable in a session-budget. Both are PhysProof-internal, both have
  named referents (PVM `proj_subset_mono`; OVD `adjoint_vector_exists` field).
  Total estimated work: ~100-140 LOC across both, single-session feasible.
- The **5 Mathlib-upstream-blocked** axioms cannot be productively attacked
  this session; they are correctly tagged `mathlib-blocker` / `fatigued_blocker`
  per session-308 classifier policy.
- The **6 research-frontier** items are not session-339 targets — each is a
  multi-month constructive-QFT project. They should be tracked as Tier-B
  Mathlib debt with public retirement plans (which they have, in the
  per-axiom docstrings).
- **`constructive_yang_mills_existence_axiom` is the Clay Millennium itself.**
  The honest, public-facing statement: PhysProof's YM-mass-gap "proof"
  reduces the Clay problem to this single named axiom, plus a chain of
  ~9 supporting Mathlib-debt and physics-axiom pieces. Discharging the
  capstone axiom = winning the Clay Prize. Anything claiming otherwise
  about PhysProof's YM status is misreading the framework.

**Strict 5-of-15 = ~33% retirable in current/named-future Mathlib state.**
**Strict 1-of-15 = ~7% genuinely retirable in this session's effort budget**
(treating #2 `adjointFieldMap_exists_axiom` as borderline single-session).
**Strict 1-of-15 = the Clay Millennium Prize itself** (DO NOT RETIRE).

---

*Stream B (axiom-inventory) — session 339 — research-only, no Lean edits, no commits.*
