/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Foundations.QuantumDarwinism.DensityOperator
import PhysProof.Physics.Quantum.GridBellControl
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Bidirectional DensityOperator-MState Equivalence and Grid State Entropy Bridge

This module consolidates the finite-dimensional quantum state interfaces across
`PhysProof`, complementing:
- `PhysProof/Foundations/QuantumDarwinism/QuantumInfoBridge.lean`
  (`PhysProof.QuantumInfoBridge.densityOperator_equiv_MState`, the earlier one-way
  map restricted to `EuclideanSpace ℂ d`), and
- `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean`
  (`PhysProof.QuantumDarwinism.toMState`, the s919 general finite-dimensional
  one-way orthonormal-basis adapter used to transfer strong subadditivity).

Specifically, this module establishes:

1. **Basis-parameterized isomorphism (`densityOperatorEquivMState`)**:
   Upgrades `QuantumDarwinism.toMState` from a one-way adapter into a two-sided
   equivalence `QuantumDarwinism.DensityOperator H ≃ MState ι` for any
   finite-dimensional complex Hilbert space `H` equipped with an orthonormal
   basis `b : OrthonormalBasis ι ℂ H`, preserving Hermiticity, positive
   semidefiniteness, unit trace, purity (`IsPure` iff matrix idempotence
   `M * M = M`), and von Neumann entropy (`vonNeumannEntropy (ofMState b σ) = Sᵥₙ σ`).

2. **Grid subsystem adapter (`gridReducedDensityOperator`)**:
   Packages the reduced subsystem matrix `GridQuantumState.reducedDensity Ω A`
   of any normalized lattice vector `Ω : State L q` (`‖Ω‖ = 1`) as a genuine
   `QuantumDarwinism.DensityOperator` on `EuclideanSpace ℂ (RegionConfiguration q A)`.
   Proves exact complex trace `Matrix.trace (reducedDensity Ω A) = 1`, matrix
   and `MState` round-trip identities, von Neumann entropy equality, entropy
   non-negativity, and pure-state entropy vanishing (`IsPure ↔ vonNeumannEntropy Ω A = 0`),
   instantiated on both computational-basis product states and entangled two-by-two Bell pairs.
-/

set_option autoImplicit false
/-!
## Scope note (integration review, 2026-11-12)

Added when this module was integrated. It says what the declarations below state; nothing
in the module was changed.

* The `productGround` states are computational-basis product states. No Hamiltonian and
  no vacuum is involved; "vacua" in descriptions of this module means those product states.
-/

noncomputable section

open scoped BigOperators ComplexOrder

namespace PhysProof.Physics.Quantum.QuantumInfoBridge

open PhysProof.QuantumDarwinism
open PhysProof.GridQuantumState

/-! ## Part I: Bidirectional Equivalence `DensityOperator H ≃ MState ι` -/

/-- Every Hermitian matrix has purely real trace (`im = 0`), since each diagonal
entry equals its own complex conjugate. -/
theorem isHermitian_trace_im_eq_zero {ι : Type*} [Fintype ι]
    {M : Matrix ι ι ℂ} (hH : M.IsHermitian) :
    (Matrix.trace M).im = 0 := by
  simp only [Matrix.trace, Matrix.diag_apply, Complex.im_sum]
  apply Finset.sum_eq_zero
  intro i _
  have hdiag : star (M i i) = M i i := by
    simpa [Matrix.conjTranspose_apply] using congr_fun (congr_fun hH i) i
  have him : (star (M i i)).im = (M i i).im := congr_arg Complex.im hdiag
  simp only [Complex.star_def, Complex.conj_im] at him
  linarith

/-- Every `MState ι` has complex matrix trace equal to `(1 : ℂ)`, combining its
real-trace normalization `(Matrix.trace σ.m).re = 1` with Hermiticity. -/
theorem mstate_matrix_trace_eq_one {ι : Type*} [Fintype ι] [DecidableEq ι]
    (σ : MState ι) :
    Matrix.trace σ.m = 1 := by
  apply Complex.ext
  · simp [σ.tr]
  · simp [isHermitian_trace_im_eq_zero σ.M.H]

