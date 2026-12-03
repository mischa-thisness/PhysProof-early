/- @dashboard
id: qd_quantum_info_bridge
label: QuantumInfo Bridge
phase: 9
difficulty: medium
blocks: qd_density_operator
blockedBy:
desc: Bridge between PhysProof's basis-free quantum information types and \
  Lean-QuantumInfo's matrix-based library — re-exports CPTP maps, SSA, \
  relative entropy, and connects the two frameworks
relevance: Lean-QuantumInfo (Timeroot) provides a rich quantum information library \
  with proved CPTP hierarchy, strong subadditivity, and entropy theorems. This \
  bridge makes those results available to PhysProof's Hilbert-space-based \
  formalization while preserving our basis-free approach for physics.
diffRationale: Medium. The bridge definitions are straightforward. This file has \
  no sorry; `densityOperator_equiv_MState` is a one-way map, and the transfer of \
  strong subadditivity (s919) goes through `toMState` in DensityOperator.lean.
ref: Timeroot, Lean-QuantumInfo (2024-2026)
url: https://github.com/Timeroot/Lean-QuantumInfo
links:
  - Lean-QuantumInfo | https://github.com/Timeroot/Lean-QuantumInfo | code
  - CPTP maps (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_channel | wiki
  - Strong subadditivity | https://en.wikipedia.org/wiki/Strong_subadditivity_of_quantum_entropy | wiki
  - Quantum relative entropy | https://en.wikipedia.org/wiki/Quantum_relative_entropy | wiki
  - Abramsky Coecke 2004: A categorical semantics of quantum protocols | https://arxiv.org/abs/quant-ph/0402130 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-31
---
# QuantumInfo Bridge: Connecting Two Formalizations

This file bridges PhysProof's basis-free quantum information types with
[Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo)'s
matrix-based library.

## Why two representations?

**PhysProof** defines `DensityOperator H` as a positive trace-1 linear map
on a finite-dimensional inner product space `H`. This is basis-free and
generalizes naturally to infinite dimensions (needed for Yang-Mills).

**Lean-QuantumInfo** defines `MState d` as a positive trace-1 Hermitian
matrix indexed by a `Fintype d`. This is concrete and computationally
grounded, enabling proved theorems about eigenvalues and CFC.

Both are correct formalizations of the same physics. They are isomorphic
for finite-dimensional spaces via basis selection. This file documents
the correspondence and re-exports key results from Lean-QuantumInfo.

## What Lean-QuantumInfo provides (that PhysProof lacked)

1. **CPTP maps** — Full quantum channel hierarchy (HP/P/CP/TP/CPTP/PU/CPU)
   with Choi matrix, Kraus representation, composition, tensor products
2. **Strong subadditivity** — `qcmi_nonneg` (PROVED, zero sorrys!)
3. **Von Neumann entropy** — continuity, SWAP invariance, trace formulation
4. **Quantum relative entropy** — `qRelativeEnt` with joint convexity
5. **Sandwiched Renyi entropy** — parameterized family, additivity
6. **Loewner order** — explicit partial order with CFC
7. **Matrix logarithm** — operator monotone, operator concave (proved)

## Bridge strategy

We do NOT replace PhysProof's `DensityOperator` with `MState`. Instead:
- PhysProof's basis-free types remain the primary definitions
- Lean-QuantumInfo results are re-exported here for reference
- Bridge maps connect the two when needed (none is sorry'd; in s919
  `DensityOperator.lean` built the orthonormal-basis bridge `toMState` and
  proved its entropy and marginal lemmas, which carry strong subadditivity
  across)
- New quantum channel work imports `CPTPMap` directly
-/

/- NARRATIVE
This file bridges two independent formalizations of quantum information theory: PhysProof's
basis-free DensityOperator (a positive trace-one linear map on an abstract inner product
space, generalizable to infinite dimensions for Yang-Mills) and Lean-QuantumInfo's
matrix-based MState (a positive trace-one Hermitian matrix indexed by a Fintype, enabling
concrete eigenvalue computations). Both correctly formalize the same physics and are isomorphic
for finite-dimensional spaces via basis selection. The bridge re-exports key results from
Lean-QuantumInfo that PhysProof previously lacked: the full CPTP quantum channel hierarchy
(Hamiltonian-preserving through completely positive trace-preserving), proved strong
subadditivity (qcmi_nonneg, zero sorrys), von Neumann entropy with continuity and SWAP
invariance, quantum relative entropy with joint convexity, sandwiched Renyi entropy, the
Loewner order, and operator-monotone matrix logarithm. Rather than replacing PhysProof's
types, the bridge maintains both representations -- basis-free for physics reasoning,
matrix-based for computation -- with bridge maps connecting them when needed. None is sorry'd;
since session 919 the orthonormal-basis bridge toMState in DensityOperator.lean carries strong
subadditivity across to the basis-free DensityOperator as a proved theorem.
-/

/- PLAIN
Imagine the same city drawn two ways: one map (left) marks places by landmarks with no fixed grid; the other (right) lays a numbered street grid over everything. They describe the same city, and this file is the **translation guide** between them -- so a hard-won fact proved on the grid map (here, that lumping parts of a system together never conjures information out of nowhere) can be trusted on the landmark map too. The guide here runs in one direction only (the thick green arrow). The thin return arrow, the landmark-side version of that fact, was finished in session 919 in a neighboring file, which built its own, more general one-way guide and carried the grid-map proof back across it.
confidence: 70
breaks: The two-maps image drops the actual quantum content -- density operators, von Neumann entropy, completely-positive channels -- and flattens strong subadditivity (non-negative conditional mutual information) into a slogan about not conjuring information. The solid return arrow is not an inverse of the guide: it carries one proved fact back through a second one-way map that lives in another file.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="20" width="26" height="40" rx="3" stroke="var(--text2)"/>
  <circle cx="13" cy="30" r="1.8" stroke="var(--text2)"/>
  <circle cx="24" cy="38" r="1.8" stroke="var(--text2)"/>
  <circle cx="16" cy="50" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <rect x="48" y="20" width="26" height="40" rx="3" stroke="var(--text2)"/>
  <line x1="57" y1="20" x2="57" y2="60" stroke="var(--text2)" stroke-width="1"/>
  <line x1="66" y1="20" x2="66" y2="60" stroke="var(--text2)" stroke-width="1"/>
  <line x1="48" y1="33" x2="74" y2="33" stroke="var(--text2)" stroke-width="1"/>
  <line x1="48" y1="47" x2="74" y2="47" stroke="var(--text2)" stroke-width="1"/>
  <circle cx="57" cy="33" r="2.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="34" y1="28" x2="45" y2="28" stroke="var(--green)" stroke-width="2.2"/>
  <polyline points="41,25 45,28 41,31" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="46" y1="52" x2="35" y2="52" stroke="var(--green)"/>
  <polyline points="39,49 35,52 39,55" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon Vol I, Section VI.5
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6
-/

import PhysProof.Linter
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import QuantumInfo.Finite.MState
import QuantumInfo.Finite.CPTPMap.Bundled
import QuantumInfo.Finite.CPTPMap.CPTP
import QuantumInfo.Finite.Entropy.VonNeumann
import QuantumInfo.Finite.Entropy.SSA
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false

open scoped ComplexOrder

namespace PhysProof.QuantumInfoBridge

/-! ## Part I: Re-exported Types from Lean-QuantumInfo

These are the key types now available to PhysProof via this bridge. -/

-- Quantum states (matrix representation)
#check MState            -- Density matrices: positive, trace-1, Hermitian
#check MState.pure       -- Pure state from Ket
#check MState.uniform    -- Maximally mixed state
#check MState.spectrum   -- Eigenvalue distribution

-- Quantum channels (CPTP maps)
#check CPTPMap            -- Completely positive trace-preserving maps
#check CPTPMap.id          -- Identity channel
#check CPTPMap.compose     -- Sequential composition
#check CPTPMap.prod        -- Parallel composition (tensor product)
-- CPTPMap.of_unitary not yet available in current version
#check CPTPMap.traceLeft   -- Partial trace as a channel
#check CPTPMap.traceRight  -- Partial trace as a channel
#check CPTPMap.replacement -- Replacement channel (constant output)
#check CPTPMap.SWAP        -- SWAP channel

-- Von Neumann entropy (proved theorems)
#check Sᵥₙ               -- Von Neumann entropy
#check Sᵥₙ_nonneg        -- S(ρ) ≥ 0
#check Sᵥₙ_le_log_d      -- S(ρ) ≤ log(d)

-- Conditional entropy and mutual information
#check qConditionalEnt    -- S(A|B) = S(AB) - S(B)
#check qMutualInfo        -- I(A:B) = S(A) + S(B) - S(AB)

-- Strong subadditivity (THE KEY RESULT — fully proved!)
#check qcmi               -- Conditional mutual information
#check qcmi_nonneg        -- I(A;C|B) ≥ 0 — THIS IS SSA

/-! ## Part II: Strong Subadditivity — The Crown Jewel

Lean-QuantumInfo has a COMPLETE proof of strong subadditivity, stated as
non-negativity of conditional mutual information:

  `qcmi_nonneg : 0 ≤ qcmi ρ`

where `qcmi ρ = S(AB) + S(BC) - S(ABC) - S(B)` for `ρ : MState (dA × dB × dC)`.

This is equivalent to PhysProof's `strongSubadditivity`:
  `S(ABC) + S(B) ≤ S(AB) + S(BC)`

The proof depends only on standard Lean axioms (propext, choice, Quot.sound)
— NO sorryAx.

Since session 919 the transfer to PhysProof's types is proved, not assumed:
`strongSubadditivity_axiom` in `DensityOperator.lean` (a theorem despite its
historical name) applies `Sᵥₙ_strong_subadditivity`, the inequality that
`qcmi_nonneg` repackages, through the bridge `toMState` /
`vonNeumannEntropy_eq_Sᵥₙ` there. -/

/-- **Strong subadditivity holds in the matrix representation.**

This is a direct re-export of Lean-QuantumInfo's `qcmi_nonneg`,
restated in the form matching PhysProof's convention. -/
theorem strongSubadditivity_matrix
    {dA dB dC : Type*} [Fintype dA] [Fintype dB] [Fintype dC]
    [DecidableEq dA] [DecidableEq dB] [DecidableEq dC]
    (ρ : MState (dA × dB × dC)) :
    0 ≤ qcmi ρ :=
  qcmi_nonneg ρ

-- Verify: no sorry in the proof chain
#print axioms strongSubadditivity_matrix

/-! ## Part III: The Type Bridge

The isomorphism between PhysProof's `DensityOperator H` and
Lean-QuantumInfo's `MState d` for finite-dimensional H. -/

/-- **Finite-dimensional density operators correspond to MStates.**

For a finite-dimensional Hilbert space `H` with `FiniteDimensional ℂ H`
and a chosen orthonormal basis indexed by `d`, there is a bijection:

  DensityOperator H ≃ MState d

The forward direction sends a density operator ρ to its matrix
representation `⟨ψᵢ|ρ|ψⱼ⟩` in the chosen basis.

The reverse direction sends an MState M to the linear map
`v ↦ ∑ᵢⱼ Mᵢⱼ ⟨ψⱼ, v⟩ • ψᵢ`.

The construction uses `LinearMap.toMatrix` with the given orthonormal basis
to extract the matrix representation, then:
1. `LinearMap.posSemidef_toMatrix_iff` shows PosSemidef from IsPositive
2. `PosSemidef.isHermitian` gives IsHermitian for the HermitianMat
3. `LinearMap.trace_eq_matrix_trace` + `ρ.trace_one` closes the trace condition

This bridge allows transferring ALL of Lean-QuantumInfo's results
(SSA, CPTP, relative entropy) to PhysProof's basis-free types.
Since s919, SSA is transferred instead through the more general `toMState`
in `DensityOperator.lean`; `densityOperator_equiv_MState` itself is one-way
and covers `EuclideanSpace ℂ d` only. -/
noncomputable def densityOperator_equiv_MState
    {d : Type*} [Fintype d] [DecidableEq d]
    (b : OrthonormalBasis d ℂ (EuclideanSpace ℂ d)) :
    PhysProof.QuantumDarwinism.DensityOperator (EuclideanSpace ℂ d) → MState d :=
  fun ρ =>
    let M := LinearMap.toMatrix b.toBasis b.toBasis ρ.op
    let hpsd : M.PosSemidef := (LinearMap.posSemidef_toMatrix_iff b).mpr ρ.isPositive
    { M := ⟨M, hpsd.isHermitian⟩
      nonneg := HermitianMat.zero_le_iff.mpr hpsd
      tr := by
        -- HermitianMat trace for ℂ equals Matrix trace (via trace_eq_trace_rc)
        change (Matrix.trace M).re = 1
        -- Matrix trace equals LinearMap trace via the basis
        have h : Matrix.trace M = LinearMap.trace ℂ _ ρ.op :=
          (LinearMap.trace_eq_matrix_trace ℂ b.toBasis ρ.op).symm
        rw [h, ρ.trace_one]
        simp }

/-! ## Part IV: CPTP Maps for PhysProof

Re-export the CPTP hierarchy for direct use in PhysProof modules.
These operate on `MState` (matrix-based states) and provide the
quantum channel formalism that PhysProof previously lacked. -/

/-- The CPTP map hierarchy, from weakest to strongest:

  MatrixMap — linear maps on matrices
    ↓
  HPMap — Hermitian-preserving
    ↓
  PMap — Positive maps
    ↓
  CPMap — Completely positive (Choi matrix ≥ 0)
    ↓
  CPTPMap — Completely positive + trace-preserving (quantum channels)

Key operations on CPTPMap:
- `id` — identity channel
- `compose` (∘ₘ) — sequential composition
- `prod` (⊗ₖ) — parallel composition
- `of_unitary` — unitary conjugation channel
- `traceLeft` / `traceRight` — partial trace
- `replacement` — constant channel
- `SWAP` — swap subsystems
- `dual` — dual channel (Heisenberg picture) -/
noncomputable example : CPTPMap (Fin 2) (Fin 2) := CPTPMap.id
noncomputable example : CPTPMap (Fin 2 × Fin 2) (Fin 2) := CPTPMap.traceRight

/-! ## Part V: What This Unlocks for PhysProof

With Lean-QuantumInfo integrated, these PhysProof modules gain new tools:

### QuantumDarwinism
- **Einselection**: decoherence channels are now formally `CPTPMap` instances
- **Redundancy**: mutual information bounds use proved `qMutualInfo` properties
- **SpectrumBroadcast**: spectrum broadcast structure gets CPTP composition

### HolographicEntropy
- **Casini's proof**: uses positivity of relative entropy (`qRelativeEnt`)
- **Ryu-Takayanagi**: SSA on the boundary connects to bulk geometry

### Information Bridge
- **Landauer**: energy cost per CPTP channel (irreversibility = non-unitarity)
- **Bekenstein**: S ≤ 2πRE now connects as an actual THEOREM — the s841
  objectivity bound (`ObjectivityBound.lean`:
  `objectivity_geometrically_bounded`, kernel-pure) caps quantum-Darwinist
  redundancy by `bekensteinBound`, discharging what this bullet wished for
  in prose since the file was written.

### Strong Subadditivity Status *(prose refreshed s841 — was stale since s204; again s919)*
- **Matrix version**: PROVED (via Lean-QuantumInfo's `qcmi_nonneg`)
- **Abstract version**: PROVED in session 919 in `DensityOperator.lean`.
  `strongSubadditivity_axiom` keeps its historical name but is now a
  theorem, and `strongSubadditivity` (its one-line consumer) rests on the
  three kernel axioms only. From session 204 to session 919 it was a
  named axiom (false as stated until the s797 repair that added `ρ_BC_eq`;
  see its docstring), and `strongSubadditivity` was AXIOM-DISCHARGED
  through it (no sorry).
- **Transfer (done s919)**: the transfer did not go through
  `densityOperator_equiv_MState` (a one-way map, `EuclideanSpace` only).
  It goes through the orthonormal-basis bridge `toMState` /
  `vonNeumannEntropy_eq_Sᵥₙ` (charpoly roots) plus the marginal lemmas
  `toMState_traceRight` / `toMState_traceLeft` / `toMState_BC`, all in
  `DensityOperator.lean`. The same bridge gives genuine subadditivity
  (`vonNeumannEntropy_subadditivity`) and the one-way Araki–Lieb triangle
  (`vonNeumannEntropy_triangle_ineq_one_way`) for `DensityOperator`.
- The s841 objectivity-bound chain routes AROUND `strongSubadditivity`
  (Araki–Lieb direction as explicit hypothesis). That routing kept the
  headline kernel-pure while the axiom stood; since s919
  `strongSubadditivity` is itself pure kernel, so the routing no longer
  carries that reason. Whether the oracle-level Araki–Lieb premise can
  now be discharged from actual density operators is unchecked.
-/

/-! ### Vendored results the README credits as proved

These Lean-QuantumInfo theorems (vendored under `vendor/lean-quantuminfo`, outside the
PhysProof sorry/axiom counts) are named as proved in the README. Vendored code does carry
`sorry` elsewhere (for example `qRelativeEnt_joint_convexity`), so each headline result is
checked here: the build fails if any of them comes to depend on `sorryAx`. -/
assert_no_sorry qcmi_nonneg
assert_no_sorry Sᵥₙ_nonneg
assert_no_sorry Sᵥₙ_le_log_d
assert_no_sorry Sᵥₙ_weak_monotonicity
assert_no_sorry Sᵥₙ_continuous
assert_no_sorry HermitianMat.log_mono
assert_no_sorry HermitianMat.log_concave
assert_no_sorry MatrixMap.choi_PSD_iff_CP_map

end PhysProof.QuantumInfoBridge