/-- Reconstruct a basis-free `DensityOperator H` from a matrix-based `MState ι`
along an orthonormal basis `b : OrthonormalBasis ι ℂ H`. -/
def ofMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) : DensityOperator H :=
  let op : H →ₗ[ℂ] H := Matrix.toLin b.toBasis b.toBasis σ.m
  have hpsd : σ.m.PosSemidef := HermitianMat.zero_le_iff.mp σ.nonneg
  have hpos : op.IsPositive := by
    apply (LinearMap.posSemidef_toMatrix_iff b).mp
    simpa [op, LinearMap.toMatrix_toLin] using hpsd
  { op := op
    hermitian := fun φ ψ => (hpos.1 φ ψ).symm
    pos := fun ψ => by
      rw [← hpos.1 ψ ψ]
      exact hpos.2 ψ
    trace_one := by
      have htr : LinearMap.trace ℂ H op =
          Matrix.trace (LinearMap.toMatrix b.toBasis b.toBasis op) :=
        LinearMap.trace_eq_matrix_trace ℂ b.toBasis op
      rw [htr, LinearMap.toMatrix_toLin]
      exact mstate_matrix_trace_eq_one σ }

@[simp]
theorem ofMState_op {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    (ofMState b σ).op = Matrix.toLin b.toBasis b.toBasis σ.m := rfl

@[simp]
theorem toMatrix_ofMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    LinearMap.toMatrix b.toBasis b.toBasis (ofMState b σ).op = σ.m := by
  simp [ofMState]

/-- Round-trip on matrix states: `toMState b (ofMState b σ) = σ` (`ofMState b`
followed by `toMState b` is the identity on `MState ι`, so `ofMState b` is a
right inverse to `toMState b`). -/
@[simp]
theorem toMState_ofMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    toMState b (ofMState b σ) = σ := by
  apply MState.ext_m
  exact LinearMap.toMatrix_toLin b.toBasis b.toBasis σ.m

/-- Round-trip on density operators: `ofMState b (toMState b ρ) = ρ` (`toMState b`
followed by `ofMState b` is the identity on `DensityOperator H`, so `ofMState b`
is a left inverse to `toMState b`). -/
@[simp]
theorem ofMState_toMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) :
    ofMState b (toMState b ρ) = ρ := by
  apply DensityOperator.op_injective
  exact Matrix.toLin_toMatrix b.toBasis b.toBasis ρ.op

/-- Two-way equivalence between basis-free `DensityOperator H` and matrix-based
`MState ι` induced by any orthonormal basis `b : OrthonormalBasis ι ℂ H`. -/
def densityOperatorEquivMState {H ι : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) :
    DensityOperator H ≃ MState ι where
  toFun := toMState b
  invFun := ofMState b
  left_inv := ofMState_toMState b
  right_inv := toMState_ofMState b

/-- `ofMState b` preserves von Neumann entropy: the operator-theoretic eigenvalue
sum equals `Lean-QuantumInfo`'s `Sᵥₙ`. -/
theorem vonNeumannEntropy_ofMState {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    QuantumDarwinism.vonNeumannEntropy (ofMState b σ) = Sᵥₙ σ := by
  rw [vonNeumannEntropy_eq_Sᵥₙ b (ofMState b σ), toMState_ofMState]

/-- Purity (`ρ² = ρ`) of a `DensityOperator` is equivalent to idempotence of its
matrix representation `(toMState b ρ).m * (toMState b ρ).m = (toMState b ρ).m`. -/
theorem isPure_iff_toMState_idempotent {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) :
    ρ.IsPure ↔ (toMState b ρ).m * (toMState b ρ).m = (toMState b ρ).m := by
  unfold DensityOperator.IsPure
  constructor
  · intro hp
    have hm := congr_arg (LinearMap.toMatrix b.toBasis b.toBasis) hp
    rwa [LinearMap.toMatrix_comp b.toBasis b.toBasis b.toBasis] at hm
  · intro hm
    have hop := congr_arg (Matrix.toLin b.toBasis b.toBasis) hm
    have hmul :
        Matrix.toLin b.toBasis b.toBasis ((toMState b ρ).m * (toMState b ρ).m) =
          ρ.op.comp ρ.op := by
      change Matrix.toLin b.toBasis b.toBasis
        (LinearMap.toMatrix b.toBasis b.toBasis ρ.op *
          LinearMap.toMatrix b.toBasis b.toBasis ρ.op) = ρ.op.comp ρ.op
      rw [← LinearMap.toMatrix_comp b.toBasis b.toBasis b.toBasis,
        Matrix.toLin_toMatrix]
    have hrhs : Matrix.toLin b.toBasis b.toBasis (toMState b ρ).m = ρ.op :=
      Matrix.toLin_toMatrix b.toBasis b.toBasis ρ.op
    rwa [hmul, hrhs] at hop

/-- Purity of `ofMState b σ` is equivalent to matrix idempotence `σ.m * σ.m = σ.m`. -/
theorem ofMState_isPure_iff_idempotent {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    (ofMState b σ).IsPure ↔ σ.m * σ.m = σ.m := by
  rw [isPure_iff_toMState_idempotent b (ofMState b σ), toMState_ofMState]

/-- Purity of `ofMState b σ` is equivalent to vanishing von Neumann entropy `Sᵥₙ σ = 0`. -/
theorem ofMState_isPure_iff_Sᵥₙ_eq_zero {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (σ : MState ι) :
    (ofMState b σ).IsPure ↔ Sᵥₙ σ = 0 := by
  rw [← vonNeumannEntropy_zero_iff_pure, vonNeumannEntropy_ofMState]

/-- Matrix idempotence `σ.m * σ.m = σ.m` for an `MState ι` is equivalent to `Sᵥₙ σ = 0`,
transferring `vonNeumannEntropy_zero_iff_pure` to `MState` on `EuclideanSpace ℂ ι`. -/
theorem mstate_Sᵥₙ_eq_zero_iff_idempotent {ι : Type*} [Fintype ι] [DecidableEq ι]
    (σ : MState ι) :
    Sᵥₙ σ = 0 ↔ σ.m * σ.m = σ.m := by
  let b := EuclideanSpace.basisFun ι ℂ
  rw [← ofMState_isPure_iff_Sᵥₙ_eq_zero b σ, ofMState_isPure_iff_idempotent b σ]

/-- Every `MState.pure ψ` induces a pure `DensityOperator` with `IsPure` and zero entropy. -/
theorem ofMState_pure_isPure {H ι : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [FiniteDimensional ℂ H] [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ψ : Ket ι) :
    (ofMState b (MState.pure ψ)).IsPure := by
  rw [ofMState_isPure_iff_Sᵥₙ_eq_zero, Sᵥₙ_of_pure_zero]

/-! ## Part II: Grid Quantum State ↔ DensityOperator Bridge -/

/-- The canonical subsystem Hilbert space for a lattice region `A : Finset (Vertex L)`. -/
abbrev RegionSpace {L : ℕ} (q : ℕ) (A : Finset (Vertex L)) :=
  EuclideanSpace ℂ (RegionConfiguration q A)

/-- The computational orthonormal basis on `RegionSpace q A`. -/
def regionBasis {L : ℕ} (q : ℕ) (A : Finset (Vertex L)) :
    OrthonormalBasis (RegionConfiguration q A) ℂ (RegionSpace q A) :=
  EuclideanSpace.basisFun (RegionConfiguration q A) ℂ

/-- Exact complex trace of `reducedDensity Ω A`: imaginary part vanishes by
Hermiticity while the real part equals `‖Ω‖ ^ 2`. -/
theorem reducedDensity_trace {L q : ℕ} (Ω : State L q) (A : Finset (Vertex L)) :
    Matrix.trace (reducedDensity Ω A) = Complex.ofReal (‖Ω‖ ^ 2) := by
  apply Complex.ext
  · rw [Complex.ofReal_re]
    exact reducedDensity_trace_re Ω A
  · rw [Complex.ofReal_im]
    exact isHermitian_trace_im_eq_zero (reducedDensity_isHermitian Ω A)

/-- For a normalized lattice state `‖Ω‖ = 1`, `reducedDensity Ω A` has complex trace `1`. -/
theorem reducedDensity_trace_eq_one {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    Matrix.trace (reducedDensity Ω A) = 1 := by
  simp [reducedDensity_trace, hΩ]

/-- Package the reduced density matrix of a normalized grid state `Ω` on region `A`
as a basis-free `QuantumDarwinism.DensityOperator` on `RegionSpace q A`. -/
def gridReducedDensityOperator {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) : DensityOperator (RegionSpace q A) :=
  ofMState (regionBasis q A) (reducedMState Ω hΩ A)

@[simp]
theorem toMState_gridReducedDensityOperator {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    toMState (regionBasis q A) (gridReducedDensityOperator Ω hΩ A) =
      reducedMState Ω hΩ A :=
  toMState_ofMState (regionBasis q A) (reducedMState Ω hΩ A)

@[simp]
theorem toMatrix_gridReducedDensityOperator {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    LinearMap.toMatrix (regionBasis q A).toBasis (regionBasis q A).toBasis
      (gridReducedDensityOperator Ω hΩ A).op = reducedDensity Ω A := by
  simp [gridReducedDensityOperator]

theorem gridReducedDensityOperator_hermitian {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (φ ψ : RegionSpace q A) :
    @inner ℂ (RegionSpace q A) _ φ ((gridReducedDensityOperator Ω hΩ A).op ψ) =
      @inner ℂ (RegionSpace q A) _ ((gridReducedDensityOperator Ω hΩ A).op φ) ψ :=
  (gridReducedDensityOperator Ω hΩ A).hermitian φ ψ

theorem gridReducedDensityOperator_pos {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) (ψ : RegionSpace q A) :
    0 ≤ (@inner ℂ (RegionSpace q A) _ ψ ((gridReducedDensityOperator Ω hΩ A).op ψ)).re :=
  (gridReducedDensityOperator Ω hΩ A).pos ψ

theorem gridReducedDensityOperator_trace_one {L q : ℕ} (Ω : State L q) (hΩ : ‖Ω‖ = 1)
    (A : Finset (Vertex L)) :
    LinearMap.trace ℂ (RegionSpace q A) (gridReducedDensityOperator Ω hΩ A).op = 1 :=
  (gridReducedDensityOperator Ω hΩ A).trace_one

/-- **Grid ↔ DensityOperator entropy bridge**: the operator-theoretic von Neumann
entropy of `gridReducedDensityOperator Ω hΩ A` equals `GridQuantumState.vonNeumannEntropy Ω A`. -/
theorem vonNeumannEntropy_gridReducedDensityOperator {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    QuantumDarwinism.vonNeumannEntropy (gridReducedDensityOperator Ω hΩ A) =
      GridQuantumState.vonNeumannEntropy Ω A := by
  unfold gridReducedDensityOperator
  rw [vonNeumannEntropy_ofMState, ← vonNeumannEntropy_eq_library Ω hΩ A]

/-- Non-negativity of grid subsystem entropy via the `DensityOperator` bridge. -/
theorem gridReducedDensityOperator_entropy_nonneg {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    0 ≤ QuantumDarwinism.vonNeumannEntropy (gridReducedDensityOperator Ω hΩ A) :=
  QuantumDarwinism.vonNeumannEntropy_nonneg (gridReducedDensityOperator Ω hΩ A)

/-- **Pure-state vanishing bridge**: `gridReducedDensityOperator Ω hΩ A` is pure
(`ρ_A² = ρ_A`) if and only if the grid subsystem von Neumann entropy vanishes. -/
theorem gridReducedDensityOperator_isPure_iff_entropy_zero {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    (gridReducedDensityOperator Ω hΩ A).IsPure ↔
      GridQuantumState.vonNeumannEntropy Ω A = 0 := by
  rw [← vonNeumannEntropy_zero_iff_pure, vonNeumannEntropy_gridReducedDensityOperator]

/-- Purity of `gridReducedDensityOperator Ω hΩ A` is equivalent to matrix
idempotence of `reducedDensity Ω A`. -/
theorem gridReducedDensityOperator_isPure_iff_reducedDensity_idempotent {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) (A : Finset (Vertex L)) :
    (gridReducedDensityOperator Ω hΩ A).IsPure ↔
      reducedDensity Ω A * reducedDensity Ω A = reducedDensity Ω A := by
  unfold gridReducedDensityOperator
  rw [ofMState_isPure_iff_idempotent]
  rfl

/-- On the empty region `∅`, the reduced density operator of every normalized
grid state is pure. -/
theorem gridReducedDensityOperator_empty_isPure {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    (gridReducedDensityOperator Ω hΩ ∅).IsPure := by
  rw [gridReducedDensityOperator_isPure_iff_entropy_zero]
  exact GridQuantumState.vonNeumannEntropy_empty Ω hΩ

/-- On the full lattice `Finset.univ`, the reduced density operator of every
normalized pure grid vector is pure. -/
theorem gridReducedDensityOperator_univ_isPure {L q : ℕ}
    (Ω : State L q) (hΩ : ‖Ω‖ = 1) :
    (gridReducedDensityOperator Ω hΩ Finset.univ).IsPure := by
  rw [gridReducedDensityOperator_isPure_iff_entropy_zero]
  exact GridQuantumState.vonNeumannEntropy_univ Ω hΩ

/-- Every computational product ground state `productGround c` induces a pure
reduced density operator across every subsystem cut `A`. -/
theorem gridReducedDensityOperator_productGround_isPure {L q : ℕ}
    (c : Configuration L q) (A : Finset (Vertex L)) :
    (gridReducedDensityOperator (productGround c) (productGround_norm c) A).IsPure := by
  rw [gridReducedDensityOperator_isPure_iff_entropy_zero]
  exact vonNeumannEntropy_productGround c A

/-! ## Part III: Two-Sided Qubit & Bell-State Controls -/

/-- Positive entanglement control on the `2 × 2` qubit grid: restricting the
embedded Bell pair `bellGridState` to site `{(0, 1)}` yields a genuinely mixed
`DensityOperator` (`¬ IsPure`) with von Neumann entropy `Real.log 2 > 0`. -/
theorem bellGridState_site_not_isPure :
    QuantumDarwinism.vonNeumannEntropy
        (gridReducedDensityOperator bellGridState bellGridState_norm {(0, 1)}) =
      Real.log 2 ∧
    ¬ (gridReducedDensityOperator bellGridState bellGridState_norm {(0, 1)}).IsPure := by
  have hent :
      QuantumDarwinism.vonNeumannEntropy
        (gridReducedDensityOperator bellGridState bellGridState_norm {(0, 1)}) =
      Real.log 2 := by
    rw [vonNeumannEntropy_gridReducedDensityOperator, bellGridState_entropy]
  refine ⟨hent, ?_⟩
  rw [gridReducedDensityOperator_isPure_iff_entropy_zero, bellGridState_entropy]
  exact ne_of_gt (Real.log_pos (by norm_num))

-- Concrete single-qubit pure state vs maximally mixed qubit state
example :
    let b := EuclideanSpace.basisFun (Fin 2) ℂ
    let ket0 := MState.pure (Ket.basis (0 : Fin 2))
    (ofMState b ket0).IsPure ∧ QuantumDarwinism.vonNeumannEntropy (ofMState b ket0) = 0 := by
  refine ⟨ofMState_pure_isPure _ _, ?_⟩
  rw [vonNeumannEntropy_ofMState, Sᵥₙ_of_pure_zero]

example :
    let b := EuclideanSpace.basisFun (Fin 2) ℂ
    let unif : MState (Fin 2) := MState.uniform
    QuantumDarwinism.vonNeumannEntropy (ofMState b unif) = Real.log 2 ∧
      ¬ (ofMState b unif).IsPure := by
  intro b unif
  have hent : QuantumDarwinism.vonNeumannEntropy (ofMState b unif) = Real.log 2 := by
    rw [vonNeumannEntropy_ofMState]
    change Sᵥₙ (MState.uniform : MState (Fin 2)) = Real.log 2
    rw [MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform, Finset.card_univ]
    norm_num
  refine ⟨hent, ?_⟩
  rw [← vonNeumannEntropy_zero_iff_pure, hent]
  exact ne_of_gt (Real.log_pos (by norm_num))

-- Concrete 2x2 grid product state vs Bell pair single-site cut
example :
    (gridReducedDensityOperator allZeroState allZeroState_norm {(0, 1)}).IsPure ∧
    ¬ (gridReducedDensityOperator bellGridState bellGridState_norm {(0, 1)}).IsPure ∧
    (gridReducedDensityOperator bellGridState bellGridState_norm Finset.univ).IsPure := by
  have hall : allZeroState = productGround (fun _ : Vertex 2 => (0 : Fin 2)) := rfl
  refine ⟨?_, bellGridState_site_not_isPure.2,
    gridReducedDensityOperator_univ_isPure bellGridState bellGridState_norm⟩
  simpa [hall] using
    gridReducedDensityOperator_productGround_isPure (fun _ : Vertex 2 => (0 : Fin 2)) {(0, 1)}

#check @ofMState
#check @densityOperatorEquivMState
#check @vonNeumannEntropy_ofMState
#check @isPure_iff_toMState_idempotent
#check @gridReducedDensityOperator
#check @vonNeumannEntropy_gridReducedDensityOperator
#check @gridReducedDensityOperator_isPure_iff_entropy_zero
#check @bellGridState_site_not_isPure

assert_no_sorry isHermitian_trace_im_eq_zero
assert_pure_kernel isHermitian_trace_im_eq_zero
assert_no_sorry mstate_matrix_trace_eq_one
assert_pure_kernel mstate_matrix_trace_eq_one
assert_no_sorry ofMState
assert_pure_kernel ofMState
assert_no_sorry toMState_ofMState
assert_pure_kernel toMState_ofMState
assert_no_sorry ofMState_toMState
assert_pure_kernel ofMState_toMState
assert_no_sorry densityOperatorEquivMState
assert_pure_kernel densityOperatorEquivMState
assert_no_sorry vonNeumannEntropy_ofMState
assert_pure_kernel vonNeumannEntropy_ofMState
assert_no_sorry isPure_iff_toMState_idempotent
assert_pure_kernel isPure_iff_toMState_idempotent
assert_no_sorry ofMState_isPure_iff_idempotent
assert_pure_kernel ofMState_isPure_iff_idempotent
assert_no_sorry ofMState_isPure_iff_Sᵥₙ_eq_zero
assert_pure_kernel ofMState_isPure_iff_Sᵥₙ_eq_zero
assert_no_sorry mstate_Sᵥₙ_eq_zero_iff_idempotent
assert_pure_kernel mstate_Sᵥₙ_eq_zero_iff_idempotent
assert_no_sorry ofMState_pure_isPure
assert_pure_kernel ofMState_pure_isPure
assert_no_sorry reducedDensity_trace
assert_pure_kernel reducedDensity_trace
assert_no_sorry reducedDensity_trace_eq_one
assert_pure_kernel reducedDensity_trace_eq_one
assert_no_sorry gridReducedDensityOperator
assert_pure_kernel gridReducedDensityOperator
assert_no_sorry vonNeumannEntropy_gridReducedDensityOperator
assert_pure_kernel vonNeumannEntropy_gridReducedDensityOperator
assert_no_sorry gridReducedDensityOperator_entropy_nonneg
assert_pure_kernel gridReducedDensityOperator_entropy_nonneg
assert_no_sorry gridReducedDensityOperator_isPure_iff_entropy_zero
assert_pure_kernel gridReducedDensityOperator_isPure_iff_entropy_zero
assert_no_sorry gridReducedDensityOperator_isPure_iff_reducedDensity_idempotent
assert_pure_kernel gridReducedDensityOperator_isPure_iff_reducedDensity_idempotent
assert_no_sorry gridReducedDensityOperator_empty_isPure
assert_pure_kernel gridReducedDensityOperator_empty_isPure
assert_no_sorry gridReducedDensityOperator_univ_isPure
assert_pure_kernel gridReducedDensityOperator_univ_isPure
assert_no_sorry gridReducedDensityOperator_productGround_isPure
assert_pure_kernel gridReducedDensityOperator_productGround_isPure
assert_no_sorry bellGridState_site_not_isPure
assert_pure_kernel bellGridState_site_not_isPure

end PhysProof.Physics.Quantum.QuantumInfoBridge
end
